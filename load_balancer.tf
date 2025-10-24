data "google_project" "current" {}

module "gce-lb-https" {
  # see: https://github.com/terraform-google-modules/terraform-google-lb-http/blob/main/modules/dynamic_backends/README.md
  source                = "GoogleCloudPlatform/lb-http/google//modules/dynamic_backends"
  version               = "~> 12.0"
  name                  = "lb-demo"
  project               = data.google_project.current.project_id
  firewall_projects     = [data.google_project.current.project_id]
  firewall_networks     = [google_compute_network.vpc-2.id]
  load_balancing_scheme = "EXTERNAL_MANAGED"

  backends = {
    default = {
      protocol   = "HTTP"
      enable_cdn = false
      groups = [{
        group          = google_compute_network_endpoint_group.hybrid-neg-2.self_link
        balancing_mode = "RATE"
        max_rate       = 10
      }]

      health_check = {
        request_path = "/"
        port         = google_compute_network_endpoint_group.hybrid-neg-2.default_port
      }

      log_config = {
        enable      = true
        sample_rate = 1.0
      }

      iap_config = {
        enable = false
      }
    }
  }
}
