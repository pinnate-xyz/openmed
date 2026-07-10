resource "kubernetes_storage_class" "managed_csi_cmek" {
  metadata {
    name = "managed-csi-cmek"
  }
  storage_provisioner = "disk.csi.azure.com"
  volume_binding_mode = "WaitForFirstConsumer"
  parameters = {
    skuname             = "Premium_LRS"
    diskEncryptionSetID = azurerm_disk_encryption_set.openmed.id
  }
  depends_on = [module.aks]
}

resource "azurerm_web_application_firewall_policy" "openmed" {
  name                = "waf-openmed-${var.environment}"
  resource_group_name = azurerm_resource_group.openmed.name
  location            = azurerm_resource_group.openmed.location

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
  }
}

resource "helm_release" "openmed" {
  name      = "openmed"
  chart     = "../../helm/openmed-service"
  namespace = "default"

  set {
    name  = "persistence.storageClassName"
    value = kubernetes_storage_class.managed_csi_cmek.metadata[0].name
  }

  set {
    name  = "autoscaling.enabled"
    value = "true"
  }

  set {
    name  = "networkPolicy.enabled"
    value = "true"
  }

  set {
    name  = "ingress.enabled"
    value = "true"
  }

  set {
    name  = "ingress.className"
    value = "azure/application-gateway"
  }

  depends_on = [kubernetes_storage_class.managed_csi_cmek]
}
