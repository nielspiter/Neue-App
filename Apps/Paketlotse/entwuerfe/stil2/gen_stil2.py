#!/usr/bin/env python3
"""Paketlotse · Entwürfe Runde 2 (SOLL.md Nachträge 16:30–18:15): 5 eigene Grundstile, neuer Platz 1 je Bildschirm.

Erzeugt index.html (Stilwahl färbt alle Bildschirme um) und einzelne Bildschirm-Dateien screens/<id>.html,
aus denen render.py Bilder macht. Alle Farben, Schriften, Ecken und Linien NUR über CSS-Variablen.
Beispieldaten erfunden. Marktführer-Nachzeichnungen liegen weiter in ../auswahl.html (Variante 1 je Bildschirm).
"""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))

# ------------------------------------------------------------------------------------------------------------------
# Fünf Grundstile (eigene Schriftpaare, eigene Formensprache, Inspiration aus der Welt der Pakete)
# ------------------------------------------------------------------------------------------------------------------
STILE = [
    dict(id="briefmarke", name="Briefmarke", marke="empfehlung",
         inspiration="Briefmarken-Bogen: Zackenrand, Wertziffer groß in der Ecke, Zinnoberrot und Tintenblau.",
         text="Übernommen: Wertziffer groß, Zackenrand als Kante. Eigen: kein Papier-Creme, sondern Weiß mit Tintenblau; "
              "freundlich-verspielt für Viel-Besteller. Empfehlung nach blinder Gegenprobe: am eigenständigsten, klarer Post-Bezug, kein KI-Violett.",
         fonts="Young+Serif&family=Rethink+Sans:wght@400;600;800",
         vars={"--bg": "#FFFFFF", "--card": "#FFF4F1", "--ink": "#1B1F3B", "--sub": "#5A5E7A", "--line": "#1B1F3B",
               "--hair": "#F0D9D3", "--ac": "#E5482D", "--onac": "#FFFFFF", "--ac2": "#1B1F3B", "--warn": "#B3361E",
               "--ok": "#1E7A55", "--tint": "#FDE7E1", "--radius": "14px", "--rule": "1.5px",
               "--font": "'Rethink Sans',sans-serif", "--font-head": "'Young Serif',serif", "--head-stretch": "100%",
               "--font-num": "'Rethink Sans',sans-serif",
               "--edge": "radial-gradient(circle at 6px -2px,transparent 5px,var(--ac) 5.5px) 0 0/12px 10px repeat-x"}),
    dict(id="frachtbrief", name="Frachtbrief", marke="",
         inspiration="Versandetikett und Frachtbrief: beschriftete Felder in Großbuchstaben, harte schwarze Rahmen, Strichcode-Streifen.",
         text="Übernommen vom Etikett: Felder mit kleinen Großbuchstaben-Bezeichnungen, schwarze 2-px-Rahmen, Nummern in Schreibmaschinen-Schrift. "
              "Eigen: Violett als einzige Farbe (kein Paketdienst und vermutlich nicht pkge nutzt Violett), breite fette Titel, keine Schatten, fast eckig. "
              "Draußen an der Packstation sehr gut lesbar (Schwarz auf Weiß).",
         fonts="Archivo:wdth,wght@62..125,400..900&family=IBM+Plex+Mono:wght@400;600",
         vars={"--bg": "#FFFFFF", "--card": "#FFFFFF", "--ink": "#0E0E12", "--sub": "#4A4A57", "--line": "#0E0E12",
               "--hair": "#D5D5DE", "--ac": "#5B2EE6", "--onac": "#FFFFFF", "--ac2": "#E8462A", "--warn": "#E8462A",
               "--ok": "#127A47", "--tint": "#EEE9FF", "--radius": "3px", "--rule": "2px",
               "--font": "'Archivo',sans-serif", "--font-head": "'Archivo',sans-serif", "--head-stretch": "118%",
               "--font-num": "'IBM Plex Mono',monospace", "--edge": "none"}),
    dict(id="packstation", name="Packstation bei Nacht", marke="",
         inspiration="Anzeige einer Paketstation abends: dunkles Gehäuse, leuchtende Ziffern, Fachnummern.",
         text="Übernommen: Ziffern wie auf dem Stations-Display, Fachnummern als große Werte. Eigen: Limette statt Stations-Gelb, "
              "dunkel zuerst für den Abend im Hausflur, schmale Linien statt Flächen.",
         fonts="Azeret+Mono:wght@400;700&family=Sora:wght@400;700;800",
         vars={"--bg": "#0C0E0D", "--card": "#141816", "--ink": "#EEF2EA", "--sub": "#9AA396", "--line": "#3A443D",
               "--hair": "#252B27", "--ac": "#C6F432", "--onac": "#0C0E0D", "--ac2": "#5ED3F3", "--warn": "#FFB547",
               "--ok": "#7BE07F", "--tint": "#1E2616", "--radius": "6px", "--rule": "1px",
               "--font": "'Sora',sans-serif", "--font-head": "'Sora',sans-serif", "--head-stretch": "100%",
               "--font-num": "'Azeret Mono',monospace", "--edge": "none"}),
    dict(id="luftpost", name="Luftpost", marke="",
         inspiration="Luftpost-Umschlag mit rot-blauem Streifenrand und Stempel „Par Avion“.",
         text="Übernommen: rot-blauer Streifenrand als Kante oben, Stempel-Kästen. Eigen: moderne Grotesk mit Charakter, "
              "Weiß statt Umschlag-Papier, Rot nur für Fristen, Blau für Wege.",
         fonts="Bricolage+Grotesque:opsz,wght@12..96,400..800&family=DM+Mono:wght@400;500",
         vars={"--bg": "#FBFBFE", "--card": "#FFFFFF", "--ink": "#141A33", "--sub": "#565C78", "--line": "#141A33",
               "--hair": "#DCDEEA", "--ac": "#1F3FBF", "--onac": "#FFFFFF", "--ac2": "#D7263D", "--warn": "#D7263D",
               "--ok": "#16794C", "--tint": "#E8ECFB", "--radius": "8px", "--rule": "1.5px",
               "--font": "'Bricolage Grotesque',sans-serif", "--font-head": "'Bricolage Grotesque',sans-serif",
               "--head-stretch": "100%", "--font-num": "'DM Mono',monospace",
               "--edge": "repeating-linear-gradient(135deg,#D7263D 0 12px,#fff 12px 18px,#1F3FBF 18px 30px,#fff 30px 36px)"}),
    dict(id="sortierband", name="Sortierband", marke="",
         inspiration="Sortieranlage im Paketzentrum: Graphit, Rollenband, Leuchtmarken in Cyan, Rutschen-Nummern.",
         text="Übernommen: Rollen-Linien als Trenner, Rutschen-Nummern. Eigen: Cyan als Signal, Graphit statt Industriegrau, "
              "sehr gut lesbare Schrift für Ältere.",
         fonts="Rajdhani:wght@500;700&family=Atkinson+Hyperlegible:wght@400;700",
         vars={"--bg": "#16191C", "--card": "#1F2327", "--ink": "#F1F4F6", "--sub": "#A3ADB5", "--line": "#4A545C",
               "--hair": "#2C3237", "--ac": "#00C2D1", "--onac": "#06181A", "--ac2": "#FF8A3D", "--warn": "#FF8A3D",
               "--ok": "#5BD69B", "--tint": "#10343A", "--radius": "2px", "--rule": "1px",
               "--font": "'Atkinson Hyperlegible',sans-serif", "--font-head": "'Rajdhani',sans-serif",
               "--head-stretch": "100%", "--font-num": "'Rajdhani',sans-serif",
               "--edge": "repeating-linear-gradient(90deg,#4A545C 0 2px,transparent 2px 14px)"}),
]

