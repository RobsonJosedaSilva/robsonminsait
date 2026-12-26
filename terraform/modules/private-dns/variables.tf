variable "resource_group_name" {
  type = string
}
variable "zones" {
  type = map(string)
}
variable "virtual_network_id" {
  type = string
}
variable "tags" {
  type = map(string)
}
