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

# 28.12., Funktion nach Lauf 1

Frischer Prüfer, nichts gebaut. Geprüft: `5767547bc` gegen `e32e6d5af`; der App-Code gleicht dem auf dem Mac getesteten `721bbc35a` (Unterschied nur Prüflauf-Dateien). Nur Funktion, keine Design-Noten.

- **Tests:** 145, dazugekommen 30, keiner entfernt. Laut Hauptstrang auf dem Mac ohne Fehler. Bei GitHub wartet Lauf 52180954237 noch auf den Bau, der Fotolauf 52189942372 ebenso (kein Mangel).
- **Selbst unter Linux:** 129 der 145 Tests und neun eigene Rechenbeispiele, in Berliner Zeit; dieselben Tests auch in New Yorker und indischer Zeit. Rot nur `testPdfContainsData`, weil der Linux-Ersatz kein PDF erzeugt. In neuseeländischer Zeit fällt zusätzlich der alte Test `testDueLineNamesOnlyTripsOfTheNextDeadline`; er rechnet fest mit Berliner Tagen, kein App-Fehler.
- **Gegenprobe:** Neun Änderungen einzeln zurückgenommen (M1, M2, M4, M5, M6, M7, M9, K1, K2). Jedes Mal schlug ein Test an oder brach ab.

**Urteil: noch nicht bestanden, knapp.** Ein mittlerer Mangel (N1), fünf kleine. M1 bis M5 und M7 bis M11 sind behoben. M6 ist behoben, was gleiche Zahlen in App und PDF angeht; die gemeinsame Summe ist aber bei Fahrten ohne Tachostand falsch.

## 1. Die gemeldeten Mängel

| Punkt | Ergebnis | Beleg |
|---|---|---|
| M1 Erkannte Fahrten bei vergessener Aufzeichnung | bestanden | LogbookStore `addDetected`; Vermerk „überschneidet sich“ in Liste, Prüfliste, PDF und Tabelle; kein Doppel nach Absturz |
| M2 Startstand beim Beenden, Rückfrage vor Verwerfen | bestanden | OdometerSheet `stopPage`, `testStartReadingCanBeCorrectedWhenEnding` |
| M3 Zugang fällt unterwegs weg | bestanden | AutoTracker `stopAll`; erst gemerkt, dann Zwischenstand gelöscht |
| M4 Tunnel und Stau | bestanden | nachgerechnet, 100 km/h: Stau 10 Minuten eine Fahrt, Stau 16 Minuten oder Sensor „steht“ zwei Fahrten, immer 33,3 von 33,3 km |
| M5 Lücken am Rand | bestanden | `Rules.gaps` mit Ständen; Beispiel 50 und 120 km |
| M6 App und PDF gleich | teils | gleiche Quelle `ReportFacts`, Widersprüche in der Prüfliste; Summe: N1 |
| M7 Tabelle für deutsches Excel | bestanden | Komma, Semikolon, Datum, Fahrtart und Lücken; Datei selbst nicht in Excel geöffnet |
| M8 Zusammenführen | bestanden mit Rest | verschiedene Fahrtart oder Lücke im Tacho gesperrt, Ergebnis wird vorher genannt; Rest k2 |
| M9 Kennzeichen im Protokoll | bestanden | auch nach Sicherung und Wiederherstellen stimmig (– → A, dann A → C, dazwischen die Zeile zum Einlesen) |
| M10 Einlesen mit Spur | bestanden | Zeile mit Prüfsumme des ersetzten Buchs; zweimal nacheinander eingelesen: zwei Zeilen, Kette in Ordnung |
| M11 Österreich, Schweiz | bestanden | RulesView und Bericht: „keine geprüfte Liste“, in 8 Sprachen |
| K1 Enddatum, K2 Silvester, K3 Zeitzone | bestanden | auch über Zeitumstellung in Berlin und New York und in vier Anzeigezonen nachgerechnet |
| K4 gerechnete Stände | bestanden mit Rest | gerundet und vermerkt; Rest k3 |
| K5 erstes Entsperren | bestanden im Quelltext | AutoTracker `readSettings`, `catchUp`; nur am iPhone prüfbar |
| K6 Aufteilen über Gratis-Grenze, K7, K8, K9 | bestanden | je Test; Stichwort „1%-regel“ weg; C617.1 in PrivacyInfo.xcprivacy |
| Alte Bücher | bestanden | `testOldBookAndDetectorStateStayReadable`: alte Zeilen unverändert, alter Zwischenstand lesbar |
| Kein Versprechen zum Finanzamt | bestanden | keine Zusage in den 8 Sprachen oder in STORE.md |
| 8 Sprachen, Datenblatt | bestanden | `check_strings.py`: „Übersetzungen OK“; Zeitzone und Vermerke stehen in APP.md, neu verlässt nichts das Gerät |

## 2. Mittlerer Mangel

**N1: Fahrten ohne Tachostand zählen doppelt, ohne Hinweis.**

- **Häufigkeit:** Alltag bei eingeschalteter Fahrterkennung. Jede erkannte Fahrt kommt ohne Tachostände ins Buch; über die Mitteilung als „Privat“ eingeordnet bleibt sie so. Es reicht, dass danach ein Stand abgelesen wird (daran erinnert die App jeden Monat) oder eine Fahrt mit Tachostand folgt.
- **Ablauf, nachgerechnet:** abgelesen 1.000 am 1.12., zwei erkannte Fahrten mit 12 und 20 km, abgelesen 1.032 am 31.12. Der Bericht nennt „Noch nicht eingeordnet 12 km“, „Pflichtangaben fehlen 20 km“, „Lücken 32 km“ und „Gefahren insgesamt 64 km“. Der Tacho sagt 32 km. Zweites Beispiel, ohne Ablesen: Fahrt 1.000 bis 1.020, dieselben zwei Fahrten, Fahrt 1.052 bis 1.060: 92 statt 60 km.
- **Wo:** App („von 64 km gefahren“), PDF und Tabelle, deren Kilometerspalte ebenfalls 64 ergibt. In der Tabelle steht an der Lücke „Für diese Kilometer gibt es keine Fahrt im Buch“, obwohl beide Fahrten eine Zeile darüber stehen.
- **Folge:** falsche Gesamtzahl im Bericht fürs Finanzamt. Die Prüfliste schickt mit „Lücke schließen“ außerdem dazu, dieselben Kilometer noch einmal einzutragen.
- **Ursache:** `RoadSum` (Road.swift) addiert offene Fahrten und Lücken; `Rules.gaps` (Logbook.swift) übergeht Fahrten ohne beide Stände. Die Summe in der App gab es schon vorher; mit den abgelesenen Ständen (M5) tritt der Fehler jetzt öfter auf und steht neu in PDF und Tabelle.
- **Lösung:** Fahrten ohne Tachostand, die zeitlich zwischen den beiden Ständen einer Lücke liegen, von den fehlenden Kilometern abziehen (nie unter null) und an der Lücke nennen: „davon 32 km in Fahrten ohne Tachostand“. Bleibt nichts Nennenswertes übrig, keine Lücke zählen, nur „Tachostände ergänzen“. In App, PDF und Tabelle über `ReportFacts`.
- **Test:** beide Beispiele; „Gefahren insgesamt“ gleich Endstand minus Anfangsstand (32 und 60), die Kilometerspalte der Tabelle ergibt dasselbe. Dazu: echte Lücke von 50 km mit einer erkannten Fahrt von 12 km ergibt 38 fehlende km.

