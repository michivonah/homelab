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

## How to import existing ziti services into Terraform/OpenTofu
### Prepare import
Login to ziti cli
```bash
ziti edge login <CONTROLLER-URL>:<PORT> --file <PATH-ADMIN-IDENTITY-JSON>
```

Export the id of the existing services
```bash
bash scripts/ziti-services-import-ids.sh
```

This gets you a json like this with all the IDs requried for the import:
```json
{
  "service-a": {
    "service": "ID",
    "host_config": "ID",
    "intercept_config": "ID",
    "bind_policy": "ID",
    "dial_policy": "ID"
  },
  "service-b": {
    "service": "ID",
    "host_config": "ID",
    "intercept_config": "ID",
    "bind_policy": "ID",
    "dial_policy": "ID"
  }
}
```

Export the existing services to locals variables (`.tf`-file)
```bash
bash scripts/ziti-services-locals.sh
```

This outputs you a `.tf` file with all the locals you need to define the services:
```hcl
locals {
  ziti_services = {
    "service-a" = {
      service_attributes  = ["k3s"]
      intercept_addresses = ["service-a.ziti"]
      intercept_ports     = [6443]
      intercept_roles     = ["#admins"]
      host_port           = 6443
      host_roles          = ["#k3s-cluster"]
      simple_service      = true
    }
    "service-b" = {
      service_attributes  = ["nginx"]
      intercept_addresses = ["service-b.ziti"]
      intercept_ports     = [80]
      intercept_roles     = ["#users"]
      host_port           = 80
      host_roles          = ["#webserver"]
      simple_service      = true
    }
  }
}
```

Add a loop over your services (ensure to adjust/define module source):
```hcl
module "ziti-service" {
  for_each = local.ziti_services
  source = "${local.modules_repo}/openziti-service"

  service_name = each.key
  service_attributes = try(each.value.service_attributes, null)
  terminator_strategy = try(each.value.terminator_strategy, null)

  intercept_addresses = each.value.intercept_addresses
  intercept_ports = each.value.intercept_ports
  intercept_roles = each.value.intercept_roles

  host_address = try(each.value.host_address, null)
  host_port = each.value.host_port
  host_roles = each.value.host_roles

  simple_service = try(each.value.simple_service, false)
}
```

> Don't forget to define `${local.modules_repo}` as variable pointing to this modules URL (as seen in [README](../../README.md#usage-import-modules)).

Add a import for all existing services (adjust `"${path.module}/ziti-services-import-ids.json"` to the path of your json with the import ids):
```hcl
locals {
  ziti_import_ids = jsondecode(file("${path.module}/ziti-services-import-ids.json"))
  ziti_imports = {
    for k, v in local.ziti_import_ids : k => v if contains(keys(local.ziti_services), k)
  }
}

import {
  for_each = local.ziti_imports
  id       = each.value.service
  to       = module.ziti-service[each.key].ziti_service.service
}

import {
  for_each = local.ziti_imports
  id       = each.value.host_config
  to       = module.ziti-service[each.key].ziti_host_v1_config.host
}

import {
  for_each = local.ziti_imports
  id       = each.value.intercept_config
  to       = module.ziti-service[each.key].ziti_intercept_v1_config.intercept
}

import {
  for_each = local.ziti_imports
  id       = each.value.bind_policy
  to       = module.ziti-service[each.key].ziti_service_policy.bind
}

import {
  for_each = local.ziti_imports
  id       = each.value.dial_policy
  to       = module.ziti-service[each.key].ziti_service_policy.dial
}
```

### Preview changes
Preview the changes/save as json (`plan.json`)
```bash
tofu plan -out=tfplan
tofu show -json tfplan | jq . > plan.json
```

List changes before apply (save in `changes.txt` file, requires `plan.json`)
```bash
jq -r '
  .resource_changes
  | sort_by(.module_address)
  | .[]
  | select(.change.actions != ["no-op"])
  | . as $rc
  | .change as $c
  | ($c.before // {}) as $b
  | ($c.after // {}) as $a
  | ($c.after_unknown // {}) as $u
  | ([$b, $a, $u] | map(keys) | add | unique) as $keys
  | [ $keys[] | select(($b[.] != $a[.]) or ($u[.] == true)) ] as $diff
  | select($diff | length > 0)
  | "\n== \($rc.module_address // "root") :: \($rc.type) [\($c.actions | join(","))]",
    ( $diff[] | . as $k
      | "   \($k): \($b[$k] | tojson) -> \(if $u[$k] == true then "(known after apply)" else ($a[$k] | tojson) end)" )
' plan.json > changes.txt
```

This outputs a list of changes as `changes.txt`:
```txt
== module.ziti-service["k3s-kubernetes-api"] :: ziti_host_v1_config [update]
   config_type_id: null -> "5544b416"
   last_updated: null -> (known after apply)

== module.ziti-service["k3s-kubernetes-api"] :: ziti_intercept_v1_config [update]
   config_type_id: null -> "dd5a7b3f"
   last_updated: null -> (known after apply)
```

List without the `config_type_id` and `last_updated` entries:
```bash
jq -r '
  .resource_changes
  | sort_by(.module_address)
  | .[]
  | select(.change.actions != ["no-op"])
  | . as $rc
  | .change as $c
  | ($c.before // {}) as $b
  | ($c.after // {}) as $a
  | ($c.after_unknown // {}) as $u
  | ([$b, $a, $u] | map(keys) | add | unique) as $keys
  | [ $keys[]
      | select(. != "config_type_id" and . != "last_updated")
      | select(($b[.] != $a[.]) or ($u[.] == true)) ] as $diff
  | select($diff | length > 0)
  | "\n== \($rc.module_address // "root") :: \($rc.type) [\($c.actions | join(","))]",
    ( $diff[] | . as $k
      | "   \($k): \($b[$k] | tojson) -> \(if $u[$k] == true then "(known after apply)" else ($a[$k] | tojson) end)" )
' plan.json > changes.txt
```

This way you get a list with only the relevant changes, which may help to find missing config options in your import:
```txt
== module.ziti-service["proxmox-backup-server"] :: ziti_host_v1_config [update]
   address: "10.10.10.10" -> "127.0.0.1"

== module.ziti-service["proxmox-ve"] :: ziti_host_v1_config [update]
   listen_options: {"bind_using_edge_identity":null,"connect_timeout":null,"connect_timeout_seconds":null,"cost":0,"identity":null,"max_connections":null,"precedence":null} -> null

== module.ziti-service["proxmox-ve"] :: ziti_service [update]
   tags: {"service-type":"advanced"} -> null
   terminator_strategy: "sticky" -> "smartrouting"
```

### Apply/Execute the import
When you agree with the result of `tofu plan` you can apply the changes to your openziti network. Else you can adjust your `.tf` files and rerun the preview procedure.

```bash
tofu apply
```

Now you should successfully have imported your existing OpenZiti services into Terrraform/OpenTofu and are able to fully enjoy the advantages of administrating your zero trust networking infra as code. Have fun!