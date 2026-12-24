# Local values for AWS Config

locals {
  # Common tags for all resources
  common_tags = {
    Project     = "OpenEMR-Compliance"
    ManagedBy   = "Terraform"
    Environment = var.environment
    Owner       = var.owner
  }

  # AWS managed rule owner
  aws_rule_owner = "AWS"

  # IAM account password policy: single source of truth.
  # Used by both the iam-password-policy Config rule and its remediation,
  # so what is checked and what is enforced cannot drift apart.
  password_policy = {
    minimum_length    = 14
    require_uppercase = true
    require_lowercase = true
    require_numbers   = true
    require_symbols   = true
    reuse_prevention  = 24
    max_age_days      = 90
    users_can_change  = true
    hard_expiry       = false
  }
}