## 3. Kleine Mängel

| Nr. | Was | Lösung und Test |
|---|---|---|
| k1 | Beginnt der Zeitraum mit einer Lücke, passt der Kopf nicht zur Summe: letzte Fahrt im November endet bei 1.000, erste im Dezember läuft von 1.050 bis 1.080. Bericht: Anfang 1.050, Ende 1.080, gefahren 80 km | Als Anfangsstand den Stand vor der Lücke nehmen (`Rules.odoRange`). Test: Ende minus Anfang gleich gefahren |
| k2 | Zusammenführen nach langer Funkstille verliert den Hinweis „dazwischen liegen etwa 33 km“ (`Rules.merge` übernimmt `unseenKm` der zweiten Fahrt nicht). Das Ergebnis mit 32 km wird gezeigt, die fehlende Strecke nicht | Hinweis übernehmen und in der Rückfrage nennen. Test: zweite Fahrt mit 33 km Hinweis |
| k3 | Ein übernommener Tachostand bleibt „gerechnet, nicht abgelesen“, auch wenn man nachsieht und genau dieser Wert stimmt; bestätigen geht nicht. Umgekehrt trägt die nächste Fahrt mit demselben Startstand keinen Vermerk | Knopf „So abgelesen“, Vermerk auf den Folgestand übertragen. Test: beide Fälle |
| k4 | „Tacho weicht von der gemessenen Strecke ab“ steht in PDF und Tabelle, zählt aber nicht in der Prüfliste. Die App kann „Keine Angaben offen“ zeigen | Als Punkt aufnehmen (`TaxCheck`). Test: Tacho 70 km, gemessen 20 km |
| k5 | Meldet der Sensor in voller Fahrt einige Minuten „nicht im Auto“, fehlen Kilometer: nachgerechnet 38,3 von 44,4 km. Der Hinweis an der nächsten Fahrt nennt die 6,1 km, also nicht still | Bei Tempo über 30 km/h weiterzählen. Test: 6,5 Minuten falsche Meldung bei 100 km/h |

## 4. Geänderte alte Tests

Vier Stellen, keine abgeschwächt. Tabelle: neuer Aufbau, gleiche Aussage. Route: 1.018 statt 1.017,5 ist richtig, ein Tacho zeigt ganze Kilometer. Sicherung: jetzt strenger, altes Buch Zeile für Zeile plus genau eine Zeile. Es fehlt ein Test mit Fahrten ohne Tachostand zwischen zwei Ständen; `testReportFactsAddUpToTheOdometer` prüft nur Fahrten mit Ständen.

**Verlorene Funktionen:** keine. Zusammenführen bei verschiedener Fahrtart oder Lücke ist bewusst gesperrt.

## 5. Wartet auf Fotos, Mac oder iPhone

- GitHub-Lauf und Fotos: Beenden-Seite mit Startstand, Prüfliste, Pflichtangaben, Zusammenführen.
- Echte Fahrt mit Tunnel und Stau, Neustart mit gesperrtem iPhone, Standort während der Fahrt entziehen.
- PDF ansehen, Tabelle in Excel und Numbers öffnen.
- Kauf, Gratis-Test und Wiederherstellen.

# 28.12., Funktion nach Lauf 2

**Stand:** `claude/fahrtenbuch-leitbild` 7a202e3fd gegen 5767547bc. Nur die Änderungen geprüft, am Quelltext und mit Swift für Linux nachgerechnet.
**GitHub-Lauf 52191883351:** Übersetzungen und Proxy grün, „App bauen (Wegbuch)“ hatte beim Schreiben noch kein Ergebnis. Die geänderten Ansichten sind also noch nicht übersetzt.

**Urteil: noch nicht bestanden, knapp.** N1 ist in App, PDF und Tabelle behoben. Der neue Knopf „Stände ergänzen“ führt aber in die falsche Fahrt (N2, mittel, kleine Änderung).

## 1. Die gemeldeten Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Jeder Kilometer genau einmal | bestanden | eigene Zufallsbücher, siehe unten; beide Beispiele aus Lauf 1 ergeben 32 und 60 km |
| N1 Abweichung sichtbar | bestanden | Vorzeichen in PDF und Tabelle, Hinweis in „Fahrten“, Punkt in der Prüfliste; nichts gekappt |
| k1 Anfangsstand bei Lücke am Rand | bestanden | Kopf passt in allen Büchern mit einer Zeitzone zur Summe; Rest k6 |
| k2 Hinweis beim Zusammenführen | bestanden | `Rules.merge` (`skippedKm`), Rückfrage in TripEditorView, PDF und Tabelle |
| k3 Gerechneten Stand bestätigen | bestanden mit Rest | `confirmStand`, Korrekturzeile, Vermerk auf den Folgestand; Rest k7. Knopf selbst nur im Quelltext gelesen |
| k4 Abweichung in der Prüfliste | bestanden | `TaxCheck.deviations` |
| k5 Falsche Sensormeldung bei Tempo | bestanden | `testWrongSensorReportAtHighSpeedLosesNothing`. Nebenwirkung (Bahn binnen drei Minuten nach dem Parken) ist selten |
| Alte Tests | richtig angepasst | `testOdoRange…`: 100 statt 105 ist richtig, sonst fehlen 5 km im Kopf. `testGermanTable…`: 23,4 km Fahrt passten nie in 10 km Lücke; die neue Erwartung 16,6 stimmt und ist strenger |
| Alle Tests unter Linux | 140 von 141 | Berlin, New York und Indien; rot nur `testPdfContainsData`, weil der Ersatz kein PDF erzeugt |
| 8 Sprachen, C617.1 | bestanden | `check_strings.py`: „Übersetzungen OK“; Datei unverändert |

**Nachgerechnet:** zufällige Bücher vom 20.11. bis 20.1. mit zwei Fahrzeugen, Fahrten mit beiden, einem oder keinem Stand, fehlenden Fahrten,
gelöschten, umgebuchten und zusammengeführten Fahrten. Der Sollwert ist getrennt gerechnet (letzter minus erster Stand, dazu Fahrten außerhalb der Stände).
1.800 Monatsberichte in Berliner Zeit: Summe der App, Kopf und Zeilen des PDF und Kilometerspalte der Tabelle immer gleich, Monate und Jahre zusammen
immer gleich dem Sollwert. Mit dem iPhone in New York ebenso. Im Lauf mit indischer Zeit wichen zwei Bücher vom Sollwert ab (1,0 und 114,5 km). Diese
Bücher ließen sich nicht wiederholen; die Größen passen zu den beiden Fällen in k8, die einzeln nachgestellt sind.

