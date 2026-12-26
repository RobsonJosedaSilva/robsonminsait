output "ids" { value = { for k, i in azurerm_user_assigned_identity.this : k => i.id } }
output "principal_ids" { value = { for k, i in azurerm_user_assigned_identity.this : k => i.principal_id } }
output "client_ids" { value = { for k, i in azurerm_user_assigned_identity.this : k => i.client_id } }
