variable "tenant_id" {
  description = "Unique tenant identifier"
  type        = string
}

variable "tenant_name" {
  description = "Tenant display name"
  type        = string
}

variable "country_code" {
  description = "Country code for this tenant"
  type        = string
}

variable "tenant_admin_email" {
  description = "Admin email for tenant"
  type        = string
}

variable "data_retention_days" {
  description = "Data retention period in days"
  type        = number
  default     = 2555
}

variable "max_classifications_per_day" {
  description = "Maximum classifications allowed per day"
  type        = number
  default     = 10000
}

variable "storage_quota_gb" {
  description = "Storage quota in GB"
  type        = number
  default     = 500
}

variable "enable_advanced_analytics" {
  description = "Enable advanced analytics features"
  type        = bool
  default     = false
}

variable "enable_custom_models" {
  description = "Enable custom ML models"
  type        = bool
  default     = false
}

# ============================================================================
# TENANT CONFIGURATION
# ============================================================================

# Tenant metadata in DynamoDB
resource "aws_dynamodb_table_item" "tenant" {
  table_name = "${var.project_name}-tenants-${lower(var.country_code)}-${var.environment}"
  hash_key   = "tenant_id"
  
  item = jsonencode({
    tenant_id = {
      S = var.tenant_id
    }
    tenant_name = {
      S = var.tenant_name
    }
    country_code = {
      S = var.country_code
    }
    admin_email = {
      S = var.tenant_admin_email
    }
    created_at = {
      S = timestamp()
    }
    status = {
      S = "active"
    }
    max_classifications_per_day = {
      N = tostring(var.max_classifications_per_day)
    }
    storage_quota_gb = {
      N = tostring(var.storage_quota_gb)
    }
    features = {
      M = {
        advanced_analytics = {
          BOOL = var.enable_advanced_analytics
        }
        custom_models = {
          BOOL = var.enable_custom_models
        }
      }
    }
  })
}

# Tenant-specific S3 prefixes
resource "aws_s3_object" "tenant_raw" {
  bucket  = var.data_lake_bucket_id
  key     = "raw/tenant=${var.tenant_id}/country=${var.country_code}/"
  content = ""
}

resource "aws_s3_object" "tenant_processed" {
  bucket  = var.data_lake_bucket_id
  key     = "processed/tenant=${var.tenant_id}/country=${var.country_code}/"
  content = ""
}

# Tenant user in Cognito
resource "aws_cognito_user" "tenant_admin" {
  user_pool_id = var.cognito_user_pool_id
  username     = var.tenant_admin_email
  
  attributes = {
    email          = var.tenant_admin_email
    email_verified = true
    "custom:tenant_id"    = var.tenant_id
    "custom:country_code" = var.country_code
    "custom:role"         = "admin"
  }
}

# CloudWatch Log Group for tenant-specific logs
resource "aws_cloudwatch_log_group" "tenant" {
  name              = "/tenant/${var.tenant_id}/${var.environment}"
  retention_in_days = 30
  
  tags = {
    TenantId    = var.tenant_id
    CountryCode = var.country_code
  }
}

# Tenant-specific CloudWatch Dashboard
resource "aws_cloudwatch_dashboard" "tenant" {
  dashboard_name = "${var.project_name}-${var.tenant_id}-${var.environment}"
  
  dashboard_body = jsonencode({
    widgets = [
      {
        type = "metric"
        properties = {
          metrics = [
            ["FinancialClassification/Production", "ClassificationSuccess", { stat = "Sum", label = "Successful Classifications" }],
            [".", "ClassificationFailure", { stat = "Sum", label = "Failed Classifications" }]
          ]
          period = 300
          stat   = "Sum"
          region = var.aws_region
          title  = "Classification Metrics - ${var.tenant_name}"
          dimensions = {
            TenantId = var.tenant_id
          }
        }
      }
    ]
  })
}

# Tenant-specific alarms
resource "aws_cloudwatch_metric_alarm" "tenant_error_rate" {
  alarm_name          = "${var.project_name}-${var.tenant_id}-high-error-rate"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "ClassificationFailure"
  namespace           = "FinancialClassification/Production"
  period              = "300"
  statistic           = "Sum"
  threshold           = "100"
  alarm_description   = "High error rate for ${var.tenant_name}"
  
  dimensions = {
    TenantId = var.tenant_id
  }
  
  alarm_actions = [var.sns_topic_arn]
}
