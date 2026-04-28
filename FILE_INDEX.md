# AVD Automation Project - Complete File Index

This index lists every file in the AVD Automation project with descriptions, location, and recommended usage.

---

## 📑 Documentation Files (Start Here!)

Located at repository root level.

| File | Purpose | When to Read | Audience |
|------|---------|--------------|----------|
| **PROJECT_SUMMARY.md** | High-level overview of entire project, deliverables, and statistics | First - to understand what was delivered | Everyone |
| **README.md** | Original project readme | Optional | Optional |
| **AGENTS.md** | Comprehensive guide for AI agents and developers working with the codebase | When making code changes or debugging | Developers, AI Agents |
| **DEPLOYMENT_GUIDE.md** | Quick reference for common operations and troubleshooting | During operations, before deployment | Operators |
| **DEPLOYMENT_CHECKLIST.md** | Step-by-step checklist for first-time deployment | During initial deployment | Operators |
| **ADVANCED_CONFIG.md** | Examples of advanced Terraform customizations | When customizing beyond defaults | Advanced Users, Engineers |

---

## 🔧 Core Terraform Configuration

Located in `terraform/` directory. These files define the AVD infrastructure.

### Root Level (Entry Point)

| File | Purpose | Key Content |
|------|---------|-------------|
| `terraform/terraform.tf` | Provider configuration and version requirements | Azure provider setup, required versions, remote state template |
| `terraform/main.tf` | Root module orchestration | Calls all sub-modules, creates resource group |
| `terraform/variables.tf` | All input variables with validation | Variables for AVD naming, sizing, authentication, networking |
| `terraform/outputs.tf` | Exported values for users | Resource IDs, names, IP addresses |
| `terraform/README.md` | Comprehensive user guide | Full documentation of features, usage, troubleshooting |
| `terraform/.gitignore` | Version control ignore rules | Prevents accidental credential commits |
| `terraform/terraform.tfvars.example` | Credentials configuration template | Template for local credentials file |

---

## 📦 Terraform Modules

Located in `terraform/modules/`. Each module is self-contained with `variables.tf`, `main.tf`, and `outputs.tf`.

### Network Module (`modules/network/`)
Configures virtual networking infrastructure.

| File | Purpose |
|------|---------|
| `main.tf` | Creates VNet, subnet, NSG with RDP/WinRM rules |
| `variables.tf` | Takes address space, subnet prefix, environment |
| `outputs.tf` | Exports VNet ID, subnet ID, NSG ID |

**Creates:** Virtual Network, Subnet, Network Security Group

### Host Pool Module (`modules/host_pool/`)
Configures Azure Virtual Desktop host pool.

| File | Purpose |
|------|---------|
| `main.tf` | Creates host pool, registration token with 7-day rotation |
| `variables.tf` | Takes host pool name, type, load balancer type |
| `outputs.tf` | Exports host pool ID, name, registration token |

**Creates:** Host Pool, Registration Info

### Workspace Module (`modules/workspace/`)
Configures Azure Virtual Desktop workspace.

| File | Purpose |
|------|---------|
| `main.tf` | Creates AVD workspace |
| `variables.tf` | Takes workspace name, friendly name |
| `outputs.tf` | Exports workspace ID, name |

**Creates:** Workspace

### Application Group Module (`modules/application_group/`)
Configures application group and workspace binding.

| File | Purpose |
|------|---------|
| `main.tf` | Creates desktop app group, associates with workspace |
| `variables.tf` | Takes app group name, host pool ID, workspace ID |
| `outputs.tf` | Exports app group ID, name |

**Creates:** Application Group, Workspace Association

### Session Host Module (`modules/session_host/`)
Configures session host VMs with auto-registration.

| File | Purpose |
|------|---------|
| `main.tf` | Creates NICs, VMs, DSC registration extension, optional domain join |
| `variables.tf` | Takes VM count, size, image details, credentials, domain info |
| `outputs.tf` | Exports VM IDs, names, private IPs |

**Creates:** Network Interfaces, Virtual Machines, DSC Extensions, Domain Join Extensions

---

## 🌍 Environment Configurations

Located in `terraform/environments/{environment}/`. Each environment has identical structure with different values.

### Development Environment (`environments/dev/`)

| File | Purpose | Key Values |
|------|---------|-----------|
| `main.tf` | Calls root module with dev settings | Default orchestration template |
| `variables.tf` | Environment variables (all pass-through) | Template variable declarations |
| `dev.tfvars` | Dev environment specific values | **1 session host, Standard_B2s, dev-specific naming** |

**Deploys:** Quick iteration environment, minimal resources, fast deployment

### Staging Environment (`environments/staging/`)

| File | Purpose | Key Values |
|------|---------|-----------|
| `main.tf` | Calls root module with staging settings | Default orchestration template |
| `variables.tf` | Environment variables (all pass-through) | Template variable declarations |
| `staging.tfvars` | Staging environment specific values | **2 session hosts, Standard_B2ms, staging-specific naming** |

