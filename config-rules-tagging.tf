# AWS Config rule for required tags
# Account-wide on purpose: it finds resources that were never tagged for this
# workload. It detects missing tags; it does not prevent untagged resources
# from being created (that needs tag policies or SCPs in AWS Organizations).
# AWS-SetRequiredTags does not work as a remediation for this rule, so fixing
# tags is a manual step by design: only a person knows who owns a resource.

resource "aws_config_config_rule" "required_tags" {
  name = "required-tags"

  source {
    owner             = local.aws_rule_owner
    source_identifier = "REQUIRED_TAGS"
  }

  input_parameters = jsonencode({
    tag1Key   = "Owner"
    tag2Key   = "Project"
    tag3Key   = "Environment"
    tag3Value = join(",", var.allowed_environment_values)
  })

  scope {
    compliance_resource_types = var.required_tags_resource_types
  }

  depends_on = [aws_config_configuration_recorder.config_recorder]
}
