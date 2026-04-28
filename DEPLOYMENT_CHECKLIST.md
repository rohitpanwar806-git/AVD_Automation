# AVD Terraform Automation Project - Deployment Checklist

Follow this checklist to deploy AVD environments using this Terraform project.

## Pre-Deployment Setup

### Azure Subscription Prerequisites

- [ ] Azure subscription created and accessible
- [ ] Logged in via Azure CLI: `az login`
- [ ] Correct subscription selected: `az account show`
- [ ] Service Principal or user account with Contributor role
- [ ] (Optional) Active Directory domain available for domain-join

### Required Software

- [ ] Terraform >= 1.3 installed: `terraform version`
- [ ] Azure CLI latest version: `az --version`
- [ ] PowerShell 5.1+ or PowerShell Core: `$PSVersionTable.PSVersion`
- [ ] Git installed (for version control)

### Local Environment

- [ ] Clone/download this repository
- [ ] Navigate to `terraform/environments/dev` (or your target environment)
- [ ] Create `terraform.tfvars.local` from `terraform.tfvars.example`

## Configuration & Planning

### Step 1: Set Up Variables

- [ ] Copy template: `cp ../../terraform.tfvars.example terraform.tfvars.local`
- [ ] Edit `terraform.tfvars.local` with:
  - [ ] `admin_username` - Local admin account name
  - [ ] `admin_password` - Strong, unique password
  - [ ] (Optional) `domain_name` - For domain-joined VMs
  - [ ] (Optional) `domain_user_upn` - Domain admin account
  - [ ] (Optional) `domain_password` - Domain admin password
