# General
variable "name" {
  type = string
}

variable "id" {
  type = number
}

variable "node_name" {
  type = string
}

variable "keyboard_layout" {
  type = string
  default = "de-ch"
}

# CPU
variable "cpu_cores" {
  type = number
  default = 2
}

variable "cpu_type" {
  type = string
  default = "x86-64-v3" # required for RHEL 10
}

# Memory
variable "memory_mb" {
  type = number
  default = 2048
  description = "Amount of memory in MB"
}

# OS
variable "os_type" {
  type = string
  default = "l26" # Linux Kernel 2.6 - 6.X.
}

variable "agent_enabled" {
  type = bool
  default = false
}

# Disks/storage
variable "datastore_id" {
  type = string
}

variable "image_id" {
  type = string
  default = null
  description = "File id of the cloud image (template) to import. Format: <datastore_id>:import/<file_name>"
}

variable "disk_size_gb" {
  type = number
  default = 32
}

# Network
variable "network_bridge" {
  type = string
  default = "vmbr0"
}

variable "vlan_id" {
  type = number
  default = null
}

variable "ipv4_address" {
  type = string
  default = "dhcp"
  description = "IPv4 address as CIDR, when not specified uses DHCP to obtain ip address"
}

variable "ipv4_gateway" {
  type = string
  default = null
}

# User
variable "ssh_authorized_keys" {
  type = list(string)
  default = null
}

variable "username" {
  type = string
  default = null
}

variable "password" {
  type = string
  default = null
  sensitive = true
}