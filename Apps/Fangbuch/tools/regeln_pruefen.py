#!/usr/bin/env python3
"""Prüft die Schonzeit-/Schonmaß-Tabellen in Apps/Fangbuch/Sources/Rules.swift gegen die
gespeicherten amtlichen Auszüge in docs/fangbuch/quellen/<kürzel>.txt.

Aufruf:  python3 -I Apps/Fangbuch/tools/regeln_pruefen.py [by bw he ni nw]
Ausgabe: je Region OK / HINWEIS / ABWEICHUNG / NICHT GEFUNDEN mit Fundstelle (Zeile im Auszug).
Exit-Code 1, wenn mindestens eine ABWEICHUNG, NICHT GEFUNDEN oder NICHT ZUGEORDNET vorliegt.

Nur Standardbibliothek. Zerlegt Rules.swift mit regulären Ausdrücken (Tabellenform wie dort üblich).
Regeln der Prüfung (streng):
  * Schonmaß: der App-Wert muss in der Auszugszeile als Zahl stehen. Hat die App keinen Wert, darf die Zeile
    (außer bei ganzjährig geschonten Arten) keine Maßzahl enthalten.
  * Schonzeit: jede App-Schonzeit (Tag.Monat von/bis) muss in EINER Zeile als Paar vorkommen; jede im Text
    genannte Schonzeit muss auch in der App stehen (sonst Abweichung). Schreibweisen: 1.10. / 01.10. / 1. Oktober.
  * Ganzjährig: Zeile muss „ganzjährig“ oder „Fangverbot“ enthalten.
  * Ohne Schonbestimmung (free / seasons leer): keine Datumsangabe in der Zeile; ganzjährig darf nicht dastehen.
Nicht prüfbar (siehe Abschnitt am Ende der Ausgabe): Gebietszuordnung (area.*), Art-Zuordnung durch Menschen, Vollständigkeit.
"""
import json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
import os
RULES = Path(os.environ.get("RULES_SWIFT") or ROOT / "Apps/Fangbuch/Sources/Rules.swift")
QUELLEN = ROOT / "docs/fangbuch/quellen"
MONATE = {"januar": 1, "februar": 2, "märz": 3, "maerz": 3, "april": 4, "mai": 5, "juni": 6, "juli": 7,
          "august": 8, "september": 9, "oktober": 10, "november": 11, "dezember": 12}
NAMED = re.compile(r"(?<!\d)(\d{1,2})\.\s*(" + "|".join(MONATE) + r")\b", re.I)
NUMERIC = re.compile(r"(?<![\d.])(\d{1,2})\.(\d{1,2})\.?(?!\d)")
REGION_KEY = {"by": "by", "bw": "bw", "he": "he", "ni": "ni", "nw": "nw"}


# ---------- Rules.swift zerlegen ----------
def matching_paren(s, start):
    depth = 0
    for i in range(start, len(s)):
        if s[i] == "(":
            depth += 1
        elif s[i] == ")":
            depth -= 1
            if depth == 0:
                return i
    raise ValueError("Klammer nicht geschlossen")


def parse_rule_args(args):
    def num(name):
        m = re.search(name + r":\s*(nil|\d+(?:\.\d+)?)", args)
        return None if (not m or m.group(1) == "nil") else float(m.group(1))
    seasons = []
    sm = re.search(r"seasons:\s*\[(.*)\]", args, re.S)
    body = sm.group(1) if sm else ""
    # maxSizeCm steht hinter der Klammer von seasons, daher nur den Teil bis zur passenden ] nehmen
    depth, end = 0, None
    for i, ch in enumerate(args[sm.start(1) - 1:] if sm else ""):
        if ch == "[": depth += 1
        elif ch == "]":
            depth -= 1
            if depth == 0:
                end = i
                break
    if sm and end is not None:
        body = args[sm.start(1): sm.start(1) - 1 + end]
    for m in re.finditer(r"\.range\(MonthDay\((\d+),\s*(\d+)\),\s*MonthDay\((\d+),\s*(\d+)\)(?:,\s*area:\s*\"([^\"]*)\")?\)", body):
        seasons.append({"from": (int(m[1]), int(m[2])), "to": (int(m[3]), int(m[4])), "area": m[5], "allYear": False})
    for m in re.finditer(r"\.allYear\((?:area:\s*\"([^\"]*)\")?\)", body):
        seasons.append({"from": None, "to": None, "area": m[1], "allYear": True})
    msa = re.search(r"minSizeArea:\s*\"([^\"]*)\"", args)
    return {"min": num("minSizeCm"), "minArea": msa.group(1) if msa else None, "max": num("maxSizeCm"), "seasons": seasons,
            "_ranges_in_text": len(re.findall(r"\.range\(", args)), "_allyear_in_text": len(re.findall(r"\.allYear\(", args))}


