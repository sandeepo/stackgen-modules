resource "azurerm_cdn_profile" "cdn_profile" {
  resource_group_name = var.resource_group_name
  location            = var.location
  name                = var.profile_name

  sku = var.sku
}

resource "azurerm_cdn_endpoint" "cdn_endpoint" {
  for_each = { for idx, endpoint in var.endpoints : endpoint.name => endpoint }

  resource_group_name = var.resource_group_name
  location            = var.location

  name         = each.value.name
  profile_name = azurerm_cdn_profile.cdn_profile.name

  origin_host_header            = each.value.origin_host_header
  querystring_caching_behaviour = each.value.querystring_caching_behaviour

  is_http_allowed        = each.value.is_http_allowed
  is_https_allowed       = each.value.is_https_allowed
  is_compression_enabled = each.value.is_compression_enabled

  origin {
    name      = each.value.origin_name
    host_name = each.value.origin_host_name
  }
}




