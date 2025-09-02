locals {
  env = lower(var.environment)

  rg_name = "${var.name_prefix}-${local.env}-rg"

  # SA must be 3-24 chars, lowercase letters/digits only
  sa_base = lower(replace("${var.name_prefix}${local.env}${var.unique_suffix}", "/[^a-z0-9]/", ""))
  sa_name = substr(sa_base, 0, 24)

  base_tags = {
    environment = local.env
    managed-by  = "terraform"
  }

  tags = merge(base_tags, var.tags)
}

resource "azurerm_resource_group" "rg" {
  name     = local.rg_name
  location = var.location
  tags     = local.tags
}

resource "azurerm_storage_account" "sa" {
  name                     = local.sa_name
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"
  tags                     = local.tags
}

output "resource_group_name"  { value = azurerm_resource_group.rg.name }
output "storage_account_name" { value = azurerm_storage_account.sa.name }
