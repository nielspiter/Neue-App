# MedizinWissen (TintaTempo): Prüfung der Funktion am Quelltext, 28.12.

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Kein iPhone, kein Mac. Unter Linux nachgerechnet: Wiederholung, Lernplan, Streifen-Suche, Schwärzung, Karte ändern (Originaldateien; SwiftData, Texterkennung und Oberfläche durch einfache Platzhalter ersetzt).

| Stand | Commit | Beleg |
|---|---|---|
| Letzter grüner Prüflauf bei GitHub | `e44db689c` (18.12.) | Lauf 50254702455; TestFlight zuletzt `38bdd2594` (20.12., 8 Tests) |
| Letzter Stand mit grünen Tests laut Commit-Text | `9f200f6cc` (26.12., 02:33) | „49 Tests grün“, kein Lauf dazu |
| Geprüft | `c6dc4be75` (26.12., 17:49) | sechs Commits später, **kein Prüflauf**; 59 Tests im Quelltext |

**Ist der eine neuere Commit vollständig?** Soweit ohne Mac prüfbar ja: alle Dateien syntaktisch fehlerfrei, neue Texte in 8 Sprachen, zwei Tests dazu, keiner entfernt. Übersetzt wurde er nie. Die Zahl „8 Tests“ in der Liste ist veraltet. Alle 8 alten Tests sind noch da.

Pfade ohne Ordner liegen unter `Apps/MedizinWissen/Sources/` oder `Sources/Views/`.

**Urteil: noch nicht bestanden.** Wiederholung, Prüfungstermin und Verdecken der gerade gefragten Antwort sind solide. Aber die Schwärzung überdeckt gewöhnlichen Lernstoff (N1, schwer). Dazu sechs mittlere Mängel, drei davon vor dem Hochladen zu erledigen (N5 bis N7).

## 1. Geprüfte Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| KI-Regeln: nur Skriptinhalt, Ergänzung gekennzeichnet, keine Diagnose, keine Dosis ohne Vorlage | bestanden in der Anweisung; Belege prüft die App nicht (N2) | proxy/src/recipes/medizinwissen.ts:47-57; Ergänzung immer „bitte prüfen“, dort :79 |
| Quelle und Zeile | halb: gefundene Stelle stimmt, nicht gefundene bleibt ohne Warnung | SourceFinder:63-80, N2 |
| Unsichere Karten erkennbar | bestanden: rot umrandet, Satz beim Lernen, Zeichen in der Liste, eigener Filter; fehlt nur im Anki-Export (K8) | ResultView:264-268, Shared SourceNote, DecksView:445, Practice:39 |
| Fragen zu eigenen Beschwerden, Patientendaten | bestanden: abgelehnt, ohne Karten, ohne Verbrauch | Rezept :48 und :71-74, Models:25-33, RootView:45-48 |
| Hinweis „Lernhilfe, keine Diagnose“ | bestanden | StartView:180, ResultView:237, Recipe:66 |
| Hinweis vor dem Senden: keine Patientendaten | bestanden (Zustimmung, Kamera-Tipp, Schwärzen mit Vorschau) | Recipe:96, 105, 109 |
| Hinweis auf fremde Unterlagen (Urheberrecht) | nicht bestanden | K1 |
| Abstände 1/3/7/14/30/60 Tage, Fehler zurück auf Anfang, unsicher bleibt stehen | bestanden, nachgerechnet | Repetition:8-44 |
| Vor dem Termin geübt: Plan bleibt, Fehler zählt | bestanden, nachgerechnet | Repetition:48-57 |
| Versäumte Tage | bestanden: 43 Tage zu spät und gewusst = nächste Stufe, älteste zuerst | nachgerechnet |
| Prüfung nah, heute, vorbei, verschoben, entfernt | bestanden: höchstens halbe Restzeit, mindestens ein Tag; nach der Prüfung normale Abstände; mehrfaches Umplanen ändert nichts | Repetition:36-73, Test vorhanden |
| Sommerzeit | bestanden, nachgerechnet | – |
| Mitternacht, Zeitzone | bestanden mit Rest K6 | – |
| Karte löschen, Skript löschen | bestanden: Karten und Fotos gehen mit, Auswahl in „Üben“ wird geleert; Rest K9 | Models:93, DecksView:393-402, PracticeView:52-56 |
| Karte ändern | nicht bestanden | N4 |
| Zählung gelernter Stellen | bestanden: gleiche Stelle zählt einmal; Rest K10 | Places:229-242, `testSpotsAreCountedOnce` |
| Streifen verdeckt die gefragte Antwort (Karte) | bestanden, auch zweite Einheit „(7,0 mmol/l)“; Rest K2 | Places:79-102, nachgerechnet |
| Streifen über anderen Antworten derselben Runde | nicht bestanden | N3 |
| Fallfrage: Lösung und Skriptstelle erst nach der Antwort | bestanden: vorher nur Buchstabe unter dem Streifen, in der Prüfung gar keiner | LearnView:222-226, ExamView:92 |
| Größte Schrift | bestanden am Quelltext: Streifen hängt am Foto, nicht an der Schrift | ScriptPage:325-330 |
| VoiceOver liest nichts vorher | bestanden: „Zeile in deinem Skript, die Antwort ist verdeckt“, Foto stumm, „Richtige Antwort“ ohne Buchstabe | LearnView:111-115, ScriptPage:311, 730-733 |
| Ohne Netz | bestanden: Fehlerseite, nichts verbraucht; Lernen geht offline | Kern AnalysisClient:168, ScanFlow |
| Ohne KI-Adresse | nicht bestanden | N5 |
| Gratis: 3 Fotos, 1 Prüfung, Lernen frei | bestanden: abgebrochene Prüfung und abgelehntes Foto verbrauchen nichts; Rest K11 | PracticeView:137-143, ExamView:173 |
| Prüfung auf Zeit | bestanden: fester Endzeitpunkt, Abgabe bei Ablauf, offene Fragen ändern den Lernstand nicht | ExamView:25, 38-40, 164-176 |
| 8 Sprachen | bestanden, `check_strings.py` ohne Fehler, 323 Texte je Sprache | – |
| Datenschutzseite | bestanden, nennt Foto, Ausbildungsrichtung, Thema, Kennung; Betreiber fehlt noch | docs/medizinwissen/privacy.html |
| C617.1 | nicht bestanden | N7 |
| Vermittler-Tests | 6 von 6 grün, hier ausgeführt | proxy/test/medizinwissen.test.ts |

