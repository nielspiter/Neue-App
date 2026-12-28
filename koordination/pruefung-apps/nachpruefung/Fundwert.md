# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Stand `83be11f45` (`claude/fundwert-leitbild`), verglichen mit `8aa4506a6` (22.12.) und `e5905dd61` (24.12.). Nur Funktion, keine Design-Noten. Quelltext, Texte, Datenblatt und KI-Anweisung gelesen; Summen, Aufteilen, Preisstufen und Gebot unter Linux mit den echten Regeln der App gerechnet (Oberfläche und Datenspeicher dabei durch einfache Ersatzteile ersetzt). **Zu diesem Stand gibt es keinen Prüflauf bei GitHub**, die letzten Läufe des Zweigs (22. und 23.12.) sind rot oder abgebrochen. Grüne Tests stehen nur in Commit-Texten, zuletzt 126 bei `1f661eb09` (26.12.), also vor den letzten Änderungen.

**Urteil: nicht bestanden.** Kein schwerer, vier mittlere Mängel (N1 bis N4). Gerechnet wird richtig.

## 1. Geprüfte Funktionen

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Preisaussage | bestanden | Spanne statt Einzelpreis; „geschätzt von der KI aus dem Foto … Keine belegten Verkäufe“; Händlerpreis getrennt. Nicht bestimmt: keine Zahl (Valuation:404–411) |
| Summe der Sammlung | bestanden | 20.000 Zufallssammlungen mit 0 bis 30 Stücken (auch Möbel, eigener Wert, unklar, verkauft, Franken): niedrig, Mitte, hoch und alle Zähler auf den Cent gleich (`totals`) |
| Aufteilen | Rechnung bestanden, Aussage nicht (N4) | dieselben 20.000 Fälle mit 1 bis 6 Personen und 1 bis 3 Anteilen: Summe je Person, gerechter Anteil und Vorschlag stimmen, Wünsche gehen vor, Zugeteiltes bleibt, nie mehr Zahlungen als Personen minus eins |
| Währungen | bestanden mit k2, k3 | nie gemischt summiert, die häufigste gilt |
| Unsicher erkannte Stücke | Sammlung bestanden, Aufteilen nicht (N4) | nicht in der Summe, dort gezählt und genannt |
| Vergleich mit verkauften Stücken | bestanden | eBay je Land; 1.250, 1250,50 und 1,250.50 werden richtig gelesen; der eigene Wert ersetzt die Schätzung |
| Fälschung | bestanden | Nachbau-Risiko mit Prüfschritten, nie „echt“; Grün nur, wenn alle drei Bedingungen erfüllt sind (Valuation:115) |
| Edelmetall | bestanden mit k1 | Leitfaden zu Punzen, versilbert und Nachahmung |
| Elfenbein, Artenschutz, Waffen | **nicht bestanden** | N3 |
| Löschen | bestanden | Stücke, Möbel, Personen, Einstellungen, Ablage, Bilder, Erinnerungen (Backup:24) |
| Sicherung | bestanden mit k9 | alle Felder samt Personen und Wünschen |
| Was das Gerät verlässt | bestanden | Datenblatt nennt alles Übertragene. Der Verantwortliche ist noch ein Platzhalter und braucht Angaben des Inhabers |
| Erinnerung vor Testende | bestanden | zwei Tage vorher |
| Bau ohne KI-Adresse | **nicht bestanden** | N1 |
| Grund C617.1 | **nicht bestanden** | N2 |

**Verlorene Funktionen:** beim Lesen keine gefunden. Alle Ansichten vom 22.12. sind noch da, neu sind Aufteilen und Begrüßung. Der letzte Commit nimmt nur Darstellung zurück (Bretter je Person).

## 2. Mittlere Mängel

