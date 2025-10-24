resource "google_compute_network" "vpc-2" {
  name                    = "vpc-2"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "vpc-2-us-west4" {
  name          = "vpc-2-us-west4"
  ip_cidr_range = var.vpc-2-cidr
  region        = "us-west4"
  network       = google_compute_network.vpc-2.id
}

resource "google_compute_firewall" "vpc-2-allow-iap" {
  name    = "vpc-2-allow-iap"
  network = google_compute_network.vpc-2.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["35.235.240.0/20"]
}
