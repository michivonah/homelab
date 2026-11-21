resource "oci_core_vcn" "network" {
  compartment_id = var.compartment_id
  display_name = var.vcn_name
  cidr_blocks = var.vcn_cidr_blocks
}

resource "oci_core_subnet" "subnet" {
  compartment_id = var.compartment_id
  vcn_id = oci_core_vcn.network.id

  display_name = var.subnet_name
  cidr_block = var.subnet_ip_range
}