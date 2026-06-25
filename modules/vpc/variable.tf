variable "vpc_name" {
  type = string
  description = "Name for VPC"
}

variable "vpc_cidr" {
  type = string
  description = "CIDR for VPC module"
}

variable "azs" {
  type = list(string)
  description = "List of availability zones"
}

variable "public_subnets" {
  type = list(string)
  description = "List of public subnets CIDR blocks"
}

variable "private_subnets" {
  type = list(string)
  description = "List of private subnets CIDR blocks"
}

variable "enable_nat_gateway" {
    type = bool
    description = "Enable NAT gateway"
}

variable "single_nat_gateway" {
    type = bool
    description = "Enable single NAT gateway"
}

variable "enable_dns_hostnames" {
    type = bool
    description = "Enable DNS hostnames in the VPC"
}

variable "enable_dns_support" {
    type = bool
    description = "Enable DNS support in the VPC"
}

variable "public_subnet_tags" {
    type = map(string)
    description = "Tags to apply to public subnets"
}

variable "private_subnet_tags" {
    type = map(string)
    description = "Tags to apply to private subnets"
}