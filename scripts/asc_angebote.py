#!/usr/bin/env python3
"""Setzt abweichende Abo-Angebote aus scripts/asc_angebote.json in App Store Connect:
Länge des Gratis-Tests (alte Tests mit anderer Länge werden ersetzt), Abo-Beschreibung und
Angebotscodes (Gutscheine) für einen Gratis-Monat mit eigenem Code. Kann beliebig oft laufen."""
import json
import sys

from asc_abos import call, err, get_all, rel

TAGE = {"ONE_WEEK": 7, "TWO_WEEKS": 14, "ONE_MONTH": 30}


def territories(sid):
    have, _ = get_all(f"/v1/subscriptions/{sid}/prices?include=territory&limit=200")
    return sorted({p["relationships"]["territory"]["data"]["id"] for p in have
                   if p.get("relationships", {}).get("territory", {}).get("data")})


def set_probe(sid, terrs, dauer):
    have, _ = get_all(f"/v1/subscriptions/{sid}/introductoryOffers?include=territory&limit=200")
    weg, richtig = 0, set()
    for o in have:
        t = o.get("relationships", {}).get("territory", {}).get("data", {}).get("id")
        a = o["attributes"]
        if a.get("duration") == dauer and a.get("offerMode") == "FREE_TRIAL" and t:
            richtig.add(t)
            continue
        s, d = call("DELETE", f"/v1/subscriptionIntroductoryOffers/{o['id']}")
        if s in (200, 204):
            weg += 1
        else:
            print(f"  ::warning::altes Angebot {t} nicht entfernt: HTTP {s} {err(d)}")
    neu, fehler = 0, 0
    for terr in terrs:
        if terr in richtig:
            continue
        s, d = call("POST", "/v1/subscriptionIntroductoryOffers", {"data": {
            "type": "subscriptionIntroductoryOffers",
            "attributes": {"duration": dauer, "offerMode": "FREE_TRIAL", "numberOfPeriods": 1},
            "relationships": {"subscription": rel("subscriptions", sid), "territory": rel("territories", terr)}}})
        if s == 201:
            neu += 1
        else:
            fehler += 1
            if fehler <= 3:
                print(f"  ::warning::Gratis-Test {terr}: HTTP {s} {err(d)}")
    return weg, neu, len(richtig), fehler


def set_texte(sid, texte):
    locs, _ = get_all(f"/v1/subscriptions/{sid}/subscriptionLocalizations?limit=50")
    for l in locs:
        neu = texte.get(l["attributes"]["locale"])
        if neu and l["attributes"].get("description") != neu:
            s, d = call("PATCH", f"/v1/subscriptionLocalizations/{l['id']}", {"data": {
                "type": "subscriptionLocalizations", "id": l["id"], "attributes": {"description": neu}}})
            print(f"  Beschreibung {l['attributes']['locale']}: {'geändert' if s == 200 else f'HTTP {s} {err(d)}'}")


def ensure_code(sid, terrs, c):
    codes, _ = get_all(f"/v1/subscriptions/{sid}/offerCodes?limit=50")
    oc = next((o for o in codes if o["attributes"]["name"] == c["name"]), None)
    if not oc:
        prices, inc = [], []
        for i, t in enumerate(terrs):
            pid = f"${{p{i}}}"
            prices.append({"type": "subscriptionOfferCodePrices", "id": pid})
            inc.append({"type": "subscriptionOfferCodePrices", "id": pid,
                        "relationships": {"territory": rel("territories", t)}})
        s, d = call("POST", "/v1/subscriptionOfferCodes", {"data": {
            "type": "subscriptionOfferCodes",
            "attributes": {"name": c["name"], "customerEligibilities": ["NEW", "EXPIRED"],
                           "offerEligibility": "REPLACE_INTRO_OFFERS", "duration": "ONE_MONTH",
                           "offerMode": "FREE_TRIAL", "numberOfPeriods": 1},
            "relationships": {"subscription": rel("subscriptions", sid), "prices": {"data": prices}}},
            "included": inc})
        if s != 201:
            raise RuntimeError(f"Angebotscode „{c['name']}“ nicht angelegt (HTTP {s}): {err(d)}")
        oc = d["data"]
        print(f"  ✓ Angebot „{c['name']}“ angelegt (1 Monat gratis, {len(terrs)} Länder)")
    else:
        print(f"  ✓ Angebot „{c['name']}“ gab es schon")
    cust, _ = get_all(f"/v1/subscriptionOfferCodes/{oc['id']}/customCodes?limit=50")
    if any(x["attributes"].get("customCode") == c["code"] for x in cust):
        print(f"  ✓ Code {c['code']} gab es schon")
        return
    s, d = call("POST", "/v1/subscriptionOfferCodeCustomCodes", {"data": {
        "type": "subscriptionOfferCodeCustomCodes",
        "attributes": {"customCode": c["code"], "numberOfCodes": c["anzahl"], "expirationDate": c["bis"]},
        "relationships": {"offerCode": rel("subscriptionOfferCodes", oc["id"])}}})
    if s == 409 and "APP_STATE_INVALID" in err(d):
        # Apple gibt einlösbare Codes erst frei, wenn die App im App Store ist; dann läuft dieses Skript erneut.
        print(f"  … Code {c['code']} noch nicht möglich: Apple erlaubt Codes erst, wenn die App im App Store ist")
        return
    if s != 201:
        raise RuntimeError(f"Code {c['code']} nicht angelegt (HTTP {s}): {err(d)}")
    print(f"  ✓ Code {c['code']} angelegt ({c['anzahl']} Einlösungen, gültig bis {c['bis']})")


def main():
    cfg = json.load(open("scripts/asc_angebote.json"))["apps"]
    apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
    by_bundle = {a["attributes"]["bundleId"]: a["id"] for a in apps}
    bad = False
    for name, c in cfg.items():
        print(f"\n== {name} ==")
        app_id = by_bundle.get(c["bundle"])
        try:
            if not app_id:
                raise RuntimeError("nicht in App Store Connect")
            groups, _ = get_all(f"/v1/apps/{app_id}/subscriptionGroups?limit=50")
            subs = {}
            for g in groups:
                ss, _ = get_all(f"/v1/subscriptionGroups/{g['id']}/subscriptions?limit=50")
                subs.update({s_["attributes"]["productId"]: s_["id"] for s_ in ss})
            for art in ("jahr", "monat"):
                pid = f"{c['prefix']}.premium.{'yearly' if art == 'jahr' else 'monthly'}"
                sid = subs.get(pid)
                if not sid:
                    raise RuntimeError(f"Abo {pid} fehlt (erst asc_abos.py laufen lassen)")
                terrs = territories(sid)
                print(f"- {pid} ({len(terrs)} Länder)")
                if art in c.get("probe_bei", []):
                    weg, neu, alt, f = set_probe(sid, terrs, c["probe"])
                    print(f"  ✓ {TAGE[c['probe']]} Tage gratis: {neu} neu, {alt} schon da, {weg} alte entfernt, {f} Fehler")
                    bad |= f > 0
                if c.get("texte", {}).get(art):
                    set_texte(sid, c["texte"][art])
                for code in c.get("codes", []):
                    if code["abo"] == art:
                        ensure_code(sid, terrs, code)
        except RuntimeError as e:
            bad = True
            print(f"::error::{name}: {e}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
