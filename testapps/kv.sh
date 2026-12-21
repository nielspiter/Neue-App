#!/bin/bash
# Nummer des Speichers „test-apps“ bei Cloudflare (legt ihn beim ersten Mal an).
set -euo pipefail
api="https://api.cloudflare.com/client/v4/accounts/$CLOUDFLARE_ACCOUNT_ID/storage/kv/namespaces"
id=$(curl -sS -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" "$api?per_page=100" | jq -r '(.result // [])[] | select(.title=="test-apps") | .id')
if [ -z "$id" ]; then
  r=$(curl -sS -X POST -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" -H 'content-type: application/json' "$api" -d '{"title":"test-apps"}')
  id=$(jq -r '.result.id // empty' <<< "$r"); [ -n "$id" ] || { echo "Speicher nicht angelegt: $(jq -c '.errors' <<< "$r")" >&2; exit 1; }
fi
echo "$id"
