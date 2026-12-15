# Gradino Entwürfe v2 (Projektstandard Design 14.12. 23:25: hell, leicht, Vorbild Cal AI).
# Erzeugt auswahl.html (alle Stile umschaltbar) und seiten/<stil>/<bildschirm>-<variante>.html zum Rendern.
# Aufruf: python3 bauen_v2.py
import json, pathlib
H = pathlib.Path(__file__).resolve().parent.parent

STILE = [
 dict(id="A", name="Stufenlicht", marke="empfehlung",
  inspiration="Das Stufen-G des App-Symbols: fünf Belichtungsstufen, eine davon gelb markiert",
  text="Weiß, kühlgraue Flächen, Laborcyan als einziger Akzent (Hauptknopf, Markierungen, Tönung hellcyan), Gelb nur als kleiner Balken für die gewählte Stufe. SF Pro, große Zahlen leicht, Radius 20, feine Linien.",
  vars={"--bg":"#FFFFFF","--card":"#F6F7F9","--fg":"#0E1116","--mute":"#6B7280","--ac":"#0A7EAA","--ton":"#E6F4FA","--line":"#ECEDF0","--gelb":"#FFD21F","--knopf":"#0A7EAA"}),
 dict(id="B", name="Magentaprobe", marke="",
  inspiration="Der Magenta-Filter im Farbmischkopf: die eine Farbe, die Grünstich und Blaustich ausgleicht",
  text="Kühles Hellgrau als Grund, weiße Karten, Druck-Magenta als Akzent, Tönung zartrosa nur hinter gewählten Dingen. SF Pro, Radius 22, sehr leichte Schatten.",
  vars={"--bg":"#F6F7F9","--card":"#FFFFFF","--fg":"#111114","--mute":"#6B7280","--ac":"#C8146F","--ton":"#FCE8F1","--line":"#E9EAEE","--gelb":"#C8146F","--knopf":"#C8146F"}),
 dict(id="C", name="Graukeil", marke="",
  inspiration="Der Graukeil aus der Fotografie: Schwarz bis Weiß in gleichen Stufen",
  text="Weiß, fast monochrom (Grafit), Stufen in Grautönen, einziger Farbtupfer Probegelb für die gewählte Stufe. SF Pro, Radius 16, Haarlinien statt Schatten.",
  vars={"--bg":"#FFFFFF","--card":"#F5F6F7","--fg":"#16171A","--mute":"#6E717A","--ac":"#16171A","--ton":"#F0F1F3","--line":"#E7E8EB","--gelb":"#F5C400","--knopf":"#16171A"}),
]

B = ("font-family:var(--font);background:var(--bg);color:var(--fg);width:390px;height:844px;overflow:hidden;position:relative;"
     "box-sizing:border-box;font-size:16px;letter-spacing:-.01em")

def foto(h=260, schief=True, dunkel=False, extra="", r=0, hell=0.0):
    """Einfache Strandszene als Foto-Platzhalter (Horizont schief, Person im Gegenlicht)."""
    t = "-2.4" if schief else "0"
    sky1, sky2 = ("#8DA6B6", "#C9B8A6") if dunkel else ("#A9C7DA", "#F1D9BF")
    sea = "#3A5868" if dunkel else "#4E7D93"
    sand = "#8D7B66" if dunkel else "#D8C3A0"
    pers = "#232A2F" if dunkel else "#5C4A3E"
    ov = f'<rect width="390" height="{h}" fill="{"#000" if hell<0 else "#fff"}" opacity="{abs(hell)}"/>' if hell else ""
    return (f'<svg viewBox="0 0 390 {h}" width="100%" height="{h}" preserveAspectRatio="xMidYMid slice" style="display:block;border-radius:{r}px">'
            f'<defs><linearGradient id="s{h}{t}{int(dunkel)}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{sky1}"/><stop offset="1" stop-color="{sky2}"/></linearGradient></defs>'
            f'<rect width="390" height="{h}" fill="url(#s{h}{t}{int(dunkel)})"/>'
            f'<g transform="rotate({t} 195 {h*0.55:.0f})"><rect x="-60" y="{h*0.55:.0f}" width="510" height="{h}" fill="{sea}"/>'
            f'<rect x="-60" y="{h*0.78:.0f}" width="510" height="{h}" fill="{sand}"/></g>'
            f'<circle cx="300" cy="{h*0.32:.0f}" r="{h*0.07:.0f}" fill="#FFF3D6" opacity=".9"/>'
            f'<ellipse cx="133" cy="{h*0.47:.0f}" rx="{h*0.045:.0f}" ry="{h*0.055:.0f}" fill="{pers}"/>'
            f'<rect x="{133-h*0.06:.0f}" y="{h*0.52:.0f}" width="{h*0.12:.0f}" height="{h*0.3:.0f}" rx="{h*0.04:.0f}" fill="{pers}"/>{ov}{extra}</svg>')

