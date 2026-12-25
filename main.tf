# ============================================================
# Ubuntu 22.04 AMI
# ============================================================

data "aws_ami" "ubuntu" {
  most_recent = true

  owners = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}


# ============================================================
# VPC
# ============================================================

module "vpc" {
  source = "./modules/vpc"

  project_name = var.project_name

  vpc_cidr = var.vpc_cidr

  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}


# ============================================================
# ALB Security Group
# Folder: modules/AlbSg
# ============================================================

module "sg_alb" {
  source = "./modules/AlbSg"

  project_name = var.project_name

  vpc_id = module.vpc.vpc_id
}


# ============================================================
# Application Security Group
# Folder: modules/AppSg
# ============================================================

module "sg_app" {
  source = "./modules/AppSg"

  project_name = var.project_name

  vpc_id = module.vpc.vpc_id

  alb_security_group_id = module.sg_alb.security_group_id

  app_port = var.app_port
}


# ============================================================
# Database Security Group
# Folder: modules/DbSg
# ============================================================

module "sg_db" {
  source = "./modules/DbSg"

  project_name = var.project_name

  vpc_id = module.vpc.vpc_id

  app_security_group_id = module.sg_app.security_group_id
}


# ============================================================
# Application Load Balancer
# Folder: modules/alb
# ============================================================

module "alb" {
  source = "./modules/alb"

  project_name = var.project_name

  vpc_id = module.vpc.vpc_id

  public_subnet_ids = module.vpc.public_subnet_ids

  alb_security_group_id = module.sg_alb.security_group_id

  app_port = var.app_port

  enable_deletion_protection = var.alb_deletion_protection
}


# ============================================================
# Compute
# Launch Template + Auto Scaling Group
# Folder: modules/compute
# ============================================================

module "compute" {
  source = "./modules/compute"

  project_name = var.project_name

  ami_id = data.aws_ami.ubuntu.id

  instance_type = var.instance_type

  private_subnet_ids = module.vpc.private_subnet_ids

  app_security_group_id = module.sg_app.security_group_id

  target_group_arn = module.alb.target_group_arn

  desired_capacity = var.desired_capacity

  min_size = var.min_size

  max_size = var.max_size

  app_port = var.app_port
}


# ============================================================
# RDS PostgreSQL
# Folder: modules/rds
# ============================================================

module "rds" {
  source = "./modules/rds"

  project_name = var.project_name

  db_subnet_ids = module.vpc.private_subnet_ids

  db_security_group_id = module.sg_db.security_group_id

  db_name = var.db_name

  db_username = var.db_username

  db_password = var.db_password

  instance_class = var.db_instance_class
}


# ============================================================
# NAT Gateway
# Folder: modules/nat-gateway
# ============================================================

module "nat_gateway" {
  source = "./modules/nat-gateway"

  project_name = var.project_name

  public_subnet_id = module.vpc.public_subnet_ids[0]

  private_route_table_ids = module.vpc.private_route_table_id
}