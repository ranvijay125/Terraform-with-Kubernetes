# main.tf
terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "~> 5.0"
    }
    vault = {
      source = "hashicorp/vault"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = "us-west-2"
}

# Vault provider: uses VAULT_ADDR + VAULT_TOKEN env vars by default
provider "vault" {}

# Read secret from Vault
data "vault_generic_secret" "rds_creds" {
  path = "secret/data/rds/prod" # note: /data/ added for KV v2
}

locals {
  db_user = data.vault_generic_secret.rds_creds.data["data"]["username"]
  db_pass = data.vault_generic_secret.rds_creds.data["data"]["password"]
}

# RDS Subnet group
resource "aws_db_subnet_group" "rds_subnets" {
  name = "prod-rds-subnets"
  subnet_ids = ["subnet-abc123", "subnet-def456"] # your private subnets

  tags = {
    Name = "prod-rds-subnets"
  }
}

# Security group for RDS
resource "aws_security_group" "rds_sg" {
  name = "prod-rds-sg"
  vpc_id = "vpc-xxx"

  ingress {
    from_port = 5432 # or 3306 for mysql
    to_port = 5432
    protocol = "tcp"
    cidr_blocks = ["10.0.0.0/16"] # only from your VPC
  }
}

# RDS instance
resource "aws_db_instance" "postgres" {
  identifier = "prod-db"
  engine = "postgres"
  engine_version = "15.4"
  instance_class = "db.t3.medium"
  allocated_storage = 50
  storage_encrypted = true

  db_name = "prodapp"
  username = local.db_user
  password = local.db_pass

  db_subnet_group_name = aws_db_subnet_group.rds_subnets.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]

  backup_retention_period = 7
  skip_final_snapshot = true # set false for prod

  # Important: ignore password changes to avoid TF detecting drift
  # when you rotate password in Vault
  lifecycle {
    ignore_changes = [password]
  }

  tags = {
    Env = "prod"
  }
}

output "rds_endpoint" {
  value = aws_db_instance.postgres.endpoint
}