variable "assignments" {
  type = map(object({ scope = string, role = string, principal_id = string }))
}
