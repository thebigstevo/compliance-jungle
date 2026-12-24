# AWS Config Rules for IAM

resource "aws_config_config_rule" "iam_password_policy" {
  name = "iam-password-policy"

  source {
    owner             = local.aws_rule_owner
    source_identifier = "IAM_PASSWORD_POLICY"
  }
  input_parameters = jsonencode({
    MinimumPasswordLength      = tostring(local.password_policy.minimum_length)
    RequireUppercaseCharacters = tostring(local.password_policy.require_uppercase)
    RequireLowercaseCharacters = tostring(local.password_policy.require_lowercase)
    RequireNumbers             = tostring(local.password_policy.require_numbers)
    RequireSymbols             = tostring(local.password_policy.require_symbols)
    PasswordReusePrevention    = tostring(local.password_policy.reuse_prevention)
    MaxPasswordAge             = tostring(local.password_policy.max_age_days)
  })
  depends_on = [aws_config_configuration_recorder.config_recorder]
}

resource "aws_config_config_rule" "iam_root_access_key_check" {
  name = "iam-root-access-key-check"

  source {
    owner             = local.aws_rule_owner
    source_identifier = "IAM_ROOT_ACCESS_KEY_CHECK"
  }
  depends_on = [aws_config_configuration_recorder.config_recorder]
}