CSS = r"""
*{box-sizing:border-box;margin:0;padding:0}
.ph{width:390px;height:844px;background:var(--bg);color:var(--ink);font-family:var(--font);position:relative;overflow:hidden;
 font-size:15px;line-height:1.3}
.edge{height:10px;background:var(--edge)}
.sb{display:flex;justify-content:space-between;padding:14px 26px 6px;font:600 15px var(--font)}
.pad{padding:0 18px}
.meta{font:600 12.5px/1 var(--font-num);letter-spacing:.02em;color:var(--ink);opacity:.8}
.h1{font:900 34px/1.02 var(--font-head);font-stretch:var(--head-stretch);letter-spacing:-.01em;margin:6px 0 14px}
.h2{font:800 13px/1 var(--font-head);font-stretch:var(--head-stretch);text-transform:uppercase;letter-spacing:.06em;margin:16px 0 8px;
 display:flex;justify-content:space-between;align-items:baseline}
.h2 i{font:500 11px var(--font-num);font-style:normal;color:var(--sub)}
.num{font-family:var(--font-num)}
.box{border:var(--rule) solid var(--line);border-radius:var(--radius);background:var(--card)}
.lab{font:600 11.5px/1.15 var(--font-num);letter-spacing:.04em;color:var(--ink);opacity:.78}
.big{font:700 30px/1 var(--font-num);letter-spacing:.02em}
.acc{color:var(--ac)} .warn{color:var(--warn)} .ok{color:var(--ok)} .sub{color:var(--sub)}
.row{display:flex;align-items:center;gap:10px}
.grow{flex:1;min-width:0}
/* Ankunftsband (Markenzeichen 1) */
.band{display:grid;grid-template-columns:repeat(7,1fr);border:var(--rule) solid var(--line);border-radius:var(--radius);overflow:hidden}
.band .d{border-left:1px solid var(--hair);padding:6px 3px 6px;min-height:118px;display:flex;flex-direction:column;gap:4px}
.band .d:first-child{border-left:0}
.band .d b{font:600 10px var(--font-num);text-transform:uppercase;letter-spacing:.06em;color:var(--sub);text-align:center}
.band .d.t{background:var(--ink)} .band .d.t b{color:var(--bg)}
.band .d em{font-style:normal;font:700 10.5px/1.1 var(--font);padding:4px 3px;border-radius:calc(var(--radius) / 2);background:var(--tint);color:var(--ink);
 border-left:3px solid var(--ac);overflow:hidden;white-space:nowrap}
.band .d.t em{background:var(--ac);color:var(--onac);border-left-color:var(--onac)}
.band .d em.p{border-left-color:var(--warn)}
/* Abholschein (Markenzeichen 2) */
.ticket{display:flex;border:var(--rule) solid var(--line);border-radius:var(--radius);background:var(--card);position:relative}
.ticket .l{padding:10px 12px;flex:1}
.ticket .r{width:92px;border-left:2px dashed var(--line);padding:10px 8px;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center}
.ticket:before,.ticket:after{content:"";position:absolute;right:83px;width:16px;height:16px;border-radius:50%;background:var(--bg);border:var(--rule) solid var(--line)}
.ticket:before{top:-9px} .ticket:after{bottom:-9px}
.stamp{border:2px solid var(--warn);color:var(--warn);font:800 11px/1.1 var(--font-head);text-transform:uppercase;padding:4px 6px;transform:rotate(-6deg);border-radius:var(--radius)}
.days{font:800 30px/1 var(--font-num);color:var(--warn)}
/* Tabellen-Zeilen */
.tr{display:flex;gap:10px;align-items:center;padding:10px 0;border-top:1px solid var(--hair)}
.tr:first-child{border-top:var(--rule) solid var(--line)}
.dcol{width:34px;font:600 12px/1.1 var(--font-num);text-transform:uppercase}
.nm{font:700 15px/1.2 var(--font)}
.svc{font:700 10px/1 var(--font-num);border:1.5px solid var(--line);padding:3px 4px;border-radius:2px;letter-spacing:.04em}
/* Stationen-Strich statt Fortschrittsring */
.st{display:flex;gap:3px;margin-top:5px}
.st i{height:5px;flex:1;background:var(--hair)} .st i.on{background:var(--ac)}
.route{display:flex;align-items:flex-start;margin:8px 0 4px}
.route .s{flex:1;text-align:center;position:relative;font:600 9.5px/1.15 var(--font)}
.route .s:before{content:"";display:block;width:14px;height:14px;margin:0 auto 6px;border:var(--rule) solid var(--line);background:var(--bg);position:relative;z-index:1}
.route .s.on:before{background:var(--ac);border-color:var(--ac)}
.route .s:after{content:"";position:absolute;top:7px;left:-50%;width:100%;height:2px;background:var(--hair)}
.route .s.on:after{background:var(--ac)} .route .s:first-child:after{display:none}
/* Knöpfe */
.btn{display:flex;align-items:center;justify-content:center;gap:8px;height:52px;border-radius:var(--radius);font:800 15px var(--font-head);
 font-stretch:var(--head-stretch);letter-spacing:0;background:var(--ac);color:var(--onac);text-align:center;padding:0 12px}
.btn.o{background:transparent;color:var(--ink);border:var(--rule) solid var(--line)}
.btn.a{background:var(--ac);color:var(--onac)}
/* Menüleiste: flach, Beschriftung immer, eckiges Plus */
.tab{position:absolute;left:0;right:0;bottom:0;height:86px;border-top:var(--rule) solid var(--line);background:var(--bg);display:flex;padding:8px 6px 0}
.tab .t{flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;font:600 10px var(--font);color:var(--sub)}
.tab .t.on{color:var(--ink)} .tab .t.on .ln{background:var(--ac)}
.tab .ln{width:22px;height:3px;background:transparent;margin-bottom:3px}
.tab .plus{width:52px;height:44px;background:var(--ac);color:var(--onac);border-radius:var(--radius);display:flex;align-items:center;justify-content:center;
 font:400 30px/1 var(--font);margin:0 6px}
.ic{width:22px;height:22px;fill:none;stroke:currentColor;stroke-width:2;stroke-linecap:square;stroke-linejoin:miter}
/* Lineal für Rücksende-Frist */
.ruler{position:relative;height:30px;margin:8px 0 2px;border-bottom:var(--rule) solid var(--line);
 background:repeating-linear-gradient(90deg,var(--line) 0 1px,transparent 1px calc(100% / 30)) bottom/100% 8px no-repeat}
.ruler .f{position:absolute;bottom:0;left:0;height:8px;background:var(--ac);opacity:.35}
.ruler .now{position:absolute;bottom:-4px;width:2px;height:30px;background:var(--warn)}
.ruler .now b{position:absolute;top:-2px;left:5px;font:700 10px var(--font-num);color:var(--warn);white-space:nowrap}
.cam{height:300px;background:#1a1a1a;position:relative;overflow:hidden}
.cam .lbl{position:absolute;left:46px;right:46px;top:70px;height:150px;background:#f3f3f3;border-radius:2px;padding:12px;color:#111;font:600 10px var(--font-num)}
.cam .lbl .bc{height:46px;margin-top:10px;background:repeating-linear-gradient(90deg,#111 0 2px,transparent 2px 4px,#111 4px 5px,transparent 5px 8px)}
.cam .fr{position:absolute;left:30px;right:30px;top:150px;height:56px;border:3px solid var(--ac)}
.cam .hint{position:absolute;left:0;right:0;bottom:14px;text-align:center;color:#fff;font:600 13px var(--font)}
.inp{border:var(--rule) solid var(--line);border-radius:var(--radius);padding:10px 12px;font:600 20px var(--font-num);letter-spacing:.04em;display:flex;align-items:center}
.chip{font:700 11px var(--font-num);text-transform:uppercase;border:1.5px solid var(--line);padding:5px 7px;border-radius:var(--radius)}
.kv{display:flex;justify-content:space-between;padding:12px 0;border-top:1px solid var(--hair);font:500 15px var(--font)}
.kv:first-child{border-top:var(--rule) solid var(--line)}
.kv span:last-child{color:var(--sub);font-family:var(--font-num);font-size:13px}
.ev{display:flex;gap:12px;padding:8px 0;border-top:1px solid var(--hair);font-size:14px}
.ev .tm{width:74px;font:500 12px/1.3 var(--font-num);color:var(--sub)}
"""


