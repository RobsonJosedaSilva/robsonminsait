resource "azurerm_consumption_budget_resource_group" "this" {
  name              = var.name
  resource_group_id = var.resource_group_id
  amount            = var.amount
  time_grain        = "Monthly"
  time_period {
    start_date = var.start_date
  }
  notification {
    threshold      = 80
    operator       = "GreaterThan"
    contact_emails = [var.email]
  }
}
