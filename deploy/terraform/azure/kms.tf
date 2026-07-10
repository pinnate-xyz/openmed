data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "openmed" {
  name                     = "kv-openmed-${var.environment}"
  location                 = azurerm_resource_group.openmed.location
  resource_group_name      = azurerm_resource_group.openmed.name
  tenant_id                = data.azurerm_client_config.current.tenant_id
  sku_name                 = "standard"
  purge_protection_enabled = true

  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = data.azurerm_client_config.current.object_id

    key_permissions = [
      "Create",
      "Delete",
      "Get",
      "Purge",
      "Recover",
      "Update",
      "GetRotationPolicy",
      "SetRotationPolicy"
    ]
  }
}

resource "azurerm_key_vault_key" "disk_key" {
  name         = "openmed-disk-key"
  key_vault_id = azurerm_key_vault.openmed.id
  key_type     = "RSA"
  key_size     = 2048

  key_opts = [
    "decrypt",
    "encrypt",
    "sign",
    "unwrapKey",
    "verify",
    "wrapKey",
  ]
}

resource "azurerm_disk_encryption_set" "openmed" {
  name                = "des-openmed-${var.environment}"
  resource_group_name = azurerm_resource_group.openmed.name
  location            = azurerm_resource_group.openmed.location
  key_vault_key_id    = azurerm_key_vault_key.disk_key.id

  identity {
    type = "SystemAssigned"
  }
}

resource "azurerm_key_vault_access_policy" "des" {
  key_vault_id = azurerm_key_vault.openmed.id
  tenant_id    = azurerm_disk_encryption_set.openmed.identity[0].tenant_id
  object_id    = azurerm_disk_encryption_set.openmed.identity[0].principal_id

  key_permissions = [
    "Get",
    "WrapKey",
    "UnwrapKey"
  ]
}
