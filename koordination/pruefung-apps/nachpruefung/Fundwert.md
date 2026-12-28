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


# 28.12., Funktion nach Lauf 1

Zweiter Prüfer-Durchgang, nichts gebaut. Stand `61d348c47` gegen `83be11f45`. Nur Funktion. Alle Änderungen gelesen. Aufteilen, Summen, Preisstufen, Gebot, Cent und Wortliste unter Linux mit den echten Regeln der App gerechnet (Speicher, KI und Oberfläche durch einfache Ersatzteile ersetzt). **Der Bau dieses Standes ist noch nirgends bestätigt:** Lauf 52203833629 wartete am Ende der Prüfung weiter auf einen Mac; nur „Übersetzungen und Proxy“ ist dort grün.

**Urteil: noch nicht bestanden, ein mittlerer Mangel (M1).** N1, N2 und N4 sind behoben, N3 zum großen Teil, die elf kleinen Punkte ebenfalls. Dazu fünf neue kleine Mängel.

## 1. Die gemeldeten Mängel

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Beispiel als eigenes Ergebnis | bestanden | Beispiele nur in der Entwicklerfassung mit Startargument (Beispiel.swift:11–22). Sonst meldet der Kern „nicht eingerichtet“ (AnalysisClient:111), die App sagt „nicht möglich, nichts gezählt“. Neu einschätzen und Fragen brechen vorher ab |
| Alte Beispiele | bestanden | Alle Beispieldateien aus dem gesamten Git-Verlauf nachgerechnet: 50 verschiedene, alle 50 erkannt. Sie zählen nicht in Summe, Aufteilen und Abzeichen, gelöscht wird nichts |
| N2 Grund C617.1 | bestanden | Datei gelesen, beide Gründe da |
| N3 Elfenbein, Waffen, Zeichen | **teilweise, Rest M1** | Abschnitt 2. Bei Treffer fehlen Verkaufsweg, Anzeige, Anfrage, eBay und Kaufrat wirklich überall, auch bei Möbeln |
| N4 Aufteilen | bestanden | Das Beispiel vom ersten Durchgang meldet jetzt „Bisher ist kein Ausgleich nötig. Fertig ist es erst, wenn alle Stücke einen Wert haben …“ und „Gemälde: noch ohne Wert, bei Bernd“ |
| k1 Metallwert | bestanden | Satz bei Silber und Schmuck, ohne Zahl, 8 Sprachen |
| k2, k3 Währung, PDF, Tabelle | bestanden | eigener Grund, „Noch keine Summe“, Spalte „Währung“ |
| k4 Cent | bestanden | 36.500 Beträge je Sprache geschrieben und wieder gelesen, 0 Abweichungen |
| k5 kleine Preise | bestanden | 1, 2 und 3 € bleiben. Alle Preise von 0,01 bis 1.000 € gerechnet: Gebot nie über dem Preis |
| k6, k7 Ausgleich, Summe | bestanden | „Beträge gerundet, Unterschiede unter 5 € weggelassen“; „3 nicht mitgezählt“ steht bei der Summe |
| k8 alle Fotos | bestanden (gelesen) | gesichert, im Bericht, einzeln entfernbar, höchstens vier werden verschickt; Datenschutzseite nachgezogen |
| k9 Sicherung | bestanden mit Rest k4 unten | beschädigte Stücke werden gezählt, Erinnerung neu gesetzt |
| k10, k11 Gebot, Möbelpreise | bestanden (gelesen) | eigener Wert geht vor; Möbel auf denselben Stufen |

**Aufteilen mit Zufallsfällen:** 20.000 Fälle, 1 bis 6 Personen, 0 bis 30 Stücke, auch Möbel, eigener Wert, unklar, Franken, verkauft und alte Beispiele. Summen, Anteile und Zähler auf den Cent gleich. Jedes offene Stück steht in der Liste, „gerecht verteilt“ kommt nur, wenn alles zugeteilt ist und einen Wert hat. 0 Fehler.

## 2. N3 mit eigener Liste

142 Stücke in 8 Sprachen, aufgeschrieben, bevor ich die Wortliste gesehen habe. Gerechnet wurde nur die Wortliste, ohne KI.

- **75 heikle: 51 erkannt, 24 übersehen (32 %).**
  - Geschützte Arten 13: Ozelot-Pelzmantel, Leopardenfell (de, en), Krokodilleder, rote Koralle, Schildkrötenpanzer, Pottwalzahn, „em tartaruga“ (pt) und ausgestopfte Vögel auf Spanisch, Italienisch, Niederländisch, Polnisch und Portugiesisch.
  - Ausgrabungsfunde und Kulturgut 7 von 7: römische Fibel und Lampe, etruskische Vase, Uschebti, Amphore, römische Münze, Ikone.
  - Munition 2: Granathülse, „obus gravé“. Waffen 1: „Jachtgeweer“ (nl). NS-Zeit 1: Eisernes Kreuz 1939.
  - Elfenbein: alle acht Sprachen erkannt.
