variable "name" {
  type = string
}

variable "storage_box_type" {
  type = string
}

variable "location" {
  type = string
}

variable "password" {
  type = string
  sensitive = true
  default = ""
}

variable "access_settings" {
  type = map(bool)
  default = {
    reachable_externally = false
    samba_enabled = false
    ssh_enabled = false
    webdav_enabled = false
  }
}

variable "subaccounts" {
  type = map(object({
    home_directory = string
    description = optional(string)
    access_settings = optional(map(bool), {})
  }))
  default = {}
}

variable "subaccount_passwords" {
  type = map(string)
  sensitive = true
  default = {}
}