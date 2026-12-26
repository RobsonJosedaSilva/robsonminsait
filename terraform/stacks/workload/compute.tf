module "aks" {
  source                     = "../../modules/aks"
  location                   = var.location
  resource_group_name        = module.rg.name
  tags                       = local.tags
  name                       = "aks-${local.name}"
  subnet_id                  = module.network.subnet_ids["aks"]
  identity_id                = module.aks_identity.ids["aks"]
  private_dns_zone_id        = local.hub.dns_zone_ids["aks"]
  log_analytics_workspace_id = module.monitoring.workspace_id
  admin_group_ids            = var.aks_admin_group_ids
  tenant_id                  = local.tenant_id
  sku_tier                   = var.aks_sku_tier
  vm_size                    = var.aks_vm_size
  system_node_count          = var.aks_system_node_count
  min_nodes                  = var.aks_min_nodes
  max_nodes                  = var.aks_max_nodes
  depends_on                 = [module.network, module.aks_roles]
}

module "vm" {
  source              = "../../modules/linux-vm"
  for_each            = local.vms
  name                = "vm-${local.name}-${each.key}"
  location            = var.location
  resource_group_name = module.rg.name
  subnet_id           = module.network.subnet_ids["data"]
  size                = each.value.size
  zone                = each.value.zone
  data_disk_gb        = each.value.disk
  ssh_public_key      = var.ssh_public_key
  tags                = local.tags
}

module "load_balancer" {
  source              = "../../modules/load-balancer"
  location            = var.location
  resource_group_name = module.rg.name
  tags                = local.tags
  name                = "lbi-${local.name}-data"
  subnet_id           = module.network.subnet_ids["data"]
  rules = {
    pgbouncer  = { frontend_ip = cidrhost(local.cidr.data, 10), port = 6432, probe_port = 6432, probe_protocol = "Tcp" }
    postgresql = { frontend_ip = cidrhost(local.cidr.data, 11), port = 5432, probe_port = 8008, probe_protocol = "Http", probe_path = "/primary" }
  }
  members = { for k, v in local.vms : k => { nic_id = module.vm[k].nic_id, pool = v.pool } }
}
