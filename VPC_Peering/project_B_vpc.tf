# Project B - Accepter Side
provider "google" {
  project = "project-b"
  region  = "us-central1"
}

# VPC in Project B
resource "google_compute_network" "vpc_b" {
  name                    = "vpc-project-b"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet_b" {
  name          = "subnet-b"
  ip_cidr_range = "10.2.0.0/24"  # Different CIDR than A
  region        = "us-central1"
  network       = google_compute_network.vpc_b.id
}

# Peering from B to A (required for bidirectional)
resource "google_compute_network_peering" "peering_b_to_a" {
  name         = "peering-b-to-a"
  network      = google_compute_network.vpc_b.self_link
  peer_network = "projects/project-a/global/networks/vpc-project-a"
}