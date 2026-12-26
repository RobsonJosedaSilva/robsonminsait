locals {
  tags = merge(var.extra, {
    projeto               = var.projeto
    ambiente              = var.ambiente
    owner                 = var.owner
    "cost-center"         = var.cost_center
    criticidade           = var.criticidade
    "classificacao-dados" = var.classificacao
    "gerenciado-por"      = "terraform"
  })
}
