variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "server_name" { type = string }
variable "administrator_login" { type = string }
variable "administrator_password" { type = string }
variable "sku_name" { type = string }
variable "version" { type = string }
variable "storage_size_gb" { type = number }
variable "subnet_id" { type = string }
variable "high_availability" { type = string }
variable "backup_retention_days" { type = number }
variable "allow_azure_services" { type = bool }
variable "vnet_id" {}
variable "private_endpoint_subnet_id" {}
