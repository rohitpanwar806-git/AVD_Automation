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

variable "host_pool_type" {
  description = "Type of host pool (Pooled or Personal)"
  type        = string
}

variable "load_balancer_type" {
  description = "Load balancer type"
  type        = string
}

variable "friendly_name" {
  description = "Friendly name for the host pool"
  type        = string
}

variable "custom_rdp_properties" {
  description = "Custom RDP properties"
  type        = string
  default     = ""
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "tags" {
  description = "Tags for the resources"
  type        = map(string)
}
