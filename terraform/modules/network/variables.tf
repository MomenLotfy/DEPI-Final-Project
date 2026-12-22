variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "availability_zones" {
  description = "Two availability zones for the public subnets"
  type        = list(string)
}

variable "Environment" {
  description = "Environment tag value"
  type        = string
}

variable "Owner" {
  description = "Owner tag value"
  type        = string
}