## 2. Mittlerer Mangel

**N2: „Stände ergänzen“ öffnet die neueste statt der ältesten Fahrt und schlägt dort einen falschen Tachostand vor.**

- **Häufigkeit:** Alltag mit Fahrterkennung. Es reichen zwei erkannte Fahrten ohne Stand und eine Lücke dazwischen, etwa beim monatlichen Ablesen.
- **Ablauf, nachgerechnet:** abgelesen 1.000 am 1.12., zehn erkannte Fahrten zu je 20 km, abgelesen 1.230 am 31.12. Lücke 30 km, richtig. „Stände
  ergänzen“ öffnet die Fahrt vom 11.12. und schlägt 1.000 bis 1.020 vor; richtig wäre ein Beginn um 1.180. Nach „Übernehmen“ zeigt das Buch 210 km Lücke
  („keine Fahrt im Buch“) und einen Unterschied von −180 km. Der Knopf heißt jetzt „Lücke schließen“ und lädt dazu ein, die 180 km noch einmal einzutragen.
- **Folge:** falscher Tachostand im Buch fürs Finanzamt. Der Beginn 1.000 trägt nicht einmal den Vermerk „gerechnet“. Die Gesamtsumme bleibt richtig, die Abweichung wird angezeigt.
- **Ursache:** `Sheet.closing` (RootView.swift) nimmt die erste passende Fahrt aus `store.trips`; dort steht die neueste vorn. `Rules.odoBefore` übergeht Fahrten ohne Stand.
- **Lösung:** die älteste Fahrt nehmen (`gap.tripIDs.first`, die Liste ist schon nach Zeit geordnet). Gegenprobe über drei Schritte: Vorschläge 1.000, 1.020, 1.040, die Lücke bleibt 30 km.
  Zusätzlich sinnvoll: Liegen vor einer Fahrt andere ohne Stand, deren Kilometer im Vorschlag mitrechnen und den Beginn als gerechnet vermerken.
- **Test:** dieses Beispiel; der Knopf öffnet die Fahrt vom 2.12., nach dem Übernehmen bleibt die Lücke 30 km und es gibt keinen Unterschied zum Tacho.

## 3. Kleine Mängel

| Nr. | Was | Lösung und Test |
|---|---|---|
| k6 | Steht das iPhone in einer anderen Zeitzone als die Fahrten, können Anfangs- und Endstand im Kopf nicht zur Summe passen: `Rules.odoRange` vergleicht die Ortszeit der Fahrt mit der echten Uhrzeit des Ablesens. Die Summe selbst stimmt. Nur bei Reisen | Reihenfolge nach echter Zeit, nur die Zuordnung zum Monat nach Ortszeit. Test: Bericht in New York über Berliner Fahrten |
| k7 | Liest jemand genau den gerechneten Stand ab und trägt ihn als Tachostand ein, bleibt „gerechnet, nicht abgelesen“ in Kopf und Vermerk stehen | Abgelesene Stände aus `estimatedStands` nehmen. Test: gerechnet 1.018, abgelesen 1.018 |
| k8 | Zusammenführen: Liegt ein Ablesen in der Pause, entsteht eine Lücke, obwohl beide Fahrten im Buch stehen (nachgerechnet 80 statt 60 km, bis zum nächsten Ablesen). Ein gerechneter Endstand kann bis 1 km über dem später abgelesenen liegen, dann zählt der höhere | Zusammenführen sperren, wenn dazwischen abgelesen wurde, wie schon bei einer Lücke im Tacho. Test: Ablesen zwischen zwei erkannten Fahrten |
| k9 | „Davon ohne anschließenden Tachostand“ steht auch bei Fahrten vor dem allerersten Stand; dort folgt aber einer | Wortlaut „ohne Tachostand davor oder danach“ |

**Verlorene Funktionen:** keine. „Lücke schließen“ gibt es bewusst nicht mehr, solange Fahrten ohne Stand in der Lücke liegen.

## 4. Noch offen

- Ergebnis von Lauf 52191883351, vor allem die Übersetzung der Ansichten.
- Am Bild: Lücke mit Fahrten ohne Stand, Unterschied zum Tacho, Knopf zum Bestätigen. Kein Fotomotiv zeigt sie bisher.
- PDF ansehen, Tabelle in Excel und Numbers öffnen, k5 auf echter Fahrt.

# 28.12., Funktion nach Lauf 3

**Stand:** `claude/fahrtenbuch-leitbild` 6768e5ca24e041f09e5e02572a34a5cad8e7bf8c gegen 7a202e3fd. Geprüft: N2, k6 bis k9 und neue Fehler darin, am Quelltext und mit Swift für Linux.
**GitHub-Lauf 52202142180:** Übersetzungen und Proxy grün, „App bauen (Wegbuch)“ beim Schreiben noch ohne Ergebnis. Die Ansichten aus Lauf 2 und 3 sind also weiter nicht übersetzt.

**Urteil: noch nicht bestanden, knapp.** N2 und k6 bis k9 sind behoben. Beim Prüfen der Toleranzen kam ein mittlerer Mangel heraus (N3), der schon vor Lauf 3 bestand und in Lauf 2 übersehen wurde.

## 1. Die gemeldeten Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N2 Reihenfolge und Vorschlag | bestanden | älteste Fahrt zuerst, Vorschläge schließen an, gerechneter Beginn trägt den Vermerk |
| N2 über viele Schritte | bestanden | 180 eigene Bücher, 2.534 Schritte, zwei Fahrzeuge, Löschen zwischendurch, Standort misst 0, 1 oder 2 Prozent zu wenig: „Stände ergänzen“ vergrößert die fehlenden Kilometer in keinem Schritt um mehr als 1 km (Runden), Summe immer Tacho; bestand vorher keine Lücke, gilt N3, am Ende nie mehr als 3 km über dem, was wirklich fehlt |
| N2 mit Umbuchen | bestanden mit Rest | 60 weitere Bücher: Rest k10 |
| k6 Eine Uhr | bestanden | je 108 Monatsberichte mit dem iPhone in Berlin, New York und Indien, Fahrten in Berlin, New York oder Indien: Kopf, App, PDF und Tabelle gleich, Monate und Jahre gleich dem Sollwert. Der Satz im PDF stimmt mit der Rechnung überein, 8 Sprachen |
| k7, k8, k9 | bestanden | `calculatedStands`, `canMerge`, neuer Wortlaut; je Test |
| Alte Tests | unverändert in der Aussage | nur der neue Pflichtwert `readings` |
| Alle Tests unter Linux | 151 von 152 | Berlin, New York, Indien; rot nur `testPdfContainsData` (Ersatz ohne PDF). „Übersetzungen OK“ |

