# Grundstile und gemeinsame Bausteine fuer auswahl.html (Mitklage). Wird von gen.py importiert.

STILE = [
    {"id": "s1", "name": "Eingangsstempel", "marke": "empfehlung",
     "insp": "Posteingangsstempel und Aktendeckel einer Behörde: Datum mit Uhrzeit, Aktenzeichen, Heftstreifen, gelbe Umlaufmappe.",
     "eigen": "Übernommen: Stempel, Aktenzeichen, Aktengrau. Eigen: Frist als schräger Doppelrahmen-Stempel mit Tage-Lineal, Schreibmaschinen-Ziffern nur für Zeichen und Beträge.",
     "fonts": "Oswald / PT Sans (+ Anonymous Pro für Aktenzeichen und Beträge)",
     "form": "2 px Ecken, 1,5-px-Tintenlinien statt Karten, gedrehte Doppelrahmen-Stempel, Heftstreifen-Kante links, gelber Mappenreiter",
     "vars": {"--bg": "#E5E8EC", "--fg": "#15181D", "--mute": "#5A6370", "--ac": "#3A3DB5", "--ac2": "#F2C418",
              "--card": "#FFFFFF", "--line": "#15181D", "--radius": "2px", "--font": "'PT Sans',sans-serif",
              "--font-head": "'Oswald',sans-serif", "--font-mono": "'Anonymous Pro',monospace",
              "--ok": "#1E7A4A", "--warn": "#A86300", "--bad": "#D3202E", "--acfg": "#FFFFFF", "--soft": "#D5D9DF"}},
    {"id": "s2", "name": "Fahrplanaushang", "marke": "",
     "insp": "Gelber Abfahrtsplan am Bahnsteig: Zeitenspalte, Gleisnummern, schwarze Linien, rote Umleitungs-Hinweise.",
     "eigen": "Übernommen: Spaltensatz mit Zeiten links, Gelb als Fläche. Eigen: Fristen als Abfahrten, Rot nur für Fristende.",
     "fonts": "Pathway Gothic One / Titillium Web",
     "form": "0 px Ecken, schwarze 2-px-Spaltenlinien, Zeitenspalte links, schmale Versal-Titel",
     "vars": {"--bg": "#FFE419", "--fg": "#0D0D0D", "--mute": "#4E4A2E", "--ac": "#0D0D0D", "--ac2": "#E4002B",
              "--card": "#FFF6B0", "--line": "#0D0D0D", "--radius": "0px", "--font": "'Titillium Web',sans-serif",
              "--font-head": "'Pathway Gothic One',sans-serif", "--font-mono": "'Titillium Web',sans-serif",
              "--ok": "#0B6B2E", "--warn": "#8A5A00", "--bad": "#E4002B", "--acfg": "#FFE419", "--soft": "#F2D500"}},
    {"id": "s3", "name": "Gerichtsreportage", "marke": "",
     "insp": "Gerichtsseite einer Tageszeitung mit Gerichtszeichnung in Kreide: Schlagzeile, Spaltensatz, Doppellinien.",
     "eigen": "Übernommen: Schlagzeile, Spalten, Haarlinien. Eigen: jede Frist als Meldung mit Datumszeile, Kreidegelb nur als Markierung.",
     "fonts": "Playfair Display / Lato",
     "form": "0 px Ecken, Doppellinien oben, Haarlinien, Spaltensatz, kursive Unterzeilen",
     "vars": {"--bg": "#F3F3F1", "--fg": "#121212", "--mute": "#666666", "--ac": "#B0001E", "--ac2": "#F2C94C",
              "--card": "#FFFFFF", "--line": "#121212", "--radius": "0px", "--font": "'Lato',sans-serif",
              "--font-head": "'Playfair Display',serif", "--font-mono": "'Lato',sans-serif",
              "--ok": "#1F6B3A", "--warn": "#8F5B00", "--bad": "#B0001E", "--acfg": "#FFFFFF", "--soft": "#E4E4E0"}},
    {"id": "s4", "name": "Hängeregister", "marke": "",
     "insp": "Metall-Aktenschrank mit Hängemappen und farbigen Kunststoff-Reitern.",
     "eigen": "Übernommen: Reiter oben an Mappen, Stahlgrau. Eigen: Magenta-Reiter nur für die nächste Frist, Mappenkanten statt Schatten.",
     "fonts": "Kanit / Sarabun",
     "form": "6 px nur oben (Reiter), 1-px-Kanten, Mappen gestaffelt, keine Schatten",
     "vars": {"--bg": "#D5DAE0", "--fg": "#1A1E25", "--mute": "#56606D", "--ac": "#D6006F", "--ac2": "#0090D0",
              "--card": "#EEF1F4", "--line": "#8D97A3", "--radius": "6px", "--font": "'Sarabun',sans-serif",
              "--font-head": "'Kanit',sans-serif", "--font-mono": "'Sarabun',sans-serif",
              "--ok": "#18794E", "--warn": "#A35C00", "--bad": "#C8102E", "--acfg": "#FFFFFF", "--soft": "#C6CCD4"}},
    {"id": "s5", "name": "Nachtbriefkasten", "marke": "",
     "insp": "Nachtbriefkasten am Amtsgericht: fristwahrender Einwurf bis 24:00, Zeitstempel-Uhr, Lampenlicht.",
     "eigen": "Übernommen: Dunkel, Uhrzeit-Stempel. Eigen: kaltes Lampenweiß-Blau als einziger Akzent, große Schmal-Ziffern.",
     "fonts": "Bebas Neue / Heebo",
     "form": "0 px, 1-px-Linien auf Schwarzblau, große Schmalziffern, Schlitz-Leiste unter Titeln",
     "vars": {"--bg": "#111418", "--fg": "#ECEFF3", "--mute": "#8E98A5", "--ac": "#AFC2FF", "--ac2": "#FF5A4E",
              "--card": "#1A1F26", "--line": "#3A4350", "--radius": "0px", "--font": "'Heebo',sans-serif",
              "--font-head": "'Bebas Neue',sans-serif", "--font-mono": "'Heebo',sans-serif",
              "--ok": "#6FD69C", "--warn": "#F0B24A", "--bad": "#FF5A4E", "--acfg": "#111418", "--soft": "#262D36"}},
]

