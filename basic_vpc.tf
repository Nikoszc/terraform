# 1. PROVIDER
provider "google" {
  project = "your-project-id"
  region  = "us-central1"
}

# 2. VPC
resource "google_compute_network" "my_vpc" {
  name                    = "production-vpc"
  auto_create_subnetworks = false
  routing_mode           = "REGIONAL"
}

# 3. SUBNETS
resource "google_compute_subnetwork" "web_subnet" {
  name          = "web-subnet"
  ip_cidr_range = "10.0.1.0/24"
  region        = "us-central1"
  network       = google_compute_network.my_vpc.id
}

resource "google_compute_subnetwork" "db_subnet" {
  name          = "db-subnet"
  ip_cidr_range = "10.0.2.0/24"
  region        = "us-central1"
  network       = google_compute_network.my_vpc.id
  private_ip_google_access = true
}

# 4. FIREWALL RULES
# Internal SSH (within VPC only)
resource "google_compute_firewall" "allow_internal_ssh" {
  name    = "allow-internal-ssh"
  network = google_compute_network.my_vpc.name
  
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
  
  source_ranges = ["10.0.0.0/8"]  # Internal traffic only
  target_tags   = ["ssh-server"]
}

# Web traffic (public)
resource "google_compute_firewall" "allow_http_https" {
  name    = "allow-http-https"
  network = google_compute_network.my_vpc.name
  
  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }
  
  source_ranges = ["0.0.0.0/0"]  # From internet
  target_tags   = ["http-server"]
}

# Database traffic (web to db only)
resource "google_compute_firewall" "allow_db" {
  name    = "allow-db"
  network = google_compute_network.my_vpc.name
  
  allow {
    protocol = "tcp"
    ports    = ["3306", "5432"]  # MySQL/PostgreSQL
  }
  
  source_ranges = ["10.0.1.0/24"]  # Only from web subnet
  target_tags   = ["database"]
}

# Default deny (implied - all other traffic blocked)