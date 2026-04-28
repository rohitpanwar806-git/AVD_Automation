variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
}

variable "subnet_prefix" {
  description = "Address prefix for the subnet"
  type        = string
}

variable "tags" {
  description = "Tags for the resources"
  type        = map(string)
}
