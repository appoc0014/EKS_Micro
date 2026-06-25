variable "bucket_name" {
  type = string
  description = "Name for S3 bucket"
}

variable "acl" {
  type = string
  description = "Access control list for S3 bucket"
}

variable "versioning_enabled" {
  type = bool
  description = "Enable versioning for S3 bucket"
}

variable "control_object_ownership" {
  type = bool
  description = "Enable control object ownership for S3 bucket"
}

variable "object_ownership" {
  type = string
  description = "Object ownership setting for S3 bucket"
}

