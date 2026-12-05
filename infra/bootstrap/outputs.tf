output "caller_id" {
  value = data.aws_caller_identity.current.account_id

}

output "bucket_name" {
  value = local.bucket_name
}
