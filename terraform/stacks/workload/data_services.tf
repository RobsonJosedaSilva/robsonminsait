module "servicebus" {
  source              = "../../modules/servicebus"
  location            = var.location
  resource_group_name = module.rg.name
  tags                = local.tags
  name                = "sb-${local.name}"
  sku                 = var.servicebus_sku
}

module "redis" {
  source              = "../../modules/redis"
  location            = var.location
  resource_group_name = module.rg.name
  tags                = local.tags
  name                = "amr-${local.name}"
  sku_name            = var.redis_sku
  high_availability   = var.redis_ha
  principal_ids       = { for k in ["consolidado-api", "consolidado-worker"] : k => module.workload_identity.principal_ids[k] }
}

module "keyvault" {
  source              = "../../modules/keyvault"
  location            = var.location
  resource_group_name = module.rg.name
  tags                = local.tags
  name                = "kv-fc-${var.env}-${local.suffix}"
  tenant_id           = local.tenant_id
}

module "storage" {
  source              = "../../modules/storage"
  location            = var.location
  resource_group_name = module.rg.name
  tags                = local.tags
  name                = "stfc${var.env}${local.suffix}"
  replication_type    = var.storage_replication
}

locals {
  private_endpoints = merge(
    {
      keyvault = { id = module.keyvault.id, subresource = "vault", zone = "keyvault" }
      redis    = { id = module.redis.id, subresource = "redisEnterprise", zone = "redis" }
      apim     = { id = module.apim.id, subresource = "Gateway", zone = "apim" }
      blob     = { id = module.storage.id, subresource = "blob", zone = "blob" }
    },
    { for k in ["servicebus"] : k => { id = module.servicebus.id, subresource = "namespace", zone = "servicebus" } if var.servicebus_sku == "Premium" },
  )
}

module "private_endpoint" {
  source              = "../../modules/private-endpoint"
  for_each            = local.private_endpoints
  name                = "pe-${local.name}-${each.key}"
  location            = var.location
  resource_group_name = module.rg.name
  subnet_id           = module.network.subnet_ids["pe"]
  resource_id         = each.value.id
  subresource         = each.value.subresource
  dns_zone_id         = local.hub.dns_zone_ids[each.value.zone]
  tags                = local.tags
}
