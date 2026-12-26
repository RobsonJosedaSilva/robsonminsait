output "ids" { value = values(azurerm_role_assignment.this)[*].id }
