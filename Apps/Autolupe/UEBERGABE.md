# Übergabe Autolupe (Projekt fahrzeugcheck) – Konto 2

Stand 14.12.2026 spätabends (Bau Testversion 1). Chat „1 App-Programmierung › Fahrzeug-Check“ (Konto 2), Wecker „Wecker › Fahrzeug-Check (stündlich)“ (von der Steuerung angelegt).
Zweig `claude/fahrzeugcheck-leitbild` (von `hebc7k`). Projektseite: `koordination/projektseite/projekte/fahrzeugcheck.json` (cznay1).

## Erledigt
- Steckbrief `APP.md`, Gesprächsbuch `VERLAUF.md`, Annahmen in `koordination/entscheidungen/fahrzeugcheck.md`, Hürden in `koordination/HUERDEN.md`.
- `LEITBILD.md` (carVertical; US CARFAX). Lücke: App-Store-Bildschirmfotos/Tabs nicht abrufbar (Netz) → Video-Auftrag an den Video-Chat gestellt.
- `SOLL.md` mit Menü, Abläufen, Nische, Aufbau-Variante (Abstand ≥ 8), Preis-Vorschlag, Kein KI-Look.

## In Arbeit
- Entwürfe in `entwuerfe/` (5 Grundstile, 7 Bildschirme × 5 Varianten, Zweitbewertung blind, bewertung.md, theme-platz1.md).
- Astra-Entwurfsauftrag `docs/qualitaet/gegenlesen/eingabe/design-autolupe-entwurf-auftrag.md` (cznay1) + Zeile in anfrage.txt.

## Nächste Schritte
1. Astra-Ergebnis `docs/qualitaet/gegenlesen/frage-design-autolupe-entwurf-1.md` rendern (`entwuerfe/astra/`), alle Entwürfe gemeinsam bewerten (bis 3 Runden), Platz 1 bauen.
2. (Gebaut 14.12., offen: Prüflauf und TestFlight – siehe „Testversion 1 gebaut“) Bau: App-Ordner nach `docs/NEUE_APP_HINZUFUEGEN.md` (project.yml, Recipe.swift, L10n mit Sprachauswahl, 8 Sprachen), Proxy-Rezept `proxy/src/recipes/autolupe.ts`
   (Foto-Befunde, Fahrgestellnummer nur offline in der App), Tests, ein Prüflauf, TestFlight.
3. Variante in `docs/VARIANTEN.md` über die Meldungsdatei an die Steuerung melden.

## Testversion 1 gebaut (14.12.2026, noch nie kompiliert – kein Mac)
- **App** `Apps/Autolupe`: `project.yml` (Bundle `com.nielspiter.autolupe`, 8 Sprachen, Schriften Antonio Bold, Bai Jamjuree 400/500/600/700,
  Fragment Mono aus Google Fonts mit `Resources/Fonts/OFL.txt`; Antonio als feste Instanz wght 700 aus der variablen Datei), App-Symbol
  (`icon_motif.py` → `scripts/make_icon.py`), `PrivacyInfo.xcprivacy` (Fotos, App-Funktion), `screenshots.txt`.
- **Sources:** Einstieg `AutolupeApp.swift` (CoreRoot/CoreServices, Demo-Ergebnis), `Recipe.swift` (Rezept `autolupe`, Aufbau-Variante SOLL §6:
  classic · segments · tiles · mittig · straightToScan · calm · checklist · none · timeline; `theme.system = .premium`; Monat 6,99 €, Jahr 24,99 €,
  3 Tage), Theme zentral in `Style/Pruefbericht.swift` (alle Farben hell/dunkel, Schriften, Radien, Linien; die 4 anderen Grundstile über
  `-al.stil <name>`), `L10n.swift` (Sprachwahl „Wie das iPhone“ + 8, sofort wirksam; Einheit km/Meilen).
  Modelle: `Vin.swift` (Prüfziffer ISO 3779/US, Modelljahr Stelle 10 mit Stelle-7-Regel für Nordamerika, WMI-Tabelle ~70 Kennungen, VW-Modellcodes
  und Werke VW/Audi, Abgleich mit dem Inserat), `Inspection.swift` (12 Stationen, Befunde, Zustände, `Rules`: Verhandlungsspanne, Urteil,
  Kilometer-Plausibilität), `Garage.swift` (Speicher: eine JSON-Datei in Application Support + Fotos als JPEG je Besichtigung, Gratis-Besichtigung,
  faire Grenze 60 Auswertungen/Tag im Abo), `Checklists.swift`, `Analysis.swift` (tolerantes Lesen der KI-Antwort).
  Bildschirme: eigene klassische Leiste mit Knopf „Besichtigung starten“ / „Rundgang fortsetzen n/12“, Garage (FIN-Streifen, Draufsicht-Schadenkarte,
  Zeitleiste, Gemerkt), Auto anlegen (Entwurf bleibt erhalten, Doppeltipp-Schutz), FIN eintippen + entschlüsseln + Abgleich + Rückruf-Link,
  Rundgang (Sucher-Fläche mit Schablone, Mini-Draufsicht, Stationsstreifen, Worauf achten, Überspringen) über `ScanFlowView` (bis 4 Fotos),
  Stations-Ergebnis (sofort übernommen, „Stimmt nicht“, Ergänzen über `CorrectionSheet`), Prüfbericht (Urteil, „kein Gutachten“, `EstimateRange`,
  `ConfidenceBadge`, `ReasonRow`, `SourceNote`, Reifen-Skala, Kilometer-Streifen, PDF über `ReportPDF`), Berichte + Vergleich (bis 3 Spalten),
  Checklisten (4 Listen, je Auto), Profil (Kern-`CoreSettingsView` + Gratis-Stand, Einheit, Sprache, Daten).
