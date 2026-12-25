resource "ziti_host_v1_config" "host" {
  name = "${var.service_name}-host-config"
  address = var.host_address
  port = var.host_port
  forward_protocol = true
  allowed_protocols = var.host_protocols
}

resource "ziti_intercept_v1_config" "intercept" {
  name = "${var.service_name}-intercept-config"
  port_ranges = [
    for port in var.intercept_ports : {
      low = port
      high = port
    }
  ]
  addresses = var.intercept_addresses
  protocols = var.intercept_protocols
}

resource "ziti_service_policy" "bind" {
  name = "${var.service_name}-bind-policy"
  serviceroles = [ "@${ziti_service.service.id}" ]
  identityroles = sort(var.host_roles)
  type = "Bind"
  semantic = "AnyOf"
}

resource "ziti_service_policy" "dial" {
  name = "${var.service_name}-dial-policy"
  serviceroles = [ "@${ziti_service.service.id}" ]
  identityroles = sort(var.intercept_roles)
  type = "Dial"
  semantic = "AnyOf"
}


resource "ziti_service" "service" {
  name = var.service_name
  configs = [
    ziti_host_v1_config.host.id,
    ziti_intercept_v1_config.intercept.id
  ]
  role_attributes = var.service_attributes
  tags = var.simple_service ? { "service-type" = "simple" } : null
  terminator_strategy = var.terminator_strategy
}