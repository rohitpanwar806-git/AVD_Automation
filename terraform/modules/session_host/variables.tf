variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "host_pool_name" {
  description = "Name of the host pool"
  type        = string
}

variable "host_pool_id" {
  description = "ID of the host pool"
  type        = string
}

variable "host_pool_token" {
  description = "Registration token for the host pool"
  type        = string
  sensitive   = true
}

variable "session_hosts_count" {
  description = "Number of session hosts to create"
  type        = number
}

variable "vm_size" {
  description = "Size of the session host VMs"
  type        = string
}

variable "image_publisher" {
  description = "Publisher of the VM image"
  type        = string
}

variable "image_offer" {
  description = "Offer of the VM image"
  type        = string
}

variable "image_sku" {
  description = "SKU of the VM image"
  type        = string
}

variable "image_version" {
  description = "Version of the VM image"
  type        = string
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

variable "subnet_id" {
  description = "ID of the subnet where VMs will be deployed"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "domain_name" {
  description = "Active Directory domain name for domain join"
  type        = string
  default     = ""
}

variable "domain_user_upn" {
  description = "Domain user UPN for domain join"
  type        = string
  sensitive   = true
  default     = ""
}

variable "domain_password" {
  description = "Domain user password for domain join"
  type        = string
  sensitive   = true
  default     = ""
}

variable "tags" {
  description = "Tags for the resources"
  type        = map(string)
}
