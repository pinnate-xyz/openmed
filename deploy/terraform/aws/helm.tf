resource "helm_release" "openmed" {
  name      = "openmed"
  chart     = "../../helm/openmed-service"
  namespace = "default"

  set {
    name  = "persistence.storageClassName"
    value = kubernetes_storage_class.ebs_sc.metadata[0].name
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
    value = "alb"
  }

  set {
    name  = "ingress.annotations.alb\\.ingress\\.kubernetes\\.io/scheme"
    value = "internal"
  }

  set {
    name  = "ingress.annotations.alb\\.ingress\\.kubernetes\\.io/target-type"
    value = "ip"
  }

  depends_on = [kubernetes_storage_class.ebs_sc]
}
