output "vcn_id" {
  value = oci_core_vcn.network.id
}

output "subnet_id" {
  value = oci_core_subnet.subnet.id
}

output "internet_gateway_id" {
  value = oci_core_internet_gateway.internet_gateway.id
}

output "public_route_table_id" {
  value = oci_core_route_table.public_route_table.id
}

output "public_security_list_id" {
  value = oci_core_security_list.public_security_list.id
}