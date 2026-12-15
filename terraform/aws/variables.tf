variable "aws_region" {
  description = "AWS region in which to create the staging instance."
  type        = string
  default     = "eu-north-1"
}

variable "instance_type" {
  description = "EC2 instance type for the staging host."
  type        = string
  default     = "t3.micro"
}

variable "key_pair_name" {
  description = "Name of the existing EC2 key pair (not the local .pem filename)."
  type        = string
  default     = "sonar-key"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR for the staging VPC."
  type        = string
  default     = "172.16.0.0/16"
}

variable "subnet_cidr" {
  description = "IPv4 CIDR for the EC2 subnet; must include instance_private_ip."
  type        = string
  default     = "172.16.20.0/24"
}

variable "instance_private_ip" {
  description = "Static private IPv4 address assigned to the staging EC2 instance."
  type        = string
  default     = "172.16.20.40"
}

variable "image_bucket_name" {
  description = "Existing S3 bucket used to transfer scanned Docker image archives."
  type        = string
  default     = "aws-s3-bucket-lift-and-shift-120"
}

