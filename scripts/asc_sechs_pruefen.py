#!/usr/bin/env python3
"""Für die Apps in NUR (Bundle-IDs, Komma): Build-Stand, Gruppe „Niels“ mit allen Builds und Tester sicherstellen.
Einladung nur, wenn der Tester für diese App noch nie eingeladen wurde. E-Mails gekürzt."""
import os
from asc_abos import get_all, call, err
nur = set(x.strip() for x in os.environ.get("NUR", "").split(",") if x.strip())
def mask(e):
    if not e or "@" not in e: return str(e)
    a, b = e.split("@", 1); return a[:2] + "…@" + b
apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
ref = next(a for a in apps if a["attributes"]["bundleId"] == "com.nielspiter.gainplate")
g0 = [g for g in get_all(f"/v1/betaGroups?filter[app]={ref['id']}")[0] if g["attributes"].get("isInternalGroup")][0]
ref_tester = get_all(f"/v1/betaGroups/{g0['id']}/betaTesters?limit=50")[0]
testers = [t["id"] for t in ref_tester]
print(f"Apps gesamt: {len(apps)}")
for a in sorted(apps, key=lambda x: x["attributes"]["name"]):
    n, bid, aid = a["attributes"]["name"], a["attributes"]["bundleId"], a["id"]
    if nur and bid not in nur: continue
    s, d = call("GET", f"/v1/builds?filter[app]={aid}&sort=-uploadedDate&limit=1&include=buildBetaDetail")
    b = (d.get("data") or [None])[0]
    if not b:
        print(f"OHNE   {n} | {bid}")
        s, d = call("GET", f"/v1/apps/{aid}/buildUploads?limit=3")
        for u in (d.get("data") or []):
            ua = u["attributes"]
            print(f"       Upload {ua.get('cfBundleVersion')} {ua.get('uploadedDate') or ua.get('createdDate')} {ua.get('state')}")
        if s >= 300: print(f"       Uploads {s} {err(d)}")
        continue
    det = next((i["attributes"] for i in d.get("included", []) if i["type"] == "buildBetaDetails"), {})
    gs, _ = get_all(f"/v1/betaGroups?filter[app]={aid}")
    intern = [g for g in gs if g["attributes"].get("isInternalGroup")]
    notiz = []
    if not intern:
        s, d = call("POST", "/v1/betaGroups", {"data": {"type": "betaGroups", "attributes": {"name": "Niels", "isInternalGroup": True, "hasAccessToAllBuilds": True},
            "relationships": {"app": {"data": {"type": "apps", "id": aid}}}}})
        if s >= 300: print(f"FEHLER {n}: Gruppe {s} {err(d)}"); continue
        g = d["data"]; notiz.append("Gruppe neu")
    else:
        g = intern[0]
        if not g["attributes"].get("hasAccessToAllBuilds"):
            s, _ = call("PATCH", f"/v1/betaGroups/{g['id']}", {"data": {"type": "betaGroups", "id": g["id"], "attributes": {"hasAccessToAllBuilds": True}}})
            notiz.append(f"alle Builds {s}")
    ts, _ = get_all(f"/v1/betaGroups/{g['id']}/betaTesters?limit=50")
    da = {(x["attributes"].get("email") or "").lower() for x in ts}
    miss = [t["id"] for t in ref_tester if (t["attributes"].get("email") or "").lower() not in da]
    if miss:
        # Einzeln eintragen: Ein nicht zuweisbarer Tester würde sonst alle verhindern.
        for t in miss:
            s, d = call("POST", f"/v1/betaGroups/{g['id']}/relationships/betaTesters", {"data": [{"type": "betaTesters", "id": t}]})
            if s >= 300:  # Bei Apple ist ein Tester je App neu anzulegen, wenn sich der vorhandene nicht zuordnen lässt.
                ta = next(x["attributes"] for x in ref_tester if x["id"] == t)
                s, d = call("POST", "/v1/betaTesters", {"data": {"type": "betaTesters",
                    "attributes": {k: ta[k] for k in ("email", "firstName", "lastName") if ta.get(k)},
                    "relationships": {"betaGroups": {"data": [{"type": "betaGroups", "id": g["id"]}]}}}})
            notiz.append(f"Tester eingetragen {s} " + (err(d)[:300] if s >= 300 else ""))
        ts, _ = get_all(f"/v1/betaGroups/{g['id']}/betaTesters?limit=50")
    tz = []
    for t in ts:
        st = t["attributes"].get("state"); tz.append(f"{mask(t['attributes'].get('email'))}/{st}")
        if st == "NOT_INVITED":
            s, d = call("POST", "/v1/betaTesterInvitations", {"data": {"type": "betaTesterInvitations", "relationships": {
                "app": {"data": {"type": "apps", "id": aid}}, "betaTester": {"data": {"type": "betaTesters", "id": t["id"]}}}}})
            notiz.append(f"Einladung {s}")
    at = b["attributes"]
    ok = at.get("processingState") == "VALID" and not at.get("expired") and det.get("internalBuildState") == "IN_BETA_TESTING" and ts
    print(f"{'OK' if ok else 'PRÜFEN':6} {n} | {bid} | Build {at.get('version')} {at.get('processingState')} {det.get('internalBuildState')} | "
          f"Gruppe {g['attributes'].get('name')} | {'; '.join(tz)} | {', '.join(notiz)}")
    s, d = call("GET", f"/v1/builds/{b['id']}/metrics/betaBuildUsages")
    werte = [p["values"] for x in (d.get("data") or []) for p in x.get("dataPoints", [])] if s < 300 else f"{s} {err(d)[:150]}"
    print(f"       Nutzung {werte}")
