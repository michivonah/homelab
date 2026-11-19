# OCI API Key Authentication
# Docs: https://docs.oracle.com/en-us/iaas/Content/dev/terraform/configuring.htm#api-key-auth
variable "oci_tenancy_ocid" {
  type = string
}

variable "oci_user_ocid" {
  type = string
}

variable "oci_private_key_path" {
  type = string
}

variable "oci_fingerprint" {
  type = string
}

variable "oci_region" {
  type = string
  default = "eu-zurich-1"
}

# Compute instance specific options
variable "oci_compartment_id" {
  type = string
}

variable "oci_instance_name" {
  type = string
}

variable "oci_instance_shape" {
  type = string
  default = "VM.Standard.E2.1.Micro"
}

variable "oci_instance_image_ocid" {
  # # Image ids: https://docs.oracle.com/en-us/iaas/images/oracle-linux-10x/
  type = string
}

variable "oci_assign_public_ip" {
  type = bool
  default = false
}

variable "oci_ssh_authorized_keys" {
  type = string
}