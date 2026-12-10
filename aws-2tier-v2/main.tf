locals {
  name = "${var.project_name}-${var.environment}"
}

module "vpc" {
  source = "./modules/vpc"

  name                = local.name
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidrs = var.public_subnet_cidrs
  app_subnet_cidrs    = var.app_subnet_cidrs
  db_subnet_cidrs     = var.db_subnet_cidrs
}

module "security" {
  source = "./modules/security"

  name     = local.name
  vpc_id   = module.vpc.vpc_id
  app_port = 8080
}

module "rds" {
  source = "./modules/rds"

  name           = local.name
  db_subnet_ids  = module.vpc.db_subnet_ids
  db_sg_id       = module.security.db_sg_id
  instance_class = var.db_instance_class
  multi_az       = var.db_multi_az
}

module "ec2" {
  source = "./modules/ec2"

  name              = local.name
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  app_subnet_ids    = module.vpc.app_subnet_ids
  alb_sg_id         = module.security.alb_sg_id
  app_sg_id         = module.security.app_sg_id
  app_port          = 8080
  instance_type     = var.instance_type
  min_size          = var.asg_min_size
  desired_capacity  = var.asg_desired_capacity
  max_size          = var.asg_max_size

  db_host       = module.rds.db_address
  db_name       = module.rds.db_name
  db_secret_arn = module.rds.db_secret_arn
}
