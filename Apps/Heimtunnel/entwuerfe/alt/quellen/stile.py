# Grundstile Heimtunnel (Projekt vpn). Alle Entwürfe nutzen nur diese CSS-Variablen.
# Gegenprobe gegen koordination/STILREGISTER.md (14.12.2026): keine dieser Schriften ist dort Haupt- oder Titelschrift.


def gf(q):
    return '<link href="https://fonts.googleapis.com/css2?%s&display=swap" rel="stylesheet">' % q


STILE = [
    dict(
        name="Statuslampen",
        inspiration="Rückseite und Front eines Heimrouters: mattes Gehäusegrau, beschriftete Buchsen, Wipp-/Schiebeschalter und die kleinen Status-Leuchten",
        text="Der Router steht bei jedem im Flur – seine Leuchten versteht jeder: Grün „läuft“, Bernstein „Achtung/ungewiss“, Rot „Problem“. Übernommen sind "
             "Leuchtpunkte, Wipp- und Schiebeschalter, kleine Buchsen-Etiketten und Tasten mit dickerer Unterkante; eigen sind das kühle Gehäusegrau, "
             "Bai-Jamjuree-Titel mit Geologica-Text und dass Farbe nur als Leuchte vorkommt, Flächen bleiben Schwarz/Grau. Kein Dunkelblau, kein Schild.",
        vars={"--bg": "#DDE0E3", "--fg": "#16181A", "--mute": "#4A5056", "--ac": "#16181A", "--ac2": "#F29100",
              "--warn": "#B3241D", "--ok": "#1E9E4A", "--on-ac": "#F2F4F5", "--card": "#ECEEF0", "--line": "#16181A", "--hair": "#B4BAC0",
              "--radius": "4px", "--stroke": "4px",
              "--font": "'Geologica',Arial,sans-serif", "--font-head": "'Bai Jamjuree',Arial,sans-serif",
              "--font-mono": "'Sometype Mono',Menlo,monospace"},
        fonts=gf("family=Bai+Jamjuree:wght@500;600;700&family=Geologica:wght@400;500;700&family=Sometype+Mono:wght@400;600"),
        formensprache="Gehäusegrau, 4-px-Ecken, Leuchtpunkte (grün/bernstein/rot) statt Farbflächen, Wippschalter und Tasten mit dicker Unterkante, kleine Buchsen-Etiketten",
        hauptelement_start="Strecke iPhone · WLAN · Zuhause als Anzeige-Feld mit Leuchten + drei Prüf-Leuchten in Worten mit „gemessen/vermutet“ + Wippschalter „aus | Nach Hause tunneln“",
        diagrammart="Zählwerk (11/12) und 24-Std.-Tagesbänder je Wochentag; Netzplan der Zuhause mit Leitungen; Leuchtenreihe als Einrichtungs-Fortschritt",
        hex="#16181A Gehäuseschwarz (Leuchten #1E9E4A / #F29100 / #B3241D)", hg="#DDE0E3 Gehäusegrau",
        schrift="Geologica / Bai Jamjuree (+ Sometype Mono für Zählwerk und Preis)",
        marke="empfehlung"),
    dict(
        name="Schaltplan",
        inspiration="Elektro-Schaltplan im Sicherungskasten: Rasterpapier, Leitungen mit Knotenpunkten, Schalter-Zeichen, rote Prüfmarkierungen (ersetzt „Liniennetz“, das blind als KI-Standard galt)",
        text="Wer einen Heimtunnel baut, legt eine Leitung – der Schaltplan ist das Blatt dazu. Übernommen sind Knotenpunkte, feine Leitungen und die rote "
             "Prüfer-Markierung; eigen sind Anek-Latin-Schmalschrift, Zinnober als einzige Farbe und blassgraues Rasterpapier statt Weiß.",
        vars={"--bg": "#F1F2EE", "--fg": "#15171A", "--mute": "#55595F", "--ac": "#C2381A", "--ac2": "#15171A",
              "--warn": "#C2381A", "--ok": "#15171A", "--on-ac": "#FFFFFF", "--card": "#E4E6E1", "--line": "#15171A", "--hair": "#C9CCC5",
              "--radius": "0px", "--stroke": "3px",
              "--font": "'Spline Sans',Arial,sans-serif", "--font-head": "'Anek Latin','Arial Narrow',sans-serif",
              "--font-mono": "'Victor Mono',Menlo,monospace"},
        fonts=gf("family=Anek+Latin:wdth,wght@75,600;75,800&family=Spline+Sans:wght@400;500;700&family=Victor+Mono:wght@400;600"),
        formensprache="Rasterpapier, 0-px-Ecken, 3-px-Leitungen mit Knotenpunkten, Zinnober nur als Prüfmarkierung",
        hauptelement_start="wie Statuslampen (Stil wechselt nur Aussehen)", diagrammart="wie Statuslampen",
        hex="#C2381A Prüfer-Zinnober", hg="#F1F2EE Rastergrau",
        schrift="Spline Sans / Anek Latin (+ Victor Mono)", marke=""),
    dict(
        name="Zimmerkarte",
        inspiration="Bedruckte Hotel-Schlüsselkarte: kräftig gefärbter Kunststoff, schwarzer Magnetstreifen, geprägte Zimmernummer (nachgebessert: vorher dunkel mit Koralle, blind als KI-Standard eingestuft)",
        text="Fremde WLANs trifft man im Hotel – die Karte ist dort das Zeichen für „Zutritt“. Jetzt als kräftige Welt: ganze Fläche Korallrot wie die Karte, "
             "Schwarz für Schrift und Streifen, Weiß nur für Felder; 16-px-Kartenecken und Wix-Madefor-Schriften.",
        vars={"--bg": "#FF7A5C", "--fg": "#17130F", "--mute": "#4A2016", "--ac": "#17130F", "--ac2": "#FFFFFF",
              "--warn": "#17130F", "--ok": "#FFFFFF", "--on-ac": "#FF7A5C", "--card": "#FFD9CE", "--line": "#17130F", "--hair": "#E0543A",
              "--radius": "16px", "--stroke": "5px",
              "--font": "'Wix Madefor Text',Arial,sans-serif", "--font-head": "'Wix Madefor Display',Arial,sans-serif",
              "--font-mono": "'Ubuntu Sans Mono',Menlo,monospace"},
        fonts=gf("family=Wix+Madefor+Display:wght@600;700;800&family=Wix+Madefor+Text:wght@400;600;700&family=Ubuntu+Sans+Mono:wght@400;600"),
        formensprache="ganze Fläche Kartenfarbe, 16-px-Kartenecken, schwarze Magnetstreifen-Balken, weiße Felder",
        hauptelement_start="wie Statuslampen", diagrammart="wie Statuslampen",
        hex="#FF7A5C Kartenkoralle (Fläche) + #17130F Schwarz", hg="#FF7A5C Koralle",
        schrift="Wix Madefor Text / Wix Madefor Display (+ Ubuntu Sans Mono)", marke=""),
    dict(
        name="Abfahrtstafel",
        inspiration="LED-Zugzielanzeiger am Bahnsteig und im Railjet (Bernstein-Punktmatrix auf Schwarz)",
        text="Im Zug ist das fremde WLAN am häufigsten – und die Punktmatrix-Tafel ist dort die vertrauteste Anzeige. Übernommen sind Punktmatrix-Titel, "
             "harte Ecken und Zeilen wie Abfahrten; eigen sind ruhiger Fließtext in Radio Canada Big und Orange-Rot nur für Warnungen. "
             "Einwand Zweitprüfer: Punktmatrix schwer lesbar – im Bau nur für Zahlen.",
        vars={"--bg": "#0C0C0D", "--fg": "#F3F1EC", "--mute": "#94959A", "--ac": "#FFB21C", "--ac2": "#FF7A2F",
              "--warn": "#FF4A3D", "--ok": "#FFB21C", "--on-ac": "#0C0C0D", "--card": "#18191B", "--line": "#FFB21C", "--hair": "#2E2F33",
              "--radius": "0px", "--stroke": "4px",
              "--font": "'Radio Canada Big',Arial,sans-serif", "--font-head": "'Doto','Courier New',monospace",
              "--font-mono": "'Doto','Courier New',monospace"},
        fonts=gf("family=Doto:wght@700;900&family=Radio+Canada+Big:wght@400;500;700"),
        formensprache="harte Ecken, Punktmatrix nur für Titel und Zahlen, Zeilen wie Abfahrten, Bernstein auf Schwarz",
        hauptelement_start="wie Statuslampen", diagrammart="wie Statuslampen",
        hex="#FFB21C Bernstein (+ #FF4A3D Warnrot)", hg="#0C0C0D Schwarz",
        schrift="Radio Canada Big / Doto", marke=""),
    dict(
        name="Patchfeld",
        inspiration="Netzwerk-Patchfeld im Technikschrank: nummerierte Ports, farbige Patchkabel (Pink, Blau), Beschriftungsstreifen",
        text="Wer seine FRITZ!Box selbst einrichtet, kennt das Gefühl, Kabel richtig zu stecken. Übernommen sind Port-Nummern, Kabelfarben als Zuordnung "
             "und weiße Beschriftungsstreifen; eigen sind Reddit-Sans-Schmalschrift, Pink als Hauptkabel und 8-px-Ecken wie Stecker.",
        vars={"--bg": "#E9ECEF", "--fg": "#111315", "--mute": "#565E66", "--ac": "#C8266D", "--ac2": "#0096CF",
              "--warn": "#C8401A", "--ok": "#0096CF", "--on-ac": "#FFFFFF", "--card": "#FFFFFF", "--line": "#111315", "--hair": "#C3C9CF",
              "--radius": "8px", "--stroke": "5px",
              "--font": "'Reddit Sans',Arial,sans-serif", "--font-head": "'Reddit Sans Condensed','Arial Narrow',sans-serif",
              "--font-mono": "'Reddit Mono',Menlo,monospace"},
        fonts=gf("family=Reddit+Sans:wght@400;500;700&family=Reddit+Sans+Condensed:wght@600;800&family=Reddit+Mono:wght@400;600"),
        formensprache="Port-Nummern, Kabelfarben als Zuordnung, weiße Beschriftungsstreifen, 8-px-Stecker-Ecken",
        hauptelement_start="wie Statuslampen", diagrammart="wie Statuslampen",
        hex="#C8266D Kabel-Pink (+ #0096CF Kabel-Blau)", hg="#E9ECEF Schrankgrau",
        schrift="Reddit Sans / Reddit Sans Condensed (+ Reddit Mono)", marke=""),
]
