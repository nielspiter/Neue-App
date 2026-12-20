#!/usr/bin/env python3
"""Nur lesend: Apps ohne Build mit Bundle-ID und letzten Upload-Versuchen (Fehler)."""
import json
from asc_abos import get_all, call

apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
print(f"Apps gesamt: {len(apps)}")
for a in sorted(apps, key=lambda x: x["attributes"]["name"]):
    n, bid, aid = a["attributes"]["name"], a["attributes"]["bundleId"], a["id"]
    s, d = call("GET", f"/v1/builds?filter[app]={aid}&sort=-uploadedDate&limit=1&include=buildBetaDetail")
    b = (d.get("data") or [None])[0]
    if b and not __import__("os").environ.get("NUR"):
        det = next((i["attributes"] for i in d.get("included", []) if i["type"] == "buildBetaDetails"), {})
        print(f"BUILD  {n} | {bid} | {b['attributes'].get('version')} {b['attributes'].get('processingState')} {det.get('internalBuildState')}")
        continue
    print(f"OHNE   {n} | {bid}")
    for pth in (f"/v1/buildUploads?filter[app]={aid}&limit=5", f"/v1/apps/{aid}/buildUploads?limit=5", f"/v1/builds?filter[app]={aid}&limit=5&filter[processingState]=PROCESSING,FAILED,INVALID"):
        s, d = call("GET", pth); print("    ", pth, s, json.dumps(d.get("errors") or [x.get("attributes") for x in d.get("data", [])], ensure_ascii=False)[:3000])
    for u in d.get("data", []):
        at = u.get("attributes", {})
        print("     upload:", json.dumps(at, ensure_ascii=False)[:2500])
