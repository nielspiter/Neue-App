#!/usr/bin/env python3
"""Fehlenden internen Tester je App anlegen (Daten vom GainPlate-Tester, nichts davon wird ausgegeben). Inhaber 20.12."""
from asc_abos import get_all, call, err
apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
ref = next(a for a in apps if a["attributes"]["bundleId"] == "com.nielspiter.gainplate")
g0 = [g for g in get_all(f"/v1/betaGroups?filter[app]={ref['id']}")[0] if g["attributes"].get("isInternalGroup")][0]
s, d = call("GET", f"/v1/betaGroups/{g0['id']}/betaTesters?limit=5&fields[betaTesters]=email,firstName,lastName")
t = d["data"][0]["attributes"]
for a in sorted(apps, key=lambda x: x["attributes"]["name"]):
    gs, _ = get_all(f"/v1/betaGroups?filter[app]={a['id']}")
    intern = [g for g in gs if g["attributes"].get("isInternalGroup")]
    if not intern:
        print(a["attributes"]["name"], ": keine interne Gruppe"); continue
    gid = intern[0]["id"]
    s, d = call("GET", f"/v1/betaGroups/{gid}/betaTesters?limit=5")
    if d.get("data"):
        continue
    s, d = call("POST", "/v1/betaTesters", {"data": {"type": "betaTesters", "attributes": {
        "email": t["email"], "firstName": t.get("firstName") or "Niels", "lastName": t.get("lastName") or ""},
        "relationships": {"betaGroups": {"data": [{"type": "betaGroups", "id": gid}]}}}})
    print(a["attributes"]["name"], ": Tester", s, "" if s < 300 else err(d).replace(t["email"], "<adresse>"))
