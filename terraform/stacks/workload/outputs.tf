output "aks_name" { value = module.aks.name }
output "appgw_public_ip" { value = module.appgw.public_ip }
output "aks_gateway_fqdn" { value = local.gateway_fqdn }
output "aks_gateway_ip" { value = local.aks_ilb_ip }
output "workload_identity_client_ids" { value = module.workload_identity.client_ids }
