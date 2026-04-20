# ============================================================
# modules/vm/main.tf — Linux VM 模块（含 User Assigned Identity）
# ============================================================

resource "azurerm_availability_set" "this" {
  name                         = "avset-${var.system_short}-001-${var.region_short}"
  resource_group_name          = var.resource_group_name
  location                     = var.location
  platform_fault_domain_count  = 2
  platform_update_domain_count = 5
  managed                      = true

  tags = merge(var.common_tags, {
    Region = var.region_short
    System = var.system_short
  })
}

resource "azurerm_network_interface" "this" {
  count               = var.vm_count
  name                = "nic-${var.system_short}-vm-${format("%03d", count.index + 1)}-${var.region_short}"
  resource_group_name = var.resource_group_name
  location            = var.location

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = merge(var.common_tags, {
    Region = var.region_short
    System = var.system_short
  })
}

resource "azurerm_linux_virtual_machine" "this" {
  count               = var.vm_count
  name                = "${var.system_short}-vm-${format("%03d", count.index + 1)}-${var.region_short}"
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = var.vm_size
  admin_username      = var.admin_username
  availability_set_id = azurerm_availability_set.this.id

  disable_password_authentication = false
  admin_password                  = var.admin_password

  network_interface_ids = [
    azurerm_network_interface.this[count.index].id
  ]

  os_disk {
    name                 = "${var.system_short}-osdisk-${format("%03d", count.index + 1)}-${var.region_short}"
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
    disk_size_gb         = 128
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  identity {
    type         = "UserAssigned"
    identity_ids = var.identity_ids
  }

  boot_diagnostics {
    storage_account_uri = null
  }

  tags = merge(var.common_tags, {
    Region = var.region_short
    System = var.system_short
  })
}
