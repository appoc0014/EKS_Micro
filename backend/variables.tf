variable "region" {
  type = list(string)
  description = "The AWS region where the S3 bucket will be created"
  default = ["us-west-1a", "us-west-1c"]
}