def ic(d):
    return f'<svg class="ic" viewBox="0 0 24 24"><path d="{d}"/></svg>'


IC = {"box": "M21 8 12 3 3 8v8l9 5 9-5V8z M3 8l9 5 9-5 M12 13v8", "pin": "M12 21s-7-6.2-7-11a7 7 0 0 1 14 0c0 4.8-7 11-7 11z",
      "ret": "M9 14 4 9l5-5 M4 9h10a6 6 0 0 1 0 12h-3", "user": "M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8z M4 21a8 8 0 0 1 16 0",
      "back": "M15 6l-6 6 6 6", "copy": "M9 9h11v11H9z M5 15H4V4h11v1", "ext": "M14 4h6v6 M20 4l-9 9 M18 14v5H5V6h5"}


def sb():
    return '<div class="sb"><b>9:41</b><span class="num">●●● ▮</span></div>'


def tab(active):
    items = [("box", "Sendungen"), ("pin", "Abholen"), None, ("ret", "Retouren"), ("user", "Ich")]
    out = []
    for i, t in enumerate(items):
        if t is None:
            out.append('<div class="plus">＋</div>')
        else:
            out.append(f'<div class="t{" on" if i == active else ""}"><span class="ln"></span>{ic(IC[t[0]])}{t[1]}</div>')
    return f'<div class="tab">{"".join(out)}</div>'