## 2. Mittlerer Mangel

**N3: Sind alle Stände ergänzt, wird aus der Messungenauigkeit eine Lücke, die es nicht gibt.**

- **Häufigkeit:** Alltag mit Fahrterkennung und monatlichem Ablesen. Der Standort misst fast nie auf 1 km genau wie der Tacho.
- **Ablauf, nachgerechnet:** 30 erkannte Fahrten zu 20 km, Tacho zeigt 611 km. Vorher: keine Lücke, „Unterschied zum Tacho +11 km“. Alle Stände wie verlangt
  ergänzt: „11 km fehlen“, „Für diese Kilometer gibt es keine Fahrt im Buch“, Knopf „Lücke schließen“. Ein Jahr mit 15.600 km, zwölfmal abgelesen, 1,9 Prozent
  zu wenig gemessen: vorher 0 Lücken und 296 km Unterschied, nachher 12 Lücken mit zusammen 300 km.
- **Folge:** falsche Aussage im Bericht, und die App lädt dazu ein, eine Fahrt einzutragen, die es nie gab. Die Gesamtsumme stimmt.
- **Ursache:** Die 2 Prozent in `StandSpan.tolerance` gelten nur für Fahrten ohne Stand (`inTrips`). Haben alle einen gerechneten Stand, bleibt 1 bis 1,5 km, und der Rest des ganzen Monats liegt am Ende.
- **Lösung:** Schließt eine Lücke an eine Kette gerechneter Stände an, die 2 Prozent auf die Kilometer dieser Kette seit dem letzten abgelesenen Stand rechnen. Der Rest bleibt offen als „Unterschied zum Tacho“ stehen.
- **Test:** 30 mal 20 km bei 611 km: vor und nach dem Ergänzen keine Lücke, Unterschied +11. Bei 640 km vorher und nachher 40 km Lücke.

## 3. Die neuen Regeln des Bauers

| Regel | Ergebnis |
|---|---|
| 0,5 km je gerechnetem Stand | Verdeckt nichts im Bericht: Jeder Rest ab 0,05 km steht als Zeile „Unterschied zum Tacho“ in PDF und Tabelle, die Summe im Kopf. Aber k11 |
| Abgelesener Stand vor einem bis 1 km höheren gerechneten | in Ordnung. Der Tacho gilt, der Unterschied steht als eigene Zeile da |
| Vorschlag zählt Fahrten ohne Stand mit | in Ordnung, der Beginn trägt „gerechnet“ |
| Vorschlag endet spätestens am nächsten bekannten Stand | verdeckt einen Unterschied, siehe k12 |

**Summieren sich die Toleranzen?** Ja, im Jahr spürbar, aber sichtbar. Bei täglichem Ablesen und gerechneten Endständen: 0,9 km am Tag nicht erfasst ergibt 324 km Unterschied im Jahr, 1,4 km ergibt 504 km, beide Male ohne Punkt in der Prüfliste. Ab 1,9 km am Tag meldet sie jede Lücke. Das ist ein gebauter Grenzfall; realistisch sind die rund 2 Prozent aus N3.

## 4. Kleine Mängel

| Nr. | Was | Lösung und Test |
|---|---|---|
| k10 | Umbuchen einer schon ergänzten Fahrt. (a) In ein Fahrzeug mit ergänzten Fahrten: 60 statt 40 km Lücke und „20 km doppelt erfasst: Fahrten überschneiden sich“, obwohl sie es zeitlich nicht tun. (b) Wurde im alten Fahrzeug vorher eine frühere Fahrt gelöscht, behält die Fahrt die Stände des alten Fahrzeugs: 84.980 km Lücke. Beides sofort sichtbar und selten, Verhalten nicht neu | `Rules.movedVehicle`: gerechnete Stände beim Umbuchen immer verwerfen und neu vorschlagen, nicht nur bei gleichem Startstand. Test: beide Fälle |
| k11 | Die Prüfliste sagt „keine Angaben offen“, auch wenn sich viele kleine Unterschiede zu mehreren hundert Kilometern summieren | Einen Punkt zeigen, wenn die Summe im Zeitraum über 2 Prozent der Kilometer liegt. Test: 0,9 km am Tag über ein Jahr |
| k12 | Gemessen 100 km, Tacho lässt 90 zu: vorher „Unterschied −10 km“ und Punkt in der Prüfliste, nach „Übernehmen“ (1.000 bis 1.090) ist der Hinweis überall weg, auch „gerechnet“ fehlt. `kmDeviation` meldet erst ab 5 km und 20 Prozent. Mögliche Ursache wäre eine Fahrt mit einem anderen Auto. Die Kilometer selbst folgen dem Tacho | Wird der Vorschlag um mehr als die Messungenauigkeit gekürzt, an der Fahrt vermerken: „gemessen 100 km, Tacho 90 km“, in App, PDF und Tabelle. Test: dieses Beispiel |

**Verlorene Funktionen:** keine.

## 5. Noch offen

- Ergebnis von Lauf 52202142180 mit der Übersetzung der Ansichten, Fotos der Motive 29 bis 32.
- PDF ansehen, Tabelle in Excel und Numbers öffnen, Fahrterkennung auf echter Fahrt.

# 28.12., Funktion nach Lauf 4

**Stand:** 26740986432685d8678446c8d43590e1f2c77862 gegen 6768e5ca2. Geprüft: N3, k10 bis k12, Änderungsprotokoll, alte Daten und neue Fehler, am Quelltext und mit Swift für Linux.
**GitHub-Lauf 52208532113:** Übersetzungen und Proxy grün, „App bauen (Wegbuch)“ beim Schreiben noch ohne Ergebnis. Die Ansichten aus Lauf 2 bis 4 sind also weiter nicht auf einem Mac übersetzt.

**Urteil: noch nicht bestanden, knapp.** N3 ist bis 2 Prozent Messfehler behoben, k12 auch, k10 und k11 bis auf kleine Reste. Neu ist ein mittlerer Mangel (N4): Die App nennt einen Monat „lückenlos“, obwohl ihr eigenes PDF einen Unterschied zum Tacho nennt. Er entstand durch die Lösung, die diese Nachprüfung selbst empfohlen hatte. Die Änderung ist klein.

## 1. N3 mit eigenen Jahresbüchern

96 Bücher zu 360 Tagen, Startzahl zufällig (3 bis 180.000), abgelesen alle 3, 7, 28 oder 90 Tage, Standort misst 0 bis 3 Prozent zu wenig, zu viel oder wechselnd, fehlende Fahrten 5 bis 300 km. Gezählt je Abschnitt zwischen zwei abgelesenen Ständen, nachdem alle Stände ergänzt sind.

