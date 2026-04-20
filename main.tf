# ============================================================
# 根模块 main.tf — 调用所有子模块
# ============================================================

# ─────────────────────────────────────────
# 资源组
# ─────────────────────────────────────────

resource "azurerm_resource_group" "hub" {
  name     = "rg-hub-${var.primary_region_short}"
  location = var.primary_region
  tags = merge(var.common_tags, {
    Region = var.primary_region_short
    System = "hub"
  })
}

resource "azurerm_resource_group" "account" {
  name     = "rg-zh-${var.primary_region_short}"
  location = var.primary_region
  tags = merge(var.common_tags, {
    Region = var.primary_region_short
    System = "zh"
  })
}

resource "azurerm_resource_group" "ota" {
  name     = "rg-ota-${var.primary_region_short}"
  location = var.primary_region
  tags = merge(var.common_tags, {
    Region = var.primary_region_short
    System = "ota"
  })
}

resource "azurerm_resource_group" "entertainment" {
  name     = "rg-yl-${var.primary_region_short}"
  location = var.primary_region
  tags = merge(var.common_tags, {
    Region = var.primary_region_short
    System = "yl"
  })
}

resource "azurerm_resource_group" "sales_order" {
  name     = "rg-xsdd-${var.primary_region_short}"
  location = var.primary_region
  tags = merge(var.common_tags, {
    Region = var.primary_region_short
    System = "xsdd"
  })
}

resource "azurerm_resource_group" "after_sales" {
  name     = "rg-shfw-${var.primary_region_short}"
  location = var.primary_region
  tags = merge(var.common_tags, {
    Region = var.primary_region_short
    System = "shfw"
  })
}

resource "azurerm_resource_group" "identity" {
  name     = "rg-identity-${var.primary_region_short}"
  location = var.primary_region
  tags = merge(var.common_tags, {
    Region = var.primary_region_short
    System = "identity"
  })
}

# ─────────────────────────────────────────
# Identity 模块
# ─────────────────────────────────────────

module "identity" {
  source              = "./modules/identity"
  resource_group_name = azurerm_resource_group.identity.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  common_tags         = var.common_tags
}

# ─────────────────────────────────────────
# Hub 网络模块
# ─────────────────────────────────────────

module "hub_network" {
  source              = "./modules/network"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "hub"
  vnet_address_space  = [var.hub_vnet_address_space]
  subnets             = var.hub_subnets
  common_tags         = var.common_tags
}

# ─────────────────────────────────────────
# 账户系统 (zh) 网络
# ─────────────────────────────────────────

module "account_network" {
  source             = "./modules/network"
  resource_group_name = azurerm_resource_group.account.name
  location           = var.primary_region
  region_short       = var.primary_region_short
  system_short       = "zh"
  vnet_address_space = [var.account_vnet_address_space]
  subnets = {
    application = { address_prefix = "10.1.1.0/24" }
    data        = { address_prefix = "10.1.2.0/24" }
  }
  common_tags = var.common_tags
}

module "account_peering_to_hub" {
  source                    = "./modules/network/peering"
  peering_name              = "peer-zh-to-hub-${var.primary_region_short}"
  resource_group_name       = azurerm_resource_group.account.name
  local_vnet_id             = module.account_network.vnet_id
  remote_vnet_id            = module.hub_network.vnet_id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = false
  use_remote_gateways       = false
}

module "hub_peering_to_account" {
  source                    = "./modules/network/peering"
  peering_name              = "peer-hub-to-zh-${var.primary_region_short}"
  resource_group_name       = azurerm_resource_group.hub.name
  local_vnet_id             = module.hub_network.vnet_id
  remote_vnet_id            = module.account_network.vnet_id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = false
  use_remote_gateways       = false
}

# ─────────────────────────────────────────
# OTA 系统网络
# ─────────────────────────────────────────

module "ota_network" {
  source             = "./modules/network"
  resource_group_name = azurerm_resource_group.ota.name
  location           = var.primary_region
  region_short       = var.primary_region_short
  system_short       = "ota"
  vnet_address_space = [var.ota_vnet_address_space]
  subnets = {
    application = { address_prefix = "10.2.1.0/24" }
    data        = { address_prefix = "10.2.2.0/24" }
  }
  common_tags = var.common_tags
}

module "ota_peering_to_hub" {
  source                    = "./modules/network/peering"
  peering_name              = "peer-ota-to-hub-${var.primary_region_short}"
  resource_group_name       = azurerm_resource_group.ota.name
  local_vnet_id             = module.ota_network.vnet_id
  remote_vnet_id            = module.hub_network.vnet_id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = false
  use_remote_gateways       = false
}

