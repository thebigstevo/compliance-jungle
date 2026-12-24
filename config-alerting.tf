# Alerting for AWS Config compliance changes
# EventBridge rule -> SNS topic -> email, fired when a resource becomes NON_COMPLIANT

resource "aws_sns_topic" "config_alerts" {
  name = var.alert_topic_name
  tags = local.common_tags
}

resource "aws_sns_topic_subscription" "config_alerts_email" {
  topic_arn = aws_sns_topic.config_alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_cloudwatch_event_rule" "config_non_compliant" {
  name        = "config-non-compliant-alert"
  description = "Notify when an AWS Config rule evaluates a resource as NON_COMPLIANT"

  event_pattern = jsonencode({
    source        = ["aws.config"]
    "detail-type" = ["Config Rules Compliance Change"]
    detail = {
      messageType = ["ComplianceChangeNotification"]
      newEvaluationResult = {
        complianceType = ["NON_COMPLIANT"]
      }
    }
  })

  tags = local.common_tags
}

resource "aws_cloudwatch_event_target" "config_non_compliant_sns" {
  rule = aws_cloudwatch_event_rule.config_non_compliant.name
  arn  = aws_sns_topic.config_alerts.arn

  input_transformer {
    input_paths = {
      rule     = "$.detail.configRuleName"
      type     = "$.detail.resourceType"
      resource = "$.detail.resourceId"
      region   = "$.region"
      time     = "$.detail.newEvaluationResult.resultRecordedTime"
    }
    input_template = "\"AWS Config NON_COMPLIANT: rule <rule> flagged <type> <resource> in <region> at <time>\""
  }
}

resource "aws_sns_topic_policy" "config_alerts" {
  arn = aws_sns_topic.config_alerts.arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowEventBridgePublish"
        Effect    = "Allow"
        Principal = { Service = "events.amazonaws.com" }
        Action    = "sns:Publish"
        Resource  = aws_sns_topic.config_alerts.arn
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = aws_cloudwatch_event_rule.config_non_compliant.arn
          }
        }
      }
    ]
  })
}