def marken(h):
    """Befund-Markierungen: gestrichelte Horizontlinie und Kreis um die Person, mit Nummern."""
    return (f'<line x1="14" y1="{h*0.62:.0f}" x2="376" y2="{h*0.47:.0f}" stroke="var(--ac)" stroke-width="2.5" stroke-dasharray="7 6"/>'
            f'<circle cx="133" cy="{h*0.6:.0f}" r="{h*0.2:.0f}" fill="none" stroke="#fff" stroke-width="2.5"/>'
            f'<circle cx="30" cy="{h*0.56:.0f}" r="12" fill="var(--ac)"/><text x="30" y="{h*0.56+5:.0f}" text-anchor="middle" font-size="14" font-weight="600" fill="#fff">1</text>'
            f'<circle cx="{133+h*0.17:.0f}" cy="{h*0.44:.0f}" r="12" fill="#fff"/><text x="{133+h*0.17:.0f}" y="{h*0.44+5:.0f}" text-anchor="middle" font-size="14" font-weight="600" fill="#111">2</text>')

def stufen(n=5, h=44, akt=3, r=12, beschr=True):
    """Probestreifen (Markenzeichen): 5 Stufen −1 … +1, gewählte Stufe mit gelbem Balken."""
    werte = [.48, .3, .14, 0, -.22]; namen = ["−1", "−½", "0", "+½", "+1"]
    s = ""
    for i in range(n):
        o = werte[i]; c = "#000" if o > 0 else "#fff"
        rr = f"border-radius:{r}px 0 0 {r}px;" if i == 0 else (f"border-radius:0 {r}px {r}px 0;" if i == n-1 else "")
        bal = '<div style="position:absolute;left:8px;right:8px;bottom:6px;height:4px;border-radius:2px;background:var(--gelb)"></div>' if i == akt else ""
        lab = f'<div style="position:absolute;top:6px;left:0;right:0;text-align:center;font:500 13px var(--zahl);color:#fff;text-shadow:0 1px 2px rgba(0,0,0,.45)">{namen[i]}</div>' if beschr else ""
        s += f'<div style="flex:1;position:relative;height:{h}px;{rr}overflow:hidden;background:{"transparent" if h>200 else "#8C9AA3"}"><div style="position:absolute;inset:0;background:{c};opacity:{abs(o)}"></div>{lab}{bal}</div>'
    return s

def leiste(akt, namen=("Licht", "Serien", "Archiv", "Profil")):
    sym = ["M12 3v3M12 18v3M3 12h3M18 12h3M12 8a4 4 0 1 0 0 8a4 4 0 1 0 0-8", "M4 6h16v12H4zM8 6v12M16 6v12",
           "M4 5h16v4H4zM5 9v10h14V9M10 13h4", "M12 12a4 4 0 1 0 0-8a4 4 0 1 0 0 8M4 21c1-4 4-6 8-6s7 2 8 6"]
    s = "".join(f'<div style="flex:1;text-align:center;font-size:11px;font-weight:500;color:{"var(--fg)" if i==akt else "#9CA3AF"}">'
                f'<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" style="display:block;margin:0 auto 2px"><path d="{sym[i]}"/></svg>{n}</div>'
                for i, n in enumerate(namen))
    return f'<div style="position:absolute;bottom:0;left:0;right:0;display:flex;background:var(--bg);border-top:1px solid var(--line);padding:8px 0 26px">{s}</div>'

def knopf(t, unten=100, farbe="var(--knopf)", text="#fff"):
    return (f'<div style="position:absolute;left:20px;right:20px;bottom:{unten}px;background:{farbe};color:{text};height:56px;border-radius:28px;'
            f'display:flex;align-items:center;justify-content:center;font-weight:600;font-size:17px">{t}</div>')

def kopf(t, sub="", oben=58):
    u = f'<div style="color:var(--mute);margin-top:4px;font-size:15px">{sub}</div>' if sub else ""
    return f'<div style="padding:{oben}px 20px 14px"><div style="font:600 30px/1.1 var(--font);letter-spacing:-.02em">{t}</div>{u}</div>'

def zeile(nr, t, w, wert, farbe="var(--ac)", knopf_t=""):
    k = (f'<span style="background:var(--ton);color:var(--ac);padding:8px 14px;border-radius:18px;font-size:14px;font-weight:600">{knopf_t}</span>'
         if knopf_t else f'<span style="font:400 17px var(--zahl);color:var(--mute)">{wert}</span>')
    n = (f'<span style="width:26px;height:26px;border-radius:13px;background:{farbe};color:#fff;font-size:13px;font-weight:600;display:flex;align-items:center;justify-content:center;flex:none">{nr}</span>'
         if nr else '<span style="width:26px;height:26px;border-radius:13px;border:1.5px solid var(--line);flex:none"></span>')
    return (f'<div style="display:flex;align-items:center;gap:12px;padding:13px 0;border-bottom:1px solid var(--line)">{n}'
            f'<div style="flex:1"><div style="font-weight:500">{t}</div><div style="color:var(--mute);font-size:14px;margin-top:2px">{w}</div></div>{k}</div>')

