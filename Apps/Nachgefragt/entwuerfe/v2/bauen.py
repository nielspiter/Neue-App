# Entwurfssatz v2 für Nachgefragt nach koordination/DESIGN_STANDARD.md (14.12.2026 23:25, Vorrang).
# Aufruf: python3 bauen.py   → bilder/<stil>-<bildschirm>.jpg (390 x 844) + auswahl.html
# Alle Stile: Weiß/kühles Grau, SF-Pro-artige Systemschrift, feine Karten (Radius 16–24), eine Akzentfarbe, keine Stempel/Papier/Serifen.
# Markenzeichen der App (in allen Stilen gleich, Aussehen je Stil):
#   1. Der große runde Sprech-Knopf mit leisen Ringen (statt Eingabezeile wie bei ChatGPT).
#   2. Die Betrugs-Check-Skala: feiner dreiteiliger Balken mit Punkt + Urteil in einem Wort.
import os
from playwright.sync_api import sync_playwright

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "bilder")
os.makedirs(OUT, exist_ok=True)

STILE = {
    "A": dict(name="Orchidee", bg="#F6F7F9", card="#FFFFFF", line="#ECEDF0", fg="#111317", mute="#5B6170", ac="#A4268F", tint="#F7E8F4",
              radius=22, cards=True, shadow="0 4px 16px rgba(17,19,23,.05)",
              text="Kühles Hellgrau, weiße Karten mit Radius 22 und Hauch-Schatten. Akzent Orchidee (#A4268F) nur für Sprech-Knopf, Hauptknopf und Auswahl. "
                   "Warm und freundlich für Menschen ab 60, aber nicht verspielt; deutlich anders als ChatGPT (Schwarz/Weiß) und als unsere übrigen Apps (Akzent-Lücke im Stilregister)."),
    "B": dict(name="Smaragd", bg="#FFFFFF", card="#FFFFFF", line="#E6E8EC", fg="#101215", mute="#5A606B", ac="#0E7C53", tint="#E6F3EE",
              radius=18, cards=False, shadow="none",
              text="Reines Weiß, keine Karten-Schatten: Abschnitte durch feine Linien getrennt, viel Luft. Akzent Smaragd (#0E7C53) nur als Akzent (Knöpfe, Punkt), "
                   "nie als Fläche. Ruhig wie eine gute Banking-App."),
    "C": dict(name="Pflaume", bg="#FAFAFB", card="#F3F1F5", line="#E9E6EC", fg="#15131A", mute="#5E5869", ac="#6E2A8C", tint="#F1E9F6",
              radius=24, cards=True, shadow="none",
              text="Fast Weiß, hellgraue Flächen statt weißer Karten (Radius 24), Hauptknopf schwarz, Akzent Pflaume (#6E2A8C) nur am Sprech-Knopf und an Auswahl. "
                   "Am ruhigsten, sehr wenig Farbe."),
}

