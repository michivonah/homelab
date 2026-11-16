terraform {
  required_providers {
    proxmox = {
        source = "bpg/proxmox"
        version = "0.119.0"
    }
  }
}

# PROVIDER
variable "proxmox_endpoint" {}
variable "proxmox_api_token" {}

provider "proxmox" {
  endpoint = var.proxmox_endpoint
  api_token = var.proxmox_api_token
  insecure = true
}

# VARIABLES
variable "vm_name" {
  type = string
}

variable "node_name" {
  type = string
}

variable "vm_id" {
  type = number
}

variable "source_vm_id" {
  type = string
}

variable "target_datastore" {
  type = string
}

variable "full_clone" {
  type = bool
  default = true
}

# RESOURCES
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