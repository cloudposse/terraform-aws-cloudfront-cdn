provider "aws" {
  region = var.region
}

# -----------------------------------------------------------------------------
# Signing key: the key group that trusted_key_groups references below.
# -----------------------------------------------------------------------------

resource "tls_private_key" "signer" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "aws_cloudfront_public_key" "signer" {
  name        = "${module.this.id}-signer"
  comment     = "Public half of the key used to sign /media/* URLs and cookies"
  encoded_key = tls_private_key.signer.public_key_pem
}

resource "aws_cloudfront_key_group" "signer" {
  name    = "${module.this.id}-signer"
  comment = "Trusted for the /media/* cache behavior only"
  items   = [aws_cloudfront_public_key.signer.id]
}

# -----------------------------------------------------------------------------
# CloudFront CDN with one signed-only cache behavior and one open one
# -----------------------------------------------------------------------------
#
# /media/* sets trusted_key_groups, so CloudFront rejects any request there with
# no valid signed URL or signed cookie from aws_cloudfront_key_group.signer.
#
# /api/* sets nothing, and stays reachable with no signature at all — proving
# trusted_key_groups is scoped to the one ordered_cache entry that sets it,
# not applied distribution-wide the way the single, global trusted_signers
# variable is (see the README's "Signed URLs and cookies" section).

module "cdn" {
  source = "../../"

  origin_domain_name = var.origin_domain_name
  origin_type        = "custom"
  logging_enabled    = var.logging_enabled

  ordered_cache = [
    {
      target_origin_id   = ""
      path_pattern       = "/media/*"
      trusted_key_groups = [aws_cloudfront_key_group.signer.id]
    },
    {
      target_origin_id = ""
      path_pattern     = "/api/*"
    },
  ]

  context = module.this.context
}
