# Remediation actions for AWS Config rules
# All remediations are MANUAL: a person chooses "Remediate" in the Config console.
# Each uses an AWS-managed SSM Automation document and a least-privilege role.

data "aws_caller_identity" "current" {}

# Role assumed by SSM Automation when it runs a remediation
resource "aws_iam_role" "remediation_role" {
  name = var.remediation_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "ssm.amazonaws.com" }
        Action    = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
        }
      }
    ]
  })

  tags = local.common_tags
}

# Remediation 1: enable EBS encryption by default
# Only affects NEW volumes in this region. Existing volumes are not changed.
resource "aws_iam_role_policy" "remediation_ebs_encryption" {
  name = "ebs-encryption-by-default"
  role = aws_iam_role.remediation_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ec2:EnableEbsEncryptionByDefault",
          "ec2:GetEbsEncryptionByDefault"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_config_remediation_configuration" "ebs_encryption_by_default" {
  config_rule_name = aws_config_config_rule.ec2_ebs_encryption_by_default.name
  target_type      = "SSM_DOCUMENT"
  target_id        = "AWSConfigRemediation-EnableEbsEncryptionByDefault"

  automatic = false

  parameter {
    name         = "AutomationAssumeRole"
    static_value = aws_iam_role.remediation_role.arn
  }
}
