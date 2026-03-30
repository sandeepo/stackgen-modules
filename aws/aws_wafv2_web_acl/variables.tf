variable "name" {
  description = "A friendly name of the Web ACL."
  type        = string
}

variable "description" {
  description = "A friendly description of the Web ACL."
  type        = string
  default     = ""
}

variable "scope" {
  description = "Specifies whether this is for an AWS CloudFront distribution or for a regional application. Valid values: CLOUDFRONT, REGIONAL."
  type        = string
  default     = "REGIONAL"
}

variable "default_action" {
  description = "The action to perform if none of the rules contained in the Web ACL match. Valid values: allow, block."
  type        = string
  default     = "allow"
}

variable "visibility_config" {
  description = "Defines and enables Amazon CloudWatch metrics and web request sample collection."
  type = object({
    cloudwatch_metrics_enabled = bool
    metric_name                = string
    sampled_requests_enabled   = bool
  })
  default = {
    cloudwatch_metrics_enabled = true
    metric_name                = "wafv2-web-acl"
    sampled_requests_enabled   = true
  }
}

variable "managed_rule_groups" {
  description = "List of AWS Managed Rule Group configurations to attach to the Web ACL."
  type = list(object({
    name            = string
    vendor_name     = optional(string, "AWS")
    priority        = number
    override_action = optional(string, "none")
    excluded_rules  = optional(list(string), [])
  }))
  default = []
}

variable "custom_rules" {
  description = "List of custom rule configurations to attach to the Web ACL."
  type = list(object({
    name      = string
    priority  = number
    action    = string
    statement = any
    visibility_config = optional(object({
      cloudwatch_metrics_enabled = optional(bool, true)
      metric_name                = optional(string)
      sampled_requests_enabled   = optional(bool, true)
    }))
  }))
  default = []
}

variable "association_resource_arns" {
  description = "List of ARNs of resources to associate with the Web ACL (only for REGIONAL scope). Accepts a list of strings or an empty string."
  type        = any
  default     = []
}

variable "logging_configuration" {
  description = "Logging configuration for the Web ACL, including log destination and optional field redaction."
  type = object({
    log_destination_configs = list(string)
    redacted_fields = optional(list(object({
      single_header = optional(object({
        name = string
      }))
      uri_path = optional(bool)
    })))
    logging_filter = optional(object({
      default_behavior = string
      filters = list(object({
        behavior    = string
        requirement = string
        conditions = list(object({
          action_condition = optional(object({
            action = string
          }))
          label_name_condition = optional(object({
            label_name = string
          }))
        }))
      }))
    }))
  })
  default = null
}

variable "token_domains" {
  description = "Specifies the domains that AWS WAF should accept in a web request token."
  type        = any
  default     = null
}

variable "tags" {
  description = "Additional tags to apply to the Web ACL."
  type        = map(string)
  default     = {}
}