CSS = """
*{box-sizing:border-box}body{margin:0;width:390px;height:844px;overflow:hidden;background:var(--bg);color:var(--fg);
font-family:-apple-system,'SF Pro Text','Inter','Helvetica Neue',Arial,sans-serif;-webkit-font-smoothing:antialiased}
.sb{height:47px;display:flex;justify-content:space-between;align-items:center;padding:0 28px;font-weight:600;font-size:16px}
.wrap{padding:6px 20px 0}
.hd{display:flex;justify-content:space-between;align-items:center;margin:4px 0 18px}
.hd h1{font-size:30px;font-weight:700;letter-spacing:-.4px;margin:0}
.av{width:40px;height:40px;border-radius:20px;background:var(--card);border:1px solid var(--line);display:flex;align-items:center;justify-content:center;color:var(--mute);font-size:15px;font-weight:600}
.card{background:var(--card);border-radius:var(--r);box-shadow:var(--sh);padding:18px;margin-bottom:12px}
.flat .card{border:1px solid var(--line)}
.lineonly .card{background:none;border-radius:0;box-shadow:none;padding:16px 0;border-bottom:1px solid var(--line);margin:0}
.q{font-size:24px;font-weight:600;letter-spacing:-.3px;margin:0 0 4px}
.sub{color:var(--mute);font-size:17px;line-height:1.35}
.mic{position:relative;width:200px;height:200px;margin:26px auto 10px;display:flex;align-items:center;justify-content:center}
.mic .r1,.mic .r2{position:absolute;border-radius:50%;border:1.5px solid var(--ac);opacity:.18}
.mic .r1{inset:0}.mic .r2{inset:18px;opacity:.32}
.mic .b{width:132px;height:132px;border-radius:66px;background:var(--ac);color:#fff;display:flex;flex-direction:column;align-items:center;justify-content:center;font-size:20px;font-weight:600;gap:6px}
.mic svg{width:34px;height:34px}
.cap{text-align:center;color:var(--mute);font-size:17px;margin-bottom:18px}
.row{display:flex;gap:10px}
.pill{flex:1;height:56px;border-radius:28px;border:1px solid var(--line);background:var(--card);display:flex;align-items:center;justify-content:center;gap:8px;font-size:18px;font-weight:600;color:var(--fg)}
.pill svg{width:24px;height:24px}
.pill.main{background:var(--btn);color:#fff;border:none}
.lbl{font-size:15px;color:var(--mute);font-weight:600;margin:20px 0 8px}
.mini{display:flex;justify-content:space-between;align-items:center}
.mini b{font-size:18px;font-weight:600}
.mini span{color:var(--mute);font-size:15px}
.scale{display:flex;gap:4px;margin:12px 0 6px;position:relative}
.scale i{flex:1;height:8px;border-radius:4px}
.scale .dot{position:absolute;top:-6px;width:20px;height:20px;border-radius:10px;background:#fff;border:3px solid var(--fg)}
.verdict{display:flex;align-items:baseline;gap:10px}
.verdict b{font-size:34px;font-weight:600;letter-spacing:-.6px}
.reasons div{display:flex;gap:12px;padding:12px 0;border-top:1px solid var(--line);font-size:18px;line-height:1.35}
.reasons div:first-child{border-top:none}
.n{flex:none;width:28px;height:28px;border-radius:14px;background:var(--tint);color:var(--ac);font-weight:700;font-size:16px;display:flex;align-items:center;justify-content:center}
.ans{font-size:20px;line-height:1.45}
.chip{display:inline-flex;align-items:center;gap:6px;height:40px;padding:0 16px;border-radius:20px;background:var(--tint);color:var(--ac);font-weight:600;font-size:16px;margin:0 8px 8px 0}
.tabs{position:absolute;left:0;right:0;bottom:0;height:92px;background:var(--bg);border-top:1px solid var(--line);display:flex;justify-content:space-around;padding-top:12px}
.tabs div{display:flex;flex-direction:column;align-items:center;gap:4px;font-size:14px;color:var(--mute);font-weight:600}
.tabs div.on{color:var(--ac)}
.tabs svg{width:26px;height:26px}
.qbubble{background:var(--tint);border-radius:18px;padding:12px 16px;font-size:18px;margin:0 0 14px auto;max-width:86%;width:fit-content}
.day{font-size:15px;color:var(--mute);font-weight:600;margin:18px 0 8px}
.ln{display:flex;gap:12px;align-items:center}
.ln .t{flex:1}.ln .t b{display:block;font-size:18px;font-weight:600;margin-bottom:3px}.ln .t span{color:var(--mute);font-size:15px}
.pt{width:10px;height:10px;border-radius:5px;flex:none}
.seg{display:flex;background:var(--card);border:1px solid var(--line);border-radius:14px;padding:4px;margin-bottom:6px}
.seg div{flex:1;text-align:center;padding:10px 0;border-radius:10px;font-weight:600;font-size:16px;color:var(--mute)}
.seg div.on{background:var(--bg);color:var(--fg);box-shadow:0 1px 4px rgba(0,0,0,.08)}
.thumb{height:120px;border-radius:14px;background:linear-gradient(#EEF0F3,#E3E6EA);margin-bottom:14px;position:relative;overflow:hidden}
.thumb p{margin:0;position:absolute;left:14px;top:14px;right:14px;font-size:13px;color:#555;line-height:1.4}
"""

