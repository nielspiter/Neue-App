# Handfest „Angebote & E-Rechnung“: Design-Auswahl

Stand 14.12.2026 (16:45) · Leitbild: `Apps/Handfest/LEITBILD.md` (Invoice Simple) · Soll: `Apps/Handfest/SOLL.md` Abschnitt 0.
Quelle der Seite: die Frage `koordination/projektseite/fragen/handfest-entwuerfe.json` (Zweig `claude/project-thread-cznay1`);
`auswahl.html` wird daraus erzeugt (gleiche Stile, gleiche Bildschirme, nach SOLL-Nachtrag 14.12. 15:40 und 16:30).

Die Seite `auswahl.html` (eine Datei, im Browser öffnen) zeigt:

1. **Grundstil wählen:** fünf Stile aus der Welt der Handwerker, jeder mit eigener Schrift und Formensprache. Ein Klick färbt
   sofort alle Handy-Bilder um; die Wahl merkt sich der Browser.
2. **Sieben Bildschirme mit je fünf Varianten** (auf dem Handy seitlich wischen). Gestrichelt umrandet:
   **„So macht es der Marktführer (Invoice Simple)“**, nur nachgezeichnet, wird nie gebaut. Grün umrandet: **„Empfehlung“** = heutiger Bau.
3. **Ihre Wahl:** z. B. „Stil 3, Start 4, Senden 2“. Was offen bleibt, wird mit der Empfehlung gebaut.

Alle Namen, Firmen und Beträge sind ausgedacht. Die Bilder in `bilder/` und `quellen/` stammen aus einer früheren Runde.

## Grundstile

| Nr. | Name | Inspiration | Hauptfarbe · Hintergrund | Schrift (Text / Titel) | Mark |
| --- | --- | --- | --- | --- | --- |
| 1 | Zollstock | gelber Gliedermaßstab | #FFD000 + #111111 · Weiß | Saira / Saira Extra Condensed | **Empfehlung**: stärkster Kontrast in der Sonne, große harte Flächen für Handschuhe |
| 2 | Baustellenschild | Absperrbake, Warnschraffur | #FF6A13 · #121212 | Barlow Semi Condensed / Anton | dunkel, brutalistisch |
| 3 | Durchschreibeblock | Quittungsblock mit Durchschlag | #3A2D9C (+ Rot #C0263F) · Rosa #F7DCE3 | Overpass / Courier Prime | vertraut wie der Block im Bus |
| 4 | Farbfächer | Farbtonfächer des Malers | #C8135C (Magenta, Fächer-Band Gelb/Orange/Magenta/Violett/Blau) · Weiß | Onest / Gabarito | hell und bunt, runde Fächerstreifen |
| 5 | Kanaldeckel | gusseiserner Schachtdeckel | #C9A227 (Messing) · #1D1F21 | Chivo / Big Shoulders Display | dunkel-edel für den Abend |

Die früheren Grunddesigns (Kobalt & Signalgelb u. a.) sind ersetzt: Kobalt + Gelb + Inter belegt Zutatenklar. Stil 4 „Innungssiegel“ (14.12.) fiel in der Gegenprobe durch (wirkte wie eine beliebige seriöse Vorlage) und ist durch „Farbfächer“ ersetzt. Alle fünf Stile haben die Gegenprobe bestanden.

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
- Senden 2 · **Empfehlung**: PDF-Karte, Prüfliste Pflichtangaben (7 von 8), Schalter „XRechnung (EN 16931)“, Hinweis Steuerberater, großer Teilen-Knopf, „Als gesendet markieren“, „Zahlungserinnerung“ bei Überfälligkeit (heutiger Bau).
- Senden 3: zwei Dateikarten (PDF, XRechnung) und drei Wege als Kacheln.
- Senden 4: Umschalter „Nur PDF / PDF + E-Rechnung“ mit Erklärung, wer was braucht.
- Senden 5: Ring „7 von 8 fertig“, fehlende Angabe gleich eintragen.

**6 · Mehr**
- Mehr 1 · Marktführer (nur Vergleich): lange, ungruppierte Einstellungsliste.
- Mehr 2 · **Empfehlung**: Gruppen Betrieb (Firma, Logo, Steuer, Bank, § 19, Zahlungsziel), Arbeiten (Artikel, Übersicht), Sprache, Konto (Abo); „Ihre Daten bleiben auf diesem iPhone“ (heutiger Bau).
- Mehr 3: Briefkopf-Karte mit allen Pflichtdaten oben.
- Mehr 4: Kacheln mit kleiner Umsatz-Übersicht.
- Mehr 5: Suche und Karte „Bereit für E-Rechnung“.

**7 · Gesamtbild (je drei Bildschirme als Ablauf)**
- Gesamtbild 1 · Marktführer (nur Vergleich): Liste → langes Formular → Senden-Auswahl.
- Gesamtbild 2 · **Empfehlung**: Start 2 → Rechnung 2 → Senden 2.
- Gesamtbild 3: Foto zuerst (Leiste 5 → Rechnung 4 → Senden 5).
- Gesamtbild 4: geführt in Schritten (Start 5 → Rechnung 3 → Senden 4).
- Gesamtbild 5: Papier und Überblick (Start 3 → Rechnung 5 → Senden 3).