| Abschnitte | Messfehler 0 bis 2 Prozent | Messfehler 3 Prozent |
|---|---|---|
| Keine Fahrt fehlt | **0 falsche Lücken** in 1.967 | 108 falsche Lücken in 659, zusammen 2.226 km; fast alle, wenn der Standort durchgehend zu wenig misst (102 von 213) |
| Es fehlt mehr als das Doppelte der Grenze | **1.283 von 1.283** als Lücke gezeigt | 419 von 426 |
| Es fehlt das Ein- bis Zweifache der Grenze | 61 von 89 | 18 von 31 |
| Es fehlt weniger als die Grenze | 10 von 63 | 9 von 18 |

- Grenze = 1 km und 2 Prozent der Kilometer seit dem letzten Ablesen: rund 21 km bei 1.000 km, rund 100 km bei 5.000 km. Wer nur im Quartal abliest, kann eine fehlende Fahrt von 100 km und mehr nicht als Lücke sehen.
- Was nicht als Lücke gilt, steht fast immer als „Unterschied zum Tacho“ in PDF und Tabelle. Nur wenn der Standort zu viel misst, heben sich beide auf (7 Abschnitte unter 1 km). Das kann keine App unterscheiden.
- Die Summe stimmte mit dem Tacho überein. Ausnahme: 11 von 288 Berichten, wenn die Stände vor dem Ablesen gerechnet wurden und der Standort zu viel misst; dann meldet die Prüfliste „Tachostände passen nicht“. Das war vor Lauf 4 ebenso.

## 2. Die anderen Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| k10 Umbuchen und Löschen | bestanden mit Rest k13 | 120 eigene Bücher, 1.520 Schritte: Lücken wachsen nicht mehr, jede geänderte Fahrt hat ihre Protokollzeile, Kette gültig. Rückgängig durch Löschen stellt die alten Stände wieder her |
| k11 Summe der Unterschiede | bestanden mit Rest N4, k14 | 0,9 km am Tag: 324 km im Jahr, jetzt ein Punkt in der Prüfliste |
| k12 gemessen 100, Tacho 90 | bestanden | Hinweis bleibt nach „Übernehmen“, mit beiden Zahlen |
| Zusammenlegen, alte Daten | bestanden | Stände schließen an; Fahrten ohne das neue Feld bleiben lesbar |
| Alte Tests | nicht aufgeweicht | nur der neue Pflichtwert `trips`; der Zufallstest füllt Lücken jetzt über `closingGap` |
| Alle Tests unter Linux | 160 von 161 | Berlin, New York, Indien; rot nur `testPdfContainsData` (Ersatz ohne PDF). „Übersetzungen OK“ |
| Ansichten seit Lauf 2 | kein Fehler gefunden | gelesen und auf Schreibfehler geprüft (`-parse`); Typen prüft erst der Mac |

## 3. Mittlerer Mangel

**N4: „lückenlos im Dezember“, obwohl Kilometer fehlen.**

- **Häufigkeit:** Alltag. Kurze vergessene Fahrten sind die häufigsten, und wer monatlich abliest, liegt damit unter der Grenze.
- **Ablauf, nachgerechnet:** 30 Fahrten zu 33 km, eine Fahrt von 20 km fehlt, Tacho zeigt 1.010 km. Alle Stände ergänzt. Eingang: „lückenlos im Dezember“. Bericht: „Keine Angaben offen“, darüber nur „im Buch, von 1.010 km gefahren“. PDF und Tabelle: „Unterschied zum Tacho +20 km“. Lauf 3 zeigte hier noch eine Lücke.
- **Auch mit Prüfpunkt:** Alle 6 Tage abgelesen, je 5 km fehlen: Die Prüfliste nennt +25 km, der Eingang sagt trotzdem „lückenlos“.
- **Folge:** falsche Aussage zu genau der Eigenschaft, auf die das Finanzamt achtet. Den Unterschied sieht der Nutzer erst im PDF.
- **Lösung:** „lückenlos“ nur, wenn im Monat kein Unterschied ab 1 km steht (`Rules.bookMonth`). Im Bericht unter der Summe eine ruhige Zeile „Unterschied zum Tacho +20 km“, ohne sie als offene Aufgabe zu zählen.
- **Test:** 30 mal 33 km bei 1.010 km: nicht lückenlos, Zeile +20 km. Bei 990 km lückenlos, keine Zeile.

## 4. Kleine Mängel

| Nr. | Was | Lösung und Test |
|---|---|---|
| k13 | Ein bestätigter Stand kann sich ändern. Fahrt A 1.000 bis 1.020, B 1.020 bis 1.050, Stand 1.020 mit „am Tacho nachgesehen“ bestätigt; eine Fahrt von 12 km dazwischen umgebucht: B beginnt danach bei 1.032 „gerechnet“. ANNAHMEN A12 sagt „abgelesene ändern sich nie“. Selten, steht im Protokoll | In `movable` die Regel `follows` nicht auf bestätigte Beginne anwenden. Test mit genau diesem Ablauf |
| k14 | „Summe der Unterschiede prüfen“ führt zu „Fahrten“, dort steht von den Unterschieden nichts | Unterschiede ab 1 km im Monat als ruhige Zeile zeigen |
| k15 | Misst der Standort 3 Prozent zu wenig, entstehen weiter falsche Lücken (rund jeder zweite Abschnitt). Eine höhere Grenze würde mehr echte Lücken verdecken | Grenze lassen, Text bei Lücken knapp darüber vorsichtiger: „vielleicht Messfehler“. Test mit 2,5 und 3 Prozent |

**Verlorene Funktionen:** keine.
**Nicht prüfbar:** Übersetzung der Ansichten, Bedienung und echtes PDF (kein Mac).

# 28.12., Funktion nach Lauf 5

**Stand:** f3395510f71b1086565d393a4512f1f0d7c1818d gegen 267409864. Geprüft: N4, k13 bis k15, der Satz zum älteren Rest, geänderte Tests, Texte in acht Sprachen, neue Fehler. Am Quelltext und mit Swift für Linux.
**GitHub-Lauf 52212233189:** Übersetzungen und Proxy grün, „App bauen (Wegbuch)“ beim Schreiben noch ohne Ergebnis. 52208532113 wurde beim App-Bau abgebrochen. Die Ansichten seit Lauf 2 sind also weiter nicht auf einem Mac übersetzt.

**Urteil: noch nicht bestanden, knapp.** N4 und k13 bis k15 sind behoben. Bei der Suche nach falschen Versprechen fand sich ein mittlerer Mangel (N5). Er bestand schon vor Lauf 5 und wurde in den früheren Nachprüfungen übersehen.