module "hub_peering_to_ota" {
  source                    = "./modules/network/peering"
  peering_name              = "peer-hub-to-ota-${var.primary_region_short}"
  resource_group_name       = azurerm_resource_group.hub.name
  local_vnet_id             = module.hub_network.vnet_id
  remote_vnet_id            = module.ota_network.vnet_id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = false
  use_remote_gateways       = false
}

# ─────────────────────────────────────────
# 娱乐系统 (yl) 网络
# ─────────────────────────────────────────

module "entertainment_network" {
  source             = "./modules/network"
  resource_group_name = azurerm_resource_group.entertainment.name
  location           = var.primary_region
  region_short       = var.primary_region_short
  system_short       = "yl"
  vnet_address_space = [var.entertainment_vnet_address_space]
  subnets = {
    application = { address_prefix = "10.3.1.0/24" }
    data        = { address_prefix = "10.3.2.0/24" }
  }
  common_tags = var.common_tags
}

module "entertainment_peering_to_hub" {
  source                    = "./modules/network/peering"
  peering_name              = "peer-yl-to-hub-${var.primary_region_short}"
  resource_group_name       = azurerm_resource_group.entertainment.name
  local_vnet_id             = module.entertainment_network.vnet_id
  remote_vnet_id            = module.hub_network.vnet_id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = false
  use_remote_gateways       = false
}

module "hub_peering_to_entertainment" {
  source                    = "./modules/network/peering"
  peering_name              = "peer-hub-to-yl-${var.primary_region_short}"
  resource_group_name       = azurerm_resource_group.hub.name
  local_vnet_id             = module.hub_network.vnet_id
  remote_vnet_id            = module.entertainment_network.vnet_id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = false
  use_remote_gateways       = false
}

# ─────────────────────────────────────────
# 销售订单系统 (xsdd) 网络
# ─────────────────────────────────────────

module "sales_order_network" {
  source             = "./modules/network"
  resource_group_name = azurerm_resource_group.sales_order.name
  location           = var.primary_region
  region_short       = var.primary_region_short
  system_short       = "xsdd"
  vnet_address_space = [var.sales_order_vnet_address_space]
  subnets = {
    application = { address_prefix = "10.4.1.0/24" }
    data        = { address_prefix = "10.4.2.0/24" }
  }
  common_tags = var.common_tags
}

module "sales_order_peering_to_hub" {
  source                    = "./modules/network/peering"
  peering_name              = "peer-xsdd-to-hub-${var.primary_region_short}"
  resource_group_name       = azurerm_resource_group.sales_order.name
  local_vnet_id             = module.sales_order_network.vnet_id
  remote_vnet_id            = module.hub_network.vnet_id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = false
  use_remote_gateways       = false
}

module "hub_peering_to_sales_order" {
  source                    = "./modules/network/peering"
  peering_name              = "peer-hub-to-xsdd-${var.primary_region_short}"
  resource_group_name       = azurerm_resource_group.hub.name
  local_vnet_id             = module.hub_network.vnet_id
  remote_vnet_id            = module.sales_order_network.vnet_id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = false
  use_remote_gateways       = false
}

# ─────────────────────────────────────────
# 售后服务系统 (shfw) 网络
# ─────────────────────────────────────────

module "after_sales_network" {
  source             = "./modules/network"
  resource_group_name = azurerm_resource_group.after_sales.name
  location           = var.primary_region
  region_short       = var.primary_region_short
  system_short       = "shfw"
  vnet_address_space = [var.after_sales_vnet_address_space]
  subnets = {
    application = { address_prefix = "10.5.1.0/24" }
    data        = { address_prefix = "10.5.2.0/24" }
  }
  common_tags = var.common_tags
}

module "after_sales_peering_to_hub" {
  source                    = "./modules/network/peering"
  peering_name              = "peer-shfw-to-hub-${var.primary_region_short}"
  resource_group_name       = azurerm_resource_group.after_sales.name
  local_vnet_id             = module.after_sales_network.vnet_id
  remote_vnet_id            = module.hub_network.vnet_id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = false
  use_remote_gateways       = false
}

module "hub_peering_to_after_sales" {
  source                    = "./modules/network/peering"
  peering_name              = "peer-hub-to-shfw-${var.primary_region_short}"
  resource_group_name       = azurerm_resource_group.hub.name
  local_vnet_id             = module.hub_network.vnet_id
  remote_vnet_id            = module.after_sales_network.vnet_id
  allow_forwarded_traffic   = true
  allow_gateway_transit     = false
  use_remote_gateways       = false
}

# ─────────────────────────────────────────
# Application Gateway + WAF (Hub)
# ─────────────────────────────────────────

module "hub_app_gateway" {
  source              = "./modules/app_gateway"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "hub"
  subnet_id           = module.hub_network.subnet_ids["internet_gateway"]
  common_tags         = var.common_tags
}

# ─────────────────────────────────────────
# 账户系统资源
# ─────────────────────────────────────────

