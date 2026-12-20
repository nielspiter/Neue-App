#!/usr/bin/env python3
"""Interne Testgruppe „Niels“ (alle Builds) in jeder App sicherstellen und den Tester aus GainPlate eintragen (Inhaber 20.12.)."""
from asc_abos import get_all, call, err
apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
ref = next(a for a in apps if a["attributes"]["bundleId"] == "com.nielspiter.gainplate")
g0 = [g for g in get_all(f"/v1/betaGroups?filter[app]={ref['id']}")[0] if g["attributes"].get("isInternalGroup")][0]
s, d = call("GET", f"/v1/betaGroups/{g0['id']}/betaTesters?limit=50")
testers = [t["id"] for t in d.get("data", [])]
print("Tester aus GainPlate:", len(testers))
for a in sorted(apps, key=lambda x: x["attributes"]["name"]):
    name = a["attributes"]["name"]
    gs, _ = get_all(f"/v1/betaGroups?filter[app]={a['id']}")
    intern = [g for g in gs if g["attributes"].get("isInternalGroup")]
    if not intern:
        s, d = call("POST", "/v1/betaGroups", {"data": {"type": "betaGroups", "attributes": {
            "name": "Niels", "isInternalGroup": True, "hasAccessToAllBuilds": True},
            "relationships": {"app": {"data": {"type": "apps", "id": a["id"]}}}}})
        if s >= 300:
            print(f"{name}: Gruppe NICHT angelegt {s} {err(d)}"); continue
        gid = d["data"]["id"]; neu = "neu"
    else:
        gid = intern[0]["id"]; neu = "vorhanden"
        if not intern[0]["attributes"].get("hasAccessToAllBuilds"):
            s, d = call("PATCH", f"/v1/betaGroups/{gid}", {"data": {"type": "betaGroups", "id": gid, "attributes": {"hasAccessToAllBuilds": True}}})
            neu += f", alle Builds {s}"
    s, d = call("GET", f"/v1/betaGroups/{gid}/betaTesters?limit=50")
    have = {t["id"] for t in d.get("data", [])}
    miss = [t for t in testers if t not in have]
    if miss:
        s, d = call("POST", f"/v1/betaGroups/{gid}/relationships/betaTesters", {"data": [{"type": "betaTesters", "id": t} for t in miss]})
        neu += f", Tester eingetragen {s}" + ("" if s < 300 else " " + err(d))
    print(f"{name}: Gruppe {neu}")
