data "aws_acm_certificate" "issued" {
  count    = var.use_default_cert ? 0 : 1 # Will execute only if use_default_cert is false
  domain   = var.domain_name
  statuses = ["ISSUED"]
}

resource "aws_cloudfront_origin_access_control" "access_control" {
  name                              = var.origin_access_control_name
  origin_access_control_origin_type = var.origin_access_control_origin_type
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "distribution" {
  tags = var.tags
  origin {
    domain_name              = var.origin_domain_name
    origin_id                = var.origin_id
    origin_path              = var.origin_path
    origin_access_control_id = aws_cloudfront_origin_access_control.access_control.id

    dynamic "custom_origin_config" {
      for_each = var.origin_type != "S3" ? [1] : []
      content {
        origin_protocol_policy = var.origin_protocol_policy
        origin_ssl_protocols   = [var.minimum_ssl_protocol]
        http_port              = var.http_port
        https_port             = var.https_port
      }
    }
  }

  enabled             = var.enabled
  is_ipv6_enabled     = var.is_ipv6_enabled
  default_root_object = var.default_root_object

  default_cache_behavior {
    allowed_methods  = var.allowed_methods
    cached_methods   = var.cached_methods
    target_origin_id = var.origin_id

    forwarded_values {
      query_string = var.query_string

      cookies {
        forward = var.cookies_forward
      }
    }

    compress               = var.compress
    viewer_protocol_policy = var.viewer_protocol_policy
    min_ttl                = var.min_ttl
    default_ttl            = var.default_ttl
    max_ttl                = var.max_ttl
    cache_policy_id        = var.cache_policy_id
  }

  dynamic "ordered_cache_behavior" {
    for_each = var.enable_ordered_cache ? [1] : []
    content {
      path_pattern     = var.ordered_cache_path_pattern
      target_origin_id = var.origin_id
      allowed_methods  = var.ordered_cache_allowed_methods
      cached_methods   = var.ordered_cache_cached_methods

      forwarded_values {
        query_string = var.ordered_cache_query_string
        headers      = var.ordered_cache_headers

        cookies {
          forward = var.ordered_cache_cookies_forward
        }
      }

      min_ttl                = var.ordered_cache_min_ttl
      default_ttl            = var.ordered_cache_default_ttl
      max_ttl                = var.ordered_cache_max_ttl
      compress               = var.ordered_cache_compress
      viewer_protocol_policy = var.ordered_cache_viewer_protocol_policy
    }
  }
  viewer_certificate {
    cloudfront_default_certificate = var.use_default_cert ? true : null
    acm_certificate_arn            = var.use_default_cert ? null : data.aws_acm_certificate.issued[0].arn
    ssl_support_method             = var.use_default_cert ? null : "sni-only"
    minimum_protocol_version       = var.use_default_cert ? null : var.minimum_protocol_version
  }

  restrictions {
    geo_restriction {
      restriction_type = var.geo_restriction_type
    }
  }

  aliases      = var.aliases
  http_version = var.http_version
}