def phone(inner, bar=""):
    return f'<div class="ph"><div class="edge"></div>{sb()}{inner}{bar}</div>'


# ------------------------------------------------------------------------------------------------------------------
# Platz 1 je Bildschirm
# ------------------------------------------------------------------------------------------------------------------
def start():
    days = [("Mo", []), ("Di", [("Jacke", "")]), ("Mi", [("Waage", ""), ("Hülle", "p")]), ("Do", []),
            ("Fr", [("Sneaker", ""), ("Schloss", "")]), ("Sa", [("Buch", "")]), ("So", [])]
    band = "".join(f'<div class="d{" t" if n == "Mi" else ""}"><b>{n}</b>' + "".join(f'<em class="{c}">{x}</em>' for x, c in it) + "</div>"
                   for n, it in days)
    rows = [("Fr", "Sneaker", "DHL", "In Zustellung ab Zentrum", 4), ("Fr", "Fahrradschloss", "GLS", "Im Paketzentrum Hamm", 3),
            ("Sa", "Buch „Der Leuchtturm“", "HER", "Daten übermittelt", 1), ("Di", "Winterjacke", "DPD", "Zugestellt? Bitte bestätigen", 5)]
    tr = "".join(f'<div class="tr"><div class="dcol">{d}</div><div class="grow"><div class="nm">{n}</div>'
                 f'<div class="sub" style="font-size:12.5px">{s}</div><div class="st">' +
                 "".join(f'<i class="{"on" if k < p else ""}"></i>' for k in range(5)) +
                 f'</div></div><span class="svc">{c}</span></div>' for d, n, c, s, p in rows)
    inner = (f'<div class="pad"><div class="meta">Mittwoch · 16. Dezember</div><div class="h1">2 kommen heute,<br>1 liegt bereit.</div>'
             f'<div class="band">{band}</div>'
             f'<div class="h2">Abholen <i>1 Schein</i></div>'
             f'<div class="ticket"><div class="l"><div class="lab">Abholcode · Packstation 112</div><div class="big">48 12 07</div>'
             f'<div class="sub" style="font-size:12px;margin-top:4px">Handyhülle · DHL · Hauptstr. 4</div></div>'
             f'<div class="r"><div class="days">3</div><div class="lab" style="color:var(--warn)">Tage Frist</div></div></div>'
             f'<div class="h2">Unterwegs <i>nach Ankunft</i></div>{tr}</div>')
    return phone(inner, tab(0))


