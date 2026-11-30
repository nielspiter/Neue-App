#!/usr/bin/env python3
"""Legt die App-IDs (Bundle-IDs) aller Apps bei Apple an und zeigt, welche Apps es in App Store Connect schon gibt.

Nutzt die App Store Connect API mit den GitHub-Geheimnissen ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_P8.
Kann beliebig oft laufen: Vorhandenes wird nur gemeldet, nicht doppelt angelegt.
"""
import json
import os
import pathlib
import re
import sys
import time
import urllib.error
import urllib.request

import jwt  # PyJWT

from asc_clean import clean_p8, describe_p8

API = "https://api.appstoreconnect.apple.com/v1"


def token():
    key = clean_p8(os.environ["ASC_KEY_P8"])
    now = int(time.time())
    return jwt.encode(
        {"iss": os.environ["ASC_ISSUER_ID"].strip(), "iat": now, "exp": now + 900, "aud": "appstoreconnect-v1"},
        key,
        algorithm="ES256",
        headers={"kid": os.environ["ASC_KEY_ID"].strip(), "typ": "JWT"},
    )


def call(method, path, body=None):
    req = urllib.request.Request(
        API + path,
        method=method,
        data=json.dumps(body).encode() if body else None,
        headers={"Authorization": "Bearer " + token(), "Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(req) as r:
            return r.status, json.loads(r.read() or b"{}")
    except urllib.error.HTTPError as e:
        return e.code, json.loads(e.read() or b"{}")


def apps_in_repo():
    out = []
    for yml in sorted(pathlib.Path("Apps").glob("*/project.yml")):
        m = re.search(r"PRODUCT_BUNDLE_IDENTIFIER:\s*(\S+)", yml.read_text())
        if m:
            out.append((yml.parent.name, m.group(1)))
    return out


def main():
    for n in ("ASC_KEY_ID", "ASC_ISSUER_ID", "ASC_KEY_P8"):
        if not os.environ.get(n, "").strip():
            print(f"::error::GitHub-Geheimnis {n} fehlt.")
            return 1

    try:
        token()
    except Exception as e:  # noqa: BLE001
        print(f"::error::ASC_KEY_P8 lässt sich nicht lesen ({type(e).__name__}). Eingetragen: {describe_p8(os.environ['ASC_KEY_P8'])}")
        return 1
    if os.environ.get("WRITE_P8_TO"):
        pathlib.Path(os.environ["WRITE_P8_TO"]).write_text(clean_p8(os.environ["ASC_KEY_P8"]))

    status, data = call("GET", "/bundleIds?limit=200&fields[bundleIds]=identifier,name,platform")
    if status != 200:
        import hashlib
        def fp(name):
            raw = os.environ[name]
            v = raw.strip()
            return (f"{name}: {len(v)} Zeichen{' (mit Leerzeichen/Umbruch am Rand)' if raw != v else ''}, "
                    f"Prüfsumme {hashlib.sha256(v.encode()).hexdigest()[:6]}")
        print(f"::error::Apple lehnt den Schlüssel ab (HTTP {status}): {json.dumps(data.get('errors', data))[:300]}")
        print(fp("ASC_KEY_ID")); print(fp("ASC_ISSUER_ID"))
        print("ASC_KEY_P8: " + describe_p8(os.environ["ASC_KEY_P8"]))
        return 1
    existing = {b["attributes"]["identifier"] for b in data.get("data", [])}

    failed = False
    for name, bid in apps_in_repo():
        if bid in existing:
            print(f"✓ {name}: App-ID {bid} gab es schon")
            continue
        status, data = call("POST", "/bundleIds", {
            "data": {"type": "bundleIds", "attributes": {"identifier": bid, "name": name, "platform": "IOS"}}
        })
        if status == 201:
            print(f"✓ {name}: App-ID {bid} neu angelegt")
        else:
            failed = True
            print(f"::error::{name}: App-ID {bid} nicht angelegt (HTTP {status}): {json.dumps(data.get('errors', data))[:500]}")

    status, data = call("GET", "/apps?limit=200&fields[apps]=name,bundleId,sku")
    if status == 200:
        have = {a["attributes"]["bundleId"]: a["attributes"]["name"] for a in data.get("data", [])}
        print("\nApps in App Store Connect:")
        for name, bid in apps_in_repo():
            print(f"  {'✓' if bid in have else '✗ fehlt'} {name} ({bid}){' als „' + have[bid] + '“' if bid in have else ''}")
    else:
        print(f"::warning::App-Liste nicht lesbar (HTTP {status})")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
