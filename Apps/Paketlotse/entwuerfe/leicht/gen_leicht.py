#!/usr/bin/env python3
"""Pakuno · Entwurf im Projektstandard „Leicht“ (koordination/DESIGN_STANDARD.md): gleicher Aufbau wie stil2, aber Weiß, feine Flächen,
Systemschrift (in der Vorschau Inter als Ersatz für SF Pro), Akzent Pakuno-Pink. Start nach Astra-Runde 1: Heute zuerst, Wochenband darunter."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "stil2"))
import gen_stil2 as g

H = os.path.dirname(os.path.abspath(__file__))
LEICHT = dict(id="leicht", name="Leicht (Pakuno-Pink)", fonts="Inter:wght@400;500;600;700",
    vars={"--bg": "#FFFFFF", "--card": "#F6F7F9", "--ink": "#111318", "--sub": "#6B7280", "--line": "#ECEDF0", "--hair": "#ECEDF0",
          "--ac": "#C41E6E", "--onac": "#FFFFFF", "--ac2": "#111318", "--warn": "#C2410C", "--ok": "#15803D", "--tint": "#FCE7F1",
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
    today = [("Küchenwaage", "Amazon · In Zustellung · bis 18 Uhr laut Amazon", "AMZ"), ("Kaffeemühle", "DHL · Im Zustellfahrzeug", "DHL")]
    tr = "".join(f'<div class="tr"><div class="grow"><div class="nm">{n}</div><div class="sub" style="font-size:13px">{s}</div></div><span class="svc">{c}</span></div>' for n, s, c in today)
    later = [("Fr", "Sneaker", "DHL · Im Paketzentrum"), ("Sa", "Buch „Der Leuchtturm“", "Hermes · Daten übermittelt")]
    tr2 = "".join(f'<div class="tr"><div class="dcol">{d}</div><div class="grow"><div class="nm">{n}</div><div class="sub" style="font-size:13px">{s}</div></div></div>' for d, n, s in later)
    inner = (f'<div class="pad"><div class="meta">Mittwoch, 16. Dezember</div><div class="h1">Heute 2, abholen 1.</div>'
             f'<div class="h2">Heute erwartet</div>{tr}'
             f'<div class="h2">Abholen</div><div class="ticket"><div class="l"><div class="lab">Packstation 112 · Hauptstr. 4</div><div class="big">48 12 07</div>'
             f'<div class="sub" style="font-size:12.5px;margin-top:4px">Handyhülle · DHL</div></div><div class="r"><div class="days" style="color:var(--warn)">3</div>'
             f'<div class="lab">bis Sa 19.12.</div></div></div>'
             f'<div class="h2">Diese Woche</div><div class="band">{band}</div><div class="h2">Später</div>{tr2}</div>')
    return g.phone(inner, g.tab(0))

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

SCREENS = [("start", "Sendungen (Start)", start), ("returns", "Rücksendungen", returns)] + [s for s in g.SCREENS if s[0] not in ("start", "returns")]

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