- [ ] Save file (ensure it's in `.gitignore`)

### Step 2: Register Azure Providers

```bash
az provider register --namespace Microsoft.DesktopVirtualization
az provider register --namespace Microsoft.Compute
az provider register --namespace Microsoft.Network
az provider register --namespace Microsoft.Authorization
```

- [ ] All providers registered (may take 5-10 minutes)
- [ ] Verify: `az provider list --query "[?namespace=='Microsoft.DesktopVirtualization'].registrationState" -o tsv`

### Step 3: Initialize Terraform

```bash
cd terraform/environments/dev
terraform init
```

- [ ] `.terraform/` directory created
- [ ] `.terraform.lock.hcl` created (commit this to version control)
- [ ] No errors in output

### Step 4: Validate Configuration

```bash
terraform validate
terraform fmt -check
```

- [ ] Validation passed
- [ ] Formatting issues resolved (run `terraform fmt` to auto-fix)

### Step 5: Review Plan

```bash
terraform plan -var-file="dev.tfvars"
```

- [ ] Plan output reviewed
- [ ] Resource count matches expectations:
  - [ ] 1 Resource Group
  - [ ] 1 VNet + 1 Subnet + 1 NSG
  - [ ] 1 Host Pool + 1 Workspace
  - [ ] 1 Application Group
  - [ ] Session hosts: {session_hosts_count} VMs + {session_hosts_count} NICs
  - [ ] Extensions for registration and (optional) domain join
- [ ] No error messages in plan
- [ ] Expected costs are acceptable

## Deployment

### Step 6: Apply Configuration

```bash
terraform apply -var-file="dev.tfvars"
```

- [ ] Review apply confirmation message
- [ ] Type `yes` to proceed
- [ ] Deployment in progress...

### Step 7: Monitor Deployment

**Expected Timeline:**
- [ ] 5-10 minutes: Resource groups and networking
- [ ] 10-15 minutes: AVD infrastructure (host pool, workspace)
- [ ] 15-30 minutes: VMs creation
- [ ] 30-40 minutes: DSC registration and domain join (if applicable)

**Monitor in Azure Portal:**
- [ ] Resource group created: `rg-avd-{environment}`
- [ ] VMs visible: `vm-sh01-{environment}`, etc.
- [ ] Host pool showing in Desktop Virtualization
- [ ] Session hosts registering with host pool

### Step 8: Verify Deployment

Once `terraform apply` completes:

```bash
terraform output
```

- [ ] All outputs displayed:
  - [ ] `resource_group_name`
  - [ ] `host_pool_name`
  - [ ] `workspace_name`
  - [ ] `session_host_names`
  - [ ] `session_host_private_ips`

### Step 9: Verify in Azure Portal

1. Navigate to **Resource Groups** → `rg-avd-{environment}`
2. Check resources are created:
   - [ ] Virtual Network
   - [ ] Subnets
   - [ ] Virtual Machines (count matches tfvars)
   - [ ] Network Interfaces
   - [ ] Network Security Group

3. Navigate to **Desktop Virtualization** → **Host Pools**
4. Verify host pool details:
   - [ ] Host pool name matches deployment
   - [ ] Session hosts listed and "Available" status
   - [ ] Load balancing type is "BreadthFirst" (or configured type)

5. Navigate to **Desktop Virtualization** → **Workspaces**
6. Verify workspace:
   - [ ] Workspace created
   - [ ] Application group assigned
   - [ ] Desktop published

## Post-Deployment Configuration

### Step 10: Assign Users

1. Azure Portal → **Desktop Virtualization** → **Application Groups** → Your app group
2. Click **Role assignments** → **+ Add role assignment**
   - [ ] Select "Desktop Virtualization User" role
   - [ ] Assign to Azure AD user or group
   - [ ] Users can now access the workspace

### Step 11: Test Connectivity

1. Users access AVD via:
   - [ ] Windows Desktop client (Remote Desktop app)
   - [ ] Web client: https://client.wvd.microsoft.com
   - [ ] Mobile apps (iOS/Android)

2. Test connection:
   - [ ] User can see workspace
   - [ ] User can connect to session host
   - [ ] Desktop session starts successfully
   - [ ] Basic functionality works (Start menu, File Explorer, etc.)

### Step 12: Configure Monitoring (Optional)

- [ ] Enable diagnostics: Azure Portal → Host Pool → Diagnostics settings
- [ ] Set up alerts for common issues
- [ ] Configure Log Analytics workspace for usage insights

## Multi-Environment Deployment

### Deploy to Staging

```bash
cd ../staging
terraform init
terraform plan -var-file="staging.tfvars"
terraform apply -var-file="staging.tfvars"
```

- [ ] Staging environment deployed
- [ ] Resources scaled to staging specs (2 session hosts)

### Deploy to Production

```bash
cd ../prod
terraform init
terraform plan -var-file="prod.tfvars"
terraform apply -var-file="prod.tfvars"
```

- [ ] Production environment deployed
- [ ] Resources scaled to production specs (4 session hosts)
- [ ] Additional monitoring/backup configured (manual)

## Maintenance & Updates

### Regular Tasks

- [ ] Weekly: Monitor host pool capacity
- [ ] Monthly: Review costs and resource utilization
- [ ] Quarterly: Update VM images to latest patches
- [ ] As-needed: Scale session hosts based on demand

### Scaling Session Hosts

To add more VMs:

```bash
terraform apply -var-file="dev.tfvars" -var="session_hosts_count=3"
```

- [ ] New VMs created
- [ ] Auto-registered with host pool
- [ ] (If applicable) Domain-joined

To remove VMs:

```bash
# Edit dev.tfvars to reduce session_hosts_count
terraform plan -var-file="dev.tfvars"  # Review what will be deleted
terraform apply -var-file="dev.tfvars"
```

- [ ] VMs destroyed
- [ ] Associated resources cleaned up

## Troubleshooting

### VMs Not Registering with Host Pool

- [ ] Check DSC extension status: Azure Portal → VM → Extensions
- [ ] Verify host pool token not expired (regenerate in Azure Portal if needed)
- [ ] Check VM networking (connectivity to registration service)

### Users Can't Connect

- [ ] Verify role assignment: Desktop Virtualization User
- [ ] Check NSG allows RDP (port 3389)
- [ ] Verify workspace and app group association
- [ ] Test with different client (web, desktop, mobile)

### Deployment Failed

- [ ] Review error message in Terraform output
- [ ] Check Azure Portal for resource-specific errors
- [ ] Verify subscription quotas: Portal → Subscriptions → Usage + quotas
- [ ] Enable debug logging: `export TF_LOG=DEBUG`
- [ ] Run `terraform plan` again to see current state

### Too Slow / Timeouts

- [ ] Check Azure subscription rate limits: `az account get-access-token`
- [ ] Reduce parallelism: `terraform apply -parallelism=2`
- [ ] Wait for previous operations to complete
- [ ] Increase timeouts in provider configuration

## Cleanup & Destruction

### Remove Specific Environment

```bash
cd terraform/environments/{env}
terraform destroy -var-file="{env}.tfvars"
```

- [ ] Review destruction plan
- [ ] Type `yes` to confirm
- [ ] All resources deleted from Azure
- [ ] Resource group still exists (manually delete if needed)

### Complete Cleanup

```bash
# Repeat for each environment: dev, staging, prod
terraform destroy -var-file="{env}.tfvars"
```

- [ ] All environments destroyed
- [ ] Resource groups remain (manual cleanup needed)
- [ ] Costs eliminated

## Documentation

- [ ] README.md - Comprehensive guide
- [ ] DEPLOYMENT_GUIDE.md - Quick reference
- [ ] ADVANCED_CONFIG.md - Advanced customization examples
- [ ] AGENTS.md - AI agent guidance
- [ ] This checklist - Step-by-step instructions

---

**Deployment Status**: ☐ Not Started | ☑ In Progress | ☐ Complete | ☐ Maintenance

**Date Started**: ________________

**Date Completed**: ________________

**Deployed By**: ________________

**Notes**:
