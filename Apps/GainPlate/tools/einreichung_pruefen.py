#!/usr/bin/env python3
"""GP-0371 (P19): Sperre vor dem Einreichen bei Apple. Ende 1, solange etwas offen ist, das Apple nicht sehen darf.

Aufruf (vor jeder Einreichung): python3 Apps/GainPlate/tools/einreichung_pruefen.py
Prüft: Testmodus aus (Sources/TestFeatures.swift), Riegel in STORE.md auf „ja“, keine Platzhalter auf der Datenschutzseite.
Testversionen (TestFlight) sind davon nicht betroffen: Das Skript läuft nicht in den gemeinsamen Abläufen.
"""
import pathlib
import re
import sys

APP = pathlib.Path(__file__).resolve().parent.parent
REPO = APP.parent.parent


def befunde(schalter: str, store: str, datenschutz: str) -> list[str]:
    offen = []
    wert = re.search(r"static let inThisBuild: Bool = (true|false)", schalter)
    if wert is None:
        offen.append("Testmodus-Schalter in Sources/TestFeatures.swift nicht gefunden.")
    elif wert.group(1) == "true":
        offen.append("Testmodus ist an (Sources/TestFeatures.swift: inThisBuild = true).")
    if not re.search(r"^- Einreichung freigegeben: ja\s*$", store, re.M):
        offen.append("STORE.md: „Einreichung freigegeben“ steht nicht auf ja (braucht das Ja des Inhabers).")
    if 'class="todo"' in datenschutz:
        offen.append("Datenschutzseite: Name, Anschrift und E-Mail fehlen noch.")
    return offen


def main() -> int:
    offen = befunde((APP / "Sources/TestFeatures.swift").read_text("utf-8"), (APP / "STORE.md").read_text("utf-8"),
                    (REPO / "docs/gainplate/privacy.html").read_text("utf-8"))
    for zeile in offen:
        print("GESPERRT:", zeile)
    if not offen:
        print("Kein Sperrpunkt gefunden.")
    return 1 if offen else 0


if __name__ == "__main__":
    sys.exit(main())
