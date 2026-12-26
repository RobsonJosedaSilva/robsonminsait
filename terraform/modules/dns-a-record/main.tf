resource "azurerm_private_dns_a_record" "this" {
  name                = var.name
  private_dns_zone_id = var.private_dns_zone_id
  ttl                 = 300
  records             = [var.ip]
  tags                = var.tags
}
