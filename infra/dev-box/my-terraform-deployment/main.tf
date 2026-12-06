terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 1.10.0"
    }
  }
}

provider "google" {
  project = "gaa-mc-agentic-dev-5516"
  region  = "us-central1"
}

resource "google_storage_bucket" "my_bucket" {
  name          = "gaa-mc-agentic-dev-5516-tf-bucket"
  location      = "US"
  force_destroy = true

  public_access_prevention = "enforced"
}
