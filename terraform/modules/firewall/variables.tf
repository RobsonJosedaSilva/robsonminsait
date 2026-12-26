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
variable "sku_tier" {
  type    = string
  default = "Premium"
}
variable "spoke_cidrs" {
  type = list(string)
}
variable "runner_cidr" {
  type = string
}
variable "allowed_fqdns" {
  type = list(string)
}
