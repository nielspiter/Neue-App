#!/usr/bin/env python3
"""Holt echte Rückmeldungen von Apple (App Store Connect) für alle Apps im Repo:
TestFlight-Kommentare mit Bildschirmfoto, TestFlight-Absturzmeldungen und App-Store-Bewertungen.

Schreibt je App eine Datei <ausgabe>/<App>.md und <App>.count (Anzahl Einträge).
Keine Namen oder E-Mail-Adressen der Tester, nur Text, Datum, Gerät und Version, weil die Aufgaben öffentlich sind.
Aufruf: qa_feedback.py <repo-wurzel> <ausgabe>   (braucht ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_P8)
"""
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

import jwt  # PyJWT

API = "https://api.appstoreconnect.apple.com"


def token():
    now = int(time.time())
    return jwt.encode({"iss": os.environ["ASC_ISSUER_ID"], "iat": now, "exp": now + 1100, "aud": "appstoreconnect-v1"},
                      os.environ["ASC_KEY_P8"], algorithm="ES256", headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"})


TOKEN = None


def get(path, params=None):
    url = API + path + ("?" + urllib.parse.urlencode(params) if params else "")
    req = urllib.request.Request(url, headers={"Authorization": f"Bearer {TOKEN}"})
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return json.load(r)
    except urllib.error.HTTPError as e:
        print(f"  {path}: HTTP {e.code}")
        return None


def clean(text, limit=600):
    text = re.sub(r"[\w.+-]+@[\w-]+\.[\w.]+", "[E-Mail entfernt]", text or "")
    return " ".join(text.split())[:limit]


def main():
    global TOKEN
    repo, out = Path(sys.argv[1]), Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    TOKEN = token()
    for spec in sorted(repo.glob("Apps/*/project.yml")):
        app = spec.parent.name
        m = re.search(r"PRODUCT_BUNDLE_IDENTIFIER:\s*(\S+)", spec.read_text())
        if not m:
            continue
        found = get("/v1/apps", {"filter[bundleId]": m.group(1), "fields[apps]": "name,bundleId"})
        if not found or not found.get("data"):
            print(f"{app}: noch nicht in App Store Connect")
            continue
        app_id = found["data"][0]["id"]
        lines, count = [f"# Rückmeldungen: {app}", ""], 0

        fb = get(f"/v1/apps/{app_id}/betaFeedbackScreenshotSubmissions", {"limit": 30, "sort": "-createdDate"})
        items = (fb or {}).get("data", [])
        lines += [f"## TestFlight-Kommentare ({len(items)})", ""]
        for i in items:
            a = i.get("attributes", {})
            lines.append(f"- {a.get('createdDate', '')[:10]} · {a.get('deviceModel', '')} iOS {a.get('osVersion', '')}: "
                         f"{clean(a.get('comment')) or '(nur Bildschirmfoto)'}")
        count += len(items)

        cr = get(f"/v1/apps/{app_id}/betaFeedbackCrashSubmissions", {"limit": 30, "sort": "-createdDate"})
        items = (cr or {}).get("data", [])
        lines += ["", f"## TestFlight-Abstürze ({len(items)})", ""]
        for i in items:
            a = i.get("attributes", {})
            lines.append(f"- {a.get('createdDate', '')[:10]} · {a.get('deviceModel', '')} iOS {a.get('osVersion', '')}"
                         f"{': ' + clean(a.get('comment')) if a.get('comment') else ''}")
        count += len(items)

        rv = get(f"/v1/apps/{app_id}/customerReviews", {"limit": 30, "sort": "-createdDate"})
        items = (rv or {}).get("data", [])
        lines += ["", f"## App-Store-Bewertungen ({len(items)})", ""]
        for i in items:
            a = i.get("attributes", {})
            lines.append(f"- {a.get('createdDate', '')[:10]} · {a.get('rating', '?')}/5 · {a.get('territory', '')}: "
                         f"**{clean(a.get('title'), 120)}** {clean(a.get('body'))}")
        count += len(items)

        lines += ["", "_Automatisch geholt vom Workflow „Rückmeldungen“. Ohne Namen und E-Mail-Adressen._"]
        (out / f"{app}.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
        (out / f"{app}.count").write_text(str(count))
        print(f"{app}: {count} Rückmeldungen")


if __name__ == "__main__":
    main()
