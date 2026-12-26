variable "subscription_id" {
  type = string
}
variable "hub_subscription_id" {
  type = string
}
variable "env" {
  type = string
}
variable "location" {
  type    = string
  default = "brazilsouth"
}
variable "address_space" {
  type = string
}
variable "state_resource_group" {
  type = string
}
variable "state_storage_account" {
  type = string
}
variable "aks_admin_group_ids" {
  type = list(string)
}
variable "aks_sku_tier" {
  type = string
}
variable "aks_vm_size" {
  type = string
}
variable "aks_system_node_count" {
  type = number
}
variable "aks_min_nodes" {
  type = number
}
variable "aks_max_nodes" {
  type = number
}
variable "pg_count" {
  type = number
}
variable "pg_vm_size" {
  type = string
}
variable "pgbouncer_count" {
  type = number
}
variable "pgbouncer_vm_size" {
  type    = string
  default = "Standard_D2s_v5"
}
variable "ssh_public_key" {
  type = string
}
variable "apim_sku" {
  type = string
}
variable "apim_public_network_access" {
  type    = bool
  default = true
}
variable "publisher_email" {
  type = string
}
variable "appgw_identity_id" {
  type = string
}
variable "appgw_certificate_secret_id" {
  type = string
}
variable "appgw_min_capacity" {
  type = number
}
variable "appgw_max_capacity" {
  type = number
}
variable "redis_sku" {
  type = string
}
variable "redis_ha" {
  type = bool
}
variable "servicebus_sku" {
  type = string
}
variable "storage_replication" {
  type = string
}
variable "enable_defender" {
  type    = bool
  default = false
}
variable "monthly_budget" {
  type = number
}
variable "budget_start_date" {
  type    = string
  default = "2027-01-01T00:00:00Z"
}
variable "owner" {
  type = string
}
variable "cost_center" {
  type = string
}
variable "criticidade" {
  type = string
}
variable "classificacao" {
  type    = string
  default = "confidencial"
}
variable "extra_tags" {
  type    = map(string)
  default = {}
}
