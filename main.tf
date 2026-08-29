terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

# ---------------------------------------------------------
# Workspace-specific configuration
# ---------------------------------------------------------

locals {
  environment = terraform.workspace

  instance_types = {
    dev        = "t3.micro"
    staging    = "t3.small"
    production = "t3.medium"
  }

  nat_gateway_counts = {
    dev        = 1
    staging    = 1
    production = 2
  }

  instance_type     = local.instance_types[terraform.workspace]
  nat_gateway_count = local.nat_gateway_counts[terraform.workspace]
}

# ---------------------------------------------------------
# Networking Module
# ---------------------------------------------------------

module "networking" {
  source = "./modules/networking"

  name = "${local.environment}-vpc"

  vpc_cidr = "10.0.0.0/16"

  availability_zones = [
    "ap-south-1a",
    "ap-south-1b"
  ]

  public_subnet_cidrs = [
    "10.0.1.0/24",
    "10.0.2.0/24"
  ]

  private_subnet_cidrs = [
    "10.0.11.0/24",
    "10.0.12.0/24"
  ]

  nat_gateway_count = local.nat_gateway_count
}

# ---------------------------------------------------------
# Compute Module
# ---------------------------------------------------------
# Testing Terraform policy CI workflow
module "compute" {
  source = "./modules/compute"

  name          = "${local.environment}-ec2"
  ami_id        = "ami-07e5ce642bbc48c0d"
  instance_type = local.instance_type

  subnet_id = module.networking.public_subnet_ids[0]
  vpc_id    = module.networking.vpc_id
}
# ---------------------------------------------------------
# Storage Module
# ---------------------------------------------------------

module "storage" {
  source = "./modules/storage"

  name = "${local.environment}-storage"

  bucket_name = "parth-platform-storage-20260828-001-${local.environment}"
}