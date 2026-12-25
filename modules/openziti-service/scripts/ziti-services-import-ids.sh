#!/usr/bin/env bash
# ziti-services-import-ids.sh – Return: ziti-services-import-ids.json
set -euo pipefail

items() {
  ziti edge list "$1" 'limit none' -j | jq -s '
    [ .[] | (.data? // .) | if type == "array" then .[] else . end
      | select(type == "object") ]'
}

jq -n \
  --argjson svc   "$(items services)" \
  --argjson cfg   "$(items configs)" \
  --argjson types "$(items config-types)" \
  --argjson pol   "$(items service-policies)" '
  def tid($n): ($types | map(select(.name == $n)) | .[0].id);
  def cfg_of($s; $t):
    [ $cfg[] | select(.configTypeId == tid($t) and (.id as $i | $s.configs // [] | any(. == $i))) ] | .[0].id;
  def pol_of($s; $t):
    [ $pol[] | select(.type == $t and ((.serviceRoles // []) | any(. == "@" + $s.id or . == "@" + $s.name))) ]
    | .[0].id;

  $svc | map({
    key: .name,
    value: {
      service:          .id,
      host_config:      cfg_of(.; "host.v1"),
      intercept_config: cfg_of(.; "intercept.v1"),
      bind_policy:      pol_of(.; "Bind"),
      dial_policy:      pol_of(.; "Dial")
    }
  }) | from_entries' > ziti-services-import-ids.json