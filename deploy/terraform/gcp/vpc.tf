module "vpc" {
  source  = "terraform-google-modules/network/google"
  version = "~> 9.0"

  project_id   = var.project_id
  network_name = "openmed-${var.environment}-vpc"
  routing_mode = "GLOBAL"

  subnets = [
    {
      subnet_name           = "subnet-01"
      subnet_ip             = var.vpc_cidr
      subnet_region         = var.region
      subnet_private_access = "true"
      subnet_flow_logs      = "true"
    }
  ]

  secondary_ranges = {
    subnet-01 = [
      {
        range_name    = "pod-ranges"
        ip_cidr_range = "192.168.0.0/18"
      },
      {
        range_name    = "svc-ranges"
        ip_cidr_range = "192.168.64.0/18"
      }
    ]
  }
}

module "cloud_nat" {
  source  = "terraform-google-modules/cloud-nat/google"
  version = "~> 5.0"

  project_id                         = var.project_id
  region                             = var.region
  router                             = "openmed-router-${var.environment}"
  network                            = module.vpc.network_name
  create_router                      = true
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}
