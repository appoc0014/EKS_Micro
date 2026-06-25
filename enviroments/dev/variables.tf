# ── VPC ──────────────────────────────────────────────────────────────
variable "vpc_name" {
  type        = string
  description = "Name for VPC"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR for VPC module"
}

variable "azs" {
  type        = list(string)
  description = "List of availability zones"
}

variable "public_subnets" {
  type        = list(string)
  description = "List of public subnet CIDR blocks"
}

variable "private_subnets" {
  type        = list(string)
  description = "List of private subnet CIDR blocks"
}

variable "enable_nat_gateway" {
  type        = bool
  description = "Enable NAT gateway"
}

variable "single_nat_gateway" {
  type        = bool
  description = "Use a single NAT gateway"
}

variable "enable_dns_hostnames" {
  type        = bool
  description = "Enable DNS hostnames in the VPC"
}

variable "enable_dns_support" {
  type        = bool
  description = "Enable DNS support in the VPC"
}

variable "public_subnet_tags" {
  type        = map(string)
  description = "Tags to apply to public subnets"
}

variable "private_subnet_tags" {
  type        = map(string)
  description = "Tags to apply to private subnets"
}

# ── S3 ───────────────────────────────────────────────────────────────
variable "bucket_name" {
  type        = string
  description = "Name for S3 bucket"
}

variable "acl" {
  type        = string
  description = "Access control list for S3 bucket"
}

variable "versioning_enabled" {
  type        = bool
  description = "Enable versioning for S3 bucket"
}

variable "control_object_ownership" {
  type        = bool
  description = "Enable control object ownership for S3 bucket"
}

variable "object_ownership" {
  type        = string
  description = "Object ownership setting for S3 bucket"
}

# ── EKS ──────────────────────────────────────────────────────────────
variable "cluster_name" {
  type        = string
  description = "Name of the EKS cluster"
}

variable "kubernetes_version" {
  type        = string
  description = "Kubernetes version for the EKS cluster"
}

variable "endpoint_public_access" {
  type        = bool
  description = "Enable public access to the EKS cluster endpoint"
}

variable "endpoint_private_access" {
  type        = bool
  description = "Enable private access to the EKS cluster endpoint"
}

variable "enable_cluster_creator_admin_permissions" {
  type        = bool
  description = "Grant cluster creator admin permissions via access entry"
}

# ── EKS Node Group ───────────────────────────────────────────────────
variable "min_size" {
  type        = number
  description = "Minimum number of nodes in the node group"
}

variable "max_size" {
  type        = number
  description = "Maximum number of nodes in the node group"
}

variable "desired_size" {
  type        = number
  description = "Desired number of nodes in the node group"
}

variable "instance_types" {
  type        = list(string)
  description = "EC2 instance types for the node group"
}

variable "capacity_type" {
  type        = string
  description = "Capacity type for the node group (ON_DEMAND or SPOT)"
}
