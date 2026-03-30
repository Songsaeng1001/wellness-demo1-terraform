variable "project_id" {
  description = "GCP Project ID"
  type        = string
  default     = "project-devops-491614"
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "asia-southeast1"
}

variable "zone" {
  description = "GCP zone"
  type        = string
  default     = "asia-southeast1-b"
}

variable "machine_type" {
  description = "VM machine type"
  type        = string
  default     = "e2-medium"
}

variable "instance_name" {
  description = "VM instance name"
  type        = string
  default     = "wellness-demo1-vm"
}

variable "web_repo_url" {
  description = "Git repo URL of web project"
  type        = string
  default     = "https://github.com/Songsaeng1001/wellness-demo1.git"
}

variable "app_port" {
  description = "Application port"
  type        = number
  default     = 3000
}

variable "database_url" {
  description = "PostgreSQL connection string"
  type        = string
  sensitive   = true
}

variable "jwt_secret" {
  description = "JWT secret"
  type        = string
  sensitive   = true
}

variable "password_salt" {
  description = "Password salt"
  type        = string
  sensitive   = true
}

variable "mongodb_uri" {
  description = "Dummy MongoDB URI for build compatibility"
  type        = string
  sensitive   = true
  default     = "mongodb://localhost:27017/dummy"
}