**Deploys:** Realistic test environment, moderate resource allocation

### Production Environment (`environments/prod/`)

| File | Purpose | Key Values |
|------|---------|-----------|
| `main.tf` | Calls root module with prod settings | Default orchestration template |
| `variables.tf` | Environment variables (all pass-through) | Template variable declarations |
| `prod.tfvars` | Production environment specific values | **4 session hosts, Standard_D2s_v3, prod-specific naming** |

**Deploys:** Production-grade environment, full resource allocation

---

## 🗂️ Complete Directory Tree

```
AVD_Automation/
├── README                              # Original project readme
├── PROJECT_SUMMARY.md                  # 📌 START HERE - Project overview
├── AGENTS.md                           # AI agent guidance and conventions
├── DEPLOYMENT_GUIDE.md                 # Quick reference for operations
├── DEPLOYMENT_CHECKLIST.md             # Step-by-step deployment guide
├── ADVANCED_CONFIG.md                  # Advanced customization examples
│
└── terraform/                          # Main Terraform directory
    ├── terraform.tf                    # Provider configuration
    ├── main.tf                         # Root orchestration
    ├── variables.tf                    # Input variables
    ├── outputs.tf                      # Output values
    ├── README.md                       # Comprehensive guide
    ├── .gitignore                      # Git ignore rules
    ├── terraform.tfvars.example        # Credentials template
    │
    ├── modules/                        # Terraform modules
    │   ├── network/
    │   │   ├── main.tf
    │   │   ├── variables.tf
    │   │   └── outputs.tf
    │   │
    │   ├── host_pool/
    │   │   ├── main.tf
    │   │   ├── variables.tf
    │   │   └── outputs.tf
    │   │
    │   ├── workspace/
    │   │   ├── main.tf
    │   │   ├── variables.tf
    │   │   └── outputs.tf
    │   │
    │   ├── application_group/
    │   │   ├── main.tf
    │   │   ├── variables.tf
    │   │   └── outputs.tf
    │   │
    │   └── session_host/
    │       ├── main.tf
    │       ├── variables.tf
    │       └── outputs.tf
    │
    └── environments/                   # Environment-specific configs
        ├── dev/
        │   ├── main.tf
        │   ├── variables.tf
        │   └── dev.tfvars
        │
        ├── staging/
        │   ├── main.tf
        │   ├── variables.tf
        │   └── staging.tfvars
        │
        └── prod/
            ├── main.tf
            ├── variables.tf
            └── prod.tfvars
```

---

## 🚀 Navigation Guide

### By Task

