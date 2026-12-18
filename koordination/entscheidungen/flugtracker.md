# Entscheidungen Flug-Tracker

- 2026-12-18 15:15 Wien · Frage: Darstellung bei größter Schrift (Bordkarte bricht um, Betrag abgeschnitten) · Alternativen: A verkleinern bis 50 % + breiterer Abriss, B Bordkarte untereinander, C Schrift begrenzen · gewählt A (Bordkarte bleibt als Markenzeichen erkennbar; C wäre gegen Barrierefreiheit), Rechte-Betrag untereinander per ViewThatFits · Annahme ja · claude/flugtracker-leitbild 4dfb19b4.
- 2026-12-18 15:15 Wien · Frage: Beträge mit oder ohne Nachkommastellen · gewählt ganze Beträge ohne (600 € wie in der Verordnung), sonst 2 Stellen · Annahme ja · 4dfb19b4.
- 2026-12-18 15:15 Wien · TestFlight Build 261 hochgeladen (ungefragt, ENTSCHEIDUNGSWEG Nr. 4) · Lauf 50297557755.

- 2026-12-18 09:30 Wien · Frage: Akzentfarbe endgültig (Astra-Urteil fehlt) · Alternativen: A Rollfeld-Grün #2F7A14, B Schwarz/Monochrom, C Fuchsia #C0177A, D Bernstein #B45309 (Bilder Apps/Startbahn/entwuerfe/farben/start-*.png, rechte-*.png) · gewählt A: größte freie Lücke im Stilregister, Bedeutung „freie Fahrt“, Grün nur als Akzent (DESIGN_STANDARD 2); Astra entfällt (Inhaber 17.12.) · Annahme ja · umgesetzt claude/flugtracker-leitbild 60661d86 (bereits im Code seit c3b9fdb9).
- 2026-12-18 09:30 Wien · Frage: Start-Bildschirm A (große Zeit + Bordkarte) oder B (Abflugtafel zuerst) · gewählt A (87 vs. 83, eigenes Markenzeichen Zeit), B als Schalter `-startVariant board` im Code vorbereitet · Annahme ja · 60661d86.
- 2026-12-18 09:30 Wien · Frage: Bezahlseite Ausführung · Alternativen A Liste + Preis (84, eigene Ausführung nötig), B Vergleichstabelle (Kern `.comparison`) · gewählt B: Kern fertig und geprüft, zeigt Gratis-Rechte-Prüfer deutlich · Annahme ja · Recipe.swift.
- 2026-12-18 09:30 Wien · Frage: Flugdaten-Anbieter (Geld) · Alternativen AeroDataBox (günstig), FlightAware AeroAPI (teurer, genauer), OpenSky (nur nicht-kommerziell) · Empfehlung AeroDataBox, bis Niels' Ja Beispieldaten · Annahme ja · FUER_NIELS_AM_ENDE.md.
- 2026-12-18 09:30 Wien · Frage: Name endgültig ohne amtliche Markenrecherche · gewählt Avinota (Ersatz JetFolio bereit) · Annahme ja · Hürde bleibt.

