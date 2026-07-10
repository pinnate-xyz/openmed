resource "azurerm_resource_group" "openmed" {
  name     = "rg-openmed-${var.environment}"
  location = var.location
}

module "vnet" {
  source              = "Azure/vnet/azurerm"
  version             = "~> 4.0"
  resource_group_name = azurerm_resource_group.openmed.name
  vnet_location       = var.location
  vnet_name           = "vnet-openmed-${var.environment}"
  address_space       = [var.vnet_cidr]

  use_for_each = true

  subnet_names    = ["aks", "appgw"]
  subnet_prefixes = ["10.20.1.0/24", "10.20.2.0/24"]
}
