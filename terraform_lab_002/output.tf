output "instance_private_ip_addr" {
  value       = aws_instance.myfirstvm[*].private_ip
  description = "The private IP address of the main server instance."
}
output "instance_public_ip_addr" {
  value       = aws_instance.myfirstvm[*].public_ip
  description = "The public IP address of the main server instance."
}
 