module "account_vm" {
  source              = "./modules/vm"
  resource_group_name = azurerm_resource_group.account.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "zh"
  subnet_id           = module.account_network.subnet_ids["application"]
  vm_count            = 2
  vm_size             = var.vm_size_app
  admin_username      = var.vm_admin_username
  admin_password      = var.vm_admin_password
  identity_ids        = [module.identity.user_assigned_identity_id]
  common_tags         = var.common_tags
}

module "account_lb" {
  source              = "./modules/load_balancer"
  resource_group_name = azurerm_resource_group.account.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "zh"
  backend_vm_ids      = module.account_vm.vm_ids
  backend_nic_ids     = module.account_vm.nic_ids
  subnet_id           = module.account_network.subnet_ids["application"]
  common_tags         = var.common_tags
}

module "account_postgresql" {
  source              = "./modules/postgresql"
  resource_group_name = azurerm_resource_group.account.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "zh"
  delegated_subnet_id = module.account_network.subnet_ids["data"]
  private_dns_zone_id = module.hub_network.private_dns_zone_id
  admin_username      = var.pg_admin_username
  admin_password      = var.pg_admin_password
  sku_name            = var.pg_sku_name
  storage_mb          = var.pg_storage_mb
  pg_version          = var.pg_version
  common_tags         = var.common_tags
}

module "account_storage" {
  source              = "./modules/storage"
  resource_group_name = azurerm_resource_group.account.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "zh"
  common_tags         = var.common_tags
}

module "account_managed_disk" {
  source              = "./modules/managed_disk"
  resource_group_name = azurerm_resource_group.account.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "zh"
  disk_count          = 2
  vm_ids              = module.account_vm.vm_ids
  common_tags         = var.common_tags
}

# ─────────────────────────────────────────
# OTA 系统资源
# ─────────────────────────────────────────

module "ota_vm" {
  source              = "./modules/vm"
  resource_group_name = azurerm_resource_group.ota.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "ota"
  subnet_id           = module.ota_network.subnet_ids["application"]
  vm_count            = 2
  vm_size             = var.vm_size_app
  admin_username      = var.vm_admin_username
  admin_password      = var.vm_admin_password
  identity_ids        = [module.identity.user_assigned_identity_id]
  common_tags         = var.common_tags
}

module "ota_lb" {
  source              = "./modules/load_balancer"
  resource_group_name = azurerm_resource_group.ota.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "ota"
  backend_vm_ids      = module.ota_vm.vm_ids
  backend_nic_ids     = module.ota_vm.nic_ids
  subnet_id           = module.ota_network.subnet_ids["application"]
  common_tags         = var.common_tags
}

module "ota_postgresql" {
  source              = "./modules/postgresql"
  resource_group_name = azurerm_resource_group.ota.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "ota"
  delegated_subnet_id = module.ota_network.subnet_ids["data"]
  private_dns_zone_id = module.hub_network.private_dns_zone_id
  admin_username      = var.pg_admin_username
  admin_password      = var.pg_admin_password
  sku_name            = var.pg_sku_name
  storage_mb          = var.pg_storage_mb
  pg_version          = var.pg_version
  common_tags         = var.common_tags
}

module "ota_storage" {
  source              = "./modules/storage"
  resource_group_name = azurerm_resource_group.ota.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "ota"
  common_tags         = var.common_tags
}

module "ota_managed_disk" {
  source              = "./modules/managed_disk"
  resource_group_name = azurerm_resource_group.ota.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "ota"
  disk_count          = 2
  vm_ids              = module.ota_vm.vm_ids
  common_tags         = var.common_tags
}

# ─────────────────────────────────────────
# 娱乐系统 (yl) 资源
# ─────────────────────────────────────────

module "entertainment_vm" {
  source              = "./modules/vm"
  resource_group_name = azurerm_resource_group.entertainment.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "yl"
  subnet_id           = module.entertainment_network.subnet_ids["application"]
  vm_count            = 2
  vm_size             = var.vm_size_app
  admin_username      = var.vm_admin_username
  admin_password      = var.vm_admin_password
  identity_ids        = [module.identity.user_assigned_identity_id]
  common_tags         = var.common_tags
}

module "entertainment_lb" {
  source              = "./modules/load_balancer"
  resource_group_name = azurerm_resource_group.entertainment.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "yl"
  backend_vm_ids      = module.entertainment_vm.vm_ids
  backend_nic_ids     = module.entertainment_vm.nic_ids
  subnet_id           = module.entertainment_network.subnet_ids["application"]
  common_tags         = var.common_tags
}

