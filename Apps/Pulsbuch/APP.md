# Pulsbuch

**Zweck:** Blutdruck, Puls und auf Wunsch Gewicht in Sekunden eintragen, Verlauf und Mittelwerte sehen und dem Arzt einen
Bericht (PDF/CSV) mitgeben. Nur Tagebuch: misst nicht, deutet nicht, ersetzt keinen Arzt (kein Medizinprodukt).

**Zielgruppe:** Erwachsene, die auf Rat ihres Arztes regelmäßig Blutdruck messen, und Angehörige, die Werte für sie führen.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Pulsbuch` / „TensiNote“ (seit 23.12., Markenprüfung vor Veröffentlichung) |
| Bundle-ID | `com.nielspiter.pulsbuch` |
| Proxy-ID | keine (keine KI-Auswertung) |
| Abos | `pulsbuch.premium.yearly` 39,99 € (7 Tage gratis), `pulsbuch.premium.monthly` 6,99 €; **kein Wochenabo** |
| Gratis | eintragen ohne Grenze, Verlauf, Filter, Diagramm 7 und 30 Tage, Arzt-Bericht PDF/CSV für jeden Zeitraum, Erinnerungen, Apple Health |
| Abo | mehrere Personen, Vergleich mit dem Zeitraum davor (morgens/abends), 90 Tage/alles im Diagramm |
| Aufbau | Wort-Leiste Heute · Verlauf · Bericht, Einstellungen oben rechts; Eintragen als ein Knopf unten; Begrüßung → Zeiten → Zielfrage ohne Vorauswahl (`GoalQuestionView`) → Plan → App; Tagesblatt, Messwoche-Abschluss (`WeekDoneView`), PDF-Vorschau mit Name und Geburtsdatum (freiwillig, auf dem iPhone gespeichert, geht nur mit dem geteilten Bericht oder der iPhone-Sicherung hinaus, sonst Schreiblinie), CSV und Teilen; eigene Bezahlseite (`OfferView`) |
| Eigenes Bild | „Der Strich“ vom oberen zum unteren Wert in echter Länge, immer für genau ein Wertepaar mit seinen zwei Zahlen: Heute, Eintragen, Tag, Vergleich, Personen, Bezahlseite, Leiste, App-Symbol (`Sources/Views/Pressure.swift`); das Ziel sind zwei klar getrennte zarte Flächen (`GoalZones`), eine nur um das obere, eine nur um das untere Strichende, klare Oberkante = Grenze, nach unten offen, Himbeere liegt nie darin. Mehrere Tage stehen dagegen als Punkte in zwei Spuren „Oben“ und „Unten“, jede mit ihrer Ziellinie (`Sources/Views/Tracks.swift`: Woche, Messwoche, Bericht, PDF): unter der Linie = im Ziel, darüber und in Himbeere = nicht; viele Striche nebeneinander musste man erst lernen. Der Verlauf ist eine Zahlenliste, ein roter Punkt davor heißt „nicht im Ziel“. Am Strich ist Himbeere nur ein Ende außerhalb seiner Fläche, bei einem Wert genau auf der Grenze steht die Kappe auf der Linie: oben das Stück über der Grenze, unten ein zartes Stück vom geraden Strichende bis zur Linie, dort rund; die Begrüßung zeigt ihn an einem Beispiel mit 132 und 84 an den Enden; Messwoche immer als sieben Tage von links nach rechts (`WeekTracks`, `Insights.measuringWeek`); die Zeile „Im Ziel: morgens x von y, abends x von y“ (`WeekLine`, größte Schrift `WeekSentences`) steht darunter und ist zugleich die Farberklärung; offen ist immer derselbe kleine blasse Punkt, auch an kommenden Tagen morgens und abends; zum Wochenabschluss dasselbe Bild unter dem großen Mittel, einen Kreis gibt es nicht mehr; Bericht mit dem Ergebnissatz groß über einem Diagramm (`PartTracks`) und den Mitteln morgens/abends als Umschalter, das PDF zeigt beide Diagramme; in größter Schrift als Liste (`WeekList`); richtige Messhaltung als freigestelltes Bild (`PostureFigure`), vor der ersten Messung und unter „So messen Sie richtig“ mit vier Hinweislinien (`PostureGuide`), dort auch der Arm aus der Nähe mit zwei Fingern zwischen Manschette und Ellenbeuge (`CuffPhoto`); Heute und Eintragen mit großem Strich auf seiner Skala (`ScaleStroke`); Vergleich und Bezahlseite teilen sich `CompareFigure` (Grenzen und „Oben“/„Unten“ rechts am Rand); im Tagesblatt stehen die Mittel je Tageszeit groß über den Strichen; im Bericht ist der höchste Ausreißer beschriftet |
| Ziel und Mittel | zwei Obergrenzen („unter 135“, „unter 85“), kein Bereich. Heute, Woche und Verlauf zeigen das Mittel je Tageszeit in ganzen Zahlen, geprüft wird ungerundet; rundet es auf das Ziel, obwohl es darunter liegt, steht Ziel − 1 (`Average.shown`). Der Hinweis bei sehr hohem Wert prüft jede einzelne Messung und bleibt, bis er geschlossen wird (`VeryHighNotes`); an solchen Tagen keine Feier und keine Bewertungsfrage |
| Ziel zu Hause | Verglichen wird nur mit `Person.homeTarget`: Ein Ziel über 135/85 (z. B. 140/90 aus der Praxis) bleibt gespeichert und sichtbar, aber „Im Ziel“ steht dann nirgends; Heute, Verlauf, Tagesblatt, Bericht, Mein Ziel, Plan und PDF sagen, warum. Bestätigt die Person, dass die Praxis es für zu Hause genannt hat (`TargetRange.forHome`), wird verglichen, höchstens bis 145/85 (NICE NG136); entschieden wird nur in `TargetRange.compared`. Eine Tageszeit mit sehr hohem Einzelwert zählt nie als „Im Ziel“ (`Insights.isInTarget`) |
| Notruf | nach dem Land des iPhones, nie nach der Sprache (`EmergencyCall`, Liste mit Quellen), sonst „örtlicher Notruf“; darunter klein das Land und „im Ausland: örtlicher Notruf“. Im Hinweis bei sehr hohem Wert steht er als dunkles Feld zuerst (`VeryHighNotice`); beim Eintragen machen die Tasten dafür Platz, ein Tipp auf eine Zahl holt sie zurück |
| Farben | kühl-heller Grund; morgens dunkelgrau, abends blaugrau; Himbeere nur für „nicht im Ziel“: das Strichende außerhalb seiner Zielfläche, der Punkt über seiner Ziellinie und genau die betroffene Zahl; zarte Fläche = Ziel, kleiner blasser Punkt = noch offen, leerer Platz = keine Messung; Hauptknopf und Eingabemarke tintenviolett (`Sources/Views/Style.swift`) |
| Neue Gestaltung (Test) | `LookVariant.bold`, nur in Testversionen, umschaltbar ganz unten in den Einstellungen; im App Store gilt immer die bisherige. Heute: die Messung als Körper mit Licht zwischen den zwei Ziellinien, die Zahlen darin so groß wie auf der bisherigen Seite (`TodayView.digits`), „Oben“ und „Unten“ in den runden Enden, „mmHg“ dazwischen, die noch offene Tageszeit schmal gestrichelt, darunter in voller Breite „Nächste Messung heute, 19:30“ und die Messwoche mit kleineren Punkten auf gespreizter Skala, damit 137, 138 und 140 verschieden hoch liegen (`BoldPulse.swift`, `WeekTracks.isAiry`). Himbeere ist oben nur das Stück über der Ziellinie und unten, blass, das Stück, das bis zu ihr fehlt; „5 über Ziel“ steht direkt an der jeweiligen Linie, vor dem Urteil Haken oder Pfeil. Ohne Messung, in der Pause, nach einem sehr hohen Wert und bei Werten weit weg vom Ziel gilt die bisherige Seite. Bezahlseite: zwei Reihen von Strichen (`BoldCompare.swift`), bei eigenen Werten echte Mittel je Zeitabschnitt, sonst das benannte Beispiel, über die ganze Breite, darunter „vor 180 Tagen“, „vor 90 Tagen“, „heute“; die Mittel 40, die Reihen höchstens 180 hoch, der Nutzen in 17. Heute: Name der Seite 22, „Nächste Messung heute, 19:30“ 20. Bericht: Die Mittel führen, „20 von 28 Morgen im Ziel“ steht leise über dem Diagramm, das den freien Platz bekommt (`ReportView.boldHeights`). Im Bericht und im Verlauf steht vor jeder Tageszeit der Körper im Kleinen (`PartMark`) |

## Eigener Nutzen (Apple 4.3)
Schnellster Eintrage-Ablauf (3 Zahlen + 1 Tipp), Arzt-Bericht gratis, eigenes Ziel statt fremder Ampel, keine Werbung,
kein Konto, alles lokal. Keine zweite Gesundheits-App mit gleichem Zweck im Portfolio.

## Restrisiko ohne Prüfung
Keine Aussage „gesund/krank“, keine Diagnose, keine Therapie-Empfehlung; Leitlinien-Farben nur auf Wunsch mit Quelle und
Satz „Orientierung, keine Diagnose“. Damit kein Medizinprodukt (MDR) – bleibt Einschätzung ohne Fachprüfung.

## Offene Punkte
- Name/Marke prüfen (Niels). Datenschutz/Impressum: Name und Anschrift (Niels).
- Fachlich gegenlesen: Satz zur Schwangerschaft (zu Hause 135/85, sofort Hilfe ab 160/110, AWMF 015-018) die Grenze 145/85 für bestätigte Ziele und die Notruf-Liste vor dem Verkauf.
- Apple Health: Fähigkeit HealthKit für die App-ID einschalten (vor dem ersten signierten Bau). Leitlinien-Farben: rechtliche Einschätzung offen, nicht gebaut.
- Nicht gebaut: Foto-Ablesen (Entscheidung), Medikamenten-Erinnerung, CSV-Einlesen, Widget/Watch, iCloud-Abgleich.

## Bildnachweise
| Bild | Verwendung | Herkunft |
|---|---|---|
| `haltung` | Messhaltung auf Heute und unter „So messen Sie richtig“ | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026, nachbearbeitet: Bildschirm entfernt, Tisch gekürzt, Tischbein und Bodenschatten ergänzt; die Person gibt es nicht |
| `manschette` | Sitz der Manschette unter „So messen Sie richtig“ | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026; die Person gibt es nicht |
