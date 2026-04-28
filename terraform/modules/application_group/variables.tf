variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "app_group_name" {
  description = "Name of the application group"
  type        = string
}

variable "host_pool_id" {
  description = "ID of the host pool"
  type        = string
}

variable "workspace_id" {
  description = "ID of the workspace"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "tags" {
  description = "Tags for the resources"
  type        = map(string)
}
