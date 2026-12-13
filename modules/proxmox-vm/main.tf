resource "proxmox_virtual_environment_vm" "this" {
  name = var.name
  vm_id = var.id
  description = "Managed by Terraform. Don't modify manually via PVE."
  tags = ["terraform"]
  node_name = var.node_name

  keyboard_layout = var.keyboard_layout

  cpu {
    cores = var.cpu_cores
    type = var.cpu_type
  }

  memory {
    dedicated = var.memory_mb
  }

  operating_system {
    type = var.os_type
  }

  agent {
    enabled = var.agent_enabled
  }

  disk {
    datastore_id = var.datastore_id
    discard = "on" # allows the VM to pass storage trim information to the host, to reduce used storage (block-level, for qcow2)
    import_from = var.image_id # import from cloud image, optional
    interface = "scsi0"
    iothread = true # proxmox default
    size = var.disk_size_gb
  }
  scsi_hardware = "virtio-scsi-single" # proxmox default

  network_device {
    bridge = var.network_bridge
    vlan_id = var.vlan_id
  }

  initialization {
    datastore_id = var.datastore_id

    ip_config {
    ipv4 {
        address = var.ipv4_address
        gateway = var.ipv4_gateway
    }
    }

    user_account {
        keys = var.ssh_authorized_keys
        username = var.username
        password = var.password
    }

    upgrade = true
  }
}