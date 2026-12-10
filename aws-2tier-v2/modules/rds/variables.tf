variable "name" { type = string }
variable "db_subnet_ids" { type = list(string) }
variable "db_sg_id" { type = string }

variable "instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "allocated_storage" {
  type    = number
  default = 20
}

variable "db_name" {
  type    = string
  default = "appdb"
}

variable "multi_az" {
  type    = bool
  default = false
}

variable "skip_final_snapshot" {
  description = "true for dev/demo so terraform destroy works cleanly"
  type        = bool
  default     = true
}
