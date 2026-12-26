resource "azurerm_storage_account" "this" {
  name                      = var.name
  location                  = var.location
  resource_group_name       = var.resource_group_name
  account_tier              = "Standard"
  account_replication_type  = var.replication_type
  min_tls_version           = "TLS1_2"
  public_network_access     = "Disabled"
  shared_access_key_enabled = false
  tags                      = var.tags

  allow_nested_items_to_be_public = false
  blob_properties {
    versioning_enabled = true
    delete_retention_policy {
      days = 14
    }
  }
}
