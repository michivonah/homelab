data "oci_identity_availability_domains" "ads" {
  compartment_id = var.compartment_id
}

data "oci_core_images" "image" {
  compartment_id = var.compartment_id

  operating_system = var.image.os
  operating_system_version = var.image.version
  shape = var.instance_shape

  sort_by = "TIMECREATED" # latest image has index 0
}

resource "oci_core_instance" "compute-instance" {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id = var.compartment_id

  display_name = var.instance_name
  shape = var.instance_shape

  source_details {
    source_id = data.oci_core_images.image.images[0].id
    source_type = "image"
  }

  create_vnic_details {
    subnet_id = var.subnet_id
    assign_public_ip = var.assign_public_ip
  }

  metadata = {
    ssh_authorized_keys = var.ssh_authorized_keys
    user_data = base64encode(var.user_data)
  }

  lifecycle {
    ignore_changes = [ 
      source_details[0].source_id
     ]
  }
}