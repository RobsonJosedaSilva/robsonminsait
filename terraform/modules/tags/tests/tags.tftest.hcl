variables {
  ambiente      = "prod"
  owner         = "time"
  cost_center   = "cc"
  criticidade   = "alta"
  classificacao = "confidencial"
  extra         = { ambiente = "outro" }
}

run "tags_padrao_prevalecem" {
  command = plan
  assert {
    condition     = output.tags["ambiente"] == "prod"
    error_message = "extra nao pode sobrescrever tag padrao"
  }
}

run "ambiente_invalido" {
  command = plan
  variables {
    ambiente = "dev"
  }
  expect_failures = [var.ambiente]
}