## 2. Mängel

### N1, schwer: Die Schwärzung überdeckt gewöhnlichen Lernstoff
- **Häufigkeit:** bei fast jeder klinischen Seite und bei Biochemie.
- **Ablauf:** Jede Zeile, in der „patient“ vorkommt, wird auf der ganzen Seite bis zum rechten Rand schwarz. Nachgerechnet: „Patienten mit Niereninsuffizienz: Metformin kontraindiziert“ schwarz; „DNA zu mRNA im Zellkern“ schwarz („mrn“ steckt in „mRNA“); „Ergeb. der Blutgasanalyse“ schwarz („geb.“). Wer „So senden“ tippt, bekommt zu diesen Zeilen keine Karten. Auch das gespeicherte Skriptfoto bleibt geschwärzt, und eine von drei Gratis-Auswertungen ist weg.
- **Umgekehrt:** „Name: Erika Beispiel, 01.02.1950“ bleibt stehen, ebenso „paziente“, „paciente“, „pacjent“.
- **Milderung:** Die Balken sind vorher zu sehen und einzeln wegzutippen.
- **Ursache:** Recipe:109-112 (Wortliste, ganze Seite), Kern Redaction `rects` sucht Wortteile und schwärzt die ganze Zeile. Der Test im Kern kennt nur Formulare.
- **Lösung in der App:** nur eindeutige Felder mit Doppelpunkt oder Nummer („Patient:“, „Patientenname“, „Name:“, „geb. am“, „MRN:“, „Fallnr.“), je Sprache. Der Kern braucht dazu ganze Wörter statt Wortteile (Meldung an alle Apps mit Schwärzung). Bis dahin „patient“, „geb.“ und „mrn“ aus der Liste nehmen; Patientendaten lehnt die KI-Anweisung weiter ab, sie sind dann aber schon verschickt.
- **Test:** die drei Lernzeilen bleiben frei, „Patient: Erika Beispiel“ und „geb. am 01.02.1950“ werden schwarz.

### N2, mittel: Ein nicht gefundener Beleg gilt als sicher
- **Häufigkeit:** gelegentlich, dann aber fachlich heikel.
- **Ablauf:** Die KI liefert „1000 mg“ mit dem Zitat „Metformin Startdosis 1000 mg abends“, das auf dem Foto nicht steht, und nennt sich sicher. Die App findet die Stelle nicht, zeigt trotzdem das Zitat mit Marker und „Aus deinem Foto 1 · Zeile 4“, ohne „bitte prüfen“. Zweiter Fall: Im Skript steht „ab 6,5 %“, die Karte sagt „ab 7,5 %“. Der Streifen liegt richtig, eine Warnung fehlt. Beides nachgerechnet.
- **Ursache:** Models:215 und :230 richten sich nur nach der Selbstauskunft der KI. Das Ergebnis der Suche auf dem iPhone (Places:193-204) fließt nicht ein.
- **Dazu:** Fachbegriffe haben weder Quelle noch Kennzeichen (Rezept :42, DecksView:357-364). Begründungen falscher Antworten stehen meist nicht im Skript, tragen aber dieselbe Quelle.
- **Lösung:** nach der Suche „bitte prüfen“ setzen, wenn das Zitat fehlt, die Fotonummer nicht existiert oder eine Zahl der Antwort nicht in der zitierten Zeile steht. Das Zitat dann nicht als Fundstelle zeigen. Unter die Fachbegriffe „von der KI erklärt, bitte prüfen“.
- **Test:** die beiden Beispiele oben, dazu eine richtige Karte ohne Warnung.

