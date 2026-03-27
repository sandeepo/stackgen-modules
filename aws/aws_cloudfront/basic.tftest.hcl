variables {
  domain_name                          = "example.com"
  origin_access_control_origin_type    = "s3"
  origin_type                          = "S3"
  origin_domain_name                   = "random-origin.example.com"
  origin_id                            = "origin1"
  origin_path                          = ""
  origin_protocol_policy               = "https-only"
  minimum_ssl_protocol                 = "TLSv1.2_2021"
  http_port                            = 80
  https_port                           = 443
  enabled                              = true
  is_ipv6_enabled                      = true
  default_root_object                  = ""
  allowed_methods                      = ["GET", "HEAD"]
  cached_methods                       = ["GET", "HEAD"]
  query_string                         = false
  cookies_forward                      = "none"
  compress                             = true
  viewer_protocol_policy               = "redirect-to-https"
  min_ttl                              = 0
  default_ttl                          = 86400
  max_ttl                              = 31536000
  minimum_protocol_version             = "TLSv1.2_2021"
  geo_restriction_type                 = "none"
  aliases                              = []
  http_version                         = "http2"
  ordered_cache_path_pattern           = ""
  enable_ordered_cache                 = false
  ordered_cache_query_string           = false
  ordered_cache_headers                = ["Origin"]
  ordered_cache_cookies_forward        = "none"
  ordered_cache_min_ttl                = 0
  ordered_cache_default_ttl            = 86400
  ordered_cache_max_ttl                = 31536000
  ordered_cache_compress               = false
  ordered_cache_viewer_protocol_policy = "allow-all"
  ordered_cache_allowed_methods        = ["GET", "HEAD", "OPTIONS"]
  ordered_cache_cached_methods         = ["GET", "HEAD", "OPTIONS"]
  cache_policy_id                      = ""
  origin_access_control_name           = "my-origin-access-control"
  use_default_cert                     = true
  region                               = "us-east-1"
  tags = {
    "Name"        = "dogeapi"
    "Region"      = "us-east-2"
    "Environment" = "dev"
  }

}

run "test" {
  command = plan
  assert {
    condition     = aws_cloudfront_distribution.distribution.enabled == true
    error_message = "The test for the AWS EC2 instance did not pass."
  }
}
