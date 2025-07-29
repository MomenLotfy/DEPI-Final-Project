terraform {
  required_version = ">= 1.5.0"

  required_providers {
    local = {
      source = "hashicorp/local"
    }
    tls = {
      source = "hashicorp/tls"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.69.0"
    }
  }

}

provider "aws" {
  region = var.aws_region
}
