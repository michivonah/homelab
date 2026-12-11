# Server
variable "name" {
  description = "Server name"
  type = string
}

variable "server_type" {
  type = string
}

variable "image" {
  type = string
}

variable "location" {
  type = string
}

variable "public_ipv4" {
  type = bool
  default = false
}

variable "public_ipv6" {
  type = bool
  default = false
}

variable "firewall_ids" {
  type = set(number)
  default = null
}

variable "ssh_keys" {
  type = list(string)
  default = null
}

variable "backups" {
  type = bool
  default = false
}

variable "keep_disk" {
  type = bool
  default = false
}

variable "user_data" {
  type = string
  default = null
}

variable "labels" {
  type = map(string)
  default = null
}

variable "delete_rebuild_protection" {
  type = bool
  default = true
}

variable "volumes" {
  type = map(object({
    size = number
    format = optional(string, "ext4")
  }))
  default = {}
}