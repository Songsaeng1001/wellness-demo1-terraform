terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

resource "google_compute_address" "web_ip" {
  name   = "${var.instance_name}-ip"
  region = var.region
}

resource "google_compute_firewall" "allow_http" {
  name    = "${var.instance_name}-allow-http"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["wellness-web"]
}

resource "google_compute_instance" "web" {
  name         = var.instance_name
  machine_type = var.machine_type
  zone         = var.zone
  tags         = ["wellness-web"]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2204-lts"
      size  = 20
      type  = "pd-balanced"
    }
  }

  network_interface {
    network = "default"

    access_config {
      nat_ip = google_compute_address.web_ip.address
    }
  }

  metadata = {
    startup-script = templatefile("${path.module}/startup.sh", {
      web_repo_url  = var.web_repo_url
      app_port      = var.app_port
      database_url  = var.database_url
      jwt_secret    = var.jwt_secret
      password_salt = var.password_salt
      mongodb_uri   = var.mongodb_uri
    })
  }

  service_account {
    scopes = ["cloud-platform"]
  }

  depends_on = [
    google_compute_firewall.allow_http
  ]
}
