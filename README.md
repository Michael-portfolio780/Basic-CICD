# CI/CD Pipeline with GitHub Actions, Docker, Amazon ECR and AWS EC2

## Project Overview

This project implements an automated Continuous Integration and Continuous Deployment (CI/CD) pipeline using GitHub Actions to test, scan, build, publish, and deploy a Python application to an AWS EC2 instance.

The pipeline automates application testing, security scanning, Docker image creation, publishing to Amazon Elastic Container Registry (ECR), and deployment to an Ubuntu EC2 instance over SSH.

The objective is to demonstrate an automated deployment workflow incorporating DevSecOps security practices.

## Architecture

```text
Developer
   |
   | Git Push to main
   v
GitHub Repository
   |
   v
GitHub Actions
   |
   +---- Python Tests (pytest)
   |
   +---- Filesystem Security Scan (Trivy)
   |
   +---- Build Docker Image
   |
   +---- Container Vulnerability Scan (Trivy)
   |
   v
Amazon ECR
   |
   | Docker Image
   v
AWS EC2 (Ubuntu 24.04)
   |
   | SSH Deployment
   |
   +---- Authenticate with ECR using EC2 IAM Role
   |
   +---- Pull Docker Image
   |
   +---- Replace Existing Container
   |
   v
Running Python Application
   |
   v
HTTP Health Check: /health
```

## Technologies Used

| Technology | Purpose |
|---|---|
| Git & GitHub | Source code management |
| GitHub Actions | CI/CD automation |
| Python 3.12 | Application development |
| Pytest | Automated testing |
| Docker | Application containerization |
| Docker Buildx | Docker image building |
| Trivy | Vulnerability and secret scanning |
| Amazon ECR | Container image registry |
| AWS EC2 | Application hosting |
| AWS IAM | Identity and access management |
| AWS CLI | AWS service interaction |
| SSH | Secure deployment connection |
| Ubuntu 24.04 | EC2 operating system |

## CI/CD Pipeline Stages

### 1. Continuous Integration

Triggered by pushes to the main branch and pull requests.

- Checks out application source code.
- Sets up Python 3.12.
- Installs development dependencies.
- Executes automated tests using pytest.

### 2. Filesystem Security Scanning

Trivy scans the repository filesystem for:

- Vulnerabilities.
- Exposed secrets.

The pipeline checks HIGH and CRITICAL severity findings and ignores unfixed vulnerabilities.

### 3. Docker Image Build

GitHub Actions uses Docker Buildx to build the application image.

The image is tagged using the GitHub commit SHA to provide traceability between application changes and deployed versions.

### 4. Container Security Scanning

Trivy scans the locally built Docker image for vulnerabilities.

The pipeline checks HIGH and CRITICAL severity findings before allowing the image to be published.

### 5. Publish to Amazon ECR

After successful security scanning, GitHub Actions authenticates with Amazon ECR and pushes the Docker image to the repository.

**ECR Repository:**

```text
845037329580.dkr.ecr.eu-north-1.amazonaws.com/stagingtest
```

### 6. Continuous Deployment to EC2

GitHub Actions connects to the EC2 instance using SSH.

The deployment process:

1. Authenticates with Amazon ECR.
2. Pulls the newly published Docker image.
3. Removes the previous application container.
4. Starts the new container.
5. Configures the container to restart automatically.

The deployed container is named:

```text
basic-cicd
```

The application is exposed on port 8080.

## AWS Infrastructure Configuration

### EC2 Instance

- Operating System: Ubuntu 24.04 LTS
- Docker Engine installed and running.
- AWS CLI version 2 installed.
- SSH enabled.
- Ubuntu user configured for Docker access.

### IAM Configuration

An EC2 instance role named `EC2-ECR-Pull-Role` is attached to the instance.

The role uses:

```text
AmazonEC2ContainerRegistryReadOnly
```

This allows EC2 to authenticate with Amazon ECR and pull container images without storing long-term AWS credentials on the instance.

GitHub Actions uses separate AWS credentials with permissions to publish images to ECR.

### Security Group

Required inbound access:

| Port | Purpose |
|---|---|
| 22 | SSH deployment |
| 8080 | Application access |

SSH access should be restricted to trusted sources or an appropriate controlled runner configuration. Application access should also be restricted where appropriate.

