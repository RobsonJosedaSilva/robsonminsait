resource "azurerm_monitor_metric_alert" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  scopes              = [var.scope]
  tags                = var.tags
  criteria {
    metric_namespace = var.metric_namespace
    metric_name      = var.metric_name
    aggregation      = "Maximum"
    operator         = "GreaterThan"
    threshold        = var.threshold
  }
  action {
    action_group_id = var.action_group_id
  }
}
