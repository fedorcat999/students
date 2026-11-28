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
name        = "fedir-app-sg"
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
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg
echo 

"deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu 

$(. /etc/os-release && echo "$VERSION_CODENAME") stable" | 

tee /etc/apt/sources.list.d/docker.list > /dev/null
apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io

          systemctl start docker
          systemctl enable docker

          docker pull ${var.docker_image}
          docker rm -f student-app || true
          docker run -d --restart unless-stopped --name student-app \
            -p ${var.app_port}:${var.app_port} \ ${var.docker_image}
          EOF


tags = {
Name = "fedir-student-app"
}
}
