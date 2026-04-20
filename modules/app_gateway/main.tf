# ============================================================
# modules/app_gateway/main.tf — Application Gateway v2 + WAF
# ============================================================

resource "azurerm_public_ip" "this" {
  name                = "${var.system_short}-pip-agw-001-${var.region_short}"
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]

  tags = merge(var.common_tags, {
    Region = var.region_short
    System = var.system_short
  })
}

# WAF Policy
resource "azurerm_web_application_firewall_policy" "this" {
  name                = "${var.system_short}-wafpolicy-001-${var.region_short}"
  resource_group_name = var.resource_group_name
  location            = var.location

  policy_settings {
    enabled                     = true
    mode                        = "Prevention"
    request_body_check          = true
    file_upload_limit_in_mb     = 100
    max_request_body_size_in_kb = 128
  }

  managed_rules {
    managed_rule_set {
      type    = "OWASP"
      version = "3.2"
    }
    managed_rule_set {
      type    = "Microsoft_BotManagerRuleSet"
      version = "0.1"
    }
  }

  tags = merge(var.common_tags, {
    Region = var.region_short
    System = var.system_short
  })
}

locals {
  agw_name                  = "${var.system_short}-agw-001-${var.region_short}"
  frontend_ip_config_name   = "feip-${var.system_short}-001"
  frontend_port_name_http   = "feport-http-${var.system_short}"
  frontend_port_name_https  = "feport-https-${var.system_short}"
  backend_pool_name         = "bepool-${var.system_short}-001"
  backend_http_settings     = "behttps-${var.system_short}-001"
  http_listener_name        = "listener-http-${var.system_short}-001"
  https_listener_name       = "listener-https-${var.system_short}-001"
  request_routing_rule_name = "rule-${var.system_short}-001"
}

resource "azurerm_application_gateway" "this" {
  name                = local.agw_name
  resource_group_name = var.resource_group_name
  location            = var.location

  firewall_policy_id = azurerm_web_application_firewall_policy.this.id

  sku {
    name     = "WAF_v2"
    tier     = "WAF_v2"
    capacity = 2
  }

  zones = ["1", "2", "3"]

  gateway_ip_configuration {
    name      = "gwip-${var.system_short}-001"
    subnet_id = var.subnet_id
  }

  frontend_port {
    name = local.frontend_port_name_http
    port = 80
  }

  frontend_port {
    name = local.frontend_port_name_https
    port = 443
  }

  frontend_ip_configuration {
    name                 = local.frontend_ip_config_name
    public_ip_address_id = azurerm_public_ip.this.id
  }

  backend_address_pool {
    name = local.backend_pool_name
  }

  backend_http_settings {
    name                  = local.backend_http_settings
    cookie_based_affinity = "Disabled"
    path                  = "/"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 60
  }

  http_listener {
    name                           = local.http_listener_name
    frontend_ip_configuration_name = local.frontend_ip_config_name
    frontend_port_name             = local.frontend_port_name_http
    protocol                       = "Http"
  }

  http_listener {
    name                           = local.https_listener_name
    frontend_ip_configuration_name = local.frontend_ip_config_name
    frontend_port_name             = local.frontend_port_name_https
    protocol                       = "Https"
    ssl_certificate_name           = var.ssl_certificate_name != "" ? var.ssl_certificate_name : null
    firewall_policy_id             = azurerm_web_application_firewall_policy.this.id
  }

  request_routing_rule {
    name                       = local.request_routing_rule_name
    rule_type                  = "Basic"
    http_listener_name         = local.http_listener_name
    backend_address_pool_name  = local.backend_pool_name
    backend_http_settings_name = local.backend_http_settings
    priority                   = 100
  }

  waf_configuration {
    enabled          = true
    firewall_mode    = "Prevention"
    rule_set_type    = "OWASP"
    rule_set_version = "3.2"
  }

  autoscale_configuration {
    min_capacity = 1
    max_capacity = 10
  }

  tags = merge(var.common_tags, {
    Region = var.region_short
    System = var.system_short
  })

  lifecycle {
    ignore_changes = [
      ssl_certificate,
      http_listener,
    ]
  }
}
