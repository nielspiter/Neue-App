#!/usr/bin/env python3
"""Legt in App Store Connect je App die Abos an (Jahr + Monat), setzt die Preise aus scripts/asc_preise.json
für alle Länder (deutscher Preis, von Apple umgerechnet) und gibt dem Jahresabo 7 Tage gratis.

Kann beliebig oft laufen: Vorhandenes wird erkannt und nicht doppelt angelegt.
Optional: Umgebungsvariable NUR_APPS="GainPlate,Restlos" beschränkt auf einzelne Apps.
"""
import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

import jwt  # PyJWT

from asc_clean import clean_p8

API = "https://api.appstoreconnect.apple.com"
_tok = {"t": None, "exp": 0}


def token():
    now = int(time.time())
    if _tok["t"] and _tok["exp"] - now > 120:
        return _tok["t"]
    key = clean_p8(os.environ["ASC_KEY_P8"])
    _tok["exp"] = now + 1100
    _tok["t"] = jwt.encode(
        {"iss": os.environ["ASC_ISSUER_ID"].strip(), "iat": now, "exp": _tok["exp"], "aud": "appstoreconnect-v1"},
        key, algorithm="ES256", headers={"kid": os.environ["ASC_KEY_ID"].strip(), "typ": "JWT"})
    return _tok["t"]


