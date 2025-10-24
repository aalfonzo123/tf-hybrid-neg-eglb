resource "google_compute_network_endpoint_group" "hybrid-neg-2" {
  name                  = "hybrid-neg-2"
  network               = google_compute_network.vpc-2.id
  default_port          = "8000"
  zone                  = "us-west4-a"
  network_endpoint_type = "NON_GCP_PRIVATE_IP_PORT"
}

resource "google_compute_network_endpoint" "hybrid-neg-endpoint-2" {
  network_endpoint_group = google_compute_network_endpoint_group.hybrid-neg-2.name

  port       = google_compute_network_endpoint_group.hybrid-neg-2.default_port
  ip_address = google_compute_instance.server-vm.network_interface.0.network_ip
  zone       = google_compute_network_endpoint_group.hybrid-neg-2.zone
}