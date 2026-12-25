provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Environment = "production"
      ManagedBy   = "Terraform"
      Project     = "YugabyteDB-Enterprise"
    }
  }
}

module "vpc" {
  source              = "../../modules/vpc"
  vpc_cidr            = "10.200.0.0/16"
  environment         = "production"
  availability_zones  = var.availability_zones
}

module "security_groups" {
  source      = "../../modules/security_groups"
  vpc_id      = module.vpc.vpc_id
  environment = "production"
}

module "yugabyte_cluster" {
  source               = "../../modules/yugabyte_cluster"
  environment          = "production"
  vpc_id               = module.vpc.vpc_id
  subnet_ids           = module.vpc.database_subnet_ids
  security_group_ids   = [module.security_groups.yugabyte_sg_id]
  instance_type        = "c6i.2xlarge"
  cluster_size         = 3
}

module "alb" {
  source             = "../../modules/alb"
  environment        = "production"
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  alb_sg_id          = module.security_groups.alb_sg_id
}
