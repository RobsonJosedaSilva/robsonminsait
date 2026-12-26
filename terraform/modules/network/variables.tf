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
variable "address_space" {
  type = list(string)
}
variable "dns_servers" {
  type    = list(string)
  default = []
}
variable "subnets" {
  type = map(object({ cidr = string, nsg = optional(bool, false), delegation = optional(string) }))
}
variable "nsg_rules" {
  type    = map(object({ subnet = string, priority = number, access = string, protocol = string, source = string, ports = list(string) }))
  default = {}
}
variable "routed_subnets" {
  type    = set(string)
  default = []
}
variable "next_hop_ip" {
  type    = string
  default = null
}
variable "peering" {
  type    = object({ hub_vnet_id = string, hub_vnet_name = string, hub_resource_group_name = string })
  default = null
}