ICON = {
    "mic": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/></svg>',
    "cam": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"><path d="M4 8h3l2-2.5h6L17 8h3v11H4z"/><circle cx="12" cy="13" r="3.5"/></svg>',
    "kb": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="3" y="6" width="18" height="12" rx="2.5"/><path d="M7 10h1M11 10h1M15 10h1M8 14h8"/></svg>',
    "ask": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><path d="M4 5h16v11H9l-5 4z"/></svg>',
    "shield": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"><path d="M12 3l7 3v6c0 4.5-3 7.5-7 9-4-1.5-7-4.5-7-9V6z"/><path d="M9 12l2 2 4-4"/></svg>',
    "notes": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><rect x="5" y="3" width="14" height="18" rx="2.5"/><path d="M9 8h6M9 12h6M9 16h3"/></svg>',
    "spk": '<svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><path d="M4 9h4l5-4v14l-5-4H4z"/><path d="M16 9a4 4 0 0 1 0 6M18.5 6.5a8 8 0 0 1 0 11"/></svg>',
}

AMPEL = ("#D92D45", "#E8A317", "#1F9D63")


def tabs(on):
    items = [("ask", "Fragen"), ("shield", "Prüfen"), ("notes", "Meine Zettel")]
    return '<div class="tabs">' + "".join('<div class="%s">%s%s</div>' % ("on" if i == on else "", ICON[k], t) for i, (k, t) in enumerate(items)) + "</div>"


def scale(pos, color_i):
    bars = "".join('<i style="background:%s;opacity:%s"></i>' % (c, "1" if j == color_i else ".22") for j, c in enumerate(AMPEL))
    return '<div class="scale">%s<span class="dot" style="left:%d%%"></span></div>' % (bars, pos)


def start(s):
    return ('<div class="wrap"><div class="hd"><h1>Guten Morgen</h1><div class="av">EM</div></div>'
            '<p class="q">Was möchten Sie wissen?</p><p class="sub">Einfach fragen – wie bei einem Menschen.</p>'
            '<div class="mic"><span class="r1"></span><span class="r2"></span><div class="b">%s Sprechen</div></div>'
            '<p class="cap">Tippen und losreden</p>'
            '<div class="row"><div class="pill">%s Foto</div><div class="pill">%s Schreiben</div></div>'
            '<p class="lbl">Zuletzt geprüft</p><div class="card"><div class="mini"><b>SMS „Paket wartet“</b><span>gestern</span></div>%s'
            '<div class="sub" style="font-size:16px"><b style="color:%s">Vorsicht</b> · Link führt nicht zur Post</div></div></div>'
            % (ICON["mic"], ICON["cam"], ICON["kb"], scale(8, 0), AMPEL[0])) + tabs(0)


def answer(s):
    return ('<div class="wrap"><div class="hd"><h1 style="font-size:22px">Antwort</h1><div class="av">✕</div></div>'
            '<div class="qbubble">Wie mache ich auf dem Handy die Schrift größer?</div>'
            '<div class="card"><p class="ans" style="margin:0 0 10px"><b>Das geht in 4 Schritten.</b></p><div class="reasons">'
            '<div><span class="n">1</span><span>Öffnen Sie <b>Einstellungen</b> (graues Zahnrad).</span></div>'
            '<div><span class="n">2</span><span>Tippen Sie auf <b>Anzeige &amp; Helligkeit</b>.</span></div>'
            '<div><span class="n">3</span><span>Tippen Sie auf <b>Textgröße</b>.</span></div>'
            '<div><span class="n">4</span><span>Schieben Sie den Regler nach rechts.</span></div></div></div>'
            '<div><span class="chip">%s Vorlesen</span><span class="chip">Einfacher erklären</span><span class="chip">Merken</span></div>'
            '<div class="row" style="margin-top:8px"><div class="pill main">Neue Frage</div></div></div>' % ICON["spk"]) + tabs(0)


