output "cf_domain_name" {
  description = "Domain name of the CloudFront distribution"
  value       = module.cdn.cf_domain_name
}

output "cf_id" {
  description = "ID of the CloudFront distribution"
  value       = module.cdn.cf_id
}

output "cf_arn" {
  description = "ARN of the CloudFront distribution"
  value       = module.cdn.cf_arn
}

output "key_group_id" {
  description = "ID of the CloudFront key group trusted on /media/*"
  value       = aws_cloudfront_key_group.signer.id
}

output "public_key_id" {
  description = "ID of the CloudFront public key registered in the key group"
  value       = aws_cloudfront_public_key.signer.id
}