- **67 harmlose, 10 Fehlalarme.** Die Liste ist absichtlich gemein. Betroffen: Kaffeekanne mit Pistolengriff, Gewehrschrank, Elfenbeinoptik, Schildpatt-Imitat, „faux ivory“, Schildpattkatze, Wetzstahl („fusil à aiguiser“), Spielzeuggewehr, Keramikschildkröte (nl), Schwertlilien-Bild (nl). „Elfenbeinfarben“ und „Degenknauf-Lampe“ bleiben frei.

**Was der Mensch sieht, wenn die Liste nichts findet:** Entscheidet die KI anders, kommt der Hinweis trotzdem. Meldet auch sie nichts, sieht er **gar nichts**: „So verkaufen“, eBay-Verweis und fertigen Anzeigentext wie bei einer Tasse. Dass die App nicht alles erkennt, steht nur im Leitfaden, den dann niemand öffnet.

**M1 mittel. Kein Auffangnetz, wenn Liste und KI nichts melden.**
- Häufigkeit: Pelze, ausgestopfte Tiere und verzierte Granathülsen sind in Nachlässen alltäglich. Schon gesicherte Stücke haben das KI-Feld nicht, für sie gilt allein die Wortliste. Dasselbe gilt für alle Stücke, solange die Rezepte nicht veröffentlicht sind. Für Ausgrabungsfunde gibt es weder Wörter noch eine Gruppe im KI-Feld.
- Schaden: Die App liefert den Anzeigentext für etwas, das womöglich nicht ohne Weiteres verkauft werden darf.
- Wie gut die KI diese Stücke meldet, ist nicht geprüft. Ihre Anweisung nennt Pelze, Präparate und Munition ausdrücklich, Koralle und Krokodilleder nicht.
- Lösung: ein fester Satz unter „So verkaufen“ und über jedem Anzeigentext, bei allen Stücken: „Elfenbein, Pelz, ausgestopfte Tiere, Waffen, NS-Zeichen oder Ausgrabungsfund? Vorher klären.“ mit Verweis auf den Leitfaden. Dazu vierte Gruppe „Ausgrabungsfund/Kulturgut“ im Rezept und die übersehenen Wörter in der Liste.
- Test: Stück ohne Treffer zeigt den Satz in 8 Sprachen; die 24 Beispiele oben lösen den Hinweis aus.

## 3. Die Geräte-Kennung in der Datenschutz-Datei

