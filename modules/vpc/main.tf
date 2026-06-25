module "vpc" {
  source = "terraform-aws-modules/vpc/aws"

  name = var.vpc_name
  cidr = var.vpc_cidr

  azs             = var.azs
  private_subnets = var.private_subnets
  public_subnets  = var.public_subnets

  enable_dns_hostnames = var.enable_dns_hostnames
  enable_dns_support   = var.enable_dns_support

  enable_nat_gateway = var.enable_nat_gateway
  single_nat_gateway = var.single_nat_gateway

  # Auto-discovery tags for public and private load balancers
  public_subnet_tags = var.public_subnet_tags
  private_subnet_tags = var.private_subnet_tags

  tags = {
    Terraform = "true"
    Environment = "dev"
    Project = "eks-micro"
  }
}