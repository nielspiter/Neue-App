# Design-Prüfung „Nachtbuch“ (Schlaf-Tagebuch und sanfter Wecker, blind, Runde 1) + eigene Entwürfe von Astra

App: Abends „Gute Nacht“ tippen (optional Abend-Notizen: Kaffee, Alkohol, Sport, Stress, Bildschirm, spätes Essen), das iPhone
weckt morgens sanft (Ton wird im gewählten Fenster langsam lauter, Sicherung über Mitteilungen). Morgens in Sekunden eintragen:
Gefühl 1–5, Einschlafdauer, Wachphasen, Notiz. Tagebuch je Nacht, Verlauf 7/30 Tage, Vergleich „Nächte mit Kaffee: Gefühl 2,9 statt 3,8“
(Zusammenhang, keine Ursache), Schlafprotokoll als PDF für den Arzttermin. Misst NICHTS (kein Mikrofon, keine Schlafphasen), keine
Diagnose, alles bleibt auf dem iPhone. Einsatz: abends im Bett bei wenig Licht, morgens verschlafen mit einer Hand. Zielgruppe:
Erwachsene 25–65 mit unruhigem Schlaf, Schichtarbeit, vor dem Arzttermin. 8 Sprachen. Menü: Nacht · Tagebuch · [Gute Nacht] · Verlauf · Ich.
Marktführer: Sleep Cycle (dunkles Nachtblau, große Weckzeit-Walze, Start-Knopf, Reiter Schlafen/Programme/Tagebuch/Statistik/Profil,
misst über Mikrofon). Vorgeschlagener Grundstil Stil 1 „Morgenröte“: Flieder #7A5AE0, Pfirsich #FFA98A, Grund #FAF2F6, Tinte #2B2541,
Plus Jakarta Sans, 20 px Ecken. Weitere: Stil 2 „Klar wie ein Befund“ (Weiß/Blau, Inter, 8 px), Stil 3 „Schwarz mit Leuchtfarbe“
(Schwarz, Pink/Gelb, Space Grotesk, 6 px), Stil 4 „Lavendel-Pastell“ (Quicksand, 28 px), Stil 5 „Mondlicht“ (Nachtblau, Mondgold, Libre Baskerville).

## Bilder
- `nachtbuch-1.jpg` … `nachtbuch-7.jpg`: je Bildschirm (1 Start „Nacht“, 2 Morgen-Eintrag, 3 Menüleiste, 4 Tagebuch, 5 Verlauf,
  6 Profil „Ich“, 7 Gesamtbild) fünf Varianten, unten nummeriert. Nr. 1 = M = Nachzeichnung des Marktführers (wird nie gebaut,
  kann nicht Platz 1 werden), Nr. 2–5 = eigene Varianten A–D, alle im Stil 1 gezeigt.
- `nachtbuch-grau-1.jpg` … `nachtbuch-grau-7.jpg`: Graustufen-Paare; links Marktführer, rechts Variante A.
- `nachtbuch-stile.jpg`: derselbe Start-Bildschirm in den Grundstilen 1–5.

## Aufgaben
1. Je Bildschirm 1–7 und je Variante A–D: Punkte 1–5 für A Hauptaufgabe schnell erledigt (25 %), B gut lesbar im echten Einsatz
   (nachts/morgens) (20 %), C ehrlich/vertrauenswürdig (15 %), D vertrauter Ablauf wie beim Marktführer – Ablauf, nicht Aussehen (10 %),
   E eigenständig, keiner Konkurrenz und keinem KI-Standard ähnlich (20 %), F gut baubar und robust (8 Sprachen, große Schrift,
   kleine iPhones) (10 %). Gewichtete Summe (max 5).
2. Sperrregeln je Variante (wer durchfällt, kann nicht Platz 1 werden): Abstand sichtbar ≥ 4 von 6 (Farbwelt, Schrift, Formen, Symbole,
   Startanordnung, Wortwahl); Abstand Aufbau ≥ 3 von 6 (Hauptelement, Anordnung, Diagrammart, Lage/Form Hauptknöpfe, Gruppierung/Menge,
   Aufteilung); Kein KI-Look: höchstens 1 verbotenes Muster (gleich runde Karten mit weichem Schatten, 2×2-Kacheln mit Zahl + grauem
   Untertitel, Symbol im farbigen Kreis vor jeder Zeile, „Guten Morgen, …“-Kopf, Fortschrittsring als Hauptelement, Verläufe Lila/Blau/Pastell
   oder Glas, Emoji, Funkel-/KI-Symbole, nur Systemschrift, überall Titel + grauer Untertitel, gleiche Abstände überall, zentrierte
   Leer-Zustände, Creme mit Grün/Rost, jede Seite nach derselben Schablone).
3. Je Bildschirm: dein Platz 1 (A–D) mit 1–3 konkreten Verbesserungen.
4. Graustufen: „dieselbe App“, „eine Kopie“ oder „eine klar andere App“?
5. Grundstile 1–5: welcher passt am besten (Lesbarkeit nachts und morgens, Vertrauen, Eigenständigkeit, kein KI-Look), welcher wirkt generisch?
6. Gesamturteil: „Wirkt die App wie mit KI-Standard gebaut (vibe-coded) oder wie von einer Design-Agentur gestaltet?“ mit Begründung,
   und die 2 stärksten eigenen Markenzeichen auf der Startseite (oder: fehlen).
7. EIGENE ENTWÜRFE (unabhängig, Inhaber 14.12. 18:35): Entwirf selbst 1 eigenen Grundstil (Name, Farben als Hex, Schrift aus Google Fonts,
   Ecken, Symbolstil, 1 Satz warum) und für die Bildschirme 1 Start, 2 Morgen-Eintrag, 4 Tagebuch, 5 Verlauf je 2 eigene Varianten als
   statisches HTML (Handy 390×844, alles in einer Datei je Variante, Farben/Schriften nur über CSS-Variablen --grund --karte --text
   --gedaempft --akzent --akzent2 --nacht, echte deutsche Beispielinhalte, keine Bilder von außen, kein KI-Look, eigenes Raster mit
   bewusster Ungleichheit, Diagramme passend zur Sache „Schlaf-Tagebuch“ erfunden). Jede Variante in einem eigenen ```html-Block
   mit Überschrift „Astra-<Bildschirm>-<1|2>“.
Antwort als Markdown mit einer Tabelle je Bildschirm (Variante, A–F, Summe, Abstand sichtbar x/6, Aufbau x/6, KI-Muster, besteht ja/nein), danach Teil 7.