def add():
    inner = (f'<div class="cam"><div class="lbl">AN: M. MUSTER · HAUPTSTR. 4<br>GEWICHT 1,2 KG<div class="bc"></div>'
             f'<div style="margin-top:6px">00340434161094042557</div></div><div class="fr"></div>'
             f'<div class="hint">Strichcode ins Feld halten</div></div>'
             f'<div class="pad" style="margin-top:14px"><div class="lab">Sendungsnummer</div>'
             f'<div class="inp" style="margin-top:6px"><span class="grow">0034 0434 1610 9404 2557</span><span class="chip">Einfügen</span></div>'
             f'<div class="row" style="margin-top:10px"><span class="stamp" style="border-color:var(--ok);color:var(--ok)">Erkannt: DHL</span>'
             f'<span class="sub" style="font-size:12.5px">am Nummernmuster, ohne Abfrage</span></div>'
             f'<div class="lab" style="margin-top:16px">Was ist drin? (freiwillig)</div>'
             f'<div class="inp" style="margin-top:6px;font:500 17px var(--font)">Sneaker</div>'
             f'<div class="row" style="margin-top:10px;gap:6px"><span class="chip">Rücksendung möglich</span><span class="chip">Abholen</span></div>'
             f'<div class="btn a" style="margin-top:18px">Paket eintragen</div></div>')
    return phone(inner)


