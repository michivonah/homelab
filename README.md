# homelab

## Module structure
```
modules/module-name
├── main.tf
├── variables.tf
└── versions.tf
```

## Usage / import modules
Define this git repo as local variable for easy importing of modules:
```hcl
locals {
  modules_repo = git::https://github.com/michivonah/homelab.git//modules/"
}
```

Now you can access modules by using the variable as source:
```hcl
module "some-identity" {
  source = "${local.modules_repo}/openziti-identity"

  identity_name = "some-identity-name"
  role_attributes = [ "k3s-host" ]
}
```

This is especially useful when calling modules from this repo multiple times.