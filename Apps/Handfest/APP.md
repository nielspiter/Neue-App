# Metriva (intern Handfest) – Angebote & E-Rechnung

**Zweck:** Angebote und Rechnungen für Handwerker und kleine Betriebe direkt auf dem iPhone schreiben: Angebot mit
einem Tipp in die Rechnung umwandeln (auch Abschlag, 10 bis 50 % wählbar), vor dem Senden eine Prüfliste der Pflichtangaben,
PDF und E-Rechnung (XRechnung 3.0, Syntax CII, EN 16931) teilen, offene und bezahlte Rechnungen im Blick.
Eigener KI-Nutzen: „Aus Foto“ – Foto der Arbeit, die KI schlägt Positionen mit Preisspanne vor; jede Zeile ist ein
„Vorschlag – bitte prüfen“ und zählt erst nach Übernahme.

**Zielgruppe:** Handwerk (Sanitär, Elektro, Maler, Tischler, Fliesen, Bau) und Kleinbetriebe in Deutschland,
auch Kleinunternehmer nach § 19 UStG. Leitbild: Invoice Simple (`LEITBILD.md`), Soll: `SOLL.md`, Entwürfe: `entwuerfe/`.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.handfest` |
| Proxy-ID | `repair` (`proxy/src/recipes/repair.ts`), nur für „Aus Foto“ |
| Abos | `handfest.premium.yearly`, `handfest.premium.monthly`, 7 Tage gratis; Preis-Vorschlag 134,99 €/Jahr, 12,99 €/Monat (`SOLL.md`, Inhaber kann widersprechen) |
| Gratis | 3 Dokumente (Angebote oder Rechnungen, auch Kopien), 3 Auswertungen „Aus Foto“. Eine Stornorechnung und der Ersatz für eine stornierte Rechnung zählen nicht: Berichtigen geht immer |
| Aufbau | Menüleiste mit Plus „Neu“ in der Mitte (`.dock`): Rechnungen · Angebote · [+] · Kunden · Mehr. Fragebogen mit Balken, Zeilen, Fragen → „Ihr Betrieb“ → App, eigene Bezahlseite (Gratis-Umfang genannt), Listen ohne Karten |
| Schrift | Barlow (SIL Open Font License, `Resources/Fonts`), auch in PDF und Navigationsleiste |
| Farben | Weiß, Schwarz `#0B0B0F`, Limette `#A3E635` (nur Gemessenes und Bezahltes), Rot `#C9302B` |

