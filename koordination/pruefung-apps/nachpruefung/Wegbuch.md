# Wegbuch (Kilovia): Nachprüfung

# 27.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext gelesen, wichtige Rechenregeln unter Linux nachgerechnet (Dateien `Logbook`, `AutoTrip`, `Road`). Kein iPhone, kein Mac. Frühere Funktionsberichte zu dieser App gibt es nicht.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter grüner Prüflauf bei GitHub | `d50a5509a` (16.12.) | Lauf 49853111516, 62 Tests |
| Letzte grüne Tests laut Commit-Text | `2f7eb5c09` (25.12.) | „Mac-Runde, 114 von 114 Tests“, kein Lauf dazu bei GitHub |
| Heute, Zweig `claude/fahrtenbuch-leitbild` | `e32e6d5af` (26.12., 15:38 UTC) | sieben Commits später, fünf davon ausdrücklich „ungetestet“; 115 Tests im Quelltext; kein Prüflauf |

Pfade ohne Ordner liegen unter `Apps/Wegbuch/Sources/` oder `Sources/Views/`.

**Urteil: noch nicht bestanden.** Das Buch selbst ist gut geschützt: Nichts wird überschrieben, Änderungen bleiben mit altem und neuem Wert sichtbar. Keine Hauptfunktion ging verloren, kein schwerer Mangel. Aber elf mittlere Mängel: Erkannte Fahrten können still verschwinden, Lücken und Widersprüche fehlen im Bericht, App und PDF können verschiedene Summen zeigen, die Tabelle ist in deutschem Excel falsch. Österreich und die Schweiz sind nicht abgedeckt. Der heutige Stand ist ungetestet.

## 1. Versprochene Funktionen

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Fahrt starten und beenden; laufende Fahrt übersteht App-Ende | bestanden | LogbookStore:432-441, wird erst nach dem Speichern verworfen |
| Erkannte Fahrt übersteht App-Ende, gesperrtes Gerät und kein Netz | bestanden | AutoTracker, erst gemerkt, dann gespeichert; ohne Netz Koordinaten statt Adresse. Ausnahmen M1, M2, M3 |
| Standort verweigert | bestanden | Hinweis und Weg zu den Einstellungen, von Hand geht weiter; Entzug während der Fahrt: M3 |
| Buch nur anhängen, Kette geprüft, beschädigte Datei bleibt erhalten | bestanden | Kern `SealedBook`:186-259 |
| Nachträgliche Änderungen sichtbar mit Grund, alt, neu, Zeitpunkt; Gelöschtes bleibt sichtbar | bestanden | ChangeLog, TripsView:428-458, Report:46-75. Ausnahmen M9, M10 |
| Tacho rückwärts innerhalb einer Fahrt | bestanden | wird nicht gespeichert |
| Lücken zwischen zwei Fahrten | bestanden | `Rules.gaps`, in Liste, Bericht und PDF. Lücken zu abgelesenen Ständen: M5 |
| Frist 7 Tage über die Zeitumstellung | bestanden | nachgerechnet: Fahrt 22.10., Frist 29.10. 23:59 |
| Fahrt in der Nacht der Zeitumstellung | bestanden | Dauer stimmt, Speicherung unabhängig von der Uhr |
| Fahrt über Mitternacht | bestanden mit Rest | zählt zum Starttag; Darstellung im PDF: K1, K2 |
| Auslandsfahrt | bestanden mit Rest | Zeitzone: K3; Tunnel: M4 |
| Mehrere Fahrzeuge | bestanden mit Rest | getrennt in Liste, Stand, Lücken und Bericht; Kennzeichen: M9 |
| Mehrere Fahrer | nicht vorhanden | kein Feld für Fahrer; wird nirgends versprochen |
| Pflichtangaben Deutschland je Dienstfahrt | bestanden | Datum, Stände, Ziel, Umweg, Zweck, Partner; Quelle und Stand in ANNAHMEN.md A1, A3, A4 (nachgeprüft 24.12.), nicht in der App |
| Pflichtangaben Österreich und Schweiz | nicht bestanden | M11 |
| Keine Zusage „vom Finanzamt anerkannt“ | bestanden | in allen 8 Sprachen und Store-Texten nichts gefunden; „Ob es genügt, entscheidet das Finanzamt“ in Bericht und PDF; Test `testNoForbiddenPromisesInTexts` |
| Beträge und Pauschalen | nicht vorhanden | App zeigt keine Kilometersätze, also auch keine falschen |
| PDF und Tabelle stimmen mit der App überein | nicht bestanden | M6, M7, K1, K4 |
| Aufteilen, Zusammenführen, Rückfahrt, Kilometer aus der Route | teils | Aufteilen und Rückfahrt in Ordnung; Zusammenführen: M8 |
| Tacho-Foto nur auf dem Gerät | bestanden | OdoScan, Apple Vision, nichts gespeichert |
| Siri und Kurzbefehle | bestanden im Quelltext | Shortcuts, gleiche Regeln wie der Knopf |
| Gratis: 15 Fahrten im Monat, Lesen, PDF und Tabelle immer | bestanden | RootView:194, TripEditorView:705; laufende Fahrt darf immer beendet werden; Rest K6 |
| Kauf: Preis von Apple, Abbuchungstag, Kündigung, Wiederherstellen, wartender Kauf | bestanden im Quelltext | PlusPage:15-65, 328-363; Erinnerung zwei Tage vor Ende (Kern `Reminders`:90) |
| Sicherung und Einlesen | teils | Einlesen prüft die Kette; Spur fehlt: M10 |
| Alle Daten löschen | bestanden | samt Mitteilungen |
| Was das Gerät verlässt | bestanden | Datenschutzseite nennt Start, Ziel und Route an Apple. Name und Anschrift des Verantwortlichen sind dort noch Platzhalter |
| 8 Sprachen | bestanden | `check_strings.py`: „Übersetzungen OK“ |
| C617.1 in PrivacyInfo.xcprivacy | nicht bestanden | K9 |

