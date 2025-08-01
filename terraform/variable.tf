variable "Environment" {
  description = "The environment for the resources"
  type        = string
  default     = "DEPI"
}

variable "Owner" {
  description = "The owner of the resources"
  type        = string
  default     = "Moamen Lotfy"
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC"
  type        = string

  validation {
    condition     = can(cidrsubnet(var.vpc_cidr, 8, 1))
    error_message = "vpc_cidr must be a valid CIDR block, such as 10.0.0.0/16."
  }
}

variable "instance_type" {
  description = "The name for the instance type"
  type        = string
}

variable "ami" {
  description = "AMI ID for the bastion host"
  type        = string

  validation {
    condition     = can(regex("^ami-[0-9a-f]{8,17} , var.ami))
    error_message = "ami must be a valid AMI ID, such as ami-04a81a99f5ec58529."
  }

  validation {
    condition     = can(regex("^ami-[0-9a-f]{8,17} , var.ami))
    error_message = "ami must be a valid AMI ID, such as ami-04a81a99f5ec58529."
  }
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to SSH into the instance, e.g. 203.0.113.10/32"
  type        = string

  validation {
    condition     = can(cidrhost(var.allowed_ssh_cidr, 0)) && var.allowed_ssh_cidr != "0.0.0.0/0"
    error_message = "allowed_ssh_cidr must be a valid CIDR and must not be open to the world."
  }
}

variable "aws_region" {
  description = "AWS region. The AMI ID is region-specific, so change both together"
  type        = string
  default     = "us-east-1"
}

variable "availability_zones" {
  description = "Two availability zones for the public subnets, inside aws_region"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]

  validation {
    condition     = length(var.availability_zones) == 2 && length(distinct(var.availability_zones)) == 2
    error_message = "Provide exactly two different availability zones."
  }
}
