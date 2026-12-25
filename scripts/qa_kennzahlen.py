#!/usr/bin/env python3
"""Führt die Kennzahlen je App zusammen (docs/SCHLEIFE.md, Abschnitt „Kennzahlen“).

Quellen: docs/qualitaet/ki/<rezept>.json (KI-Testfotos), docs/qualitaet/<App>/rundgang.json (Rundgang-Roboter),
Rundgang-Fotos und Texte aller Apps (Ähnlichkeit zur ähnlichsten Schwester-App).
Ausgabe: docs/qualitaet/<App>/kennzahlen.md, docs/qualitaet/kennzahlen.md (Übersicht), docs/qualitaet/kennzahlen.json
(für die Fortschrittsübersicht). Aufruf: qa_kennzahlen.py <repo-wurzel>
"""
import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

# Schwellen (Startwerte aus docs/SCHLEIFE.md; geeichte Vorschläge stehen in der Spalte „Hinweis“).
LIMITS = [
    # Schlüssel, Name, Prüfung, Schwelle als Text, Hinweis
    ("freigabe_sperrfehler", "Sperrfehler im verdeckten Freigabesatz", lambda v: v == 0, "0",
     "ein einziger sperrt die Einreichung (Messlatte 3.0)"),
    ("freigabe_quote", "Richtige Fälle im Freigabesatz", lambda v: v >= 0.85, "≥ 85 %", "Anzahl siehe Wert"),
    ("erkennungsrate", "Erkennungsrate Testfotos", lambda v: v >= 0.85, "≥ 85 %", ""),
    ("wiederholbarkeit", "Wiederholbarkeit (gleiches Foto 5×)", lambda v: v >= 1.0, "5 von 5 gleich, Streuung ≤ 10 %", ""),
    ("fehlfoto_ablehnung", "Ablehnung von Fehlfotos", lambda v: v >= 0.90, "≥ 90 %", ""),
    ("dauer_mittel_s", "Dauer je Auswertung (Mittel)", lambda v: v < 8, "< 8 s", "gemessen ab CI-Server inkl. Netz"),
    ("dauer_max_s", "Dauer je Auswertung (längste)", lambda v: v <= 15, "≤ 15 s", ""),
    ("kosten_cent_mittel", "Kosten je Auswertung", lambda v: v < 1.0, "< 1 Cent", "aus gezählten Tokens, Preis-Annahme siehe qa_ki_eval.py"),
    ("startzeit_s", "Startzeit im Simulator", lambda v: v < 2.0, "< 2 s",
     "enthält den Start des Test-Roboters (meist 3–6 s); Vorschlag nach erster Messung: < 6 s"),
    ("tipps_bis_hauptbereich", "Tipps vom Start bis Hauptbereich", lambda v: v <= 12, "≤ 12", "Konkurrenz-Wert noch offen; ohne Foto-Schritt"),
    ("zeit_bis_hauptbereich_s", "Zeit vom Öffnen bis Hauptbereich", lambda v: v < 90, "< 90 s", "Roboter tippt schneller als Menschen"),
    ("absturze", "Abstürze im Rundgang", lambda v: v == 0, "0", ""),
    ("kontrast_verstoesse", "Kontrast-Verstöße", lambda v: v == 0, "0 (≥ 4,5 : 1)", "„knapp verfehlt“ nicht mitgezählt"),
    ("abgeschnitten_grosse_schrift", "Abgeschnitten bei größter Schrift", lambda v: v == 0, "0", ""),
    ("ohne_beschriftung", "Knöpfe ohne Vorlese-Beschriftung", lambda v: v == 0, "0", ""),
    ("app_groesse_mb", "App-Größe", lambda v: v < 30, "< 30 MB", "Simulator-Debug-Bau, Trendwert"),
    ("aehnlichkeit_bild", "Bild-Ähnlichkeit zur ähnlichsten Schwester-App", lambda v: v < 0.90, "< 90 % (vorläufig)",
     "Grenzwert nach erster Messung festlegen"),
    ("aehnlichkeit_text", "Gleiche Sätze wie die ähnlichste Schwester-App", lambda v: v < 0.15, "< 15 % (vorläufig)", ""),
]


def dhash(path, size=16):
    from PIL import Image
    with Image.open(path) as im:
        g = im.convert("L").resize((size + 1, size))
        px = list(g.get_flattened_data()) if hasattr(g, "get_flattened_data") else list(g.getdata())
    return [px[r * (size + 1) + c] > px[r * (size + 1) + c + 1] for r in range(size) for c in range(size)]


def similarity(a, b):
    return 1 - sum(x != y for x, y in zip(a, b)) / len(a)


def sentences(app_dir):
    out = set()
    for f in app_dir.glob("Resources/de.lproj/*.strings"):
        for m in re.finditer(r'^"[^"]+"\s*=\s*"(.+)";\s*$', f.read_text(encoding="utf-8", errors="ignore"), re.M):
            text = m.group(1).strip()
            if len(text) > 25:
                out.add(text.lower())
    return out


def pct(v):
    return f"{v * 100:.0f} %"


def fmt(key, v):
    if v is None:
        return "noch nicht gemessen"
    if isinstance(v, dict):
        extra = "".join(f", {label} {v[k] * 100:.0f} %" for k, label in
                        (("preis_streuung", "Preis"), ("kcal_streuung", "kcal"), ("eiweiss_streuung", "Eiweiß"))
                        if v.get(k) is not None)
        return f"{v.get('same')} von {v.get('of')} gleich, Streuung {v.get('max_spread', 0) * 100:.0f} %{extra}"
    if key in ("erkennungsrate", "freigabe_quote", "fehlfoto_ablehnung", "aehnlichkeit_bild", "aehnlichkeit_text"):
        return pct(v)
    if key.endswith("_s"):
        return f"{v:.1f} s"
    if key == "kosten_cent_mittel":
        return f"{v:.2f} Cent"
    if key == "app_groesse_mb":
        return f"{v:.1f} MB"
    return f"{v:g}"