FONTS = ("https://fonts.googleapis.com/css2?family=Oswald:wght@400;500;600;700&family=PT+Sans:ital,wght@0,400;0,700;1,400"
         "&family=Anonymous+Pro:wght@400;700&family=Pathway+Gothic+One&family=Titillium+Web:wght@400;600;700"
         "&family=Playfair+Display:ital,wght@0,600;0,800;1,600&family=Lato:ital,wght@0,400;0,700;0,900;1,400"
         "&family=Kanit:wght@400;500;600&family=Sarabun:wght@400;600;700&family=Bebas+Neue&family=Heebo:wght@400;500;700&display=swap")

ICONS = """<svg width="0" height="0" style="position:absolute" aria-hidden="true">
<symbol id="i-stamp" viewBox="0 0 24 24"><path d="M9 3h6v5l-1 3h-4l-1-3z M4 13h16v4H4z M6 20.5h12" fill="none" stroke="currentColor" stroke-width="1.8"/></symbol>
<symbol id="i-cam" viewBox="0 0 24 24"><path d="M3 8V3h5 M16 3h5v5 M21 16v5h-5 M8 21H3v-5 M8 12h8" fill="none" stroke="currentColor" stroke-width="1.8"/></symbol>
<symbol id="i-par" viewBox="0 0 24 24"><path d="M15 5.5c-.6-1.3-1.8-2-3.2-2-1.9 0-3.3 1.1-3.3 2.7 0 3.6 7 3 7 7 0 1.3-.9 2.3-2.2 2.7 M9 18.5c.6 1.3 1.8 2 3.2 2 1.9 0 3.3-1.1 3.3-2.7 0-3.6-7-3-7-7 0-1.3.9-2.3 2.2-2.7" fill="none" stroke="currentColor" stroke-width="1.8"/></symbol>
<symbol id="i-folder" viewBox="0 0 24 24"><path d="M3 5h6l2 2.5h10V20H3z M3 10h18" fill="none" stroke="currentColor" stroke-width="1.8"/></symbol>
<symbol id="i-me" viewBox="0 0 24 24"><path d="M12 11.5a3.8 3.8 0 1 0 0-7.6 3.8 3.8 0 0 0 0 7.6z M4.5 20.5c.9-3.9 3.8-5.8 7.5-5.8s6.6 1.9 7.5 5.8" fill="none" stroke="currentColor" stroke-width="1.8"/></symbol>
<symbol id="i-copy" viewBox="0 0 24 24"><path d="M8.5 8.5h11v11h-11z M5 15.5H4.5v-11h11V5" fill="none" stroke="currentColor" stroke-width="1.8"/></symbol>
<symbol id="i-plane" viewBox="0 0 24 24"><path d="M2.5 13.5l19-6-2.5 4-6.5 2-3.5 6h-2l1.5-5-4 1.2-1.5 1.8H2l1-3z" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></symbol>
<symbol id="i-train" viewBox="0 0 24 24"><path d="M6 3h12v13H6z M6 10.5h12 M9 13.2h.1 M15 13.2h.1 M9 16l-2.5 4.5 M15 16l2.5 4.5" fill="none" stroke="currentColor" stroke-width="1.8"/></symbol>
<symbol id="i-check" viewBox="0 0 24 24"><path d="M4 12.5l5 5L20 6.5" fill="none" stroke="currentColor" stroke-width="2.2"/></symbol>
<symbol id="i-arrow" viewBox="0 0 24 24"><path d="M4 12h15 M13 6l6 6-6 6" fill="none" stroke="currentColor" stroke-width="2"/></symbol>
<symbol id="i-mail" viewBox="0 0 24 24"><path d="M3 5.5h18v13H3z M3 6l9 7 9-7" fill="none" stroke="currentColor" stroke-width="1.8"/></symbol>
<symbol id="i-lock" viewBox="0 0 24 24"><path d="M5 10.5h14V21H5z M8 10.5V7a4 4 0 0 1 8 0v3.5" fill="none" stroke="currentColor" stroke-width="1.8"/></symbol>
<symbol id="i-phone" viewBox="0 0 24 24"><path d="M7 2.5h10v19H7z M10.5 18.5h3" fill="none" stroke="currentColor" stroke-width="1.8"/></symbol>
<symbol id="i-clock" viewBox="0 0 24 24"><path d="M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z M12 7v5.5l3.5 2" fill="none" stroke="currentColor" stroke-width="1.8"/></symbol>
<symbol id="i-doc" viewBox="0 0 24 24"><path d="M5 2.5h10l4 4V21.5H5z M8.5 10h7 M8.5 13.5h7 M8.5 17h4" fill="none" stroke="currentColor" stroke-width="1.8"/></symbol>
<symbol id="i-bus" viewBox="0 0 24 24"><path d="M4 4h16v13H4z M4 11h16 M7 17v3 M17 17v3" fill="none" stroke="currentColor" stroke-width="1.8"/></symbol>
<symbol id="g-compass" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9" fill="none" stroke="currentColor" stroke-width="2"/><path d="M15.5 8.5l-2 5-5 2 2-5z" fill="currentColor"/></symbol>
<symbol id="g-list" viewBox="0 0 24 24"><path d="M8 6h12 M8 12h12 M8 18h12 M4 6h.1 M4 12h.1 M4 18h.1" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"/></symbol>
<symbol id="g-user" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4" fill="currentColor"/><path d="M4 21c0-4 3.6-7 8-7s8 3 8 7z" fill="currentColor"/></symbol>
<symbol id="g-search" viewBox="0 0 24 24"><circle cx="10.5" cy="10.5" r="6.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M15.5 15.5L21 21" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></symbol>
<symbol id="g-chev" viewBox="0 0 24 24"><path d="M9 5l7 7-7 7" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"/></symbol>
<symbol id="g-check" viewBox="0 0 24 24"><circle cx="12" cy="12" r="10" fill="currentColor"/><path d="M7 12.5l3.2 3.2L17 9" fill="none" stroke="#fff" stroke-width="2.2" stroke-linecap="round"/></symbol>
</svg>"""

