resource "random_uuid" "role" {
  for_each = var.app_roles
}

resource "azuread_application" "this" {
  display_name = var.name
  api {
    requested_access_token_version = 2
  }
  dynamic "app_role" {
    for_each = random_uuid.role
    content {
      id                   = app_role.value.result
      value                = app_role.key
      display_name         = app_role.key
      description          = app_role.key
      allowed_member_types = ["User", "Application"]
      enabled              = true
    }
  }
}

resource "azuread_service_principal" "this" {
  client_id = azuread_application.this.client_id
}
