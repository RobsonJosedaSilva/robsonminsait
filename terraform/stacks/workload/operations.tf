module "dlq_alert" {
  source              = "../../modules/metric-alert"
  name                = "alert-${local.name}-dlq"
  resource_group_name = module.rg.name
  scope               = module.servicebus.id
  metric_namespace    = "Microsoft.ServiceBus/namespaces"
  metric_name         = "DeadletteredMessages"
  threshold           = 0
  action_group_id     = module.monitoring.action_group_id
  tags                = local.tags
}

module "budget" {
  source            = "../../modules/budget"
  name              = "budget-${local.name}"
  resource_group_id = module.rg.id
  amount            = var.monthly_budget
  start_date        = var.budget_start_date
  email             = var.publisher_email
}

# Ativar quando o ambiente estiver em assinatura diferente da do hub
module "defender" {
  source = "../../modules/defender"
  count  = var.enable_defender ? 1 : 0
}
