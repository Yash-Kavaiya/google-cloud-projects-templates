# Google Cloud Projects Templates

Production-ready Terraform templates for deploying Google Cloud services, starting with Dialogflow CX.

## Dialogflow CX Agent Deployment

This repository contains comprehensive Terraform modules and environment configurations for deploying Dialogflow CX agents on Google Cloud Platform.

### Features

- **Production-Ready Modules**: Complete Terraform modules for all Dialogflow CX resources
- **Multi-Environment Support**: Pre-configured setups for dev, staging, and production
- **Security Best Practices**: IAM controls, audit logging, consent-based redaction
- **Enterprise Features**: Monitoring, alerting, BigQuery analytics, webhook HA
- **Compliance Ready**: GDPR support with consent-based redaction, audio export for auditing

## Repository Structure

```
.
├── modules/
│   ├── dialogflow-cx-agent/        # Core agent module
│   ├── dialogflow-cx-intent/       # Intent management
│   ├── dialogflow-cx-flow/         # Conversation flows
│   ├── dialogflow-cx-page/         # Page configurations
│   ├── dialogflow-cx-webhook/      # Webhook integrations
│   └── dialogflow-cx-environment/  # Environment management
├── environments/
│   ├── dev/                        # Development configuration
│   ├── staging/                    # Staging/QA configuration
│   └── prod/                       # Production configuration
└── README.md
```

## Quick Start

### Prerequisites

1. **Google Cloud Project** with billing enabled
2. **Terraform** >= 1.3.0 installed
3. **Google Cloud SDK** (`gcloud`) authenticated
4. Required IAM permissions:
   - `roles/dialogflow.admin`
   - `roles/iam.serviceAccountAdmin`
   - `roles/resourcemanager.projectIamAdmin`

### Deploy Development Environment

```bash
# Navigate to dev environment
cd environments/dev

# Copy and configure variables
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your project details

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Deploy
terraform apply
```

### Deploy Production Environment

```bash
# Navigate to prod environment
cd environments/prod

# Configure variables (use Secret Manager for sensitive values)
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with production values

# Configure remote state backend in versions.tf
# Uncomment and set your GCS bucket

# Initialize and deploy
terraform init
terraform plan
terraform apply
```

## Module Reference

### dialogflow-cx-agent

The core module for creating Dialogflow CX agents.

```hcl
module "dialogflow_agent" {
  source = "./modules/dialogflow-cx-agent"

  project_id            = "my-gcp-project"
  location              = "us-central1"
  environment           = "prod"
  agent_name            = "customer-support-agent"
  default_language_code = "en"
  time_zone             = "America/New_York"

  # Features
  enable_stackdriver_logging = true
  enable_spell_correction    = true
  enable_speech_adaptation   = true

  # Multi-language support
  supported_language_codes = ["es", "fr", "de"]

  # Security
  security_settings_id = "projects/.../securitySettings/..."

  # IAM
  dialogflow_admin_members  = ["group:admins@example.com"]
  dialogflow_client_members = ["serviceAccount:app@project.iam.gserviceaccount.com"]
}
```

#### Key Variables

| Variable | Description | Required |
|----------|-------------|----------|
| `project_id` | GCP project ID | Yes |
| `location` | Dialogflow CX region | Yes |
| `default_language_code` | Default language (e.g., "en") | Yes |
| `environment` | Environment name (dev/staging/prod) | No |
| `enable_stackdriver_logging` | Enable Cloud Logging | No |
| `security_settings_id` | Security settings reference | No |

### dialogflow-cx-intent

Module for creating and managing intents with training phrases.

```hcl
module "order_status_intent" {
  source = "./modules/dialogflow-cx-intent"

  agent_id     = module.dialogflow_agent.agent_name
  display_name = "order.status"
  description  = "Intent for checking order status"

  training_phrases = [
    { parts = [{ text = "Where is my order?" }] },
    { parts = [{ text = "Check order status" }] },
    { parts = [
      { text = "Order number " },
      { text = "12345", parameter_id = "order_number" }
    ]}
  ]

  parameters = [
    {
      id          = "order_number"
      entity_type = "projects/-/locations/-/agents/-/entityTypes/sys.number"
      is_list     = false
    }
  ]
}
```

### dialogflow-cx-flow

Module for creating conversation flows with NLU settings and event handlers.

```hcl
module "main_flow" {
  source = "./modules/dialogflow-cx-flow"

  agent_id     = module.dialogflow_agent.agent_name
  display_name = "Main Flow"

  nlu_settings = {
    model_type               = "MODEL_TYPE_ADVANCED"
    classification_threshold = 0.3
    model_training_mode      = "MODEL_TRAINING_MODE_AUTOMATIC"
  }

  event_handlers = [
    {
      event = "sys.no-match-default"
      trigger_fulfillment = {
        messages = [
          { text = { text = ["I didn't understand. Can you rephrase?"] } }
        ]
      }
    }
  ]
}
```

