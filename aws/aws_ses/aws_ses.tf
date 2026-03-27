resource "aws_ses_domain_identity" "verification" {
  domain = var.domain
}

resource "aws_ses_domain_dkim" "dkim" {
  domain = aws_ses_domain_identity.verification.domain
}

locals {
  dkim_records = length(var.dkim_tokens) != 0 ? { for idx, token in var.dkim_tokens : token => true } : { for idx, token in aws_ses_domain_dkim.dkim.dkim_tokens : token => true }
}

resource "aws_route53_zone" "zone" {
  name = aws_ses_domain_identity.verification.domain
}

resource "aws_route53_record" "verification_record" {
  zone_id = aws_route53_zone.zone.zone_id
  name    = "_amazonses.${var.domain}"
  type    = "TXT"
  ttl     = 600
  records = [aws_ses_domain_identity.verification.verification_token]
}

resource "aws_route53_record" "dkim_record" {
  for_each = local.dkim_records
  zone_id  = aws_route53_zone.zone.zone_id
  name     = "${each.value}._domainkey.${var.domain}"
  type     = "CNAME"
  ttl      = 600
  records  = ["${each.value}.dkim.amazonses.com"]
}

resource "aws_route53_record" "mx_record" {
  zone_id = aws_route53_zone.zone.zone_id
  name    = var.domain
  type    = "MX"
  ttl     = 600
  records = ["10 inbound-smtp.${var.region}"]
}