**N1. Ohne KI-Adresse bekommt das eigene Foto das Beispiel.**
- Ablauf: Bau ohne `PROXY_BASE_URL`, eigenes Stück fotografieren. Nach 2,6 Sekunden erscheint die Keramikvase mit Preis (bei Möbeln der Beispielstuhl), mit kleinem Hinweis „Beispiel-Ergebnis (Demo)“ am Ende. Das verbraucht eine Gratis-Einschätzung, lässt sich speichern und zählt in Summe und Aufteilen. „Neu einschätzen“ überschreibt sogar eine echte Einschätzung (RefineSheet:106–138).
- Häufigkeit: jedes Foto in so einem Bau. War schon am 22.12. so.
- Ursache: AnalysisClient:48 und 110–116; RootView:131 zählt das Beispiel mit.
- Lösung: Beispiel nur im Entwickler- und Foto-Modus. Sonst „Zurzeit nicht möglich, es wurde nichts verschickt“, nichts zählen, nichts überschreiben. Muster: Wortfang `DemoDaten.beispiel`.
- Test: ohne Adresse gibt es kein Ergebnis, der Zähler bleibt bei 3, ein gespeichertes Stück bleibt unverändert, auch bei Möbeln und bei Fragen.

**N2. C617.1 fehlt in `Resources/PrivacyInfo.xcprivacy`.**
- Der Kern liest Dateidaten (ResultCache:40 und 62), angegeben ist nur CA92.1. Apple kann den Upload deshalb beanstanden. Betrifft jeden Upload, war schon vorher so.
- Lösung: `NSPrivacyAccessedAPICategoryFileTimestamp` mit C617.1 ergänzen.
- Test: Datei lesen, beide Gründe verlangen.

**N3. Kein Wort zu Elfenbein, Artenschutz und Waffen.**
- Ablauf: Elfenbeinfigur, Schildpattdose oder Dolch mit NS-Zeichen fotografieren. Die App hat keinen festen Hinweis, kann einen Verkaufsweg raten und liefert einen fertigen Anzeigentext. Suche in Quelltext, Texten und `antique.ts`: kein Treffer.
- Häufigkeit: in Nachlässen üblich, und dafür ist die App gedacht. Schaden: Der Handel mit Elfenbein ist in der EU weitgehend verboten, bei Waffen und NS-Zeichen gelten eigene Regeln; der Nutzer kann sich strafbar machen.
- Lösung: Feld im Rezept (Elfenbein/geschützte Art, Waffe, verbotenes Zeichen, nichts davon). Bei Treffer fester Hinweis „Vor dem Verkauf klären“ mit zuständiger Stelle statt Verkaufsweg und Anzeigentext, dazu ein kurzer Leitfaden. Rechtstext je Land prüfen lassen.
- Test: Ergebnis mit gesetztem Feld zeigt den Hinweis und liefert keinen Anzeigentext; Texte in 8 Sprachen.

**N4. Aufteilen nennt nicht, was fehlt, und sagt trotzdem „gerecht verteilt“.**
- Ablauf, gerechnet: Anna bekommt die Vase (200 €), Bernd die Uhr (200 €) und ein Gemälde, dessen Schätzung von 3.000 € als unklar gilt. Die App rechnet 200 zu 200 und meldet „Es ist gerecht verteilt, niemand muss etwas ausgleichen.“ In der geteilten Liste stehen drei Stücke, bei Bernd aber dieselbe Zusammen-Zeile wie bei Anna. Nirgends steht, dass das Gemälde nicht mitgerechnet ist. Für Stücke in anderer Währung gilt dasselbe.
- Häufigkeit: unklare Stücke sind in Nachlässen alltäglich. Der Satz „gerecht“ kommt bei wenigen Stücken und bei gleicher Verteilung; die Lücke in Summe und Ausgleich besteht immer. Nur in der App steht am einzelnen Stück „Wert unklar, zählt nicht mit“; die Miterben sehen das in der Liste nicht.
- Ursache: `Teilung.text` (201–228), TeilungView:91–107.
- Lösung: je Person und in der Liste „1 Stück ohne klaren Wert, nicht mitgerechnet“. Solange solche Stücke zugeteilt sind, statt „gerecht“: „Nach den bekannten Werten ausgeglichen. 1 Stück fehlt in der Rechnung, bitte erst schätzen lassen.“
- Test: das Beispiel oben; die Liste enthält den Hinweis, der Satz „gerecht verteilt“ erscheint nicht.

## 3. Kleine Mängel

