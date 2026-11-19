terraform {
  required_providers {
    oci = {
      source = "oracle/oci"
      version = "9.14.0"
    }
  }
}

provider "oci" {
  tenancy_ocid = var.oci_tenancy_ocid
  user_ocid = var.oci_user_ocid
  private_key_path = var.oci_private_key_path
  fingerprint = var.oci_fingerprint
  region = var.oci_region
}