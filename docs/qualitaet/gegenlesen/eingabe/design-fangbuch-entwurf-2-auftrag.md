# Auftrag: Eigene Entwürfe für die Angel-App (Arbeitsname Fangbuch, Name wird gerade gewählt: Pescala/Pescanota) – Fassung 2, leicht und modern
(Astra, unabhängig; Projektstandard Design 14.12. 23:25, SOLL.md 22:55/23:00 – bindend und vorrangig vor allen älteren Beispielen)

STANDARD: Hintergrund Weiß #FFFFFF oder kühles Hellgrau #F6F7F9…#FAFAFB; Karten fein (Radius 16–24, Schatten höchstens 0 4 16 rgba(0,0,0,.05) oder Linie #ECEDF0);
Schrift SF Pro (gern SF Pro Rounded für Zahlen) oder moderne Grotesk (Manrope, Plus Jakarta Sans, Inter u. ä.), keine Serifen-Titel; große Zahlen leicht (40–56 pt),
Titel semibold, Nebentext #6B7280; viel Weißraum, 8er-Raster, wenige Elemente, EIN Hauptknopf (Pillenform, schwarz oder Akzent); feine Linien-Symbole.
Akzentfarbe: EINE frische Farbe; für diese App ist **Petrol-Türkis (kühl)** reserviert (Ton frei wählbar, z. B. #0E9AA7…#0891B2); zweite Wahl Kobaltblau.
VERBOTEN: Beige/Creme/Sand/Papier, Braun/Ocker/Oliv/Weinrot/Terrakotta/Waldgrün, Chartreuse, Stempel, Etiketten, Kapitälchen-Überschriften über jedem Kasten,
dicke dunkle Rahmen oder Bänder, Retro, klobige Knöpfe, Folien-Optik. Ampelfarben (geschont/zu klein vs. darf mit) nur als Status, sparsam.

App: Fang fotografieren → KI erkennt Art und schätzt die Länge (ehrlich als Spanne, z. B. „52–58 cm“, Messbrett-Nachmessen möglich) → Prüfung Schonzeit
und Mindestmaß der Region (Urteil „darf mit / zurücksetzen / selbst prüfen“) → privates Fangbuch mit Statistik und Beißzeiten; alles nur auf dem iPhone,
kein soziales Netzwerk. Marktführer Fishbrain (Feed, Karte, Community, blau/weiß, großer Plus-Knopf). Soll-Konzept: design-fangbuch-soll.md.
Menüleiste unten: Heute · Gewässer · [Fang, Mittelknopf] · Beißzeit · Ich.
Bildschirme: 1 Heute (Datum, Gewässer/Köder, Schonzeit heute, heutige Fänge, Knopf Fang eintragen), 2 Fang-Ergebnis (Foto, Art + Sicherheit, Länge als Spanne,
Urteil, Nachmessen, Speichern), 3 Gewässer (Liste mit Fängen, Arten, bestem Köder), 4 Fangbuch (Liste nach Tag, Suche, Filter je Art), 5 Statistik
(Fänge, Arten, Rekorde je Art, Köder), 6 Beißzeit (24-h-Bild der eigenen Fänge, beste Fenster, Schonzeit-Kalender), 7 Ich (Kopf mit Zahlen, Region, Regeln,
Sprache, Abo, Datenschutz).

Regeln: Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als Fishbrain; ≥ 2 eigene Markenzeichen auf dem Start (z. B. feine Längenskala, Schonzeit-Band).
Kein KI-Look: keine 2×2-Kacheln mit Zahl und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, keine Verläufe/Glas, keine Emoji,
keine Funkel-Symbole; echte Beispielinhalte (Hecht 64 cm, Ammersee, Gummifisch 12 cm; deutsch, Zentimeter; keine echten Marken). 8 Sprachen (lange Wörter).

Liefere:
1. DREI eigene, klar verschiedene leichte Grundstile (Name, Inspiration 1 Satz, Schriftpaar, CSS-Variablen
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num). Nenne Deinen Favoriten.
2. Für JEDEN der 7 Bildschirme 2 Varianten im Favoriten-Stil (14) als statisches HTML: je ```html … ``` mit Zeile davor
   „### <Nr>-<a|b> <Name>: <ein Satz Unterschied zu Fishbrain>“. Jeder Block EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>,
   Inline-Styles, Farben/Schriften/Ecken nur über var(--…), kein Script, keine Bilder von außen, je Block ≤ 6 KB.
3. Empfehlung je Bildschirm (a/b) mit Begründung.