def detail():
    evs = [("Mi 07:12", "In Zustellung – das Fahrzeug ist unterwegs"), ("Di 22:40", "Im Zustellzentrum Hamm angekommen"),
           ("Di 14:05", "Im Paketzentrum Bochum bearbeitet"), ("Mo 18:31", "Vom Händler eingeliefert")]
    ev = "".join(f'<div class="ev"><div class="tm">{t}</div><div class="grow">{x}</div></div>' for t, x in evs)
    inner = (f'<div class="pad"><div class="row meta">{ic(IC["back"])}<span>Sendungen</span></div>'
             f'<div class="h1" style="margin-top:12px">Sneaker</div>'
             f'<div class="box" style="padding:12px"><div class="row"><div class="grow"><div class="lab">Sendungsnummer · DHL</div>'
             f'<div class="num" style="font:600 17px var(--font-num);margin-top:4px">0034 0434 1610 9404 2557</div></div>{ic(IC["copy"])}</div>'
             f'<div style="border-top:1px solid var(--hair);margin:10px -12px 8px"></div>'
             f'<div class="row"><div class="grow"><div class="lab">Erwartet</div><div style="font:800 22px var(--font-head);font-stretch:var(--head-stretch)">heute, bis 18 Uhr</div></div>'
             f'<span class="stamp" style="border-color:var(--ac);color:var(--ac)">Im Wagen</span></div></div>'
             f'<div class="route"><div class="s on">Ein-<br>geliefert</div><div class="s on">Zentrum</div><div class="s on">Zustell-<br>basis</div>'
             f'<div class="s on">Im Wagen</div><div class="s">Da</div></div>'
             f'<div class="h2">Fahrplan <i>Stand 07:12 · per Fingertipp</i></div>{ev}'
             f'<div class="btn" style="margin-top:14px">Paket ist angekommen</div>'
             f'<div class="btn o" style="margin-top:8px">{ic(IC["ext"])}Beim Paketdienst ansehen</div></div>')
    return phone(inner)


def pickup():
    def t(code, ort, was, d, urgent):
        col = "var(--warn)" if urgent else "var(--ink)"
        return (f'<div class="ticket" style="margin-bottom:14px"><div class="l"><div class="lab">{ort}</div>'
                f'<div class="big" style="font-size:36px;margin:6px 0">{code}</div><div class="sub" style="font-size:12.5px">{was}</div></div>'
                f'<div class="r"><div class="days" style="color:{col}">{d}</div><div class="lab" style="color:{col}">Tage Frist</div></div></div>')
    inner = (f'<div class="pad"><div class="meta">Abholen · 3 Scheine</div><div class="h1">Zeigen, scannen,<br>mitnehmen.</div>'
             + t("48 12 07", "Packstation 112 · Hauptstr. 4", "Handyhülle · DHL", 3, True)
             + t("K7-2291", "Paketshop Kiosk Ruhr · Marktpl. 2", "Kopfhörer · Hermes", 6, False)
             + t("PIN 5530", "DPD Pickup · Tankstelle Süd", "Ladekabel · DPD", 9, False)
             + '<div class="sub" style="font-size:12.5px">Hell drehen: Code wird beim Antippen groß und die Bildschirmhelligkeit geht hoch.</div></div>')
    return phone(inner, tab(1))