- 14.12.2026 19:00 Inhaber: App wird gebaut wie alle anderen (Auftrag „die letzten 23 Apps“).
- 14.12.2026 19:00 Steuerung: Flugdaten-Schnittstelle kostet meist Geld → Frage, bis dahin mit Beispieldaten bauen.
- 14.12.2026 20:30 Annahme (Konto 1): Leitbild ist Flighty (Umsatzführer US laut Branchenreport), nicht Flightradar24 (Radar-Karte). Eigener Nutzen: Bordkarte per Foto, Reise-Logbuch auf dem Gerät, EU-261-Hinweis.
- 14.12.2026 20:30 Annahme: Flugnummer + Datum verlassen das Handy für die Statusabfrage (Kernfunktion, ins Datenblatt); alles andere bleibt auf dem Gerät.
- 14.12.2026 ~20:30 Konto 2, Annahme: Leitbild Flighty (Umsatzführer US/DE). Arbeitsname „Startbahn“, App-Ordner `Apps/Startbahn`, Zweig `claude/flugtracker-leitbild` (Konto-1-Entwurf `Apps/Flugtracker/LEITBILD.md` dort zusammengeführt).
- 14.12.2026 Annahme: eigener Nutzen (Apple 4.3) = Fluggastrechte-Prüfer EU 261 auf dem Gerät (250/400/600 €, „voraussichtlich“, Schreiben kopieren) + Logbuch mit Export + Umsteige-Zeitstreifen; Deutsch + 7 Sprachen; ohne Konto.
- 14.12.2026 Annahme: Fassung 1 mit Beispieldaten (deutlich als „Beispiel“ markiert) und Eingabe per Hand; Flugdaten-Quelle austauschbar. Schnittstelle = Hürde (Geld), Frage `flugtracker-flugdaten`.
- 14.12.2026 Annahme Preis: gratis 3 kommende Flüge + Rechner + Logbuch; Plus 19,99 €/Jahr oder 2,99 €/Monat, 7 Tage Test (Flighty 59,99 $/Jahr).
- 14.12.2026 Platz 1 Entwürfe (Claude + blinder Unter-Agent einig): Grundstil „Bordkarte“, Variante A je Bildschirm; vorab freigegeben (Inhaber 18:15). Astra-Runde läuft.
- 14.12.2026 18:10 Konto 2 (Teil 2), Annahme: Menüleiste Flüge · Suche · Rechte · Logbuch · Ich (wie Entwurf Platz 1; Rechte als eigener Reiter, weil eigener Nutzen).
- 14.12.2026 18:10 Annahme: Beispielflüge werden beim ersten Start angelegt (Fassung 1 ohne Flugdaten-Quelle), überall „BEISPIEL“; „Ich → Beispielflüge neu laden“.
- 14.12.2026 18:10 Annahme: Erinnerungen (Check-in 24 h, 3 h vor Abflug) und Logbuch-Export nur mit Plus; Rechte-Prüfer, Logbuch und 3 kommende Flüge gratis.
- 14.12.2026 18:10 Annahme Rechner: Frist nach deutschem Recht (3 Jahre zum Jahresende) angezeigt, mit Hinweis „andere Länder andere Fristen“; Grund unbekannt → „voraussichtlich, je nach Grund“ und das Schreiben fragt den Grund ab.
- 14.12.2026 18:10 Annahme: Schriften als feste Schnitte (Hepta Slab ExtraBold, Geist 400/600/800, Geist Mono 700) aus den OFL-Dateien von Google Fonts erzeugt, damit iOS sie sicher findet.
- 14.12.2026 21:55 Annahme: Arbeitsname „Startbahn“ fällt nach SOLL.md 19:50 (nicht international). Claude-Runde 1: Platz 1 Paxly, 2 Boarda, 3 Volaro (ungeprüft); Astra-Auftrag frage-name-flugtracker-1. Ergebnis wird nach gemeinsamer Bewertung ohne Rückfrage übernommen.
- 14.12.2026 23:30 Annahme (Aufträge 22:55/23:00/23:05): Grundstil „Bordkarte“ verworfen (Creme-Hintergrund, Serife, Stempel). Platz 1 Runde 2 „Höhenluft“ (Weiß #FFFFFF, Kobalt #2459FF, Geist) sofort eingebaut (vorab freigegeben); Aufbau je Bildschirm aus Runde 1 bleibt. Astra-Auftrag frage-design-flugtracker-2 ersetzt -1.
- 15.12.2026 02:55 Gemeinsame Wahl Claude + Astra (Runde 2, ohne Rückfrage übernommen): Name **Avinota** (Paxly im App Store vergeben; Ersatz JetFolio; Registerprüfung offen = Hürde), Grundstil **Taktlinie** (Höhenluft laut Astra KI-Look → gesperrt). Akzent Himbeere #C8175F, Onest/Outfit, Bundle com.nielspiter.avinota. Ordner Apps/Startbahn bleibt Arbeitsname.
- 15.12.2026 04:00 Konto 2 (Teil 3), Annahme: Datumswahl zeigt gestern bis +6 Tage als Karten (gestern für Nachträge ins Logbuch/Rechte), weitere Tage über Kalender.
- 15.12.2026 04:00 Annahme: Bordkarte scannen läuft komplett auf dem Gerät (VisionKit/Vision); der Name auf der Bordkarte wird nie gespeichert; Treffer der Flugdaten-Quelle nur bei gleicher Strecke, sonst „Von Hand“ vorbelegt. Funktion gratis (eigener Nutzen).
- 15.12.2026 04:00 Annahme: Name Avinota bleibt nach Websuche-Vorprüfung (Ähnlichkeit Avinode/Avinor gering); amtliche Recherche vor Einreichung (Hürde).
- 15.12.2026 04:30 Konto 2 (Teil 3): Claude-Blindprüfung des eingebauten Stands 62/100, Ähnlichkeit zu Pulsbuch (Himbeere). Annahme: Avinota wechselt den Akzent auf Dämmerungs-Orchidee #9C1A9A (freier Farbton 301°), Grundstil Taktlinie bleibt; Bestätigung durch Astra in frage-design-flugtracker-3.
- 15.12.2026 05:20 Konto 2 (Teil 3): Blindprüfungen 2 (66) und 3 (64) nicht bestanden, Farbe zu nah an ManuLinea/Fonotinta. Annahme: Akzent Rollfeld-Grün #2F7A14 (größte freie Farbton-Lücke), nur ein Akzent; Astra entscheidet in frage-design-flugtracker-3 mit.
