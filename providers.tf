terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

# Las credenciales de AWS NO van aqui: Terraform las toma de `aws configure`
# o de las variables AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY del entorno.
provider "aws" {
  region = var.aws_region
}
