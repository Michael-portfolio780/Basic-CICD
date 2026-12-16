## Basic Python CI/CD

A small Python HTTP service and GitHub Actions pipeline. The workflow runs tests and a Trivy filesystem scan on pushes and pull requests. On pushes to `main`, it builds a Docker image, scans it with Trivy, publishes the image only after the scan passes, and deploys it to a Docker host over SSH.

#### Run locally

Install test dependencies and run the test suite:

```sh
python -m pip install -r requirements-dev.txt
python -m pytest -q
```

Build and start the service with Docker, then check `http://localhost:8080/health`:

```sh
docker build -t basic-cicd .
docker run --rm -p 8080:8080 basic-cicd
```

##### Provision the AWS staging host

Terraform in `terraform/aws` creates a VPC (`172.16.0.0/16`), a public subnet (`172.16.20.0/24`), and an Ubuntu 24.04 EC2 instance with private IP `172.16.20.40`. It installs Docker with `apt`, encrypts the root volume, requires IMDSv2, and opens HTTP port `8080`. The example SSH rule in `main.tf` is restricted to `8.8.8.8/32`.

1. Install Terraform and configure AWS credentials locally with permission to create EC2 instances, security groups, IAM roles/profiles, and an ECR repository.
2. Ensure an EC2 key pair named `sonar-key` exists in the selected region. The key-pair name in AWS is distinct from the downloaded private-key filename; the default Terraform name is `sonar-key`, while the private file can be `sonar-key.pem`. If the AWS key pair itself has another name, set `key_pair_name` accordingly.
3. Copy `terraform.tfvars.example` to `terraform.tfvars` and set `ssh_public_ip` to your current public IPv4 address (without `/32`). Terraform restricts inbound TCP port 22 to that address using `/32`; if your public IP changes, update the value and re-apply. The EC2 private address `172.16.20.40` belongs to subnet `172.16.20.0/24`.
4. From `terraform/aws`, run `terraform init`, `terraform plan`, and `terraform apply`. Save the output `staging_public_ip` (or `staging_public_dns`). Wait for EC2 user-data to finish installing Docker.

## Configure GitHub deployment

1. In GitHub, create an environment named `staging`. Add these environment secrets and repository/environment variable:
   - `STAGING_HOST`: for SSH, use private IP `172.16.20.40` when the runner is connected to the VPC; the Terraform outputs also include the public address for the HTTP health endpoint.
   - `STAGING_USER`: `ubuntu` for the Ubuntu 24.04 image.
   - `STAGING_SSH_KEY`: the full private-key contents from `sonar-key.pem`. Do not commit or otherwise store the private key in the repository.
   - Secret `AWS_ACCESS_KEY_ID`: access key ID for a dedicated AWS IAM user/credential with ECR push permissions only for `stagingtest`.
   - Secret `AWS_SECRET_ACCESS_KEY`: matching secret access key. Never commit either value or expose them in logs.
   - Variable `AWS_REGION`: the same AWS region used by Terraform (currently `eu-north-1`).
2. Create dedicated, least-privilege AWS credentials for CI with `ecr:GetAuthorizationToken` and the required upload/push actions (`ecr:BatchCheckLayerAvailability`, `ecr:CompleteLayerUpload`, `ecr:InitiateLayerUpload`, `ecr:PutImage`, and `ecr:UploadLayerPart`) scoped to the `stagingtest` repository. Store the access key ID and secret access key as GitHub environment secrets. Prefer short-lived credentials or OIDC where supported; if using long-lived keys, rotate them regularly and revoke them immediately if exposed.
3. Terraform creates ECR repository `stagingtest` with immutable tags, encryption, and scan-on-push. It also attaches a least-privilege ECR pull role to EC2. The deploy step obtains a temporary ECR login token on the instance using its IAM role and AWS CLI.
4. The SSH rule allows only the configured `/32`. A standard GitHub-hosted runner will not have that source IP, so the deploy job needs a self-hosted runner using that same public egress IP, or a separately configured private connectivity approach. If your public IP changes, update the CIDR in `main.tf` and apply Terraform again.
5. Push to `main`. The workflow tests and scans the filesystem, builds and scans the image, pushes `stagingtest:<commit-sha>` to ECR, then replaces the container named `basic-cicd` on the staging host. Configure environment protection/approval rules in GitHub if staging deployments need manual approval.

The image is tagged with the commit SHA. Review `.github/workflows/ci-cd.yml` before production use; replace action version tags with verified commit SHA pins if required by your supply-chain policy. Terraform state can contain infrastructure metadata; keep local state and `terraform.tfvars` out of source control.

See [SECURITY.md](SECURITY.md) for the documented hard-coded-credential vulnerability and Trivy scanning notes.
