terraform {
required_version = ">= 1.5.0"

required_providers {
aws = {
source  = "hashicorp/aws"
version = "~> 5.0"
}
}
}

provider "aws" {
region = var.aws_region
}

data "aws_ami" "ubuntu" {
most_recent = true
owners      = ["099720109477"] # Canonical

filter {
name   = "name"
values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
}

filter {
name   = "virtualization-type"
values = ["hvm"]
}
}

resource "aws_security_group" "app_sg" {
name        = "fedir-app-sg-v2"
description = "Allow SSH and application port"

ingress {
description = "SSH"
from_port   = 22
to_port     = 22
protocol    = "tcp"
cidr_blocks = ["0.0.0.0/0"]
}

ingress {
description = "Application port"
from_port   = var.app_port
to_port     = var.app_port
protocol    = "tcp"
cidr_blocks = ["0.0.0.0/0"]
}

egress {
description = "Allow all outbound traffic"
from_port   = 0
to_port     = 0
protocol    = "-1"
cidr_blocks = ["0.0.0.0/0"]
}

tags = {
Name = "fedir-app-sg"
}
}

resource "aws_instance" "app_server" {
ami                    = data.aws_ami.ubuntu.id
instance_type          = var.instance_type
key_name               = var.key_name
vpc_security_group_ids = [aws_security_group.app_sg.id]

user_data = <<-EOF
      #!/bin/bash
      set -e
      apt-get update -y
      apt-get install -y ca-certificates curl gnupg

      if ! command -v docker >/dev/null 2>&1; then
        curl -fsSL https://get.docker.com -o get-docker.sh
        sh get-docker.sh || (apt-get update -y && apt-get install -y docker.io)
      fi

      systemctl enable --now docker
      docker pull ${var.docker_image}
      docker rm -f fedir-app || true
      docker run -d --name fedir-app --restart unless-stopped -p 8000:8000 ${var.docker_image}
    EOF

tags = {
Name = "fedir-student-app"
}
}
