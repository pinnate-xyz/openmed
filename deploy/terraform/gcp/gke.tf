module "gke" {
  source  = "terraform-google-modules/kubernetes-engine/google//modules/private-cluster"
  version = "~> 30.0"

  project_id = var.project_id
  name       = "openmed-${var.environment}"
  region     = var.region
  network    = module.vpc.network_name
  subnetwork = module.vpc.subnets_names[0]

  ip_range_pods     = "pod-ranges"
  ip_range_services = "svc-ranges"

  enable_private_endpoint = true
  enable_private_nodes    = true
  master_ipv4_cidr_block  = "172.16.0.0/28"

  master_authorized_networks = [
    {
      cidr_block   = "10.10.0.0/16"
      display_name = "VPC Internal"
    }
  ]

  node_pools = [
    {
      name               = "inference-pool"
      machine_type       = "c2-standard-4"
      min_count          = 1
      max_count          = 10
      local_ssd_count    = 0
      disk_size_gb       = 50
      disk_type          = "pd-ssd"
      auto_repair        = true
      auto_upgrade       = true
      enable_secure_boot = true
      boot_disk_kms_key  = google_kms_crypto_key.pd_key.id
    }
  ]
}
