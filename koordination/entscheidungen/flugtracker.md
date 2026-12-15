# Entscheidungen Flug-Tracker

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
