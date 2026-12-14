# Handfest „Angebote & E-Rechnung“: Design-Auswahl

Stand 14.12.2026 · Leitbild: `Apps/Handfest/LEITBILD.md` (Invoice Simple) · Soll: `Apps/Handfest/SOLL.md` Abschnitt 0.

Die Seite `auswahl.html` (eine Datei, im Browser öffnen) zeigt:

1. **Grunddesign wählen:** fünf Farbwelten mit eigener Schrift, eigenen Ecken und eigenen Symbolen. Ein Klick färbt sofort
   alle Handy-Bilder der Seite um; die Wahl merkt sich der Browser.
2. **Sieben Bildschirme mit je fünf Entwürfen**, als Handy-Bilder nebeneinander (auf dem Handy seitlich wischen).
   Entwurf 1 ist immer **„So macht es der Marktführer (Invoice Simple)“**: nur nachgezeichnet zum Vergleich, wird nie gebaut
   (ohne fremde Logos, Bilder oder Texte, in den gewählten Farben). **„Empfehlung“** = damit bauen wir, bis der Inhaber anders wählt.
3. **Ihre Wahl:** der Inhaber schreibt in den Chat, z. B. „Grunddesign 2, Start 3, Rechnung 2 …“. Was offen bleibt, wird mit der Empfehlung gebaut.

Alle Namen, Firmen und Beträge sind ausgedacht. Die Bilder in `bilder/` und `quellen/` stammen aus der vorigen Runde (Signal-Orange, je vier Entwürfe).

## Grunddesigns

| Nr. | Name | Hauptfarbe · Akzent | Schrift | Ecken · Symbole | Mark |
| --- | --- | --- | --- | --- | --- |
| 1 | Kobalt & Signalgelb | #1D3FCF · #FFD21F | Barlow Semi Condensed + Barlow | eckig 4 px · kräftig, kantig | **Empfehlung**: draußen in der Sonne am besten lesbar, wirkt wie Profi-Werkzeug, mit Gelb und Ecken klar anders als das runde Blau des Marktführers |
| 2 | Graphit-Nacht | #101216 · #3DD6F5 | Space Grotesk + IBM Plex Sans | weich 14 px · dünn, rund | für den Abend am Schreibtisch |
| 3 | Papier & Tinte | #14213D · #B8232A | Source Serif 4 + Source Sans 3 | fast eckig 2 px · fein | seriös wie ein Briefbogen |
| 4 | Farbkasten | #6A2BFF · #FF5C93 | Bricolage Grotesque + DM Sans | rund 16 px, Pillen · rund, kräftig | auffällig, mutig |
| 5 | Schwarz-Weiß-Rot | #0A0A0A · #E10600 | Inter + JetBrains Mono (Zahlen) | spitz 0 px · kantig | nüchtern wie ein Datenblatt |

## Bildschirme (je 5 Entwürfe)

**1 · Startseite „Rechnungen“**
- Start 1 · Marktführer (nur Vergleich): Liste mit Alle/Offen/Bezahlt, rundes Plus unten rechts, fünf Reiter ohne Mitte.
- Start 2 · **Empfehlung**: Summen „Noch offen“ und „Überfällig“ oben, Filter Alle/Offen/Überfällig/Bezahlt, Zustand je Zeile, Plus „Neu“ in der Leiste (heutiger Bau).
- Start 3: große Geld-Karte mit Balken, Rechnungen mit farbigem Streifen.
- Start 4: nach Zustand gruppiert mit Zwischensummen und „Erinnern“.
- Start 5: „Heute zu tun“ zuerst, Liste darunter.

