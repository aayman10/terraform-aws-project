terraform {
  backend "s3" {
    bucket       = "terraform-aws-project-state-2026-826"
    key          = "devops-project/terraform.tfstate"
    region       = "eu-north-1"
    use_lockfile = true
    encrypt      = true
  }
}