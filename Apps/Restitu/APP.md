# Restitu (Projekt-id sammelklagen, früher „Mitklage“)

Geld zurückholen ohne Provision: Fahrgastrechte (Flug VO 261/2004, Bahn VO 2021/782, Fernbus VO 181/2011) nach Gesetz auf dem iPhone berechnen,
eigener Brief, Fristen-Wache mit Erinnerung, Schlichtung (Schlichtungsstelle Reise & Verkehr); Verbandsklagen (Abhilfe-/Musterfeststellungsklage, VDuG) finden und Anmeldung vorbereiten
(Registerfelder zum Kopieren, kein Brief, keine Zahlfrist). Keine Foto-KI, kein Proxy: Bordkarten-Strichcode (IATA BCBP) wird mit VisionKit auf dem Gerät gelesen. Daten nur lokal (SwiftData).

- Bundle com.nielspiter.restitu · Abos restitu.plus.yearly 19,99 € / restitu.plus.monthly 2,99 €, 7 Tage gratis · gratis: Prüfen + 1 offene Akte
- Grundstil „Tinte“ #1D3C8F (Stilregister)
- Reiter: Fristen · Prüfen · Sammelklagen (nur noch nicht begonnene) · Akten · Ich (eigene Leiste, RootView)
- Sprachen: de en fr es it pt nl pl, Auswahl unter Ich → Sprache
- Katalog `Resources/verfahren.json` (`updated` + `proceedings`, Texte je Sprache in `i18n`, Registerlink `register`): nur Einträge mit Quelle; `verified: true` nur nach Vergleich mit der Einzelseite im BfJ-Verbandsklageregister; `registrationUntil` = letzter Anmeldetag.
  Die App lädt dieselbe Datei von `nielspiter.github.io/Neue-App/restitu/verfahren.json` (Quelle `docs/restitu/verfahren.json`) nach (nur Abruf, keine Nutzerdaten); offline gilt die mitgelieferte oder zuletzt geladene Fassung.
  **Nach jeder Änderung: beide Dateien gleich halten, `updated` erhöhen (Tagesdatum), `python3 Apps/Restitu/tools/pruefe_verfahren.py` laufen lassen, Seiten veröffentlichen**: die App übernimmt nur einen strikt neueren Stand. Einträge mit unbekannter Art/Stand oder ohne https-Quelle werden übersprungen.
- Flughäfen: `Resources/flughaefen.csv`, erzeugt mit `tools/flughaefen.py` (OurAirports, gemeinfrei)
- Tests: `Tests/RulesTests.swift` (Gesetzessätze), `Tests/RechtTests.swift` (Prüfbericht 24.12.2026), `Tests/RestituTests.swift` (Bordkarte, Prüfung, Akten, Katalog, Erinnerungen, Brief)
- Motiv „Band“ (`Views/Lane.swift`, Meisterentwurf 25.12.2026): ein breites Band läuft nach hinten weg, biegt um und kommt als Pfeil zurück. Dunkel = geschehen, hell = steht aus, Grün nur = ausgezahlt.
  Eine Regel (`BandRule`): das ganze Band sind 30 Tage, die Spitze ist der letzte Tag; gilt für „Fristen“, „Akten“ (`DayArrow`: laufende Akten als niedriges Band, Erledigtes als schmaler gerader Pfeil), Akte, Brief, Klagen und die kleinen Zeichen, auch bei 14 Tagen nach der Erinnerung. Bei größter Schrift die niedrige Fassung `BandMetrics.low`.
  Stände ohne laufende Frist zeigt der gerade Verlauf (`CaseTimeline`), die Bezahlseite zwei gerade Pfeile auf gleicher Skala. Antworten sind drei gleichrangige Knöpfe (`AnswerRow`). Eintippen in drei Schritten (`EditorStep`), Start und Ziel an den Enden eines Pfeils; mit jeder Antwort wird ein Stück Band dunkel (`CheckBand`), beim Ergebnis wendet es und trägt den Betrag. Klares Ergebnis: ein Satz „Warum“ und die Vorbehalte, Prüfpunkte hinter „Rechenweg“; ist etwas offen, stehen alle Gründe da. Blasses Band (`.pale`) = es gibt noch nichts. „Gesendet am“ zeigt gleich die Frist als Pfeil (`StepDateSheet`), „Geld ist da“ den erhaltenen Teil der Forderung in Grün (`PaidSheet`). Schrift: SF (`Views/Typo.swift`)
- „Restitu erinnert Sie am …“ steht nur da, wenn die Mitteilung wirklich geplant wird (`ReminderPlanner.willRemind`: Schalter an, in iOS erlaubt, Tag in der Zukunft)
- Frist: läuft erst nach „Haben Sie den Brief gesendet?“ → Ja (`LetterView`), nie schon durch Teilen oder Kopieren. Der Hinweis „Per E-Mail oder Kontaktformular“ steht nur in der App, nie im Brieftext
- Flug über 3.500 km (nicht innerhalb der EU) mit 3 bis unter 4 Std. Verspätung: Die App rechnet vorsichtig mit 300 € statt 600 € und nennt die Kürzung unter „So wird gerechnet“ und im Ergebnis (Art. 7 Abs. 2 VO 261/2004, `Rules.swift`)
- Bezahlseite: Beispiel mit zwei Fällen (800 €), weil ein offener Fall gratis ist; Preise immer mit Zeitraum. Eigene Begrüßung (`WelcomeView`) und Bezahlseite (`PlusView`), `CoreRoot` wird nicht benutzt
- Bildschirmfotos: Startargumente `-seedDemo YES`, `-shotEmpty YES`, `-shotDraft YES`, `-shotPaid YES` (mit `-shotPaidForm YES` das Eintragen davor), `-shotSent YES`, `-shotOpenCase YES`, `-shotOpenProceeding YES`, `-shotLetter YES`, `-shotCheckDemo YES`, `-shotMode rail|bus`, `-shotEditor YES`, `-shotState overdue|early|claim|rejected|registered`, `-shotRemind YES`, `-shotPlus YES` (nur Testfassung), `-shotBottom YES`, `-startTab deadlines|check|proceedings|files|me`
