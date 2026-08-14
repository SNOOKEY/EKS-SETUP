terraform {
  backend "s3" {
    bucket = "your-terraform-state-bucket"
    key    = "jenkins/terraform.tfstate"
    region = "eu-north-1"
  }
}