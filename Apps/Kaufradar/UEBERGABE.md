# Kaufradar: Übergabe an Wiederwert (Bereich „Angebot prüfen“)

Stand 28.11.2026, Zweig `claude/project-thread-5f3wwa` (Commit 86b447b und folgende). Entscheidung des Inhabers vom
28.11.2026 (`docs/EINREICHEN.md`): Kaufradar wird nicht eingereicht, sondern Bereich der zusammengelegten Verkaufs-App. **Träger ist Wiederwert** (Korrektur 28.11., Bauvorgabe `docs/soll/Wiederwert-zusammengelegt.md`). Nichts
löschen; der Ordner `Apps/Kaufradar` bleibt als Vorlage stehen, bis Wiederwert den Bereich hat.

## Was übernommen werden kann

| Teil | Datei | Übernahme | Hinweis |
| --- | --- | --- | --- |
| KI-Anweisung + Schema | `proxy/src/recipes/bargain.ts` | **unverändert** (eigene Rezept-Kennung `bargain`) | Eine App darf mehrere Rezepte rufen (`AnalysisClient` mit anderer Kennung) – mit dem Kern-Strang klären, ob `CoreServices` eine zweite Kennung je App zulässt; sonst eigenes Feld `mode: offer` im Wiederwert-Rezept. 14 Proxy-Tests grün. Zweck und Fundorte werden absichtlich **nicht** gesendet (Datenblatt). |
| Rechenlogik | `Sources/Deal.swift` | **unverändert**, nur in `Apps/Wiederwert/Sources/Offer/` legen | Urteil (gut/fair/teuer/**unsicher**), Gegenvorschlag (abgerundet, nie über Angebot), Schmerzgrenze, Zustandsfaktoren, Betrugs-Warnwörter aus Anzeigentext, „verdächtig billig“, Nachricht in drei Tönen, Preis aus Text lesen. Reine Funktionen, keine Kern-Abhängigkeit außer `Money`/`PriceEstimate`. |
| Datenmodell | `Sources/Models.swift` | `BargainAnalysis` unverändert; `Find` (@Model) nur, wenn die App eine eigene Merkliste für Kaufangebote will | Sonst `Find` in das bestehende Wiederwert-Modell als Art „Kaufangebot“ einfügen. |
| Ergebnis-Bildschirm | `Sources/Views/CheckResultView.swift` | übernehmen, Aussehen an Wiederwert anpassen | Reihenfolge: Foto mit Stempel → Angebotspreis eingeben → Urteil mit großem nächsten Schritt und Spanne „übliche Preise, geschätzt“ → Verhandeln (Gegenvorschlag, Schmerzgrenze, Ton, Satz kopieren) → Prüfen (Warnzeichen, Übergabe-Liste) → Links zum Selbst-Vergleichen. |
| Bausteine | `Sources/Views/DealViews.swift` | `VerdictStamp`, `DealMeter` übernehmen; `RadarScope` war das Kaufradar-Markenzeichen und kann entfallen | |
| Ablauf nach dem Kauf | `Sources/Views/FindDetailView.swift` | optional | Fahrplan prüfen → verhandeln → gekauft (Preis) → behalten/weiterverkaufen; Weiterverkaufen kann direkt in den Weg „Inserat schreiben“ führen. |
| Tests | `Tests/KaufradarTests.swift` | mit `Deal.swift` übernehmen | Urteils-Zonen, Gegenvorschlag 120→100 / 300→110 / 60→60, Schmerzgrenze, Zustand, Warnwörter, Preis lesen, Nachricht, Zusammenfassung. **Noch nie auf dem Mac gelaufen** (alle CI-Läufe wurden durch neue Pushes abgebrochen); Lauf 46177923127 prüft das gerade. |
| Texte | `Resources/*/Localizable.strings` (≈ 250 Schlüssel DE+EN) | Schlüssel `verdict.*`, `fraud.*`, `tone.*`, `msg.*`, `check.*`, `result.*`, `cond.*` | Erzeugt mit einer Liste (Schlüssel, de, en); vor Übernahme mit Präfix `offer.` versehen, damit nichts mit Wiederwert kollidiert. |
| KI-Testfotos | `qa/testfotos/faelle.json`, Eintrag `apps.bargain` | unverändert | Kopfhörer (2×), Fahrrad, Skulptur (Nischenware → unsicher), dunkles Foto, Landschaft, Katze. |
| Demo | `Resources/DemoOffer.json` | für Bildschirmfotos | Sony WH-1000XM4, 120 € am Preisschild, übliche Preise 95–135 €. |

Nicht übernehmen: Symbol, Farben (#4F7F0A), Radar-Startseite, Bezahlseite und Abo-Kennungen von Kaufradar.

## Erkenntnisse, die für die ganze Verkaufs-App gelten

- **Zielgruppe Privatkäufer, nicht Händler.** Keine Gewinn-nach-Gebühren-Rechnung als Hauptsache (gibt es bei
  ThriftAI/Underpriced); nur eine kleine Zeile „Falls du es später wieder verkaufst: etwa … bis …“.
- **„Unsicher“ ist ein Ergebnis.** Bei unsicherer Erkennung kein Preisurteil, sondern Bitte um Marke/Modell oder
  Typenschild-Foto. Wichtigster Sperrfehler: „Guter Preis“ bei falsch erkanntem Modell.
- **Spanne heißt nie „Marktpreis“**, sondern „übliche Preise, geschätzt“, mit Datum und Links zu Kleinanzeigen, eBay
  (verkaufte Artikel) und Vinted zum Selbst-Nachsehen.
- **Betrug** wird nur aus fester Warnwort-Liste und Preis erkannt (Vorkasse, „Freunde“-Zahlung, Ausland, weg von der
  Plattform, unter 60 % von unten). Nie „sicher, kein Betrug“ sagen; Satz „Kein Warnzeichen erkannt“ nur mit Ablaufdatum der Liste.
- **Gegenvorschlag abrunden** (`Deal.roundDown`), nicht kaufmännisch runden: sonst liegt er über dem Marktwert.
- **Zweiter Eingang:** Bildschirmfoto einer Anzeige statt Foto vom Gegenstand (Preis und Text kommen dann aus der Anzeige).
- **Bedarf:** Zahlen werden nur Viel-Käufer (2 bis 8 Prüfungen im Monat); Gelegenheits-Käufer reichen die Gratis-Prüfungen.
  Für sie ein Einmal-Paket prüfen.

## Freigabetest, Anspruch, Datenblatt, Bedarfsblatt (Messlatte 3.0)

Fertig ausgearbeitet in `Apps/Kaufradar/SOLL.md` (Abschnitt 0) und `Apps/Kaufradar/APP.md` (Datenblatt,
Bedarfsblatt). Das zusammengelegte Soll schreibt der Strang „Apps zum Branchenführer optimieren“; diese Abschnitte
können als Teil „Angebot prüfen“ übernommen werden. Alle Kaufradar-Punktzahlen sind „nicht nach Fassung 3.0 bewertet“.
