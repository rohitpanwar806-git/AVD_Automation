# AVD Automation with Terraform

This repository contains Infrastructure as Code (IaC) using Terraform to automate the deployment of Azure Virtual Desktop (AVD) environments. The project supports multiple environments (dev, staging, prod) and provides a modular, scalable architecture.

## 📋 Table of Contents

- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Quick Start](#quick-start)
- [Configuration](#configuration)
- [Deployment](#deployment)
- [Modules](#modules)
- [Troubleshooting](#troubleshooting)

## 📦 Prerequisites

### Required Tools

- **Terraform**: >= 1.3 ([Installation Guide](https://learn.hashicorp.com/terraform/getting-started/install))
- **Azure CLI**: Latest version ([Installation Guide](https://docs.microsoft.com/cli/azure/install-azure-cli))
- **PowerShell**: 5.1+ (for Windows) or PowerShell Core

### Azure Requirements

- Active Azure subscription with sufficient permissions
- Service Principal or user account with contributor access to create:
  - Resource Groups
  - Virtual Networks and Subnets
  - Virtual Machines
  - AVD resources (Host Pools, Workspaces, Application Groups)
- (Optional) Active Directory domain for domain-joined VMs

### Local Machine Setup

```bash
# Login to Azure
az login

# Set your subscription
az account set --subscription "Your Subscription ID"

# Verify Terraform installation
terraform version
```

## 📁 Project Structure

```
terraform/
├── terraform.tf                 # Root provider configuration
├── main.tf                      # Root module orchestration
├── variables.tf                 # Root variables
├── outputs.tf                   # Root outputs
├── modules/
│   ├── network/                 # VNet, Subnet, NSG configuration
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── host_pool/              # AVD Host Pool configuration
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── workspace/              # AVD Workspace configuration
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── application_group/      # AVD Application Group configuration
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── session_host/           # Session Host VM configuration
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── environments/               # Environment-specific configurations
    ├── dev/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── dev.tfvars
    ├── staging/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── staging.tfvars
    └── prod/
        ├── main.tf
        ├── variables.tf
        └── prod.tfvars
```

## 🚀 Quick Start

### 1. Initialize Terraform

```bash
# Navigate to the environment directory
cd terraform/environments/dev

# Initialize Terraform (download providers and modules)
terraform init
```

### 2. Set Variables

Create a `terraform.tfvars.local` file (or set environment variables):

```hcl
# terraform.tfvars.local
admin_username  = "azureuser"
admin_password  = "YourSecurePassword123!"
domain_name     = ""  # Leave empty if not using domain join
domain_user_upn = ""
domain_password = ""
```

**Alternative: Use environment variables**

```bash
export TF_VAR_admin_username="azureuser"
export TF_VAR_admin_password="YourSecurePassword123!"
```

### 3. Validate Configuration

```bash
terraform validate
terraform fmt -check
```

### 4. Review Plan

```bash
terraform plan -var-file="dev.tfvars"
```

### 5. Apply Configuration

```bash
terraform apply -var-file="dev.tfvars"
```

## ⚙️ Configuration

### Environment Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `environment` | string | - | Environment name (dev, staging, prod) |
| `location` | string | eastus | Azure region |
| `resource_group_name` | string | - | Resource group name |
| `host_pool_name` | string | - | AVD host pool name |
| `workspace_name` | string | - | AVD workspace name |
| `app_group_name` | string | - | Application group name |
| `session_hosts_count` | number | 1 | Number of session host VMs |
| `vm_size` | string | Standard_B2s | VM SKU size |
| `admin_username` | string | - | Local admin username |
| `admin_password` | string | - | Local admin password |
| `domain_name` | string | "" | AD domain name (optional) |
| `domain_user_upn` | string | "" | Domain user UPN (optional) |
| `domain_password` | string | "" | Domain user password (optional) |

### VM Image Options

The project uses Windows 11 Multi-session from Azure Marketplace by default:

- **Publisher**: MicrosoftWindowsDesktop
- **Offer**: Windows-11
- **SKU**: win11-22h2-avd (or other available SKUs)

For other options:

```hcl
# Windows Server 2022
image_publisher = "MicrosoftWindowsServer"
image_offer     = "WindowsServer"
image_sku       = "2022-datacenter"

# Windows 10
image_publisher = "MicrosoftWindowsDesktop"
image_offer     = "Windows-10"
image_sku       = "21h2-entn-g2"
```

## 🔧 Deployment

### Deploying to Different Environments

**Development**

```bash
cd terraform/environments/dev
terraform init
terraform plan -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars"
```

**Staging**

```bash
cd terraform/environments/staging
terraform init
terraform plan -var-file="staging.tfvars"
terraform apply -var-file="staging.tfvars"
```

**Production**

```bash
cd terraform/environments/prod
terraform init
terraform plan -var-file="prod.tfvars"
terraform apply -var-file="prod.tfvars"
```

### Remote State Management

For team collaboration, configure remote state in Azure Storage:

```hcl
# In terraform.tf
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "stterraformstate"
    container_name       = "tfstate"
    key                  = "avd-dev.tfstate"
  }
}
```

**Create the storage account:**

```bash
az group create -n rg-terraform-state -l eastus

az storage account create \
  -n stterraformstate \
  -g rg-terraform-state \
  -l eastus \
  --sku Standard_LRS

az storage container create \
  -n tfstate \
  --account-name stterraformstate
```

### Destroy Infrastructure

```bash
# Review what will be destroyed
terraform plan -destroy -var-file="dev.tfvars"

# Destroy resources
terraform destroy -var-file="dev.tfvars"
```

## 📦 Modules

### Network Module

Configures:
- Virtual Network (VNet) with custom address space
- Subnet for session hosts
- Network Security Group (NSG) with RDP and WinRM rules

**Resources:**
- `azurerm_virtual_network`
- `azurerm_subnet`
- `azurerm_network_security_group`

### Host Pool Module

Configures:
- AVD Host Pool with Pooled type
- Breadth-first load balancing
- Registration token generation

**Resources:**
- `azurerm_virtual_desktop_host_pool`
- `azurerm_virtual_desktop_host_pool_registration_info`

### Workspace Module

Configures:
- AVD Workspace

**Resources:**
- `azurerm_virtual_desktop_workspace`

### Application Group Module

Configures:
- Desktop Application Group
- Workspace association

**Resources:**
- `azurerm_virtual_desktop_application_group`
- `azurerm_virtual_desktop_workspace_application_group_association`

### Session Host Module

Configures:
- Session host VMs with custom image
- Network interfaces
- Automatic registration with host pool via DSC extension
- (Optional) Domain join via extension

**Resources:**
- `azurerm_network_interface`
- `azurerm_windows_virtual_machine`
- `azurerm_virtual_machine_extension` (DSC + Domain Join)

## 🔐 Security Considerations

1. **Store sensitive values securely:**
   - Never commit `terraform.tfvars.local` or `.tfvars` containing secrets
   - Use Azure Key Vault for production secrets
   - Use GitHub Secrets for CI/CD pipelines

2. **Network Security:**
   - Restrict RDP access by source IP in NSG rules
   - Use VPN or Bastion host for remote access
   - Enable network flow logging

3. **VM Security:**
   - Use strong, unique admin passwords
   - Enable Windows Defender and keep Windows updated
   - Consider using managed identities for Azure access

4. **Remote State:**
   - Enable storage account encryption
   - Restrict access via firewall rules
   - Use managed identity authentication

## 📊 Outputs

After deployment, Terraform outputs important resource IDs and names:

```bash
terraform output

# Get specific output
terraform output host_pool_name
terraform output session_host_names
```

## 🐛 Troubleshooting

### Common Issues

**1. Provider Registration Errors**

```bash
# Register required providers
az provider register --namespace Microsoft.Compute
az provider register --namespace Microsoft.DesktopVirtualization
az provider register --namespace Microsoft.Network
```

**2. Image Not Found**

```bash
# List available images
az vm image list --publisher MicrosoftWindowsDesktop --offer Windows-11 --all

# Update image SKU in tfvars
image_sku = "win11-23h2-avd"
```

**3. Insufficient Quota**

Check your subscription quotas in Azure Portal:
- Virtual machines
- vCPUs
- Storage accounts

**4. Domain Join Failures**

- Verify domain name and UPN format
- Ensure network connectivity to domain controllers
- Check VPN connectivity if using site-to-site

**5. State Lock**

```bash
# If stuck in locked state
terraform force-unlock <LOCK_ID>
```

## 📚 Additional Resources

- [Azure AVD Documentation](https://docs.microsoft.com/azure/virtual-desktop/)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [AVD Best Practices](https://docs.microsoft.com/azure/virtual-desktop/security-best-practices)

## 📝 Contributing

1. Create a feature branch
2. Make your changes
3. Validate with `terraform validate` and `terraform fmt`
4. Submit a pull request

## 📄 License

This project is licensed under the MIT License.

---

**Last Updated**: April 2026
