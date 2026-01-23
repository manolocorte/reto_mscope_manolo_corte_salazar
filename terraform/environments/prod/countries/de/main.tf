# Germany - 3 Tenants: Delta GmbH, Epsilon AG, Zeta Holdings

variable "country_code" {
  description = "Country code"
  type        = string
  default     = "DE"
}

variable "country_name" {
  description = "Country name"
  type        = string
  default     = "Germany"
}

variable "tenants" {
  description = "List of tenant IDs for this country"
  type        = list(string)
  default     = ["tenant_delta_gmbh", "tenant_epsilon_ag", "tenant_zeta_holdings"]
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
