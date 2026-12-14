# Entwurfsseite nach SOLL.md 14:50/15:00: Grunddesign wählen (CSS-Variablen) + je Bildschirm 5 Varianten.
import pathlib, html
GD = [
 ("pflaume","Pflaume & Rosé","Wie ein Wohnmagazin: warm, wohnlich, edel – passt zu Inspiration und Einrichten, klar anders als das Weiß-Rot des Marktführers.",
  dict(bg="#FBF4F1",card="#FFFFFF",ink="#2A1626",mute="#7A6672",acc="#7A2E63",acc2="#E58C8A",soft="#F6E1DE",on="#FFFFFF",fh="'Fraunces',Georgia,serif",fb="'Inter',system-ui,sans-serif",r="18px")),
 ("kobalt","Galerie-Weiß & Kobalt","Hell und präzise wie ein Architekturbüro: viel Weiß für Fotos, ein kräftiges Blau für Knöpfe – gut bei Tageslicht.",
  dict(bg="#F4F6FB",card="#FFFFFF",ink="#0E1630",mute="#5B6480",acc="#2346D8",acc2="#00B3A4",soft="#E3E9FB",on="#FFFFFF",fh="'Space Grotesk',system-ui,sans-serif",fb="'Inter',system-ui,sans-serif",r="10px")),
 ("abend","Abendlicht","Dunkles Nachtblau mit Bernstein: zum Stöbern am Abend auf dem Sofa, Fotos leuchten darauf.",
  dict(bg="#10141F",card="#1B2232",ink="#F2EEE6",mute="#A3A9B8",acc="#F2A541",acc2="#6C8CFF",soft="#262F44",on="#1A1206",fh="'Fraunces',Georgia,serif",fb="'Inter',system-ui,sans-serif",r="16px")),
 ("sonne","Sonnig & kräftig","Gelb und Schwarz wie ein Heimwerker-Projekt: macht Lust anzupacken, große runde Formen.",
  dict(bg="#FFF9E8",card="#FFFFFF",ink="#141414",mute="#5E5A4E",acc="#141414",acc2="#FFC72C",soft="#FFEDB0",on="#FFFFFF",fh="'Nunito',system-ui,sans-serif",fb="'Nunito',system-ui,sans-serif",r="24px")),
 ("leinen","Leinen & Terrakotta","Der bisherige Vorschlag: ruhig und natürlich, aber erdige Töne haben schon viele Apps der Familie.",
  dict(bg="#F3EDE4",card="#FFFFFF",ink="#1D2326",mute="#5D676B",acc="#B5583A",acc2="#23484F",soft="#EADFD2",on="#FFFFFF",fh="Georgia,serif",fb="'Inter',system-ui,sans-serif",r="16px")),
]
EMPF_GD = "pflaume"
def room(h=150, marks=False):
    m = ''.join(f'<circle cx="{x}" cy="{y}" r="11" fill="var(--acc)"/><text x="{x}" y="{y+4}" text-anchor="middle" font-size="11" fill="var(--on)" font-weight="700">{n}</text>' for n,(x,y) in enumerate([(250,60),(70,100),(40,40),(175,80)],1)) if marks else ''
    return f'''<svg viewBox="0 0 300 {h}" preserveAspectRatio="xMidYMid slice" style="width:100%;height:{h}px;display:block"><rect width="300" height="{h}" fill="var(--soft)"/><rect y="{h*.72}" width="300" height="{h*.28}" fill="var(--acc2)" opacity=".35"/>
<rect x="30" y="{h*.12}" width="62" height="{h*.45}" fill="var(--card)" stroke="var(--mute)" stroke-opacity=".3"/><rect x="240" y="{h*.12}" width="42" height="{h*.6}" fill="var(--mute)" opacity=".35"/>
<rect x="110" y="{h*.5}" width="110" height="{h*.22}" rx="10" fill="var(--acc)" opacity=".85"/><rect x="120" y="{h*.42}" width="90" height="{h*.13}" rx="8" fill="var(--acc)" opacity=".6"/><circle cx="200" cy="{h*.28}" r="12" fill="var(--acc2)"/>{m}</svg>'''
SB = '<div class="sb"><span>9:41</span><span>●●●</span></div>'
def pill(on, labels=("Ideen","Räume","Fahrplan","Profil"), style="b1"):
    ic = ["✦","▦","⚑","◉"]
    items = "".join(f'<div class="t{" on" if i==on else ""}"><b>{ic[i]}</b>{"" if (style=="a2" and i!=on) else l}</div>' for i,l in enumerate(labels))
    return f'<div class="pill {style}">{items}</div><div class="cam {style}">◎</div>'
def tabbar(on, labels=("Werkzeuge","Erstellen","Entdecken","Profil")):
    ic=["▤","＋","◎","◉"]
    return '<div class="tabbar">'+"".join(f'<div class="{"on" if i==on else ""}"><b>{ic[i]}</b>{l}</div>' for i,l in enumerate(labels))+'</div>'
def chip(t,on=False): return f'<span class="chip{" on" if on else ""}">{t}</span>'
STY = ["Skandinavisch","Japandi","Industrial","Landhaus","Modern","Boho","Mid-Century","Minimal","Klassisch","Mediterran","Art déco","Natur","Küste","Gemütlich","Farbenfroh","Loft"]
def stile(n, cols, sel=1, h=46):
    return f'<div class="grid" style="grid-template-columns:repeat({cols},1fr)">'+"".join(f'<div class="st{" sel" if i==sel else ""}"><i style="height:{h}px;background:linear-gradient(160deg,var(--soft) 55%,{"var(--acc)" if i%2 else "var(--acc2)"} 55%)"></i>{s}</div>' for i,s in enumerate(STY[:n]))+'</div>'
