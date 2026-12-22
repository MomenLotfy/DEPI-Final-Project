module "network" {
  source = "./modules/network"

  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  Environment        = var.Environment
  Owner              = var.Owner
}