**2 · Rechnung schreiben**
- Rechnung 1 · Marktführer (nur Vergleich): ein langes Formular mit „Bearbeiten / Vorschau“, unten „Senden“.
- Rechnung 2 · **Empfehlung**: ein Formular mit Kunde, Nummer, Leistungsdatum, Zahlungsziel, Positionen (mit „Aus Foto“), Rabatt, Summen, Fotos, Unterschrift; unten „Vorschau“ und „Weiter zum Senden“ (heutiger Bau).
- Rechnung 3: drei Schritte mit großem Betrag oben.
- Rechnung 4: Foto zuerst, KI schlägt Positionen mit Spanne vor.
- Rechnung 5: direkt auf dem Rechnungsblatt schreiben.

**3 · Menüleiste und Plus „Neu“**
- Leiste 1 · Marktführer (nur Vergleich): fünf Reiter, Plus unten rechts öffnet sofort ein leeres Formular.
- Leiste 2 · **Empfehlung**: Rechnungen · Angebote · [+ Neu] · Kunden · Mehr; Plus öffnet „Was möchten Sie schreiben?“ mit Rechnung, Angebot, Aus Foto (heutiger Bau).
- Leiste 3: drei Wege stapeln sich über dem Plus.
- Leiste 4: Umschalter Rechnungen/Angebote oben, breiter Knopf „Neu schreiben“, nur drei Reiter.
- Leiste 5: Kamera in der Mitte der Leiste, Plus oben rechts.

**4 · Angebote und „In Rechnung umwandeln“**
- Angebote 1 · Marktführer (nur Vergleich): Angebot öffnen, Knopf ganz unten.
- Angebote 2 · **Empfehlung**: Liste mit Zustand, geöffnetes Angebot mit „In Rechnung umwandeln“, „Abschlag 30 %“ und „Duplizieren“ (heutiger Bau).
- Angebote 3: Kennzahlen und „Nachfassen“-Hinweis.
- Angebote 4: Aufklappen direkt in der Zeile.
- Angebote 5: Tafel mit Spalten (gesendet, angenommen, abgerechnet).

**5 · Senden und E-Rechnung**
- Senden 1 · Marktführer (nur Vergleich): PDF-Vorschau und Auswahl E-Mail/Nachricht/Link, keine Prüfliste.
- Senden 2 · **Empfehlung**: PDF-Karte, Prüfliste Pflichtangaben (7 von 8), Schalter „XRechnung (EN 16931)“, Hinweis Steuerberater, großer Teilen-Knopf, „Als gesendet markieren“ (heutiger Bau).
- Senden 3: zwei Dateikarten (PDF, XRechnung) und drei Wege als Kacheln.
- Senden 4: Umschalter „Nur PDF / PDF + E-Rechnung“ mit Erklärung, wer was braucht.
- Senden 5: Ring „7 von 8 fertig“, fehlende Angabe gleich eintragen.

**6 · Mehr**
- Mehr 1 · Marktführer (nur Vergleich): lange, ungruppierte Einstellungsliste.
- Mehr 2 · **Empfehlung**: Gruppen Betrieb (Firma, Steuer, Bank, § 19, Zahlungsziel), Arbeiten (Artikel, Übersicht), Sprache, Konto (Abo); „Ihre Daten bleiben auf diesem iPhone“ (heutiger Bau).
- Mehr 3: Briefkopf-Karte mit allen Pflichtdaten oben.
- Mehr 4: Kacheln mit kleiner Umsatz-Übersicht.
- Mehr 5: Suche und Karte „Bereit für E-Rechnung“.

**7 · Gesamtbild (je drei Bildschirme als Ablauf)**
- Gesamtbild 1 · Marktführer (nur Vergleich): Liste → langes Formular → Senden-Auswahl.
- Gesamtbild 2 · **Empfehlung**: Start 2 → Rechnung 2 → Senden 2.
- Gesamtbild 3: Foto zuerst (Leiste 5 → Rechnung 4 → Senden 5).
- Gesamtbild 4: geführt in Schritten (Start 5 → Rechnung 3 → Senden 4).
- Gesamtbild 5: Papier und Überblick (Start 3 → Rechnung 5 → Senden 3).
