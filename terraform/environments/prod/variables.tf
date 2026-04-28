variable "environment" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "host_pool_name" {
  type = string
}

variable "workspace_name" {
  type = string
}

variable "app_group_name" {
  type = string
}

variable "session_hosts_count" {
  type = number
}

variable "vm_size" {
  type = string
}

variable "image_publisher" {
  type = string
}

variable "image_offer" {
  type = string
}

variable "image_sku" {
  type = string
}

variable "image_version" {
  type = string
}

variable "admin_username" {
  type      = string
  sensitive = true
}

variable "admin_password" {
  type      = string
  sensitive = true
}

variable "domain_name" {
  type    = string
  default = ""
}

variable "domain_user_upn" {
  type      = string
  sensitive = true
  default   = ""
}

variable "domain_password" {
  type      = string
  sensitive = true
  default   = ""
}

variable "tags" {
  type = map(string)
}