def parse_rules_swift(text):
    regions = {}
    for m in re.finditer(r"static let (\w+) = RegionTable\(", text):
        end = matching_paren(text, m.end() - 1)
        block = text[m.end():end]
        reg = re.search(r"region:\s*\.(\w+)", block).group(1)
        rs = block.index("rules: [")
        rules_txt = block[rs + len("rules: ["):]
        rules_txt = rules_txt[:rules_txt.rindex("],\n        unlistedIsFree")] if "unlistedIsFree" in rules_txt else rules_txt
        rules_txt = re.sub(r"//[^\n]*", "", rules_txt)
        entries = {}
        pos = 0
        for e in re.finditer(r"\.(\w+):\s*(\.free|FishRule\()", rules_txt):
            if e.start() < pos:
                continue
            if e.group(2) == ".free":
                entries[e.group(1)] = {"min": None, "minArea": None, "max": None, "seasons": [], "free": True}
                pos = e.end()
            else:
                close = matching_paren(rules_txt, e.end() - 1)
                r = parse_rule_args(rules_txt[e.end():close])
                if r["_ranges_in_text"] + r["_allyear_in_text"] != len(r["seasons"]):
                    raise SystemExit(f"FEHLER: Schonzeiten von {e.group(1)} in {reg} nicht vollständig zerlegt")
                r["free"] = False
                entries[e.group(1)] = r
                pos = close
        free_flag = re.search(r"unlistedIsFree:\s*(true|false)", block).group(1) == "true"
        src = re.search(r"sourceURL:\s*URL\(string:\s*\"([^\"]+)\"", block).group(1)
        ver = re.search(r"version:\s*\"([^\"]+)\"", block).group(1)
        regions[reg] = {"rules": entries, "unlistedIsFree": free_flag, "sourceURL": src, "version": ver}
    return regions


# ---------- Auszug zerlegen ----------
def dates_in(s):
    found = []
    for m in NAMED.finditer(s):
        found.append((m.start(), int(m[1]), MONATE[m[2].lower()]))
    named_spans = [(m.start(), m.end()) for m in NAMED.finditer(s)]
    for m in NUMERIC.finditer(s):
        if any(a <= m.start() < b for a, b in named_spans):
            continue
        d, mo = int(m[1]), int(m[2])
        if 1 <= d <= 31 and 1 <= mo <= 12:
            found.append((m.start(), d, mo))
    found.sort()
    return [(d, mo) for _, d, mo in found]


def sizes_in(cells_text):
    t = NAMED.sub(" ", cells_text)
    t = NUMERIC.sub(" ", t)
    t = re.sub(r"§\s*\d+\w*", " ", t)
    t = re.sub(r"Abs\.\s*\d+", " ", t)
    t = re.sub(r"\d+\s*m\s*ü", " ", t)
    return {int(x) for x in re.findall(r"(?<![\d.])(\d{1,3})(?![\d.])", t) if 10 <= int(x) <= 200}


def load_extract(path):
    rows = []
    for no, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        cells = [c.strip() for c in line.split("|")]
        rows.append({"no": no, "raw": line, "cells": cells, "name": cells[0], "rest": " | ".join(cells[1:])})
    return rows


