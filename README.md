# Reto Técnico - Arquitectura de Plataforma Financiera Multi-Tenant

**Autor:** Manolo Corte Salazar  
**Propósito:** Repositorio demostrativo no funcional para prueba técnica

---

## ⚠️ Aviso Importante

Este repositorio contiene **documentación y código demostrativo únicamente**. No está destinado a ser ejecutado en producción y sirve como ejemplo de diseño arquitectónico e implementación de infraestructura como código (IaC).

---

## 📋 Descripción del Problema

Se requiere diseñar una arquitectura escalable para una plataforma de clasificación y calificación financiera que debe:

- **Expandirse de 1 a 4 países** (incremento del 400% en volumen de datos)
- **Operar exclusivamente en AWS**
- **Mantener un presupuesto anual de 100.000€**
- **Resolver problemas críticos actuales:**
  - QA manual ineficiente
  - Bugs recurrentes en producción
  - Falta de fiabilidad percibida por clientes
  - Ausencia de CI/CD y pruebas automatizadas
  - Baja observabilidad del sistema

---

## 📁 Estructura del Repositorio

```
reto_mscope_manolo_corte_salazar/
├── README.md                                    # Este archivo
├── LICENSE                                      # Licencia del proyecto
├── 00_architecture_overview.md                 # Diagrama de arquitectura general (Mermaid)
├── 06_deployment_strategy.md                   # Estrategia de despliegue Blue/Green
├── 07_observability_debuggability.md           # Observabilidad y trazabilidad
├── 08_platform_evolution.md                    # Evolución de plataforma (EC2 → Fargate)
├── 09_data_multitenancy.md                     # Modelo de datos multi-tenant
├── 10_security_identity.md                     # Seguridad e identidad (Keycloak/Cognito)
├── 11_testing_strategy.md                      # Estrategia de testing pragmática
├── 12_scaling_failure_scenarios.md             # Escenarios de escalado y fallos
├── 13_cost_considerations.md                   # Análisis de costos detallado
├── 14_future_evolution.md                      # Roadmap de evolución futura
└── terraform/                                   # Infraestructura como código
    ├── README.md                               # Estructura de directorios Terraform
    ├── COMMANDS.md                             # Comandos de despliegue
    └── environments/
        └── prod/
            ├── main.tf                         # Recursos principales AWS
            ├── variables.tf                    # Variables de configuración
            ├── terraform.tfvars                # Valores de variables
            ├── backend.tf                      # Backend S3 para estado
            ├── outputs.tf                      # Outputs de infraestructura
            └── countries/
                ├── es/                         # España (1 tenant)
                │   └── tenants/
                │       └── acme_corp/
                ├── fr/                         # Francia (2 tenants)
                │   └── tenants/
                │       ├── beta_ltd/
                │       └── gamma_sa/
                └── de/                         # Alemania (3 tenants)
                    └── tenants/
                        ├── delta_gmbh/
                        ├── epsilon_ag/
                        └── zeta_holdings/
```

---

## 🏗️ Arquitectura Propuesta

### Principios de Diseño

1. **Servicios Gestionados Primero**: Priorizar AWS Fargate, RDS, Lambda, Glue sobre EC2/EKS para reducir carga operativa
2. **Aislamiento Lógico**: Multi-tenancy mediante Row-Level Security (RLS) y prefijos S3, no duplicación física
3. **Observabilidad desde el Día 1**: Logs estructurados JSON, correlation IDs, CloudWatch + S3 archive
4. **Despliegues Seguros**: Blue/Green deployment con rollback automático vía ALB
5. **Testing Invertido**: Priorizar smoke tests y E2E sobre cobertura unitaria exhaustiva

### Stack Tecnológico

| Componente | Servicio AWS | Justificación |
|------------|--------------|---------------|
| **Frontend** | S3 + CloudFront | Serverless, CDN global, bajo costo |
| **Backend** | Fargate ARM (Graviton2) | Auto-scaling sin gestión de nodos, 20% ahorro vs x86 |
| **Base de Datos** | RDS PostgreSQL Multi-AZ | RLS para multi-tenancy, alta disponibilidad |
| **Identidad** | Cognito (o Keycloak) | JWT con tenant_id, integración RLS |
| **ML Inference** | Lambda ARM + ONNX | Serverless, escalado automático |
| **Vector Search** | OpenSearch | Búsqueda semántica de embeddings |
| **ETL** | AWS Glue | PySpark serverless, escalado automático |
| **Logs** | CloudWatch + S3 | 30 días activo, 7 años archivo glaciar |
| **CI/CD** | CodePipeline + CodeBuild | Blue/Green integrado, approval gates |

### Modelo Multi-Tenant

```
RDS PostgreSQL:
├── Row-Level Security (RLS)
│   ├── SET app.tenant_id = 'tenant_acme_corp'
│   └── Filtrado automático por tenant_id
├── Particionamiento por país
│   └── PARTITION BY LIST (country_code)
└── Backups Multi-AZ

S3 Data Lake:
└── Prefijos lógicos
    ├── raw/tenant=X/country=Y/year=Z/
    └── processed/tenant=X/country=Y/
```

---

## 💰 Análisis de Costos

**Presupuesto:** 100.000€/año  
**Costo Propuesto:** ~15.876€/año (16% del presupuesto)

---

## 🚀 Infraestructura como Código (Terraform)

### Configuración Demostrativa

El directorio `terraform/` contiene una estructura completa (no funcional) que demuestra:

- **3 países:** España, Francia, Alemania
- **6 tenants totales:**
  - ES: Acme Corporation (10k clasificaciones/día)
  - FR: Beta Ltd (5k), Gamma SA (8k)
  - DE: Delta GmbH (12k), Epsilon AG (7k), Zeta Holdings (15k)

### Recursos Principales Definidos

```hcl
# Compute
- ECS Cluster con Fargate ARM
- Blue/Green Target Groups en ALB
- Auto-scaling basado en CPU (70% target)

# Data Layer
- RDS PostgreSQL Multi-AZ (db.r6g.large)
- S3 buckets (data lake, models, logs)
- OpenSearch cluster (t3.small.search)

# Security
- Cognito User Pools con custom attributes
- Security Groups (ALB → Backend → RDS)
- Secrets Manager (DB password, JWT secret)

# Observability
- CloudWatch Log Groups (retention 30 días)
- DynamoDB audit tables por país
- SNS topics para alertas
```

### Comandos de Ejemplo

```bash
# Inicializar entorno
cd terraform/environments/prod
terraform init

# Plan de infraestructura completa
terraform plan -var-file=terraform.tfvars

# Desplegar país específico
cd countries/es
terraform apply

# Desplegar tenant individual
cd tenants/acme_corp
terraform apply -var-file=tenant.tfvars

# Cambio Blue/Green
terraform apply -var="active_deployment=green"
```

Ver [terraform/COMMANDS.md](terraform/COMMANDS.md) para guía completa.

---


