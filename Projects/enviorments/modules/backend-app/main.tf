# BACKEND APP SERVICE PLAN
resource "azurerm_app_service_plan" "backend_asp" {
  name                = var.backend_plan_name
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = "Linux"

  sku {
    tier = "PremiumV3"
    size = "P1v3"
  }
}

# BACKEND APP SERVICE
resource "azurerm_app_service" "backend_app" {
  name                = var.backend_app_name
  location            = var.location
  resource_group_name = var.resource_group_name
  app_service_plan_id = azurerm_app_service_plan.backend_asp.id

  site_config {
    linux_fx_version = var.linux_fx_version
  }

  app_settings = var.backend_app_settings
}

# PRIVATE ENDPOINT FOR BACKEND APP SERVICE
resource "azurerm_private_endpoint" "backend_pe" {
  name                = "${var.backend_app_name}-pe"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.pe_subnet_id

  private_service_connection {
    name                           = "${var.backend_app_name}-pe-conn"
    private_connection_resource_id = azurerm_app_service.backend_app.id
    subresource_names              = ["sites"]
    is_manual_connection           = false
  }
}

# PRIVATE DNS ZONE FOR APP SERVICE PRIVATE LINK
resource "azurerm_private_dns_zone" "appservice_dns" {
  name                = "privatelink.azurewebsites.net"
  resource_group_name = var.resource_group_name
}

# DNS ZONE LINK → VNET
resource "azurerm_private_dns_zone_virtual_network_link" "appservice_dns_vnet_link" {
  name                  = "backendapp-dnslink"
  private_dns_zone_name = azurerm_private_dns_zone.appservice_dns.name
  resource_group_name   = var.resource_group_name
  virtual_network_id    = var.vnet_id
}

# PRIVATE DNS ZONE GROUP
resource "azurerm_private_dns_zone_group" "backend_zone_group" {
  name                = "backendapp-zone-group"
  private_endpoint_id = azurerm_private_endpoint.backend_pe.id
  resource_group_name = var.resource_group_name

  private_dns_zone_configs {
    name                = "appserviceZone"
    private_dns_zone_id = azurerm_private_dns_zone.appservice_dns.id
  }
}