BS = []
# ---------- 1 Start
BS.append(("1 Start", [
 dict(id="1", name="So macht es der Marktführer (CapCut)", marke="marktfuehrer", text="Nachzeichnung: Plus-Kachel „Neues Projekt“, Reihe Schnellwerkzeuge, Projektliste, Pro-Knopf oben. Wird nie gebaut.",
  html=f'<div style="{B}"><div style="padding:56px 20px 0;display:flex;justify-content:space-between;font-weight:600"><span>Bearbeiten</span><span style="background:var(--fg);color:var(--bg);padding:3px 12px;border-radius:12px;font-size:13px">PRO</span></div>'
  f'<div style="margin:16px 20px;height:110px;background:var(--card);border-radius:16px;display:flex;align-items:center;justify-content:center;font-size:18px;font-weight:600">＋ Neues Projekt</div><div style="display:flex;gap:10px;padding:0 20px">'
  + "".join(f'<div style="flex:1;text-align:center;font-size:11px"><div style="height:44px;background:var(--card);border-radius:12px;margin-bottom:4px"></div>{w}</div>' for w in ["Autocut", "Retusche", "Teleprompter", "Hintergrund"])
  + '</div><div style="padding:20px 20px 6px;font-weight:600">Projekte</div>'
  + "".join(f'<div style="display:flex;gap:12px;padding:6px 20px"><div style="width:64px;height:64px;background:var(--card);border-radius:10px"></div><div><div>Projekt {i}</div><div style="color:var(--mute);font-size:13px">00:{14+i} · 12.12.</div></div></div>' for i in range(1, 4))
  + leiste(0, ("Bearbeiten", "Vorlagen", "Posteingang", "Ich")) + '</div>'),
 dict(id="2", name="Befund-Karte", marke="empfehlung", text="Das zuletzt aufgenommene Foto steht schon geprüft da: Markierungen im Bild, Probestreifen darunter, drei Befunde als ruhige Liste, ein Knopf „Alles richten“. Anders als CapCut: Hauptelement Befund statt Projektliste.",
  html=f'<div style="{B}">{kopf("Gradino", "Letztes Foto · heute 16:42")}<div style="margin:0 20px;border-radius:20px;overflow:hidden">{foto(250, True, True, marken(250))}</div>'
  f'<div style="display:flex;margin:10px 20px 0;gap:2px">{stufen(5, 30, 3, 10, False)}</div>'
  f'<div style="margin:16px 20px 0;display:flex;align-items:baseline;gap:8px"><span style="font:300 44px/1 var(--zahl);letter-spacing:-.03em">3</span><span style="color:var(--mute)">Dinge lassen sich verbessern</span></div>'
  f'<div style="margin:4px 20px 0">' + zeile("1", "Horizont schief", "2,4° nach rechts", "2,4°") + zeile("2", "Person im Schatten", "zu dunkel", "−1,3", "#111") + '</div>'
  + knopf("Alles richten", 96) + leiste(0) + '</div>'),
 dict(id="3", name="Ein Knopf", marke="", text="Fast leer: großer runder Knopf „Foto prüfen“, darunter die letzte Reparatur als Vorher/Nachher. Anders: kein Raster, kein Plus.",
  html=f'<div style="{B}">{kopf("Was stimmt nicht?", "Foto wählen – Gradino prüft Licht, Horizont, Farbe, Schärfe.")}'
  f'<div style="margin:36px auto 0;width:200px;height:200px;border-radius:50%;background:var(--ton);display:flex;align-items:center;justify-content:center"><div style="width:150px;height:150px;border-radius:50%;background:var(--knopf);color:#fff;display:flex;align-items:center;justify-content:center;font-weight:600;font-size:18px">Foto prüfen</div></div>'
  f'<div style="margin:44px 20px 8px;color:var(--mute);font-size:14px">Zuletzt gerichtet</div><div style="margin:0 20px;display:flex;border-radius:18px;overflow:hidden;gap:2px"><div style="flex:1">{foto(130, True, True)}</div><div style="flex:1">{foto(130, False, False)}</div></div>'
  + leiste(0) + '</div>'),
 dict(id="4", name="Offene Fotos", marke="", text="Liste der neuen Fotos mit Befund, nach Wichtigkeit sortiert, je Zeile ein kleiner Probestreifen. Anders: Befund-Liste statt Projekte.",
  html=f'<div style="{B}">{kopf("Neue Fotos", "7 von 12 lassen sich verbessern")}<div style="margin:0 20px">'
  + "".join(f'<div style="display:flex;gap:14px;align-items:center;padding:10px 0;border-bottom:1px solid var(--line)"><div style="width:64px;height:64px;border-radius:12px;overflow:hidden;flex:none">{foto(64, s, d)}</div><div style="flex:1"><div style="font-weight:500">{t}</div><div style="color:var(--mute);font-size:14px">{w}</div><div style="display:flex;gap:1px;margin-top:6px;width:120px">{stufen(5, 8, a, 4, False)}</div></div><span style="font:300 22px var(--zahl)">{v}</span></div>'
          for t, w, v, a, s, d in [("Strand, 16:42", "zu dunkel, schief", "−1,3", 4, True, True), ("Garten, Mi", "zu dunkel", "−0,8", 3, False, True), ("Hafen", "Horizont schief", "2,4°", 2, True, False), ("Oma, 80.", "etwas zu blau", "warm", 2, False, False), ("Wohnzimmer", "zu dunkel", "−1,6", 4, False, True)])
  + '</div>' + leiste(0) + '</div>'),
]))
# ---------- 2 Befund
BS.append(("2 Befund", [
 dict(id="1", name="So macht es der Marktführer (CapCut)", marke="marktfuehrer", text="Nachzeichnung: Editor mit Vorschau, Zeitleiste, Werkzeugleiste unten, Export oben. Wird nie gebaut.",
  html=f'<div style="{B}"><div style="padding:54px 16px 8px;display:flex;justify-content:space-between"><span>✕</span><span>1080p ▾</span><span style="background:var(--fg);color:var(--bg);padding:3px 12px;border-radius:12px">Export</span></div>{foto(300, True)}'
  f'<div style="padding:10px 0;text-align:center;color:var(--mute);font-size:13px">00:00 / 00:15</div><div style="height:80px;margin:0 0 0 120px;display:flex;gap:2px">' + "".join('<div style="width:56px;background:var(--card);border-radius:6px"></div>' for _ in range(5))
  + '</div><div style="position:absolute;bottom:30px;left:0;right:0;display:flex;justify-content:space-around;font-size:11px">' + "".join(f'<div style="text-align:center"><div style="width:26px;height:26px;margin:0 auto 4px;background:var(--card);border-radius:8px"></div>{w}</div>' for w in ["Bearbeiten", "Audio", "Text", "Effekte", "Filter", "Anpassen"]) + '</div></div>'),
 dict(id="2", name="Befund mit Markierungen", marke="empfehlung", text="Kein Editor, sondern ein Befund: nummerierte Markierungen im Bild, je Punkt eine Zeile mit Messwert und kleinem Knopf, unten „Alles richten“. Anders: Liste statt Zeitleiste.",
  html=f'<div style="{B}"><div style="padding:56px 20px 12px;display:flex;justify-content:space-between;align-items:center"><span style="font-size:22px">‹</span><span style="color:var(--mute);font-size:14px">IMG_4417</span><span style="width:16px"></span></div>'
  f'<div style="margin:0 20px;border-radius:20px;overflow:hidden">{foto(270, True, True, marken(270))}</div><div style="margin:6px 20px 0">'
  + zeile("1", "Horizont 2,4° schief", "Richten schneidet 3 % vom Rand ab", "", "var(--ac)", "Richten")
  + zeile("2", "Person zu dunkel", "Gegenlicht, Gesicht im Schatten", "", "#111", "Aufhellen")
  + zeile("3", "Etwas zu blau", "Abendlicht am Wasser", "", "#9CA3AF", "Wärmer")
  + zeile("", "Schärfe in Ordnung", "kein Verwackeln", "✓") + '</div>' + knopf("Alles richten · 3 Punkte", 34) + '</div>'),
 dict(id="3", name="Nacheinander", marke="", text="Ein Punkt pro Bildschirm, groß erklärt, wischen zum nächsten. Anders: geführter Ablauf statt Werkzeugleiste.",
  html=f'<div style="{B}"><div style="padding:58px 20px 12px;display:flex;gap:6px">' + "".join(f'<div style="flex:1;height:4px;border-radius:2px;background:{"var(--ac)" if i==0 else "var(--line)"}"></div>' for i in range(3))
  + f'</div><div style="margin:8px 20px 0;border-radius:20px;overflow:hidden">{foto(330, True, False, marken(330))}</div><div style="padding:20px"><div style="font:600 28px/1.15 var(--font);letter-spacing:-.02em">Der Horizont kippt um 2,4°.</div>'
  f'<div style="margin-top:10px;color:var(--mute);line-height:1.45">Das Meer läuft nach rechts ab. Gerade richten schneidet 3 % vom Rand ab.</div></div>'
  f'<div style="position:absolute;left:20px;right:20px;bottom:34px;display:flex;gap:10px"><div style="flex:1;height:56px;border-radius:28px;border:1.5px solid var(--line);display:flex;align-items:center;justify-content:center;font-weight:600">Lassen</div><div style="flex:2;height:56px;border-radius:28px;background:var(--knopf);color:#fff;display:flex;align-items:center;justify-content:center;font-weight:600">Gerade richten</div></div></div>'),
 dict(id="4", name="Vorher | Nachher", marke="", text="Bild geteilt: links mit Markierungen, rechts schon gerichtet; darunter die Punkte als Häkchen. Anders: Ergebnis sofort sichtbar.",
  html=f'<div style="{B}">{kopf("Vorher · Nachher")}<div style="margin:0 20px;display:flex;gap:2px;border-radius:20px;overflow:hidden"><div style="flex:1">{foto(300, True, True, marken(300))}</div><div style="flex:1">{foto(300, False, False)}</div></div><div style="margin:8px 20px 0">'
  + "".join(f'<div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:1px solid var(--line)"><span><span style="color:var(--ac)">✓</span>&nbsp; {t}</span><span style="font:400 17px var(--zahl);color:var(--mute)">{v}</span></div>' for t, v in [("Gerade gerichtet", "2,4°"), ("Person aufgehellt", "+1,3"), ("Wärmer", "+600 K")])
  + '</div>' + knopf("In Fotos sichern", 34) + '</div>'),
]))
# ---------- 3 Korrektur
BS.append(("3 Korrektur (Probestreifen)", [
 dict(id="1", name="So macht es der Marktführer (CapCut)", marke="marktfuehrer", text="Nachzeichnung: „Anpassen“ mit Reihe runder Werkzeuge und einem Schieberegler mit Zahl. Wird nie gebaut.",
  html=f'<div style="{B}"><div style="padding-top:54px">{foto(380, False, True)}</div><div style="text-align:center;margin-top:20px;font-weight:600">Helligkeit 12</div><div style="margin:12px 30px;height:3px;background:var(--line);position:relative"><div style="position:absolute;left:56%;top:-9px;width:20px;height:20px;border-radius:50%;background:var(--fg)"></div></div>'
  f'<div style="display:flex;gap:14px;padding:20px;overflow:hidden;font-size:11px">' + "".join(f'<div style="text-align:center"><div style="width:44px;height:44px;border-radius:50%;border:2px solid {"var(--fg)" if i==0 else "var(--line)"};margin-bottom:4px"></div>{w}</div>' for i, w in enumerate(["Helligk.", "Kontrast", "Sättig.", "Belicht.", "Schärfe", "HSL"])) + '</div></div>'),
 dict(id="2", name="Probestreifen über dem Bild", marke="empfehlung", text="Wie in der Dunkelkammer liegen 5 Stufen als Streifen direkt über dem Bild; antippen wählt. Gelber Balken = gewählt. Feinregler nur auf Wunsch. Anders: Stufen statt Schieberegler.",
  html=f'<div style="{B}"><div style="padding:56px 20px 12px;display:flex;justify-content:space-between;align-items:center"><span style="font-size:22px">‹</span><span style="font-weight:600">Aufhellen</span><span style="color:var(--ac);font-weight:600">Fertig</span></div>'
  f'<div style="margin:0 20px;position:relative;border-radius:20px;overflow:hidden">{foto(420, False, True)}<div style="position:absolute;inset:0;display:flex">{stufen(5, 420, 3, 0)}</div></div>'
  f'<div style="padding:18px 20px 0;display:flex;align-items:baseline;gap:10px"><span style="font:300 40px/1 var(--zahl);letter-spacing:-.03em">+½</span><span style="color:var(--mute)">passt am besten</span></div>'
  f'<div style="padding:6px 20px;color:var(--mute);font-size:15px">Gesicht sichtbar, Himmel bleibt erhalten. <span style="color:var(--ac);font-weight:500">Feinregler ›</span></div>'
  + knopf("Übernehmen · weiter zu Punkt 3", 34) + '</div>'),
 dict(id="3", name="Fünf Abzüge", marke="", text="Fünf kleine ganze Bilder untereinander (−1 bis +1), das beste antippen. Anders: Vergleich ganzer Bilder.",
  html=f'<div style="{B}">{kopf("Welche Stufe?")}' + "".join(f'<div style="display:flex;align-items:center;gap:16px;margin:0 20px 10px;padding:6px;border-radius:16px;{"background:var(--ton)" if i==3 else ""}"><div style="width:170px;border-radius:12px;overflow:hidden">{foto(96, False, True, hell=o)}</div><span style="font:300 26px var(--zahl)">{l}</span>{"<span style=margin-left:auto;margin-right:10px;color:var(--ac);font-weight:600>gewählt</span>" if i==3 else ""}</div>' for i, (o, l) in enumerate([(-.45, "−1"), (-.28, "−½"), (-.12, "0"), (0, "+½"), (.22, "+1")])) + '</div>'),
 dict(id="4", name="Streifen unter dem Bild", marke="", text="Großes Bild, darunter eine Reihe aus 5 Stufen-Vorschauen wie Daumennagel-Abzüge; Wert groß. Anders: Stufenleiste statt Werkzeugreihe.",
  html=f'<div style="{B}"><div style="padding:56px 20px 12px;font-weight:600;text-align:center">Aufhellen</div><div style="margin:0 20px;border-radius:20px;overflow:hidden">{foto(440, False, False)}</div>'
  f'<div style="display:flex;gap:6px;margin:16px 20px 0">' + "".join(f'<div style="flex:1;text-align:center"><div style="border-radius:10px;overflow:hidden;{"outline:2px solid var(--ac);outline-offset:2px" if i==3 else ""}">{foto(60, False, True, hell=o)}</div><div style="font:400 14px var(--zahl);margin-top:6px;color:{"var(--fg)" if i==3 else "var(--mute)"}">{l}</div></div>' for i, (o, l) in enumerate([(-.45, "−1"), (-.28, "−½"), (-.12, "0"), (0, "+½"), (.22, "+1")]))
  + '</div>' + knopf("Übernehmen", 34) + '</div>'),
]))
# ---------- 4 Serie
FS = [(True, True, 0), (False, True, 0), (True, False, 1), (False, False, 0), (False, True, 1), (True, True, 0), (False, False, 0), (False, True, 0)]
BS.append(("4 Serie", [
 dict(id="1", name="So macht es der Marktführer (CapCut)", marke="marktfuehrer", text="Nachzeichnung: Vorlagen-Strom mit großen Kacheln und „Vorlage verwenden“. Wird nie gebaut.",
  html=f'<div style="{B}"><div style="padding:56px 20px 10px;font-weight:600">Vorlagen</div><div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;padding:0 20px">' + "".join(f'<div style="border-radius:12px;overflow:hidden">{foto(200, i%2==0, i%3==0)}<div style="font-size:12px;padding:4px 0">Vorlage {i+1} · 1,2 Mio.</div></div>' for i in range(4)) + '</div>' + leiste(1, ("Bearbeiten", "Vorlagen", "Posteingang", "Ich")) + '</div>'),
 dict(id="2", name="Filmstreifen", marke="empfehlung", text="Die ganze Urlaubsreihe als Filmstreifen; je Foto ein Punkt (gerichtet / ansehen). Oben eine große leichte Zahl, unten „19 sichern · 5 ansehen“. Anders: Serie nach Befund gruppiert statt Vorlagen.",
  html=f'<div style="{B}">{kopf("Rügen", "24 Fotos · eine Richtung für alle")}'
  f'<div style="margin:0 20px;display:flex;align-items:baseline;gap:8px"><span style="font:300 52px/1 var(--zahl);letter-spacing:-.03em">19</span><span style="color:var(--mute)">gerichtet</span><span style="margin-left:auto;font:300 28px var(--zahl)">5</span><span style="color:var(--mute)">ansehen</span></div>'
  f'<div style="margin:14px 20px 0;display:grid;grid-template-columns:repeat(4,1fr);gap:6px">'
  + "".join(f'<div style="position:relative;border-radius:10px;overflow:hidden">{foto(84, s, d)}<span style="position:absolute;right:6px;bottom:6px;width:10px;height:10px;border-radius:5px;background:{"var(--gelb)" if a else "#fff"};box-shadow:0 0 0 1.5px rgba(0,0,0,.15)"></span></div>' for s, d, a in FS + FS[:4])
  + f'</div><div style="margin:14px 20px 0;color:var(--mute);font-size:14px;display:flex;gap:16px"><span>○ gerichtet</span><span><span style="color:var(--gelb)">●</span> bitte ansehen</span></div>'
  + knopf("19 sichern · 5 ansehen", 96) + leiste(1) + '</div>'),
 dict(id="3", name="Rezept", marke="", text="Oben ein Rezept (Richtung und Stärke), darunter drei Beispiele vorher/nachher. Anders: Rezept statt Vorlage.",
  html=f'<div style="{B}">{kopf("Rezept für 24 Fotos")}<div style="margin:0 20px;background:var(--card);border-radius:20px;padding:6px 16px">'
  + "".join(f'<div style="display:flex;justify-content:space-between;padding:11px 0;{"border-bottom:1px solid var(--line)" if i<3 else ""}"><span>{a}</span><span style="color:var(--mute)">{b}</span></div>' for i, (a, b) in enumerate([("Licht", "je Bild automatisch"), ("Farbe", "wärmer, Stufe 2"), ("Horizont", "immer gerade"), ("Schatten", "aufhellen")]))
  + '</div>' + "".join(f'<div style="display:flex;margin:10px 20px 0;gap:2px;border-radius:14px;overflow:hidden"><div style="flex:1">{foto(80, True, True)}</div><div style="flex:1">{foto(80, False, False)}</div></div>' for _ in range(3))
  + knopf("Auf alle anwenden", 96) + leiste(1) + '</div>'),
 dict(id="4", name="Liste mit Werten", marke="", text="Tabelle: Foto, Licht, Horizont, Farbe je Zeile. Anders: Zahlen statt Vorlagen.",
  html=f'<div style="{B}">{kopf("Rügen", "24 Fotos")}<div style="margin:0 20px;display:flex;color:var(--mute);font-size:13px;padding-bottom:6px;border-bottom:1px solid var(--line)"><span style="flex:2">Foto</span><span style="flex:1">Licht</span><span style="flex:1">Gerade</span><span style="flex:1">Farbe</span></div>'
  + "".join(f'<div style="margin:0 20px;display:flex;align-items:center;padding:7px 0;border-bottom:1px solid var(--line);font:400 15px var(--zahl)"><span style="flex:2;display:flex;gap:8px;align-items:center"><span style="width:44px;border-radius:6px;overflow:hidden">{foto(30)}</span>{i+1:02d}</span><span style="flex:1">{a}</span><span style="flex:1">{b}</span><span style="flex:1">{c}</span></div>' for i, (a, b, c) in enumerate([("+½", "2,4°", "warm"), ("0", "–", "warm"), ("+1", "1,1°", "–"), ("−½", "–", "warm"), ("+½", "–", "–"), ("0", "0,8°", "warm"), ("+½", "–", "warm")]))
  + knopf("Alle richten", 96) + leiste(1) + '</div>'),
]))
# ---------- 5 Bezahlseite
PREISE = [("Monat", "3,99 €", "monatlich kündbar"), ("Jahr", "24,99 €", "2,08 € im Monat"), ("Für immer", "49,99 €", "einmal zahlen")]
BS.append(("5 Bezahlseite", [
 dict(id="1", name="So macht es der Marktführer (CapCut)", marke="marktfuehrer", text="Nachzeichnung: Werbebild, Vorteile mit Häkchen, Monat/Jahr, „Kostenlos testen“. Wird nie gebaut.",
  html=f'<div style="{B}">{foto(250, False)}<div style="padding:16px 20px;font:700 24px var(--font)">Pro freischalten</div>' + "".join(f'<div style="padding:4px 20px">✓ {w}</div>' for w in ["Alle Effekte und Vorlagen", "Ohne Wasserzeichen", "Mehr Cloudspeicher", "4K-Export"])
  + '<div style="display:flex;gap:10px;padding:16px 20px">' + "".join(f'<div style="flex:1;border:2px solid {"var(--fg)" if i else "var(--line)"};padding:12px;border-radius:14px"><b>{a}</b><div>{b}</div></div>' for i, (a, b) in enumerate([("Monat", "9,99 €"), ("Jahr", "62,99 €")]))
  + '</div>' + knopf("Kostenlos testen", 60) + '</div>'),
 dict(id="2", name="Preiszettel", marke="empfehlung", text="Ehrlich: oben, was gratis bleibt (5 Befunde pro Woche, kein Wasserzeichen), dann drei Preise nebeneinander mit Dauerkauf, Jahr vorausgewählt, Verlängerung und Kündigung klar. Anders: keine Probezeit-Falle, kein Werbebild.",
  html=f'<div style="{B}"><div style="padding:56px 20px 0;text-align:right;color:var(--mute);font-size:22px">✕</div>{kopf("Gradino Voll", "Gratis bleibt: 5 Befunde pro Woche, volle Auflösung, nie ein Wasserzeichen.", 8)}<div style="margin:0 20px">'
  + "".join(f'<div style="display:flex;justify-content:space-between;padding:12px 0;border-bottom:1px solid var(--line)"><span>{a}</span><span style="color:var(--mute)">{b}</span></div>' for a, b in [("Befunde", "unbegrenzt"), ("Serien bis 50 Fotos", "ja"), ("Feinregler", "ja"), ("Wasserzeichen", "nie")])
  + '</div><div style="display:flex;gap:8px;margin:22px 20px 0">'
  + "".join(f'<div style="flex:1;border-radius:18px;padding:14px 10px;{"background:var(--ton);box-shadow:inset 0 0 0 1.5px var(--ac)" if i==1 else "background:var(--card)"}"><div style="font-size:14px;color:var(--mute)">{a}</div><div style="font:400 22px var(--zahl);margin-top:6px;letter-spacing:-.02em">{b}</div><div style="font-size:12px;margin-top:4px;color:var(--mute)">{c}</div></div>' for i, (a, b, c) in enumerate(PREISE))
  + '</div>' + knopf("Jahr nehmen · 24,99 €", 116)
  + '<div style="position:absolute;left:20px;right:20px;bottom:80px;display:flex;justify-content:space-between;font-size:14px;color:var(--mute)"><span>Käufe wiederherstellen</span><span>Gratis weiter</span></div>'
  + '<div style="position:absolute;left:20px;right:20px;bottom:20px;font-size:12px;color:var(--mute);line-height:1.35">Verlängert sich automatisch, bis Sie in den iPhone-Einstellungen kündigen – jederzeit, mindestens 24 Std. vor Ablauf.</div></div>'),
 dict(id="3", name="Vorher-Nachher-Beweis", marke="", text="Zeigt das eigene, gerade gerichtete Foto als Beweis, darunter ein Preis und der Gratis-Weg. Anders: eigenes Foto statt Werbebild.",
  html=f'<div style="{B}"><div style="display:flex;gap:2px;margin:56px 20px 0;border-radius:20px;overflow:hidden"><div style="flex:1">{foto(300, True, True)}</div><div style="flex:1">{foto(300, False, False)}</div></div>'
  f'<div style="padding:22px 20px 0;font:600 26px/1.15 var(--font);letter-spacing:-.02em">Ihre ganze Urlaubsreihe so – in einem Rutsch.</div><div style="padding:8px 20px;color:var(--mute)">Serien bis 50 Fotos mit Gradino Voll. 24,99 € im Jahr.</div>'
  + knopf("Voll freischalten", 70) + '<div style="position:absolute;left:0;right:0;bottom:34px;text-align:center;font-size:14px;color:var(--mute)">Nein danke, einzeln gratis weiter</div></div>'),
 dict(id="4", name="Umschalter Gratis / Voll", marke="", text="Ein Umschalter zeigt, was sich ändert; Preise erst beim Umschalten. Anders: Vergleich statt Werbung.",
  html=f'<div style="{B}">{kopf("Was brauchen Sie?")}<div style="margin:0 20px;display:flex;background:var(--card);border-radius:22px;padding:4px"><div style="flex:1;padding:12px;text-align:center;color:var(--mute)">Gratis</div><div style="flex:1;padding:12px;text-align:center;background:var(--bg);border-radius:18px;font-weight:600;box-shadow:0 2px 8px rgba(0,0,0,.06)">Voll</div></div>'
  + "".join(f'<div style="margin:0 20px;padding:14px 0;border-bottom:1px solid var(--line)"><span style="color:var(--ac)">✓</span>&nbsp; {w}</div>' for w in ["Unbegrenzt Befunde", "Serien bis 50 Fotos", "Feinregler", "Nie ein Wasserzeichen"])
  + '<div style="margin:22px 20px 0;font:300 40px var(--zahl);letter-spacing:-.03em">24,99 € <span style="font-size:17px;color:var(--mute)">im Jahr</span></div>' + knopf("Voll nehmen", 40) + '</div>'),
]))

