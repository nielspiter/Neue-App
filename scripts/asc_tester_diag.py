#!/usr/bin/env python3
"""Diagnose: Warum lassen sich TestFlight-Builds nicht installieren? Nur lesen. E-Mails werden gekürzt (Log ist öffentlich)."""
from asc_abos import get_all, call, err

def mask(e):
    if not e or "@" not in e: return str(e)
    a, b = e.split("@", 1)
    return a[:2] + "…@" + b

apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
pick = {"Fundwert", "GainPlate", "Briefklar", "Belego", "Pictolex"}
users, _ = get_all("/v1/users?limit=200")
print("App-Store-Connect-Benutzer:")
for u in users:
    a = u["attributes"]
    print("  ", mask(a.get("username")), a.get("roles"), "alle Apps:", a.get("allAppsVisible"), "Testflight-Zugang:", a.get("provisioningAllowed"))
for app in apps:
    n = app["attributes"]["name"]
    if not any(n.startswith(p) for p in pick):
        continue
    print("\n==", n)
    groups, _ = get_all(f"/v1/apps/{app['id']}/betaGroups?limit=50")
    for g in groups:
        ga = g["attributes"]
        print("  Gruppe", ga.get("name"), "intern:", ga.get("isInternalGroup"), "alle Builds:", ga.get("hasAccessToAllBuilds"))
        ts, _ = get_all(f"/v1/betaGroups/{g['id']}/betaTesters?limit=50")
        for t in ts:
            ta = t["attributes"]
            print("     Tester", mask(ta.get("email")), "Einladung:", ta.get("inviteType"), "Status:", ta.get("state"))
        bs, _ = get_all(f"/v1/betaGroups/{g['id']}/builds?limit=3")
        print("     Builds in Gruppe:", [b["attributes"].get("version") for b in bs])
    s, d = call("GET", f"/v1/builds?filter[app]={app['id']}&sort=-uploadedDate&limit=2&include=buildBetaDetail")
    for b in d.get("data", []):
        print("  Build", b["attributes"].get("version"), "abgelaufen:", b["attributes"].get("expired"), "min iOS:", b["attributes"].get("minOsVersion"))
    for i in d.get("included", []):
        print("    BetaDetail", i["attributes"])
