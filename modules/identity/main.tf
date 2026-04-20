# ============================================================
# modules/identity/main.tf — Azure AD & Managed Identity 模块
# ============================================================

# ─── User Assigned Managed Identity（供所有 VM 使用）────────
resource "azurerm_user_assigned_identity" "app" {
  name                = "id-app-001-${var.region_short}"
  resource_group_name = var.resource_group_name
  location            = var.location

  tags = merge(var.common_tags, {
    Region = var.region_short
    System = "identity"
  })
}

# ─── Azure AD 应用注册（每个业务系统）──────────────────────
resource "azuread_application" "systems" {
  for_each     = toset(var.system_names)
  display_name = "app-${each.value}-${var.region_short}"

  web {
    redirect_uris = ["https://${each.value}.example.com/callback"]
    implicit_grant {
      access_token_issuance_enabled = false
      id_token_issuance_enabled     = true
    }
  }

  required_resource_access {
    resource_app_id = "00000003-0000-0000-c000-000000000000" # Microsoft Graph

    resource_access {
      id   = "e1fe6dd8-ba31-4d61-89e7-88639da4683d" # User.Read
      type = "Scope"
    }
  }
}

resource "azuread_service_principal" "systems" {
  for_each   = azuread_application.systems
  client_id  = each.value.client_id

  tags = ["${each.key}", var.region_short]
}

# ─── Key Vault（存储凭据与密钥）─────────────────────────────
resource "azurerm_key_vault" "this" {
  name                        = "kv-identity-001-${var.region_short}"
  resource_group_name         = var.resource_group_name
  location                    = var.location
  enabled_for_disk_encryption = true
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  soft_delete_retention_days  = 7
  purge_protection_enabled    = true
  sku_name                    = "standard"

  # 启用 RBAC 授权（推荐方式，替代传统 access policy）
  enable_rbac_authorization = true

  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }

  tags = merge(var.common_tags, {
    Region = var.region_short
    System = "identity"
  })
}

data "azurerm_client_config" "current" {}

# 给 App Identity 分配 Key Vault Secrets User 角色
resource "azurerm_role_assignment" "kv_secrets_user" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.app.principal_id
}

# 给当前部署者分配 Key Vault Administrator 角色
resource "azurerm_role_assignment" "kv_admin" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = data.azurerm_client_config.current.object_id
}

# ─── 各系统托管标识角色分配 ──────────────────────────────────
# Storage Blob Data Contributor 角色
resource "azurerm_role_assignment" "storage_contributor" {
  for_each             = toset(var.storage_account_ids)
  scope                = each.value
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.app.principal_id
}
