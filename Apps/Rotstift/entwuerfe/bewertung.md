# Bewertung Entwürfe v2 (leicht und modern, Projektstandard Design 14.12. 23:25) · Hausaufgaben-Hilfe (Arbeitsname Margino)

Alte Entwürfe (Heftrand, Serifen, Rot, Stempel) fallen durch den Standard → `alt/`. Neu: 3 Grundstile, je Bildschirm 1 Gauth-Nachzeichnung + 4 eigene (`auswahl.html`, Bilder `bilder/`).
Gewichte: A Klarheit/Nutzen 25 · B Bedienung 20 · C Lesbarkeit 15 · D Vollständigkeit 10 · E Eigenständigkeit/kein KI-Look 20 · F Machbarkeit 10.

| Bildschirm | Variante | Claude | Zweitprüfer (blind, Unter-Agent) |
|---|---|---|---|
| Start | A Heute in einem Blick | **8,6** | **8,60** |
| Start | B Woche als Leiste | 7,1 | 7,15 |
| Start | C Kamera im Rahmen | 6,9 (Aufbau zu nah an Gauth) | 7,15 |
| Start | D Was prüfen wir? | 7,4 | 7,30 |
| Ergebnis | A Korrigiert, mit Randspalte | **8,7** | **8,55** |
| Ergebnis | B Foto mit Zeichen | 7,2 | 7,35 |
| Ergebnis | C Erst die Fehler | 8,2 | 8,40 |
| Ergebnis | D Zwei Spalten | 6,8 | 6,85 |
| Lernstand | A Fehler-Strichliste | **8,7** | **8,55** |
| Lernstand | B Fächer mit feinen Balken | 7,0 | 7,05 |
| Lernstand | C Wochenlinie | 7,3 | 7,30 |
| Lernstand | D Kalender-Punkte | 6,2 | 6,05 |

Platz 1 je Bildschirm: einig (A/A/A).

Grundstil: Claude zuerst „Lila Stift“, Zweitprüfer „Graphit + Marker“ (Lila wirke wie typische KI-App-Farbe; Graphit/Gelb am nächsten an Cal AI und „Studio“).
Da „kein KI-Look“ Vorrang hat, übernimmt Claude das Argument: **vorläufiger Platz 1 Graphit + Marker** (Weiß, Graphit-Pillenknopf, Textmarker-Gelb #FFE45C nur unter Fehlern/Wichtigem, Manrope bzw. SF Pro, Radius 16). Astra entscheidet mit (Runde 1).

Blindtest Zweitprüfer: Lila – leicht ja mit Abstrichen / eher KI-Standard / keine Gauth-Kopie; Orange – teils / eher Studio / nein; Graphit – ja, am nächsten an Cal AI / Studio / nein.
Abstand zu Gauth (Platz 1): sichtbar 6/6 (Farbe, Schrift, Formen, Symbole, Startanordnung, Wortwahl), Aufbau Start 5/6, Ergebnis 5/6, Lernstand 6/6.
Markenzeichen: Randspalte (Korrekturzeichen im Rand), Strichliste (Fehlerarten als Fünferstriche).

Verbesserungen für die nächste Runde (Zweitprüfer):
1. ✕ muss sich deutlich von ✓ abheben → umgesetzt: ✕ und ½ auf Textmarker-Gelb, ✓ schlicht.
2. Im Ergebnis Fehler nach oben (Element aus C „Erst die Fehler“), richtige Aufgaben als eine Zeile.
3. Je Aufgabe kleiner Foto-Ausschnitt zum Abgleichen; Kamera-Symbol auf „Arbeit prüfen“; echte Symbole in der Menüleiste.

Eingebaut (App): Recipe.swift Grundstil Graphit + Marker (Dunkelmodus: Graphit wird fast Weiß), Serifen entfernt, Notenstempel → feiner Ring ohne Schräglage, Ampelfarben → Graphit + Marker.
