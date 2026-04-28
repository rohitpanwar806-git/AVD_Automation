variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "workspace_name" {
  description = "Name of the workspace"
  type        = string
}

variable "friendly_name" {
  description = "Friendly name for the workspace"
  type        = string
}

variable "tags" {
  description = "Tags for the resources"
  type        = map(string)
}
