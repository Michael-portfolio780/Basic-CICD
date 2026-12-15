output "staging_public_ip" {
  description = "Public IP address to use for STAGING_HOST."
  value       = aws_instance.staging.public_ip
}

output "staging_public_dns" {
  description = "Public DNS name to use for STAGING_HOST."
  value       = aws_instance.staging.public_dns
}

output "staging_ecr_repository_url" {
  description = "ECR repository URL for the staging Docker image."
  value       = aws_ecr_repository.staging.repository_url
}
