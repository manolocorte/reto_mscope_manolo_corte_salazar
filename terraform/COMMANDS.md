# Terraform Commands Reference

## Initial Setup

```bash
# Initialize Terraform (run once)
cd terraform/environments/prod
terraform init
```

## Plan and Apply for Full Environment

```bash
# Plan changes
terraform plan -var-file=terraform.tfvars -out=prod.tfplan

# Apply changes
terraform apply prod.tfplan
```

## Deploy Specific Country

```bash
# Spain (1 tenant)
cd countries/es
terraform init
terraform plan -var-file=../../terraform.tfvars
terraform apply

# France (2 tenants)
cd countries/fr
terraform init
terraform plan -var-file=../../terraform.tfvars
terraform apply

# Germany (3 tenants)
cd countries/de
terraform init
terraform plan -var-file=../../terraform.tfvars
terraform apply
```

## Deploy Specific Tenant

```bash
# Deploy Acme Corp (Spain)
cd countries/es/tenants/acme_corp
terraform init
terraform plan -var-file=tenant.tfvars
terraform apply

# Deploy Beta Ltd (France)
cd countries/fr/tenants/beta_ltd
terraform init
terraform plan -var-file=tenant.tfvars
terraform apply

# Deploy Delta GmbH (Germany)
cd countries/de/tenants/delta_gmbh
terraform init
terraform plan -var-file=tenant.tfvars
terraform apply
```

## Blue/Green Deployment

```bash
# Switch to GREEN deployment
terraform apply -var="active_deployment=green"

# Rollback to BLUE
terraform apply -var="active_deployment=blue"
```

## Destroy Resources (Careful!)

```bash
# Destroy specific tenant
cd countries/de/tenants/zeta_holdings
terraform destroy -var-file=tenant.tfvars

# Destroy entire environment (WARNING: DESTRUCTIVE)
cd terraform/environments/prod
terraform destroy -var-file=terraform.tfvars
```

## Workspace Management

```bash
# List workspaces
terraform workspace list

# Create new workspace for staging
terraform workspace new staging

# Switch workspace
terraform workspace select prod
```

## Validation and Formatting

```bash
# Validate configuration
terraform validate

# Format code
terraform fmt -recursive

# Check for security issues (requires tfsec)
tfsec .
```

## State Management

```bash
# Show state
terraform show

# List resources in state
terraform state list

# Import existing resource
terraform import aws_s3_bucket.data_lake financial-classification-data-lake-prod
```

## Variables and Outputs

```bash
# Show outputs
terraform output

# Show specific output
terraform output alb_dns_name

# Show outputs in JSON
terraform output -json
```
