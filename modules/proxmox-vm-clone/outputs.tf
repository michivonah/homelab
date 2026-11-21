output "vm_ipv4" {
  value = proxmox_virtual_environment_vm.vm.ipv4_addresses[1][0]
}