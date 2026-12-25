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
| Eigenes Bild | „Der Strich“ vom oberen zum unteren Wert in echter Länge: Heute, Eintragen, Verlauf, Tag, Bericht, PDF, Messwoche, Vergleich, Personen, Bezahlseite, Leiste, App-Symbol (`Sources/Views/Pressure.swift`); er steht auf der hellen Säule des unteren Werts, beide Werte wachsen nach oben zu ihrer Ziel-Linie: darunter = im Ziel, Himbeere ist genau die Strecke von der Linie bis zum Wert, immer über der Linie und gefüllt; Messwoche immer als sieben Tage von links nach rechts (`WeekStrokes`, `Insights.measuringWeek`) mit einem Satz je Tageszeit „x von y im Ziel“ (`WeekSentences`), der Kreis (`WeekRing`) nur zum Wochenabschluss; in größter Schrift als Liste (`WeekList`); richtige Messhaltung als warme Figur mit Gesicht vor der ersten Messung und in der Pause (`PostureFigure`); Heute und Eintragen mit großem Strich auf seiner Skala (`ScaleStroke`); Vergleich und Bezahlseite teilen sich `CompareFigure` |
| Ziel und Mittel | zwei Obergrenzen („unter 135“, „unter 85“), kein Bereich. Heute, Woche und Verlauf zeigen das Mittel je Tageszeit in ganzen Zahlen, geprüft wird ungerundet; rundet es auf das Ziel, obwohl es darunter liegt, steht Ziel − 1 (`Average.shown`). Der Hinweis bei sehr hohem Wert prüft jede einzelne Messung (`Insights.veryHigh`) |
| Farben | kühl-heller Grund; morgens dunkelgrau, abends blaugrau; Himbeere nur für „nicht im Ziel“: die Strecke vom Wert bis zum Ziel und genau die betroffene Zahl; gepunktet = Ziel, kleiner leerer Umriss in Blaugrau = noch offen, kurzer Strich = keine Messung; Hauptknopf und Eingabemarke tintenviolett (`Sources/Views/Style.swift`) |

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
