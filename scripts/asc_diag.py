#!/usr/bin/env python3
"""Nur lesend: letzte Uploads mit Fehlern je App (Diagnose 20.12.)."""
import json
from asc_abos import get_all, call
apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
for a in sorted(apps, key=lambda x: x["attributes"]["name"]):
    s, d = call("GET", f"/v1/apps/{a['id']}/buildUploads?limit=3&sort=-uploadedDate")
    ups = d.get("data", []) if s == 200 else []
    for u in ups[:2]:
        at = u["attributes"]; st = at.get("state", {})
        if (at.get("uploadedDate") or at.get("createdDate") or "") < "2026-12-19":
            continue
        print(a["attributes"]["name"], a["attributes"]["bundleId"], at.get("cfBundleVersion"), at.get("uploadedDate") or at.get("createdDate"),
              st.get("state"), json.dumps([e.get("code")+": "+e.get("description","")[:300] for e in st.get("errors", [])], ensure_ascii=False))
s, d = call("GET", "/v1/builds?limit=5&sort=-uploadedDate&fields[builds]=version,uploadedDate,expired,processingState&include=app")
print("neueste Builds:", s, json.dumps([(b["attributes"]["uploadedDate"], b["attributes"]["expired"], b["attributes"]["processingState"]) for b in d.get("data", [])]))