STEPS = [("Wand hinter dem Sofa streichen","selbst","60–90 €"),("Leinenvorhänge bis zum Boden","selbst","40–80 €"),("Flacher Couchtisch, helle Eiche","kaufen","150–300 €"),("Zwei warme Stehleuchten","kaufen","80–160 €")]
PAL = ["var(--soft)","var(--acc2)","var(--acc)","var(--mute)","var(--ink)"]
def steps(numbered=False, check=False):
    return '<div class="card list">'+"".join(f'<div class="li">{f"<span class=num>{i+1}</span>" if numbered else ""}<div class="grow"><b>{a}</b><small>{b}</small></div><b class="pr">{c}</b></div>' for i,(a,b,c) in enumerate(STEPS))+'</div>'
def bar(p): return f'<div class="bar"><b style="width:{p}%"></b></div>'
ROOMS=[("Wohnzimmer","Japandi","12. Dez.",43),("Schlafzimmer","Skandinavisch","8. Dez.",100),("Balkon","Mediterran","2. Dez.",10),("Hausfassade","Landhaus","28. Nov.",0)]
S = {}
# ---------- Start
S["Start"] = [
 ("L", SB+'<div class="hdr"><b class="h">Home AI</b><span class="pro">PRO</span></div><div class="seg">'+chip("Innen",True)+chip("Außen")+chip("Garten")+'</div><div class="grid" style="grid-template-columns:1fr 1fr">'+"".join(f'<div class="tile big"><div class="ph">{room(70)}</div><b>{t}</b></div>' for t in ["Raum neu gestalten","Streichen","Boden tauschen","Ersetzen","Entfernen","Stil-Bild"])+'</div>'+tabbar(0),
  "Werkzeug-Raster mit Bildkacheln und Innen/Außen-Weiche; unten Werkzeuge · Erstellen · Entdecken · Profil."),
 ("A1", SB+'<h1>Ideen</h1><p class="sub">Was möchten Sie verschönern?</p><div class="card pad0">'+room(120)+'<div class="pad"><b class="h3">Zimmer umgestalten</b><small>Foto, Stil, Vorschlag für genau diesen Raum</small></div></div><div class="grid" style="grid-template-columns:1fr 1fr">'+"".join(f'<div class="tile"><b>{t}</b><small>{d}</small></div>' for t,d in [("Haus außen","Fassade, Tür"),("Garten & Balkon","Pflanzen"),("Farbe & Boden","Wand, Boden"),("Ein Teil ändern","Sofa, Lampe")])+'</div>'+pill(0,style="a1"),
  "Statt sieben Werkzeugen eine große Hauptaufgabe und vier Nebenwege; zuletzt bearbeitet folgt darunter."),
 ("B1", SB+'<p class="kick">Guten Abend</p><h1>Was darf schöner werden?</h1><div class="hero"><div><b class="h3">Zimmer umgestalten</b><small>Foto, Stil, Budget – fertig ist der Plan.</small><span class="btn sm">◎ Foto machen</span></div><div class="ph tilt">'+room(90)+'</div></div><div class="grid" style="grid-template-columns:1fr 1fr">'+"".join(f'<div class="tile"><b>{t}</b></div>' for t in ["Haus außen","Garten & Balkon","Farbe & Boden","Ein Teil ändern"])+'</div><div class="card li"><div class="grow"><b>Wohnzimmer · Japandi</b>'+bar(43)+'</div>›</div>'+pill(0),
  "Eine farbige Hauptkachel mit Kamera-Knopf statt Bildraster; dazu der Raum in Arbeit."),
 ("B2", SB+'<h1>Ideen</h1><div class="card cont"><div class="ring" style="--p:43">3/7</div><div class="grow"><small>Weitermachen</small><b class="h3">Wohnzimmer</b><small>Als Nächstes: Vorhänge aufhängen</small></div>›</div><p class="sec">Was möchten Sie verschönern?</p><div class="card list">'+"".join(f'<div class="li"><span class="ico">{i}</span><div class="grow"><b>{t}</b><small>{d}</small></div>›</div>' for i,t,d in [("▣","Zimmer umgestalten","Innenraum aus einem Foto"),("⌂","Haus außen","Fassade und Eingang"),("❦","Garten & Balkon","Grün und Sitzplätze"),("◐","Farbe & Boden","Farbtöne mit Namen"),("⇄","Ein Teil ändern","Ein Möbelstück ersetzen")])+'</div>'+pill(0),
  "Zuerst der eigene Raum und der nächste Schritt, Werkzeuge als ruhige Liste – die App begleitet, statt nur Bilder zu machen."),
 ("A2", SB+'<div class="band"><b class="h2">Guten Abend</b><small>Ihr Wohnzimmer ist zu 43 % fertig.</small>'+bar(43)+'<div class="inset">Nächster Schritt: <b>Wand streichen</b></div></div><div class="card list">'+"".join(f'<div class="li"><div class="grow"><b>{t}</b></div>›</div>' for t in ["Zimmer umgestalten","Haus außen","Garten & Balkon","Farbe & Boden"])+'</div>'+pill(0,style="a1"),
  "Fortschritt als farbiges Band oben, Werkzeuge darunter; stellt den Fahrplan vor die Ideen."),
]
# ---------- Kernablauf
S["Kernablauf"] = [
 ("L", SB+'<div class="hdr"><span>‹</span><b>Schritt 3 / 4</b><span>✕</span></div><h2 class="c">Stil wählen</h2>'+stile(9,3,1,64)+'<div class="btn wide">Weiter</div>',
  "Assistent in vier Schritten (Foto → Raum → Stil → Farbpalette), je Schritt „Weiter“, 9 Stile als Bildkacheln."),
 ("A1", SB+'<div class="ph r">'+room(120)+f'<span class="chip over">Wohnzimmer (erkannt) · ändern</span></div><h2 class="c">Welcher Stil gefällt Ihnen?</h2>'+stile(9,3,1,40)+'<div class="c">'+chip("100 €")+chip("500 €",True)+chip("2.000 €")+chip("frei")+'</div><div class="btn wide">Vorschlag machen</div>',
  "Foto, Stil und Budget auf einer Seite statt vier Schritten."),
 ("A2", '<div class="ph">'+room(250)+'</div><div class="sheet"><h2 class="c">Stil wählen</h2><p class="sub c">2 Fenster und 1 Tür bleiben</p><div class="band2">'+"".join(f'<div class="st{" sel" if i==1 else ""}"><i style="height:70px;background:linear-gradient(160deg,var(--soft) 55%,var(--acc) 55%)"></i>{s}</div>' for i,s in enumerate(STY[:4]))+'</div><b>Budget</b>'+bar(35)+'<div class="btn wide">Vorschlag machen</div></div>',
  "Das eigene Foto bleibt groß sichtbar, Stile als Band zum Wischen, Budget als Regler."),
 ("B1", SB+'<div class="card li"><div class="ph sq">'+room(40)+'</div><div class="grow"><b>Wohnzimmer</b><small>2 Fenster · Tür · Heizkörper</small></div><b class="acc">ändern</b></div><h2 class="c">Welcher Stil gefällt Ihnen?</h2>'+stile(16,4,1,34)+'<p class="sec">Budget</p><div class="c">'+chip("100 €")+chip("500 €")+chip("2.000 €",True)+chip("frei")+'</div><div class="btn wide">✦ Vorschlag machen</div>',
  "Alle 16 Stile und das Budget auf einem Bildschirm: zwei Tipps statt vier Schritte."),
 ("B2", SB+'<h2 class="c">Stil wählen</h2>'+stile(9,3,4,58)+'<div class="dock"><small>Japandi · Wohnzimmer · 500 €</small><div class="btn wide">Vorschlag machen</div></div>',
  "Große Kacheln zum Scrollen, festes Blatt unten mit der Auswahl."),
]
# ---------- Ergebnis
S["Ergebnis"] = [
 ("L", SB+'<div class="hdr"><span>‹</span><b>Ergebnis</b><span>⤓</span></div><div class="ph r">'+room(250)+'<span class="chip over">⇆ Vorher</span></div><div class="c">'+chip("Streichen")+chip("Boden")+chip("Ersetzen")+chip("Entfernen")+'</div><div class="row2"><div class="btn ghost">Teilen</div><div class="btn">Speichern</div></div><div class="btn ghost">↻ Neu erzeugen</div>',
  "Ein großes neues Bild mit Vorher-Knopf und Bearbeitungs-Chips; keine Liste, keine Preise."),
 ("A1", SB+'<div class="ph r">'+room(130)+'</div><small>Vorschlag · Wohnzimmer</small><h1>Japandi, ruhig und warm</h1><div class="card pad"><small>Bleibt erhalten:</small> 2 Fenster · Tür · Heizkörper</div><div class="sw">'+"".join(f'<i style="background:{c}"></i>' for c in PAL)+'</div>'+steps()+'<div class="btn wide">In den Fahrplan</div>',
  "Statt Bild eine Umsetzungsliste mit Preis; der echte Raum bleibt oben sichtbar."),
 ("B1", '<div class="ph tall2">'+room(220)+'<div class="ontop"><small>Dein Vorschlag</small><b class="h1w">Japandi</b></div></div><div class="card pad"><small>🔒 Bleibt erhalten</small><div>'+chip("2 Fenster")+chip("Tür")+chip("Heizkörper")+'</div></div><div class="dots">'+"".join(f'<i style="background:{c}"></i>' for c in PAL)+'</div>'+steps()+'<div class="btn wide">In den Fahrplan</div>',
  "Foto mit Stilname wie ein Titelbild, darunter was bleibt, Farben und Liste."),
 ("A2", SB+'<small>Ihr Vorschlag</small><b class="h1">Japandi</b><p class="sub">Weniger Teile, helles Holz, ruhige Farbe.</p><div class="band3">'+"".join(f'<i style="background:{c}"></i>' for c in PAL)+'</div><div class="row2"><div class="ph r">'+room(90)+'</div><div class="card pad"><b>Bleibt</b><small>2 Fenster<br>Tür, Heizkörper</small></div></div><p class="sec">So setzen Sie es um · 330–630 €</p>'+steps(numbered=True)+'<div class="btn wide">In den Fahrplan</div>',
  "Stil, Farbband und nummerierte Schritte mit Preis vorn – das, was beim Marktführer fehlt."),
 ("B2", SB+'<div class="ph r">'+room(170,marks=True)+'</div><div class="row2"><div class="card pad"><small>Aufwand</small><b>330–630 €</b></div><div class="card pad"><small>Selbst machbar</small><b>2 von 4</b></div></div>'+steps(numbered=True)+'<div class="btn wide">In den Fahrplan</div>',
  "Nummern im Foto zeigen, wo jeder Schritt hingehört (braucht Positionsangaben der KI)."),
]
# ---------- Leiste
blank = '<div class="ghostlist">'+'<div class="card" style="height:70px"></div>'*4+'</div>'
S["Leiste"] = [
 ("L", SB+'<h1>Werkzeuge</h1>'+blank+tabbar(0), "Klassische Leiste mit vier Reitern, „Erstellen“ in der Mitte."),
 ("A1", SB+'<h1>Meine Räume</h1>'+blank+pill(1,style="a1"), "Schwebende Pille mit beschrifteten Reitern, Kamera rund daneben."),
 ("B1", SB+'<h1>Meine Räume</h1>'+blank+pill(1), "Aktiver Reiter als farbige Kapsel, sofort erkennbar; Kamera rund daneben."),
 ("B2", SB+'<h1>Fahrplan</h1>'+blank+pill(2,style="b2"), "Dunkle Pille, aktiver Reiter nur mit Punkt; edel, weniger deutlich."),
 ("A2", SB+'<h1>Fahrplan</h1>'+blank+pill(2,style="a2"), "Nur der aktive Reiter ist beschriftet; spart Platz."),
]
# ---------- Räume
S["Raeume"] = [
 ("L", SB+'<h1>Meine Designs</h1><div class="grid" style="grid-template-columns:1fr 1fr">'+"".join(f'<div class="ph r">{room(110)}</div>' for _ in range(6))+'</div>'+tabbar(3), "Galerie der erzeugten Bilder, ohne Fortschritt oder Plan."),
 ("A1", SB+'<h1>Meine Räume</h1><p class="sub">4 Räume</p>'+"".join(f'<div class="card li"><div class="ph sq">{room(50)}</div><div class="grow"><b>{r}</b><small>{s} · {d}</small>{bar(p)}</div><small>{p} %</small></div>' for r,s,d,p in ROOMS)+pill(1,style="a1"), "Liste mit Prozent statt reiner Bildergalerie."),
 ("B1", SB+'<h1>Meine Räume</h1><div>'+chip("Alle",True)+chip("Innen")+chip("Außen")+'</div>'+"".join(f'<div class="card li"><div class="ph sq">{room(60)}</div><div class="grow"><b>{r}</b><div>{chip(s)}</div><small>{d}</small>{bar(p)}</div></div>' for r,s,d,p in ROOMS)+pill(1), "Karten mit Stil, Datum und Fortschritt, Filter oben: bei vielen Räumen am übersichtlichsten."),
 ("B2", SB+'<h1>Meine Räume</h1><div class="mas">'+"".join(f'<div class="ph r" style="height:{h}px">{room(h)}<span class="ring sm" style="--p:{p}"></span></div>' for h,p in [(150,43),(110,100),(130,10),(160,0)])+'</div>'+pill(1), "Versetztes Foto-Raster mit kleinem Fortschrittsring."),
 ("A2", SB+'<h1>Meine Räume</h1><div class="grid" style="grid-template-columns:1fr 1fr">'+"".join(f'<div class="card pad0">{room(80)}<div class="pad"><b>{r}</b><small>{"✓ fertig" if p==100 else f"{p} %"}</small></div></div>' for r,s,d,p in ROOMS)+'</div>'+pill(1,style="a1"), "Raster mit Text-Fortschritt."),
]
# ---------- Fahrplan
PLAN=["Foto und Stil","Ausräumen","Wand streichen","Vorhänge aufhängen","Couchtisch kaufen","Zwei Stehleuchten","Nachher-Foto"]
S["Fahrplan"] = [
 ("L", SB+'<div class="hdr"><span>‹</span><b>Design</b><span>⋯</span></div><div class="ph r tall">'+room(300)+'</div><div class="row2"><div class="btn ghost">Teilen</div><div class="btn">Speichern</div></div><p class="sub c">Beim Marktführer gibt es keinen Fahrplan: nach dem Bild endet der Ablauf.</p>', "Kein Plan: Bild speichern oder teilen, Umsetzung bleibt dem Nutzer."),
 ("A1", SB+'<h1>Fahrplan</h1><p class="sub">Wohnzimmer · Japandi</p><div class="segbar">'+"".join(f'<i class="{"d" if i<3 else ("n" if i==3 else "")}"></i>' for i in range(7))+'</div><div class="next"><small>Schritt 4 von 7</small><b class="h3">Vorhänge aufhängen</b><small>40–80 € · selbst machbar</small><span class="btn inv">Erledigt</span></div><div class="card list">'+"".join(f'<div class="li"><small>{"✓ " if i<3 else ""}{t}</small></div>' for i,t in enumerate(PLAN) if i!=3)+'</div>'+pill(2,style="a1"), "Aus dem Bild wird eine Liste zum Abhaken mit großem nächsten Schritt."),
 ("B1", SB+'<p class="kick">Fahrplan</p><h1>Wohnzimmer · Japandi</h1><div class="card cont"><div class="ring" style="--p:43">3/7</div><div class="grow"><b>3 von 7 erledigt</b><small>Noch ca. 2 Wochenenden</small></div></div><div class="next"><small>Als Nächstes · Schritt 4</small><b class="h3">Vorhänge aufhängen</b><small>selbst machbar · 40–80 € · 30 Min.</small><span class="btn inv">✓ Erledigt</span></div><div class="card list">'+"".join(f'<div class="li"><small>{t}</small></div>' for t in PLAN[4:])+'</div>'+pill(2), "Ring, großer nächster Schritt mit einem Tipp, Rest kompakt."),
 ("B2", SB+'<h1>Fahrplan</h1><div class="tl">'+"".join(f'<div class="tli {"d" if i<3 else ("n" if i==3 else "")}"><i></i><span>{t}</span></div>' for i,t in enumerate(PLAN))+'</div>'+pill(2), "Senkrechte Zeitleiste mit dem Nachher-Foto als Ziel."),
 ("A2", SB+'<h1>Fahrplan</h1><p class="sub">3 von 7 erledigt</p><div class="tl plain">'+"".join(f'<div class="tli {"d" if i<3 else ("n" if i==3 else "")}"><i></i><span>{t}</span></div>' for i,t in enumerate(PLAN))+'</div>'+pill(2,style="a1"), "Reine Zeitleiste; der nächste Schritt hebt sich wenig ab."),
]
# ---------- Profil
S["Profil"] = [
 ("L", SB+'<h1>Einstellungen</h1><div class="hero"><div><b class="h3">PRO holen</b><small>Alle Werkzeuge freischalten</small></div></div><div class="card list">'+"".join(f'<div class="li"><small>{t}</small>›</div>' for t in ["Käufe wiederherstellen","App bewerten","Teilen","Nutzungsbedingungen","Datenschutz","Kontakt"])+'</div>'+tabbar(3), "Einstellungs-Liste mit großem PRO-Banner oben."),
 ("A1", SB+'<h1>Profil</h1><div class="hero"><div><b class="h3">Wohnidee Plus</b><small>1 von 3 Gratis-Vorschlägen übrig</small><span class="btn sm inv">7 Tage gratis</span></div></div><div class="card list">'+"".join(f'<div class="li"><small>{a}</small><small>{b} ›</small></div>' for a,b in [("Sprache","Wie das iPhone"),("Erinnerungen","So 10:00"),("Datenschutz",""),("Abo verwalten","")])+'</div>'+pill(3,style="a1"), "Ehrliche Abo-Karte mit Restzahl statt Werbebanner."),
 ("B1", SB+'<h1>Profil</h1><div class="card pad"><b>Gratis-Vorschläge</b><div class="strokes"><i class="d"></i><i class="d"></i><i></i></div><small>Jederzeit kündbar · Preis vor dem Kauf sichtbar</small></div><div class="card list">'+"".join(f'<div class="li"><small>{a}</small><small>{b} ›</small></div>' for a,b in [("Sprache","Wie das iPhone"),("Wohnsituation","Miete"),("Abzeichen","2 von 4")])+'</div>'+pill(3), "Drei Striche zeigen die Gratis-Vorschläge, dann die Einstellungen."),
 ("B2", SB+'<p class="kick">Dein Zuhause</p><h1>Profil</h1><div class="hero"><div><b class="h3">Wohnidee Plus</b><small>Unbegrenzt Vorschläge · alles andere gratis</small></div></div><div class="card pad"><b>🛡 Was die KI bekommt</b><small>Nur das Foto und Ihre Wahl, für den Vorschlag; nicht gespeichert. Räume und Fahrplan liegen nur auf diesem iPhone.</small></div><div class="card list"><div class="li"><small>Sprache</small><small>Wie das iPhone ›</small></div></div>'+pill(3), "Eigene Datenschutz-Karte sagt ehrlich, was die KI bekommt."),
 ("A2", SB+'<h1>Sprache</h1><div class="card list">'+"".join(f'<div class="li"><small>{l}</small><b class="acc">{"✓" if i==0 else ""}</b></div>' for i,l in enumerate(["Wie das iPhone","Deutsch","English","Français","Español","Italiano","Português","Nederlands","Polski"]))+'</div>'+pill(3,style="a1"), "Sprachauswahl ausgeklappt; gut als Unterseite, nicht als Profil."),
]
EMPF = {"Start":("B2","Zuerst der eigene Raum und der nächste Schritt: wer begonnen hat, ist mit einem Tipp weiter; Neue sehen die Werkzeuge klar."),
 "Kernablauf":("B1","Zwei Tipps statt vier Schritten, alle Stile und das Budget auf einen Blick."),
 "Ergebnis":("A2","Stil, Farben und nummerierte Schritte mit Preis vorn – der klare Unterschied zum Marktführer."),
 "Leiste":("B1","Der aktive Reiter ist als Kapsel am deutlichsten; Kamera rund daneben."),
 "Raeume":("B1","Stil, Datum und Fortschritt je Raum, Filter oben: am schnellsten zu überblicken."),
 "Fahrplan":("B1","Ring und großer nächster Schritt: ein Tipp je Schritt, Motivation sichtbar."),
 "Profil":("B2","Ehrliche Datenschutz-Karte schafft Vertrauen, Abo ohne Druck.")}