CSS = """
*{box-sizing:border-box}
body{margin:0;background:#F6F7F8;color:#16181C;font:15px/1.45 'PT Sans',sans-serif}
.page{max-width:2140px;margin:0 auto;padding:28px 24px 80px}
.page h1{font:600 34px/1.1 'Oswald',sans-serif;margin:0 0 6px}
.page h2{font:600 24px/1.2 'Oswald',sans-serif;margin:46px 0 4px;border-top:2px solid #16181C;padding-top:12px}
.lead{max-width:900px;color:#4A515B;margin:0 0 18px}
.stile{display:flex;gap:14px;flex-wrap:wrap}
.stil{width:400px;border:1.5px solid #16181C;background:#fff;padding:14px 16px 16px;cursor:pointer;text-align:left;font:inherit;color:inherit}
.stil[aria-pressed=true]{outline:4px solid #3A3DB5;outline-offset:2px}
.stil b{font:600 19px 'Oswald',sans-serif;display:block}
.stil .sw{display:flex;gap:0;margin:8px 0;height:22px;border:1px solid #16181C}
.stil .sw i{flex:1}
.stil small{display:block;color:#4A515B;font-size:13px;margin-top:4px}
.badge{display:inline-block;background:#16181C;color:#fff;font:700 11px 'PT Sans';letter-spacing:.06em;text-transform:uppercase;padding:2px 7px;margin-left:6px;vertical-align:3px}
.row{display:flex;gap:22px;overflow-x:auto;padding:14px 2px 6px;align-items:flex-start}
.var{flex:0 0 392px}
.cap{font-size:13.5px;margin-top:8px;color:#30353C;max-width:392px}
.cap b{display:block;font-size:15px;color:#16181C}
.mk{display:inline-block;font:700 11px 'PT Sans';text-transform:uppercase;letter-spacing:.06em;padding:2px 7px;border:1.5px solid #16181C;margin-bottom:4px}
.mk.e{background:#3A3DB5;color:#fff;border-color:#3A3DB5}
.mk.m{background:#9A9A9A;color:#fff;border-color:#9A9A9A}

/* Handy */
.ph{width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font);font-size:15px;line-height:1.35;border:1px solid #16181C}
.ph svg.i{width:22px;height:22px;flex:none}
.sb{height:44px;display:flex;justify-content:space-between;align-items:center;padding:0 24px;font:700 14px var(--font)}
.sb span:last-child{letter-spacing:2px;font-size:11px}
.bd{position:absolute;top:44px;left:0;right:0;bottom:83px;overflow:hidden;padding:0 18px}
.tb{position:absolute;left:0;right:0;bottom:0;height:83px;border-top:1.5px solid var(--line);background:var(--bg);display:flex;padding:0 4px 28px}
.tb a{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px;font:600 10.5px var(--font);color:var(--mute);text-decoration:none;min-height:54px;position:relative}
.tb a.on{color:var(--fg)}
.tb a.on:before{content:"";position:absolute;top:-1.5px;left:20%;right:20%;height:4px;background:var(--ac)}
.tb.t2 a{font:700 12px var(--font-head);letter-spacing:.04em;text-transform:uppercase}
.tb.t2 a.on:before{top:auto;bottom:6px;height:2px;background:var(--fg)}
.hd{font-family:var(--font-head)}
.mo{font-family:var(--font-mono)}
.k{font-size:11px;letter-spacing:.09em;text-transform:uppercase;color:var(--mute);font-weight:700}
.btn{display:flex;align-items:center;justify-content:center;min-height:50px;background:var(--ac);color:var(--acfg);font-weight:700;border-radius:var(--radius);font-size:16px;gap:8px;padding:0 14px}
.btn2{display:flex;align-items:center;justify-content:center;min-height:46px;border:1.5px solid var(--line);color:var(--fg);font-weight:700;border-radius:var(--radius);font-size:15px;gap:8px;padding:0 12px}
.stamp{display:inline-block;border:2.5px double var(--ac);outline:1.5px solid var(--ac);outline-offset:2px;color:var(--ac);padding:3px 10px;font-family:var(--font-head);text-transform:uppercase;letter-spacing:.05em;border-radius:var(--radius)}
.hr{border-top:1.5px solid var(--line)}
.hr1{border-top:1px solid var(--line);opacity:.35}
.note{font-size:12px;color:var(--mute);line-height:1.35}
.tag{display:inline-block;font-size:11px;font-weight:700;letter-spacing:.06em;text-transform:uppercase;border:1.5px solid currentColor;padding:1px 6px;border-radius:var(--radius)}
.hatch{background:repeating-linear-gradient(135deg,var(--ac) 0 2px,transparent 2px 6px)}

/* Marktfuehrer-Nachzeichnung (Graustufen, nie gebaut) */
.mf{--bg:#F2F2F7;--fg:#111;--mute:#777;--ac:#333;--ac2:#999;--card:#fff;--line:#D0D0D5;--radius:14px;--font:-apple-system,'Helvetica Neue',Arial,sans-serif;--font-head:-apple-system,'Helvetica Neue',Arial,sans-serif;--font-mono:-apple-system,Arial,sans-serif;--acfg:#fff;filter:grayscale(1)}
.mf .tb{border-top:1px solid #D0D0D5;background:#F8F8F8}
.mf .tb a.on:before{display:none}
.mf .cd{background:#fff;border-radius:14px;box-shadow:0 2px 10px rgba(0,0,0,.08);padding:14px}
.mf .logo{width:46px;height:46px;border-radius:10px;background:#CFCFD4;display:flex;align-items:center;justify-content:center;font:700 11px Arial;color:#666;flex:none}
.mf .pill{background:#222;color:#fff;border-radius:20px;padding:8px 16px;font-weight:700;font-size:14px}
.mf .chip{border-radius:16px;padding:6px 12px;background:#fff;border:1px solid #ddd;font-size:13px;font-weight:600}
"""