def term_rx(term, prefix):
    return re.compile((prefix or "") + r"\b" + re.escape(term), re.I)


def find_rows(rows, terms, cfg, species):
    prefix = cfg.get("ignoriere_praefix")
    wort = species in cfg.get("wortsuche", [])
    out = []
    for r in rows:
        hay = r["raw"] if wort else r["name"]
        if any(re.search(r"(?:^|[/,]\s*|\bund\s+)" + (prefix or "") + re.escape(t), hay, re.I) for t in terms) if not wort else \
                any(re.search(r"\b" + re.escape(t), hay, re.I) for t in terms):
            out.append(r)
    return out


def fmt(md):
    return f"{md[0]}.{md[1]}."


# ---------- Prüfung ----------
def check_species(sp, rule, rows):
    """Gibt (status, [meldungen]) zurück; status in OK, HINWEIS, ABWEICHUNG."""
    msgs, status = [], "OK"
    where = ", ".join(f"Z.{r['no']}" for r in rows)
    text_all = " ; ".join(r["rest"] for r in rows)
    all_year_text = bool(re.search(r"ganzjährig|Fangverbot(?!\W*(nein))", text_all, re.I)) and not re.search(r"Fangverbot\W*Nein", text_all, re.I) \
        or any(re.search(r"ganzjährig|\bJa\b", " ".join(r["cells"][1:]), re.I) for r in rows)
    row_dates = [dates_in(r["rest"]) for r in rows]
    row_sizes = [sizes_in(r["rest"]) for r in rows]
    found_sizes = set().union(*row_sizes)
    year_rule = any(s["allYear"] and s["area"] is None for s in rule["seasons"]) or any(s["allYear"] for s in rule["seasons"])

    def bad(m):
        nonlocal status
        status = "ABWEICHUNG"
        msgs.append(m)

    def note(m):
        nonlocal status
        if status == "OK":
            status = "HINWEIS"
        msgs.append("Hinweis: " + m)

    if year_rule:
        if not all_year_text:
            bad(f"App: ganzjährig geschont; Auszug ({where}) nennt kein „ganzjährig/Fangverbot“")
        if found_sizes:
            note(f"neben dem ganzjährigen Verbot nennt der Text auch Maße {sorted(found_sizes)} cm / Daten (Ausnahmen, z. B. Besatzgewässer); App behandelt es als ganzjährig geschont")
        if any(row_dates):
            note("Text nennt zusätzlich Schonzeiten " + ", ".join(f"{fmt(d[0])}–{fmt(d[1])}" for d in row_dates if len(d) >= 2))
        return status, msgs, where
    if all_year_text and not rule["free"]:
        bad(f"Text ({where}) sagt ganzjährig geschont, App hat Schonzeit/Maß")
    # Maße
    if rule["min"] is not None:
        lo = int(rule["min"])
        if lo not in found_sizes:
            bad(f"Schonmaß App {lo} cm, Text nennt {sorted(found_sizes) or 'kein Maß'} ({where})")
        elif found_sizes - {lo} - ({int(rule['max'])} if rule["max"] else set()):
            extra = sorted(found_sizes - {lo} - ({int(rule['max'])} if rule["max"] else set()))
            note(f"Text nennt zusätzlich Maße {extra} cm (Gebiets-/Sonderfälle; App nimmt {lo} cm, Gebiet: {rule['minArea'] or '-'})")
    else:
        if found_sizes:
            bad(f"App ohne Schonmaß, Text nennt {sorted(found_sizes)} cm ({where})")
    if rule["max"] is not None:
        hi = int(rule["max"])
        if hi not in found_sizes:
            bad(f"Obergrenze App {hi} cm, Text nennt {sorted(found_sizes)} ({where})")
    # Schonzeiten
    app_pairs = [(s["from"], s["to"]) for s in rule["seasons"] if not s["allYear"]]
    text_pairs = []
    for r, d in zip(rows, row_dates):
        if len(d) >= 2:
            text_pairs.append((d[0], d[1], r["no"]))
    for fr, to in app_pairs:
        if not any(a == fr and b == to for a, b, _ in text_pairs):
            bad(f"Schonzeit App {fmt(fr)}–{fmt(to)} steht im Text nirgends als Paar ({where}); Text: " +
                (", ".join(f'{fmt(a)}–{fmt(b)} (Z.{n})' for a, b, n in text_pairs) or "keine Schonzeit"))
    for a, b, n in text_pairs:
        if (a, b) not in app_pairs:
            bad(f"Text nennt Schonzeit {fmt(a)}–{fmt(b)} (Z.{n}), die in der App fehlt")
    for r, d in zip(rows, row_dates):
        if len(d) == 1:
            bad(f"Z.{r['no']}: nur ein Datum gefunden ({fmt(d[0])}), Zeile von Hand lesen")
        if len(d) > 2:
            note(f"Z.{r['no']}: mehr als zwei Daten in der Zeile {[fmt(x) for x in d]}")
    return status, msgs, where


