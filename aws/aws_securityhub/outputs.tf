output "securityhub_account" {
  description = "Security Hub AWS account configuration."
  value       = module.security_hub.securityhub_account
}

output "standards_subscription" {
  description = "Security Hub compliance standards subscriptions."
  value       = module.security_hub.standards_subscription
}

output "finding_aggregator" {
  description = "Security Hub finding aggregator configuration."
  value       = module.security_hub.finding_aggregator
}

output "product_subscription" {
  description = "Security Hub product subscriptions."
  value       = module.security_hub.product_subscription
}

output "action_target" {
  description = "Security Hub custom action targets."
  value       = module.security_hub.action_target
}
