output "vpc_id" {
  value       = aws_vpc.main_vpc.id
  description = "The ID of the VPC."
}

output "public_subnet_ids" {
  value       = aws_subnet.public_subnet[*].id
  description = "The IDs of the public subnets."
}

output "private_subnet_ids" {
  value       = aws_subnet.private_subnet[*].id
  description = "The IDs of the private subnets."
}

output "app_instance_id" {
  value       = aws_instance.app.id
  description = "The ID of the application EC2 instance."
}
