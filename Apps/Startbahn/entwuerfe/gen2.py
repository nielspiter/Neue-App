# Entwürfe Runde 2 (14.12.2026 23:10 Wien) nach SOLL.md 22:55 „leicht und modern, Vorbild Cal AI“ und 23:00 „kein Claude-Look“:
# 3 neue helle Grundstile (kühles Weiß, moderne Grotesk, leichte große Zahlen, feine Linien, dezente Schatten), Aufbau der Bildschirme
# aus Runde 1 (alt/gen.py) übernommen, aber ohne dunkle Klappziffer-Kästen, Stempel, Papier und Serifen.
# Aufruf: python3 gen2.py  → auswahl.html ; node render2.js → bilder/
import pathlib, re
H = pathlib.Path(__file__).parent
src = (H / "alt" / "gen.py").read_text()
src = src.rsplit("build()", 1)[0]          # Bildschirm-Funktionen aus Runde 1 laden, ohne zu bauen
g = {"__file__": str(H / "alt" / "gen.py")}
exec(src, g)

STILE = [
 ("hoehenluft", "Höhenluft", "Empfehlung", "Reines Weiß, kühles Hellgrau für Flächen, Kobaltblau als einziger Akzent, Korallrot nur für Verspätung und Geld. Geist in leichten Schnitten, große dünne Zeiten. Passt: klar wie der Himmel über den Wolken.",
  dict(bg="#FFFFFF", card="#FFFFFF", surf="#F3F5F9", ink="#0B1220", sub="#6B7385", line="#E4E8EF", hair="#ECEFF4", ac="#2459FF", onac="#FFFFFF", warn="#F0483E", ok="#12A06B", tint="#EDF2FF", radius="18px", rule="1px",
       font="'Geist',sans-serif", head="'Geist',sans-serif", num="'Geist',sans-serif", mono="'Geist Mono',monospace", shadow="0 1px 2px rgba(11,18,32,.04),0 6px 20px rgba(11,18,32,.06)")),
 ("lagune", "Lagune", "", "Kühles Off-White mit Petrol-Türkis als Akzent und Sonnengelb für Hinweise. Manrope, rund und freundlich. Passt für Urlaubsreisen.",
  dict(bg="#F7FAFB", card="#FFFFFF", surf="#EEF4F6", ink="#0E1B1F", sub="#5F7177", line="#DDE7EA", hair="#E8EFF1", ac="#008C95", onac="#FFFFFF", warn="#FF5A4E", ok="#1A9E5C", tint="#E3F5F6", radius="22px", rule="1px",
       font="'Manrope',sans-serif", head="'Manrope',sans-serif", num="'Manrope',sans-serif", mono="'JetBrains Mono',monospace", shadow="0 2px 14px rgba(14,27,31,.06)")),
 ("startlicht", "Startlicht", "", "Weiß mit Graphit-Schrift, Signal-Orange wie die Befeuerung der Startbahn als Akzent. Inter Tight, kompakt und technisch-leicht. Passt für Vielflieger.",
  dict(bg="#FFFFFF", card="#FFFFFF", surf="#F4F5F7", ink="#16181D", sub="#6A6F7A", line="#E3E5EA", hair="#EEF0F3", ac="#FF6A13", onac="#FFFFFF", warn="#E5383B", ok="#14945F", tint="#FFF1E8", radius="14px", rule="1px",
       font="'Inter Tight',sans-serif", head="'Inter Tight',sans-serif", num="'Inter Tight',sans-serif", mono="'IBM Plex Mono',monospace", shadow="0 1px 3px rgba(22,24,29,.06),0 8px 24px rgba(22,24,29,.05)")),
]
FONTS = "https://fonts.googleapis.com/css2?family=Geist:wght@300;400;600&family=Geist+Mono:wght@400;500&family=Manrope:wght@300;400;600;700&family=JetBrains+Mono:wght@400;500&family=Inter+Tight:wght@300;400;600&family=IBM+Plex+Mono:wght@400;500&display=swap"