def returns():
    def r(what, shop, money, day, total, state):
        pct = day / total * 100
        return (f'<div style="padding:12px 0;border-top:1px solid var(--hair)"><div class="row"><div class="grow"><div class="nm">{what}</div>'
                f'<div class="sub" style="font-size:12.5px">{shop} · {state}</div></div><div class="num" style="font:700 20px var(--font-num)">{money}</div></div>'
                f'<div class="ruler"><div class="f" style="width:{pct}%"></div><div class="now" style="left:{pct}%"><b style="{"left:auto;right:5px" if pct > 70 else ""}">noch {total - day} T.</b></div></div>'
                f'<div class="row lab" style="justify-content:space-between"><span>gekauft</span><span>Frist {total} Tage</span></div></div>')
    inner = (f'<div class="pad"><div class="meta">Rücksendungen · Geld offen</div>'
             f'<div style="display:flex;align-items:baseline;gap:10px;margin:6px 0 12px"><span style="font:900 54px/1 var(--font-num)">139,80</span>'
             f'<span style="font:800 18px var(--font-head)">€ stehen aus</span></div>'
             + r("Winterjacke", "Zalando", "89,90", 22, 30, "zurückgeschickt, Geld fehlt")
             + r("Küchenwaage", "Amazon", "24,95", 11, 30, "noch nicht verschickt")
             + r("Hemd", "Otto", "24,95", 12, 14, "Etikett gedruckt")
             + '<div class="btn o" style="margin-top:14px">＋ Rücksendung eintragen</div></div>')
    return phone(inner, tab(3))


def profile():
    kv = [("Sprache", "Wie das iPhone"), ("Benachrichtigungen", "Abholfrist, Ankunft"), ("Paketdienste", "9 erkannt"),
          ("Datenblatt", "Was das Handy verlässt"), ("Daten sichern", "Datei exportieren"), ("Hilfe und Kontakt", "")]
    rows = "".join(f'<div class="kv"><span>{a}</span><span>{b}</span></div>' for a, b in kv)
    inner = (f'<div class="pad"><div class="meta">Ich</div><div class="h1">Ihr Lotse</div>'
             f'<div class="box" style="padding:12px;display:flex;gap:12px;align-items:center;margin-bottom:14px">'
             f'<div class="grow"><div class="lab">Plan</div><div style="font:800 20px var(--font-head);font-stretch:var(--head-stretch)">Gratis · 4 von 5 Paketen</div>'
             f'<div class="st" style="margin-top:8px"><i class="on"></i><i class="on"></i><i class="on"></i><i class="on"></i><i></i></div></div>'
             f'<div class="chip">Plus</div></div>{rows}'
             f'<div class="lab" style="margin-top:14px;line-height:1.5">Nur Sendungsnummer und Paketdienst verlassen das Handy – und nur, wenn Sie den Stand abfragen.</div></div>')
    return phone(inner, tab(4))


def welcome():
    inner = (f'<div class="pad" style="padding-top:26px"><div class="meta">Paketlotse</div>'
             f'<div class="h1" style="font-size:46px;margin:14px 0 22px">Jedes Paket.<br>Ein Zettel.</div>'
             f'<div class="band" style="margin-bottom:22px">' + "".join(
                 f'<div class="d{" t" if i == 2 else ""}" style="min-height:84px"><b>{d}</b>{"<em>Paket</em>" if i in (1, 2, 4) else ""}</div>'
                 for i, d in enumerate(["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"])) + '</div>'
             + "".join(f'<div class="tr"><div class="dcol acc" style="font-size:16px">{n}</div><div class="grow nm" style="font-weight:600">{x}</div></div>'
                       for n, x in [("01", "Nummer scannen oder einfügen – der Paketdienst wird erkannt."),
                                    ("02", "Abholcodes und Fristen auf einem Schein."),
                                    ("03", "Rücksendungen bis das Geld zurück ist.")])
             + '<div class="btn a" style="margin-top:22px">Erstes Paket eintragen</div>'
             f'<div class="lab" style="text-align:center;margin-top:12px">Ohne Konto · Daten bleiben auf dem Handy</div></div>')
    return phone(inner)


