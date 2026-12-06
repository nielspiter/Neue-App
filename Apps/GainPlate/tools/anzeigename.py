#!/usr/bin/env python3
"""Tauscht den sichtbaren App-Namen „GainPlate“ an allen Anzeige-Stellen gegen einen neuen Namen.

Aufruf (aus dem Repo-Wurzelordner):  python3 Apps/GainPlate/tools/anzeigename.py "NeuerName"
Der bisherige Name wird aus CFBundleDisplayName in project.yml gelesen, also klappt das auch mehrfach hintereinander.

Geändert werden nur Anzeige-Texte: Localizable.strings (App, Widget, Uhr), InfoPlist.strings und
CFBundleDisplayName in project.yml, dazu sichtbare Swift-Texte (Label("…"), navigationTitle("…"), Ersatzname in
AppName). NICHT geändert: Ordner, Ziel- und Schema-Namen, Bundle-IDs,
Abo-Kennungen (gainplate.premium.*), UserDefaults-Schlüssel (gain.*), Proxy-Rezept-ID „gainplate“.
"""
import pathlib
import re
import sys

def current_name(root: pathlib.Path) -> str:
    m = re.search(r"CFBundleDisplayName:\s*\"?([^\"\n]+?)\"?\s*$", (root / "project.yml").read_text(encoding="utf-8"), re.M)
    if not m:
        sys.exit("CFBundleDisplayName in project.yml nicht gefunden.")
    return m.group(1).strip()


def main() -> None:
    if len(sys.argv) != 2 or not sys.argv[1].strip():
        sys.exit("Bitte genau einen neuen Namen angeben.")
    new = sys.argv[1].strip()
    root = pathlib.Path(__file__).resolve().parent.parent
    OLD = current_name(root)
    if OLD == new:
        sys.exit(f"Der Name ist schon {new}.")
    changed = 0
    for path in root.rglob("*.strings"):
        text = path.read_text(encoding="utf-8")
        # Nur die Werte rechts vom Gleichheitszeichen, nie die Schlüssel.
        out = re.sub(r'(=\s*")((?:[^"\\]|\\.)*)(")',
                     lambda m: m.group(1) + m.group(2).replace(OLD, new) + m.group(3), text)
        if out != text:
            path.write_text(out, encoding="utf-8")
            changed += 1
    yml = root / "project.yml"
    text = yml.read_text(encoding="utf-8")
    out = re.sub(r"(CFBundleDisplayName:\s*\"?)" + re.escape(OLD) + r"\b", lambda m: m.group(1) + new, text)
    # Erklärtexte für Kamera und Health in project.yml (UsageDescription) und die Dateiart der Sicherung.
    out = re.sub(r'((?:UsageDescription|UTTypeDescription):\s*"?)' + re.escape(OLD), lambda m: m.group(1) + new, out)
    if out != text:
        yml.write_text(out, encoding="utf-8")
        changed += 1
    swift_patterns = [r'(Label\(")' + re.escape(OLD) + r'(")', r'(navigationTitle\(")' + re.escape(OLD) + r'(")',
                      r'(as\? String\) \?\? ")' + re.escape(OLD) + r'(")']
    for path in root.rglob("*.swift"):
        if "Tests" in path.parts:
            continue
        text = path.read_text(encoding="utf-8")
        out = text
        for pat in swift_patterns:
            out = re.sub(pat, lambda m: m.group(1) + new + m.group(2), out)
        if out != text:
            path.write_text(out, encoding="utf-8")
            changed += 1
    print(f"{changed} Dateien geändert. Danach: python3 scripts/check_strings.py und Store-Texte in "
          f"/mnt/project-files/gainplate/store/ anpassen.")


if __name__ == "__main__":
    main()