TABS = [("Fristen", "i-stamp"), ("Prüfen", "i-cam"), ("Verfahren", "i-par"), ("Akten", "i-folder"), ("Ich", "i-me")]


def tabbar(on, kind="t1"):
    out = []
    for n, ic in TABS:
        cls = ' class="on"' if n == on else ""
        if kind == "t2":
            out.append(f'<a{cls}>{n}</a>')
        else:
            out.append(f'<a{cls}><svg class="i"><use href="#{ic}"/></svg>{n}</a>')
    return f'<nav class="tb {kind}">' + "".join(out) + "</nav>"


def mftabs(on):
    items = [("Entdecken", "g-compass"), ("Meine Anträge", "g-list"), ("Profil", "g-user")]
    out = []
    for n, ic in items:
        col = "#111" if n == on else "#999"
        out.append(f'<a style="color:{col}"><svg class="i" style="width:25px;height:25px"><use href="#{ic}"/></svg>{n}</a>')
    return '<nav class="tb">' + "".join(out) + "</nav>"


def phone(body, tabs, mf=False, pid=""):
    cls = "ph mf" if mf else "ph"
    return (f'<div class="{cls}" id="{pid}"><div class="sb"><span>9:41</span><span>▮▮▮ ◔ ▬</span></div>'
            f'<div class="bd"{"" if tabs else " style=\"bottom:0\""}>{body}</div>{tabs}</div>')
