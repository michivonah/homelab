resource "proxmox_virtual_environment_vm" "vm" {
  name = var.vm_name
  description = "Managed by Terraform. Don't modify manually via PVE."
  tags = ["terraform"]

  node_name = var.node_name
  vm_id = var.vm_id

  clone {
    vm_id = var.source_vm_id
    full = var.full_clone
    datastore_id = var.target_datastore
  }

  keyboard_layout = var.keyboard_layout
}