def main():
    repo = Path(sys.argv[1])
    q = repo / "docs" / "qualitaet"
    apps = sorted(p.parent.name for p in repo.glob("Apps/*/project.yml"))
    ki = {}
    frei = {}
    for f in (q / "ki").glob("*.json"):
        d = json.loads(f.read_text())
        (frei if f.stem.endswith(".freigabe") else ki)[d.get("app") or f.stem] = d

    hashes = {}
    for app in apps:
        imgs = [q / app / n for n in ("erkunden-01.jpg", "fragebogen-01.jpg") if (q / app / n).exists()]
        # Ergänzend die CI-Bildschirmfotos aller Apps (Startbildschirm und Fragebogen), damit jede App verglichen wird.
        imgs += [p for n in ("3-start", "1-fragebogen") for p in (repo / "docs" / "screenshots").glob(f"{app}-{n}.jpg")]
        if imgs:
            hashes[app] = [dhash(p) for p in imgs]
    texts = {app: sentences(repo / "Apps" / app) for app in apps}

    overview = {}
    now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    for app in apps:
        values = {}
        rg = q / app / "rundgang.json"
        if rg.exists():
            values.update(json.loads(rg.read_text()))
        if app in ki:
            d = ki[app]
            for k in ("erkennungsrate", "fehlfoto_ablehnung", "dauer_mittel_s", "dauer_max_s", "kosten_cent_mittel"):
                values[k] = d.get(k)
            if d.get("positiv_ok") is not None:
                values["erkennungsrate_text"] = f"{d['positiv_ok']} von {d['faelle_positiv']}"
                values["fehlfoto_ablehnung_text"] = f"{d['negativ_ok']} von {d['faelle_negativ']}"
            rep = d.get("wiederholbarkeit")
            values["wiederholbarkeit"] = rep
        if app in frei:
            d = frei[app]
            values["freigabe_sperrfehler"] = d.get("sperrfehler")
            if d.get("faelle"):
                values["freigabe_quote"] = round(d["faelle_ok"] / d["faelle"], 3)
                values["freigabe_quote_text"] = f"{d['faelle_ok']} von {d['faelle']}"
        if app in hashes:
            best, partner = 0.0, None
            for other, hs in hashes.items():
                if other == app:
                    continue
                s = max(similarity(a, b) for a in hashes[app] for b in hs)
                if s > best:
                    best, partner = s, other
            if partner:
                values["aehnlichkeit_bild"] = round(best, 3)
                values["aehnlichkeit_bild_mit"] = partner
        if texts.get(app):
            best, partner = 0.0, None
            for other, t in texts.items():
                if other == app or not t:
                    continue
                share = len(texts[app] & t) / len(texts[app])
                if share > best:
                    best, partner = share, other
            values["aehnlichkeit_text"] = round(best, 3)
            values["aehnlichkeit_text_mit"] = partner

        rows = ["| Kennzahl | Wert | Schwelle | Stand | Hinweis |", "| --- | --- | --- | --- | --- |"]
        misses, measured = [], 0
        for key, name, ok, limit, hint in LIMITS:
            v = values.get(key)
            if key == "wiederholbarkeit" and isinstance(v, dict):
                check_v = 1.0 if (v.get("same") == v.get("of") and v.get("max_spread", 0) <= 0.10) else 0.0
            else:
                check_v = v
            if check_v is None:
                status = "offen"
            else:
                measured += 1
                status = "erfüllt" if ok(check_v) else "Befund"
                if status == "Befund":
                    misses.append(name)
            extra = ""
            if key.startswith("aehnlichkeit") and values.get(key + "_mit"):
                extra = f" (mit {values[key + '_mit']})"
            if values.get(key + "_text"):
                extra = f" ({values[key + '_text']})"
            rows.append(f"| {name} | {fmt(key, v)}{extra} | {limit} | {status} | {hint} |")
        md = [f"# Kennzahlen {app}", "", f"Stand: {now}. {measured} von {len(LIMITS)} gemessen, {len(misses)} unter der Schwelle.",
              "Quellen: Rundgang-Roboter (`qualitaet.yml`), KI-Testfotos (`ki-testfotos.yml`), Bildvergleich der Rundgang-Fotos.", "",
              *rows, ""]
        (q / app).mkdir(parents=True, exist_ok=True)
        (q / app / "kennzahlen.md").write_text("\n".join(md), encoding="utf-8")
        overview[app] = {"gemessen": measured, "gesamt": len(LIMITS), "befunde": misses,
                         "werte": {k: values.get(k) for k, *_ in LIMITS}}

    (q / "kennzahlen.json").write_text(json.dumps({"stand": now, "apps": overview}, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    lines = ["# Kennzahlen aller Apps", "", f"Stand: {now}. Details je App in `<App>/kennzahlen.md`.", "",
             "| App | gemessen | unter Schwelle |", "| --- | --- | --- |"]
    for app, o in overview.items():
        lines.append(f"| [{app}]({app}/kennzahlen.md) | {o['gemessen']} von {o['gesamt']} | {', '.join(o['befunde']) or '–'} |")
    (q / "kennzahlen.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