**"I need to deploy AVD now"**
1. Read: [DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md) - Complete step-by-step guide
2. Reference: [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) - Quick reference for commands
3. When stuck: [terraform/README.md](terraform/README.md#-troubleshooting) - Troubleshooting

**"I need to understand the architecture"**
1. Read: [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md) - Project overview
2. Deep dive: [terraform/README.md](terraform/README.md#-modules) - Module descriptions
3. Code review: `terraform/modules/*/main.tf` - See actual resources

**"I want to customize the deployment"**
1. Review: [ADVANCED_CONFIG.md](ADVANCED_CONFIG.md) - Customization examples
2. Modify: `terraform/environments/{env}/{env}.tfvars` - Change variables
3. Code: `terraform/modules/*/main.tf` - Edit resources directly

**"I'm an AI agent working on this code"**
1. Read: [AGENTS.md](AGENTS.md) - Complete guidance
2. Study: `terraform/modules/*/` - Understand module patterns
3. Reference: [ADVANCED_CONFIG.md](ADVANCED_CONFIG.md) - Advanced patterns

**"I need to scale or modify infrastructure"**
1. Quick ref: [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md#common-operations) - Scaling commands
2. Examples: [ADVANCED_CONFIG.md](ADVANCED_CONFIG.md) - Customization patterns
3. Reference: [terraform/README.md](terraform/README.md#-configuration) - All variables

### By Role

**Operations/DevOps:**
- Priority 1: [DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md)
- Priority 2: [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)
- Reference: [terraform/README.md](terraform/README.md)

**Infrastructure Engineer:**
- Priority 1: [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)
- Priority 2: [terraform/README.md](terraform/README.md)
- Priority 3: [ADVANCED_CONFIG.md](ADVANCED_CONFIG.md)

**Terraform Developer:**
- Priority 1: [AGENTS.md](AGENTS.md)
- Priority 2: `terraform/modules/*/main.tf`
- Priority 3: [ADVANCED_CONFIG.md](ADVANCED_CONFIG.md)

**AI Agent/Copilot:**
- Priority 1: [AGENTS.md](AGENTS.md)
- Priority 2: Study each module's `main.tf`, `variables.tf`
- Priority 3: [ADVANCED_CONFIG.md](ADVANCED_CONFIG.md) for patterns

---

## 📋 File Statistics

| Category | Count | Total Lines |
|----------|-------|-------------|
| Terraform files (.tf) | 25 | ~900 |
| Configuration files (.tfvars) | 3 | ~60 |
| Documentation files (.md) | 6 | ~3,500 |
| Support files | 2 | ~50 |
| **Total** | **36** | **~4,510** |

---

## 🔍 Quick File Reference

### Core Infrastructure Files
- **VNet/Subnet/Security**: `terraform/modules/network/main.tf`
- **Host Pool/Registration**: `terraform/modules/host_pool/main.tf`
- **Session Host VMs**: `terraform/modules/session_host/main.tf`
- **Workspace/App Group**: `terraform/modules/workspace/main.tf` + `terraform/modules/application_group/main.tf`

### Configuration Files
- **Dev Environment**: `terraform/environments/dev/dev.tfvars` (1 VM)
- **Staging Environment**: `terraform/environments/staging/staging.tfvars` (2 VMs)
- **Prod Environment**: `terraform/environments/prod/prod.tfvars` (4 VMs)
- **Root Variables**: `terraform/variables.tf` (all input parameters)

### Documentation Files
- **Project Overview**: [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)
- **Deployment Steps**: [DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md)
- **Quick Commands**: [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)
- **Code Guidance**: [AGENTS.md](AGENTS.md)
- **Advanced Examples**: [ADVANCED_CONFIG.md](ADVANCED_CONFIG.md)
- **Comprehensive Guide**: [terraform/README.md](terraform/README.md)

---

## 💾 Which Files to Commit to Git

**✅ COMMIT:**
- All `.tf` files in `terraform/` and `terraform/modules/`
- All `.tfvars` files (environment-specific, no secrets)
- All `.md` documentation files
- `.terraform.lock.hcl` (generated by `terraform init`)
- `.gitignore`

**❌ DO NOT COMMIT:**
- `terraform.tfvars.local` (contains local secrets)
- `.terraform/` directory (auto-generated)
- `*.tfstate` files (can contain secrets)
- `*.tfstate.backup` files
- Any `terraform.tfvars` with actual credentials

---

## 🔐 Security File Notes

| File | Sensitivity | Action |
|------|-------------|--------|
| `terraform.tfvars.local` | 🔴 HIGH | Create from `.example`, never commit |
| `terraform/environments/*/{env}.tfvars` | 🟡 MEDIUM | Commit (no secrets, only config) |
| `.terraform.lock.hcl` | 🟢 LOW | Always commit |
| `terraform/terraform.tfstate` | 🔴 HIGH | Never commit (use remote state) |

---

## 📚 Learning Path

### New User Path
1. Read: [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md) (5 min)
2. Read: [terraform/README.md](terraform/README.md#-quick-start) Quick Start (10 min)
3. Follow: [DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md) (30 min per environment)
4. Reference: [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) (as needed)

### Deep Technical Path
1. Read: [AGENTS.md](AGENTS.md) (20 min)
2. Study: `terraform/modules/*/main.tf` (30 min)
3. Read: [terraform/README.md](terraform/README.md#-modules) (15 min)
4. Review: [ADVANCED_CONFIG.md](ADVANCED_CONFIG.md) (15 min)

### Troubleshooting Path
1. Error message in output → [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md#troubleshooting-quick-links)
2. Still stuck → [terraform/README.md](terraform/README.md#-troubleshooting)
3. Advanced issue → [AGENTS.md](AGENTS.md#troubleshooting-state)

---

## 📞 File Cross-References

**Want to understand the deployment?**
- Start: [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)
- Then: [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)
- Details: [terraform/README.md](terraform/README.md)

**Want to modify infrastructure?**
- Reference: [terraform/variables.tf](terraform/variables.tf)
- Examples: [ADVANCED_CONFIG.md](ADVANCED_CONFIG.md)
- Code: `terraform/modules/*/main.tf`

**Want to understand code patterns?**
- Code: [AGENTS.md](AGENTS.md) → Code Patterns section
- Examples: [ADVANCED_CONFIG.md](ADVANCED_CONFIG.md)
- Implementation: `terraform/modules/*/main.tf`

**Want to troubleshoot?**
- Quick help: [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) → Troubleshooting
- Detailed help: [terraform/README.md](terraform/README.md) → Troubleshooting
- State issues: [AGENTS.md](AGENTS.md) → Debugging State

---

## 🎯 Most Important Files

1. **[PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)** - Read first to understand what you have
2. **[DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md)** - Use to deploy for the first time
3. **[terraform/README.md](terraform/README.md)** - Reference for comprehensive details
4. **[AGENTS.md](AGENTS.md)** - For code changes and AI interactions
5. **[terraform/environments/{env}/{env}.tfvars](terraform/environments)** - Customize your deployment

---

**Last Updated**: April 28, 2026  
**Status**: Production Ready ✅
