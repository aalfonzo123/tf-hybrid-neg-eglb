resource "google_service_account" "backend-sa" {
  account_id   = "backend-sa"
  display_name = "Service Account for backend VMs"
}

resource "google_compute_instance" "server-vm" {
  name                      = "server-vm"
  machine_type              = "e2-medium"
  zone                      = "us-west4-a"
  allow_stopping_for_update = true

  metadata = {
    enable-oslogin = "TRUE"
    startup-script = <<-EOF
 #! /bin/bash
 echo '
import http.server
import socketserver

PORT = 8000

class CustomHandler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        # Set the response status code
        self.send_response(200)
        
        # Set the headers (e.g., Content-type)
        self.send_header("Content-type", "text/html")
        self.end_headers()
        
        # Send the response body
        response = b"<html><head><title>Basic Webserver</title></head>"
        response += b"<body><h1>Hello from a Python Web Server remote!</h1>"
        response += b"<p>You accessed path: " + self.path.encode() + b"</p></body></html>"
        self.wfile.write(response)

# Create the TCP server
with socketserver.TCPServer(("", PORT), CustomHandler) as httpd:
    print(f"Serving custom response at port {PORT}")
    print("To stop the server, press Ctrl+C")
    
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print("\nServer stopped.")
        httpd.server_close()
' > basic_webserver.py
nohup python3 /basic_webserver.py > /var/log/basic_webserver.log 2>&1 &
  EOF
  }

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  shielded_instance_config {
    enable_secure_boot = true
  }

  network_interface {
    subnetwork = google_compute_subnetwork.vpc-2-us-west4.id
  }

  scheduling {
    provisioning_model = "SPOT"
    # provisioning_model = "STANDARD"
    preemptible                 = true
    automatic_restart           = false
    instance_termination_action = "STOP"
  }

  service_account {
    email  = google_service_account.backend-sa.email
    scopes = ["cloud-platform"]
  }
}

