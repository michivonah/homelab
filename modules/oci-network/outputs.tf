output "vcn_id" {
  value = oci_core_vcn.network.id
}

output "subnet_id" {
  value = oci_core_subnet.subnet.id
}