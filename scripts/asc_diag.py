#!/usr/bin/env python3
"""Nur lesend: Ablauf, Testgruppen und Tester je App (Diagnose 20.12.)."""
import json
from asc_abos import get_all, call
apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
for a in sorted(apps, key=lambda x: x["attributes"]["name"]):
    n = a["attributes"]["name"]
    if not any(k in n for k in ("GainPlate", "Pictolex", "Fangbuch", "Wiederwert", "Kartenwert")):
        continue
    print(f"\n=== {n} ({a['attributes']['bundleId']})")
    bs, _ = get_all(f"/v1/builds?filter[app]={a['id']}&sort=-uploadedDate&limit=3&fields[builds]=version,uploadedDate,expired,expirationDate,processingState,usesNonExemptEncryption")
    for b in bs[:3]:
        print("  build", json.dumps(b["attributes"], ensure_ascii=False))
    gs, _ = get_all(f"/v1/betaGroups?filter[app]={a['id']}&limit=50")
    for g in gs:
        at = g["attributes"]
        s, d = call("GET", f"/v1/betaGroups/{g['id']}/betaTesters?limit=50")
        print("  gruppe", at.get("name"), "intern" if at.get("isInternalGroup") else "extern",
              "alleBuilds" if at.get("hasAccessToAllBuilds") else "", "tester:", len(d.get("data", [])) if s == 200 else s)
    if not gs:
        print("  KEINE Testgruppe")
s, d = call("GET", "/v1/users?limit=50&fields[users]=username,roles,allAppsVisible")
print("\n=== Benutzer", s)
for u in d.get("data", []):
    at = u["attributes"]; print("  ", at.get("roles"), "alleApps" if at.get("allAppsVisible") else "")
