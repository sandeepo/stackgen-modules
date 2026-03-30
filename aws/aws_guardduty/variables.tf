variable "enable_guardduty" {
  description = "Enable monitoring and feedback reporting. Setting to false is equivalent to suspending GuardDuty."
  type        = bool
  default     = true
}

variable "enable_s3_protection" {
  description = "Configure and enable S3 protection."
  type        = bool
  default     = true
}

variable "enable_rds_protection" {
  description = "Configure and enable RDS protection."
  type        = bool
  default     = true
}

variable "enable_lambda_protection" {
  description = "Configure and enable Lambda protection."
  type        = bool
  default     = true
}

variable "enable_malware_protection" {
  description = "Configure and enable Malware Protection as data source for EC2 instances with findings for the detector."
  type        = bool
  default     = true
}

variable "enable_kubernetes_protection" {
  description = "Configure and enable Kubernetes audit logs as a data source for Kubernetes protection."
  type        = bool
  default     = true
}

variable "enable_eks_runtime_monitoring" {
  description = "Enable Amazon EKS Runtime monitoring for all clusters."
  type        = bool
  default     = true
}

variable "enable_ecs_runtime_monitoring" {
  description = "Enable Amazon ECS Fargate Runtime monitoring for all clusters."
  type        = bool
  default     = true
}

variable "enable_ec2_runtime_monitoring" {
  description = "Enable Amazon EC2 Agent Management and Runtime monitoring."
  type        = bool
  default     = true
}

variable "manage_eks_addon" {
  description = "Enable the management of Amazon GuardDuty Agent EKS Addon through GuardDuty."
  type        = bool
  default     = false
}

variable "manage_ecs_agent" {
  description = "Enable the management of Amazon GuardDuty Agent for ECS through GuardDuty."
  type        = bool
  default     = false
}

variable "manage_ec2_agent" {
  description = "Enable the management of Amazon GuardDuty Agent for EC2 through GuardDuty."
  type        = bool
  default     = false
}

variable "enable_snapshot_retention" {
  description = "Enable EBS Snapshot retention for 30 days if any findings exist."
  type        = bool
  default     = false
}

variable "finding_publishing_frequency" {
  description = "Specifies the frequency of notifications sent for subsequent finding occurrences. Valid values: FIFTEEN_MINUTES, ONE_HOUR, SIX_HOURS."
  type        = string
  default     = "FIFTEEN_MINUTES"
}

variable "tags" {
  description = "Additional tags to apply to resources."
  type        = map(string)
  default     = {}
}