TITLES = {"Start":"Startseite","Kernablauf":"Kernablauf: Stil und Budget","Ergebnis":"Ergebnis","Leiste":"Menüleiste","Raeume":"Meine Räume","Fahrplan":"Fahrplan","Profil":"Profil"}
SETN = {"A1":"Satz A","A2":"Satz A","B1":"Satz B (zweites Modell)","B2":"Satz B (zweites Modell)"}
css = """/* VOICE work. IDEA a furnishing studio's sample board. PICTURE the phone screens. COLOUR from the chosen base design. TYPE per base design. LAYOUT base designs on top, then one scrolling row of five phones per screen. */
:root{color-scheme:light}
"""+"\n".join(f'body[data-gd="{k}"]{{--bg:{v["bg"]};--card:{v["card"]};--ink:{v["ink"]};--mute:{v["mute"]};--acc:{v["acc"]};--acc2:{v["acc2"]};--soft:{v["soft"]};--on:{v["on"]};--fh:{v["fh"]};--fb:{v["fb"]};--r:{v["r"]}}}' for k,_,_,v in GD)+"""
*{box-sizing:border-box;min-width:0}
body{margin:0;background:#ECEAE6;color:#1d1d1f;font:16px/1.5 'Inter',system-ui,sans-serif;overflow-x:clip}
.band{padding-block:clamp(20px,3vw,40px);padding-left:max(4vw,16px,env(safe-area-inset-left,0px));padding-right:max(4vw,16px,env(safe-area-inset-right,0px))}
.top h1{font:700 clamp(30px,4.5vw,46px)/1.05 'Fraunces',Georgia,serif;letter-spacing:-.02em;margin:0 0 8px}
.lead{max-width:72ch;color:#55524c;margin:0 0 6px}
.gds{display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:12px;margin-top:16px}
.gd{border:2px solid transparent;border-radius:16px;padding:12px;background:#fff;cursor:pointer;text-align:left;font:inherit;color:inherit}
.gd[aria-pressed=true]{border-color:#1d1d1f}
.gd .sw{display:flex;gap:4px;margin-bottom:8px}.gd .sw i{flex:1;height:28px;border-radius:6px}
.gd b{display:block}.gd small{color:#55524c;font-size:13px;display:block}
.tag{display:inline-block;font-size:12px;font-weight:700;border-radius:6px;padding:2px 7px;margin:4px 0}
.t-em{background:#1d1d1f;color:#fff}.t-mf{background:#ddd8cf;color:#1d1d1f}
h2.scr{font:700 26px/1.1 'Fraunces',Georgia,serif;margin:0 0 12px}
.rowx{display:flex;gap:14px;overflow-x:auto;scroll-snap-type:x mandatory;padding-bottom:8px}
.col{flex:0 0 260px;scroll-snap-align:start;display:flex;flex-direction:column;gap:6px}
.cap{font-size:14px;color:#33302b}
.em-col .phone{outline:4px solid #1d1d1f;outline-offset:3px}
.phone{width:260px;height:540px;overflow:hidden;position:relative;background:var(--bg);color:var(--ink);font:13px/1.35 var(--fb);border-radius:30px;padding:0 12px;box-shadow:0 1px 0 rgba(0,0,0,.06)}
.phone .sb{display:flex;justify-content:space-between;font-weight:700;font-size:11px;padding:10px 6px 4px}
.phone h1{font:700 22px/1.1 var(--fh);margin:4px 0 6px}.phone h2{font:700 18px/1.15 var(--fh);margin:6px 0}
.phone .h1{font:700 30px/1 var(--fh);display:block}.phone .h1w{font:700 28px/1 var(--fh);color:#fff;display:block}.phone .h2{font:700 18px var(--fh);display:block}.phone .h3{font:700 15px var(--fh);display:block}
.phone small{display:block;color:var(--mute);font-size:11px}.phone .sub{color:var(--mute);margin:0 0 6px}.phone .kick{color:var(--acc);font-weight:700;font-size:11px;margin:4px 0 0}
.phone .c{text-align:center}.phone .sec{font-weight:700;margin:8px 0 4px;font-size:12px}
.card{background:var(--card);border-radius:var(--r);margin:6px 0;overflow:hidden}.pad{padding:10px}.pad0{padding:0}
.grid{display:grid;gap:6px;margin:6px 0}.tile{background:var(--card);border-radius:var(--r);padding:10px;min-height:64px}.tile.big{padding:6px}.tile .ph{border-radius:calc(var(--r) - 6px);overflow:hidden;margin-bottom:4px}
.hdr{display:flex;justify-content:space-between;align-items:center;margin:4px 0 8px}.pro{background:var(--acc);color:var(--on);border-radius:8px;padding:2px 8px;font-weight:700;font-size:11px}
.seg{margin-bottom:4px}.chip{display:inline-block;padding:4px 9px;border-radius:999px;background:var(--card);border:1px solid var(--soft);font-size:11px;margin:2px}.chip.on{background:var(--acc);color:var(--on);border-color:var(--acc)}
.chip.over{position:absolute;left:8px;bottom:8px}
.btn{background:linear-gradient(135deg,var(--acc),color-mix(in srgb,var(--acc) 70%,var(--acc2)));color:var(--on);border-radius:999px;padding:11px;text-align:center;font-weight:700;margin:8px 0}
.btn.wide{position:absolute;left:12px;right:12px;bottom:14px;margin:0}.btn.sm{display:inline-block;padding:5px 10px;font-size:11px;margin-top:6px}
.btn.ghost{background:var(--card);color:var(--acc);border:1.5px solid var(--acc)}.btn.inv{background:var(--card);color:var(--acc);display:block;margin-top:8px}
.btn.ghost.wide{bottom:62px}
.row2{display:grid;grid-template-columns:1fr 1fr;gap:6px;margin:6px 0}
.ph{position:relative;overflow:hidden}.ph.r{border-radius:var(--r)}.ph.sq{width:48px;height:48px;border-radius:10px;flex:none}.ph.tall{height:300px}.ph.tall2{margin:0 -12px}
.ontop{position:absolute;left:14px;bottom:12px}.ontop small{color:#fff;opacity:.9}
.hero{background:var(--acc);color:var(--on);border-radius:var(--r);padding:12px;display:flex;gap:8px;align-items:center;margin:6px 0}.hero small{color:var(--on);opacity:.85}
.hero .tilt{width:90px;border-radius:10px;transform:rotate(4deg);flex:none}
.li{display:flex;align-items:center;gap:8px;padding:8px 10px;border-bottom:1px solid var(--soft)}.li:last-child{border:0}.grow{flex:1}.li b{font-size:12px}.pr{white-space:nowrap}
.list .li small{color:var(--ink)}
.num{width:20px;height:20px;border-radius:50%;background:var(--acc);color:var(--on);font-size:11px;font-weight:700;display:grid;place-items:center;flex:none}
.ico{width:26px;height:26px;border-radius:8px;background:var(--soft);display:grid;place-items:center;color:var(--acc)}
.bar{height:5px;background:var(--soft);border-radius:3px;margin-top:4px}.bar b{display:block;height:5px;background:var(--acc);border-radius:3px}
.ring{--p:0;width:52px;height:52px;border-radius:50%;background:conic-gradient(var(--acc) calc(var(--p)*1%),var(--soft) 0);display:grid;place-items:center;font-weight:700;font-size:12px;position:relative;flex:none}
.ring::before{content:"";position:absolute;inset:6px;border-radius:50%;background:var(--card)}.ring{isolation:isolate}.ring::before{z-index:-1}
.ring.sm{position:absolute;right:6px;top:6px;width:26px;height:26px}
.cont{display:flex;gap:10px;align-items:center;padding:10px}
.band{}.phone .band{background:var(--acc);color:var(--on);margin:0 -12px;padding:34px 14px 14px;margin-top:-30px}.phone .band small{color:var(--on)}.inset{background:rgba(255,255,255,.15);border-radius:10px;padding:8px;margin-top:8px}
.sw{display:flex;gap:4px;margin:6px 0}.sw i{flex:1;height:34px;border-radius:8px}.dots{display:flex;gap:6px;margin:6px 0}.dots i{width:30px;height:30px;border-radius:50%}
.band3{display:flex;height:40px;border-radius:var(--r);overflow:hidden;margin:6px 0}.band3 i{flex:1}
.sheet{background:var(--bg);border-radius:22px 22px 0 0;margin:-24px -12px 0;padding:10px 12px;position:relative}
.band2{display:flex;gap:6px;overflow:hidden;margin:6px 0}.band2 .st{flex:0 0 80px}
.st{background:var(--card);border-radius:10px;padding:4px;font-size:10px;text-align:center}.st i{display:block;border-radius:7px;margin-bottom:2px}.st.sel{outline:2px solid var(--acc)}
.dock{position:absolute;left:0;right:0;bottom:0;background:var(--card);padding:10px 12px 64px;border-radius:18px 18px 0 0}
.acc{color:var(--acc)}
.tabbar{position:absolute;left:0;right:0;bottom:0;background:var(--card);display:flex;justify-content:space-around;padding:8px 0 16px;border-top:1px solid var(--soft);font-size:10px;color:var(--mute)}
.tabbar div{text-align:center}.tabbar b{display:block;font-size:16px}.tabbar .on{color:var(--acc);font-weight:700}
.pill{position:absolute;left:12px;right:70px;bottom:16px;height:50px;background:var(--card);border-radius:25px;box-shadow:0 4px 18px rgba(0,0,0,.12);display:flex;justify-content:space-around;align-items:center;font-size:9px;color:var(--mute)}
.pill .t{text-align:center;padding:4px 6px;border-radius:999px}.pill .t b{display:block;font-size:13px}
.pill.b1 .on{background:var(--acc);color:var(--on)}.pill.a1 .on,.pill.a2 .on{color:var(--acc);font-weight:700}
.pill.b2{background:var(--ink);color:color-mix(in srgb,var(--bg) 60%,transparent)}.pill.b2 .on{color:var(--bg)}.pill.b2 .on::after{content:"•";display:block;line-height:4px}
.cam{position:absolute;right:12px;bottom:16px;width:50px;height:50px;border-radius:50%;background:var(--acc);color:var(--on);display:grid;place-items:center;font-size:20px}.cam.b2{border:3px solid var(--card)}
.ghostlist .card{opacity:.4}
.next{background:var(--acc2);color:var(--ink);border-radius:var(--r);padding:12px;margin:6px 0}.next small{color:var(--ink);opacity:.8}
.segbar{display:flex;gap:3px;margin:6px 0}.segbar i{flex:1;height:6px;border-radius:3px;background:var(--soft)}.segbar i.d{background:var(--acc)}.segbar i.n{background:var(--acc2)}
.strokes{display:flex;gap:4px;margin:6px 0}.strokes i{flex:1;height:6px;border-radius:3px;background:var(--soft)}.strokes i.d{background:var(--acc)}
.tl{margin:8px 4px}.tli{display:flex;gap:10px;align-items:flex-start;padding-bottom:12px;position:relative}.tli i{width:14px;height:14px;border-radius:50%;border:2px solid var(--acc);background:var(--card);flex:none;margin-top:2px}
.tli.d i{background:var(--acc)}.tli.n i{width:20px;height:20px;background:var(--acc2)}.tli.n span{font-weight:700;font-size:15px}.tl:not(.plain) .tli.n{background:var(--card);border-radius:12px;padding:8px}
.mas{columns:2;column-gap:6px}.mas .ph{margin-bottom:6px;break-inside:avoid}
@media(max-width:600px){.col{flex-basis:240px}.phone{width:240px;height:520px}}"""
p = pathlib.Path(__file__).resolve().parent
o = ['<title>Wohnidee Entwürfe</title>','<meta name="claude:search" content="Entwurfsseite der iPhone-App Wohnidee (Einrichten mit KI). Oben fünf Grunddesigns zum Umschalten, die alle Bildschirme umfärben; darunter je Bildschirm fünf Varianten: eine Nachzeichnung, wie es der Marktführer macht, und vier eigene, eine davon als Empfehlung markiert.">',
 '<meta name="claude:viewport-fit-sides" content="cover">',
 '<link href="https://fonts.googleapis.com/css2?family=Fraunces:wght@700&family=Inter:wght@400;600;700&family=Nunito:wght@400;700;800&family=Space+Grotesk:wght@500;700&display=swap" rel="stylesheet">',
 f'<style>{css}</style>', f'<body data-gd="{EMPF_GD}">',
 '<div class="band top"><h1>Wohnidee: Grunddesign und Bildschirme</h1><p class="lead">Einrichten mit KI · Stand 14.12.2026 · Marktführer Home AI (aus 7 Video-Auswertungen, App-Store-Auszügen). Zuerst ein Grunddesign wählen: alle Bildschirme färben sich sofort um. Darunter je Bildschirm fünf Aufbau-Varianten. „So macht es der Marktführer (Home AI)“ ist eine Nachzeichnung nur zum Vergleich und wird nie gebaut; „Empfehlung“ ist die beste eigene Variante. Gebaut wird bis zu Ihrer Wahl mit beiden Empfehlungen. Alle Zahlen und Räume sind Beispiele.</p><div class="gds" role="group" aria-label="Grunddesign wählen">']