def menu():
    """Bildschirm „Menüleiste“: Startbereich leer, Leiste mit Beschriftung und eckigem Plus, Plus geöffnet."""
    inner = (f'<div class="pad"><div class="meta">Menüleiste · Plus geöffnet</div><div class="h1">Was kommt dazu?</div>'
             + "".join(f'<div class="tr"><div class="dcol acc">{k}</div><div class="grow"><div class="nm">{a}</div>'
                       f'<div class="sub" style="font-size:12.5px">{b}</div></div></div>'
                       for k, a, b in [("SCAN", "Etikett scannen", "Kamera liest die Nummer, nichts wird gespeichert"),
                                       ("TEXT", "Nummer einfügen", "aus der Versand-Mail kopiert"),
                                       ("RÜCK", "Rücksendung", "Frist und Betrag merken"),
                                       ("CODE", "Abholschein", "Code aus der Benachrichtigung")])
             + '</div>')
    return phone(inner, tab(2))


SCREENS = [("start", "Sendungen (Start)", start), ("add", "Hinzufügen", add), ("detail", "Sendung", detail),
           ("pickup", "Abholen", pickup), ("returns", "Rücksendungen", returns), ("profile", "Ich", profile),
           ("welcome", "Einstieg", welcome), ("menu", "Menüleiste", menu)]


def vars_css(s):
    return ";".join(f"{k}:{v}" for k, v in s["vars"].items())


def font_links():
    return "".join(f'<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family={s["fonts"]}&display=swap">' for s in STILE)


def single(stil, sid, fn):
    return (f'<!doctype html><html><head><meta charset="utf-8">{font_links()}<style>{CSS}body{{margin:0}}</style></head>'
            f'<body><div style="{vars_css(stil)}">{fn()}</div></body></html>')


def page():
    btns = "".join(f'<button data-s="{i}" class="sbtn">{s["name"]}{" · Empfehlung" if s["marke"] else ""}</button>' for i, s in enumerate(STILE))
    info = "".join(f'<div class="sinfo" data-i="{i}"><b>{s["name"]}</b> – {s["text"]}<br><small>Inspiration: {s["inspiration"]}</small></div>'
                   for i, s in enumerate(STILE))
    phones = "".join(f'<figure><figcaption>{n}</figcaption>{fn()}</figure>' for _, n, fn in SCREENS)
    js = ("const S=" + json.dumps([s["vars"] for s in STILE]) + ";function set(i){const w=document.getElementById('w');"
          "for(const[k,v]of Object.entries(S[i]))w.style.setProperty(k,v);document.querySelectorAll('.sinfo').forEach(e=>e.hidden=e.dataset.i!=i);"
          "document.querySelectorAll('.sbtn').forEach(b=>b.classList.toggle('on',b.dataset.s==i))}"
          "document.querySelectorAll('.sbtn').forEach(b=>b.onclick=()=>set(+b.dataset.s));set(0);")
    return (f'<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
            f'<title>Paketlotse Entwürfe Runde 2</title>{font_links()}<style>{CSS}'
            'body{margin:0;background:#E9E9EE;font-family:system-ui;padding:16px}h1{font-size:22px}'
            '.sbtn{margin:4px;padding:8px 12px;border:1px solid #333;background:#fff;border-radius:4px}.sbtn.on{background:#111;color:#fff}'
            '.sinfo{max-width:900px;margin:8px 0 16px}#w{display:flex;flex-wrap:wrap;gap:20px}figure{margin:0}'
            'figcaption{font:600 13px system-ui;margin-bottom:6px}.ph{box-shadow:0 0 0 1px #0003}</style></head><body>'
            '<h1>Paketlotse · Platz 1 je Bildschirm (Runde 2) in 5 eigenen Grundstilen</h1>'
            '<p>Stil anklicken: alle Bildschirme färben sich um. Marktführer-Nachzeichnung und frühere Varianten: ../auswahl.html. '
            'Bewertung: bewertung.md, Abstimmung mit Astra: abstimmung.md.</p>'
            f'{btns}{info}<div id="w">{phones}</div><script>{js}</script></body></html>')


def main():
    os.makedirs(os.path.join(HERE, "screens"), exist_ok=True)
    with open(os.path.join(HERE, "index.html"), "w", encoding="utf-8") as f:
        f.write(page())
    for s in STILE:
        for sid, _, fn in SCREENS:
            with open(os.path.join(HERE, "screens", f'{s["id"]}-{sid}.html'), "w", encoding="utf-8") as f:
                f.write(single(s, sid, fn))
    print("ok", len(STILE) * len(SCREENS), "Bildschirme")


if __name__ == "__main__":
    main()