| Nr. | Ablauf | Lösung und Test |
|---|---|---|
| k1 | Massives Silber oder Gold: kein Hinweis, dass der Metallwert nach Gewicht über der Schätzung liegen kann. Ob die KI es selbst erwähnt, ist nicht prüfbar | Fester Satz „wiegen und Metallwert erfragen“ bei Silber und Schmuck. Test: Kategorie Silber zeigt ihn |
| k2 | Aufteilen begründet Stücke in anderer Währung mit „Wert unklar“ (TeilungView:311) | eigener Text „andere Währung“. Test mit Franken |
| k3 | PDF der Sammlung nennt Stücke anderer Währung nicht und zeigt „0 €“, wenn nichts zählt (Export:266–277); die Tabelle hat keine Währungsspalte | Anzahl nennen, statt 0 „kein Wert“, Spalte ergänzen. Test mit gemischter Sammlung |
| k4 | Cent gehen verloren: Standpreis 12,50 wird beim Kaufen als 13 vorgeschlagen (FindResultView:283), Gutachten und Kaufpreis beim erneuten Öffnen gerundet (`Money.plain`) | Cent behalten. Test: 12,50 bleibt 12,50 |
| k5 | Werte von 1 bis 4 € werden zu 5 € (`step`, gerechnet). Bei einem Stand-Preis von 0,50 € kann das Gebot 1 € lauten, also mehr als verlangt (`offer`, gerechnet; ob dieser Fall angezeigt wird, ist nicht geprüft) | Stufen 1, 2, 3 ergänzen, Gebot nie über dem Preis. Test mit 0,50 bis 4 |
| k6 | Zahlungen unter 5 fallen weg und Beträge werden gerundet. In den Zufallsfällen lag eine Person danach bis 15 € neben ihrem Anteil, mit Rundung bis 29 €. Bei Schätzwerten vertretbar, wird aber nicht gesagt | Satz „gerundet, kleine Beträge weggelassen“ |
| k7 | Sammlung: „Alle 3 zusammen“ steht unter mehr gezeigten Stücken, der Grund erst am Ende der Liste (CollectionView:236–272) | Zahl der nicht gezählten direkt bei der Summe |
| k8 | Gespeichert wird nur das Hauptfoto. Das Foto der Marke fehlt bei „Neu einschätzen“, Fragen und in der Mappe (FindResultView:296) | alle Fotos behalten. Test mit zwei Fotos |
| k9 | Sicherung: unlesbare Einträge werden still übersprungen, die Inserat-Erinnerung wird nicht neu geplant | Anzahl nennen, Erinnerung neu setzen. Test mit defektem Eintrag |
| k10 | Der Flohmarkt-Satz mit dem Gebot nutzt den selbst nachgesehenen Wert nicht (`fleaDeal`) | eigenen Wert vorziehen. Test |
| k11 | Möbelpreise werden nicht auf feste Stufen gebracht, dasselbe Möbel kann leicht andere Zahlen zeigen | gleiche Stufen wie bei Stücken |

## 4. Tests und Sprachen

- 132 Tests (22.12.: 83). Seit dem 22.12. ist kein Testname verschwunden. Geänderte Erwartungen in den verglichenen Testdateien passen zum neuen Beispielstück (Keramikvase statt Deckelvase) und zu neuen Texten; keine Abschwächung gefunden.
- Der letzte Commit entfernt `testPieceStandsBesideATooNarrowRange` (nur Darstellung) zusammen mit der zugehörigen Regel. Kein Verlust.
- Die Tests des Bauers wurden nicht ausgeführt, sie brauchen Xcode. Kein Test für N1 bis N4.
- `check_strings.py`: „Übersetzungen OK“, 8 Sprachen mit je 1134 Zeilen.

## 5. Nicht prüfbar, wartet auf Fotos

- Bau und Tests dieses Standes: vor dem Hochladen ist ein grüner Prüflauf nötig.
- Güte der KI bei echten Fotos (auch ob sie Elfenbein oder Waffen von selbst erwähnt), Kamera, Kauf, Mitteilungen.
- Wartet auf Fotos: Aufteilen mit unklarem Stück, Sammlung mit zwei Währungen, Meldung ohne KI-Adresse.