## Bildschirme (Fassung „Tagesskala“, 25.12.2026)
Bildmotiv: eine feine Skala, auf der ein Strich genau eine Einheit ist (`Views/Billing/DayScale.swift`): ein Tag, ein Meter oder 10 cm.
- **Rechnungen (Start):** groß, was noch aussteht; darunter je offener Rechnung eine Säule mit ihrem Betrag am Fälligkeitstag (rot = überfällig); Bezahltes steht nur in der Liste. Zahl, Säulen und die Zeilen unter Überfällig („Erinnern“) und Offen sind immer dieselben Rechnungen. Entwürfe stehen unter „Noch nicht gesendet“ und zählen nicht mit.
- **Plus „Neu“:** drei Zeilen: Angebot, Rechnung (mit nächster Nummer), „Mit Aufmaß beginnen“.
- **Aufmaß:** Wand, Boden oder Strecke, Abzüge, maßstäbliche Skizze mit dem Ergebnis, Leistung und Preis; Rechenweg und Skizze bleiben an der Position.
- **Schreiben:** ruhiges Formular in der Reihenfolge des PDFs; „Position hinzufügen“ öffnet Aufmaß, Aus Foto, Artikel oder eigene Position.
- **Senden:** das echte PDF, so breit wie die Seite und bis zur Summe, Pflichtangaben und „XRechnung beilegen“ als Zeilen; unten Betrag und Empfänger, direkt darunter ein Hauptknopf.
- **„… hat bezahlt.“:** nach der letzten Zahlung springt die Säule vom Fälligkeitstag zum Zahltag; darunter, was noch offen ist.
- **Auftrag im Verlauf:** senkrechte Tagesskala vom Angebot bis heute. „Alles bezahlt“ erst, wenn auch die Schlussrechnung gesendet und bezahlt ist; vorher „noch abzurechnen“ (`JobTimeline.headline`).
- **Angebote:** Summe der wartenden Angebote, alle auf einer gemeinsamen Zeitachse mit „Heute“, dann Zugesagt (Rechnung schreiben), Entwürfe, Erledigt.
- **Kunden:** Verzeichnis; je Kunde offener Betrag mit Tagesskala, ein Hauptknopf für den nächsten Schritt, Aufträge (→ Verlauf) und Dokumente.
- **Mehr:** Briefkopf, Firmendaten, Artikel und Preise, Vorgaben, Übersicht und Steuerberater, Metriva Plus, Sprache, Datenschutz und Hilfe (Kern).
- **Bezahlseite:** eigene Seite (`MetrivaPaywall`): ein großes Bild (grüne gemessene Wand, davor die Rechnung daraus, als „Beispiel“ gekennzeichnet), drei kurze Zeilen mit dem Gratis-Umfang (3 Fotovorschläge ohne Abo, mit Plus unbegrenzt), beim Jahresabo Monatswert und Ersparnis.
- Farben nur in `AppRecipe.Palette`: Grund Weiß, Schwarz #0B0B0F (Knöpfe, Schrift), Limette #A3E635 (nur „gemessen“ und „bezahlt“, nie Knopf oder Schrift; laufende Fristen grau), Rot #C9302B (nur überfällig oder fehlend). Store-Texte: `STORE.md`.

## Abgrenzung (Apple 4.3)
- **Metriva** schreibt Angebote und Rechnungen, rechnet Abschläge ab, erzeugt PDF und XRechnung und verfolgt Zahlungen. Kein Foto nötig.
- **Wandklar** sucht die Ursache feuchter und schimmliger Wände und begleitet sie. **Wohnidee** gestaltet Räume um.
  Metriva beurteilt weder Schäden noch Räume: „Aus Foto“ macht aus einem Foto nur Rechnungspositionen zum Prüfen.

## Hinweise für Privatkunden (ab Build 21)
- Bei Rechnungen ohne USt-IdNr., Käuferreferenz und XRechnung schlägt die App zwei Sätze vor (abschaltbar unter „Notiz“): die
  Aufbewahrung zwei Jahre (§ 14 Abs. 4 Nr. 9 mit § 14b Abs. 1 Satz 5 UStG, nur bei berechneter Steuer) und die Summe der Arbeits-, Fahrt- und
  Maschinenkosten (§ 35a EStG). Quellen: gesetze-im-internet.de (`ustg_1980/__14.html`, `__14b.html`), zdh.de, finanztip.de/handwerkerkosten.
- Was als Arbeit zählt, steht an der Position (Stunden von selbst, sonst Schalter). Mit dem Versand liegt alles fest.
- Satz für Kleinunternehmer: „Steuerfrei nach § 19 UStG (Kleinunternehmer).“ (§ 34a UStDV verlangt den Hinweis auf die Steuerbefreiung).

## Besonderheiten
- Keine Zusage „GoBD-konform“ oder „erfüllt die E-Rechnungspflicht“ (Frage an den Inhaber offen). Die App sagt nur, was sie
  erzeugt (XRechnung nach EN 16931) und dass die Prüfliste beim Ausfüllen hilft.
- Beträge rechnet die App in Cent (keine Rundungsfehler), Steuer je Satz, Nummernkreis RE-/AN-JAHR-NNN ohne Neuvergabe.

## Offene Punkte (Niels)
- Name „Handfest“ ist ein Arbeitsname: vor dem Start im App Store prüfen, ob er frei ist.
- Datenschutz- und Hilfeseite (`docs/handfest/`) am 17.12. auf Metriva umgeschrieben; Name, Anschrift und Support-Adresse trägt der Inhaber ein. Abo-Preise in App Store Connect.
- XRechnung: läuft bei jedem Testlauf gegen das KoSIT-Regelwerk (`ergebnisse/xrechnung/PRUEFUNG.md`, 22.12.).

