resource "azurerm_public_ip" "this" {
  count = var.enable_nat_gateway ? 1 : 0

  name                = "${local.nat_name}-pip"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_public_ip_prefix" "this" {
  count = var.enable_nat_gateway ? 1 : 0

  name                = "${local.nat_name}-pip-prefix"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  prefix_length       = 30
}

resource "azurerm_nat_gateway" "this" {
  count = var.enable_nat_gateway ? 1 : 0

  name                    = local.nat_name
  location                = azurerm_resource_group.this.location
  resource_group_name     = azurerm_resource_group.this.name
  sku_name                = "Standard"
  idle_timeout_in_minutes = 10
}

resource "azurerm_nat_gateway_public_ip_association" "this" {
  count = var.enable_nat_gateway ? 1 : 0

  nat_gateway_id       = azurerm_nat_gateway.this[0].id
  public_ip_address_id = azurerm_public_ip.this[0].id
}

resource "azurerm_nat_gateway_public_ip_prefix_association" "this" {
  count = var.enable_nat_gateway ? 1 : 0

  nat_gateway_id      = azurerm_nat_gateway.this[0].id
  public_ip_prefix_id = azurerm_public_ip_prefix.this[0].id
}

resource "azurerm_subnet_nat_gateway_association" "this" {
  count = var.enable_nat_gateway ? 1 : 0

  subnet_id      = azurerm_subnet.compute.id
  nat_gateway_id = azurerm_nat_gateway.this[0].id
}

resource "azurerm_subnet_nat_gateway_association" "nodes" {
  count = var.enable_nat_gateway ? 1 : 0

  subnet_id      = azurerm_subnet.nodes.id
  nat_gateway_id = azurerm_nat_gateway.this[0].id
}

resource "azurerm_subnet_nat_gateway_association" "pe" {
  count = var.enable_nat_gateway ? 1 : 0

  subnet_id      = azurerm_subnet.pe.id
  nat_gateway_id = azurerm_nat_gateway.this[0].id
}

moved {
  from = azurerm_public_ip.this
  to   = azurerm_public_ip.this[0]
}

moved {
  from = azurerm_public_ip_prefix.this
  to   = azurerm_public_ip_prefix.this[0]
}

moved {
  from = azurerm_nat_gateway.this
  to   = azurerm_nat_gateway.this[0]
}

moved {
  from = azurerm_nat_gateway_public_ip_association.this
  to   = azurerm_nat_gateway_public_ip_association.this[0]
}

moved {
  from = azurerm_nat_gateway_public_ip_prefix_association.this
  to   = azurerm_nat_gateway_public_ip_prefix_association.this[0]
}

moved {
  from = azurerm_subnet_nat_gateway_association.this
  to   = azurerm_subnet_nat_gateway_association.this[0]
}

moved {
  from = azurerm_subnet_nat_gateway_association.nodes
  to   = azurerm_subnet_nat_gateway_association.nodes[0]
}

moved {
  from = azurerm_subnet_nat_gateway_association.pe
  to   = azurerm_subnet_nat_gateway_association.pe[0]
}