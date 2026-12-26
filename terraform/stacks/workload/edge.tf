module "apim" {
  source                = "../../modules/apim"
  location              = var.location
  resource_group_name   = module.rg.name
  tags                  = local.tags
  name                  = "apim-${local.name}"
  subnet_id             = module.network.subnet_ids["apim"]
  sku_name              = var.apim_sku
  publisher_email       = var.publisher_email
  public_network_access = var.apim_public_network_access
  backend_host          = local.gateway_fqdn
  tenant_id             = local.tenant_id
  audience              = module.entra_app.client_id
  depends_on            = [module.network]
}

# Nome interno do gateway do AKS; o certificado instalado no cluster precisa cobrir este nome
module "gateway_dns" {
  source              = "../../modules/dns-a-record"
  providers           = { azurerm = azurerm.hub }
  name                = var.env
  private_dns_zone_id = local.hub.dns_zone_ids["internal"]
  ip                  = local.aks_ilb_ip
  tags                = local.tags
}

module "appgw" {
  source                = "../../modules/appgw-waf"
  location              = var.location
  resource_group_name   = module.rg.name
  tags                  = local.tags
  name                  = "agw-${local.name}"
  subnet_id             = module.network.subnet_ids["appgw"]
  min_capacity          = var.appgw_min_capacity
  max_capacity          = var.appgw_max_capacity
  identity_id           = var.appgw_identity_id
  certificate_secret_id = var.appgw_certificate_secret_id
  backend_fqdn          = "apim-${local.name}.azure-api.net"
  depends_on            = [module.network, module.private_endpoint]
}
