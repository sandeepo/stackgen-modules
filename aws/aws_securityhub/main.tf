locals {
  _specified_regions = try(tolist(var.specified_regions), var.specified_regions != null && var.specified_regions != "" ? [var.specified_regions] : null)
  specified_regions  = local._specified_regions != null && length(local._specified_regions) > 0 ? local._specified_regions : null
}

module "security_hub" {
  source  = "aws-ia/security-hub/aws"
  version = "0.0.1"

  enable_default_standards  = var.enable_default_standards
  auto_enable_controls      = var.auto_enable_controls
  control_finding_generator = var.control_finding_generator
  linking_mode              = var.linking_mode
  specified_regions         = local.specified_regions
  standards_config          = var.standards_config
  product_config            = var.product_config
  action_target             = var.action_target
}
