output "repository_url" {
  description = "URL to push and pull the app images"
  value       = aws_ecr_repository.app.repository_url

}
