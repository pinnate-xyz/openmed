resource "kubernetes_storage_class" "pd_cmek" {
  metadata {
    name = "pd-cmek"
  }
  storage_provisioner = "pd.csi.storage.gke.io"
  volume_binding_mode = "WaitForFirstConsumer"
  parameters = {
    type                    = "pd-ssd"
    disk-encryption-kms-key = google_kms_crypto_key.pd_key.id
  }
  depends_on = [module.gke]
}

resource "google_compute_security_policy" "openmed_waf" {
  name        = "openmed-waf-${var.environment}"
  description = "Cloud Armor WAF for OpenMed"
  project     = var.project_id

  rule {
    action   = "allow"
    priority = "2147483647"
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    description = "Default allow"
  }

  rule {
    action   = "deny(403)"
    priority = "1000"
    match {
      expr {
        expression = "evaluatePreconfiguredExpr('cve-canary')"
      }
    }
    description = "Block known vulnerabilities"
  }
}

resource "helm_release" "openmed" {
  name      = "openmed"
  chart     = "../../helm/openmed-service"
  namespace = "default"

  set {
    name  = "persistence.storageClassName"
    value = kubernetes_storage_class.pd_cmek.metadata[0].name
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
    value = "gce"
  }

  set {
    name  = "service.annotations.cloud\\.google\\.com/backend-config"
    value = "{\\\"default\\\": \\\"openmed-backend-config\\\"}"
  }

  depends_on = [kubernetes_storage_class.pd_cmek]
}

resource "kubernetes_manifest" "backend_config" {
  manifest = {
    apiVersion = "cloud.google.com/v1"
    kind       = "BackendConfig"
    metadata = {
      name      = "openmed-backend-config"
      namespace = "default"
    }
    spec = {
      securityPolicy = {
        name = google_compute_security_policy.openmed_waf.name
      }
    }
  }
  depends_on = [module.gke]
}
