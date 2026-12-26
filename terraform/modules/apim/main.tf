resource "azurerm_api_management" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  publisher_name      = "Fluxo de Caixa"
  publisher_email     = var.publisher_email
  sku_name            = var.sku_name
  # true na criação; depois do Private Endpoint, definir false para impedir acesso sem passar pelo WAF
  public_network_access_enabled = var.public_network_access
  virtual_network_type          = "External" # v2: integração de saída com a VNet
  virtual_network_configuration {
    subnet_id = var.subnet_id
  }
  identity {
    type = "SystemAssigned"
  }
  tags = var.tags
}

locals {
  apis = toset(["lancamentos", "consolidado"])
}

# Circuit breaker no gateway: abre com falhas 5xx e responde 503 enquanto aberto
resource "azurerm_api_management_backend" "this" {
  for_each            = local.apis
  name                = "be-${each.key}"
  resource_group_name = var.resource_group_name
  api_management_name = azurerm_api_management.this.name
  protocol            = "http"
  url                 = "https://${var.backend_host}/${each.key}"

  circuit_breaker_rule {
    name          = "cb-${each.key}"
    trip_duration = "PT15S"
    failure_condition {
      percentage        = 50
      interval_duration = "PT20S"
      status_code_range {
        min = 500
        max = 599
      }
    }
  }
}

resource "azurerm_api_management_api" "this" {
  for_each              = local.apis
  name                  = each.key
  resource_group_name   = var.resource_group_name
  api_management_name   = azurerm_api_management.this.name
  revision              = "1"
  display_name          = each.key
  path                  = each.key
  protocols             = ["https"]
  subscription_required = false
}

resource "azurerm_api_management_api_operation" "this" {
  for_each = {
    lancamentos = "POST"
    consolidado = "GET"
  }
  operation_id        = "${lower(each.value)}-${each.key}"
  api_name            = azurerm_api_management_api.this[each.key].name
  api_management_name = azurerm_api_management.this.name
  resource_group_name = var.resource_group_name
  display_name        = "${each.value} ${each.key}"
  method              = each.value
  url_template        = "/"
}

resource "azurerm_api_management_api_policy" "this" {
  for_each            = local.apis
  api_name            = azurerm_api_management_api.this[each.key].name
  api_management_name = azurerm_api_management.this.name
  resource_group_name = var.resource_group_name
  xml_content         = <<XML
<policies>
  <inbound>
    <base />
    <validate-azure-ad-token tenant-id="${var.tenant_id}">
      <audiences><audience>${var.audience}</audience></audiences>
      <required-claims>
        <claim name="roles" match="any"><value>${each.key == "lancamentos" ? "Lancamentos.Write" : "Consolidado.Read"}</value></claim>
      </required-claims>
    </validate-azure-ad-token>
    <rate-limit-by-key calls="${each.key == "lancamentos" ? 3000 : 6000}" renewal-period="60" counter-key="@(context.Request.Headers.GetValueOrDefault(&quot;Authorization&quot;,&quot;&quot;).AsJwt()?.Claims.GetValueOrDefault(&quot;azp&quot;,&quot;anon&quot;))" />
    <set-backend-service backend-id="${azurerm_api_management_backend.this[each.key].name}" />
  </inbound>
  <backend><base /></backend>
  <outbound><base /></outbound>
  <on-error><base /></on-error>
</policies>
XML
}