### N3, mittel: Antworten, die in der Runde noch kommen, stehen offen auf der Seite
- **Häufigkeit:** oft, bei „Ganzes Skript lernen“, „Weiter üben“, „Üben“ und nach jedem „Nochmal“.
- **Ablauf A:** „Ganzes Skript lernen“, nichts ist fällig. Verdeckt ist nur die gefragte Stelle, alle anderen im Ausschnitt sind lesbar, obwohl sie gleich gefragt werden.
- **Ablauf B:** „Nochmal“ setzt den Termin auf in zehn Minuten. Damit gilt die Stelle als gewusst und steht bei den nächsten Karten offen da, bevor sie „gleich“ wiederkommt. Beides nachgerechnet.
- **Ursache:** LearnView:168-174 verdeckt nur, was heute fällig ist (Places:247-254), nicht, was in der Runde noch folgt. Der Kommentar in LearnView:161 verspricht es anders.
- **Lösung:** alle Stellen der Karten ab `index + 1` in `queue` grau verdecken, zusätzlich zu den fälligen.
- **Test:** Runde aus drei nicht fälligen Karten einer Seite: zwei grau. Nach „Nochmal“ bleibt die erste grau.

### N4, mittel: Nach dem Ändern einer Antwort liegt der Streifen falsch
- **Häufigkeit:** immer, wenn jemand eine falsche Antwort berichtigt.
- **Ablauf:** Zeile „Hypothyreose: TSH erhöht, fT4 erniedrigt“, Karte „Wie ist TSH?“, Antwort falsch „Erniedrigt.“. Nach dem Berichtigen auf „Erhöht.“ liegt der Streifen weiter über „erniedrigt“, die richtige Antwort ist lesbar. Nachgerechnet. Ebenso, wenn bei einer Fallfrage ein anderer Buchstabe richtig wird; dort bleibt auch die alte Begründung stehen.
- **Ursache:** `CardFields.write` (Practice:127-150) lässt Stelle und `placeSearched` unverändert.
- **Lösung:** bei geänderter Frage, Antwort oder Lösung die Stelle neu suchen, im Ergebnis sofort, bei gespeicherten Karten über `PlaceSearch`.
- **Test:** das Beispiel oben; reine Änderung der Fallbeschreibung ohne neuen Treffer behält die Zeile.

### N5, mittel, vor dem Hochladen: Ohne KI-Adresse erscheint das Beispiel zum eigenen Foto
- **Ablauf:** eigenes Skript fotografieren, schwärzen, „auswerten“: Es erscheint das Diabetes-Beispiel samt fremdem Foto, lässt sich als eigenes Skript speichern und verbraucht eine Gratis-Auswertung. Es ist als „Beispiel mit einem erfundenen Skript“ beschriftet.
- **Ursache:** MedizinWissenApp:19, Kern AnalysisClient `isDemo`, ScanFlow:678.
- **Lösung:** in echten Bauten kein `demoResult`, stattdessen „Zurzeit nicht möglich, es wurde nichts verschickt“. Der Knopf „Erst mit einem Beispiel ausprobieren“ bleibt, er kostet nichts.
- **Test:** ohne Adresse kein Ergebnis, Zähler unverändert.

### N6, mittel, vor dem Hochladen: Auf dem Sammelzweig liegt die alte KI-Anweisung
- `870de4ef4` (hebc7k, von dort wird veröffentlicht) hat Fassung 1, die App erwartet Fassung 2.
- **Folge:** Fallfragen kommen ohne Zitat, also ohne Skriptstelle und Streifen. Die Dosis-Regel fehlt. „Thema oder Prüfung“ wird ignoriert. Karten entstehen in der Sprache der App statt des Skripts. Begründungen dürfen „Antwort B“ sagen, obwohl die App die Antworten mischt.
- **Lösung:** Fassung 2 auf den Sammelzweig und veröffentlichen, mit `ki-dienst-pruefen.yml` nachsehen. Was gerade wirklich läuft, war hier nicht prüfbar.

