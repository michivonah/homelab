# Compute instance specific options
variable "compartment_id" {
  type = string
}

variable "subnet_id" {
  description = "The ocid of the subnet to deploy the server into."
  type = string
}

variable "instance_name" {
  type = string
}

variable "instance_shape" {
  type = string
  default = "VM.Standard.E2.1.Micro"
}

variable "image" {
  type = object({
    os = string
    version = string
  })
  default = {
    os = "Oracle Linux"
    version = "10"
  }
}

variable "assign_public_ip" {
  type = bool
  default = false
}

variable "ssh_authorized_keys" {
  type = string
}

variable "user_data" {
  description = "user_data (cloud-init) for server bootstrap" # cloud-init: https://docs.cloud-init.io/en/latest/reference/modules.html
  type = string
  default = null
}