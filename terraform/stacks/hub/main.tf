module "tags" {
  source        = "../../modules/tags"
  ambiente      = "hub"
  owner         = var.owner
  cost_center   = var.cost_center
  criticidade   = var.criticidade
  classificacao = var.classificacao
  extra         = var.extra_tags
}

locals {
  subnets = {
    AzureFirewallSubnet = { cidr = cidrsubnet(var.address_space, 10, 0) }
    GatewaySubnet       = { cidr = cidrsubnet(var.address_space, 11, 8) }
    AzureBastionSubnet  = { cidr = cidrsubnet(var.address_space, 10, 8) }
    "snet-runners"      = { cidr = cidrsubnet(var.address_space, 8, 3) }
  }
  dns_zones = {
    servicebus = "privatelink.servicebus.windows.net"
    redis      = "privatelink.redis.azure.net"
    keyvault   = "privatelink.vaultcore.azure.net"
    acr        = "privatelink.azurecr.io"
    apim       = "privatelink.azure-api.net"
    blob       = "privatelink.blob.core.windows.net"
    aks        = "privatelink.${var.location}.azmk8s.io"
    internal   = var.internal_domain
  }
}

module "rg" {
  source   = "../../modules/resource-group"
  name     = "rg-fluxocaixa-hub"
  location = var.location
  tags     = module.tags.tags
}

module "network" {
  source              = "../../modules/network"
  providers           = { azurerm = azurerm, azurerm.hub = azurerm }
  name                = "vnet-hub"
  location            = var.location
  resource_group_name = module.rg.name
  address_space       = [var.address_space]
  subnets             = local.subnets
  routed_subnets      = ["snet-runners"]
  next_hop_ip         = module.firewall.private_ip
  tags                = module.tags.tags
}

module "private_dns" {
  source              = "../../modules/private-dns"
  resource_group_name = module.rg.name
  zones               = local.dns_zones
  virtual_network_id  = module.network.id
  tags                = module.tags.tags
}

module "firewall" {
  source              = "../../modules/firewall"
  name                = "afw-hub"
  location            = var.location
  resource_group_name = module.rg.name
  subnet_id           = module.network.subnet_ids["AzureFirewallSubnet"]
  sku_tier            = var.firewall_sku
  spoke_cidrs         = var.spoke_cidrs
  runner_cidr         = local.subnets["snet-runners"].cidr
  allowed_fqdns       = var.allowed_fqdns
  tags                = module.tags.tags
}

module "vpn" {
  source              = "../../modules/vpn"
  name                = "vgw-hub"
  location            = var.location
  resource_group_name = module.rg.name
  subnet_id           = module.network.subnet_ids["GatewaySubnet"]
  sku                 = var.vpn_sku
  onprem_public_ip    = var.onprem_public_ip
  onprem_cidrs        = var.onprem_cidrs
  shared_key          = var.vpn_shared_key
  tags                = module.tags.tags
}

module "bastion" {
  source              = "../../modules/bastion"
  name                = "bas-hub"
  location            = var.location
  resource_group_name = module.rg.name
  subnet_id           = module.network.subnet_ids["AzureBastionSubnet"]
  tags                = module.tags.tags
}

module "acr" {
  source              = "../../modules/acr"
  name                = var.acr_name
  location            = var.location
  resource_group_name = module.rg.name
  tags                = module.tags.tags
}

module "acr_endpoint" {
  source              = "../../modules/private-endpoint"
  name                = "pe-acr"
  location            = var.location
  resource_group_name = module.rg.name
  subnet_id           = module.network.subnet_ids["snet-runners"]
  resource_id         = module.acr.id
  subresource         = "registry"
  dns_zone_id         = module.private_dns.zone_ids["acr"]
  tags                = module.tags.tags
}

module "defender" {
  source = "../../modules/defender"
}

module "runner" {
  source              = "../../modules/linux-vm"
  name                = "vm-hub-runner"
  location            = var.location
  resource_group_name = module.rg.name
  subnet_id           = module.network.subnet_ids["snet-runners"]
  size                = var.runner_size
  ssh_public_key      = var.ssh_public_key
  tags                = module.tags.tags
}
