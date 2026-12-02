provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}

module "network" {
  source = "../../modules/network"

  project_name             = var.project_name
  environment              = var.environment
  vpc_cidr                 = var.vpc_cidr
  azs                      = ["${var.aws_region}a", "${var.aws_region}b"]
  public_subnet_cidrs      = ["10.20.1.0/24", "10.20.2.0/24"]
  private_app_subnet_cidrs = ["10.20.11.0/24", "10.20.12.0/24"]
  private_db_subnet_cidrs  = ["10.20.21.0/24", "10.20.22.0/24"]
}

module "security" {
  source = "../../modules/security"

  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.network.vpc_id
}

module "load_balancer" {
  source = "../../modules/load-balancer"

  project_name      = var.project_name
  environment       = var.environment
  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  security_group_id = module.security.alb_security_group_id
}

module "compute" {
  source = "../../modules/compute"

  project_name        = var.project_name
  environment         = var.environment
  subnet_ids          = module.network.private_app_subnet_ids
  security_group_id   = module.security.app_security_group_id
  target_group_arn    = module.load_balancer.target_group_arn
  instance_type       = var.instance_type
  min_size            = var.min_size
  max_size            = var.max_size
  desired_capacity    = var.min_size
  encrypt_root_volume = false
  tags                = local.common_tags
}

module "database" {
  source = "../../modules/database"

  project_name      = var.project_name
  environment       = var.environment
  subnet_ids        = module.network.private_db_subnet_ids
  security_group_id = module.security.db_security_group_id
  db_instance_class = var.db_instance_class
  multi_az          = true
  tags              = local.common_tags
}

module "storage" {
  source = "../../modules/storage"

  project_name  = var.project_name
  environment   = var.environment
  force_destroy = true
  tags          = local.common_tags
}
