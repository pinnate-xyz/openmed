module "aks" {
  source  = "Azure/aks/azurerm"
  version = "~> 8.0"

  cluster_name            = "aks-openmed-${var.environment}"
  resource_group_name     = azurerm_resource_group.openmed.name
  prefix                  = "openmed"
  vnet_subnet_id          = module.vnet.vnet_subnets_name_id["aks"]
  os_disk_type            = "Ephemeral"
  private_cluster_enabled = true

  oidc_issuer_enabled       = true
  workload_identity_enabled = true

  agents_pool_name    = "inference"
  agents_size         = "Standard_F4s_v2"
  agents_count        = 2
  agents_min_count    = 1
  agents_max_count    = 10
  enable_auto_scaling = true

  green_field_application_gateway_for_ingress = {
    name      = "appgw-openmed-${var.environment}"
    subnet_id = module.vnet.vnet_subnets_name_id["appgw"]
  }
}
