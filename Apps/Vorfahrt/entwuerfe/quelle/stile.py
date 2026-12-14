"""Drei helle, moderne Grundstile v2 (SOLL.md 9d). Vorbild Cal AI: weiß, luftig, leichte große Zahlen, Haarlinien."""
SIGN = {"--sr": "#D7262B", "--sw": "#FFFFFF", "--sy": "#FFC400", "--sk": "#111111"}
FB = "'Segoe UI', system-ui, -apple-system, sans-serif"


def gf(fam):
    return f'<link href="https://fonts.googleapis.com/css2?family={fam.replace(" ", "+")}:wght@300;400;600&display=swap" rel="stylesheet">'


STILE = [
    dict(
        name="Etappe", schluessel="s1",
        inspiration="Das App-Symbol selbst: reines Weiß wie ein leeres Blatt, Asphaltschwarz als Schrift, Markengelb nur als Leuchtstift – "
                    "so, wie man beim Lernen die eine wichtige Zahl anstreicht.",
        text="Weiß, viel Luft, eine Schrift (Nata Sans) in 300/400/600. Große Zahlen sind leicht (300), nicht fett. Das Markengelb #FFD23F "
             "erscheint nur zweimal: als Leuchtstift-Strich unter der Schlüsselzahl und als gefahrener Teil der heutigen Etappe "
             "(Fahrstreifen mit 2 Lücken wie im Etappen-E). Knöpfe schwarz und rund, Linien 1 px, keine Schatten.",
        form="16 px Ecken (Flächen), runde Knöpfe (Pillenform), Haarlinien 1 px #E6E8EB, keine Schatten, Fahrstreifen-Motiv mit 2 Lücken",
        vars={"--bg": "#FFFFFF", "--fg": "#121417", "--mute": "#6B7178", "--line": "#E6E8EB", "--card": "#F5F6F8",
              "--btn": "#121417", "--onbtn": "#FFFFFF", "--mark": "#FFD23F", "--hl": "#FFD23F", "--ac": "#121417", "--onac": "#FFFFFF",
              "--ok": "#1F9D63", "--warn": "#E08A00", "--bad": "#E5484D", "--radius": "16px", "--radius-s": "12px",
              "--shadow": "none", "--font": f"'Nata Sans', {FB}", **SIGN},
        fonts=gf("Nata Sans"), familie="Nata Sans",
        hauptfarbe="#121417 Schrift + #FFD23F Leuchtstift", hintergrund="#FFFFFF", schrift="Nata Sans 300/400/600", marke="empfehlung"),
    dict(
        name="Grüne Welle", schluessel="s2",
        inspiration="Grüne Welle auf einer Hauptstraße: eine Ampel nach der anderen springt auf Grün – du kommst ohne Halt durch.",
        text="Kühles Hellgrau #F4F6F8 als Grund, weiße Flächen mit kaum sichtbarem Schatten, Ampelgrün #0FA968 für Knopf und „richtig“, "
             "ein winziges Gelb nur für „heute“. Schrift Kantumruy Pro 300/400/600, große leichte Zahlen.",
        form="20 px Ecken, weiße Flächen mit Schatten 0 1px 2px rgba(16,24,40,.05), Haarlinien 1 px #E2E6EA, grüne Pillen-Knöpfe",
        vars={"--bg": "#F4F6F8", "--fg": "#14181C", "--mute": "#687079", "--line": "#E2E6EA", "--card": "#FFFFFF",
              "--btn": "#0FA968", "--onbtn": "#FFFFFF", "--mark": "#FFD23F", "--hl": "#C9EFDD", "--ac": "#0FA968", "--onac": "#FFFFFF",
              "--ok": "#0FA968", "--warn": "#E39B0B", "--bad": "#E5484D", "--radius": "20px", "--radius-s": "14px",
              "--shadow": "0 1px 2px rgba(16,24,40,.05)", "--font": f"'Kantumruy Pro', {FB}", **SIGN},
        fonts=gf("Kantumruy Pro"), familie="Kantumruy Pro",
        hauptfarbe="#0FA968 Ampelgrün (+ #FFD23F für heute)", hintergrund="#F4F6F8 kühles Hellgrau", schrift="Kantumruy Pro 300/400/600", marke=""),
    dict(
        name="Morgenfahrt", schluessel="s3",
        inspiration="Früh am Morgen auf leerer Straße: klares Licht, kühles Grau, nur das Rot der Verkehrszeichen leuchtet.",
        text="Weiß mit kühlen Grautönen, ein sparsames Schildrot #F0473C nur für den Hauptknopf und die eine wichtige Zahl. "
             "Schrift Ysabeau Office 300/400/600, offen und freundlich, große leichte Zahlen.",
        form="14 px Ecken, Haarlinien 1 px #E7E9EE, keine Schatten, roter Pillen-Knopf, Leuchtstift in hellem Rot",
        vars={"--bg": "#FFFFFF", "--fg": "#16181D", "--mute": "#6E7480", "--line": "#E7E9EE", "--card": "#F4F5F8",
              "--btn": "#F0473C", "--onbtn": "#FFFFFF", "--mark": "#F0473C", "--hl": "#FDD9D6", "--ac": "#F0473C", "--onac": "#FFFFFF",
              "--ok": "#1E9E6A", "--warn": "#D88A0B", "--bad": "#D9342B", "--radius": "14px", "--radius-s": "10px",
              "--shadow": "none", "--font": f"'Ysabeau Office', {FB}", **SIGN},
        fonts=gf("Ysabeau Office"), familie="Ysabeau Office",
        hauptfarbe="#F0473C Schildrot (sparsam)", hintergrund="#FFFFFF", schrift="Ysabeau Office 300/400/600", marke=""),
]
