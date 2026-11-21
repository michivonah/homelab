# openziti-service

## Usage example
```hcl
module "ziti-test-service" {
  source = "../../modules/openziti-service"

  service_name = "nginx"
  intercept_addresses = [ "nginx.ziti" ]
  intercept_ports = [ 80 ]
  intercept_roles = [ "#nginx-users" ]

  host_port = 8888
  host_roles = [ "@ID" ] # use internal identity id of openziti
}
```