- **Gratis:** `freeScans: 0`; die erste Besichtigung ist gratis (`isFreeOfCharge`, je Station höchstens 2 Auswertungen), danach Bezahlseite des Kerns.
- **Tests** `Tests/AutolupeTests.swift`: Prüfziffer, Modelljahr, WMI/Modell/Werk, Inserat-Abgleich, Verhandlungsspanne (Rundung, unsicher, Deckel 35 %),
  Urteil, Stationszustände, Kilometer-Regel, Eingabe-Zahlen, KI-Antwort lesen, Speicher (Fotos, Häkchen, Neu-Auswertung, Gratis genau einmal,
  kaputte Datei). Feste Zeitpunkte.
- **Proxy** `proxy/src/recipes/autolupe.ts` (+ `proxy/test/autolupe.test.ts`, 7 Tests): Befunde je Station mit Stelle, Art, Schwere, Sicherheit,
  Begründung, Frage an den Verkäufer, Abschlag-Spanne; Kennzeichen/Personen/Dokumente ignorieren; `finalize` ordnet, rundet und deckelt Spannen,
  entfernt Befunde ohne Fahrzeug und unplausible Profil-/Kilometerwerte; Antwortsprache aus der App (`answer_language`, auch NL/PL).
- **Seiten** `docs/autolupe/privacy.html`, `docs/autolupe/support.html` (Verantwortlicher und Kontakt noch als gelbe Lücke).
- **Texte** über `werkzeuge/texte.py` (303 Schlüssel × 8 Sprachen, prüft Platzhalter und auch indirekt benutzte Schlüssel).

## Offline-Prüfungen (14.12.2026)
- `python3 scripts/check_strings.py`: grün („Übersetzungen OK“, keine Warnung für Autolupe; „unbenutzt“-Hinweise sind indirekte Schlüssel).
- `python3 Apps/Autolupe/werkzeuge/texte.py`: grün (Schlüssel gleich in allen 8 Sprachen, Platzhalter gleich).
- Proxy `npm run typecheck` und `npm test`: grün (99 Tests, davon 7 Autolupe).
- `koordination/zugang1/kernimport.py HEAD Autolupe`: 0 Treffer; `quellwaechter.py HEAD Autolupe`: 0 Treffer.
- Swift nicht übersetzt (kein Mac). Erster Mac-Lauf steht aus.

## Welche Zahlen stammen nicht aus einer Datei?
Faustregel Laufleistung 9.000–13.500 km/Jahr, Deckel 35 % des Preises, 2 Gratis-Auswertungen je Station, 60 Auswertungen/Tag, Profil-Grenzen
1,6 mm (StVZO § 36) und 3 mm (Empfehlung), WMI-/Modell-/Werk-Tabellen (von Hand aus allgemein bekannten Zuordnungen), Werkstattpreise im Prompt.
Alle stehen als benannte Konstanten in `Sources/Model/Inspection.swift`, `Sources/Model/Vin.swift` bzw. im Rezept; eine Quelldatei mit Stand je Zeile
fehlt noch (Handbuch Schritt 5).

## Nächste Schritte (Bau)
1. **Freischaltung für die CI (nicht selbst eingetragen):** `scripts/aktive_apps.txt` nennt nur GainPlate und Wiederwert; damit die CI Autolupe baut,
   muss Autolupe dort stehen (auf diesem Zweig oder durch die Steuerung). Erst dann ein Mac-Lauf mit Zweck „Testversion 1“, vorher hebc7k einmischen.
2. Ersten Mac-Lauf abwarten und Übersetzungsfehler beheben (Swift nie kompiliert; größte Risiken: Ansichten-Typprüfung in `ReportsView`/`GarageView`).
3. App Store Connect: Abos `autolupe.premium.monthly` (6,99 €) und `autolupe.premium.yearly` (24,99 €, 3 Tage gratis) anlegen (Inhaber, Geld).
4. Datenschutz-/Hilfe-Seiten: Verantwortlicher und Kontakt eintragen; Datenblatt in App Store Connect: Fotos (App-Funktion, nicht verknüpft).
5. FIN per Kamera (SOLL: 2 Tipps) fehlt noch – heute nur Eintippen. Demo-Ergebnis ist nur auf Deutsch.
6. Variante in `docs/VARIANTEN.md` über die Meldungsdatei an die Steuerung melden; Zahlen-Tabellen als Quelldatei (siehe oben).

## Meilensteine (Schätzung)
Leitbild+Soll 15.12. · Entwürfe+Astra 16.12. · Testversion 1 19.12. · Testversion 2 23.12. · Store-Texte 30.12. · Einreichen (nach Ja) 8.1.2027 · Veröffentlichung 15.1.2027

## Prüflauf (14.12.2026, Konto 2)
Lauf-Zweig `claude/fahrzeugcheck-lauf` (Wegwerf, `scripts/aktive_apps.txt` = nur Autolupe, nie einmischen). CI-Lauf 49343009122 per Auslösen gestartet.
Nächste Runde: Ergebnis lesen (`gh api repos/nielspiter/Neue-App/actions/runs/49343009122/jobs`), Fehler auf `claude/fahrzeugcheck-leitbild` beheben,
Lauf-Zweig mit `git merge` nachziehen und neu auslösen (höchstens 3 echte Bau-Läufe am Tag). Grün → TestFlight-Workflow mit Ordner `Autolupe`.
Astra: `frage-name-autolupe-1` (Name+Symbol) und `frage-design-autolupe-entwurf-1` (Entwürfe) in der Warteschlange; Ergebnisse in docs/qualitaet/gegenlesen/ auf cznay1.
