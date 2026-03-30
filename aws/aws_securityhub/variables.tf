variable "enable_default_standards" {
  description = "Whether to enable the security standards that Security Hub has designated as automatically enabled including: AWS Foundational Security Best Practices v1.0.0 and CIS AWS Foundations Benchmark v1.2.0."
  type        = bool
  default     = true
}

variable "auto_enable_controls" {
  description = "Whether to automatically enable new controls when they are added to standards that are enabled."
  type        = bool
  default     = true
}

variable "control_finding_generator" {
  description = "Updates whether the calling account has consolidated control findings turned on. Valid values: SECURITY_CONTROL, STANDARD_CONTROL."
  type        = string
  default     = "STANDARD_CONTROL"
}

variable "linking_mode" {
  description = "Indicates whether to aggregate findings from all of the available Regions or from a specified list. Valid values: ALL_REGIONS, ALL_REGIONS_EXCEPT_SPECIFIED, SPECIFIED_REGIONS."
  type        = string
  default     = "ALL_REGIONS"
}

variable "specified_regions" {
  description = "List of regions to include or exclude (required if linking_mode is ALL_REGIONS_EXCEPT_SPECIFIED or SPECIFIED_REGIONS)."
  type        = any
  default     = null
}

variable "standards_config" {
  description = "Map of security standard configurations. Each key is a standard name with an object containing enable (bool) and optional status (string)."
  type = map(object({
    enable = bool
    status = optional(string)
  }))
  default = {
    aws_foundational_security_best_practices = {
      enable = true
      status = "ENABLED"
    }
    cis_aws_foundations_benchmark_v140 = {
      enable = true
      status = "ENABLED"
    }
    cis_aws_foundations_benchmark_v120 = {
      enable = false
    }
    nist_sp_800_53_rev5 = {
      enable = false
    }
    pci_dss = {
      enable = false
    }
  }
}

variable "product_config" {
  description = "List of product subscription configurations. Each object has enable (bool) and arn (string) for the product."
  type = list(object({
    enable = bool
    arn    = string
  }))
  default = []
}

variable "action_target" {
  description = "List of Security Hub custom action targets. Each object has name, identifier, and description."
  type = list(object({
    name        = string
    identifier  = string
    description = string
  }))
  default = []
}

variable "tags" {
  description = "Additional tags to apply to resources."
  type        = map(string)
  default     = {}
}