for k,n,why,v in GD:
    o.append(f'<button class="gd" data-k="{k}" aria-pressed="{str(k==EMPF_GD).lower()}"><div class="sw">'+"".join(f'<i style="background:{v[c]}"></i>' for c in ("bg","acc","acc2","soft","ink"))+f'</div><b>{html.escape(n)}</b>{"<span class=\"tag t-em\">Empfehlung</span>" if k==EMPF_GD else ""}<small>{html.escape(why)}</small></button>')
o.append('</div></div>')
md = ["# Wohnidee: Entwurfsseite (Fassung 3, SOLL.md 14:50/15:00)","",f"Grunddesign-Empfehlung: {[n for k,n,_,_ in GD if k==EMPF_GD][0]}.",""]
for scr, vs in S.items():
    e = EMPF[scr][0]
    o.append(f'<section class="band" id="{scr}"><h2 class="scr">{TITLES[scr]}</h2><div class="rowx">')
    md.append(f"## {TITLES[scr]}")
    order = [x for x in vs if x[0]=="L"] + [x for x in vs if x[0]==e] + [x for x in vs if x[0] not in ("L",e)]
    for key, body, why in order:
        if key=="L": tag='<span class="tag t-mf">So macht es der Marktführer (Home AI) · Nachzeichnung</span>'
        elif key==e: tag=f'<span class="tag t-em">Empfehlung</span> <span class="cap">{SETN[key]}</span>'
        else: tag=f'<span class="cap">{SETN[key]}</span>'
        extra = f' {html.escape(EMPF[scr][1])}' if key==e else ''
        o.append(f'<div class="col{" em-col" if key==e else ""}"><div class="phone">{body}</div>{tag}<div class="cap">{"" if key=="L" else "Unterschied: "}{html.escape(why)}{("<br><b>Warum Empfehlung:</b>"+extra) if key==e else ""}</div></div>')
        md.append(f"- **{scr}-{key}**{' (Marktführer, Nachzeichnung)' if key=='L' else ''}{' **EMPFEHLUNG**: '+EMPF[scr][1] if key==e else ''}: {why}")
    o.append('</div></section>'); md.append("")
o.append('''<script>{const b=document.body;const set=k=>{b.dataset.gd=k;document.querySelectorAll('.gd').forEach(x=>x.setAttribute('aria-pressed',String(x.dataset.k===k)));try{localStorage.setItem('gd',k)}catch(e){}};
document.querySelectorAll('.gd').forEach(x=>x.addEventListener('click',()=>set(x.dataset.k)));try{const k=localStorage.getItem('gd');if(k&&document.querySelector('.gd[data-k="'+k+'"]'))set(k)}catch(e){}}</script></body>''')
(p/"auswahl.html").write_text("\n".join(o),encoding="utf-8")
(p/"README.md").write_text("\n".join(md),encoding="utf-8")
print("ok")
