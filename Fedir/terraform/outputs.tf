output "instance_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.app_server.public_ip
}

output "health_check_url" {
  description = "Health check endpoint URL"
  value       = "http://${aws_instance.app_server.public_ip}:8000/health"
}
