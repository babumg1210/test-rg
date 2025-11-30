# --------------------------------------------------------------------
# Private DNS Zone for PostgreSQL Private Endpoint
# --------------------------------------------------------------------
resource "azurerm_private_dns_zone" "postgres_dns" {
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = var.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "postgres_zone_link" {
  name                  = "${var.server_name}-dnslink"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.postgres_dns.name
  virtual_network_id    = var.vnet_id
}

# --------------------------------------------------------------------
# Private Endpoint for PostgreSQL Flexible Server
# --------------------------------------------------------------------
resource "azurerm_private_endpoint" "postgres_pe" {
  name                = "${var.server_name}-pe"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id   # MUST be PE-only subnet

  private_service_connection {
    name                           = "${var.server_name}-privatesc"
    private_connection_resource_id = azurerm_postgresql_flexible_server.pg.id
    subresource_names              = ["postgresqlServer"]
    is_manual_connection           = false
  }
}

# --------------------------------------------------------------------
# Private DNS A Record for PostgreSQL Server
# --------------------------------------------------------------------
resource "azurerm_private_dns_a_record" "postgres_record" {
  name                = azurerm_postgresql_flexible_server.pg.name
  zone_name           = azurerm_private_dns_zone.postgres_dns.name
  resource_group_name = var.resource_group_name
  ttl                 = 300
  records             = [
    azurerm_private_endpoint.postgres_pe.private_service_connection[0].private_ip_address
  ]
}
