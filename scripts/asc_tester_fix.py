#!/usr/bin/env python3
"""TestFlight: je App prüfen, ob der Tester die neueste gültige Fassung sehen kann; offene Einladungen neu senden.
Inhaber 20.12.: „Die angeforderte App ist nicht verfügbar oder existiert nicht“ bei neu hochgeladenen Apps.
E-Mails werden gekürzt (Log ist öffentlich)."""
from asc_abos import get_all, call, err

def mask(e):
    if not e or "@" not in e: return str(e)
    a, b = e.split("@", 1)
    return a[:2] + "…@" + b

apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
offen, neu_gesendet, ok = [], [], []
for app in sorted(apps, key=lambda a: a["attributes"]["name"]):
    n, aid = app["attributes"]["name"], app["id"]
    s, d = call("GET", f"/v1/builds?filter[app]={aid}&sort=-uploadedDate&limit=1&include=buildBetaDetail")
    b = (d.get("data") or [None])[0]
    if not b:
        print(f"{n}: kein Build"); continue
    det = next((i["attributes"] for i in d.get("included", []) if i["type"] == "buildBetaDetails"), {})
    bv, exp, ist = b["attributes"].get("version"), b["attributes"].get("expired"), det.get("internalBuildState")
    groups, _ = get_all(f"/v1/apps/{aid}/betaGroups?limit=50")
    intern = [g for g in groups if g["attributes"].get("isInternalGroup")]
    zeilen = []
    for g in intern:
        ts, _ = get_all(f"/v1/betaGroups/{g['id']}/betaTesters?limit=50")
        gb, _ = get_all(f"/v1/betaGroups/{g['id']}/builds?limit=5")
        drin = bv in [x["attributes"].get("version") for x in gb] or g["attributes"].get("hasAccessToAllBuilds")
        for t in ts:
            st = t["attributes"].get("state")
            zeilen.append(f"{g['attributes']['name']}/{mask(t['attributes'].get('email'))}/{st}")
            if st not in ("INSTALLED", "ACCEPTED"):
                s2, d2 = call("POST", "/v1/betaTesterInvitations", {"data": {"type": "betaTesterInvitations", "relationships": {
                    "app": {"data": {"type": "apps", "id": aid}}, "betaTester": {"data": {"type": "betaTesters", "id": t["id"]}}}}})
                neu_gesendet.append(f"{n} ({st}) → Einladung neu {s2}" + ("" if s2 < 300 else " " + err(d2)))
        if not drin:
            zeilen.append(f"{g['attributes']['name']}: Build {bv} NICHT in Gruppe")
    flag = "OK" if (not exp and ist == "IN_BETA_TESTING" and any("INSTALLED" in z or "ACCEPTED" in z for z in zeilen)) else "PRÜFEN"
    (ok if flag == "OK" else offen).append(n)
    print(f"{flag:6} {n}: Build {bv} abgelaufen={exp} intern={ist} | " + "; ".join(zeilen))
print("\nNeu gesendete Einladungen:"); [print("  ", x) for x in neu_gesendet]
print(f"\nOK: {len(ok)}  PRÜFEN: {len(offen)} -> {offen}")