### N7, mittel, vor dem Hochladen: Pflichtangabe C617.1 fehlt
- `Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1, der Kern liest aber Dateizeiten (AI/ResultCache `load`, `prune`).
- **Lösung:** Dateizeiten mit C617.1 eintragen. **Test:** beide Gründe stehen in der gebauten App.

### Kleine Mängel
- **K1** Kein Hinweis auf fremde Unterlagen. Ein Satz bei der Zustimmung reicht: „Nur Unterlagen, die du dafür verwenden darfst.“
- **K2** Nennt die KI ein anderes Wort als das Skript, bleibt der Rest offen: Antwort „Fieber, Husten und Dyspnoe“, Zeile „Fieber, Husten, Atemnot“, „Atemnot“ ist lesbar. Lösung: bei Aufzählungen bis zum letzten Glied verdecken.
- **K3** Beim Speichern in ein vorhandenes Skript geht der Hinweis der KI („im Lehrbuch prüfen“) verloren (Models:202-235).
- **K4** Eine Fotonummer über der Zahl der Fotos wird übernommen (Karte zeigt auf Foto 4 von 2) und kann später auf ein fremdes Foto zeigen. Mit N2 lösen.
- **K5** „Termine ändern sich nur, wenn du etwas nicht wusstest“ unter „Üben“ stimmt nicht für neue und fällige Karten: Gewusst verschiebt auch sie.
- **K6** Um 23:59 gelernt ist eine Minute später wieder fällig. Auf Reisen verschiebt sich der Tageswechsel (in New York schon ab 18 Uhr). Lösung: Tageswechsel um 4 Uhr, Termin als Kalendertag.
- **K7** Im Lernplan wandert „Stoff sammeln“ mit: am 14.12. „bis 13.02.“, am 01.03. „bis 11.03.“. „Wiederholen“ beginnt so erst zwei Wochen vor der Prüfung. Lösung: Beginn des Plans merken.
- **K8** Der Anki-Export nennt weder „bitte prüfen“ noch „steht nicht in deinem Skript“.
- **K9** Nach „Skript löschen“ bleibt der Text der Auswertung bis zu 14 Tage im Zwischenspeicher des Kerns. „Alle Daten löschen“ leert ihn.
- **K10** Der Titel nennt Fragen („5 Fragen für heute“), die Kachel Stellen („4 fällig“). „5 von 8 gleich gewusst“ zählt Karten, der Satz darunter Stellen.
- **K11** „Alle Daten löschen“ macht die Gratis-Prüfung wieder frei (ProfileScreen:294).
- **K12** Eine laufende Prüfung und ein ungespeichertes Ergebnis sind weg, wenn iOS die App beendet; das Ergebnis ist dann schon gezählt.
- **K13** Das Datenblatt in `marke/APPSTORE_TEXTE.md` nennt die Ausbildungsrichtung nicht, die Datenschutzseite schon.
- **K14** Beim Lernen holt Doppeltippen mit VoiceOver eine ausgeschlossene Antwort nicht zurück, in der Prüfung schon (LearnView:322, ExamView:125).

## 3. Tests: Wo fehlen die wichtigsten?
Vorhanden sind 59, viele davon zu Ausschnitt und Streifen. Nichts abgeschwächt oder entfernt. Es fehlen, nach Wichtigkeit:
1. Schwärzung mit der Wortliste der App an echten Skriptzeilen (N1).
2. Beleg nicht gefunden oder Zahl abweichend ergibt „bitte prüfen“ (N2).
3. Lernrunde: noch kommende Stellen verdeckt, auch nach „Nochmal“ (N3). Die Runde selbst hat gar keinen Test.
4. Karte ändern: Stelle und Begründung (N4).
5. Ohne KI-Adresse: kein Beispiel, kein Verbrauch (N5).
6. Einzelnes Skript löschen: Karten und Fotos weg, andere Skripte bleiben. Geprüft ist nur „alles löschen“.
7. Prüfung abgeben: Lernstand, offene Fragen, Gratis-Zähler, Ablauf der Zeit.
8. Prüfung heute und vorbei, versäumte Tage, Mitternacht, Sommerzeit, Zeitzone.
9. VoiceOver-Texte vor dem Aufdecken enthalten die Antwort nicht.

## 4. Verlorene Funktionen
Keine gegenüber `38bdd2594` gefunden.

## 5. Nicht prüfbar
Übersetzen des Stands und die 59 Tests, Trefferquote der Texterkennung auf echten, schiefen und handschriftlichen Seiten, Güte der KI-Karten, veröffentlichte KI-Anweisung, Käufe, Mitteilungen, Löschen in SwiftData am Gerät.
**Wartet auf Fotos:** Lernkarte und Fallfrage vor und nach dem Aufdecken in größter Schrift, hell und dunkel; Schwärzen einer klinischen Seite; Ergebnis mit „bitte prüfen“; Runde mit mehreren Stellen auf einer Seite.
