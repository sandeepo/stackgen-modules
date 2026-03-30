locals {
  association_resource_arns = try(tolist(var.association_resource_arns), var.association_resource_arns != null && var.association_resource_arns != "" ? [var.association_resource_arns] : [])
  token_domains             = try(tolist(var.token_domains), var.token_domains != null && var.token_domains != "" ? [var.token_domains] : null)
}

resource "aws_wafv2_web_acl" "this" {
  name        = var.name
  description = var.description != "" ? var.description : null
  scope       = var.scope

  default_action {
    dynamic "allow" {
      for_each = var.default_action == "allow" ? [1] : []
      content {}
    }
    dynamic "block" {
      for_each = var.default_action == "block" ? [1] : []
      content {}
    }
  }

  dynamic "rule" {
    for_each = var.managed_rule_groups
    content {
      name     = rule.value.name
      priority = rule.value.priority

      override_action {
        dynamic "none" {
          for_each = lookup(rule.value, "override_action", "none") == "none" ? [1] : []
          content {}
        }
        dynamic "count" {
          for_each = lookup(rule.value, "override_action", "none") == "count" ? [1] : []
          content {}
        }
      }

      statement {
        managed_rule_group_statement {
          name        = rule.value.name
          vendor_name = lookup(rule.value, "vendor_name", "AWS")

          dynamic "rule_action_override" {
            for_each = lookup(rule.value, "excluded_rules", [])
            content {
              name = rule_action_override.value
              action_to_use {
                count {}
              }
            }
          }
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = rule.value.name
        sampled_requests_enabled   = true
      }
    }
  }

  dynamic "rule" {
    for_each = var.custom_rules
    content {
      name     = rule.value.name
      priority = rule.value.priority

      action {
        dynamic "allow" {
          for_each = rule.value.action == "allow" ? [1] : []
          content {}
        }
        dynamic "block" {
          for_each = rule.value.action == "block" ? [1] : []
          content {}
        }
        dynamic "count" {
          for_each = rule.value.action == "count" ? [1] : []
          content {}
        }
      }

      statement {
        dynamic "byte_match_statement" {
          for_each = lookup(rule.value.statement, "byte_match_statement", null) != null ? [rule.value.statement.byte_match_statement] : []
          content {
            positional_constraint = byte_match_statement.value.positional_constraint
            search_string         = byte_match_statement.value.search_string

            dynamic "field_to_match" {
              for_each = [byte_match_statement.value.field_to_match]
              content {
                dynamic "uri_path" {
                  for_each = lookup(field_to_match.value, "uri_path", null) != null ? [1] : []
                  content {}
                }
                dynamic "query_string" {
                  for_each = lookup(field_to_match.value, "query_string", null) != null ? [1] : []
                  content {}
                }
                dynamic "single_header" {
                  for_each = lookup(field_to_match.value, "single_header", null) != null ? [field_to_match.value.single_header] : []
                  content {
                    name = single_header.value.name
                  }
                }
                dynamic "body" {
                  for_each = lookup(field_to_match.value, "body", null) != null ? [1] : []
                  content {}
                }
              }
            }

            dynamic "text_transformation" {
              for_each = byte_match_statement.value.text_transformations
              content {
                priority = text_transformation.value.priority
                type     = text_transformation.value.type
              }
            }
          }
        }

        dynamic "rate_based_statement" {
          for_each = lookup(rule.value.statement, "rate_based_statement", null) != null ? [rule.value.statement.rate_based_statement] : []
          content {
            limit              = rate_based_statement.value.limit
            aggregate_key_type = lookup(rate_based_statement.value, "aggregate_key_type", "IP")
          }
        }

        dynamic "geo_match_statement" {
          for_each = lookup(rule.value.statement, "geo_match_statement", null) != null ? [rule.value.statement.geo_match_statement] : []
          content {
            country_codes = geo_match_statement.value.country_codes
          }
        }

        dynamic "ip_set_reference_statement" {
          for_each = lookup(rule.value.statement, "ip_set_reference_statement", null) != null ? [rule.value.statement.ip_set_reference_statement] : []
          content {
            arn = ip_set_reference_statement.value.arn
          }
        }

        dynamic "size_constraint_statement" {
          for_each = lookup(rule.value.statement, "size_constraint_statement", null) != null ? [rule.value.statement.size_constraint_statement] : []
          content {
            comparison_operator = size_constraint_statement.value.comparison_operator
            size                = size_constraint_statement.value.size

            dynamic "field_to_match" {
              for_each = [size_constraint_statement.value.field_to_match]
              content {
                dynamic "uri_path" {
                  for_each = lookup(field_to_match.value, "uri_path", null) != null ? [1] : []
                  content {}
                }
                dynamic "query_string" {
                  for_each = lookup(field_to_match.value, "query_string", null) != null ? [1] : []
                  content {}
                }
                dynamic "body" {
                  for_each = lookup(field_to_match.value, "body", null) != null ? [1] : []
                  content {}
                }
              }
            }

            dynamic "text_transformation" {
              for_each = size_constraint_statement.value.text_transformations
              content {
                priority = text_transformation.value.priority
                type     = text_transformation.value.type
              }
            }
          }
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = lookup(lookup(rule.value, "visibility_config", {}), "cloudwatch_metrics_enabled", true)
        metric_name                = lookup(lookup(rule.value, "visibility_config", {}), "metric_name", rule.value.name)
        sampled_requests_enabled   = lookup(lookup(rule.value, "visibility_config", {}), "sampled_requests_enabled", true)
      }
    }
  }

  token_domains = local.token_domains

  visibility_config {
    cloudwatch_metrics_enabled = var.visibility_config.cloudwatch_metrics_enabled
    metric_name                = var.visibility_config.metric_name
    sampled_requests_enabled   = var.visibility_config.sampled_requests_enabled
  }

  tags = var.tags
}

resource "aws_wafv2_web_acl_association" "this" {
  for_each = var.scope == "REGIONAL" ? toset(local.association_resource_arns) : toset([])

  resource_arn = each.value
  web_acl_arn  = aws_wafv2_web_acl.this.arn
}

resource "aws_wafv2_web_acl_logging_configuration" "this" {
  count = var.logging_configuration != null ? 1 : 0

  log_destination_configs = var.logging_configuration.log_destination_configs
  resource_arn            = aws_wafv2_web_acl.this.arn

  dynamic "redacted_fields" {
    for_each = lookup(var.logging_configuration, "redacted_fields", null) != null ? var.logging_configuration.redacted_fields : []
    content {
      dynamic "single_header" {
        for_each = lookup(redacted_fields.value, "single_header", null) != null ? [redacted_fields.value.single_header] : []
        content {
          name = single_header.value.name
        }
      }
      dynamic "uri_path" {
        for_each = lookup(redacted_fields.value, "uri_path", null) != null ? [1] : []
        content {}
      }
    }
  }

  dynamic "logging_filter" {
    for_each = lookup(var.logging_configuration, "logging_filter", null) != null ? [var.logging_configuration.logging_filter] : []
    content {
      default_behavior = logging_filter.value.default_behavior

      dynamic "filter" {
        for_each = logging_filter.value.filters
        content {
          behavior    = filter.value.behavior
          requirement = filter.value.requirement

          dynamic "condition" {
            for_each = filter.value.conditions
            content {
              dynamic "action_condition" {
                for_each = lookup(condition.value, "action_condition", null) != null ? [condition.value.action_condition] : []
                content {
                  action = action_condition.value.action
                }
              }
              dynamic "label_name_condition" {
                for_each = lookup(condition.value, "label_name_condition", null) != null ? [condition.value.label_name_condition] : []
                content {
                  label_name = label_name_condition.value.label_name
                }
              }
            }
          }
        }
      }
    }
  }
}
