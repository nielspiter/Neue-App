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
| Eigenes Bild | „Der Strich“ vom oberen zum unteren Wert in echter Länge: Heute, Eintragen, Verlauf, Tag, Bericht, PDF, Messwoche, Vergleich, Personen, Bezahlseite, Leiste, App-Symbol (`Sources/Views/Pressure.swift`); das Ziel sind zwei klar getrennte zarte Flächen (`GoalZones`), eine nur um das obere, eine nur um das untere Strichende, klare Oberkante = Grenze, nach unten offen, Himbeere liegt nie darin; im Verlauf stehen sie nicht (in jeder Zeile wiederholt flimmerten sie); Himbeere ist nur ein Ende außerhalb seiner Fläche, bei einem Wert genau auf der Grenze steht die Kappe auf der Linie: oben das Stück über der Grenze, unten der Endpunkt am Wert, ab 8 Punkt Breite mit Pfeil nach oben, denn er steht über seiner Grenze (Strecke bis zur Linie und helle Säule waren widersprüchlich und sind weg); die Begrüßung zeigt ihn an einem Beispiel mit 132 und 84 an den Enden; Messwoche immer als sieben Tage von links nach rechts (`WeekStrokes`, `Insights.measuringWeek`); die Zeile „Im Ziel: morgens x von y, abends x von y“ (`WeekLine`, größte Schrift `WeekSentences`) steht darunter und im Verlauf und ist zugleich die Farberklärung; offen ist immer derselbe kleine blasse Strich, auch an kommenden Tagen morgens und abends; der große Kreis (`WeekRing`) zum Wochenabschluss, Morgen und Abend je Tag dicht beieinander, an verfehlten Tagen mit Wert; Bericht mit einem hohen Diagramm und den Mitteln morgens/abends als Umschalter, das PDF zeigt beide Diagramme; in größter Schrift als Liste (`WeekList`); richtige Messhaltung als freigestelltes Bild (`PostureFigure`), vor der ersten Messung und unter „So messen Sie richtig“ mit vier Hinweislinien (`PostureGuide`), dort auch der Arm mit Maßlinie (`CuffPhoto`); Heute und Eintragen mit großem Strich auf seiner Skala (`ScaleStroke`); Vergleich und Bezahlseite teilen sich `CompareFigure` |
| Ziel und Mittel | zwei Obergrenzen („unter 135“, „unter 85“), kein Bereich. Heute, Woche und Verlauf zeigen das Mittel je Tageszeit in ganzen Zahlen, geprüft wird ungerundet; rundet es auf das Ziel, obwohl es darunter liegt, steht Ziel − 1 (`Average.shown`). Der Hinweis bei sehr hohem Wert prüft jede einzelne Messung (`Insights.veryHigh`) |
| Farben | kühl-heller Grund; morgens dunkelgrau, abends blaugrau; Himbeere nur für „nicht im Ziel“: das Strichende außerhalb seiner Zielfläche und genau die betroffene Zahl; zarte Fläche = Ziel, kleiner blasser Strich = noch offen, kurzer Strich = keine Messung; Hauptknopf und Eingabemarke tintenviolett (`Sources/Views/Style.swift`) |

## Eigener Nutzen (Apple 4.3)
Schnellster Eintrage-Ablauf (3 Zahlen + 1 Tipp), Arzt-Bericht gratis, eigenes Ziel statt fremder Ampel, keine Werbung,
kein Konto, alles lokal. Keine zweite Gesundheits-App mit gleichem Zweck im Portfolio.

## Restrisiko ohne Prüfung
Keine Aussage „gesund/krank“, keine Diagnose, keine Therapie-Empfehlung; Leitlinien-Farben nur auf Wunsch mit Quelle und
Satz „Orientierung, keine Diagnose“. Damit kein Medizinprodukt (MDR) – bleibt Einschätzung ohne Fachprüfung.

## Offene Punkte
- Name/Marke prüfen (Niels). Datenschutz/Impressum: Name und Anschrift (Niels).
- Apple Health: Fähigkeit HealthKit für die App-ID einschalten (vor dem ersten signierten Bau). Leitlinien-Farben: rechtliche Einschätzung offen, nicht gebaut.
- Nicht gebaut: Foto-Ablesen (Entscheidung), Medikamenten-Erinnerung, CSV-Einlesen, Widget/Watch, iCloud-Abgleich.

## Bildnachweise
| Bild | Verwendung | Herkunft |
|---|---|---|
| `haltung` | Messhaltung auf Heute und unter „So messen Sie richtig“ | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026, Tischende und Bodenschatten nachbearbeitet; die Person gibt es nicht |
| `manschette` | Sitz der Manschette unter „So messen Sie richtig“ | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026; die Person gibt es nicht |
