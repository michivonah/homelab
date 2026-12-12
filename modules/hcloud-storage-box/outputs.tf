output "id" {
  value = hcloud_storage_box.this.id
}

output "server" {
  description = "Hostname of the storage box, e.g. uXXXXX.your-storagebox.de"
  value = hcloud_storage_box.this.server
}

output "username" {
  value = hcloud_storage_box.this.username
}

output "subaccounts" {
  value = {
    for k, v in hcloud_storage_box_subaccount.this : k => {
      id = v.id
      username = v.username
      server = v.server
      home_directory = v.home_directory
    }
  }
}