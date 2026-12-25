#!/usr/bin/env python3
"""Warum lassen sich TestFlight-Builds nicht installieren? Nur lesend."""
import json, os
from asc_abos import call, get_all

def m(e):
    """Adresse kürzen: das Protokoll ist öffentlich lesbar."""
    return str(e)[:1] + "…" if e else str(e)

NAMEN = os.environ.get("APPS", "Wiederwert,GainPlate,Fundwert").split(",")
apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
s, d = call("GET", "/v1/users?limit=50")
print("TEAM-NUTZER:", [(m(u["attributes"].get("username")), u["attributes"].get("roles")) for u in d.get("data", [])])
s, d = call("GET", "/v1/betaTesters?limit=50")
print("BETA-TESTER:", [(m(t["attributes"].get("email")), t["attributes"].get("inviteType"), t["attributes"].get("state")) for t in d.get("data", [])])
s, d = call("GET", "/v1/devices?limit=200")
print("GERÄTE:", s, [(x["attributes"].get("deviceClass"), x["attributes"].get("model"), x["attributes"].get("status"), str(x["attributes"].get("addedDate"))[:10]) for x in d.get("data", [])])
s, d = call("GET", "/v1/certificates?limit=200&fields[certificates]=certificateType,expirationDate")
print("ZERTIFIKATE:", s, [(x["attributes"].get("certificateType"), str(x["attributes"].get("expirationDate"))[:10]) for x in d.get("data", [])])
zeiten, gueltig = [], 0
for a in apps:
    s, d = call("GET", f"/v1/builds?filter[app]={a['id']}&sort=-uploadedDate&limit=30&fields[builds]=version,expired,expirationDate,uploadedDate")
    for b in d.get("data", []):
        at = b["attributes"]
        if at.get("expired"):
            zeiten.append((at["expirationDate"], at["uploadedDate"][:10]))
        else:
            gueltig += 1
zeiten.sort()
print("ABGELAUFEN gesamt", len(zeiten), "erste/letzte", zeiten[:1], zeiten[-1:], "| gültig", gueltig)
print("je Minute:", sorted({z[0][:16]: sum(1 for y in zeiten if y[0][:16] == z[0][:16]) for z in zeiten}.items()))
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
              "| Tester:", [(m(x["attributes"].get("email")), x["attributes"].get("state")) for x in t.get("data", [])])
    s, d = call("GET", f"/v1/builds?filter[app]={a['id']}&sort=-uploadedDate&limit=3&include=buildBetaDetail,betaGroups,preReleaseVersion")
    for b in d.get("data", []):
        at = b["attributes"]
        inc = {(i["type"], i["id"]): i for i in d.get("included", [])}
        bd = b["relationships"].get("buildBetaDetail", {}).get("data")
        bda = inc.get((bd["type"], bd["id"]), {}).get("attributes", {}) if bd else {}
        print(" BUILD", at.get("version"), at.get("processingState"), "expired=", at.get("expired"), "bis", at.get("expirationDate"),
              "minOS", at.get("minOsVersion"), "verschl.", at.get("usesNonExemptEncryption"),
              "| intern", bda.get("internalBuildState"), "extern", bda.get("externalBuildState"), "benachrichtigt", bda.get("didNotify"), bda.get("autoNotifyEnabled"),
              "| Gruppen", [inc.get((g["type"], g["id"]), {}).get("attributes", {}).get("name") for g in b["relationships"].get("betaGroups", {}).get("data", [])])
print("\nUEBERSICHT Name | neuester Bau | hochgeladen | abgelaufen | intern")
for a in sorted(apps, key=lambda x: x["attributes"]["name"].lower()):
    s, d = call("GET", f"/v1/builds?filter[app]={a['id']}&sort=-uploadedDate&limit=1&include=buildBetaDetail")
    b = (d.get("data") or [None])[0]
    if not b:
        print("APP", a["attributes"]["name"], "|", a["attributes"]["bundleId"], "| kein Bau"); continue
    at = b["attributes"]; st = [i["attributes"].get("internalBuildState") for i in d.get("included", []) if i["type"] == "buildBetaDetails"]
    print("APP", a["attributes"]["name"], "|", a["attributes"]["bundleId"], "|", at.get("version"), "|", str(at.get("uploadedDate"))[:10], "|", at.get("expired"), "|", st[:1])
