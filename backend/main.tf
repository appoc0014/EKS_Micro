terraform {  
  backend "s3" {  
    bucket       = "var.bucket_name"  
    key          = "enviroments/dev/terraform.tfstate"  
    region       = var.region  
    encrypt      = true  
    use_lockfile = true  #S3 native locking
  }  
}