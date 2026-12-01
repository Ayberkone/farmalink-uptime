#!/usr/bin/env bash
# Outside uptime check — runs on GitHub-hosted runners (public repo = free minutes),
# independent of the office Mac and the Oracle VPS. Two probes 60 s apart: a target is
# DOWN only when both fail (one blip = no alert). Prints "name=up|down detail" lines.
set -uo pipefail
SLEEP="${PROBE_GAP:-60}"
probe() {  # $1 name, $2 url, $3 body-must-contain
  local code body
  body=$(curl -sS -L --max-time 20 -w $'\n%{http_code}' "$2" 2>&1) || true
  code="${body##*$'\n'}"; body="${body%$'\n'*}"
  if [ "$code" = "200" ] && grep -qF -- "$3" <<<"$body"; then echo "up"; else echo "down HTTP ${code:-000}"; fi
}
check() {  # $1 name, $2 url, $3 must-contain
  local n="$1" r1 r2
  r1=$(probe "$n" "$2" "$3")
  if [ "$r1" = "up" ]; then echo "$n=up"; return; fi
  sleep "$SLEEP"
  r2=$(probe "$n" "$2" "$3")
  if [ "$r2" = "up" ]; then echo "$n=up (blip: $r1)"; else echo "$n=$r2"; fi
}
check www "${WWW_URL:-https://www.farmalink.com.tr/}" "Farmalink"
check api "${API_URL:-https://api.farmalink.com.tr/health}" '"status":"ok"'
