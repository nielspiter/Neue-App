#!/usr/bin/env python3
"""Warum lassen sich TestFlight-Builds nicht installieren? Nur lesend."""
import json, os
from asc_abos import call, get_all

NAMEN = os.environ.get("APPS", "Wiederwert,GainPlate,Fundwert").split(",")
apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
s, d = call("GET", "/v1/users?limit=50")
print("TEAM-NUTZER:", [(u["attributes"].get("username"), u["attributes"].get("roles")) for u in d.get("data", [])])
s, d = call("GET", "/v1/betaTesters?limit=50")
print("BETA-TESTER:", [(t["attributes"].get("email"), t["attributes"].get("inviteType"), t["attributes"].get("state")) for t in d.get("data", [])])
for a in apps:
    n = a["attributes"]["name"]
    if not any(x.lower() in n.lower() for x in NAMEN):
        continue
    print("\n=====", n, a["id"], a["attributes"]["bundleId"])
    s, d = call("GET", f"/v1/apps/{a['id']}/betaGroups?limit=20")
    for g in d.get("data", []):
        at = g["attributes"]
        s2, t = call("GET", f"/v1/betaGroups/{g['id']}/betaTesters?limit=20")
        print(" GRUPPE", at.get("name"), "intern" if at.get("isInternalGroup") else "EXTERN",
              "alleBuilds" if at.get("hasAccessToAllBuilds") else "", "link:", at.get("publicLinkEnabled"),
              "| Tester:", [(x["attributes"].get("email"), x["attributes"].get("state")) for x in t.get("data", [])])
    s, d = call("GET", f"/v1/builds?filter[app]={a['id']}&sort=-uploadedDate&limit=3&include=buildBetaDetail,betaGroups,preReleaseVersion")
    for b in d.get("data", []):
        at = b["attributes"]
        inc = {(i["type"], i["id"]): i for i in d.get("included", [])}
        bd = b["relationships"].get("buildBetaDetail", {}).get("data")
        bda = inc.get((bd["type"], bd["id"]), {}).get("attributes", {}) if bd else {}
        print(" BUILD", at.get("version"), at.get("processingState"), "expired=", at.get("expired"), "bis", at.get("expirationDate"),
              "minOS", at.get("minOsVersion"), "verschl.", at.get("usesNonExemptEncryption"),
              "| intern", bda.get("internalBuildState"), "extern", bda.get("externalBuildState"),
              "| Gruppen", [inc.get((g["type"], g["id"]), {}).get("attributes", {}).get("name") for g in b["relationships"].get("betaGroups", {}).get("data", [])])
