# Fahrtenbuch: Wünsche an den gemeinsamen Kern

Stand 2026-12-04. Für den Strang „Alle 30 Apps fertigstellen und Fortschritt zeigen“. **Der Kern wird von uns nicht geändert**, dies sind nur Wünsche. Der Bau von Fahrtenbuch beginnt erst nach der Steuerberater-Frage; die Wünsche W1 bis W3 können ohne den Bau jetzt vorbereitet werden, weil sie auch andere Apps brauchen. Gesehen im Stand `origin/claude/project-thread-hebc7k` (Kern-Ordner `Packages/PhotoCore/Sources/PhotoCore`: AI, Access, Capture, Components, Config, Design, Gamification, Onboarding, Paywall, Pricing, Profile, Safety, Shell; `Shell/Reminders.swift` und `AI/ResultCache.swift` vorhanden).

| Nr. | Wunsch | Warum | Auch nützlich für | Dringlichkeit |
| --- | --- | --- | --- | --- |
| W1 | **Unveränderliches Buch (Append-only mit Hash-Kette):** kleiner Baustein mit „Eintrag anhängen“, „Korrekturzeile anhängen (mit Grund)“, „Kette prüfen“, Ausgabe der Kopf-Prüfsumme; Speicher lokal, kein Überschreiben, getestet in der Kern-CI | Pflichtpunkt P2 (Sperrpunkt); gehört nicht in die App allein, weil er prüfbar und gemeinsam getestet sein soll | Habgut (Inventar mit Belegen), Fangbuch (Fangmeldung), Briefklar (Fristen) | hoch |
| W2 | **PDF-Berichts-Baustein:** Kopf/Fuß mit Seitenzahl, Tabellen über mehrere Seiten, Anhang „Änderungsprotokoll“, Kopf-Prüfsumme und App-/Tabellen-Fassung im Fuß (heute baut jede App eigenes PDF: Wandklar `DefectPDF.swift`, Habgut `Export.swift`) | P9, V4, Messlatte Nr. 14 (Sperrfehler bis ins Dokument) | Habgut, Wandklar, GainPlate (`DoctorReport.swift`) | hoch |
| W3 | **Fristen-Erinnerungen verallgemeinern** (`Reminders.swift`): je Eintrag Datum + Text, sammelt mehrere Fristen zu einer Mitteilung, Verlauf bleibt lokal | P3, V1 | Fangbuch (`SeasonReminders`), Spurenfrei, Briefklar | mittel |
| W4 | **Zahl-Lese-Scan als Ablauf:** `ScanFlowConfig`-Variante „eine Zahl lesen und bestätigen“ (Rahmen im Querformat, Zahlenfeld mit Plus/Minus, Bestätigung, „nicht lesbar“ als gleichwertiges Ergebnis, `alternateEntry` für Handeingabe). Proxy-Rezept `odometer` (Schema: Gesamtstand, Tageszähler, Einheit, lesbar ja/nein, Grund) schreibe ich im Rezeptordner `proxy/src/recipes/`, wenn der Bau startet | V3, Freigabetest | Habgut (Seriennummer lesen), Haarbild nicht | mittel |
| W5 | **Menü mit Zähler-Kennzeichen:** `TabShell` zeigt eine Zahl am Reiter („3 offen“) und färbt ab einer Schwelle (Signalgelb) | V1: Frist-Stapel braucht die Zahl am Reiter | Briefklar (offene Briefe), Wiederwert (offene Verkäufe) | mittel |
| W6 | **Berechtigungs-Erklärschritt** im `OnboardingFlow` („Standort: immer“, mit Folge für Akku und Genauigkeit, mit Weg ohne Berechtigung) | P12; Apple verlangt nachvollziehbare Zweckangabe | Fangbuch (Wetter), Entdeckerfuchs | mittel |
| W7 | **Gratis-Zählung nach Einträgen statt nach Fotos** (`freeScans` heißt Foto-Auswertungen; hier „Fahrten im Monat“ und „Tacho-Fotos pro Tag“ getrennt) | Bezahlmodell laut Fragebogenvorschlag; Lehre „Gratis nur, was nichts kostet“ | Habgut, Fangbuch | mittel |
| W8 | **Sicherung mit Schlüssel** (GainPlate `Backup.swift`) als Baustein | P10 | Habgut, Fangbuch | niedrig |
| W9 | **CI-Zeit:** Fahrtenbuch hat viele Logik-Tests und wenige Fotos: bauen/testen schnell, Fotos auf Abruf (wie GainPlate nach Zeitfresser-Regel) | Lehre | alle | niedrig |
| W10 | **Entwurfs-Tabelle `LayoutVariants`:** Zeile für Fahrtenbuch in `docs/VARIANTEN.md` eintragen (Vorschlag im Soll), `Theme.premium` nutzen | Nr. 28, A20 | – | niedrig |

**Bewusst nicht im Kern (bleibt in der App):** Hintergrund-Fahrterkennung (CoreLocation, Bewegungsart), Fahrten-Datenmodell, Orte, Kilometerrechner, Vergleichsrechner. Diese sind der eigene Nutzen der App (Apple-Regel 4.3) und für andere Apps nicht gebraucht.

**Offen, bevor gebaut wird (nur am Gerät prüfbar, Schritt für Niels, später gebündelt):** Hintergrund-Standort und Akku am echten iPhone; Erkennung am echten Auto; CarPlay/Watch nicht in Phase 1 (CarPlay braucht eine eigene Freigabe bei Apple, Aufwand ungeklärt, bitte nicht annehmen).

## Stand der Wünsche (Vermerk 4.12.2026, Koordinator)

- **W1 erledigt im Kern** (`hebc7k`, Stand `1b8ffb69`): `SealedChain` (anhängen, korrigieren mit Grund, prüfen, Kopf-Prüfsumme) und `SealedBook` (lokale Datei).
- **W2 erledigt im Kern** (derselbe Stand): `ReportPDF` (Überschriften, Absätze, Tabellen über mehrere Seiten, Fuß „Seite x von y“, Änderungsanhang mit Prüfergebnis).
- **W3 erledigt im Kern** (`hebc7k`, Stand `db5d4263`): `DueReminders.schedule(items, group:, title:, leadDays:, hour:)`; mehrere Fristen am selben Tag als eine Mitteilung, höchstens 40 Tage im Voraus; die App fragt die Erlaubnis selbst im passenden Moment. W4 bis W8 bündelt der Kern-Strang zum Start des Baus; W9, W10 offen.
- KI-Kosten-Grenze gilt im Durchschnitt der zahlenden Kunden (Ziel unter 5 %, Obergrenze 5 bis 7 %); Tagesgrenzen bleiben als Notbremse.
- Bau wartet auf Niels' Antwort zur Preis- und Steuer-Karte (Durchlauf 7).
