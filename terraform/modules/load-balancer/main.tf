resource "azurerm_lb" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"
  tags                = var.tags

  dynamic "frontend_ip_configuration" {
    for_each = var.rules
    content {
      name                          = frontend_ip_configuration.key
      subnet_id                     = var.subnet_id
      private_ip_address_allocation = "Static"
      private_ip_address            = frontend_ip_configuration.value.frontend_ip
      zones                         = var.zones
    }
  }
}

resource "azurerm_lb_backend_address_pool" "this" {
  for_each        = var.rules
  name            = "pool-${each.key}"
  loadbalancer_id = azurerm_lb.this.id
}

resource "azurerm_network_interface_backend_address_pool_association" "this" {
  for_each                = var.members
  network_interface_id    = each.value.nic_id
  ip_configuration_name   = "ipconfig"
  backend_address_pool_id = azurerm_lb_backend_address_pool.this[each.value.pool].id
}

resource "azurerm_lb_probe" "this" {
  for_each        = var.rules
  name            = "probe-${each.key}"
  loadbalancer_id = azurerm_lb.this.id
  protocol        = each.value.probe_protocol
  port            = each.value.probe_port
  request_path    = each.value.probe_path
}

resource "azurerm_lb_rule" "this" {
  for_each                       = var.rules
  name                           = each.key
  loadbalancer_id                = azurerm_lb.this.id
  protocol                       = "Tcp"
  frontend_port                  = each.value.port
  backend_port                   = each.value.port
  frontend_ip_configuration_name = each.key
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.this[each.key].id]
  probe_id                       = azurerm_lb_probe.this[each.key].id
}
