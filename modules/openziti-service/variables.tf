# General
variable "service_name" {
  description = "The name of the service"
  type = string
}

variable "service_attributes" {
  description = "The attributes/roles of the service himself"
  type = set(string)
  default = null
}

variable "simple_service" {
  description = "Whether the service is tagged with service-type=simple. This only controls how the service is displayed/managed in ZAC."
  type = bool
  default = false
}

variable "terminator_strategy" {
  type = string
  default = null
}

# The clients/identities which access the service
variable "intercept_addresses" {
  description = "Names used to access the service"
  type = list(string)
}

variable "intercept_protocols" {
  description = "The protocols to access the service"
  type = list(string)
  default = ["tcp", "udp"]
}

variable "intercept_ports" {
  description = "The ports to access the service"
  type = set(number)
}

variable "intercept_roles" {
  description = "Defines which roles can access the service"
  type = list(string)
}

# The hosts of the service
variable "host_address" {
  description = "The address where the service binds to/is hosted on"
  type = string
  default = "127.0.0.1"
  nullable = false # ensures the default is used when `null` is passed
}

variable "host_port" {
  description = "The port where the service binds to/is hosted on"
  type = number
}

variable "host_protocols" {
  description = "The protocols used to host the service"
  type = list(string)
  default = ["tcp"]
}

variable "host_roles" {
  description = "The roles/identites which host the service"
  type = list(string)
}