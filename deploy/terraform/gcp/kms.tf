resource "google_kms_key_ring" "openmed" {
  name     = "openmed-keyring-${var.environment}"
  location = var.region
  project  = var.project_id
}

resource "google_kms_crypto_key" "pd_key" {
  name            = "openmed-pd-key-${var.environment}"
  key_ring        = google_kms_key_ring.openmed.id
  rotation_period = "7776000s" # 90 days

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_kms_crypto_key_iam_binding" "gke_kms_binding" {
  crypto_key_id = google_kms_crypto_key.pd_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  members = [
    "serviceAccount:service-${data.google_project.project.number}@compute-system.iam.gserviceaccount.com"
  ]
}

data "google_project" "project" {
  project_id = var.project_id
}
