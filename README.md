# Azure Landing Zone CI/CD

Terraform-based Azure landing zone that provisions resource groups and networking for `dev` and `prod`, applies Azure Policy assignments, and uses GitHub Actions for plan-and-apply CI/CD.

## What this project creates

- Development and production resource groups in `eastus`
- A virtual network and workload subnet in each environment
- A network security group for each subnet with an inbound deny rule for Internet traffic
- Azure Policy assignment for the `eastus` location
- Azure Policy governance that requires `environment` and `owner` tags
- Separate Terraform state files in Azure Storage for `dev`, `prod`, and governance

## Repository layout

```text
.github/workflows/
  terraform-ci.yml       # Validates and plans dev and prod for pull requests
  terraform-cd.yml       # Deploys dev, previews prod, then deploys prod
config/
  landing-zone.yaml      # Target environments, region, naming, tags, and governance settings
infra/
  environments/
    dev/                 # Development resource group, networking, and policy assignment
    prod/                # Production resource group, networking, and policy assignment
  governance/            # Custom required-tags policy definition and assignments
  modules/
    networking/          # VNet, subnet, NSG, and subnet association
    resource-groups/     # Reusable Azure resource group module
policies/
  required-tags.json     # Deny policy rule requiring environment and owner tags
```

The configuration file documents the intended landing-zone settings. The Terraform environment files are the active deployment definitions.

## Environments

| Environment | Resource group | Virtual network address space | Subnet |
|---|---|---|---|
| dev | `rg-alz-dev-eastus` | `10.10.0.0/16` | `10.10.1.0/24` |
| prod | `rg-alz-prod-eastus` | `10.20.0.0/16` | `10.20.1.0/24` |

Resources use the `eastus` region and the tags `project`, `environment`, `managed_by`, `owner`, and `cost_center`.

## Prerequisites

- Terraform `1.14.3` or newer
- Azure CLI
- An Azure subscription
- Permission to create resource groups and networking resources
- Permission to create Azure Policy definitions and assignments for governance deployments
- A GitHub repository environment for `dev` and `prod`

Terraform state uses Azure Storage with Azure AD authentication:

- Resource group: `rg-alz-tfstate-eastus`
- Storage account: `stalz3890fb8f`
- Container: `tfstate`

Create or update these backend resources and grant the deployment identity access to them before running Terraform.

## GitHub Actions authentication

The workflows authenticate with Azure using OpenID Connect (OIDC). Configure a Microsoft Entra workload identity for GitHub Actions and add these repository secrets:

| Secret | Description |
|---|---|
| `AZURE_CLIENT_ID` | Application or managed identity client ID |
| `AZURE_TENANT_ID` | Microsoft Entra tenant ID |
| `AZURE_SUBSCRIPTION_ID` | Azure subscription ID |

Configure the federated identity to trust the repository and the `main` branch. The workflow also requires GitHub environments named `dev` and `prod`.

## CI/CD behavior

### Pull request validation

The `Terraform CI` workflow runs for pull requests targeting `main`. It:

1. Checks Terraform formatting across `infra`
2. Initializes `dev` and `prod`
3. Runs `terraform validate`
4. Runs `terraform plan` for both environments

### Deployment

The `Terraform CD` workflow runs after a push to `main` when infrastructure or workflow files change. It deploys in this order:

1. Initialize and apply the `dev` plan
2. Run a production plan preview
3. Apply the `prod` plan

Deployments use Terraform plan files and a workflow-level concurrency lock named `terraform-deploy`.

## Run Terraform locally

Sign in to Azure and select the target subscription:

```bash
az login
az account set --subscription "<subscription-id>"
```

Export the subscription ID for provider and variable configuration:

```bash
export ARM_SUBSCRIPTION_ID="<subscription-id>"
export TF_VAR_subscription_id="<subscription-id>"
```

Initialize and validate the development environment:

```bash
terraform -chdir=infra/environments/dev init
terraform -chdir=infra/environments/dev fmt -check
terraform -chdir=infra/environments/dev validate
terraform -chdir=infra/environments/dev plan
```

To apply after reviewing the plan:

```bash
terraform -chdir=infra/environments/dev apply
```

Repeat the commands in `infra/environments/prod` for the production environment.

### Deploy governance

The governance configuration creates a custom policy definition named `alz-required-tags` and assigns the policy to the `dev` and `prod` resource groups. Each environment also receives an Azure built-in policy assignment that allows only `eastus`.

Initialize and plan governance separately:

```bash
export ARM_SUBSCRIPTION_ID="<subscription-id>"
export TF_VAR_subscription_id="<subscription-id>"
terraform -chdir=infra/governance init
terraform -chdir=infra/governance validate
terraform -chdir=infra/governance plan
```

Apply the governance plan only after reviewing it:

```bash
terraform -chdir=infra/governance apply
```

## State and safety

- Environment state is isolated by key: `dev.tfstate`, `prod.tfstate`, and `governance.tfstate`
- GitHub Actions saves and applies plan files for `dev` and `prod`
- Pull requests run plans but do not apply changes
- The `prod` environment is applied only after the `dev` apply and production preview succeed
- Local plans should be reviewed before applying infrastructure changes

Never commit Terraform state, plan files, variable files, credentials, or private keys.
