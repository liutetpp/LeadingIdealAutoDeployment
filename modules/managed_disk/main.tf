# ============================================================
# modules/managed_disk/main.tf — Managed Disk 模块
# ============================================================

resource "azurerm_managed_disk" "this" {
  count                = var.disk_count
  name                 = "${var.system_short}-datadisk-${format("%03d", count.index + 1)}-${var.region_short}"
  resource_group_name  = var.resource_group_name
  location             = var.location
  storage_account_type = var.storage_account_type
  create_option        = "Empty"
  disk_size_gb         = var.disk_size_gb
  zone                 = tostring((count.index % 3) + 1)

  tags = merge(var.common_tags, {
    Region = var.region_short
    System = var.system_short
  })
}

resource "azurerm_virtual_machine_data_disk_attachment" "this" {
  count              = var.disk_count
  managed_disk_id    = azurerm_managed_disk.this[count.index].id
  virtual_machine_id = var.vm_ids[count.index % length(var.vm_ids)]
  lun                = count.index + 10
  caching            = "ReadWrite"
}
