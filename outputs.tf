output "instance_name" {
  value = google_compute_instance.web.name
}

output "public_ip" {
  value = google_compute_address.web_ip.address
}

output "app_url" {
  value = "http://${google_compute_address.web_ip.address}"
}
