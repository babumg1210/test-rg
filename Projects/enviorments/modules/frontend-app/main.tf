resource "azurerm_app_service_plan" "asp" {
  name                = var.app_service_plan_name
  location            = var.location
  resource_group_name = var.resource_group_name

  sku {
    tier = var.sku_tier
    size = var.sku_size
  }

  reserved = var.linux  # must be true for Linux App Service
}

resource "azurerm_app_service" "app" {
  name                = var.app_name
  location            = var.location
  resource_group_name = var.resource_group_name
  app_service_plan_id = azurerm_app_service_plan.asp.id

  # -----------------------
  # INBOUND: Public Access
  # (default behaviour)
  # -----------------------

  site_config {
    linux_fx_version = var.linux_fx_version   # e.g. "NODE|18-lts"
    scm_type         = "LocalGit"
  }

  app_settings = var.app_settings
}

# --------------------------------------
# OUTBOUND VNET Integration (Swift)
# --------------------------------------
resource "azurerm_app_service_virtual_network_swift_connection" "vnet_integration" {
  count          = var.enable_vnet_integration ? 1 : 0
  app_service_id = azurerm_app_service.app.id
  subnet_id      = var.subnet_id   # This must be a delegated subnet for WebApp
}
