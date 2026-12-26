module "tags" {
  source        = "../../modules/tags"
  ambiente      = var.env
  owner         = var.owner
  cost_center   = var.cost_center
  criticidade   = var.criticidade
  classificacao = var.classificacao
  extra         = var.extra_tags
}

module "naming" {
  source   = "../../modules/naming"
  ambiente = var.env
}

module "rg" {
  source   = "../../modules/resource-group"
  name     = "rg-${local.name}"
  location = var.location
  tags     = local.tags
}

module "network" {
  source              = "../../modules/network"
  providers           = { azurerm = azurerm, azurerm.hub = azurerm.hub }
  location            = var.location
  resource_group_name = module.rg.name
  tags                = local.tags
  name                = "vnet-${local.name}"
  address_space       = [var.address_space]
  dns_servers         = [local.hub.firewall_private_ip]
  next_hop_ip         = local.hub.firewall_private_ip
  routed_subnets      = ["aks", "data"]
  nsg_rules           = local.nsg_rules
  subnets = {
    appgw = { cidr = local.cidr.appgw, nsg = true }
    aks   = { cidr = local.cidr.aks, nsg = true }
    data  = { cidr = local.cidr.data, nsg = true }
    pe    = { cidr = local.cidr.pe, nsg = true }
    apim  = { cidr = local.cidr.apim, nsg = true, delegation = "Microsoft.Web/serverFarms" }
    ilb   = { cidr = local.cidr.ilb, nsg = true }
  }
  peering = {
    hub_vnet_id             = local.hub.vnet_id
    hub_vnet_name           = local.hub.vnet_name
    hub_resource_group_name = local.hub.resource_group_name
  }
}

module "monitoring" {
  source              = "../../modules/monitoring"
  location            = var.location
  resource_group_name = module.rg.name
  tags                = local.tags
  name                = local.name
  alert_email         = var.publisher_email
}
