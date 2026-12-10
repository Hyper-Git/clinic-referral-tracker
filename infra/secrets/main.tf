ephemeral "random_password" "db" {
  length  = 16
  special = false

}

resource "aws_ssm_parameter" "db_password" {
  name             = "/${var.project_name}/db_password"
  description      = "Database password for ${var.project_name}"
  type             = "SecureString"
  value_wo         = ephemeral.random_password.db.result
  value_wo_version = 1
}