CSS = g["CSS"] + """
/* Runde 2: leicht und modern */
.ph{background:var(--bg)}
.h1{font:600 30px/1.1 var(--head);letter-spacing:-.02em}
.h2{font:600 12px/1 var(--font);text-transform:none;letter-spacing:0;color:var(--sub)}
.lab{font:500 11px/1.2 var(--font);text-transform:none;letter-spacing:0;color:var(--sub)}
.val{font:600 17px/1.2 var(--num)}
.num{font-family:var(--num);font-variant-numeric:tabular-nums}
.box{border:1px solid var(--line);border-radius:var(--radius);background:var(--card);box-shadow:var(--shadow)}
.btn{border-radius:14px;font:600 16px var(--font);height:54px}
.btn.o{border:1px solid var(--line);background:var(--card)}
/* Markenzeichen 1 neu: große, dünne Zeit wie eine Anzeigetafel ohne Kästen (feine Fuge unter jeder Ziffer) */
.flap{gap:1px}.flap b{min-width:0;padding:0 1px;background:none;color:var(--ink);font:300 46px/1 var(--num);letter-spacing:-.02em;border-bottom:1.5px solid var(--line);border-radius:0}
.flap b:after{display:none}
.flap.s{gap:0;background:var(--tint);border-radius:99px;padding:5px 9px}
.flap.s b{font:600 12px/1 var(--font);border:0;padding:0;background:none;color:var(--ac)}
.flap.w b{color:var(--warn);background:none;border-bottom-color:var(--warn)}
.flap.s.w{background:#FFECEB}
/* Markenzeichen 2 neu: helle Bordkarte mit feiner Perforation, Schatten statt Rahmen */
.pass{border:1px solid var(--line);border-radius:var(--radius);background:var(--card);box-shadow:var(--shadow)}
.pass .r{border-left:1.5px dashed var(--line)}
.pass:before,.pass:after{background:var(--bg);border:1px solid var(--line);width:14px;height:14px;right:89px}
.iata{font:300 36px/1 var(--head);letter-spacing:.01em}
.tr{border-top:1px solid var(--hair)}.tr:first-child{border-top:1px solid var(--hair)}
.tab{border-top:1px solid var(--hair);background:rgba(255,255,255,.92)}
.tab .t .ln{display:none}.tab .t.on{color:var(--ac)}
.strip{border:0;border-radius:99px;height:26px;font:600 11px var(--font);background:var(--surf)}
.strip i{color:#fff}
.inp{border:1px solid var(--line);border-radius:14px;font:400 24px var(--num);background:var(--surf)}
.chip{font:600 12px var(--font);text-transform:none;border:1px solid var(--line);border-radius:99px;padding:7px 12px}
.chip.on{background:var(--ac);color:var(--onac);border-color:var(--ac)}
.tag{font:600 11px var(--font);text-transform:none;letter-spacing:0;border:0;border-radius:99px;padding:4px 9px;background:var(--surf)}
.tag.warn{background:#FFECEB}.tag.ok{background:#E6F6EE}.tag.acc{background:var(--tint)}
.bar{border-radius:99px;background:var(--surf)}
.money{font:300 64px/1 var(--num);letter-spacing:-.03em}
/* Stempel → ruhiges Kennzeichen */
.stamp{transform:none;border:0;background:var(--tint);color:var(--ac);font:600 12px/1 var(--font);text-transform:none;border-radius:99px;padding:6px 10px}
.bsp{border:0;background:var(--surf);border-radius:99px;padding:3px 7px;font:500 9px var(--font)}
"""

SCREENS = g["SCREENS"]
EMP = g["EMP"]
# Beschriftungen an Runde 2 anpassen (Aufbau bleibt, Optik neu)
REN = {"Klappziffer": "große Zeit", "Klappziffern": "großen Zeiten", "Stempel": "Kennzeichen", "Abflugtafel": "Abflugliste"}
def ren(t):
    for a, b in REN.items(): t = t.replace(a, b)
    return t
SCREENS = [(sid, ren(t), ren(x), [(fn, ren(h), ren(p)) for fn, h, p in vs]) for sid, t, x, vs in SCREENS]

def vars_css(d): return ";".join(f"--{k}:{v}" for k, v in d.items())
def build():
    btns = "".join(f'<button data-s="{k}" class="{"on" if i==0 else ""}">{n}{" · Empfehlung" if e else ""}</button>' for i, (k, n, e, _, _) in enumerate(STILE))
    css_stile = "".join(f'body[data-stil="{k}"] .app{{{vars_css(d)}}}\n' for k, _, _, _, d in STILE)
    info = {k: t for k, _, _, t, _ in STILE}
    secs = ""
    for sid, titel, txt, vs in SCREENS:
        cols = ""
        for i, (fn, h, p) in enumerate(vs):
            cls = "var" + (" mfx" if i == 0 else "") + (" emp" if EMP[sid] == i else "")
            cols += f'<div class="{cls}"><h3>{h}</h3><p>{p}</p><div class="{"" if i==0 else "app"}">{fn()}</div></div>'
        secs += f'<section id="s-{sid}"><h2>{titel}</h2><p>{txt}</p><div class="reihe">{cols}</div></section>'
    js = "const I=" + repr(info).replace("'", '"') + ";document.querySelectorAll('.stile button').forEach(b=>b.onclick=()=>{document.body.dataset.stil=b.dataset.s;document.querySelectorAll('.stile button').forEach(x=>x.classList.toggle('on',x===b));document.getElementById('stilinfo').textContent=I[b.dataset.s];});const q=new URLSearchParams(location.search).get('stil');if(q){document.querySelector('[data-s='+q+']').click()}"
    html = f'''<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Startbahn Entwürfe Runde 2</title><link rel="stylesheet" href="{FONTS}"><style>{CSS}{css_stile}</style></head>
<body data-stil="hoehenluft"><header class="top"><h1>Startbahn (Flug-Tracker) · Entwürfe Runde 2 · leicht und modern</h1><p>Neu nach den Vorgaben vom 14.12. (22:55/23:00): helle, kühle Grundstile, moderne Grotesk, leichte große Zahlen, kein Beige, keine Stempel. Je Bildschirm links der Marktführer (Flighty) zum Vergleich, daneben drei eigene Varianten; „Empfehlung“ ist Platz 1. Alle Daten sind Beispiele. Runde 1 liegt in alt/.</p><div class="stile">{btns}</div><div id="stilinfo">{STILE[0][3]}</div></header>{secs}<script>{js}</script></body></html>'''
    (H / "auswahl.html").write_text(html)

# Beige-Prüfung (SOLL.md 23:00 Nr. 3): Hintergrund darf nicht warm und leicht gesättigt bei hoher Helligkeit sein.
import colorsys
for k, n, _, _, d in STILE:
    r, gg, b = (int(d["bg"][i:i+2], 16) / 255 for i in (1, 3, 5))
    h, l, s = colorsys.rgb_to_hls(r, gg, b)
    warm = (h * 360 < 70 or h * 360 > 330) and 0.05 <= s <= 0.35 and l > 0.85
    assert not warm, f"{n}: Hintergrund {d['bg']} liegt im Beige-Bereich"
build()
print("auswahl.html geschrieben,", len(STILE), "Grundstile, Beige-Prüfung bestanden")
