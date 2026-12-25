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
| Farben | Limette `#A3E635` (Fläche), Schwarz `#0B0B0F`, Grund `#F4F5F1` |

## Bildschirme (Fassung „Maßband“, 25.12.2026)
Bildmotiv: das Maßband (`Views/Billing/Tape.swift`). Es misst überall etwas Echtes: Geld, Meter, Dokumente, Verlauf.
- **Rechnungen (Start):** groß, was noch aussteht, darunter das Geld als Maßband (rot überfällig, Limette im Zahlungsziel), Gruppen Überfällig („Erinnern“), Offen, Zuletzt bezahlt.
- **Plus „Neu“:** zwei kleine Blätter Angebot/Rechnung mit nächster Nummer, darunter „Mit Aufmaß beginnen“.
- **Aufmaß:** Länge × Höhe, Abzüge für Tür und Fenster, maßstäbliche Skizze, Artikel antippen, „Aufs Blatt“; der Rechenweg steht auf dem Angebot.
- **Schreiben:** echtes Blatt mit Falzmarken auf der Unterlage; „+ Position“, Aufmaß / Aus Foto / Aus Artikeln; nach dem Bezahlen fällt der Stempel „Bezahlt“ aufs Blatt.
- **Angebote:** sortiert danach, wer dran ist: Zugesagt (Blatt mit „In Rechnung umwandeln“), Wartet auf Antwort, Entwürfe, Erledigt.
- **Senden:** A4-Vorschau, Pflichtangaben und „XRechnung beilegen“ als Zeilen, ein Hauptknopf.
- **Kunden:** Verzeichnis; je Kunde offener Betrag mit Maßband, Aufträge (→ Verlauf am senkrechten Band) und Dokumente.
- **Mehr:** Briefkopf als Blatt, Artikel und Preise, Vorgaben für Rechnungen, Übersicht und Steuerberater, Metriva Plus, Sprache, Abo/Datenschutz/Hilfe (Kern).
- **Bezahlseite:** eigene Seite (`MetrivaPaywall`): das letzte eigene Blatt, darauf das Band, das Dokumente zählt (1, 2, 3 ohne Abo).
- Farben (`AppRecipe.Palette`): Grund #F4F5F1, Unterlage #E9EBE4, Blätter Weiß, Schwarz #0B0B0F, Limette #A3E635 (nur Fläche), Rot #C9302B. Store-Texte: `STORE.md`.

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
