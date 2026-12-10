output "application_url" {
  description = "open this in the browser"
  value       = "http://${module.ec2.alb_dns_name}"
}

output "rds_endpoint" {
  value = module.rds.db_address
}

output "db_secret_arn" {
  value = module.rds.db_secret_arn
}
