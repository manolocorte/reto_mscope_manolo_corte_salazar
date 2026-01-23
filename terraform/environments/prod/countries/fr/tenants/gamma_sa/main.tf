# Same tenant configuration structure as beta_ltd
# Variables loaded from tenant.tfvars

variable "tenant_id" { type = string }
variable "tenant_name" { type = string }
variable "country_code" { type = string }
variable "tenant_admin_email" { type = string }
variable "data_retention_days" { type = number }
variable "max_classifications_per_day" { type = number }
variable "storage_quota_gb" { type = number }
variable "enable_advanced_analytics" { type = bool }
variable "enable_custom_models" { type = bool }

# Tenant resources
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
