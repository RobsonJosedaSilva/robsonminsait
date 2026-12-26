resource "azurerm_servicebus_namespace" "this" {
  name                          = var.name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  sku                           = var.sku
  capacity                      = var.sku == "Premium" ? 1 : 0
  premium_messaging_partitions  = var.sku == "Premium" ? 1 : 0
  local_auth_enabled            = false
  minimum_tls_version           = "1.2"
  public_network_access_enabled = var.sku != "Premium"
  tags                          = var.tags
}

resource "azurerm_servicebus_topic" "this" {
  name                         = "lancamentos"
  namespace_id                 = azurerm_servicebus_namespace.this.id
  requires_duplicate_detection = true
}

resource "azurerm_servicebus_subscription" "this" {
  name                                 = "consolidado"
  topic_id                             = azurerm_servicebus_topic.this.id
  max_delivery_count                   = 10
  dead_lettering_on_message_expiration = true
}
