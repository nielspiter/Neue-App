#!/usr/bin/env python3
"""Prüft, was kein App-Test sieht: Datenschutzseite, Store-Texte und Foto-Liste (Funde der Vorprüfung F2, F9, F12)."""
import pathlib
import re
import sys

APP = pathlib.Path(__file__).resolve().parents[1]
errors = []


def need(ok, text):
    if not ok:
        errors.append(text)


page = (APP.parents[1] / "docs/bauchgefuehl/privacy.html").read_text(encoding="utf-8")
german, _, english = page.partition('<h1 lang="en">')
for word in ["Schlüsselbund", "80 Ergebnisse", "14 Tage", "auch nach dem Löschen der App", "kostenlose Prüfungen", "das Land", "Sprache der App"]:
    need(word in german, f"Datenschutz (deutsch): „{word}“ fehlt")
for word in ["keychain", "80 results", "14 days", "even after you delete", "country", "app language"]:
    need(word in english, f"Datenschutz (englisch): „{word}“ fehlt")

for path in sorted((APP / "store").glob("*.md")):
    need(not re.search(r"\d+[.,]\d{2}\s*€|€\s*\d", path.read_text(encoding="utf-8")), f"store/{path.name}: fester Preis")

shots = (APP / "screenshots.txt").read_text(encoding="utf-8")
for args in ["-shotWeek 36 -shotDay 3 -shotTool contractions", "-bauch.phase loss -shotClosedSettings YES", "-bauch.phase cleared"]:
    need(args in shots, f"screenshots.txt: {args} fehlt")

print("\n".join(errors) or "Seiten, Store-Texte und Foto-Liste in Ordnung")
sys.exit(1 if errors else 0)