## Datenblatt (Stand 14.12.2026, Zweig claude/handfest-erechnung)

Angebote, Rechnungen, Kunden, Artikel und Firmendaten werden nur auf dem iPhone gespeichert (Datei in Application Support,
Dateischutz „complete“). Zur KI geht nur etwas, wenn der Nutzer „Aus Foto“ nutzt:

| Wann | Feld | An wen | Wozu |
| --- | --- | --- | --- |
| Nur bei „Aus Foto“ | 1 bis 3 Fotos der Arbeit (nah, weit) | Proxy → KI-Dienst | Arbeit erkennen, Posten mit Preisspanne vorschlagen |
| Nur bei „Aus Foto“, wenn eingetragen | Freie Beschreibung (`description`) | Proxy → KI-Dienst | Zusatzinfo (z. B. „Armatur tauschen, 2 Stunden“) |
| Nur bei „Aus Foto“ | Gewerk aus dem Fragebogen (`tools`), fester Satz „Handwerker schreibt Angebot“ (`skill`) | Proxy → KI-Dienst | Passende Posten |
| Immer (Kern, nur bei „Aus Foto“) | App-Kennung, Sprache des iPhones, Land der Region | Proxy (Cloudflare) → KI-Dienst | Wählt Rezept, Sprache und Preisland |
| Immer (Kern, nur bei „Aus Foto“) | Zufällige Geräte-Kennung (`X-Device-Id`), App-Schlüssel | nur Proxy, nicht an den KI-Dienst | Schutz vor Missbrauch |

Nie übertragen: Kunden, Anschriften, Rechnungen, Beträge, Firmendaten, Bankverbindung.

### Ergänzung 17.12.2026 (Funktionen aus der Nachbesserung nach 46 Videos)
Alles Folgende bleibt auf dem iPhone oder verlässt es nur, wenn der Nutzer selbst sendet oder teilt:

| Funktion | Daten | Wohin | Hinweis |
| --- | --- | --- | --- |
| Logo, Fotos zur Leistung, Unterschrift | Bilder | nur Gerät (Application Support/Handfest/Bilder, Dateischutz „complete“) | im PDF nur, wenn der Nutzer teilt; beim Löschen mitgelöscht |
| Per E-Mail senden / Erinnerung | Kundenadresse, PDF, XRechnung | Mail-App des Nutzers (Apple-Mailfenster), kein eigener Server | Nutzer tippt selbst „Senden“ |
| Kunden aus Kontakten | nur der eine gewählte Kontakt (Name, Firma, Mail, Telefon, Adresse) | nur Gerät | Systemauswahl ohne Kontakte-Freigabe, kein Zugriff aufs Adressbuch |
| Zahlcode (GiroCode) | Firmenname, IBAN, BIC, Betrag, Rechnungsnummer | nur im PDF (auf dem Gerät erzeugt) | |
| Mitteilung bei Fälligkeit | Rechnungsnummer | lokale Mitteilung (iOS), kein Server | standardmäßig aus; ohne Betrag/Kundenname |
| CSV für den Steuerberater | Rechnungsliste eines Jahres | temporäre Datei auf dem Gerät | Nutzer teilt selbst |

App-Store-Datenschutzangaben (Vorschlag): „Fotos“ (nur bei „Aus Foto“, an den KI-Dienst, nicht verknüpft, kein Tracking),
„Andere Diagnosedaten/Kennung“ nur die zufällige Geräte-Kennung am Proxy (Missbrauchsschutz, nicht verknüpft). Dazu „Andere Nutzerinhalte“ für die freiwillige
Beschreibung. Sonst „Daten werden nicht erfasst“. `Resources/PrivacyInfo.xcprivacy` nennt dieselben drei Punkte.
