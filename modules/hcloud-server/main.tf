# server
resource "hcloud_server" "this" {
  # general
  name = var.name
  server_type = var.server_type
  image = var.image
  location = var.location

  # networking
  public_net {
    ipv4_enabled = var.public_ipv4
    ipv6_enabled = var.public_ipv6
  }
  firewall_ids = var.firewall_ids

  # ssh keys
  ssh_keys = var.ssh_keys

  # backups
  backups = var.backups

  # advanced
  keep_disk = var.keep_disk
  user_data = var.user_data
  labels = var.labels

  # lifecycle management / ignore changes
  delete_protection = var.delete_rebuild_protection
  rebuild_protection = var.delete_rebuild_protection

  lifecycle {
    ignore_changes = [ ssh_keys ]
  }
}

# volumes
resource "hcloud_volume" "this" {
  for_each = var.volumes
  name = each.key #"${var.name}-${each.key}"
  size = each.value.size
  format = each.value.format
  delete_protection = var.delete_rebuild_protection
}

resource "hcloud_volume_attachment" "this" {
  for_each = var.volumes
  volume_id = hcloud_volume.this[each.key].id
  server_id = hcloud_server.this.id
  automount = true

  lifecycle {
    ignore_changes = [ automount ]
  }
}