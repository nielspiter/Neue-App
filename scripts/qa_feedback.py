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


def private_key():
    """Schlüssel robust einlesen: mit oder ohne Kopfzeilen, mit echten oder als \\n geschriebenen Zeilenumbrüchen."""
    import base64
    raw = os.environ["ASC_KEY_P8"].strip().replace("\\n", "\n")
    body = re.sub(r"-----(BEGIN|END)[A-Z ]*-----", "", raw)
    body = re.sub(r"\s+", "", body)
    try:
        decoded = base64.b64decode(body + "=" * (-len(body) % 4)).decode()
        if "BEGIN" in decoded:  # ganze Datei war zusätzlich base64-verpackt
            return private_key_from(decoded)
    except Exception:
        pass
    lines = [body[i:i + 64] for i in range(0, len(body), 64)]
    return "-----BEGIN PRIVATE KEY-----\n" + "\n".join(lines) + "\n-----END PRIVATE KEY-----\n"


def private_key_from(text):
    body = re.sub(r"\s+", "", re.sub(r"-----(BEGIN|END)[A-Z ]*-----", "", text))
    lines = [body[i:i + 64] for i in range(0, len(body), 64)]
    return "-----BEGIN PRIVATE KEY-----\n" + "\n".join(lines) + "\n-----END PRIVATE KEY-----\n"


def token():
    now = int(time.time())
    return jwt.encode({"iss": os.environ["ASC_ISSUER_ID"], "iat": now, "exp": now + 1100, "aud": "appstoreconnect-v1"},
                      private_key(), algorithm="ES256", headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"})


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
    try:
        TOKEN = token()
    except Exception as e:  # Schlüssel unlesbar: melden statt abbrechen
        print(f"::warning::App-Store-Connect-Schlüssel (ASC_KEY_P8) nicht lesbar: {type(e).__name__}")
        return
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
