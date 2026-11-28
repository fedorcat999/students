output "instance_public_ip" {
description = "Public IP address of the EC2 instance"
value       = aws_instance.app_server.public_ip
}output "health_check_url" {
description = "URL for health endpoint check"
value       = "http://${aws_instance.app_server.public_ip}:${var.app_port}/health"
}
