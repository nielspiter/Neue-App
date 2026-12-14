# An Astra: Kilovia (Wegbuch) Design v2 nach Projektstandard – eigene Grundstile und Blindbewertung

Sei streng. App: **Kilovia**, iPhone-Fahrtenbuch fürs Finanzamt (Deutschland). Fahrten werden erkannt oder von Hand erfasst, die App schlägt
„dienstlich / privat / Arbeitsweg“ mit Begründung vor, der Nutzer bestätigt innerhalb von 7 Tagen. Tachostände bilden eine lückenlose Kette,
Änderungen werden protokolliert, am Monatsende gibt es PDF/CSV für Finanzamt und Steuerberatung. Alles bleibt auf dem iPhone.
Zielgruppe: Selbstständige, Außendienst, Dienstwagenfahrer, 30–65 Jahre. 8 Sprachen. Marktführer: Driversnote (blau-weiß).
App-Symbol „Straßenbuch“: aufgeschlagenes Buch, dessen Mittelfalz eine Straße mit Mittelstreifen ist.

Aufbau und Abläufe je Bildschirm sind mit Dir in Runde 1/1b schon geeinigt und bleiben (siehe `design-wegbuch-runde2-auftrag.md`):
1 Eingang = Fristen-Tafel · 2 Einordnen = Vorschlag mit Begründung · 3 Plus = drei Wege (Start, nachtragen, Kilometerstand) ·
4 Fahrten = Deine **Tachokette** · 5 Bericht = Monatsbogen (ohne Steuer-Ersparnis, Export erst bei vollständigem Monat) ·
6 Mehr = Dein **Betriebsblatt** mit Fahrzeugtafel · 7 Ersteinrichtung = Dein **Erster Eintrag**.
Jetzt geht es NUR um das Aussehen (Grundstil), denn der alte Platz 1 „Straßenatlas“ (Gelb/Schwarz, schmale Versalien, dicke Rahmen) ist nach
dem neuen Standard verboten.

PFLICHT (Projektstandard Design des Inhabers 14.12. 23:25, Vorrang vor allem Älteren): Weiß oder kühles Hellgrau als Grund (#FFFFFF, #F6F7F9 … #FAFAFB;
dunkel #0B0B0F … #16171C), feine Karten (Radius 16–24, sehr leichter Schatten oder Linie #ECEDF0), SF Pro oder moderne Grotesk, große leichte
Zahlen (40–56 pt, regular/light), Titel semibold, Nebentext grau, 8er-Raster, wenige Elemente je Bildschirm, EIN klarer Pillen-Hauptknopf
(schwarz oder Akzent), feine Linien-Symbole. Vorbild Cal AI / GainPlate (frühere Fassung). Je App EINE Akzentfarbe + 1–2 Markenzeichen.
Verboten: Beige/Creme/Papier, Serifen-Titel, Versal-Etiketten über Kästen, dicke dunkle Rahmen, dunkle Bänder, Stempel, Etiketten, Retro,
klobige Knöpfe, Erdtöne als Grundton.
Für Kilovia im Stilregister reserviert: **Kobaltblau #1F4FD8** (Tönung #EAF0FD), dazu **Gelb #FFC72C nur sparsam für Frist/offen**.
Schon vergeben (nicht nehmen): Mandarine, Koralle, Chartreuse/Limette, Leuchtgrün, Himmelblau, Violett, Petrol, Orange, Grafit/Schwarz als
Hauptakzent (3 Apps). Schwarz als neutrale Knopffarbe ist erlaubt.

Bilder: `design-wegbuch-v2/bildschirm-1.jpg` … `bildschirm-7.jpg` (1 Eingang, 2 Einordnen, 3 Plus, 4 Fahrten, 5 Bericht, 6 Mehr,
7 Ersteinrichtung). Auf jedem Bild stehen drei Claude-Grundstile nebeneinander: **links S1, Mitte S2, rechts S3**. Beispieldaten sind erfunden.
Schrift im Bild ist Inter als Ersatz für SF Pro.

Bitte:
1. **Blindtest je Stil S1–S3** nach Standard §4: (a) Wirkt das leicht, modern und hochwertig wie eine aktuelle Spitzen-App (Cal AI)? ja/nein
   (b) Menschliches Design-Studio oder KI-/Claude-/ChatGPT-Standard? (c) Ähnelt es Driversnote oder einer anderen bekannten App? Nur
   ja / menschlich / nein besteht. Je Antwort 1–2 Sätze, was genau es verrät.
2. **ENTWIRF SELBST mindestens 3 eigene Grundstile** nach dem Standard, unabhängig von S1–S3. Je Stil: Name, Akzent (Kobalt-Variante oder
   Kobalt + sparsames Gelb – andere Familien sind vergeben), Grund, Schrift, Radien, Knopfform, 2 Markenzeichen, Begründung (2–3 Sätze).
   Für **jeden** Deiner Stile und **jeden der 7 Bildschirme** ein kurzes, vollständiges HTML (390×844, nur Inline-CSS, Systemschrift
   `-apple-system, Inter`, keine externen Bilder, realistische deutsche Beispieldaten) in je einem ```html-Block mit Überschrift
   „A<Stil>-<Bildschirm>“. Halte jedes HTML knapp (Stil über CSS-Variablen am Wurzelelement, damit die Bildschirme nur die Werte tauschen).
   Achte auf: keine Texte unter festen Knöpfen, Knöpfe im Fluss oder mit reserviertem Platz.
3. **Bewerte alle Stile gleichberechtigt** (S1–S3 und Deine), ohne zu wissen, welcher Claude-Stil empfohlen ist: Punkte 1–5 auf
   A Hauptaufgabe schnell (25 %), B lesbar im Auto/bei Sonne (20 %), C ehrlich (15 %), D vertrauter Ablauf (10 %),
   E eigenständig + leicht + kein KI-Look (20 %), F baubar in SwiftUI, 8 Sprachen, große Schrift (10 %); gewichtete Summe auf 100,
   dazu Blindtest (a)/(b)/(c) je Stil. Tabelle, dann Dein Platz 1 und Platz 2.
4. Für Deinen Platz 1: die 5 wichtigsten Änderungen, damit er den Blindtest sicher besteht (je Punkt Bildschirm + was genau).
Antworte auf Deutsch, knapp, mit Tabellen. Gibt es keinen besser begründeten Widerspruch, wird der gemeinsame Platz 1 ohne Rückfrage gebaut.