def scam(s):
    return ('<div class="wrap"><div class="hd"><h1>Betrugs-Check</h1><div class="av">?</div></div>'
            '<div class="thumb"><p>Ihr Paket konnte nicht zugestellt werden. Bestätigen Sie Ihre Adresse: post-dhl-de.info/x7 …</p></div>'
            '<div class="card"><div class="verdict"><b style="color:%s">Vorsicht</b><span class="sub">Betrug sehr wahrscheinlich</span></div>%s'
            '<div class="mini" style="font-size:13px;color:var(--mute)"><span>Vorsicht</span><span>Unklar</span><span>Wohl harmlos</span></div></div>'
            '<div class="card"><div class="reasons">'
            '<div><span class="n">1</span><span>Der Link gehört nicht der Post.</span></div>'
            '<div><span class="n">2</span><span>Echte Paketdienste fragen nie per SMS nach Daten.</span></div>'
            '<div><span class="n">3</span><span>Druck durch Eile („heute noch“).</span></div></div></div>'
            '<div class="row"><div class="pill main">Was soll ich jetzt tun?</div></div></div>' % (AMPEL[0], scale(6, 0))) + tabs(1)


def notes(s):
    def ln(t, sub, c):
        return '<div class="card ln"><span class="pt" style="background:%s"></span><div class="t"><b>%s</b><span>%s</span></div></div>' % (c, t, sub)
    return ('<div class="wrap"><div class="hd"><h1>Meine Zettel</h1><div class="av">⌕</div></div>'
            '<div class="seg"><div class="on">Alle</div><div>Fragen</div><div>Geprüft</div></div>'
            '<p class="day">Heute</p>' + ln("Schrift größer machen", "Frage · 4 Schritte", "var(--ac)") +
            ln("SMS „Paket wartet“", "Geprüft · Vorsicht", AMPEL[0]) +
            '<p class="day">Gestern</p>' + ln("Brief der Stadtwerke", "Geprüft · Wohl harmlos", AMPEL[2]) +
            ln("Was ist ein QR-Code?", "Frage · vorgelesen", "var(--ac)") + ln("Anruf „Enkel in Not“", "Geprüft · Vorsicht", AMPEL[0]) +
            "</div>") + tabs(2)


SCREENS = {"Fragen": start, "Antwort": answer, "Betrugs-Check": scam, "Meine-Zettel": notes}


def page(s):
    btn = s["fg"] if s["name"] == "Pflaume" else s["ac"]
    vars_ = "--bg:%s;--card:%s;--line:%s;--fg:%s;--mute:%s;--ac:%s;--tint:%s;--r:%dpx;--sh:%s;--btn:%s" % (
        s["bg"], s["card"], s["line"], s["fg"], s["mute"], s["ac"], s["tint"], s["radius"], s["shadow"], btn)
    cls = "lineonly" if not s["cards"] else ("flat" if s["shadow"] == "none" else "")
    return lambda body: "<!doctype html><html><head><meta charset=utf-8><style>:root{%s}%s</style></head><body class='%s'><div class='sb'><span>9:41</span><span>●●● ▮</span></div>%s</body></html>" % (vars_, CSS, cls, body)


def main():
    rows = []
    with sync_playwright() as p:
        b = p.chromium.launch(executable_path=os.environ.get('CHROME', '/opt/pw-browsers/chromium') if os.path.exists('/opt/pw-browsers') else None)
        pg = b.new_page(viewport={"width": 390, "height": 844})
        for k, s in STILE.items():
            wrap = page(s)
            imgs = []
            for name, fn in SCREENS.items():
                path = os.path.join(OUT, "%s-%s.jpg" % (k, name))
                pg.set_content(wrap(fn(s)))
                pg.screenshot(path=path, type="jpeg", quality=85)
                imgs.append("bilder/%s-%s.jpg" % (k, name))
            rows.append("<h2>Stil %s · %s</h2><p>%s</p><div>%s</div>" % (k, s["name"], s["text"], "".join('<img src="%s" width="260">' % i for i in imgs)))
        b.close()
    open(os.path.join(HERE, "auswahl.html"), "w").write(
        "<!doctype html><meta charset=utf-8><title>Nachgefragt Entwürfe v2</title><style>body{font-family:system-ui;margin:24px;background:#fff}img{margin:6px;border:1px solid #eee;border-radius:12px}</style>"
        "<h1>Nachgefragt – Entwürfe v2 (Design-Standard 23:25)</h1>" + "".join(rows))


if __name__ == "__main__":
    main()
