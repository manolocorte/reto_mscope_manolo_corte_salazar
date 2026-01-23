# Same structure as acme_corp but for beta_ltd tenant
# (Contents identical to es/tenants/acme_corp/main.tf)
# This file would contain the same resource definitions
# Variables will be loaded from tenant.tfvars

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
}

variable "storage_quota_gb" {
  description = "Storage quota in GB"
  type        = number
}

variable "enable_advanced_analytics" {
  description = "Enable advanced analytics features"
  type        = bool
}

variable "enable_custom_models" {
  description = "Enable custom ML models"
  type        = bool
}

# Tenant resources (same as acme_corp)
resource "aws_dynamodb_table_item" "tenant" {
  table_name = "${var.project_name}-tenants-${lower(var.country_code)}-${var.environment}"
  hash_key   = "tenant_id"
  
  item = jsonencode({
    tenant_id   = { S = var.tenant_id }
    tenant_name = { S = var.tenant_name }
    country_code = { S = var.country_code }
    admin_email  = { S = var.tenant_admin_email }
    created_at   = { S = timestamp() }
    status       = { S = "active" }
    max_classifications_per_day = { N = tostring(var.max_classifications_per_day) }
    storage_quota_gb = { N = tostring(var.storage_quota_gb) }
  })
}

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
