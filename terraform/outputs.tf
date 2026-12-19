output "instance_id" {
  description = "EC2 instance ID."
  value       = aws_instance.app.id
}

output "public_ip" {
  description = "Public IPv4 address of the application host."
  value       = aws_instance.app.public_ip
}

output "public_dns" {
  description = "Public DNS name of the application host."
  value       = aws_instance.app.public_dns
}

output "frontend_url" {
  description = "Open this URL after the EC2 user-data script finishes."
  value       = "http://${aws_instance.app.public_ip}"
}
