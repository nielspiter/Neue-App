#!/usr/bin/env python3
"""Prüft die Klagen-Liste vor der Veröffentlichung. Aufruf: python3 tools/pruefe_verfahren.py

Die Liste liegt zweimal im Repo: in der App (Resources/verfahren.json) und an der festen Adresse der Hilfeseiten
(docs/restitu/verfahren.json). Beide müssen gleich sein; `updated` muss bei jeder Änderung steigen."""
import datetime, json, pathlib, sys

APP = pathlib.Path(__file__).resolve().parent.parent
a, b = APP / "Resources/verfahren.json", APP.parent.parent / "docs/restitu/verfahren.json"
errors = []
if a.read_bytes() != b.read_bytes():
    errors.append("App und docs/restitu haben verschiedene Fassungen")
data = json.loads(a.read_text(encoding="utf-8"))
updated = datetime.date.fromisoformat(data["updated"])
langs = {"en", "fr", "es", "it", "pt", "nl", "pl"}
seen = set()
for p in data["proceedings"]:
    i = p["id"]
    def bad(text): errors.append(f"{i}: {text}")
    if i in seen: bad("doppelt")
    seen.add(i)
    if not p["source"].startswith("https://"): bad("Quelle fehlt")
    if p["source"].rstrip("/").endswith("/sammelklagen"): bad("Quelle ist nur die Übersicht, nicht die Seite dieser Klage")
    if not p.get("register", "").startswith("https://www.bundesjustizamt.de/"): bad("Registerlink fehlt")
    if p["registration"] not in {"open", "soon", "closed", "unknown"}: bad("Stand der Anmeldung")
    if p["procedure"] not in {"abhilfe", "muster", "both", "unknown"}: bad("Klageart")
    if p["procedure"] == "muster" and p["remedy"]: bad("Musterfeststellung verspricht keinen Ausgleich (remedy)")
    if p["verified"] and not (p.get("caseNumber") and p.get("court")): bad("geprüft ohne Aktenzeichen oder Gericht")
    if datetime.date.fromisoformat(p["asOf"]) > updated: bad("asOf ist neuer als updated")
    for key in ("openSince", "registrationUntil", "nextDate"):
        if key in p: datetime.date.fromisoformat(p[key])
    if set(p["i18n"]) != langs or any(not t.get("title") or not t.get("affected") for t in p["i18n"].values()): bad("Übersetzung fehlt")
    if len({p["title"]} | {t["title"] for t in p["i18n"].values()}) < 2: bad("Titel nicht übersetzt")
print("\n".join(errors) or f"Liste OK ({len(seen)} Klagen, Stand {updated})")
sys.exit(bool(errors))