## 1. Die gemeldeten Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N4 „lückenlos“ | bestanden | Eigene Fälle: 30 mal 33 km mit 20 oder 10 km Unterschied und alle 6 Tage 5 km: nicht mehr lückenlos. Eingang und Bericht nennen die Kilometer, „Keine Angaben offen“ entfällt |
| k13 bestätigter Stand | bestanden | Eigener Ablauf aus Lauf 4: B bleibt bei 1.020 bis 1.050, auch nach dem Löschen der umgebuchten Fahrt. Ohne Bestätigung rückt B wie vorher nach |
| k14 Liste der Unterschiede | bestanden, Öffnen nur gelesen | Beide Zeilen öffnen das Blatt, es nutzt dieselben Abschnitte wie das PDF |
| k15 vorsichtiger Text | bestanden | Test mit 2,5, 3 und 6 Prozent grün; Text in App, PDF und Tabelle aus derselben Stelle |
| Satz zum älteren Rest | ehrlich | Er steht in Prüfliste und PDF, sobald ein Widerspruch gezählt wird. In allen 11 betroffenen Berichten aus Lauf 4 war das der Fall |
| Alte Tests | unverändert | nur 7 neue Tests dazu |
| Alle Tests unter Linux | 167 von 168 | Berlin, New York, Indien; rot nur `testPdfContainsData` (Ersatz ohne PDF). „Übersetzungen OK“ |
| Neue Ansichten | kein Typfehler gefunden | Aufrufe gegen `WegRow`, `WegPage` und die Hilfen verglichen, `-parse` ohne Fehler. Sicher erst mit dem Mac |

## 2. Mittlerer Mangel

**N5: Ohne neuen abgelesenen Stand verspricht die App mehr, als sie weiß.**

- **Häufigkeit:** Alltag mit Fahrterkennung: Vorschläge übernehmen und selten oder nie am Tacho nachsehen. Den Willkommenstext sieht jeder.
- **Ablauf, nachgerechnet:** 28 Fahrten zu 33 km, alle Vorschläge übernommen, eine Fahrt von 40 km fehlt, Tacho nach der Einrichtung nie abgelesen. Eingang: „Alles im Buch“ und „lückenlos im November“. Der Tacho stünde bei 1.964, das Buch endet bei 1.924. Ebenso, wenn zuletzt am 10. abgelesen wurde und am 13. eine Fahrt fehlt.
- **Willkommen:** „Fehlt eine, sehen Sie sofort die Lücke.“ (`welcome.text`, 8 Sprachen). Genau dieses Versprechen hat der Bauer in Store und Mitteilung als falsch gestrichen.
- **Ursache:** Gerechnete Stände schließen immer aneinander an. Ohne Ablesen kann keine Lücke entstehen.
- **Lösung:** „lückenlos“ und „Alles im Buch“ nur, wenn der Endstand der letzten Fahrt des Monats abgelesen ist oder danach ein Stand abgelesen wurde. Sonst „im November“ und „Alle Fahrten eingeordnet“. Willkommen: „Fehlt eine, zeigt es der nächste abgelesene Tachostand.“
- **Test:** 28 Fahrten mit übernommenen Vorschlägen ohne Ablesen: nicht lückenlos. Danach ein passender abgelesener Stand: lückenlos.

## 3. Texte

| Ort | Ergebnis |
|---|---|
| App, 8 Sprachen | „lückenlos“ nur an zwei Stellen: Monat (siehe N5) und Pflichtregel (beschreibt das Gesetz, richtig) |
| Mitteilungen, Bezahlseite, PDF | kein falsches Versprechen. Der Bericht sagt „entscheidet das Finanzamt“ |
| Store-Texte | in Ordnung: „sehen Sie, ob Kilometer fehlen“, keine Anerkennung behauptet |
| Hilfeseite (`docs/wegbuch/support.html`) | in Ordnung: „Das entscheidet das Finanzamt … nicht anhand der App“ |

## 4. Kleine Mängel

| Nr. | Was | Lösung und Test |
|---|---|---|
| k16 | „Alles im Buch“ schaut nur auf den Monat der letzten Fahrt. November +15 km, erste Fahrten im Dezember: wieder „Alles im Buch“ | Überschrift auch bei einem Unterschied im Vormonat „Alle Fahrten eingeordnet“. Test mit genau diesem Ablauf |
| k17 | `VORSTELLUNG.md` sagt noch „Lücken im Tachostand fallen sofort auf“ und „alles bleibt auf dem iPhone“. Nur intern | an die Store-Texte angleichen |
| k18 | Hilfeseite: Statt einer Adresse steht „[E-Mail-Adresse für Hilfe eintragen]“ | vor der Einreichung eintragen (Sache des Inhabers) |

**Verlorene Funktionen:** keine.
**Nicht prüfbar:** Übersetzung der Ansichten, Öffnen des neuen Blatts, Bedienung und echtes PDF (kein Mac).

# 28.12., Funktion nach Lauf 6 und 7

**Stand:** ab5aa1fc697118cd6be24be32bd8f26226dbc0db gegen f3395510f. Geprüft: N5, k16, k17, die Bestätigung „Messabweichung geprüft“, geänderte Tests, neue Fehler. Am Quelltext und mit Swift für Linux.
**GitHub:** Im Fotolauf 52219770799 wurde die App auf einem Mac gebaut: **grün**, derselbe App-Code (nur Fotoliste und Abläufe weichen ab). Damit sind die Ansichten seit Lauf 2 zum ersten Mal übersetzt. **Offen:** die Fotos dieses Laufs und der Testlauf 52219771111, „App bauen (Wegbuch)“ wartet noch auf einen Mac.

**Urteil: noch nicht bestanden.** N5, k16, k17 und die Bestätigung selbst sind in Ordnung. Zwei mittlere Mängel bleiben: N6 bestand schon vorher und fiel erst jetzt auf. N7 ist k15 aus Lauf 4, neu eingestuft.

## 1. Eigene Zufallsfolgen

280 Bücher, 22.437 geprüfte Zustände: Fahrten mit und ohne Stand, Ablesen, vergessene Fahrten, Überschneidungen, Vertipper, Bestätigen, Ändern, Löschen, Rückgängig, Monatswechsel, Sicherung einlesen. Standort misst 0 bis 3 Prozent zu wenig.

| Frage | Ergebnis |
|---|---|
| „Alles im Buch“ oder „lückenlos“, obwohl etwas offen ist? | 1.085-mal „Alles im Buch“. Nie bei offener Fahrt, Lücke, Widerspruch oder Überschneidung. **52-mal bei einer Fahrt, die die Prüfliste beanstandet (N6)** |
| Ohne neuen abgelesenen Stand (N5)? | einmal: Die letzte Fahrt war nach dem Ablesen gelöscht worden. Das kann die App nicht wissen |
| Verdeckt eine Bestätigung eine vergessene Fahrt über der Grenze? | nie, bei 1.358 Bestätigungen. Kleinere vergessene Fahrten stecken darin, das sagt die App offen („eigene Angabe“) |
| Viele kleine zusammen? | **ja, siehe k19** |
| Überlebt eine Bestätigung eine Änderung im Abschnitt? | nie |
| Ändert sie Fahrten, Stände oder Summen? | nie |
| Sicherung (928-mal eingelesen) | Zustand und Bestätigungen gleich |
| Protokoll | Zu jeder Bestätigung und jedem Wegfall steht genau eine Zeile |

