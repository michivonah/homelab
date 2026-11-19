data "oci_core_subnets" "subnets" {
  compartment_id = var.oci_compartment_id
}

data "oci_identity_availability_domains" "ads" {
  compartment_id = var.oci_compartment_id
}

resource "oci_core_instance" "compute-instance" {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id = var.oci_compartment_id

  display_name = var.oci_instance_name
  shape = var.oci_instance_shape

  source_details {
    source_id = var.oci_instance_image_ocid
    source_type = "image"
  }

  create_vnic_details {
    subnet_id = data.oci_core_subnets.subnets.subnets[0].id
    assign_public_ip = var.oci_assign_public_ip
  }

  metadata = {
    ssh_authorized_keys = var.oci_ssh_authorized_keys
  }
}