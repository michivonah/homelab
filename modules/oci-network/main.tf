resource "oci_core_vcn" "network" {
  compartment_id = var.compartment_id
  display_name = var.vcn_name
  cidr_blocks = var.vcn_cidr_blocks
}

resource "oci_core_internet_gateway" "internet_gateway" {
  compartment_id = var.compartment_id
  vcn_id = oci_core_vcn.network.id
  display_name = "${var.vcn_name}-igw"
  enabled = true
}

resource "oci_core_route_table" "public_route_table" {
  compartment_id = var.compartment_id
  vcn_id = oci_core_vcn.network.id
  display_name = "${var.vcn_name}-public-rt"

  route_rules {
    destination = "0.0.0.0/0"
    destination_type = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.internet_gateway.id
  }
}

resource "oci_core_security_list" "public_security_list" {
  compartment_id = var.compartment_id
  vcn_id = oci_core_vcn.network.id
  display_name = "${var.vcn_name}-public-security-list"

  egress_security_rules {
    destination = "0.0.0.0/0"
    destination_type = "CIDR_BLOCK"

    protocol = "all"
    stateless = false
  }
}

resource "oci_core_subnet" "subnet" {
  compartment_id = var.compartment_id
  vcn_id = oci_core_vcn.network.id

  display_name = var.subnet_name
  cidr_block = var.subnet_ip_range

  route_table_id = oci_core_route_table.public_route_table.id
  security_list_ids = [ oci_core_security_list.public_security_list.id ]
}