**Verloren beim Umbau:** keine Hauptfunktion. Der Vergleich aller Texte und Funktionen mit `d50a5509a` zeigt: Wischen, „Alle eintragen“, Rückgängig, freier Zeitraum, letzte Sicherung und Erinnerungen sind weiter da. Weg ist nur Beiwerk, etwa die Kurzfassung „So ordnet Kilovia vor“.

**Laut SOLL nie gebaut:** Vergleich mit der 1-%-Regel (dort als eigener Nutzen genannt) und Österreich. App und Beschreibung versprechen beides nicht, das Store-Stichwort DE enthält aber „1%-regel“.

## 2. Mittlere Mängel

| Nr. | Häufigkeit | Ablauf und Ursache | Lösung und Test |
|---|---|---|---|
| M1 Erkannte Fahrten verschwinden still | gelegentlich: immer, wenn „Fahrt beenden“ vergessen wurde | Läuft eine Aufzeichnung von Hand, gilt jede erkannte Fahrt als erledigt und wird verworfen, auch über Tage (AutoTracker:346). Tippt man danach „Aufzeichnung verwerfen“, ist alles weg, ohne Rückfrage (OdometerSheet:143-146) | Erkannte Fahrten behalten und offen in den Eingang legen, höchstens als „überschneidet sich“ kennzeichnen. Rückfrage vor dem Verwerfen. Test: Aufzeichnung seit gestern, zwei erkannte Fahrten, beide im Eingang |
| M2 Gefahrene Privatkilometer landen in der Dienstfahrt | gelegentlich: wenn vorher eine Fahrt nicht eingetragen wurde | „Fahrt starten“ übernimmt den letzten bekannten Stand als Startstand (RootView:206-211). Beim Beenden wird der Startstand nicht noch einmal gefragt; die Lücke entsteht nicht, die Kilometer zählen zur neuen Fahrt | Beim Beenden Startstand zeigen und änderbar machen; warnen, wenn Tacho und Route oder Standort deutlich abweichen. Test: letzter Stand 100, Start real 150, Ende 170 ergibt Lücke 50 und Fahrt 20 |
| M3 Halbe Fahrt weg, wenn der Zugang wegfällt | selten | Standort während der Fahrt entzogen, Abo endet oder Schalter aus: `stopAll()` verwirft die laufende erkannte Fahrt ohne Hinweis (AutoTracker, `stopAll`) | Bis dahin gemessene Strecke abschließen und offen speichern (`finish()` gibt es schon). Ausnahme: Schalter bewusst aus, dann fragen. Test: Entzug nach 20 km ergibt eine offene Fahrt mit 20 km |
| M4 Tunnel oder Stau teilt die Fahrt | häufig bei langen Tunneln und Stau | Nach drei Minuten ohne Bewegungspunkt endet die Fahrt, auch wenn der Sensor weiter „im Auto“ meldet (AutoTrip, `check`). Nachgerechnet bei 66,7 km: Tunnel von 4 Minuten ergibt zwei Fahrten mit 27,5 und 31,9 km, es fehlen 7,3 km. Stau von 4 Minuten ergibt ebenfalls zwei Fahrten. Tunnel von 2 Minuten ist richtig | Solange „im Auto“ gemeldet ist, länger warten (etwa 10 bis 15 Minuten) und nach dem Tunnel die Strecke zwischen den Punkten ergänzen. Test: diese drei Verläufe |
| M5 Fehlende Kilometer am Rand des Zeitraums werden nicht gemeldet | häufig: jeder erste und letzte Monat, jedes Jahresende mit abgelesenem Stand | `Rules.gaps` vergleicht nur Fahrten miteinander. Nachgerechnet: abgelesen 1.000 und 1.200, eine Fahrt 1.050 bis 1.080. Das PDF nennt Anfang 1.000 und Ende 1.200, Summe 30 km, Lücken 0; die App sagt „Keine Angaben offen“ und „lückenlos“. 170 km fehlen ohne Hinweis | Abgelesene Stände in die Lückenrechnung aufnehmen, in Liste, Bericht und PDF. Test: dieses Beispiel ergibt Lücken von 50 und 120 km |
| M6 App und PDF nennen verschiedene Kilometer; Widersprüche fehlen in der Prüfliste | gelegentlich: bei jeder eingeordneten Fahrt ohne Partner oder Zweck | App zählt nur vollständige Fahrten (Road:116), PDF auch unvollständige (Logbook, `totals`; Report:88). Nachgerechnet: App 30 km geschäftlich, PDF 50 km. Zusätzlich kennt die Prüfliste (ReportView:316-341) und „lückenlos“ (Road:273) keine Tacho-Widersprüche, obwohl das PDF sie bei der Fahrt nennt | Eine gemeinsame Summe für beide, unvollständige getrennt ausweisen. Vierter Punkt „Tachostände passen nicht“. Tests: gleiche Zahlen in App und PDF; zwei überlappende Stände melden einen Punkt |
| M7 Tabelle in deutschem Excel falsch | jeder Export mit Kommazahlen | Kilometer stehen mit Punkt da (Report:187, `%.1f`), Trennzeichen ist aber das Semikolon. Deutsches Excel liest „23.4“ als 23. April. Kopfzeile und Fahrtart sind englisch, Fahrzeug, Lücken und Vermerk „nach Frist“ fehlen | Dezimalzeichen nach der Sprache, übersetzte Kopfzeile und Fahrtart, Spalte Fahrzeug, Lückenzeilen. Test: deutsche Ausgabe enthält „23,4“ und „Geschäftlich“ |
| M8 Zusammenführen verliert Kilometer und Zweck | gelegentlich | Zwei Fahrten mit Route 20 und 15 km ergeben 20 statt 35 km (Logbook, `merge`, zählt nur Standort-Kilometer). Dienstfahrt 20 km und Privatfahrt 17 km mit Lücke 13 km ergeben 50 km geschäftlich; die Rückfrage sagt das nicht. ANNAHMEN A6 verspricht „nie geglättet“ | Routen-Kilometer addieren; bei verschiedener Fahrtart oder Lücke nicht anbieten oder klar nennen. Tests: beide Beispiele |
| M9 Kennzeichen ohne Protokoll | selten, aber wichtig fürs Finanzamt | Änderung von Name oder Kennzeichen wirkt rückwirkend auf alle alten Berichte, ohne Spur (Fahrzeuge liegen in den Einstellungen, nicht im Buch). Fehlt das Kennzeichen, warnt der Bericht nicht | Fahrzeugdaten als Zeile ins Buch, Änderung im Protokoll; fehlendes Kennzeichen als Punkt vor dem PDF. Test: Kennzeichen geändert, PDF zeigt alt und neu |
| M10 Einlesen einer Sicherung ohne Spur | selten | Eine ältere Sicherung ersetzt das Buch samt späterer Änderungen. Danach meldet das PDF „keine nachträgliche Veränderung“. Eine laufende Aufzeichnung wird dabei still verworfen | Zeile „Sicherung vom … eingelesen“ anhängen; bei laufender Aufzeichnung erst beenden lassen. Test: nach dem Einlesen steht die Zeile im Protokoll |
| M11 Österreich und Schweiz fehlen | betrifft alle Nutzer dort | Keine Wahl des Landes; Frist und Texte gelten nur für Deutschland. In ANNAHMEN.md steht für Österreich nur das Kilometergeld (A11), für die Schweiz nichts. In der App stehen weder Quelle noch Stand der Regeln | Entweder nur in Deutschland anbieten und das im Store sagen, oder je Land Pflichtangaben mit Quelle und Stand, danach vom Steuerberater prüfen lassen. Test: je Land eine Fahrt mit allen Angaben |

