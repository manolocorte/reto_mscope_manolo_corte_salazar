# Terraform Infrastructure Layout - Production Environment

## Directory Structure

```
terraform/
├── environments/
│   ├── prod/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   ├── terraform.tfvars
│   │   ├── backend.tf
│   │   └── countries/
│   │       ├── es/
│   │       │   ├── main.tf
│   │       │   ├── variables.tf
│   │       │   └── tenants/
│   │       │       └── acme_corp/
│   │       │           ├── main.tf
│   │       │           └── tenant.tfvars
│   │       ├── fr/
│   │       │   ├── main.tf
│   │       │   ├── variables.tf
│   │       │   └── tenants/
│   │       │       ├── beta_ltd/
│   │       │       │   ├── main.tf
│   │       │       │   └── tenant.tfvars
│   │       │       └── gamma_sa/
│   │       │           ├── main.tf
│   │       │           └── tenant.tfvars
│   │       └── de/
│   │           ├── main.tf
│   │           ├── variables.tf
│   │           └── tenants/
│   │               ├── delta_gmbh/
│   │               │   ├── main.tf
│   │               │   └── tenant.tfvars
│   │               ├── epsilon_ag/
│   │               │   ├── main.tf
│   │               │   └── tenant.tfvars
│   │               └── zeta_holdings/
│   │                   ├── main.tf
│   │                   └── tenant.tfvars
│   ├── staging/
│   └── dev/
└── modules/
    ├── vpc/
    ├── fargate/
    ├── rds/
    ├── s3/
    ├── cloudfront/
    ├── lambda/
    ├── cognito/
    ├── glue/
    └── monitoring/
```

This structure provides clear separation while maintaining DRY principles through modules.
