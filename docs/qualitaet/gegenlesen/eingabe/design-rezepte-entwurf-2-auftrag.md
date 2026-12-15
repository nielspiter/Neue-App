# Auftrag: Eigene Entwürfe nach dem neuen Projektstandard Design (Astra, unabhängig; DESIGN_STANDARD.md, Inhaber 14.12. 23:25)

App: Rezepte sammeln (Instagram, TikTok, Webseiten, Kochbuch-Fotos), Woche planen, Einkaufsliste mit zusammengezählten Zutaten („3 Zitronen · aus 2 Rezepten“),
Kochmodus; kein Konto, alles auf dem iPhone; 8 Sprachen. Soll: design-rezepte-soll.md. Marktführer ReciMe: Bilder m-1 … m-8 (1 Start, 2 Rezept speichern,
3 Prüfen nach Import, 4 Rezept, 5 Kochmodus, 6 Wochenplan, 7 Einkaufsliste, 8 Kochbücher).
Verbindlicher Standard (beiliegend DESIGN_STANDARD.md): leicht, modern, wie Cal AI – Weiß/kühles Hellgrau, feine Karten (Radius 16–24, sehr leichte Schatten oder feine
Linie), SF Pro bzw. moderne Grotesk, große leichte Zahlen, viel Weißraum, ein klarer Pillen-Hauptknopf, feine Linien-Symbole, EINE frische Akzentfarbe (nicht Rot,
Grün, Braun, Ocker, Oliv, Weinrot, Terrakotta). Verboten: Papier, Stempel, Großbuchstaben-Etiketten, dicke Rahmen, dunkle Bänder, Retro. Abstand zum Marktführer:
≥ 3 von 6 Aufbau-Punkten je Bildschirm anders; Menüleiste nicht schwarz mit rundem Plus. 2 eigene Markenzeichen auf dem Start.

Liefere:
1. Einen Grundstil: Name, Akzentfarbe (hell/dunkel), Tönung, Begründung, und die CSS-Variablen --bg --card --ink --sub --line --ac --onac --tint --radius --shadow --font.
2. Je Bildschirm 1–8 EINE Variante als statisches HTML (je ein Codeblock ```html … ``` mit Zeile davor „### <Nr> <Name>: <ein Satz Unterschied zum Marktführer>“),
   EIN Element <div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>,
   Inline-Styles nur über die Variablen, kein Script, keine Bilder von außen, je Block höchstens ca. 5 KB, echte deutsche Beispielinhalte.
3. Je Bildschirm A–F-Selbstbewertung (A25 B20 C15 D10 E20 F10) in einer Tabelle.