## 2. Die gemeldeten Punkte

| Punkt | Ergebnis |
|---|---|
| N5 | bestanden, Willkommenstext in acht Sprachen richtig |
| k16, k17 | bestanden |
| PDF, Tabelle, Protokoll | ehrlich. Der Unterschied bleibt mit Kilometern stehen, dazu Datum und „eigene Angabe“. Keine Zusage: „Ob sie genügt, entscheidet das Finanzamt.“ PDF nur am Text geprüft |
| Alte Tests | unverändert, nur neue dazu |
| Alle Tests unter Linux | 177 von 178 in Berlin, New York und Indien; rot nur `testPdfContainsData` (Ersatz ohne PDF). „Übersetzungen OK“ |
| Ansichten | Muster `a < b, c > (…)` nicht gefunden, auf dem Mac gebaut |

## 3. Mittlere Mängel

**N6: „Alles im Buch“ und „lückenlos“, obwohl die Prüfliste eine Fahrt beanstandet.**

- **Häufigkeit:** Alltag. Eine Fahrt wurde vergessen, die nächste erkannt. Der Beginn ist vorgeschlagen, das Ende liest jemand sorgfältig am Tacho ab.
- **Ablauf, nachgerechnet:** Abgelesen 1.000, eine Fahrt von 40 km vergessen, danach 12 km erkannt, Ende 1.052 eingetragen. Eingang: „Alles im Buch“, „lückenlos im Dezember“. Prüfliste: ein Unterschied zu prüfen. Tabelle: „gemessen 12 km, Tacho 52 km“. Ebenso bei 8 km.
- **Ursache:** `Rules.bookState` und `bookMonth` fragen Abweichungen einzelner Fahrten (`kmDeviation`) nicht ab.
- **Lösung:** solche Fahrten wie Widersprüche behandeln: „Alle Fahrten eingeordnet“, darunter „1 Unterschied zum Tacho prüfen“, nicht „lückenlos“. Text gibt es schon (`report.needs.deviations`).
- **Test:** der Ablauf oben mit 8 und 40 km; dazu die Regel „Alles im Buch“ nur, wenn auch die Prüfliste keinen Unterschied nennt.

**N7: Zwischen 2 und 3 Prozent weiß der Nutzer nicht, was er tun soll.**

- **Häufigkeit:** Alltag für jeden, dessen Standort dauerhaft 2 bis 3 Prozent weniger misst als der Tacho; dann nach fast jedem Ablesen. Wie viele das sind, ist nicht belegt.
- **Ablauf, nachgerechnet:** 330 km gemessen, Tacho zeigt 10 km mehr. Eingang: „Hier fehlen 10 km“, dazu „Vielleicht nur ein Messfehler, keine fehlende Fahrt.“ Einziger Knopf: Lücke schließen. Die Seite mit der Erklärung der Grenze zeigt diesen Fall nicht. Bei 8 km ließe er sich bestätigen.
- **Folge:** Der einzige angebotene Weg ist, eine Fahrt einzutragen, die es vielleicht nie gab. Sonst bleibt der Eingang bei „Hier fehlen“ stehen.
- **Einstufung:** In Lauf 4 war das klein, empfohlen war nur ein vorsichtigerer Text. Seit es die Bestätigung gibt, reicht der Text nicht mehr.
- **Lösung (Entscheidung nötig):** Bestätigen auch dort erlauben, wo die App selbst einen Messfehler für möglich hält (`mayBeMeasuring`, höchstens 10 km), zusammen mit k19. Oder ohne neue Erlaubnis: zweiter Knopf „Stand berichtigen“ und der Satz „Fehlt keine Fahrt, lassen Sie die Zeile so stehen.“
- **Test:** 330 km mit 8, 10 und 15 km mehr: Bei 10 km gibt es einen Weg ohne neue Fahrt, bei 15 km nicht.

## 4. Kleiner Mangel

**k19: Viele kleine Bestätigungen zählt niemand zusammen.** Täglich abgelesen, jeden Tag 2 km nicht erfasst und bestätigt: „Alles im Buch, 360 Messabweichungen geprüft“, dabei fehlen 720 von 12.600 km. Vor der Bestätigung hätte die Prüfliste das gemeldet (Jahresgrenze 243 km). Wöchentlich 5 km ergeben 255 km, also gerade darüber. Der Bericht in der App nennt nur die Anzahl, die Kilometer stehen erst in PDF und Tabelle. Selten in dieser Höhe, deshalb klein.
- **Lösung:** Neben der Anzahl die Summe zeigen („360 geprüft, zusammen +720 km“). Liegt sie im Zeitraum über der Grenze, bleibt der Prüfpunkt trotz Bestätigung stehen.
- **Test:** 360-mal 2 km: Summe sichtbar, Prüfpunkt da. Zwölfmal 10 km (120 km): kein Prüfpunkt.

**Verlorene Funktionen:** keine.
**Nicht prüfbar:** Bedienung der neuen Knöpfe, Fotos, echtes PDF.

---

# 28.12., Funktion nach Lauf 8

**Geprüft:** App-Stand `830f5c8635ff127dedc4407519bb27ad18d6633f` gegen `ab5aa1fc697118cd6be24be32bd8f26226dbc0db`.

**Urteil: am Quelltext bestanden.** Kein schwerer, kein mittlerer Mangel. Drei kleine (k20 bis k22). Offen bleibt der Lauf auf dem Mac: Die geänderten Ansichten hat noch niemand übersetzt.

## 1. N6, N7, k19

| Punkt | Ergebnis |
|---|---|
| N6 | behoben. 40, 8 und 17 km vergessen: „Alle Fahrten eingeordnet“, „1 Unterschied zum Tacho prüfen“, nie „lückenlos“, auch gut ein Jahr später. Kleinere siehe k21 |
| N7 | behoben. 330 km gemessen: 8, 9 und 10 km mehr lassen sich bestätigen, 11 und 15 km nicht. Der Text behauptet bei 9 bis 11 km keine fehlende Fahrt mehr |
| k19 | behoben. 120-mal 4 km bestätigt (480 von 12.360 km): Summe steht da, Prüfpunkt bleibt, kein „Alles im Buch“ |

**Eigene Zufallsbücher:** 68 Bücher über je ein Jahr, 1.510 Bestätigungen, Standort misst 0 bis 3 % zu wenig, mit fehlendem Kennzeichen, Vertippern, späteren Änderungen, Löschen und Sicherung.
- 435-mal „Alles im Buch“. Dazu 8.265 Monate und Jahre verglichen: Prüfliste immer leer, auch PDF-Text und Tabelle nannten nichts.
- „Lückenlos“ stand nie neben einer beanstandeten Fahrt oder einer Bestätigung.
- Keine Bestätigung überlebte eine Änderung an einer Fahrt ihres Abschnitts. Die gefahrenen Kilometer blieben gleich (dieser Vergleich nur in den letzten 12 Büchern).

