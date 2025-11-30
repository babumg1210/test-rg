provider "azurerm" {
features = {}
}


module "vnet" {
source = "./modules/vnet"
resource_group_name = var.resource_group_name
location = var.location
vnet_name = "my-vnet"
address_space = ["10.0.0.0/16"]
subnet_frontend_name = "snet-frontend"
subnet_frontend_prefix = "10.0.1.0/24"
subnet_backend_name = "snet-backend"
subnet_backend_prefix = "10.0.2.0/24"
}


module "frontend" {
source = "./modules/app_service"
resource_group_name = module.vnet.resource_group_name
location = var.location
app_service_plan_name = "asp-frontend"
app_name = "frontend-app"
sku_tier = "Standard"
sku_size = "S1"
linux = true
linux_fx_version = "NODE|16-lts"
app_settings = {
"WEBSITE_RUN_FROM_PACKAGE" = "1"
"ENVIRONMENT" = "qa"
}
enable_vnet_integration = true
subnet_id = module.vnet.subnet_frontend_id
}


module "backend" {
source = "./modules/app_service"
resource_group_name = module.vnet.resource_group_name
location = var.location
app_service_plan_name = "asp-backend"
app_name = "backend-app"
sku_tier = "Standard"
sku_size = "S1"
linux = true
linux_fx_version = "DOCKER|myregistry.azurecr.io/backend:latest"
app_settings = {
"DB_HOST" = module.postgres.postgres_fqdn
"DB_USER" = var.db_user
}
enable_vnet_integration = true
subnet_id = module.vnet.subnet_backend_id
}


module "postgres" {
source = "./modules/postgres"
resource_group_name = module.vnet.resource_group_name
location = var.location
server_name = "pg-server-demo"
administrator_login = var.db_admin
administrator_password = var.db_password
}