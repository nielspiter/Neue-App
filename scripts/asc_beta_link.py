#!/usr/bin/env python3
"""Öffentlicher TestFlight-Link für eine App (externe Testgruppe, Beta-Prüfung durch Apple).

ASC_MODUS=pruefen (Standard): nur lesen und zeigen, was fehlt. Ändert nichts.
ASC_MODUS=einreichen: Testinfos und Kontakt eintragen, Gruppe mit öffentlichem Link anlegen,
neuesten Build zuordnen und zur Beta-Prüfung einreichen. Nur nach dem Ja des Inhabers starten.

Eingaben (Umgebung): ASC_APP (Bundle-ID), BETA_KONTAKT_EMAIL, BETA_KONTAKT_VORNAME, BETA_KONTAKT_NACHNAME,
BETA_KONTAKT_TELEFON (nur Apple sieht es), BETA_LIMIT (Standard 100), BETA_GRUPPE.
Kontaktdaten kommen aus Repo-Geheimnissen, nie aus dem Code.
"""
import json
import os
import sys
import urllib.request

from asc_abos import call, get_all, err, rel

APPS = {
    "GainPlate": {
        "bundle": "com.nielspiter.gainplate",
        "privacy": "https://nielspiter.github.io/Neue-App/gainplate/privacy.html",
        "notes": "No account needed. Photo estimates need a meal photo.",
        "beschreibung": {
            "de-DE": "Kalorien und Nährwerte per Foto schätzen, Tagebuch, Ziele für Aufbauen und Halten. "
                     "Bitte probiere ein paar Mahlzeiten-Fotos aus und schick Rückmeldung über TestFlight.",
            "en-US": "Estimate calories and nutrients from a photo, food diary, goals for gaining and maintaining. "
                     "Please try a few meal photos and send feedback via TestFlight.",
        },
        "neu": {
            "de-DE": "Testfassung: Foto-Schätzung, Tagebuch, Fortschritt, Profil. Rückmeldung gern per Bildschirmfoto in TestFlight.",
            "en-US": "Test build: photo estimate, diary, progress, profile. Feedback welcome via screenshot in TestFlight.",
        },
    },
    "Wiederwert": {
        "bundle": "com.nielspiter.wiederwert",
        "privacy": "https://nielspiter.github.io/Neue-App/wiederwert/privacy.html",
        "notes": "No account needed. Take a photo of an item you want to sell; the app drafts listings for marketplaces. "
                 "Publishing hands the draft over to the marketplace app; nothing is posted automatically.",
        "beschreibung": {
            "de-DE": "Gebrauchtes fotografieren, Wert einschätzen lassen und fertige Inserate für Marktplätze bekommen. "
                     "Bitte probiere ein paar Gegenstände aus und schick Rückmeldung über TestFlight.",
            "en-US": "Photograph second-hand items, get a value estimate and ready-made listings for marketplaces. "
                     "Please try a few items and send feedback via TestFlight.",
        },
        "neu": {
            "de-DE": "Testfassung: Fotos aufnehmen, Angebot erstellen, Inserate prüfen und an Marktplätze übergeben. "
                     "Rückmeldung gern per Bildschirmfoto in TestFlight.",
            "en-US": "Test build: take photos, create an offer, check listings and hand them to marketplaces. "
                     "Feedback welcome via screenshot in TestFlight.",
        },
    },
}
APP = APPS[os.environ.get("BETA_APP", "GainPlate")]
BUNDLE = os.environ.get("ASC_APP", APP["bundle"])
MODUS = os.environ.get("ASC_MODUS", "pruefen")
GRUPPE = os.environ.get("BETA_GRUPPE", "Öffentlicher Test")
LIMIT = int(os.environ.get("BETA_LIMIT", "100"))
PRIVACY = os.environ.get("BETA_PRIVACY_URL", APP["privacy"])
BESCHREIBUNG = APP["beschreibung"]
NEU = APP["neu"]


