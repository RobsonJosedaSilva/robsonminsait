address_space   = "10.0.0.0/16"
spoke_cidrs     = ["10.1.0.0/16", "10.2.0.0/16", "10.3.0.0/16"]
internal_domain = "interno.exemplo.com.br" # usar um domínio próprio
acr_name        = "acrfluxocaixarobson"
owner           = "arquitetura"
cost_center     = "arquitetura"
criticidade     = "alta"
allowed_fqdns = [
  "login.microsoftonline.com", "management.azure.com", "*.monitor.azure.com", "*.applicationinsights.azure.com",
  "github.com", "api.github.com", "*.githubusercontent.com", "*.actions.githubusercontent.com",
  "registry.terraform.io", "releases.hashicorp.com", "pypi.org", "files.pythonhosted.org", "apt.postgresql.org",
]
