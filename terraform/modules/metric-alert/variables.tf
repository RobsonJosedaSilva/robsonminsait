variable "name" {
  type = string
}
variable "resource_group_name" {
  type = string
}
variable "scope" {
  type = string
}
variable "metric_namespace" {
  type = string
}
variable "metric_name" {
  type = string
}
variable "threshold" {
  type = number
}
variable "action_group_id" {
  type = string
}
variable "tags" {
  type = map(string)
}