def seite(html, vars_):
    v = ";".join(f"{k}:{w}" for k, w in vars_.items())
    return (f'<!doctype html><html><head><meta charset="utf-8"><link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap">'
            f'<style>:root{{{v};--font:"SF Pro Text","Inter",system-ui,sans-serif;--zahl:"SF Pro Rounded","Inter",system-ui,sans-serif}}body{{margin:0}}</style></head><body>{html}</body></html>')

def main():
    aus = H / "seiten"
    for s in STILE:
        d = aus / s["id"]; d.mkdir(parents=True, exist_ok=True)
        for t, v in BS:
            for x in v:
                (d / f'{t[0]}-{x["id"]}.html').write_text(seite(x["html"], s["vars"]))
    knoepfe = "".join(f'<button onclick="stil({i})">{s["id"]} {s["name"]}{" ★" if s["marke"] else ""}</button>' for i, s in enumerate(STILE))
    teile = []
    for t, v in BS:
        z = "".join(f'<figure><div class="m {x["marke"]}">{ {"marktfuehrer": "So macht es der Marktführer", "empfehlung": "Empfehlung"}.get(x["marke"], "&nbsp;")}</div><div class="h">{x["html"]}</div><figcaption><b>{x["name"]}</b><br>{x["text"]}</figcaption></figure>' for x in v)
        teile.append(f'<h2>{t}</h2><div class="reihe">{z}</div>')
    js = "const S=" + json.dumps([s["vars"] for s in STILE]) + ";function stil(i){for(const[k,v]of Object.entries(S[i]))document.documentElement.style.setProperty(k,v)}stil(0);"
    html = (f'<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Gradino Entwürfe v2</title>'
            f'<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap"><style>:root{{--font:"SF Pro Text","Inter",system-ui,sans-serif;--zahl:"SF Pro Rounded","Inter",system-ui,sans-serif}}'
            f'body{{margin:0;padding:16px;font:14px system-ui;background:#fff;color:#111}}.reihe{{display:flex;gap:16px;overflow-x:auto}}figure{{margin:0;width:260px;flex:none}}'
            f'.h{{width:390px;height:844px;transform:scale(.66);transform-origin:0 0;margin-bottom:-287px;margin-right:-133px;box-shadow:0 0 0 1px #ddd}}.m{{font-weight:700;height:22px}}.m.marktfuehrer{{color:#B00}}.m.empfehlung{{color:#06A}}button{{margin:4px;padding:8px 12px}}</style></head>'
            f'<body><h1>Gradino – Entwürfe v2 (Projektstandard leicht und modern)</h1><p>Grundstil wählen (färbt alle Bildschirme um), darunter je Bildschirm 4 Entwürfe. „So macht es der Marktführer“ = Nachzeichnung von CapCut, wird nie gebaut.</p><div>{knoepfe}</div>{"".join(teile)}<script>{js}</script></body></html>')
    (H / "auswahl.html").write_text(html)
    (H / "stile.json").write_text(json.dumps(dict(stile=STILE, bildschirme=[dict(titel=t, varianten=[{k: x[k] for k in ("id", "name", "marke", "text")} for x in v]) for t, v in BS]), ensure_ascii=False, indent=1))
    print("ok", sum(len(v) for _, v in BS), "Entwürfe je Stil")

main()
