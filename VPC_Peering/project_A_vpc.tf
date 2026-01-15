# Project A VPC (Requester)


# Project A - Requester Side
provider "google" {
  project = "project-a"
  region  = "us-central1"
}

# VPC in Project A
resource "google_compute_network" "vpc_a" {
  name                    = "vpc-project-a"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet_a" {
  name          = "subnet-a"
  ip_cidr_range = "10.1.0.0/24"
  region        = "us-central1"
  network       = google_compute_network.vpc_a.id
}

# Peering from A to B
resource "google_compute_network_peering" "peering_a_to_b" {
  name         = "peering-a-to-b"
  network      = google_compute_network.vpc_a.self_link
  peer_network = "projects/project-b/global/networks/vpc-project-b"
}