#!/usr/bin/env python3
"""Tester der internen Gruppen vergleichen und fehlende Zuordnung mit dem Tester einer funktionierenden Gruppe versuchen."""
from asc_abos import get_all, call, err
apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
ids = {}
groups = {}
for a in apps:
    gs, _ = get_all(f"/v1/betaGroups?filter[app]={a['id']}")
    for g in gs:
        if g["attributes"].get("isInternalGroup"):
            s, d = call("GET", f"/v1/betaGroups/{g['id']}/betaTesters?limit=50")
            t = [x["id"] for x in d.get("data", [])]
            groups[a["attributes"]["name"]] = (g["id"], t)
            for x in t: ids[x] = ids.get(x, 0) + 1
print("Tester-Kennungen und in wie vielen Gruppen:", {k[:8]: v for k, v in ids.items()})
leer = [n for n, (g, t) in groups.items() if not t]
print("Gruppen ohne Tester:", len(leer))
for x in ids:
    s, d = call("GET", f"/v1/betaTesters/{x}?fields[betaTesters]=inviteType,state")
    print(" tester", x[:8], s, d.get("data", {}).get("attributes") if s == 200 else err(d))
for n in leer[:3]:
    for x in ids:
        s, d = call("POST", f"/v1/betaGroups/{groups[n][0]}/relationships/betaTesters", {"data": [{"type": "betaTesters", "id": x}]})
        print(" Versuch", n, x[:8], s, "" if s < 300 else err(d))
s, d = call("GET", "/v1/users?limit=20")
print("users", s, [(u["id"][:8], u["attributes"].get("roles"), u["attributes"].get("allAppsVisible"), u["attributes"].get("provisioningAllowed")) for u in d.get("data", [])] if s == 200 else err(d))
