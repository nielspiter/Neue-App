#!/usr/bin/env python3
"""Prüft Apps/Autolupe/STORE.md: Längen je Sprache und Stichwort-Regeln.

Aufruf:  python3 Apps/Autolupe/store/pruefen.py           (nur prüfen, Ausgang 1 bei Fehler)
         python3 Apps/Autolupe/store/pruefen.py --zaehlen  (Zeichenzahlen in Klammern neu eintragen, dann prüfen)

Aufbau je Sprache (Abschnitt „## <Sprache>“), Felder in dieser Reihenfolge:
  **Name (n):** …  **Untertitel (n):** …  **Werbetext (n):** …  **Stichwörter (n):** …
  **Beschreibung (n):**  (Text bis zur nächsten Feldzeile)  **Neu in dieser Version (n):** …
Die Feldnamen dürfen übersetzt sein; gezählt wird nach Position.
"""
import re
import sys
from pathlib import Path

STORE = Path(__file__).resolve().parent.parent / "STORE.md"
SPRACHEN = ["Deutsch", "English", "Français", "Español", "Italiano", "Português", "Nederlands", "Polski"]
FELDER = ["name", "untertitel", "werbetext", "stichwoerter", "beschreibung", "neu"]
GRENZEN = {  # (min, max) in Zeichen
    "name": (2, 30),
    "untertitel": (1, 30),
    "werbetext": (1, 170),
    "stichwoerter": (1, 100),
    "beschreibung": (1500, 2500),
    "neu": (1, 4000),
}
VERBOTEN = [r"\bunbegrenzt", r"\bunlimited", r"\billimit", r"\bilimitad", r"\billimitat", r"\bonbeperkt", r"\bnieograniczon",
            r"€", r"\bgarantiert\b", r"\bguaranteed\b"]
FELDZEILE = re.compile(r"^\*\*(?P<label>[^*(]+?) \((?P<n>\d+)\)\s?:\*\*\s?(?P<wert>.*)$")


def woerter(text: str) -> set[str]:
    return {w for w in re.split(r"[^\w-]+", text.lower().replace("'", " ").replace("’", " ")) if w}


def abschnitte(zeilen: list[str]) -> dict[str, tuple[int, int]]:
    starts = [(i, z[3:].strip()) for i, z in enumerate(zeilen) if z.startswith("## ")]
    out = {}
    for k, (i, titel) in enumerate(starts):
        ende = starts[k + 1][0] if k + 1 < len(starts) else len(zeilen)
        out[titel] = (i + 1, ende)
    return out


def felder(zeilen: list[str], von: int, bis: int) -> list[dict]:
    """Liefert die Felder eines Sprach-Abschnitts mit Zeilennummer, Zahl und Text."""
    gefunden = []
    for i in range(von, bis):
        m = FELDZEILE.match(zeilen[i])
        if m:
            gefunden.append({"zeile": i, "n": int(m["n"]), "label": m["label"], "wert": m["wert"].strip()})
    # Beschreibung: Feld ohne Wert in der Zeile, Text bis zum nächsten Feld.
    for k, f in enumerate(gefunden):
        if not f["wert"]:
            ende = gefunden[k + 1]["zeile"] if k + 1 < len(gefunden) else bis
            f["wert"] = "\n".join(zeilen[f["zeile"] + 1:ende]).strip()
    return gefunden


def main() -> int:
    zaehlen = "--zaehlen" in sys.argv
    zeilen = STORE.read_text(encoding="utf-8").split("\n")
    teile = abschnitte(zeilen)
    fehler: list[str] = []

    for sprache in SPRACHEN:
        if sprache not in teile:
            fehler.append(f"{sprache}: Abschnitt fehlt")
            continue
        fs = felder(zeilen, *teile[sprache])
        if len(fs) != len(FELDER):
            fehler.append(f"{sprache}: {len(fs)} Felder gefunden, erwartet {len(FELDER)}")
            continue
        werte = {}
        for schluessel, f in zip(FELDER, fs):
            laenge = len(f["wert"])
            werte[schluessel] = f["wert"]
            if zaehlen and f["n"] != laenge:
                zeilen[f["zeile"]] = re.sub(r"\(\d+\)", f"({laenge})", zeilen[f["zeile"]], count=1)
                f["n"] = laenge
            lo, hi = GRENZEN[schluessel]
            if not lo <= laenge <= hi:
                fehler.append(f"{sprache} / {f['label']}: {laenge} Zeichen, erlaubt {lo}–{hi}")
            if f["n"] != laenge:
                fehler.append(f"{sprache} / {f['label']}: Klammer sagt {f['n']}, gezählt {laenge}")
            for muster in VERBOTEN:
                if re.search(muster, f["wert"], re.IGNORECASE):
                    fehler.append(f"{sprache} / {f['label']}: verbotenes Wort/Zeichen ({muster})")

        if not werte["name"].startswith("Rondaro"):
            fehler.append(f"{sprache}: Name beginnt nicht mit „Rondaro“")
        kw = werte["stichwoerter"]
        if re.search(r",\s|\s,", kw) or kw.startswith(",") or kw.endswith(","):
            fehler.append(f"{sprache}: Stichwörter mit Leerzeichen an Kommas oder leerem Eintrag")
        eintraege = kw.split(",")
        if len(set(eintraege)) != len(eintraege):
            fehler.append(f"{sprache}: doppelte Stichwörter")
        doppelt = woerter(kw) & woerter(werte["name"] + " " + werte["untertitel"])
        if doppelt:
            fehler.append(f"{sprache}: Stichwörter wiederholen Name/Untertitel: {sorted(doppelt)}")
        if "rondaro" in woerter(kw):
            fehler.append(f"{sprache}: App-Name in den Stichwörtern")

        print(f"{sprache:11} Name {len(werte['name']):2} · Untertitel {len(werte['untertitel']):2} · "
              f"Werbetext {len(werte['werbetext']):3} · Stichwörter {len(werte['stichwoerter']):3} · "
              f"Beschreibung {len(werte['beschreibung']):4} · Neu {len(werte['neu']):3}")

    if zaehlen:
        STORE.write_text("\n".join(zeilen), encoding="utf-8")
        print("Zeichenzahlen eingetragen.")

    if fehler:
        print("\nFEHLER:")
        for f in fehler:
            print(" -", f)
        return 1
    print("\nAlles in Ordnung.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
