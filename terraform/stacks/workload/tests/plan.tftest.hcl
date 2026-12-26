mock_provider "azurerm" {}
override_data {
  target = data.azurerm_client_config.current
  values = {
    tenant_id = "11111111-1111-1111-1111-111111111111"
  }
}
# O provider simulado não cria o bloco calculado kubelet_identity, então o módulo AKS é substituído
override_module {
  target = module.aks
  outputs = {
    name              = "aks-teste"
    oidc_issuer_url   = "https://issuer.exemplo"
    kubelet_object_id = "22222222-2222-2222-2222-222222222222"
  }
}
mock_provider "azurerm" {
  alias = "hub"
}
mock_provider "azuread" {}
mock_provider "random" {}

override_data {
  target = data.terraform_remote_state.hub
  values = {
    outputs = {
      resource_group_name = "rg-hub"
      vnet_id             = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-hub/providers/Microsoft.Network/virtualNetworks/vnet-hub"
      vnet_name           = "vnet-hub"
      firewall_private_ip = "10.0.0.4"
      acr_id              = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-hub/providers/Microsoft.ContainerRegistry/registries/acr"
      internal_domain     = "interno.exemplo.com.br"
      bastion_cidr        = "10.0.2.0/26"
      runner_cidr         = "10.0.3.0/24"
      dns_zone_ids        = { for k in ["aks", "internal", "keyvault", "redis", "apim", "blob", "servicebus"] : k => "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-hub/providers/Microsoft.Network/privateDnsZones/${k}.local" }
    }
  }
}

variables {
  subscription_id             = "00000000-0000-0000-0000-000000000000"
  hub_subscription_id         = "00000000-0000-0000-0000-000000000000"
  state_resource_group        = "rg-tfstate"
  state_storage_account       = "sttfstate"
  aks_admin_group_ids         = ["00000000-0000-0000-0000-000000000000"]
  ssh_public_key              = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCt7ohnoliC+00ndROSeSSqHrDcskYU8UoTkIYpjSN6UvSLDmB8Z7R6e/bNmWALxRLzhp991n3CbbY4D5ygZ+Y+8o0bGquCioNUqI+5tbIBnV59DFa8cydcs410IxJ9GzQB+YjgUr5SdKqN9ibuhKBpY9FrytNoB96mKV5fs5GeylP69hLSdktoFzIyqsZVrbH1CPW/exRO3LrgZ5ZrSMrY/cz8SYtdewiO2QNppfjytBEUxb4tlnPwQyYmGtnd+7RjVWQBUy3Tn7nYCPg25gINEy1oNurI+UEaEJyNtc34iqxWjz0kuel024J7bsJ1yUH8NgS85z7p69UKZfEMiV3L"
  publisher_email             = "ops@exemplo.com"
  appgw_identity_id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id"
  appgw_certificate_secret_id = "https://kv.vault.azure.net/secrets/cert"
}

run "plan_do_ambiente" {
  command = plan
  assert {
    condition     = output.aks_gateway_ip == cidrhost(cidrsubnet(var.address_space, 8, 5), 10)
    error_message = "IP do gateway deve ficar na subnet reservada"
  }
}