### dialogflow-cx-webhook

Module for webhook integrations with support for authentication.

```hcl
module "backend_webhook" {
  source = "./modules/dialogflow-cx-webhook"

  agent_id     = module.dialogflow_agent.agent_name
  display_name = "Backend API"
  timeout      = "10s"

  generic_web_service = {
    uri = "https://api.example.com/dialogflow/webhook"
    request_headers = {
      "X-API-Version" = "v1"
    }

    # OAuth authentication
    oauth_config = {
      client_id      = var.oauth_client_id
      client_secret  = var.oauth_client_secret
      token_endpoint = "https://auth.example.com/oauth/token"
    }
  }
}
```

### dialogflow-cx-environment

Module for managing deployment environments and test cases.

```hcl
module "production_environment" {
  source = "./modules/dialogflow-cx-environment"

  agent_id     = module.dialogflow_agent.agent_name
  display_name = "Production"
  description  = "Production deployment environment"

  # Deploy specific versions
  version_configs = [
    { version = "projects/.../flows/.../versions/1" }
  ]

  # Test cases for CI/CD
  test_cases = [
    {
      display_name = "Smoke Test"
      tags         = ["critical", "smoke"]
      conversation_turns = [
        {
          user_input = {
            input = { text = { text = "Hello" }, language_code = "en" }
          }
        }
      ]
    }
  ]
}
```

## Environment Configurations

### Development (`environments/dev/`)

- Full logging enabled
- Answer feedback collection
- Sample intents and flows included
- Broader IAM access for testing

### Staging (`environments/staging/`)

- Production-like configuration
- Integration testing webhooks
- Continuous testing enabled
- QA-focused test cases

### Production (`environments/prod/`)

- Security settings enforced
- Monitoring and alerting
- High-availability webhooks
- Audit logging to GCS
- BigQuery analytics export
- Strict IAM controls

## Best Practices

### Security

1. **Always use Security Settings in production** - Configure data retention, DLP, and access controls
2. **Enable consent-based redaction** for GDPR/CCPA compliance
3. **Use service accounts** with minimal required permissions
4. **Store secrets in Secret Manager** - Never commit credentials to version control

### Deployment

1. **Use remote state** - Configure GCS backend for production
2. **Deploy to staging first** - Always test changes before production
3. **Use specific flow versions** - Don't deploy draft versions to production
4. **Enable continuous testing** - Catch regressions early

### Monitoring

1. **Enable Cloud Logging** for all environments
2. **Set up alerting** for error rates and latency
3. **Export to BigQuery** for conversation analytics
4. **Configure audit logs** for compliance

## Supported Regions

| Region | Location Code |
|--------|--------------|
| Global | `global` |
| US Central | `us-central1` |
| US East | `us-east1` |
| US West | `us-west1` |
| Europe West 1 | `europe-west1` |
| Europe West 2 | `europe-west2` |
| Europe West 3 | `europe-west3` |
| Asia Northeast | `asia-northeast1` |
| Asia Southeast | `asia-southeast1` |
| Australia Southeast | `australia-southeast1` |

## CI/CD Integration

### GitHub Actions Example

```yaml
name: Deploy Dialogflow CX

on:
  push:
    branches: [main]
    paths:
      - 'environments/prod/**'

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.6.0

      - uses: google-github-actions/auth@v2
        with:
          workload_identity_provider: ${{ secrets.WIF_PROVIDER }}
          service_account: ${{ secrets.SA_EMAIL }}

      - name: Terraform Init
        working-directory: environments/prod
        run: terraform init

      - name: Terraform Plan
        working-directory: environments/prod
        run: terraform plan -out=tfplan

      - name: Terraform Apply
        working-directory: environments/prod
        run: terraform apply -auto-approve tfplan
```

## Troubleshooting

### Common Issues

**API Not Enabled**
```
Error: Error creating Agent: googleapi: Error 403: Dialogflow API has not been used
```
Solution: The module enables APIs by default. If disabled, run:
```bash
gcloud services enable dialogflow.googleapis.com
```

**Permission Denied**
```
Error: Error creating Agent: googleapi: Error 403: Permission denied
```
Solution: Ensure your account has `roles/dialogflow.admin` on the project.

**Invalid Region**
```
Error: Location must be a valid Dialogflow CX region
```
Solution: Use one of the supported regions listed above.

## Resources

- [Dialogflow CX Documentation](https://cloud.google.com/dialogflow/cx/docs)
- [Terraform Google Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
- [Dialogflow CX API Reference](https://cloud.google.com/dialogflow/cx/docs/reference/rest)

## License

Apache 2.0 - See [LICENSE](LICENSE) for details.
