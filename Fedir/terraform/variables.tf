variable "aws_region" {
description = "AWS region"
type        = string
default     = "eu-north-1"
}

variable "instance_type" {
description = "EC2 instance type (Free Tier eligible)"
type        = string
default     = "t3.micro"
}

variable "key_name" {
description = "Existing EC2 key pair name"
type        = string
}

variable "docker_image" {
description = "Full Docker Hub image name (e.g. fedorcat1001001010/student-app:latest)"
type        = string
}

variable "app_port" {
description = "Application port exposed on EC2"
type        = number
default     = 8000
}
