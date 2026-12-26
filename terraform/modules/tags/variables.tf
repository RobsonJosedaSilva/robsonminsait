variable "projeto" {
  type    = string
  default = "fluxo-caixa"
}
variable "extra" {
  type    = map(string)
  default = {}
}
variable "owner" {
  type = string
}
variable "cost_center" {
  type = string
}
variable "ambiente" {
  type = string
  validation {
    condition     = contains(["hub", "devqa", "uat", "prod"], var.ambiente)
    error_message = "ambiente deve ser um de: hub, devqa, uat, prod."
  }
}
variable "criticidade" {
  type = string
  validation {
    condition     = contains(["baixa", "media", "alta"], var.criticidade)
    error_message = "criticidade deve ser um de: baixa, media, alta."
  }
}
variable "classificacao" {
  type = string
  validation {
    condition     = contains(["publico", "interno", "confidencial"], var.classificacao)
    error_message = "classificacao deve ser um de: publico, interno, confidencial."
  }
}
