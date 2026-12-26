output "id" { value = azurerm_virtual_network.this.id }
output "name" { value = azurerm_virtual_network.this.name }
output "subnet_ids" { value = { for k, s in azurerm_subnet.this : k => s.id } }
output "route_table_id" { value = one(azurerm_route_table.this[*].id) }
output "ready" { value = [values(azurerm_subnet_network_security_group_association.this)[*].id, values(azurerm_subnet_route_table_association.this)[*].id, azurerm_virtual_network_peering.spoke_to_hub[*].id] }
