# Grundstile Heimtunnel (Projekt vpn). Alle Entwürfe nutzen nur diese CSS-Variablen.
# Gegenprobe gegen koordination/STILREGISTER.md (14.12.2026): keine dieser Schriften ist dort Haupt- oder Titelschrift.


def gf(q):
    return '<link href="https://fonts.googleapis.com/css2?%s&display=swap" rel="stylesheet">' % q


STILE = [
    dict(
        name="Liniennetz",
        inspiration="U-Bahn-Liniennetzplan (Wiener Linien-Plan, Haltestellen-Punkte, Umsteige-Ringe), nicht der Plan selbst",
        text="Ein Tunnel ist eine Strecke mit Halten – Handy, WLAN, Zuhause – und jeder in Wien kennt den Linienplan in der Station. "
             "Übernommen sind dicke Linien mit runden Enden, Haltestellen-Punkte, Umsteige-Ringe und knappe Stationsnamen; eigen sind das "
             "Linienviolett als einzige Hauptfarbe auf reinem Weiß, Umstiegs-Orange nur für Warnungen, die Funnel-Schriften und eine "
             "Menüleiste als Linie mit Stationen. Kein Dunkelblau, kein Schild.",
        vars={"--bg": "#FFFFFF", "--fg": "#16131A", "--mute": "#5F5A68", "--ac": "#7A2E9E", "--ac2": "#F59B00",
              "--warn": "#D2361E", "--on-ac": "#FFFFFF", "--card": "#F3F1F6", "--line": "#16131A", "--hair": "#D8D4DE",
              "--radius": "6px", "--stroke": "6px",
              "--font": "'Funnel Sans',Arial,sans-serif", "--font-head": "'Funnel Display','Arial Black',sans-serif",
              "--font-mono": "'Fragment Mono',Menlo,monospace"},
        fonts=gf("family=Funnel+Display:wght@500;700;800&family=Funnel+Sans:wght@400;500;700&family=Fragment+Mono"),
        formensprache="dicke Linien mit runden Enden (6 px), Haltestellen-Punkte und Umsteige-Ringe, Haarlinien statt Karten, 6-px-Ecken, keine Schatten",
        hauptelement_start="Strecke Handy · WLAN · Zuhause als waagrechte Linie mit drei Halten (gestrichelt = ungeschützt, durchgezogen = Tunnel) + WLAN-Zeugnis in drei Sätzen",
        diagrammart="Tagesband je Wochentag (Linie über 24 Std., geschützte Abschnitte dick), Liniennetz der Zuhause mit Abzweigen",
        hex="#7A2E9E Linienviolett (+ #F59B00 Umstieg-Orange nur für Warnungen)", hg="#FFFFFF Weiß",
        schrift="Funnel Sans / Funnel Display (+ Fragment Mono für Werte)",
        marke="empfehlung"),
    dict(
        name="Statuslampen",
        inspiration="Rückseite eines Heimrouters: mattes Gehäusegrau, Lüftungsschlitze, beschriftete Buchsen und die kleinen Status-LEDs (Power, WLAN, Online)",
        text="Der Router steht bei jedem im Flur – seine Leuchten versteht jeder: Bernstein heißt „tut sich was“, Grün heißt „läuft“. Übernommen sind die "
             "LED-Punkte, die Buchsen-Beschriftung in Versalien und die Schlitz-Muster; eigen sind das kühle Gehäusegrau, die Bai-Jamjuree-Titel und "
             "dass Farbe nur als Leuchtpunkt vorkommt, nie als Fläche.",
        vars={"--bg": "#D5D9DC", "--fg": "#16181A", "--mute": "#4C535A", "--ac": "#16181A", "--ac2": "#FF9500",
              "--warn": "#D92D27", "--on-ac": "#F2F4F5", "--card": "#E7EAEC", "--line": "#16181A", "--hair": "#AEB5BB",
              "--radius": "2px", "--stroke": "3px",
              "--font": "'Geologica',Arial,sans-serif", "--font-head": "'Bai Jamjuree',Arial,sans-serif",
              "--font-mono": "'Sometype Mono',Menlo,monospace"},
        fonts=gf("family=Bai+Jamjuree:wght@500;600;700&family=Geologica:wght@400;500;700&family=Sometype+Mono:wght@400;600"),
        formensprache="Gehäusegrau, 2-px-Ecken, Buchsen-Etiketten in Versalien, Lüftungsschlitz-Raster, Farbe nur als LED-Punkt",
        hauptelement_start="wie Liniennetz (Stil wechselt nur Aussehen)", diagrammart="wie Liniennetz",
        hex="#FF9500 LED-Bernstein (Flächen Schwarz #16181A)", hg="#D5D9DC Gehäusegrau",
        schrift="Geologica / Bai Jamjuree (+ Sometype Mono)", marke=""),
    dict(
        name="Zimmerkarte",
        inspiration="Hotel-Schlüsselkarte: Kunststoffkarte mit Magnetstreifen, Prägezahl, Gold-Aufdruck auf dunklem Grund",
        text="Fremde WLANs trifft man im Hotel – die Karte ist das, was dort „Zutritt“ bedeutet. Übernommen sind Kartenformat mit großem Radius, "
             "schwarzer Streifen und geprägte Ziffern; eigen sind Koralle statt Hotel-Gold als Hauptfarbe, Anthrazit statt Schwarz und die Wix-Madefor-Schriften.",
        vars={"--bg": "#1F1D24", "--fg": "#F5F1EA", "--mute": "#ABA5B3", "--ac": "#FF6B4F", "--ac2": "#E9C46A",
              "--warn": "#FF4F64", "--on-ac": "#1F1D24", "--card": "#2D2A33", "--line": "#F5F1EA", "--hair": "#46424F",
              "--radius": "16px", "--stroke": "4px",
              "--font": "'Wix Madefor Text',Arial,sans-serif", "--font-head": "'Wix Madefor Display',Arial,sans-serif",
              "--font-mono": "'Ubuntu Sans Mono',Menlo,monospace"},
        fonts=gf("family=Wix+Madefor+Display:wght@600;700;800&family=Wix+Madefor+Text:wght@400;600;700&family=Ubuntu+Sans+Mono:wght@400;600"),
        formensprache="Kartenformat mit 16-px-Radius, Magnetstreifen-Balken, geprägte Ziffern, Gold-Haarlinien",
        hauptelement_start="wie Liniennetz", diagrammart="wie Liniennetz",
        hex="#FF6B4F Koralle (+ #E9C46A Prägegold)", hg="#1F1D24 Anthrazit",
        schrift="Wix Madefor Text / Wix Madefor Display (+ Ubuntu Sans Mono)", marke=""),
    dict(
        name="Abfahrtstafel",
        inspiration="LED-Zugzielanzeiger am Bahnsteig und im Railjet (Bernstein-Punktmatrix auf Schwarz)",
        text="Im Zug ist das fremde WLAN am häufigsten – und die Punktmatrix-Tafel ist dort die vertrauteste Anzeige. Übernommen sind Punktmatrix-Titel, "
             "harte Ecken und Zeilen wie Abfahrten; eigen sind ruhiger Fließtext in Radio Canada Big statt Matrix überall und Orange-Rot nur für Warnungen.",
        vars={"--bg": "#0C0C0D", "--fg": "#F3F1EC", "--mute": "#94959A", "--ac": "#FFB21C", "--ac2": "#FF7A2F",
              "--warn": "#FF4A3D", "--on-ac": "#0C0C0D", "--card": "#18191B", "--line": "#FFB21C", "--hair": "#2E2F33",
              "--radius": "0px", "--stroke": "4px",
              "--font": "'Radio Canada Big',Arial,sans-serif", "--font-head": "'Doto','Courier New',monospace",
              "--font-mono": "'Doto','Courier New',monospace"},
        fonts=gf("family=Doto:wght@700;900&family=Radio+Canada+Big:wght@400;500;700"),
        formensprache="harte Ecken, Punktmatrix nur für Titel und Zahlen, Zeilen wie Abfahrten, Bernstein auf Schwarz",
        hauptelement_start="wie Liniennetz", diagrammart="wie Liniennetz",
        hex="#FFB21C Bernstein (+ #FF4A3D Warnrot)", hg="#0C0C0D Schwarz",
        schrift="Radio Canada Big / Doto", marke=""),
    dict(
        name="Patchfeld",
        inspiration="Netzwerk-Patchfeld im Technikschrank: nummerierte Ports, farbige Patchkabel (Pink, Blau), Beschriftungsstreifen",
        text="Wer seine FRITZ!Box selbst einrichtet, kennt das Gefühl, Kabel richtig zu stecken. Übernommen sind Port-Nummern, Kabelfarben als Zuordnung "
             "und weiße Beschriftungsstreifen; eigen sind Reddit-Sans-Schmalschrift, Pink als Hauptkabel und 8-px-Ecken wie Stecker.",
        vars={"--bg": "#E9ECEF", "--fg": "#111315", "--mute": "#565E66", "--ac": "#D92E78", "--ac2": "#0096CF",
              "--warn": "#E5481F", "--on-ac": "#FFFFFF", "--card": "#FFFFFF", "--line": "#111315", "--hair": "#C3C9CF",
              "--radius": "8px", "--stroke": "5px",
              "--font": "'Reddit Sans',Arial,sans-serif", "--font-head": "'Reddit Sans Condensed','Arial Narrow',sans-serif",
              "--font-mono": "'Reddit Mono',Menlo,monospace"},
        fonts=gf("family=Reddit+Sans:wght@400;500;700&family=Reddit+Sans+Condensed:wght@600;800&family=Reddit+Mono:wght@400;600"),
        formensprache="Port-Nummern, Kabelfarben als Zuordnung, weiße Beschriftungsstreifen, 8-px-Stecker-Ecken",
        hauptelement_start="wie Liniennetz", diagrammart="wie Liniennetz",
        hex="#D92E78 Kabel-Pink (+ #0096CF Kabel-Blau)", hg="#E9ECEF Schrankgrau",
        schrift="Reddit Sans / Reddit Sans Condensed (+ Reddit Mono)", marke=""),
]
