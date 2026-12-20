#!/usr/bin/env python3
"""Test: App-Eintrag per Schnittstelle anlegen (Pulsbuch). Inhaber 20.12."""
from asc_abos import get_all, call, err
bs, _ = get_all("/v1/bundleIds?filter[identifier]=com.nielspiter.pulsbuch&limit=5")
print("Bundle-IDs:", [(b["id"], b["attributes"]["identifier"]) for b in bs])
body = {"data": {"type": "apps", "attributes": {"name": "Pulsbuch", "primaryLocale": "de-DE", "sku": "pulsbuch", "bundleId": "com.nielspiter.pulsbuch"}}}
if bs:
    body["data"]["relationships"] = {"bundleId": {"data": {"type": "bundleIds", "id": bs[0]["id"]}}}
s, d = call("POST", "/v1/apps", body)
print("Anlegen:", s, "" if s < 300 else err(d))
