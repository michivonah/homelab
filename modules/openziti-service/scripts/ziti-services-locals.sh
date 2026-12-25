#!/usr/bin/env bash
# ziti-services-locals.sh – Ausgabe: ziti-services.locals.tf
set -euo pipefail

items() {
  ziti edge list "$1" 'limit none' -j | jq -s '
    [ .[] | (.data? // .) | if type == "array" then .[] else . end
      | select(type == "object") ]'
}

jq -nr \
  --argjson svc   "$(items services)" \
  --argjson cfg   "$(items configs)" \
  --argjson types "$(items config-types)" \
  --argjson pol   "$(items service-policies)" '
  def tid($n): ($types | map(select(.name == $n)) | .[0].id);
  def cfg_of($s; $t):
    first($cfg[] | select(.configTypeId == tid($t)
      and (.id as $i | $s.configs // [] | any(. == $i))));
  def pol_of($s; $t):
    first($pol[] | select(.type == $t
      and ((.serviceRoles // []) | any(. == "@" + $s.id or . == "@" + $s.name))));

  def block:
    . as $s
    | cfg_of($s; "host.v1").data      as $h
    | cfg_of($s; "intercept.v1").data as $i
    | [ ($i.portRanges // []) | .[] | select(.low != .high) ] as $ranges
    | [ "    \(.name | tojson) = {" ]
    + (if (.roleAttributes // []) | length > 0
         then ["      service_attributes  = \(.roleAttributes | sort | tojson)"] else [] end)
    + (if (.terminatorStrategy // "smartrouting") != "smartrouting"
        then ["      terminator_strategy = \(.terminatorStrategy | tojson)"] else [] end)
    + [ "      intercept_addresses = \($i.addresses | tojson)",
        "      intercept_ports     = \([ $i.portRanges[] | .low ] | tojson)" ]
    + (if ($i.protocols // ["tcp","udp"]) != ["tcp","udp"]
         then ["      intercept_protocols = \($i.protocols | tojson)"] else [] end)
+ [ "      intercept_roles     = \((pol_of($s; "Dial").identityRoles // []) | sort | tojson)" ]    + (if ($h.address // "127.0.0.1") != "127.0.0.1"
         then ["      host_address        = \($h.address | tojson)"] else [] end)
    + [ "      host_port           = \($h.port)" ]
+ (if ($h.allowedProtocols // ["tcp"]) != ["tcp"]
     then ["      host_protocols      = \($h.allowedProtocols | sort | tojson)"] else [] end)
+ [ "      host_roles          = \((pol_of($s; "Bind").identityRoles // []) | sort | tojson)" ]    + (if .tags["service-type"]? == "simple" then ["      simple_service      = true"] else [] end)
    + (if ($ranges | length) > 0
         then ["      # TODO: Port-Range \($ranges | tojson) wird vom Modul nicht abgebildet"] else [] end)
    + [ "    }" ]
    | join("\n");

  "locals {\n  ziti_services = {\n"
  + ($svc | sort_by(.name) | map(block) | join("\n"))
  + "\n  }\n}"
' > ziti-services.locals.tf

tofu fmt ziti-services.locals.tf