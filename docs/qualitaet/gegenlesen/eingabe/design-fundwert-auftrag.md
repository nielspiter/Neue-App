# Design-Prüfung „Fundwert“ (blind, Runde 1)

App: Antiquität, Kunst oder altes Möbelstück mit 1–4 Fotos aufnehmen; die App sagt, was es ist, aus welcher Zeit, den Wert als
Spanne in Euro (nie Einzelpreis), Sicherheit in Worten, „Original oder Nachbau?“ mit Prüfhinweisen, Flohmarkt-Urteil zum Standpreis
und führt eine Sammlung mit Gesamtspanne. Keine Gutachten, keine Echtheitsgarantie; alles bleibt auf dem iPhone. Einsatz: zu Hause
beim Aufräumen eines Nachlasses, auf dem Flohmarkt mit einer Hand, abends beim Durchsehen der Sammlung. Zielgruppe: Erben,
Flohmarkt-Gänger, Sammler, oft 40–70 Jahre. 8 Sprachen. Marktführer: AntiqSnap (Foto-Erkenner mit großer Karte „Bestimmen“,
Werkzeug-Kacheln, Chat-Helfer, Sammlung als Foto-Raster). Vorgeschlagener Grundstil „Inventarkarte“: kühles Karteikarton-Grau,
Tinte fast schwarz, Stempelrot nur für Wert und Stempel, Archivo (Titel/Text) + IBM Plex Mono (Zahlen, Feldnamen), 0 px Ecken,
Haarlinien, Linienfelder wie ein Formular.

## Bilder
- `fundwert-1.jpg` … `fundwert-6.jpg`: je Bildschirm (1 Start, 2 Aufnahme und Auswertung, 3 Ergebnis, 4 Sammlung, 5 Fragen, 6 Profil)
  fünf Varianten, unter jedem Bild nummeriert. Nr. 1 = M = Nachzeichnung des Marktführers (wird nie gebaut, kann nicht Platz 1 werden),
  Nr. 2–5 = eigene Varianten A–D.
- `fundwert-grau-1.jpg` … `fundwert-grau-6.jpg`: Graustufen, je Bildschirm ein Paar; links der Marktführer, rechts ein Entwurf.
- `fundwert-stile.jpg`: derselbe Start-Bildschirm in fünf Grundstilen, von links Stil 1 bis 5 (Inventarkarte, Losnummer,
  Vitrine bei Nacht, Preisschild, Messschieber).

## Aufgaben
1. Je Bildschirm 1–6 und je Variante A–D (Nr. 2–5): Punkte 1–5 für
   A Hauptaufgabe schnell erledigt (25 %), B gut lesbar im echten Einsatz (20 %), C ehrlich/vertrauenswürdig (15 %),
   D vertrauter Ablauf wie beim Marktführer – Ablauf, nicht Aussehen (10 %), E eigenständig, keiner Konkurrenz und keinem
   KI-Standard ähnlich (20 %), F gut baubar und robust (8 Sprachen, große Schrift, kleine iPhones) (10 %). Gewichtete Summe (max 5).
2. Sperrregeln je Variante (wer durchfällt, kann nicht Platz 1 werden):
   - Abstand sichtbar: in mind. 4 von 6 Punkten anders als M (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl).
   - Abstand Aufbau: in mind. 3 von 6 Punkten anders als M (a Hauptelement, b Anordnung, c Diagrammart, d Lage/Form Hauptknöpfe,
     e Gruppierung/Menge, f Aufteilung der Bildschirme).
   - Kein KI-Look: verbotene Muster (gleich runde Karten mit weichem Schatten, 2×2-Kacheln mit Zahl + grauem Untertitel,
     Symbol im farbigen Kreis vor jeder Zeile, „Guten Morgen, …“-Kopf, Fortschrittsring als Hauptelement, Verläufe/Glas,
     Emoji, Funkel-/KI-Symbole, nur Systemschrift, überall Titel + grauer Untertitel, gleiche Abstände überall, zentrierte
     Leer-Zustände, Creme mit Grün/Rost, jede Seite nach derselben Schablone). Höchstens 1 Muster erlaubt.
3. Je Bildschirm: dein Platz 1 (A–D) mit 1–3 konkreten Verbesserungen.
4. Graustufen-Bilder: würde ein normaler Nutzer den rechten Entwurf für „dieselbe App“, „eine Kopie“ oder „eine klar andere App“ halten?
5. Grundstile 1–5: welcher passt am besten (Lesbarkeit, Vertrauen, Eigenständigkeit), welcher wirkt generisch?
6. Gesamturteil: „Wirkt die App wie mit KI-Standard gebaut (vibe-coded) oder wie von einer Design-Agentur gestaltet?“ mit Begründung,
   und die 2 stärksten eigenen Markenzeichen auf der Startseite (oder: fehlen).
7. EIGENE ENTWÜRFE (unabhängig, Inhaber 14.12. 18:35): Entwirf selbst 1 eigenen Grundstil (Name, Farben als Hex, Schrift aus Google Fonts,
   Ecken, Symbolstil, 1 Satz warum) und für die Bildschirme Start, Ergebnis nach dem Foto und Sammlung je 2 eigene Varianten als
   statisches HTML (Handy 390×844, alles in einer Datei je Variante, Farben/Schriften nur über CSS-Variablen --grund --karte --text
   --gedaempft --akzent --akzent2, echte deutsche Beispielinhalte zu Antiquitäten und Flohmarkt-Funden, Werte immer als Spanne in Euro,
   keine Bilder von außen, kein KI-Look, eigenes Raster mit bewusster Ungleichheit). Menü unten: Start · Fragen · [Kamera] · Sammlung · Profil.
   Jede Variante in einem eigenen ```html-Block mit Überschrift „Astra-<Bildschirm>-<1|2>“.
Antwort als Markdown mit einer Tabelle je Bildschirm (Variante, A–F, Summe, Abstand sichtbar x/6, Aufbau x/6, KI-Muster, besteht ja/nein), danach Teil 7.
