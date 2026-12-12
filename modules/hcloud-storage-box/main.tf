resource "hcloud_storage_box" "this" {
  name = var.name
  storage_box_type = var.storage_box_type
  location = var.location
  password = var.password

  access_settings = var.access_settings

  lifecycle {
    ignore_changes = [ password ]
  }
}

resource "hcloud_storage_box_subaccount" "this" {
  for_each = var.subaccounts

  storage_box_id = hcloud_storage_box.this.id
  home_directory = each.value.home_directory
  password = lookup(var.subaccount_passwords, each.key, "")
  description = each.value.description

  access_settings = each.value.access_settings

  lifecycle {
    ignore_changes = [ password ]
  }
}