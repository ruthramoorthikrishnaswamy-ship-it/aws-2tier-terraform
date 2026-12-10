# bucket name is passed at init time, see README
terraform {
  backend "s3" {
    key          = "two-tier/terraform.tfstate"
    region       = "ap-south-1"
    use_lockfile = true
  }
}
