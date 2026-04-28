variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    managed_by = "terraform"
  }
}

# Network variables
variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_address_prefix" {
  description = "Address prefix for the subnet"
  type        = string
  default     = "10.0.1.0/24"
}

# AVD variables
variable "host_pool_name" {
  description = "Name of the AVD host pool"
  type        = string
}

variable "host_pool_type" {
  description = "Type of host pool (Pooled or Personal)"
  type        = string
  default     = "Pooled"

  validation {
    condition     = contains(["Pooled", "Personal"], var.host_pool_type)
    error_message = "Host pool type must be Pooled or Personal."
  }
}

variable "load_balancer_type" {
  description = "Load balancer type (BreadthFirst, DepthFirst, or Persistent)"
  type        = string
  default     = "BreadthFirst"

  validation {
    condition     = contains(["BreadthFirst", "DepthFirst", "Persistent"], var.load_balancer_type)
    error_message = "Load balancer type must be BreadthFirst, DepthFirst, or Persistent."
  }
}

variable "workspace_name" {
  description = "Name of the AVD workspace"
  type        = string
}

variable "workspace_friendly_name" {
  description = "Friendly name of the AVD workspace"
  type        = string
  default     = ""
}

variable "app_group_name" {
  description = "Name of the application group"
  type        = string
}

# Session host variables
variable "session_hosts_count" {
  description = "Number of session host VMs to create"
  type        = number
  default     = 1

  validation {
    condition     = var.session_hosts_count > 0 && var.session_hosts_count < 100
    error_message = "Session hosts count must be between 1 and 99."
  }
}

variable "vm_size" {
  description = "Size of the session host VMs"
  type        = string
  default     = "Standard_B2s"
}

variable "image_publisher" {
  description = "Publisher of the VM image"
  type        = string
  default     = "MicrosoftWindowsDesktop"
}

variable "image_offer" {
  description = "Offer of the VM image"
  type        = string
  default     = "Windows-11"
}

variable "image_sku" {
  description = "SKU of the VM image"
  type        = string
  default     = "win11-22h2-avd"
}

variable "image_version" {
  description = "Version of the VM image"
  type        = string
  default     = "latest"
}

variable "admin_username" {
  description = "Administrator username for VMs"
  type        = string
  sensitive   = true
}

variable "admin_password" {
  description = "Administrator password for VMs"
  type        = string
  sensitive   = true
}

variable "domain_name" {
  description = "Active Directory domain name for domain join (optional)"
  type        = string
  default     = ""
}

variable "domain_user_upn" {
  description = "Domain user UPN for domain join (optional)"
  type        = string
  sensitive   = true
  default     = ""
}

variable "domain_password" {
  description = "Domain user password for domain join (optional)"
  type        = string
  sensitive   = true
  default     = ""
}