## 2. Grenze 1 km plus 3 %

**Empfehlung: so lassen, kein Mangel.**

- **Finanzverwaltung:** Die OFD Rheinland und Münster (Kurzinformation vom 18.02.2013) hält die Abweichung zwischen GPS-Strecke und Tacho für „grundsätzlich unbedenklich“. Der echte Tachostand soll halbjährlich oder jährlich festgehalten werden. Quelle: https://www.iww.de/wvv/quellenmaterial/id/92446
- **Gericht:** Kleinere Mängel führen nicht zur Verwerfung, wenn die Angaben insgesamt plausibel sind (BFH, 10.04.2008, VI R 38/06). Quelle: https://lexetius.com/2008,1695
- **Keine amtliche Prozentzahl gefunden.** 3 % ist eine eigene Annahme der App, keine Regel des Finanzamts.
- **Grenze der Prüfung:** Beide Quellen kenne ich nur aus Suchauszügen, die Seiten waren von hier nicht erreichbar. Ob die Kurzinformation noch gilt, ist nicht geprüft.

**Warum vertretbar:** Die Kilometer verschwinden nicht. Jeder Unterschied und die Summe stehen in PDF und Tabelle als „eigene Angabe“.

**Genauer als im Bericht:** Nicht 255 km sind das Höchste. Wöchentlich 7 km (357 von 12.957 km) bleiben ebenfalls ohne Prüfpunkt.

**Vor der Veröffentlichung:** beide Quellen und „3 % ist eigene Annahme“ in `ANNAHMEN.md` (A6) eintragen und der Steuerberatung vorlegen.

## 3. Kleine Mängel

**k20: Richtiger Tacho, schlechte Messung lässt sich nicht abschließen.**
- **Warum klein:** Keine falsche Zahl. „Alle Fahrten eingeordnet“ stimmt weiter, und die App verlangt keine erfundene Fahrt. Den Tachostand zu verfälschen hilft nicht, dann entsteht eine Lücke (nachgerechnet).
- **Häufigkeit:** ab 5 km und 20 % Abweichung, etwa bei langem Empfangsausfall. Wie oft, ist nicht belegt. Eine einzige Fahrt genügt, dann erscheint „Alles im Buch“ nie wieder. Deshalb als Nächstes beheben.
- **Kleinste Lösung:** auf dieser Fahrt „Tacho stimmt, Messung war ungenau“ als eigene Angabe mit Datum. Beide Kilometerzahlen bleiben in PDF und Tabelle, „lückenlos“ heißt es nicht, jede Änderung an der Fahrt hebt sie auf.
- **Test:** gemessen 14, Tacho 22 km: nach der Angabe „Alles im Buch, 1 Messabweichung geprüft“, nach einer Änderung wieder offen.

**k21: Kleine vergessene Fahrten in einer Fahrt mit abgelesenem Ende bleiben still.** War schon vorher so.
- **Ablauf, nachgerechnet:** 4 km vergessen, danach 12 km gemessen, Ende abgelesen: „Alles im Buch“, „lückenlos“. Ebenso 12 km vor einer Fahrt von 80 km. Auch die Prüfliste schweigt, weil sie bei einer Fahrt erst über 5 km und 20 % meldet.
- **Lösung:** erst k20, danach die Grenze je Fahrt senken. Umgekehrt gäbe es mehr Meldungen, die niemand abschließen kann.
- **Test:** 4 und 12 km wie oben: nicht „lückenlos“.

**k22: Beruhigender Satz bei mehreren Lücken.** Ist im Bericht nur eine von mehreren Lücken klein, steht unter der ganzen Zeile „Vielleicht nur ein Messfehler, keine fehlende Fahrt.“, auch wenn daneben 40 km fehlen. Nur gelesen.
- **Lösung:** in `ReportView.swift` `allSatisfy` statt `contains`.
- **Test:** Lücken von 40 und 10 km: Satz fehlt.

## 4. Anerkennung durch das Finanzamt

Nichts gefunden, was die App nicht halten kann. Deutsche und englische Texte sowie Hilfe- und Datenschutzseite durchsucht, geänderte Texte in acht Sprachen gelesen. Überall gilt: „Das entscheidet das Finanzamt.“

## 5. Neue Fehler, Tests, Muster

| Prüfung | Ergebnis |
|---|---|
| Verlorene Funktionen | keine |
| Alte Tests | keine Erwartung geändert, nur Kennzeichen ergänzt und neue Tests dazu |
| Alle Tests unter Linux | 182 von 183 in Berlin, New York und Indien; rot nur `testPdfContainsData` (Ersatz ohne PDF) |
| Typfehler-Muster, `@MainActor` | nichts gefunden, `-parse` ohne Fehler, „Übersetzungen OK“ |
| Rechenzeit | Buchzustand für den Eingang mit 1.080 Fahrten und 1.080 bestätigten Unterschieden: 0,15 Sekunden unter Linux, optimiert |
| Läufe 52277051888 und 52277051247 | App-Bau lief bei beiden noch, kein Ergebnis |

**Nicht prüfbar:** Bedienung, Fotos, echtes PDF, Übersetzung der Ansichten auf dem Mac.


---

# 28.12., Nachtrag: k20 bis k22 und Kern-Pakete

Stand `0dbf6c4f7` gegen `830f5c863`. **Am Quelltext bestanden: JA.**

- k20 bis k22 umgesetzt. 14/22, 12/16, 80/92 und 200/208 km werden gemeldet und lassen sich als Messabweichung bestätigen. Das Buch gilt danach nie als lückenlos, die Kilometer bleiben, die Angabe steht im PDF.
- 12/15 und 200/205 km bleiben still (Grenze 3 km oder 1 km plus 3 %).
- 50 Zufallsbücher auf dem neuen Stand: kein falsches „lückenlos“, keine verlorenen Kilometer gemeldet.
- **Kern-Pakete:** vollständig übernommen. Die App nutzt keine KI, die Datenschutzseite bleibt richtig. Texte zu Datenschutz und Zwischenspeicher stimmen mit dem Verhalten überein, `check_strings.py`: Übersetzungen OK, Importe vollständig.

**Klein:** Zwei Fahrten mit gleicher Zeit und gleichem Tachostand können nach Rückgängig oder Sicherung die Plätze tauschen (107 Meldungen in 20 Zufallsbüchern). Folgen für die Summen fand der Test nicht.

**Nicht geprüft:** Dieser Stand mit Kern-Paketen wurde hier nicht mit Xcode gebaut, den Mac-Lauf habe ich nicht angesehen; Oberfläche und Gerät nicht geprüft.
