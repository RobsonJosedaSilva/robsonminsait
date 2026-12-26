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
variable "sku_name" {
  type = string
}
variable "publisher_email" {
  type = string
}
variable "public_network_access" {
  type = bool
}
variable "backend_host" {
  type = string
}
variable "tenant_id" {
  type = string
}
variable "audience" {
  type = string
}
