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
variable "zones" {
  type    = list(string)
  default = ["1", "2", "3"]
}
variable "sku" {
  type    = string
  default = "VpnGw2AZ"
}
variable "onprem_public_ip" {
  type = string
}
variable "onprem_cidrs" {
  type = list(string)
}
variable "shared_key" {
  type      = string
  sensitive = true
}