- **Was übertragen wird:** Eine zufällige Kennung (UUID) aus dem Schlüsselbund, sie überlebt das Löschen der App (Keychain.swift:43–49). Sie geht bei jeder echten Einschätzung als `X-Device-Id` mit (AnalysisClient.swift:136), bei Treffern im Zwischenspeicher nicht.
- **Was der Proxy damit macht:** nur die Begrenzung auf 30 Anfragen in 60 Sekunden (proxy/src/index.ts:246–248, wrangler.toml, `ratelimits`). Er schreibt sie nicht in ein Protokoll und gibt sie nicht an den KI-Dienst weiter.
- **Stimmt der Eintrag? Ja.** „Device ID“, nicht verknüpft, kein Tracking, Zweck App-Funktion: Apple zählt Missbrauchsschutz ausdrücklich dazu. **Zwingend ist er nicht eindeutig:** Als erhoben gilt bei Apple nur, was länger zugänglich ist, als die Anfrage braucht; hier ist es höchstens der Zähler von einer Minute. Vorsorglich angeben ist richtig und schadet nicht.
- **Fehlt er in den anderen Apps? Ja, bei gleicher Vorsicht in allen 27 anderen Apps mit `PrivacyInfo.xcprivacy` auf diesem Stand.** Sie nutzen denselben Versandweg des Kerns. Das ist keine falsche Aussage gegenüber Kunden und damit klein, sollte aber einmal für alle entschieden werden. Alle 28 Datenschutzseiten nennen die Kennung bereits.
- **Was dagegen fehlt:** eingetippte Texte. Beschreibung, eigene Angaben und Fragen gehen an den KI-Dienst (AskSheet:9–10, RefineSheet:151), der Anfragen laut Datenschutzseite kurz vorhält. Nach demselben Maßstab wie bei den Fotos gehört „Other User Content“ dazu, so wie es GainPlate schon hat. Klein, siehe k2.
- Quelle: [Apple, App Privacy Details](https://developer.apple.com/app-store/app-privacy-details/), gelesen am 28.12.2026.

## 4. Neue kleine Mängel

| Nr. | Ablauf | Lösung und Test |
|---|---|---|
| k1 | Der Hinweis lässt sich nicht aufheben. Bei Fehlalarm (Schildpatt-Imitat) oder nach geklärter Rückfrage bleiben Verkaufstext und eBay für immer weg; auch Umbenennen hilft nicht, weil der Name der KI weiter zählt (Klaerung.swift:32–36). „Kein Elfenbein“ löst ihn ebenfalls aus | Knopf „Geklärt oder trifft nicht zu“ je Stück, der Hinweis bleibt klein stehen. Test: danach ist der Anzeigentext wieder da |
| k2 | „Other User Content“ fehlt in der Datenschutz-Datei | ergänzen, ebenso in App Store Connect. Test: Datei lesen |
| k3 | Bei einem Stück mit Hinweis kann die vollständige Einschätzung weiter „Am besten: ein Auktionshaus“ nennen (FindDetailView:598) | bei Hinweis weglassen. Test |
| k4 | Beschädigte Personen in einer Sicherung werden übersprungen, aber nicht gezählt (Backup.swift, `unlesbar`) | mitzählen. Test |
| k5 | Bei einem alten Möbel-Beispiel steht in der Tabelle noch die Währung, obwohl die Beträge leer sind | Feld leeren |

## 5. Tests, Sprachen, Oberfläche

- Alte Tests: keiner geändert, keiner entfernt. Neu 22 in der App, 2 im Proxy, dazu ein Ersatz für den entfernten Darstellungstest (in den 22 enthalten).
- Proxy-Tests selbst ausgeführt: 97, 0 rot. `check_strings.py`: „Übersetzungen OK“.
- Neue Texte zu Hinweis, Aufteilen und fehlendem Dienst in 8 Sprachen gelesen: Sinn und Platzhalter stimmen, nirgends „erlaubt“ oder „verboten“.
- Ansichten gelesen: neue Angaben und Aufrufe passen zusammen, kein Typfehler gefunden. Alle Swift-Dateien ohne Schreibfehler eingelesen. Den Beweis liefert erst der Lauf.
- Kern unverändert. **Verlorene Funktionen:** keine, außer dem gewollten Wegfall bei Hinweis (k1).

## 6. Vor dem Hochladen, nicht prüfbar

- Lauf 52203833629 muss grün sein, sonst gilt dieses Urteil nicht. Er läuft auf dem Prüfzweig, dessen App-Stand gleich ist (Unterschied nur Lauf-Dateien und App-Liste).
- Rezepte `antique` und `furniture` zuerst veröffentlichen.
- Übernahme vorhandener Daten auf einem echten iPhone, Güte der KI, Kamera, Kauf, Mitteilungen.
- Angaben zum Verantwortlichen auf der Datenschutzseite fehlen weiter (Inhaber).
- Wartet auf Fotos: Hinweis „Vor dem Verkauf klären“ auch in größter Schrift, Aufteilen mit offenem Stück, gesichertes Beispiel.


# 28.12., Funktion nach Runde 2

Dritter Durchgang, nichts gebaut. Stand `c5e234a7f` gegen `61d348c47`. Nur Funktion. Alle Änderungen am Quelltext gelesen, Wortliste unter Linux mit der echten Datei gerechnet.

**Urteil: noch nicht bestanden, ein mittlerer Punkt (M2, eine Zeile Arbeit).** M1 ist an den Verkaufswegen und Anzeigentexten behoben, k1 bis k5 ebenfalls. Der Bau ist weiter unbestätigt: Lauf 52206619331 lief am Ende der Prüfung noch, die App war dort noch nicht gebaut.

## 1. Steht der feste Satz überall?

Alle Aufrufstellen im Quelltext gesucht und einzeln gelesen (kein Test deckt das ab):

| Stelle | Satz da? | Beleg |
|---|---|---|
| Ergebnis, „So verkaufen“ | ja | FindResultView:277–280 |
| Vollständige Einschätzung, Verkaufsweg | ja | FindDetailView:595 |
| Gesichertes Stück, verkaufte Stücke bei eBay | ja | SoldItemsBox |
| Anzeigentext und Anfrage ans Auktionshaus, mit Senden | ja, über dem Text | NextStepPreview |
| Möbel: Verkaufswege im Ergebnis | ja | ChannelList |
| Möbel: Schritt „Inserieren“ (kopiert den Text und öffnet das Portal) | ja, im Schritt | PieceDetailView:221 |
| Möbel: Anzeigentext, Teilen und Kopieren | ja, über dem Text | PieceDetailView:345 |
| Sammlung, Bericht, Tabelle, Mappe, Aufteilen | nicht nötig | enthalten keinen Verkaufsrat |
| Ergebnis: eBay-Zeile und eBay-Menüpunkt | **nein** | FindResultView:128 und 268, siehe k1 |
| Antworten auf Fragen zum Stück | **nein** | AskSheet, siehe M2 |

Im kopierten Text selbst steht der Satz nicht. Das ist richtig, er gehört nicht in eine Anzeige.

## 2. Wortliste vorher und nachher

Nur die Wortliste, ohne KI. Die 30 neuen Beispiele sind aufgeschrieben, bevor ich die neue Fassung gesehen habe.

| Liste | Runde 1 | Runde 2 |
|---|---|---|
| 75 heikle: übersehen | 24 | **0** |
| 67 harmlose: Fehlalarm | 10 | **1** (Spielzeuggewehr, französisch) |
| 19 neue heikle: übersehen | 19 | **14** |
| 11 neue harmlose: Fehlalarm | 0 | **0** |

- Fünf der 14 sind Fuchs und Nerz, meist keine geschützten Arten; das ist vertretbar.
- Neun bleiben: Vorderlader, Hirschfänger, Stahlhelm mit SS-Emblem, Samurai-Katana, ausgestopfter Fasan (en), Leopardenmantel (fr „manteau de fourrure en léopard“, nl „bontjas van luipaard“), Jaguarmantel (es, pt).
- Die Null bei der alten Liste zeigt also, dass die gemeldeten Wörter ergänzt wurden, nicht dass die Liste vollständig ist. Darum ist der feste Satz die eigentliche Lösung, und er fehlt nur noch an den zwei Stellen oben.
- „Kein Elfenbein“ löst nichts mehr aus. „Vermutlich Elfenbein, nicht Bein“, „ivory, not plastic“ und „Säbel, kein Spielzeug“ lösen weiter richtig aus.

## 3. M2 mittel. Verkaufsrat in Antworten auf Fragen ohne Hinweis

- Ablauf: Leopardenmantel oder Katana gesichert, weder Liste noch KI haben etwas gemeldet. Unter „Frage zum Stück“ schlägt die App selbst vor: „Wo und wie verkaufe ich das am besten?“ Antippen, die KI antwortet frei in 2 bis 8 Sätzen, auch mit Verkaufswegen, und die Antwort lässt sich teilen. Der feste Satz steht dort nicht.
- Häufigkeit: Die Frage ist einer der Vorschläge und liegt für Erben nahe. Besonders betroffen sind ältere Stücke, die vor dem neuen KI-Feld gesichert wurden.
- Bremse: Die Anweisung verbietet der KI Verkaufsrat, wenn sie das Stück selbst als heikel meldet, ausdrücklich auch in der Antwort. Ob sie das zuverlässig tut, ist nicht geprüft.
- **Dazu geht eine Meldung verloren:** Die KI schickt mit jeder Antwort auch `clarify_before_sale` zurück. Die App wirft das Feld weg (AskSheet, `send()`). Die KI kann also in der Antwort „erst bei der Behörde fragen“ schreiben, und direkt daneben steht weiter der Anzeigentext.
- Lösung: `VerkaufHinweis()` fest ins Fragen-Blatt, über das Eingabefeld oder unter jede Antwort. Und eine neue Gruppe aus der Antwort beim Stück ergänzen, dann erscheint der Hinweis dort von selbst.
- Test: Antwort mit `weapon` zu einem Stück ohne Hinweis; danach ist `Klaerung.fuer(find)` nicht leer.

## 4. Aufheben, k2 bis k5, alte Daten

| Punkt | Ergebnis |
|---|---|
| Aufheben | bestanden. „Trifft nicht zu“ oder „Habe nachgefragt“, auch vor dem Sichern; die Antwort wandert ins Stück. Verkaufswege, Anzeige und Kaufrat kommen zurück, klein bleibt „Hinweis aufgehoben“ mit „Zurücknehmen“ |
| Wiederkommen | bestanden mit Rest k2. Eine neue Gruppe bringt den Hinweis zurück, die alte bleibt aufgehoben |
| Nach dem Aufheben kein falsches „behalten“ | bestanden, „nennt für dieses Stück keinen Verkaufsweg“ |
| k2 Andere Benutzerinhalte | bestanden, Datei gelesen |
| k3 Auktionshaus | bestanden, auch der Gutachter-Hinweis bei Möbeln |
| k4 Personen in der Sicherung | bestanden, werden gezählt |
| k5 Währung beim Möbel-Beispiel | bestanden |
| Alte Daten | bestanden (gelesen). Neues Feld mit leerem Startwert, in alten Sicherungen darf es fehlen |

## 5. Neue kleine Mängel

| Nr. | Ablauf | Lösung und Test |
|---|---|---|
| k1 | Im frischen Ergebnis öffnen die eBay-Zeile und der Menüpunkt die Verkäufe ohne den Satz. Er steht drei Zeilen tiefer im zugeklappten „So verkaufen“. Es ist ein Preisvergleich, kein Verkaufsrat | Satz unter die eBay-Zeile setzen |
| k2 | Aufgehoben bleibt aufgehoben, auch wenn „Neu einschätzen“ oder eine eigene Angabe dieselbe Gruppe neu belegt. Beispiel: „Trifft nicht zu“ beim Schildpatt-Imitat, später „Griff aus Elfenbein“ eingetragen: kein Hinweis. Selten | Bei neuer Einschätzung und geänderten Angaben die Antwort „Trifft nicht zu“ löschen. Test |
| k3 | „Bronze-Lampe im römischen Stil“ und „Ikone der Popkultur“ lösen den Hinweis aus. Mit einem Tipp aufhebbar | „im Stil“ ausnehmen |
| k4 | Die neun übersehenen Beispiele aus Abschnitt 2 | Wörter ergänzen, ohne Eile |

## 6. Tests, Sprachen, Oberfläche

- Geänderte alte Erwartungen: Datenschutz-Datei (drei statt zwei Angaben), Leitfaden (fünf statt vier Abschnitte), beschädigte Sicherung (Personen zählen mit), vier statt drei Gruppen im Proxy. Alle strenger oder passend, keine abgeschwächt, keiner entfernt.
- Proxy-Tests selbst ausgeführt: 97, 0 rot. `check_strings.py`: „Übersetzungen OK“.
- Neue Texte in 8 Sprachen gelesen: Sinn stimmt, nirgends „erlaubt“ oder „verboten“.
- Ansichten gelesen, alle Aufrufe passen zu den neuen Angaben, kein Typfehler gefunden. Alle Swift-Dateien ohne Schreibfehler eingelesen.
- Kern unverändert. **Verlorene Funktionen:** keine.

## 7. Vor dem Hochladen, nicht prüfbar

- Lauf 52206619331 muss grün sein, sonst gilt dieses Urteil nicht. Der Prüfzweig hat denselben App-Stand (Unterschied nur Lauf-Dateien und App-Liste).
- Rezepte `antique` und `furniture` veröffentlichen, bevor die App hochgeht.
- In App Store Connect Geräte-Kennung und „Andere Benutzerinhalte“ angeben. Angaben zum Verantwortlichen fehlen weiter (Inhaber).
- Güte der KI bei heiklen Stücken, Übernahme vorhandener Daten auf einem iPhone, Kauf, Kamera.
- Wartet auf Fotos: Hinweis mit zwei Knöpfen (auch größte Schrift, längste Sprache), aufgehobener Hinweis, fester Satz an den sieben Stellen.

---

# 28.12., Funktion nach Runde 3

**Stand:** `02c5404ad95c3f095f703bd77d781a0397617484` gegen `c5e234a7fe6643650839294d470b90144b794b0d`. Nur M2, die vier kleinen Mängel und neue Fehler durch die Änderung.
**Urteil: Funktion bestanden, sobald der Bau grün ist.** Kein schwerer, kein mittlerer Mangel. Drei neue kleine. Lauf 52207606894: Übersetzungen und Proxy grün, „App bauen (Fundwert)“ wartet noch. Bisher ist kein Bau der Runden 1 bis 3 bestätigt.

## 1. Punkte aus Runde 2

| Punkt | Ergebnis |
|---|---|
| M2 Antworten auf Fragen | **behoben.** Der Satz steht unter jeder Antwort, auch bei alten (gelesen). Meldet die KI mit der Antwort eine neue Gruppe, kommt sie zum Stück und sperrt Verkaufsweg, Anzeigentext und Kaufrat (nachgerechnet und Test). Unbekannte Gruppen werden verworfen, der Rest der Einschätzung bleibt. Beim Teilen geht der Satz nicht mit: vertretbar. Dass der Satz im Blatt steht, prüft kein Test |
| k1 eBay | **behoben** an der Zeile. Der Menüpunkt trägt den Satz nicht, das ist vertretbar: reiner Preisvergleich |
| k2 Aufgehobenes | **behoben.** Neuer Beleg oder erneute Meldung nach „Neu einschätzen“ bringt den Hinweis zurück. 20.000 Zufallsfälle: 0 Fehler (Aufheben schließt immer, Notiz ohne Bezug ändert nichts, neue Gruppe öffnet) |
| k3 Fehlalarme | **behoben.** Echte Funde („Römische Öllampe“, „Römische Amphore im Stil der Kaiserzeit“, „Ikone, Christus Pantokrator“) werden weiter erkannt |
| k4 Wörter | **behoben.** 75 heikle: 0 übersehen. 67 harmlose: 0 Fehlalarme. 19 neue heikle: 5 übersehen (Fuchs, Nerz; vertretbar). 11 neue harmlose: 0. Die Wörter wurden nach diesen Listen ergänzt, das belegt nichts über andere Stücke |

## 2. Kommt der aufgehobene Hinweis lästig oft wieder?

**Nein.** Buchstabe für Buchstabe durchgespielt, Elfenbeinfigur, bei beiden Antworten gleich:

| Eingabe nach dem Aufheben | Hinweis |
|---|---|
| „Von Oma geerbt, steht im Flur“, „Behörde sagt, Verkauf ist erlaubt“, „Kein Elfenbein, ist Knochen“ | bleibt weg |
| „Elfenbein laut Behörde ok, Bescheid liegt bei“ | kommt einmal wieder |
| Danach „Elfenbein“ noch mehrmals in derselben Notiz | bleibt nach einem weiteren Tipp weg |
| Umbenannt in „Omas Figur“ | bleibt weg |
| Umbenannt in „Omas Elfenbeinfigur“ | kommt einmal wieder |
| „Neu einschätzen“, KI meldet die Gruppe wieder | kommt jedes Mal wieder, auch nach „Habe nachgefragt“. Vertretbar, weil selten und ein Tipp |

## 3. Neue kleine Mängel

| Nr. | Ablauf und Häufigkeit | Lösung und Test |
|---|---|---|
| k1 | Nach „Habe nachgefragt“ schreibt jemand die Auskunft auf („Elfenbein laut Behörde ok“) oder nennt das Stück „Omas Elfenbeinfigur“: Der Hinweis kommt zurück, obwohl nichts Neues bekannt ist. Gelegentlich, ein Tipp, kein Schaden | Nach „Habe nachgefragt“ zählt ein Wort, das schon Beleg war, in Notiz und Name nicht noch einmal. Test mit diesen beiden Eingaben |
| k2 | Der Hinweis erscheint schon beim Tippen, sobald das Wort dasteht; bei „Elfenbein-Imitat“ blitzt er auf und verschwindet. Er steht oben auf der Seite, das Notizfeld darunter kann dabei wegrutschen (auf dem Gerät nicht gesehen). Selten | Notiz erst nach dem Verlassen des Feldes auswerten |
| k3 | Neue Fehlalarme durch die Wörter „van luipaard“, „van jaguar“ und „ss abzeichen“: „Bronzen beeld van luipaard“, „Motorkapmascotte van Jaguar“, „SS Abzeichen Dampfer“. Selten, ein Tipp | „van luipaard/jaguar“ nur zusammen mit „bont“, „jas“, „vel“ zählen. „SS“ so lassen |

## 4. Ansichten, Tests, Rest

- Ansichten gelesen: Alle Aufrufe passen zur neuen Form (`KlaerungBlock` mit Befunden oder Gruppen, Ergebnis, Stück, Möbel, Katalogblatt, Bildschirmfoto-Modus). Kein Typfehler gefunden. `Klaerung.swift` mit Ersatzteilen übersetzt, alle Swift-Dateien der App ohne Schreibfehler eingelesen. Das ersetzt den Bau nicht.
- Aufheben vor dem Sichern wandert richtig mit, bei Fundstück und Möbel (gelesen).
- Tests: zwei neue, zwei Beispiellisten erweitert, eine Zeile an die neue Form angepasst. Keiner entfernt oder abgeschwächt. Selbst ausgeführt: Proxy 97, 0 rot; `check_strings.py` „Übersetzungen OK“.
- Kern, Proxy und Texte unverändert. **Verlorene Funktionen:** keine.

## 5. Vor dem Hochladen, nicht prüfbar

- Lauf 52207606894 muss grün sein, sonst gilt dieses Urteil nicht. Der Prüfzweig (`a7bccde50255432536817d156e92f9a205042944`) hat denselben App-Stand, Unterschied nur Lauf-Dateien und App-Liste.
- Rezepte `antique` und `furniture` vorher veröffentlichen; ohne sie meldet die KI auch in Antworten nichts. Übrige Punkte wie nach Runde 2.
- Wartet auf Fotos: Fragen-Blatt mit Satz unter der Antwort, Satz unter der eBay-Zeile, dazu alles aus Runde 2.

---

# 28.12., Funktion nach Runde 4 (Gestaltung)

**Stand:** `e95976264abad03e4a7c2c7fdb7a3d62ac82b99e` gegen `02c5404ad95c3f095f703bd77d781a0397617484`.
**Urteil: Funktion am Quelltext bestanden.** Schwer 0, mittel 0, klein 3 neu. Es gilt erst ganz, wenn der Bau grün ist: Kein Bau der Runden 1 bis 4 ist bisher bestätigt, keine Oberfläche wurde gesehen.
**Läufe (nur angesehen):** 52270887255: Übersetzungen und Proxy grün, „App bauen (Fundwert)“ wartet. 52270899858: „App für Fotos bauen“ wartet.

## 1. Fester Warnhinweis (E2, E5)

**Steht weiter bei jedem Verkaufsweg.** Gleiche acht Stellen wie vorher, keine entfernt:

| Verkaufsweg | Fester Satz |
|---|---|
| Ergebnis, „So verkaufen“ | als Erstes nach dem Aufklappen, vor dem Rat |
| Ergebnis, Zeile zu verkauften Stücken | direkt darunter; Zeile und Satz erscheinen nur zusammen |
| Stück, „Verkaufte Stücke“; Anzeigen- und Anfragetext; vollständige Einschätzung | unverändert |
| Antwort auf eine Frage; Möbel: Verkaufswege und Anzeigentext | unverändert |

Kürzer und zugeklappt ist nur der **auffällige Hinweis** bei erkannten Stücken (Elfenbein, Artenschutz, Waffen, Kulturgut), und nur im frischen Ergebnis und am Stand:

- Zugeklappt stehen Titel, Gruppe und der ganze Satz „Bitte frage vor einem Verkauf bei der zuständigen Behörde nach …“ da. Zugeklappt fehlen nur Einzelheiten, Leitfaden und die beiden Antworten.
- **Die Sperre bleibt:** kein Verkaufsrat, keine Verkäufe, kein Anzeigentext, kein Kaufrat, bis jemand antwortet. Die Antworten liegen jetzt hinter einem Tipp mehr, das schützt eher.
- Im gesicherten Stück und bei Möbeln steht er offen. Bei sehr großer Schrift auch im Ergebnis. Am Stand sagt zusätzlich das Urteil „Vor dem Verkauf klären“.
- **Übersehen?** Wird das Stück erkannt, kommt man nicht am Hinweis vorbei an einen Verkaufsweg. Wird es nicht erkannt, bleibt der feste Satz am Verkaufsweg. Ausnahme wie bisher: der Menüpunkt „…“ zu den verkauften Stücken (Preisvergleich, vertretbar, siehe Runde 3).

## 2. Möbel mit eigenem Wert (E6)

| Frage | Ergebnis |
|---|---|
| Alte Daten | neues Feld mit Startwert 0, wie bei früheren Feldern (gelesen; auf einem iPhone nicht geprüft) |
| Alte Sicherungen | lesbar: Feld darf fehlen und wird 0. Neue Sicherung enthält es |
| Rechnung | richtig: eigener Wert vor Schätzung in Aufteilung, Summe, Brett, Liste und Tabelle; „unklar“ entfällt damit. Löschen bringt die Schätzung zurück |
| Fehlender Wert | kein Ausgleichsbetrag, weder auf dem Bildschirm noch im geteilten Text; „Wert fehlt“ und Knopf zum Eintragen. Nicht zugeteilte Stücke sperren nicht |
| Fremde Währung | zählt nicht mit, wird genannt, sperrt nicht. Nicht umgerechnet, nirgends vermischt |

## 3. Preisspannen (E1)

**Bestanden.** Mit dem echten Quelltext gerechnet: 8 Sprachen, 8 Währungen, dazu 0 und Millionen. 120 Vergleiche mit der Schreibweise des Systems: 0 Abweichungen. Beispiele: „150–400 €“ (de, es, fr, it, pl, pt), „€150–400“ (en), „€ 150–400“ (nl), „CHF 150–400“ (en), „150–400 US$“ (pt). Keine Stelle der App nutzt noch die alte Spanne des Kerns.

## 4. Eigener Seitenwechsel (E7)

- **Zustand:** Geöffnete Seiten bleiben stehen, mit Schiebestand und geöffnetem Stück. Jede Seite hat ihren eigenen Stapel, „Zurück“ bleibt.
- **Nichts verloren durch das Stehenbleiben:** Beim Erscheinen führen die vier Seiten nur Schritte für Bildschirmfotos aus.
- **VoiceOver:** verdeckte Seiten sind ausgeblendet und nicht antippbar; die Leiste nennt Name und Auswahl wie vorher.
- **Links aus Mitteilungen:** Es gab und gibt keine. Ein Tipp auf die Erinnerung öffnet nur die App.
- Sprünge nach dem Sichern (Start, Sammlung Möbel) laufen weiter über dieselbe Auswahl.

## 5. Tests und Klein 1 bis 3

- **Drei angepasste ältere Tests (zwei zum Aufteilen in `NachpruefungTests`, einer in `PreisbrettTests`): berechtigt.** Beim Aufteilen ist die neue Erwartung strenger (gar kein Ausgleich statt „noch kein Ausgleich nötig“). Der Spannen-Test verglich mit der fehlerhaften Kern-Funktion; der neue Vergleich dort ist für sich schwach, der neue Test gegen das System ersetzt ihn vollwertig. Dazu passt der geänderte Text „Wert fehlt“ in einem weiteren Test. Kein Test entfernt.
- **Klein 1 behoben:** „Elfenbein laut Behörde ok“ und „Omas Elfenbeinfigur“ bringen den Hinweis nach „Habe nachgefragt“ nicht zurück, „Schildpatt“ schon. 1.500 Zufallsfälle: 0 Fehler.
- **Klein 2 behoben (gelesen):** Notizen gelten beim Verlassen des Felds, beim Schließen der Seite, beim Seitenwechsel und im Hintergrund.
- **Klein 3 behoben:** Leopardenfigur und Jaguar-Maskottchen frei. Listen neu gerechnet: 75 heikle 0 übersehen, 67 harmlose 0 Fehlalarme, 19 heikle 5 übersehen (Fuchs, Nerz), 11 harmlose 0. „SS Abzeichen Dampfer“ bleibt Fehlalarm, wie in Runde 3 empfohlen.

## 6. Neue kleine Mängel

| Nr. | Ablauf und Häufigkeit | Lösung und Test |
|---|---|---|
| k1 | Möbel mit unklarem Wert, 240 € eingetragen: Liste, Aufteilung und Tabelle zeigen 240 €, die Seite des Möbels oben weiter groß die Schätzung und „unklar“. Der eigene Wert steht nur in einer Zeile darunter. Gelegentlich, verwirrend, nichts falsch gerechnet | Eigenen Wert oben zeigen, wie bei Fundstücken. Test: Kopf des Möbels mit eigenem Wert |
| k2 | „Wert eintragen“ nennt keine Währung. Wurde das Stück in Franken geschätzt und der Rest in Euro, gilt die Eingabe als Franken und zählt danach nicht mit. Selten | Währung ins Eingabefeld schreiben |
| k3 | „Mantel van luipaard“, „Tas van jaguar“ und „Vel van een luipaard“ lösen nichts mehr oder nichts aus. Selten, der feste Satz bleibt | „mantel“ und „tas“ zu den Fellwörtern, „van een“ mitzählen |

## 7. Typfehler und Rest

- Alle Swift-Dateien ohne Schreibfehler eingelesen. Neue Muster einzeln übersetzt: privater Zustand mit Startwert neben Angaben von außen, Liste der Reiter, Spannen-Test, Wortliste. Geänderte Aufrufe und Hauptstrang-Bindung (`@MainActor`) gelesen: kein Fehler gefunden. Das ersetzt den Bau nicht.
- Zustimmung: Dienst, Speicherung, beide Datenschutz-Links, Ablehnen und Reihenfolge zur Bezahlseite wie im Kern. Cloudflare, Training und die mitgeschickte Antwort zur Lage stehen hinter „Mehr dazu“.
- `check_strings.py` „Übersetzungen OK“, neue Texte in 8 Sprachen gelesen. Kern und Proxy unverändert. **Verlorene Funktionen:** keine. Der Punkt „auf dem Foto sichtbar“ je Merkmal ist mit E4 bewusst entfallen.

## 8. Nicht prüfbar

- Bau und die acht neuen Tests, die einen Mac brauchen (alle Höhentests, leere Leiste).
- Am Gerät ansehen: Bleibt das Notizfeld über der Tastatur sichtbar, seit der Seitenwechsel ein eigener ist? Reagiert eine noch ausgeblendete Zeile im Ergebnis auf Tippen?
- Wartet auf Fotos: zugeklappter Hinweis im Ergebnis und am Stand (auch kleines iPhone, längste Sprache), Zustimmung, Aufteilen mit „Wert fehlt“, Merkmale.
- Vor dem Hochladen wie bisher: Rezepte `antique` und `furniture` veröffentlichen, App Store Connect ergänzen.
