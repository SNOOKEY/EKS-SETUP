terraform {
  backend "s3" {
    bucket = "terraform-eks-cicd-wokkali"
    key    = "jenkins/terraform.tfstate"
    region = "eu-north-1"
  }
}