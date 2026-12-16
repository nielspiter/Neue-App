#!/usr/bin/env python3
"""Pakuno · Entwurf im Projektstandard „Leicht“ (koordination/DESIGN_STANDARD.md): gleicher Aufbau wie stil2, aber Weiß, feine Flächen,
Systemschrift (in der Vorschau Inter als Ersatz für SF Pro), Akzent Pakuno-Pink. Start nach Astra-Runde 1: Heute zuerst, Wochenband darunter."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "stil2"))
import gen_stil2 as g

H = os.path.dirname(os.path.abspath(__file__))
LEICHT = dict(id="leicht", name="Leicht (Pakuno-Pink)", fonts="Inter:wght@400;500;600;700",
    vars={"--bg": "#FFFFFF", "--card": "#F6F7F9", "--ink": "#111318", "--sub": "#6B7280", "--line": "#ECEDF0", "--hair": "#ECEDF0",
          "--ac": "#C41E6E", "--onac": "#FFFFFF", "--ac2": "#111318", "--warn": "#111318", "--ok": "#15803D", "--tint": "#FCE7F1",
          "--radius": "20px", "--rule": "1px", "--font": "'Inter',-apple-system,sans-serif", "--font-head": "'Inter',-apple-system,sans-serif",
          "--head-stretch": "100%", "--font-num": "'Inter',-apple-system,sans-serif", "--edge": "none"})
EXTRA = """
.edge{display:none}.h1{font-weight:600;font-size:30px;letter-spacing:-.02em}.h2{text-transform:none;letter-spacing:0;font-size:17px;font-weight:600}
.ticket:before,.ticket:after{display:none}.ticket,.box,.band,.inp{border:1px solid var(--line);background:var(--card)}
.ticket .r{border-left:1px solid var(--line)}.stamp{transform:none;border:0;background:var(--tint);color:var(--ac)!important;border-radius:999px;padding:5px 10px;text-transform:none;font-weight:600}
.big{font-weight:600}.days{font-weight:500}.btn{border-radius:999px;text-transform:none;letter-spacing:0;font-weight:600}
.btn.o{border:1px solid var(--line)}.tab{border-top:1px solid var(--line)}.tab .plus{border-radius:999px}
.band .d.t{background:var(--tint)}.band .d.t b{color:var(--ac)}.svc{border:1px solid var(--line);border-radius:6px;color:var(--sub)}
.tr:first-child{border-top:1px solid var(--line)}.kv:first-child{border-top:1px solid var(--line)}.chip{border:1px solid var(--line);border-radius:999px;text-transform:none}
.lab{opacity:1;color:var(--sub)}.meta{opacity:1;color:var(--sub)}.st{display:none}.route .s:before{border-radius:50%}
"""

def start():
    days = [("Mo", []), ("Di", [("Jacke", "")]), ("Mi", [("Waage", "")]), ("Do", []), ("Fr", [("Sneaker", ""), ("Schloss", "")]), ("Sa", [("Buch", "")]), ("So", [])]
    band = "".join(f'<div class="d{" t" if n == "Mi" else ""}" style="min-height:74px"><b>{n}</b>' + "".join(f'<em>{x}</em>' for x, _ in it) + "</div>" for n, it in days)
    today = [("Küchenwaage", "In Zustellung · bis 18 Uhr laut Amazon", "Amazon|#232F3E"), ("Kaffeemühle", "Im Zustellfahrzeug", "DHL|#D9A400")]
    tr = "".join(f'<div class="tr"><div class="grow"><div class="nm">{n}</div><div class="sub" style="font-size:13px">{s}</div></div><span class="sub" style="font-size:13px;white-space:nowrap"><i style="display:inline-block;width:8px;height:8px;border-radius:50%;background:{c.split("|")[1]};margin-right:5px"></i>{c.split("|")[0]}</span></div>' for n, s, c in today)
    later = [("Fr", "Sneaker", "DHL · Im Paketzentrum"), ("Sa", "Buch „Der Leuchtturm“", "Hermes · Daten übermittelt")]
    tr2 = "".join(f'<div class="tr"><div class="dcol">{d}</div><div class="grow"><div class="nm">{n}</div><div class="sub" style="font-size:13px">{s}</div></div></div>' for d, n, s in later)
    inner = (f'<div class="pad"><div class="meta">Mittwoch, 16. Dezember</div><div class="h1">Heute 2, abholen 1.</div>'
             f'<div class="h2">Heute erwartet</div>{tr}'
             f'<div class="h2">Abholen</div><div class="ticket"><div class="l"><div class="lab">Packstation 112 · Hauptstr. 4</div><div class="big">48 12 07</div>'
             f'<div class="sub" style="font-size:12.5px;margin-top:4px">Handyhülle · DHL</div></div><div class="r"><div class="days" style="color:var(--warn)">3</div>'
             f'<div class="lab">bis Sa 19.12.</div></div></div>'
             f'<div class="h2">Diese Woche</div><div class="band">{band}</div><div class="h2">Später</div>{tr2}</div>')
    return g.phone(inner, g.tab(0))

def start_inner():
    import re as _r
    h = start()
    return h[h.index('<div class="pad">'):h.index('<div class="tab">')]

def returns():
    def r(what, shop, money, state, action):
        return (f'<div class="tr"><div class="grow"><div class="nm">{what}</div><div class="sub" style="font-size:13px">{shop} · {state}</div>'
                f'<div style="font:600 13px var(--font);color:var(--ac);margin-top:4px">{action}</div></div><div style="font:600 18px var(--font-num)">{money}</div></div>')
    inner = (f'<div class="pad"><div class="meta">Retouren</div>'
             f'<div style="display:flex;gap:10px;margin:10px 0 6px"><div class="box" style="flex:1;padding:12px;border-radius:20px"><div class="lab">Noch zurückschicken</div>'
             f'<div style="font:500 30px var(--font-num);margin-top:4px">49,90 €</div></div><div class="box" style="flex:1;padding:12px;border-radius:20px">'
             f'<div class="lab">Erstattung ausstehend</div><div style="font:500 30px var(--font-num);margin-top:4px">89,90 €</div></div></div>'
             + r("Winterjacke", "Zalando", "89,90", "abgeschickt am 2.12.", "Erstattung prüfen – üblich bis 21.12.")
             + r("Küchenwaage", "Amazon", "24,95", "noch nicht verschickt", "Bis Fr 18.12. abschicken")
             + r("Hemd", "Otto", "24,95", "Etikett gedruckt", "Bis Mo 21.12. abschicken")
             + '<div class="btn o" style="margin-top:16px">+ Rücksendung eintragen</div></div>')
    return g.phone(inner, g.tab(3))

def welcome():
    inner = (f'<div class="pad" style="padding-top:40px"><div class="meta">Pakuno</div>'
             f'<div class="h1" style="font-size:38px;margin:14px 0 10px">Alle Pakete an einem Ort</div>'
             f'<div class="sub" style="font-size:16px;line-height:1.45;margin-bottom:22px">Was heute kommt, was du abholen musst und wo noch Geld aus einer Rücksendung aussteht.</div>'
             f'<div class="ticket" style="margin-bottom:22px"><div class="l"><div class="lab">Packstation 112 · Hauptstr. 4</div><div class="big">48 12 07</div>'
             f'<div class="sub" style="font-size:12.5px;margin-top:4px">Handyhülle · DHL</div></div><div class="r"><div class="days">3</div><div class="lab">bis Sa 19.12.</div></div></div>'
             + "".join(f'<div class="tr"><div class="grow nm" style="font-weight:500">{x}</div></div>' for x in [
                 "DHL, Hermes, DPD, GLS, UPS und mehr: der Dienst wird erkannt", "Abholcode groß zum Vorzeigen",
                 "Bis zu 5 aktive Pakete gratis, ohne Konto, ohne Werbung"])
             + '<div class="btn a" style="margin-top:22px">Paket hinzufügen</div></div>')
    return g.phone(inner)

def menu():
    rows = "".join(f'<div style="display:flex;gap:14px;align-items:center;background:var(--card);border-radius:20px;padding:14px;margin-top:10px">'
                   f'<span style="color:var(--ac);font-size:20px">{i}</span><div class="grow"><div class="nm">{a}</div><div class="sub" style="font-size:13px">{b}</div></div><span class="sub">›</span></div>'
                   for i, a, b in [("⌁", "Paket hinzufügen", "Etikett scannen oder Nummer einfügen"), ("↩", "Rücksendung eintragen", "Frist und Betrag merken")])
    sheet = (f'<div style="position:absolute;left:0;right:0;bottom:0;background:var(--bg);border-radius:28px 28px 0 0;box-shadow:0 -4px 24px rgba(0,0,0,.08);padding:12px 20px 40px">'
             f'<div style="width:40px;height:5px;border-radius:3px;background:var(--line);margin:0 auto 14px"></div><div class="h2" style="margin:0">Was kommt dazu?</div>{rows}</div>')
    dim = '<div style="position:absolute;inset:0;background:rgba(17,19,24,.25)"></div>'
    return g.phone(start_inner() + dim + sheet)

SCREENS = [("start", "Sendungen (Start)", start), ("returns", "Rücksendungen", returns), ("welcome", "Einstieg", welcome), ("menu", "Menüleiste", menu)] + [s for s in g.SCREENS if s[0] not in ("start", "returns", "welcome", "menu")]

def main():
    os.makedirs(f"{H}/screens", exist_ok=True)
    fl = f'<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family={LEICHT["fonts"]}&display=swap">'
    root = g.vars_css(LEICHT).replace('"', "'")
    for sid, _, fn in SCREENS:
        open(f"{H}/screens/{sid}.html", "w", encoding="utf-8").write(
            f'<!doctype html><html><head><meta charset="utf-8">{fl}<style>{g.CSS}{EXTRA}body{{margin:0}}</style></head><body><div style="{root}">{fn()}</div></body></html>')
    print("ok", len(SCREENS))

if __name__ == "__main__":
    main()
