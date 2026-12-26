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
variable "size" {
  type = string
}
variable "zone" {
  type    = string
  default = null
}
variable "ssh_public_key" {
  type = string
}
variable "admin_username" {
  type    = string
  default = "azureadmin"
}
variable "data_disk_gb" {
  type    = number
  default = 0
}
