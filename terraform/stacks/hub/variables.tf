variable "subscription_id" {
  type = string
}
variable "location" {
  type    = string
  default = "brazilsouth"
}
variable "address_space" {
  type = string
}
variable "spoke_cidrs" {
  type = list(string)
}
variable "internal_domain" {
  type = string
}
variable "acr_name" {
  type = string
}
variable "firewall_sku" {
  type    = string
  default = "Premium"
}
variable "vpn_sku" {
  type    = string
  default = "VpnGw2AZ"
}
variable "runner_size" {
  type    = string
  default = "Standard_D2s_v5"
}
variable "allowed_fqdns" {
  type = list(string)
}
variable "onprem_public_ip" {
  type = string
}
variable "onprem_cidrs" {
  type = list(string)
}
variable "ssh_public_key" {
  type = string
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
variable "vpn_shared_key" {
  type      = string
  sensitive = true
}
