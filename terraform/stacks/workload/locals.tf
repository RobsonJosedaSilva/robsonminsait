locals {
  hub       = data.terraform_remote_state.hub.outputs
  tenant_id = data.azurerm_client_config.current.tenant_id
  name      = module.naming.sufixo
  suffix    = substr(md5(var.subscription_id), 0, 6)
  zones     = ["1", "2", "3"]
  tags      = module.tags.tags

  cidr = {
    appgw = cidrsubnet(var.address_space, 8, 0)
    data  = cidrsubnet(var.address_space, 8, 2)
    pe    = cidrsubnet(var.address_space, 8, 3)
    apim  = cidrsubnet(var.address_space, 8, 4)
    ilb   = cidrsubnet(var.address_space, 8, 5) # reservada ao Load Balancer do AKS
    aks   = cidrsubnet(var.address_space, 4, 1)
  }
  aks_ilb_ip   = cidrhost(local.cidr.ilb, 10)
  gateway_fqdn = "${var.env}.${local.hub.internal_domain}"

  nsg_rules = merge(
    { for k, v in {
      appgw-manager = { priority = 100, source = "GatewayManager", ports = ["65200-65535"] }
      appgw-https   = { priority = 110, source = "Internet", ports = ["443"] }
    } : k => merge(v, { subnet = "appgw", access = "Allow", protocol = "Tcp" }) },
    { for k, v in {
      data-app     = { priority = 100, access = "Allow", source = local.cidr.aks, ports = ["6432", "5432"] }
      data-cluster = { priority = 110, access = "Allow", source = local.cidr.data, ports = ["5432", "6432", "8008", "2379", "2380"] }
      data-ssh     = { priority = 120, access = "Allow", source = local.hub.bastion_cidr, ports = ["22"] }
      data-runner  = { priority = 130, access = "Allow", source = local.hub.runner_cidr, ports = ["22"] }
      data-probe   = { priority = 140, access = "Allow", source = "AzureLoadBalancer", ports = ["8008", "6432"] }
      data-deny    = { priority = 4000, access = "Deny", source = "VirtualNetwork", ports = ["0-65535"] }
    } : k => merge(v, { subnet = "data", protocol = "*" }) },
  )

  vms = merge(
    { for i in range(var.pg_count) : "pg-${i + 1}" => { zone = local.zones[i], size = var.pg_vm_size, pool = "postgresql", disk = 128 } },
    { for i in range(var.pgbouncer_count) : "pgb-${i + 1}" => { zone = local.zones[i], size = var.pgbouncer_vm_size, pool = "pgbouncer", disk = 0 } },
  )
  workloads = toset(["lancamentos-api", "outbox-relay", "consolidado-worker", "consolidado-api"])
}
