#!/usr/bin/env python3
"""Legt fehlende App-IDs (Bundle-IDs) an und versucht, die App-Einträge in App Store Connect anzulegen.
Liste: koordination/APPLE_EINTRAEGE_ANLEITUNG.md (Stand 20.12.2026)."""
import json
from asc_abos import call, get_all

APPS = [
    ("Lucevia: Bibel & Lesepläne", "Lucevia – Bibel lesen", "com.nielspiter.bibelglaube", "bibelglaube"),
    ("Etapio: Einrichten mit KI", "Etapio – Raum planen", "com.nielspiter.wohnidee", "wohnidee"),
    ("Etavo: Führerschein Theorie", "Etavo – Theorie Klasse B", "com.nielspiter.vorfahrt", "etavo"),
    ("Klarilo – Fragen einfach erklärt", "Klarilo: Helfer ab 60", "com.nielspiter.nachgefragt", "nachgefragt"),
    ("Fonotinta – Gespräche abschreiben", "Fonotinta: Mitschrift", "com.nielspiter.wortlaut", "wortlaut"),
    ("PlanDuo", "PlanDuo – gemeinsam planen", "com.nielspiter.verabredet", "planduo"),
    ("Sepalio – Pflanzen bestimmen", "Sepalio: Pflanzen & Pflege", "com.nielspiter.pflanzen", "pflanzen"),
    ("LimitBell: Preisalarm", "LimitBell – Wunschpreis", "com.nielspiter.preiswacht", "preiswacht"),
    ("Restitu: Fahrgastrechte", "Restitu – Geld zurück ohne Provision", "com.nielspiter.restitu", "restitu"),
    ("FotoSaldo", "FotoSaldo – Fotos ausmisten", "com.nielspiter.lichtung", "lichtung"),
    ("ManuLinea", "ManuLinea – Handschrift", "com.nielspiter.zeilenweise", "zeilenweise"),
    ("Calendula", "Calendula – Zyklus & Baby", "com.nielspiter.zyklus", "zyklus"),
    ("VentoMap – Revierkarte & Wind", "VentoMap: Jagd-Revierkarte", "com.nielspiter.jagdkarte", "jagdkarte"),
    ("Kilovia – Fahrtenbuch", "Kilovia: Fahrtenbuch", "com.nielspiter.wegbuch", "wegbuch"),
]


def main():
    apps, _ = get_all("/v1/apps?limit=200&fields[apps]=name,bundleId")
    vorhanden = {a["attributes"]["bundleId"]: a["attributes"]["name"] for a in apps}
    for name, ersatz, bid, sku in APPS:
        if bid in vorhanden:
            print(f"SCHON DA   {bid} → {vorhanden[bid]}")
            continue
        s, d = call("GET", f"/v1/bundleIds?filter[identifier]={bid}&limit=5")
        ids = [x for x in d.get("data", []) if x["attributes"]["identifier"] == bid]
        if ids:
            bundle_res = ids[0]["id"]
            print(f"APP-ID da  {bid}")
        else:
            s, d = call("POST", "/v1/bundleIds", {"data": {"type": "bundleIds", "attributes": {
                "identifier": bid, "name": sku, "platform": "IOS"}}})
            print(f"APP-ID neu {bid} → HTTP {s} {json.dumps(d.get('errors', ''), ensure_ascii=False)[:300]}")
            bundle_res = d.get("data", {}).get("id")
        for versuch in (name, ersatz):
            body = {"data": {"type": "apps", "attributes": {"name": versuch, "primaryLocale": "de-DE",
                                                            "sku": sku, "bundleId": bid}}}
            if bundle_res:
                body["data"]["relationships"] = {"bundleId": {"data": {"type": "bundleIds", "id": bundle_res}}}
            s, d = call("POST", "/v1/apps", body)
            print(f"APP-EINTRAG {versuch!r} → HTTP {s} {json.dumps(d.get('errors', d.get('data', {}).get('id', '')), ensure_ascii=False)[:400]}")
            if s in (200, 201):
                break


if __name__ == "__main__":
    main()