module "entertainment_postgresql" {
  source              = "./modules/postgresql"
  resource_group_name = azurerm_resource_group.entertainment.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "yl"
  delegated_subnet_id = module.entertainment_network.subnet_ids["data"]
  private_dns_zone_id = module.hub_network.private_dns_zone_id
  admin_username      = var.pg_admin_username
  admin_password      = var.pg_admin_password
  sku_name            = var.pg_sku_name
  storage_mb          = var.pg_storage_mb
  pg_version          = var.pg_version
  common_tags         = var.common_tags
}

module "entertainment_storage" {
  source              = "./modules/storage"
  resource_group_name = azurerm_resource_group.entertainment.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "yl"
  common_tags         = var.common_tags
}

module "entertainment_managed_disk" {
  source              = "./modules/managed_disk"
  resource_group_name = azurerm_resource_group.entertainment.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "yl"
  disk_count          = 2
  vm_ids              = module.entertainment_vm.vm_ids
  common_tags         = var.common_tags
}

# ─────────────────────────────────────────
# 销售订单系统 (xsdd) 资源
# ─────────────────────────────────────────

module "sales_order_vm" {
  source              = "./modules/vm"
  resource_group_name = azurerm_resource_group.sales_order.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "xsdd"
  subnet_id           = module.sales_order_network.subnet_ids["application"]
  vm_count            = 2
  vm_size             = var.vm_size_app
  admin_username      = var.vm_admin_username
  admin_password      = var.vm_admin_password
  identity_ids        = [module.identity.user_assigned_identity_id]
  common_tags         = var.common_tags
}

module "sales_order_lb" {
  source              = "./modules/load_balancer"
  resource_group_name = azurerm_resource_group.sales_order.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "xsdd"
  backend_vm_ids      = module.sales_order_vm.vm_ids
  backend_nic_ids     = module.sales_order_vm.nic_ids
  subnet_id           = module.sales_order_network.subnet_ids["application"]
  common_tags         = var.common_tags
}

module "sales_order_postgresql" {
  source              = "./modules/postgresql"
  resource_group_name = azurerm_resource_group.sales_order.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "xsdd"
  delegated_subnet_id = module.sales_order_network.subnet_ids["data"]
  private_dns_zone_id = module.hub_network.private_dns_zone_id
  admin_username      = var.pg_admin_username
  admin_password      = var.pg_admin_password
  sku_name            = var.pg_sku_name
  storage_mb          = var.pg_storage_mb
  pg_version          = var.pg_version
  common_tags         = var.common_tags
}

module "sales_order_storage" {
  source              = "./modules/storage"
  resource_group_name = azurerm_resource_group.sales_order.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "xsdd"
  common_tags         = var.common_tags
}

module "sales_order_managed_disk" {
  source              = "./modules/managed_disk"
  resource_group_name = azurerm_resource_group.sales_order.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "xsdd"
  disk_count          = 2
  vm_ids              = module.sales_order_vm.vm_ids
  common_tags         = var.common_tags
}

# ─────────────────────────────────────────
# 售后服务系统 (shfw) 资源
# ─────────────────────────────────────────

module "after_sales_vm" {
  source              = "./modules/vm"
  resource_group_name = azurerm_resource_group.after_sales.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "shfw"
  subnet_id           = module.after_sales_network.subnet_ids["application"]
  vm_count            = 2
  vm_size             = var.vm_size_app
  admin_username      = var.vm_admin_username
  admin_password      = var.vm_admin_password
  identity_ids        = [module.identity.user_assigned_identity_id]
  common_tags         = var.common_tags
}

module "after_sales_lb" {
  source              = "./modules/load_balancer"
  resource_group_name = azurerm_resource_group.after_sales.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "shfw"
  backend_vm_ids      = module.after_sales_vm.vm_ids
  backend_nic_ids     = module.after_sales_vm.nic_ids
  subnet_id           = module.after_sales_network.subnet_ids["application"]
  common_tags         = var.common_tags
}

module "after_sales_postgresql" {
  source              = "./modules/postgresql"
  resource_group_name = azurerm_resource_group.after_sales.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "shfw"
  delegated_subnet_id = module.after_sales_network.subnet_ids["data"]
  private_dns_zone_id = module.hub_network.private_dns_zone_id
  admin_username      = var.pg_admin_username
  admin_password      = var.pg_admin_password
  sku_name            = var.pg_sku_name
  storage_mb          = var.pg_storage_mb
  pg_version          = var.pg_version
  common_tags         = var.common_tags
}

module "after_sales_storage" {
  source              = "./modules/storage"
  resource_group_name = azurerm_resource_group.after_sales.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "shfw"
  common_tags         = var.common_tags
}

module "after_sales_managed_disk" {
  source              = "./modules/managed_disk"
  resource_group_name = azurerm_resource_group.after_sales.name
  location            = var.primary_region
  region_short        = var.primary_region_short
  system_short        = "shfw"
  disk_count          = 2
  vm_ids              = module.after_sales_vm.vm_ids
  common_tags         = var.common_tags
}
