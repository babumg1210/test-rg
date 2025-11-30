variable "resource_group_name" { 
   type = string 
}
variable "location" { 
   type = string
}
variable "vnet_name" { type = string }
variable "address_space" { type = list(string) }
variable "subnet_frontend_name" { type = string }
variable "subnet_frontend_prefix" { type = string }
variable "subnet_backend_name" { type = string }
variable "subnet_backend_prefix" { type = string }