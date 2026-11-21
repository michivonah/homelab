variable "compartment_id" {
  type = string
}

variable "vcn_name" {
  type = string
}

variable "vcn_cidr_blocks" {
  description = "IPv4 CIDR Blocks for VCN (Virtual Cloud Network)"
  type = list(string)
#   default = [ "10.0.0.0/16" ]
}

variable "subnet_name" {
  type = string
}

variable "subnet_ip_range" {
  type = string
}