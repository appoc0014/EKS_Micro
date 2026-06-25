# Call the local custom VPC module
module "vpc" {
  source = "../../modules/vpc"

  # Pass variables required by the child module
  vpc_name             = var.vpc_name
  vpc_cidr             = var.vpc_cidr
  azs                  = var.azs
  public_subnets       = var.public_subnets
  private_subnets      = var.private_subnets
  enable_nat_gateway   = var.enable_nat_gateway
  single_nat_gateway   = var.single_nat_gateway
  enable_dns_hostnames = var.enable_dns_hostnames
  enable_dns_support   = var.enable_dns_support
  public_subnet_tags   = var.public_subnet_tags
  private_subnet_tags  = var.private_subnet_tags
}



module "s3_bucket" {
  source = "../../modules/s3"

  bucket_name              = var.bucket_name
  acl                      = var.acl
  versioning_enabled       = var.versioning_enabled
  control_object_ownership = var.control_object_ownership
  object_ownership         = var.object_ownership
}


module "eks" {
  source = "../../modules/eks"

  # Cluster settings
  eks_cluster_name   = var.cluster_name
  kubernetes_version = var.kubernetes_version
  # Network — wired from VPC module outputs
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids

  # Endpoint access
  endpoint_public_access  = var.endpoint_public_access
  endpoint_private_access = var.endpoint_private_access

  # Admin access
  enable_cluster_creator_admin_permissions = var.enable_cluster_creator_admin_permissions

  # Node group sizing
  min_size       = var.min_size
  max_size       = var.max_size
  desired_size   = var.desired_size
  instance_types = var.instance_types
  capacity_type  = var.capacity_type

}
