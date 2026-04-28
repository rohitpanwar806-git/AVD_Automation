# Quick Reference Guide - AVD Terraform Automation

## Environment Setup

### 1. Azure CLI Login
```bash
az login
az account show  # Verify subscription
```

### 2. Initialize Terraform
```bash
cd terraform/environments/dev
terraform init
```

### 3. Create Variables File
```bash
cp ../../terraform.tfvars.example terraform.tfvars.local
# Edit terraform.tfvars.local with your credentials
```

## Common Operations

### Plan Deployment
```bash
terraform plan -var-file="dev.tfvars"
```

### Apply Changes
```bash
terraform apply -var-file="dev.tfvars"
```

### Destroy Resources
```bash
terraform destroy -var-file="dev.tfvars"
```

### Output Values
```bash
# Show all outputs
terraform output

# Specific output
terraform output -raw session_host_names
```

### Format & Validate
```bash
terraform fmt -recursive  # Format all files
terraform validate        # Validate syntax
```

### State Management
```bash
# Show resources in state
terraform state list

# Show resource details
terraform state show 'module.host_pool.azurerm_virtual_desktop_host_pool.host_pool'

# Backup state
terraform state pull > backup.tfstate

# Remove resource from state (don't destroy in Azure)
terraform state rm 'module.session_hosts.azurerm_windows_virtual_machine.session_host[0]'
```

## Environment Variables (Alternative to tfvars)

```bash
export TF_VAR_admin_username="azureuser"
export TF_VAR_admin_password="SecurePassword123!"
export TF_LOG=DEBUG  # Enable debug logging
```

## Debugging

### Enable Verbose Logging
```bash
export TF_LOG=TRACE
terraform plan -var-file="dev.tfvars"
```

### Inspect State
```bash
terraform show
terraform state show module.host_pool
```

### Check for Drift
```bash
terraform refresh -var-file="dev.tfvars"
terraform plan -var-file="dev.tfvars"  # Will show resource differences
```

## Multi-Environment Workflow

### Switch Between Environments
```bash
# Development
cd terraform/environments/dev
terraform apply -var-file="dev.tfvars"

# Staging
cd ../staging
terraform apply -var-file="staging.tfvars"

# Production
cd ../prod
terraform apply -var-file="prod.tfvars"
```

### Copy Configuration
```bash
# Copy dev config to staging (then modify tfvars)
cp -r terraform/environments/dev terraform/environments/staging
```

## Performance Tuning

### Parallel Operations
```bash
terraform apply -parallelism=10  # More concurrent operations
```

### Skip Remote State Check
```bash
terraform apply -skip-remote-read
```

## Cost Management

### Estimate Costs
```bash
# Use Azure Pricing Calculator
# Or export plan for analysis
terraform plan -var-file="dev.tfvars" -out=tfplan
```

### View Resource Costs in Variables
- See tfvars files for vm_size selections (different costs)
- session_hosts_count determines total VM costs
- Each environment can have different sizing

## Important Resource IDs

After deployment, you'll need:
- **Host Pool ID**: For registering new session hosts
- **Workspace ID**: For assigning user groups
- **App Group ID**: For user assignments
- **Session Host IDs**: For management

```bash
terraform output -json | jq '.host_pool_id.value'
```

## Security Reminders

❌ **NEVER:**
- Commit credentials to git
- Share tfvars files with secrets
- Use weak passwords
- Disable NSG rules unnecessarily

✅ **ALWAYS:**
- Store secrets in Azure Key Vault
- Use long, complex passwords
- Enable encryption at rest
- Review access regularly

## Troubleshooting Quick Links

- **Provider Issues**: Check provider registration with `az provider list --query "[?namespace=='Microsoft.DesktopVirtualization']"`
- **Quota Issues**: Check Azure Portal → Subscriptions → Usage + quotas
- **Network Issues**: Verify NSG rules allow RDP (3389) and WinRM (5985-5986)
- **Image Issues**: Run `az vm image list-skus --location eastus --publisher MicrosoftWindowsDesktop --offer Windows-11`
