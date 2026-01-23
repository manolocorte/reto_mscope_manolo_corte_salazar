# Spain - 1 Tenant: Acme Corp

variable "country_code" {
  description = "Country code"
  type        = string
  default     = "ES"
}

variable "country_name" {
  description = "Country name"
  type        = string
  default     = "Spain"
}

variable "tenants" {
  description = "List of tenant IDs for this country"
  type        = list(string)
  default     = ["tenant_acme_corp"]
}

# Country-specific data lake prefix
resource "aws_s3_object" "country_prefix" {
  bucket  = var.data_lake_bucket_id
  key     = "raw/country=${var.country_code}/"
  content = ""
}

# DynamoDB table for country-specific tenant metadata
resource "aws_dynamodb_table" "tenants" {
  name           = "${var.project_name}-tenants-${lower(var.country_code)}-${var.environment}"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "tenant_id"
  
  attribute {
    name = "tenant_id"
    type = "S"
  }
  
  tags = {
    Country = var.country_code
  }
}

# Tenant-specific resources will be created in subdirectories
