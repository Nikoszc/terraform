# In Project B's Terraform
resource "google_project_iam_member" "network_admin" {
  project = "project-b"
  role    = "roles/compute.networkAdmin"
  member  = "serviceAccount:service-account@project-a.iam.gserviceaccount.com"
}