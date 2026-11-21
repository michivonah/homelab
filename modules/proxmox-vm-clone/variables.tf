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

variable "keyboard_layout" {
  type = string
  default = "de-ch"
}