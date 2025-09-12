output "alb_dns" {
  description = "DNS of Application Load Balancer"
  value       = aws_lb.app_alb.dns_name
}

output "s3_bucket_name" {
  description = "S3 Bucket name"
  value       = aws_s3_bucket.grocery_bucket.id
}

output "rds_endpoint" {
  description = "RDS Endpoint"
  value       = aws_db_instance.grocery_db.address
}

output "rds_instance_name" {
  description = "RDS instance identifier"
  value       = aws_db_instance.grocery_db.id
}