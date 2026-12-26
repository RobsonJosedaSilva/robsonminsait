module "aks_identity" {
  source              = "../../modules/identity"
  names               = ["aks"]
  prefix              = local.name
  location            = var.location
  resource_group_name = module.rg.name
  tags                = local.tags
}

module "workload_identity" {
  source              = "../../modules/identity"
  names               = local.workloads
  prefix              = local.name
  location            = var.location
  resource_group_name = module.rg.name
  tags                = local.tags
}

module "federation" {
  source       = "../../modules/federated-credential"
  identity_ids = module.workload_identity.ids
  issuer_url   = module.aks.oidc_issuer_url
  namespace    = "fluxo-caixa"
}

module "aks_roles" {
  source = "../../modules/role-assignment"
  assignments = {
    dns     = { scope = local.hub.dns_zone_ids["aks"], role = "Private DNS Zone Contributor", principal_id = module.aks_identity.principal_ids["aks"] }
    network = { scope = module.network.id, role = "Network Contributor", principal_id = module.aks_identity.principal_ids["aks"] }
    route   = { scope = module.network.route_table_id, role = "Network Contributor", principal_id = module.aks_identity.principal_ids["aks"] }
  }
}

module "workload_roles" {
  source = "../../modules/role-assignment"
  assignments = merge(
    {
      acr     = { scope = local.hub.acr_id, role = "AcrPull", principal_id = module.aks.kubelet_object_id }
      sb-send = { scope = module.servicebus.topic_id, role = "Azure Service Bus Data Sender", principal_id = module.workload_identity.principal_ids["outbox-relay"] }
      sb-recv = { scope = module.servicebus.subscription_id, role = "Azure Service Bus Data Receiver", principal_id = module.workload_identity.principal_ids["consolidado-worker"] }
    },
    { for k in local.workloads : "kv-${k}" => { scope = module.keyvault.id, role = "Key Vault Secrets User", principal_id = module.workload_identity.principal_ids[k] } },
  )
}

module "entra_app" {
  source    = "../../modules/entra-app"
  name      = "api-${local.name}"
  app_roles = ["Lancamentos.Write", "Consolidado.Read"]
}
