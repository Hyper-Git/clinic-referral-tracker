# AWS provider configuration for Terraform

terraform {
  required_version = ">= 1.10.0"
  backend "s3" {
    bucket       = "clinic-referral-tracker-terraform-state-377977678666"
    key          = "clinic-referral-tracker/secrets.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = true
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }
}
