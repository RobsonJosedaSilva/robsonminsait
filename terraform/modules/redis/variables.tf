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
variable "sku_name" {
  type = string
}
variable "high_availability" {
  type = bool
}
variable "principal_ids" {
  type = map(string)
}