def zeig(titel, wert):
    print(f"{titel:34} {wert}")


def main():
    apps, _ = get_all(f"/v1/apps?filter[bundleId]={BUNDLE}")
    if not apps:
        sys.exit(f"App {BUNDLE} nicht gefunden")
    app = apps[0]
    aid = app["id"]
    zeig("App", f"{app['attributes']['name']} ({aid})")

    builds, inc = get_all(f"/v1/builds?filter[app]={aid}&sort=-uploadedDate&limit=1&include=buildBetaDetail")
    if not builds:
        sys.exit("Kein Build vorhanden")
    b = builds[0]
    bd = next((i for i in inc if i["type"] == "buildBetaDetails"), {})
    zeig("Neuester Build", f"{b['attributes'].get('version')} {b['attributes'].get('processingState')} "
         f"intern={bd.get('attributes', {}).get('internalBuildState')} extern={bd.get('attributes', {}).get('externalBuildState')}")
    zeig("Verschlüsselung angegeben", b["attributes"].get("usesNonExemptEncryption"))

    s, rd = call("GET", f"/v1/apps/{aid}/betaAppReviewDetail")
    rda = rd.get("data", {}).get("attributes", {}) if s == 200 else {}
    zeig("Kontakt für Beta-Prüfung", "vorhanden" if rda.get("contactEmail") and rda.get("contactPhone") else "FEHLT")

    locs, _ = get_all(f"/v1/apps/{aid}/betaAppLocalizations")
    for l in locs:
        a = l["attributes"]
        zeig(f"Testinfo {a.get('locale')}", f"Beschreibung={'ja' if a.get('description') else 'FEHLT'} "
             f"Feedback-Mail={'ja' if a.get('feedbackEmail') else 'FEHLT'} Datenschutz={'ja' if a.get('privacyPolicyUrl') else 'FEHLT'}")
    if not locs:
        zeig("Testinfos", "FEHLEN")

    groups, _ = get_all(f"/v1/betaGroups?filter[app]={aid}")
    ext = [g for g in groups if not g["attributes"].get("isInternalGroup")]
    for g in groups:
        a = g["attributes"]
        zeig(f"Gruppe {a.get('name')}", f"intern={a.get('isInternalGroup')} Link={a.get('publicLink') or '-'}")

    subs, _ = get_all(f"/v1/betaAppReviewSubmissions?filter[build]={b['id']}")
    zeig("Beta-Prüfung dieses Builds", subs[0]["attributes"].get("betaReviewState") if subs else "noch nicht eingereicht")

    privacy_ok = False
    try:
        with urllib.request.urlopen(PRIVACY, timeout=20) as r:
            zeig("Datenschutzseite", f"HTTP {r.status}")
            privacy_ok = r.status == 200
    except Exception as e:  # noqa: BLE001
        zeig("Datenschutzseite", f"NICHT ERREICHBAR ({e}), wird nicht eingetragen")

    if MODUS != "einreichen":
        print("\nNur geprüft, nichts geändert.")
        return

    mail = os.environ.get("BETA_KONTAKT_EMAIL", "").strip()
    vor = os.environ.get("BETA_KONTAKT_VORNAME", "").strip()
    nach = os.environ.get("BETA_KONTAKT_NACHNAME", "").strip()
    tel = os.environ.get("BETA_KONTAKT_TELEFON", "").strip()
    rid = rd.get("data", {}).get("id")
    if rda.get("contactEmail") and rda.get("contactPhone"):
        # Kontakt hat der Inhaber selbst in App Store Connect eingetragen: übernehmen, nicht überschreiben.
        mail = mail or rda.get("contactEmail")
        vor, nach, tel = "", "", ""
    elif not (mail and vor and nach and tel):
        sys.exit("Kontaktdaten fehlen (in App Store Connect unter TestFlight > Testinformationen oder als "
                 "Repo-Geheimnisse BETA_KONTAKT_*). Nichts geändert.")

    # 1. Kontakt für die Prüfer (nur wenn noch keiner eingetragen ist)
    s, d = (200, {}) if not tel else call("PATCH", f"/v1/betaAppReviewDetails/{rid}", {"data": {"type": "betaAppReviewDetails", "id": rid, "attributes": {
        "contactEmail": mail, "contactFirstName": vor, "contactLastName": nach, "contactPhone": tel,
        "demoAccountRequired": False,
        "notes": APP["notes"]}}})
    print("Kontakt:", s, "" if s < 300 else err(d))

    # 2. Testinfos je Sprache
    have = {l["attributes"]["locale"]: l["id"] for l in locs}
    for loc, text in BESCHREIBUNG.items():
        attrs = {"description": text, "feedbackEmail": mail}
        if privacy_ok:
            attrs["privacyPolicyUrl"] = PRIVACY
        if loc in have:
            s, d = call("PATCH", f"/v1/betaAppLocalizations/{have[loc]}",
                        {"data": {"type": "betaAppLocalizations", "id": have[loc], "attributes": attrs}})
        else:
            s, d = call("POST", "/v1/betaAppLocalizations", {"data": {"type": "betaAppLocalizations",
                        "attributes": dict(attrs, locale=loc), "relationships": {"app": rel("apps", aid)}}})
        print(f"Testinfo {loc}:", s, "" if s < 300 else err(d))

    # 3. „Was ist neu“ am Build
    blocs, _ = get_all(f"/v1/builds/{b['id']}/betaBuildLocalizations")
    bhave = {l["attributes"]["locale"]: l["id"] for l in blocs}
    for loc, text in NEU.items():
        if loc in bhave:
            s, d = call("PATCH", f"/v1/betaBuildLocalizations/{bhave[loc]}",
                        {"data": {"type": "betaBuildLocalizations", "id": bhave[loc], "attributes": {"whatsNew": text}}})
        else:
            s, d = call("POST", "/v1/betaBuildLocalizations", {"data": {"type": "betaBuildLocalizations",
                        "attributes": {"locale": loc, "whatsNew": text}, "relationships": {"build": rel("builds", b["id"])}}})
        print(f"Was ist neu {loc}:", s, "" if s < 300 else err(d))

    # 4. Externe Gruppe mit öffentlichem Link
    g = next((x for x in ext if x["attributes"].get("name") == GRUPPE), None)
    attrs = {"publicLinkEnabled": True, "publicLinkLimitEnabled": True, "publicLinkLimit": LIMIT, "feedbackEnabled": True}
    if g:
        s, d = call("PATCH", f"/v1/betaGroups/{g['id']}", {"data": {"type": "betaGroups", "id": g["id"], "attributes": attrs}})
    else:
        s, d = call("POST", "/v1/betaGroups", {"data": {"type": "betaGroups", "attributes": dict(attrs, name=GRUPPE),
                    "relationships": {"app": rel("apps", aid)}}})
    print("Gruppe:", s, "" if s < 300 else err(d))
    gid = (g or d.get("data", {})).get("id")

    # 5. Build in die Gruppe
    s, d = call("POST", f"/v1/betaGroups/{gid}/relationships/builds", {"data": [{"type": "builds", "id": b["id"]}]})
    print("Build in Gruppe:", s, "" if s < 300 else err(d))

    # 6. Zur Beta-Prüfung einreichen
    if not subs:
        s, d = call("POST", "/v1/betaAppReviewSubmissions",
                    {"data": {"type": "betaAppReviewSubmissions", "relationships": {"build": rel("builds", b["id"])}}})
        print("Beta-Prüfung eingereicht:", s, "" if s < 300 else err(d))

    s, d = call("GET", f"/v1/betaGroups/{gid}")
    print("\nÖFFENTLICHER LINK:", d.get("data", {}).get("attributes", {}).get("publicLink") or "(erscheint nach der Freigabe)")


if __name__ == "__main__":
    main()