Zu M11, kurze Netzsuche am 27.12., nur Zweitquellen, nicht an der amtlichen Seite geprüft: Österreich verlangt laut selbststaendig-machen.at und everbill.com Datum, Start und Ziel, Zweck, Kilometerstände und Kilometer, Privatfahrten getrennt; Kilometergeld 0,50 €. Die Felder der App passen dazu weitgehend. Schweiz: Pauschale 0,9 % des Kaufpreises im Monat oder tatsächliche Abrechnung mit Fahrtenbuch (Steuerverwaltung Bern); eine sichere Liste der Pflichtangaben wurde nicht gefunden.

## 3. Kleine Mängel

| Nr. | Was | Lösung und Test |
|---|---|---|
| K1 | Fahrt über Mitternacht steht im PDF nur mit Startdatum („23:30–00:20“), auch bei mehreren Tagen (Report:99) | Enddatum zeigen, wenn es abweicht. Test: Fahrt 31.12. auf 1.1. |
| K2 | Silvesterfahrt: Das PDF nennt als Endstand den Stand vor der letzten Fahrt, zählt aber ihre Kilometer mit (nachgerechnet: 2.000 bis 2.000, Summe 50 km) | Endstand der Fahrt nehmen, die im Zeitraum beginnt. Test: dieses Beispiel |
| K3 | Zeitzone wird nicht gespeichert; nach einer Reise zeigt die App alte Fahrten in der neuen Ortszeit, das PDF nennt keine Zone | Zeitzone je Fahrt speichern. Test: Fahrt in Berlin, Anzeige in New York |
| K4 | Route mit Nachkommastelle wird als Tachostand gespeichert: 84.333 bis 84.356, daneben 23,4 km (Logbook, `applyingRoute`). Der Stand ist auch nicht als geschätzt erkennbar (A12, Steuerberater offen). Gleiches beim Aufteilen | Stand runden, Vermerk „aus Route“. Test: Differenz gleich Kilometer |
| K5 | Nach Neustart mit leerem Akku kann die App vor dem ersten Entsperren die Einstellungen nicht lesen und die Erkennung bis zum nächsten Öffnen abstellen (vermutet, nur auf dem iPhone prüfbar) | Einstellungen nach dem Entsperren neu lesen |
| K6 | Aufteilen legt eine Fahrt über die Gratis-Grenze hinaus an | Entscheiden, ob gewollt; dann Test dazu |
| K7 | Fahrzeugwechsel beim Einordnen behält den Startstand des alten Fahrzeugs; überlappende Fahrten von Hand ohne Hinweis; Koordinaten gelten als vollständiges Ziel | Stand neu vorschlagen, Hinweis zeigen, Ziel als „bitte ergänzen“ |
| K8 | Store-Satz „als PDF und CSV, mit Änderungsprotokoll und Prüfsumme“ stimmt nur für das PDF; Stichwort „1%-regel“ ohne Funktion dazu | Satz trennen, Stichwort streichen |
| K9 | C617.1 (Zeitstempel von Dateien) fehlt in der PrivacyInfo; der Kern liest solche Zeitstempel in `ResultCache`:40-65 | Eintragen, **vor dem Hochladen** Pflicht |

## 4. Tests

- 115 Tests, gegenüber den 62 im letzten Prüflauf keiner entfernt. Gegenüber `72a10d275` fehlt nur `testCounterDigits` (alte Zifferndarstellung).
- Seit `2f7eb5c09` wurden nur Zahlen zu Höhe und Breite des Bandes an die neue Gestaltung angepasst. Keine Rechenregel wurde abgeschwächt.
- Es fehlen Tests zu M1 bis M10. Die nachgerechneten Beispiele lassen sich direkt übernehmen.

## 5. Wartet auf Fotos, Mac oder iPhone

- Bau und Tests des heutigen Standes `e32e6d5af`.
- Echte Fahrt mit Tunnel, Stau, kurzem Halt und leerem Akku; Erkennung bei geschlossener App.
- Mitteilung „Fahrt erkannt“ mit Knöpfen, Siri, Tacho-Foto an echten Tachos.
- Kauf, Gratis-Test, Erinnerung und Wiederherstellen in der Testumgebung von Apple.
- PDF und Tabelle ansehen, Tabelle in Excel und Numbers öffnen.
- Fotos aller Seiten: nicht Teil dieser Prüfung.
