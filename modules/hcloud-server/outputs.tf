# server
output "id" {
  value = hcloud_server.this.id
}

output "ipv4" {
  value = hcloud_server.this.ipv4_address
}

output "ipv6" {
  value = hcloud_server.this.ipv6_address
}