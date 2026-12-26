variable "name" {
  type = string
}
variable "location" {
  type = string
}
variable "resource_group_name" {
  type = string
}
variable "tags" {
  type = map(string)
}
variable "subnet_id" {
  type = string
}
variable "identity_id" {
  type = string
}
variable "private_dns_zone_id" {
  type = string
}
variable "log_analytics_workspace_id" {
  type = string
}
variable "admin_group_ids" {
  type = list(string)
}
variable "tenant_id" {
  type = string
}
variable "sku_tier" {
  type = string
}
variable "vm_size" {
  type = string
}
variable "system_node_count" {
  type = number
}
variable "min_nodes" {
  type = number
}
variable "max_nodes" {
  type = number
}
variable "zones" {
  type    = list(string)
  default = ["1", "2", "3"]
}