def main(argv):
    regions = parse_rules_swift(RULES.read_text(encoding="utf-8"))
    zuo = json.loads((QUELLEN / "zuordnung.json").read_text(encoding="utf-8"))
    wanted = argv or ["by", "bw", "he", "ni", "nw"]
    total_bad = 0
    summary = []
    for key in wanted:
        if key not in regions or key not in zuo:
            print(f"Region {key}: nicht in Rules.swift oder zuordnung.json")
            total_bad += 1
            continue
        reg, cfg = regions[key], zuo[key]
        rows = load_extract(QUELLEN / cfg["file"])
        print(f"\n=== Region {key.upper()} | Auszug: docs/fangbuch/quellen/{cfg['file']} | App-Quelle: {reg['sourceURL']} | App-Fassung: {reg['version']} ===")
        counts = {"OK": 0, "HINWEIS": 0, "ABWEICHUNG": 0, "NICHT GEFUNDEN": 0, "NICHT ZUGEORDNET": 0}
        for sp, rule in reg["rules"].items():
            terms = cfg["species"].get(sp)
            if not terms:
                print(f"  NICHT ZUGEORDNET  {sp}: kein Suchbegriff in zuordnung.json")
                counts["NICHT ZUGEORDNET"] += 1
                continue
            found = find_rows(rows, terms, cfg, sp)
            if not found:
                print(f"  NICHT GEFUNDEN    {sp}: Suchbegriff {terms} steht im Auszug nicht")
                counts["NICHT GEFUNDEN"] += 1
                continue
            status, msgs, where = check_species(sp, rule, found)
            label = {"OK": "OK              ", "HINWEIS": "OK (mit Hinweis)", "ABWEICHUNG": "ABWEICHUNG     "}[status]
            counts[status] += 1
            print(f"  {label} {sp} ({'/'.join(terms)}; {where})")
            for m in msgs:
                print(f"      - {m}")
        # Arten im Auszug, die in der App fehlen, werden nicht gemeldet (nur für App-Arten prüfbar)
        print(f"  Summe {key.upper()}: " + ", ".join(f"{v} {k}" for k, v in counts.items()))
        bad = counts["ABWEICHUNG"] + counts["NICHT GEFUNDEN"] + counts["NICHT ZUGEORDNET"]
        total_bad += bad
        summary.append((key, counts))
    print("\nNicht automatisch prüfbar: Gebietsangaben (area.*-Texte und ob Gebiet/Schlüssel stimmen), ob die Zuordnung Art->Suchbegriff fachlich "
          "stimmt (z. B. Renke/Felchen/Rheinfelchen), Arten, die der Text nennt und die App nicht kennt, Messvorschrift, "
          "Schonzeiten nur für Teilgewässer, die das Werkzeug als Hinweis zeigt, sowie ob der Auszug selbst zeichengenau der amtlichen Seite entspricht.")
    return 1 if total_bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
