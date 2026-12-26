resource "azurerm_public_ip" "this" {
  name                = "pip-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.zones
  tags                = var.tags
}

resource "azurerm_firewall_policy" "this" {
  name                     = "afwp-${var.name}"
  location                 = var.location
  resource_group_name      = var.resource_group_name
  sku                      = var.sku_tier
  threat_intelligence_mode = "Deny"
  tags                     = var.tags
  dns {
    proxy_enabled = true
  }
  dynamic "intrusion_detection" {
    for_each = var.sku_tier == "Premium" ? [1] : []
    content {
      mode = "Deny"
    }
  }
}

resource "azurerm_firewall" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "AZFW_VNet"
  sku_tier            = var.sku_tier
  firewall_policy_id  = azurerm_firewall_policy.this.id
  zones               = var.zones
  tags                = var.tags
  ip_configuration {
    name                 = "ipconfig"
    subnet_id            = var.subnet_id
    public_ip_address_id = azurerm_public_ip.this.id
  }
}

# Somente saída; tráfego entre spokes não tem regra (negado por padrão)
resource "azurerm_firewall_policy_rule_collection_group" "egress" {
  name               = "rcg-egress"
  firewall_policy_id = azurerm_firewall_policy.this.id
  priority           = 200

  application_rule_collection {
    name     = "allow-web"
    priority = 200
    action   = "Allow"
    rule {
      name                  = "aks"
      source_addresses      = var.spoke_cidrs
      destination_fqdn_tags = ["AzureKubernetesService"]
      protocols {
        type = "Https"
        port = 443
      }
    }
    rule {
      name              = "plataforma"
      source_addresses  = concat(var.spoke_cidrs, [var.runner_cidr])
      destination_fqdns = var.allowed_fqdns
      protocols {
        type = "Https"
        port = 443
      }
    }
    rule {
      name              = "ubuntu"
      source_addresses  = concat(var.spoke_cidrs, [var.runner_cidr])
      destination_fqdns = ["azure.archive.ubuntu.com", "security.ubuntu.com"]
      protocols {
        type = "Http"
        port = 80
      }
    }
  }

  network_rule_collection {
    name     = "allow-infra"
    priority = 210
    action   = "Allow"
    rule {
      name                  = "ntp"
      protocols             = ["UDP"]
      source_addresses      = var.spoke_cidrs
      destination_addresses = ["*"]
      destination_ports     = ["123"]
    }
  }
}
