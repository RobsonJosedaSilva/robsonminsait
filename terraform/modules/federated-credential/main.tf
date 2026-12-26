resource "azurerm_federated_identity_credential" "this" {
  for_each                  = var.identity_ids
  name                      = "fic-${each.key}"
  user_assigned_identity_id = each.value
  issuer                    = var.issuer_url
  subject                   = "system:serviceaccount:${var.namespace}:${each.key}"
  audience                  = ["api://AzureADTokenExchange"]
}
