variable "region" {
  type        = string
  default     = "us-west-2"
  description = "AWS region for Config deployment"
}

variable "environment" {
  type        = string
  default     = "prod"
  description = "Environment tag value (must be one of allowed_environment_values: prod, staging, dev)"
}

variable "config_bucket_name" {
  type        = string
  default     = "compliance-config-monitoring-bucket-25"
  description = "S3 bucket name for AWS Config delivery"
}

variable "config_role_name" {
  type        = string
  default     = "AWSConfigRole"
  description = "IAM role name for AWS Config"
}

variable "config_recorder_name" {
  type        = string
  default     = "config-recorder"
  description = "Name of the AWS Config recorder"
}

variable "config_delivery_channel_name" {
  type        = string
  default     = "config-delivery-channel"
  description = "Name of the AWS Config delivery channel"
}

variable "enable_config_recorder" {
  type        = bool
  default     = true
  description = "Enable or disable the Config recorder"
}

variable "include_global_resource_types" {
  type        = bool
  default     = true
  description = "Include global resources like S3 and IAM in Config recording"
}

variable "s3_encryption_algorithm" {
  type        = string
  default     = "AES256"
  description = "S3 server-side encryption algorithm (AES256 or aws:kms)"
  validation {
    condition     = contains(["AES256", "aws:kms"], var.s3_encryption_algorithm)
    error_message = "S3 encryption algorithm must be either AES256 or aws:kms."
  }
}

variable "blocked_ports" {
  type        = list(string)
  default     = ["20", "21", "3389", "3306", "5432"]
  description = "List of ports to block in security group rules"
}

variable "resource_tag_key" {
  type        = string
  default     = "Name"
  description = "Tag key to filter resources for Config evaluation"
}

variable "resource_tag_value" {
  type        = string
  default     = "openemr"
  description = "Tag value to filter resources for Config evaluation (case-insensitive contains)"
}


variable "remediation_role_name" {
  type        = string
  default     = "ConfigRemediationRole"
  description = "IAM role name used by SSM Automation for Config remediations"
}

variable "alert_topic_name" {
  type        = string
  default     = "compliance-jungle-config-alerts"
  description = "SNS topic name for Config non-compliance alerts"
}

variable "alert_email" {
  type        = string
  description = "Email address subscribed to Config non-compliance alerts (no default; set in the Terraform Cloud workspace)"

  validation {
    condition     = can(regex("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$", var.alert_email))
    error_message = "alert_email must be a plain email address (for example, name@example.com) with no spaces or quotation marks."
  }
}

variable "allowed_environment_values" {
  type        = list(string)
  default     = ["prod", "staging", "dev"]
  description = "Allowed values for the Environment tag in the required-tags rule (matches the existing prod/staging/dev convention in this account)"
}

variable "required_tags_resource_types" {
  type = list(string)
  default = [
    "AWS::EC2::Instance",
    "AWS::EC2::Volume",
    "AWS::EC2::VPC",
    "AWS::EC2::SecurityGroup",
    "AWS::S3::Bucket",
    "AWS::RDS::DBInstance",
    "AWS::DynamoDB::Table",
  ]
  description = "Resource types evaluated by the required-tags rule"
}

variable "owner" {
  type        = string
  default     = "theinfoseclab"
  description = "Value of the Owner tag applied to resources created by this configuration"
}