def call(method, path, body=None):
    url = path if path.startswith("http") else API + path
    for attempt in range(8):
        req = urllib.request.Request(url, method=method, data=json.dumps(body).encode() if body else None,
                                     headers={"Authorization": "Bearer " + token(), "Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                return r.status, json.loads(r.read() or b"{}")
        except urllib.error.HTTPError as e:
            data = json.loads(e.read() or b"{}")
            if e.code == 429 or e.code >= 500:
                wait = 60 if e.code == 429 else 5 * (attempt + 1)
                print(f"  … Apple bremst (HTTP {e.code}), warte {wait} s")
                time.sleep(wait)
                continue
            return e.code, data
        except (urllib.error.URLError, TimeoutError):
            time.sleep(5 * (attempt + 1))
    return 0, {}


def get_all(path):
    out, inc = [], []
    url = path
    while url:
        s, d = call("GET", url)
        if s != 200:
            raise RuntimeError(f"GET {path} → HTTP {s}: {json.dumps(d.get('errors', d))[:300]}")
        out += d.get("data", [])
        inc += d.get("included", [])
        url = d.get("links", {}).get("next")
    return out, inc


def err(d):
    return json.dumps(d.get("errors", d), ensure_ascii=False)[:400]


def rel(t, i):
    return {"data": {"type": t, "id": i}}


TEXTE = {
    "jahr": {"de-DE": ("Premium Jahr", "Alle Funktionen für ein Jahr, 7 Tage gratis"),
             "en-US": ("Premium Yearly", "All features for one year, 7 days free")},
    "monat": {"de-DE": ("Premium Monat", "Alle Funktionen, monatlich kündbar"),
              "en-US": ("Premium Monthly", "All features, cancel monthly")},
}


def ensure_group(app_id, name):
    groups, _ = get_all(f"/v1/apps/{app_id}/subscriptionGroups?limit=50")
    for g in groups:
        if g["attributes"]["referenceName"] == "Premium":
            return g["id"]
    s, d = call("POST", "/v1/subscriptionGroups", {"data": {
        "type": "subscriptionGroups", "attributes": {"referenceName": "Premium"},
        "relationships": {"app": rel("apps", app_id)}}})
    if s != 201:
        raise RuntimeError(f"Abo-Gruppe nicht angelegt (HTTP {s}): {err(d)}")
    gid = d["data"]["id"]
    for loc, title in (("de-DE", f"{name} Premium"), ("en-US", f"{name} Premium")):
        s, d = call("POST", "/v1/subscriptionGroupLocalizations", {"data": {
            "type": "subscriptionGroupLocalizations", "attributes": {"locale": loc, "name": title},
            "relationships": {"subscriptionGroup": rel("subscriptionGroups", gid)}}})
        if s != 201:
            print(f"  ::warning::Gruppen-Text {loc}: HTTP {s} {err(d)}")
    return gid


def ensure_sub(gid, product_id, art):
    subs, _ = get_all(f"/v1/subscriptionGroups/{gid}/subscriptions?limit=50")
    for s_ in subs:
        if s_["attributes"]["productId"] == product_id:
            return s_["id"], False
    s, d = call("POST", "/v1/subscriptions", {"data": {
        "type": "subscriptions",
        "attributes": {"name": TEXTE[art]["de-DE"][0], "productId": product_id, "familySharable": False,
                       "subscriptionPeriod": "ONE_YEAR" if art == "jahr" else "ONE_MONTH",
                       "groupLevel": 1 if art == "jahr" else 2},
        "relationships": {"group": rel("subscriptionGroups", gid)}}})
    if s != 201:
        raise RuntimeError(f"Abo {product_id} nicht angelegt (HTTP {s}): {err(d)}")
    sid = d["data"]["id"]
    for loc, (title, desc) in TEXTE[art].items():
        s, d = call("POST", "/v1/subscriptionLocalizations", {"data": {
            "type": "subscriptionLocalizations", "attributes": {"locale": loc, "name": title, "description": desc},
            "relationships": {"subscription": rel("subscriptions", sid)}}})
        if s != 201:
            print(f"  ::warning::Abo-Text {loc}: HTTP {s} {err(d)}")
    return sid, True


def set_prices(sid, euro):
    # Preisstufe für Deutschland finden
    pts, _ = get_all(f"/v1/subscriptions/{sid}/pricePoints?filter[territory]=DEU&limit=200")
    match = [p for p in pts if abs(float(p["attributes"]["customerPrice"]) - float(euro)) < 0.001]
    if not match:
        near = sorted(pts, key=lambda p: abs(float(p["attributes"]["customerPrice"]) - float(euro)))[:3]
        raise RuntimeError(f"keine Apple-Preisstufe {euro} € (nächste: {[p['attributes']['customerPrice'] for p in near]})")
    base = match[0]["id"]
    eq, _ = get_all(f"/v1/subscriptionPricePoints/{base}/equalizations?include=territory&limit=200")
    points = {"DEU": base}
    for p in eq:
        t = p.get("relationships", {}).get("territory", {}).get("data", {}).get("id")
        if t:
            points.setdefault(t, p["id"])

    have, _ = get_all(f"/v1/subscriptions/{sid}/prices?include=territory&limit=200")
    done = {p["relationships"]["territory"]["data"]["id"] for p in have
            if p.get("relationships", {}).get("territory", {}).get("data")}
    # Verfügbarkeit in allen Ländern
    s, d = call("POST", "/v1/subscriptionAvailabilities", {"data": {
        "type": "subscriptionAvailabilities", "attributes": {"availableInNewTerritories": True},
        "relationships": {"subscription": rel("subscriptions", sid),
                          "availableTerritories": {"data": [{"type": "territories", "id": t} for t in points]}}}})
    if s not in (200, 201, 409):
        print(f"  ::warning::Verfügbarkeit: HTTP {s} {err(d)}")
    neu, fehler = 0, 0
    for terr, pp in points.items():
        if terr in done:
            continue
        s, d = call("POST", "/v1/subscriptionPrices", {"data": {
            "type": "subscriptionPrices", "attributes": {"preserveCurrentPrice": False},
            "relationships": {"subscription": rel("subscriptions", sid),
                              "subscriptionPricePoint": rel("subscriptionPricePoints", pp),
                              "territory": rel("territories", terr)}}})
        if s == 201:
            neu += 1
        else:
            fehler += 1
            if fehler <= 3:
                print(f"  ::warning::Preis {terr}: HTTP {s} {err(d)}")
    return list(points), neu, fehler, len(done)


def set_trial(sid, territories):
    have, _ = get_all(f"/v1/subscriptions/{sid}/introductoryOffers?include=territory&limit=200")
    done = {o["relationships"]["territory"]["data"]["id"] for o in have
            if o.get("relationships", {}).get("territory", {}).get("data")}
    falsch = [o for o in have if o["attributes"].get("duration") != "ONE_WEEK"
              or o["attributes"].get("offerMode") != "FREE_TRIAL"]
    if falsch:
        print(f"  ::warning::{len(falsch)} Einführungsangebote sind nicht „7 Tage gratis“ – bitte prüfen")
    neu, fehler = 0, 0
    for terr in territories:
        if terr in done:
            continue
        s, d = call("POST", "/v1/subscriptionIntroductoryOffers", {"data": {
            "type": "subscriptionIntroductoryOffers",
            "attributes": {"duration": "ONE_WEEK", "offerMode": "FREE_TRIAL", "numberOfPeriods": 1},
            "relationships": {"subscription": rel("subscriptions", sid), "territory": rel("territories", terr)}}})
        if s == 201:
            neu += 1
        elif s == 409 and "overlaps with existing offer" in err(d):
            done.add(terr)  # gab es schon (z. B. von einem parallelen Lauf angelegt)
        else:
            fehler += 1
            if fehler <= 3:
                print(f"  ::warning::Gratis-Woche {terr}: HTTP {s} {err(d)}")
    return neu, fehler, len(done)


def main():
    cfg = json.load(open("scripts/asc_preise.json"))["apps"]
    nur = {x.strip() for x in os.environ.get("NUR_APPS", "").split(",") if x.strip()}
    apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
    by_bundle = {a["attributes"]["bundleId"]: a["id"] for a in apps}
    try:  # Apps mit eigenem Angebot bekommen den Gratis-Test von asc_angebote.py
        eigene = set(json.load(open("scripts/asc_angebote.json"))["apps"])
    except FileNotFoundError:
        eigene = set()
    bad = False
    for name, c in cfg.items():
        if nur and name not in nur:
            continue
        app_id = by_bundle.get(c["bundle"])
        print(f"\n== {name} ==")
        if not app_id:
            print(f"::warning::{name}: nicht in App Store Connect, übersprungen")
            continue
        try:
            gid = ensure_group(app_id, name)
            for art in ("jahr", "monat"):
                pid = f"{c['prefix']}.premium.{'yearly' if art == 'jahr' else 'monthly'}"
                sid, neu = ensure_sub(gid, pid, art)
                terrs, n, f, alt = set_prices(sid, c[art])
                print(f"✓ {pid}: {'neu angelegt' if neu else 'gab es schon'}; Preis {c[art]} € in {len(terrs)} Ländern "
                      f"({n} neu, {alt} schon da, {f} Fehler)")
                if f:
                    bad = True
                if art == "jahr" and name not in eigene:
                    n, f, alt = set_trial(sid, terrs)
                    print(f"✓ {pid}: 7 Tage gratis ({n} neu, {alt} schon da, {f} Fehler)")
                    if f:
                        bad = True
        except RuntimeError as e:
            bad = True
            print(f"::error::{name}: {e}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
