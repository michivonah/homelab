resource "proxmox_cloned_vm" "vm" {
  node_name = var.node_name
  name = var.vm_name
  id = var.vm_id

  clone = {
    source_vm_id = var.source_vm_id
    full: var.full_clone
    target_datastore = var.target_datastore
  }
}