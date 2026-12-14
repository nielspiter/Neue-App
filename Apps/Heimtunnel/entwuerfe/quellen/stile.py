# Grundstile Homevia (Projekt vpn), Fassung 2 – LEICHT und MODERN (SOLL.md Nachträge 22:55 und 23:00, Auftrag 23:05).
# Alle Entwürfe nutzen nur diese CSS-Variablen. Alte, schwere Stile: ../alt/quellen/stile.py.
# Gegenprobe koordination/STILREGISTER.md (14.12.2026 23:30): SUSE, Parkinsans, Fustat sind bei keiner anderen App Haupt- oder Titelschrift.
# Prüfregel 23:00: Hintergrund nie warm/beige (Farbton 20–60° mit Sättigung 5–35 % bei hoher Helligkeit verboten) – siehe pruefe_hintergrund().
import colorsys


def gf(q):
    return '<link href="https://fonts.googleapis.com/css2?%s&display=swap" rel="stylesheet">' % q


STILE = [
    dict(
        name="Klarlicht",
        inspiration="Die kleine grüne Leuchte am Router auf einer weißen Wand: fast alles ist Weiß und feine Linie, Farbe ist nur der Zustand",
        text="Reines Weiß, eine schwarzgrüne Tinte und genau eine Farbe, die etwas bedeutet: Grün = Tunnel steht. Große, leichte Zahlen in SUSE Light, "
             "Haarlinien statt Kästen, 18-px-Rundungen nur am Hauptknopf und an Blättern. Der Status ist ein feiner Punkt, immer mit Wort daneben.",
        vars={"--bg": "#FFFFFF", "--fg": "#0E1A17", "--mute": "#66736F", "--ac": "#0E9F6E", "--ac2": "#E8A33D",
              "--warn": "#E0483E", "--ok": "#0E9F6E", "--on-ac": "#FFFFFF", "--card": "#F3F6F5", "--line": "#D9E1DE", "--hair": "#E8EDEB",
              "--radius": "18px", "--stroke": "2px", "--shadow": "0 1px 2px rgba(14,26,23,.04),0 8px 24px rgba(14,26,23,.06)", "--w-num": "300",
              "--font": "'SUSE',Arial,sans-serif", "--font-head": "'SUSE',Arial,sans-serif",
              "--font-mono": "'Azeret Mono',Menlo,monospace"},
        fonts=gf("family=SUSE:wght@200;300;400;500;600;700&family=Azeret+Mono:wght@300;400;500"),
        formensprache="Weiß, Haarlinien (1 px #E8EDEB), feiner Statuspunkt 8 px mit Wort, große leichte Zahlen (SUSE 300), ein grüner Akzent, weiche Schatten nur am Hauptknopf",
        hauptelement_start="Feine Strecke iPhone · WLAN · Zuhause (2-px-Linie, Punkte 10 px) unter einem großen leichten Ortsnamen; WLAN-Zeugnis als drei Sätze mit Haarlinien; breiter Knopf unten",
        diagrammart="Wochenleiste aus feinen 24-Std.-Linien (geschützte Stunden als grüne Strecke); große leichte Zahl „11 von 12“",
        hex="#0E9F6E Leuchtgrün (+ #E8A33D Bernstein-Punkt, #E0483E Rot-Punkt)", hg="#FFFFFF Weiß",
        schrift="SUSE / SUSE (+ Azeret Mono für Zahlen)",
        marke="empfehlung"),
    dict(
        name="Lagune",
        inspiration="Ruhiges Wasser an einem kühlen Morgen: kühles Hellgrau, weiße Blätter, ein frisches Türkis als Weg nach Hause",
        text="Kühles Hellgrau als Grund, weiße Blätter mit sehr weichem Schatten (wie Cal AI), Türkis als einziger Weg-Akzent, Koralle nur für Warnungen. "
             "Parkinsans gibt den Titeln eine freundliche, runde Moderne, Afacad bleibt beim Lesen ruhig. 22-px-Rundungen, keine Rahmen.",
        vars={"--bg": "#F4F6F9", "--fg": "#101826", "--mute": "#687285", "--ac": "#0A9BB0", "--ac2": "#7C5CFA",
              "--warn": "#F0624D", "--ok": "#0A9BB0", "--on-ac": "#FFFFFF", "--card": "#FFFFFF", "--line": "#DDE3EB", "--hair": "#E7ECF2",
              "--radius": "22px", "--stroke": "2px", "--shadow": "0 2px 6px rgba(16,24,38,.04),0 12px 32px rgba(16,24,38,.07)", "--w-num": "400",
              "--font": "'Afacad',Arial,sans-serif", "--font-head": "'Parkinsans',Arial,sans-serif",
              "--font-mono": "'Sometype Mono',Menlo,monospace"},
        fonts=gf("family=Parkinsans:wght@300;400;500;600&family=Afacad:wght@400;500;600&family=Sometype+Mono:wght@400;500"),
        formensprache="kühles Hellgrau, weiße Blätter mit weichem Schatten, 22-px-Rundungen, Türkis-Weg, Punkte statt Symbole",
        hauptelement_start="wie Klarlicht (Stil wechselt nur Aussehen)", diagrammart="wie Klarlicht",
        hex="#0A9BB0 Lagunentürkis (+ #F0624D Koralle für Warnungen)", hg="#F4F6F9 Kühles Hellgrau",
        schrift="Afacad / Parkinsans (+ Sometype Mono)", marke=""),
    dict(
        name="Stillgrau",
        inspiration="Ein moderner Lichtschalter aus mattem Weiß: Grafit-Schrift, ein einziger Funke Limette für „an“",
        text="Weiß mit hellgrauen Flächen, Grafit als Knopf (Pille), Limette als einziges Zeichen für „geschützt“ – fast monochrom, sehr ruhig. "
             "Fustat mit großen, dünnen Zahlen; Linien 1 px; 14-px-Rundungen. Wirkt wie ein hochwertiges Gerät, nicht wie ein Sicherheitsprogramm.",
        vars={"--bg": "#FFFFFF", "--fg": "#17181B", "--mute": "#6E7178", "--ac": "#17181B", "--ac2": "#B8E04A",
              "--warn": "#E5484D", "--ok": "#5FA80F", "--on-ac": "#FFFFFF", "--card": "#F4F4F5", "--line": "#E2E3E6", "--hair": "#ECEDEF",
              "--radius": "14px", "--stroke": "2px", "--shadow": "0 1px 2px rgba(0,0,0,.04),0 6px 20px rgba(0,0,0,.05)", "--w-num": "200",
              "--font": "'Fustat',Arial,sans-serif", "--font-head": "'Fustat',Arial,sans-serif",
              "--font-mono": "'Azeret Mono',Menlo,monospace"},
        fonts=gf("family=Fustat:wght@200;300;400;500;600;700&family=Azeret+Mono:wght@300;400;500"),
        formensprache="fast monochrom, Grafit-Pillen, Limettenpunkt für „an“, 1-px-Linien, 14-px-Rundungen",
        hauptelement_start="wie Klarlicht", diagrammart="wie Klarlicht",
        hex="#17181B Grafit (+ #B8E04A Limette, #5FA80F Grün für Text)", hg="#FFFFFF Weiß",
        schrift="Fustat / Fustat (+ Azeret Mono)", marke=""),
]


def pruefe_hintergrund(hexv):
    """True = erlaubt (nicht beige/creme). Regel SOLL.md 23:00 Nr. 3."""
    r, g, b = (int(hexv[i:i + 2], 16) / 255 for i in (1, 3, 5))
    h, l, s = colorsys.rgb_to_hls(r, g, b)
    warm = 20 / 360 <= h <= 60 / 360
    return not (warm and 0.05 <= s <= 0.35 and l >= 0.85) and not (warm and s > 0.35 and l >= 0.9)


for _s in STILE:
    for _k in ("--bg", "--card"):
        assert pruefe_hintergrund(_s["vars"][_k]), (_s["name"], _k)
