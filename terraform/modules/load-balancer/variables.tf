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
variable "rules" {
  type = map(object({ frontend_ip = string, port = number, probe_port = number, probe_protocol = string, probe_path = optional(string) }))
}
variable "members" {
  type = map(object({ nic_id = string, pool = string }))
}
