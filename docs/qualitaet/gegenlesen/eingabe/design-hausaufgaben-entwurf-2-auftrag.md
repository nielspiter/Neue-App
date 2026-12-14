# Auftrag: Hausaufgaben-Hilfe (Arbeitsname Margino) – Fassung 2, leicht und modern: (A) eigene Entwürfe, (B) blinde Bewertung unserer Entwürfe
(Astra, unabhängig; Projektstandard Design 14.12. 23:25, SOLL.md 22:55/23:00 – bindend und vorrangig vor allen älteren Beispielen. Ersetzt den alten Auftrag design-hausaufgaben-entwurf-1.)

STANDARD: Hintergrund Weiß #FFFFFF oder kühles Hellgrau #F6F7F9…#FAFAFB; Karten fein (Radius 16–24, Schatten höchstens 0 4 16 rgba(0,0,0,.05) oder Linie #ECEDF0);
Schrift SF Pro (gern SF Pro Rounded für Zahlen) oder moderne Grotesk (Manrope, Plus Jakarta Sans, Inter u. ä.), keine Serifen-Titel; große Zahlen leicht (40–56 pt),
Titel semibold, Nebentext #6B7280; viel Weißraum, 8er-Raster, wenige Elemente, EIN Hauptknopf (Pillenform, schwarz oder Akzent); feine Linien-Symbole.
Akzent: EINE frische Farbe. Bereits von anderen Apps belegt: Kobalt, Himmelblau, Petrol/Türkis, Violett, Limette, Koralle. Frei z. B.: Schwarz/Monochrom + Textmarker-Gelb, Lila-Pink, Orange.
VERBOTEN: Beige/Creme/Papier, Braun/Ocker/Oliv/Weinrot/Rot/Terrakotta/Waldgrün, Stempel, Etiketten, Kapitälchen-Überschriften, dicke Rahmen/Bänder, Retro, klobige Knöpfe.

App: ELTERN fotografieren die fertige Arbeit des Kindes (bis 4 Seiten); die App PRÜFT statt vorzurechnen: Korrekturzeichen je Aufgabe (Haken, halber Haken, Kreuz),
Punkte, Notenvorschlag (DE 1–6), Erklärung „Für mich“ / „Fürs Kind“, 3 Übungen, Nachbereitung, Mappe, Lernstand (typische Fehler). Alles nur auf dem iPhone.
Marktführer Gauth: Vollbild-Kamera als Start, Fächer-Karussell, schwarz/rot, Lösung mit Schritten, Chatzeile. Soll: design-hausaufgaben-soll.md (älter, Bildwelt dort überholt).
Menüleiste: Heute · Mappe · Lernstand · Profil. Bildschirme: 1 Start (Heute), 2 Ergebnis (Korrektur), 3 Lernstand.

(A) Liefere DREI eigene leichte Grundstile (Name, Inspiration 1 Satz, Schriftpaar, CSS-Variablen --bg --card --fg --mute --line --ac --onac --hl --r --font --num),
nenne den Favoriten; dann für jeden der 3 Bildschirme 2 Varianten im Favoriten-Stil als statisches HTML: je ```html … ``` mit Zeile davor
„### <Nr>-<a|b> <Name>: <ein Satz Unterschied zu Gauth>“, EIN Element <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">…</div>,
Inline-Styles, kein Script, keine externen Bilder, je Block ≤ 6 KB. Kein KI-Look: keine 2×2-Kacheln, kein Symbol im Farbkreis vor jeder Zeile, keine Begrüßung, keine Verläufe, kein Emoji.

(B) Bewerte blind UNSERE Entwürfe (Bilder): grundstile.jpg = 3 Grundstile (Zeile 1 Lila Stift, Zeile 2 Leuchtorange, Zeile 3 Graphit + Marker; je Start/Ergebnis/Lernstand);
bildschirm-1/2/3.jpg = je 5 Varianten V1..V5 von links, V1 = Gauth-Nachzeichnung (nicht wählbar). Punkte 1–10 nach A Klarheit 25 %, B Bedienung 20 %, C Lesbarkeit 15 %,
D Vollständigkeit 10 %, E Eigenständigkeit/kein KI-Look 20 %, F Machbarkeit SwiftUI 10 %; Platz 1 je Bildschirm; bester Grundstil; Blindtest je Stil
(a) leicht wie Cal AI? (b) menschliches Studio oder KI-Standard? (c) Gauth-Kopie?

(C) Gesamturteil: Welche Lösung (deine oder unsere) ist je Bildschirm und beim Grundstil die beste? Tabelle mit Begründung, dann max. 5 Verbesserungen.