## GitHub Repository Configuration

Configure the following repository secrets:

| Secret | Description |
|---|---|
| `AWS_ACCESS_KEY_ID` | AWS access key for GitHub Actions |
| `AWS_SECRET_ACCESS_KEY` | AWS secret key for GitHub Actions |
| `EC2_HOST` | EC2 public IPv4 address |
| `EC2_USER` | EC2 SSH username (`ubuntu`) |
| `EC2_SSH_KEY` | Private SSH deployment key |

Configure the following repository variable:

| Variable | Value |
|---|---|
| `AWS_REGION` | `eu-north-1` |

The GitHub deployment environment is named:

```text
ec2
```

Private SSH keys and AWS credentials must never be committed to the repository.

For production, GitHub Actions authentication should preferably use AWS IAM OIDC federation instead of long-term access keys.

## Application Deployment Verification

### Check the running Docker container

Connect to EC2 and run:

```bash
docker ps
```

Expected container name:

```text
basic-cicd
```

### Check application logs

```bash
docker logs basic-cicd
```

### Test the application health endpoint

```bash
curl http://localhost:8080/health
```

Expected response:

```json
{
  "status": "ok"
}
```

### Access the application

Open the following URL in a browser:

```text
http://EC2_PUBLIC_IP:8080/health
```

Replace `EC2_PUBLIC_IP` with the public IPv4 address of the EC2 instance.

**Note:** The current Python application implements the `/health` endpoint only. The root URL `/` returns HTTP 404 by design.

## Deployment Strategy

The deployment uses commit-based Docker image tagging.

For example:

```text
stagingtest:bac42d46a297ac86c8da5d8b02c47455364cca7a
```

This makes it possible to identify which Git commit produced a deployed container image.

The Docker container also uses:

```bash
--restart unless-stopped
```

This configures Docker to restart the application container automatically after a Docker service or instance restart, unless it has been explicitly stopped.

## Key DevSecOps Practices Demonstrated

- Automated application testing.
- Filesystem security scanning.
- Container image vulnerability scanning.
- Secure SSH authentication.
- AWS IAM role-based permissions for EC2.
- Separation of image publishing and image pulling permissions.
- Git commit-based image versioning.
- Automated container deployment.
- Application health-check verification.


## Future Improvements

- Replace AWS long-term credentials with GitHub Actions OIDC.
- Add a homepage and application monitoring.
- Introduce automated rollback when deployment fails.
- Add image signing and verification.
- Integrate centralized logging and monitoring.
- Introduce HTTPS using an Application Load Balancer.
- Implement stricter network access controls.

## Conclusion

This project demonstrates an automated CI/CD and DevSecOps workflow that integrates GitHub Actions, Trivy, Docker, Amazon ECR, AWS IAM, and EC2.

By automating testing, security scanning, image publishing, and deployment, the solution reduces manual deployment activities and establishes a repeatable application delivery process.

## Project Screenshots and Evidence

The following screenshots demonstrate the successful execution of the Basic-CICD pipeline, containerization, security scanning, AWS deployment, and application health verification.

### 1. CI/CD Pipeline Execution

**GitHub Actions Pipeline Success**

![CI/CD Pipeline Success](screenshots/cicd-pipeline-success.png)

**CI/CD Pipeline Summary**

![CI/CD Pipeline Summary](screenshots/cicd-pipeline-summary.png)

### 2. Containerization and Health Check

**Docker Container and Application Health Check**

![Docker and Health Check](screenshots/docker-and-health-check.png)

### 3. Container Registry

**Amazon Elastic Container Registry (ECR)**

![Amazon ECR](screenshots/amazon-ecr.png)

### 4. Security Scanning with Trivy

**Trivy Quality Gate Failure**

![Trivy Quality Failure](screenshots/trivy-quality-fail.png)

This screenshot demonstrates Trivy detecting vulnerabilities that caused the configured security quality gate to fail.

### 5. AWS EC2 Deployment

**Application Running on EC2**

![Running EC2](screenshots/running-ec2.png)

### 6. Application Verification

**Application Accessible Through Browser**

![Application Status on Browser](screenshots/status-on-browser.png)

These screenshots provide visual evidence of the CI/CD workflow, Docker deployment, vulnerability scanning, AWS ECR image storage, EC2 deployment, and application availability.