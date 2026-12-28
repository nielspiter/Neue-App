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

# 28.12., Funktion nach Lauf 1
Stand `514e5c1a890ba1d60c79b9da20ea0da16d73ab8e` gegen `c6dc4be75f26ff5cb1b8dbd7c3536d0e8c9e226d`. Eigener Arbeitsbaum, inzwischen entfernt. Gelesen, unter Linux nachgerechnet (Attrappen statt SwiftData), nicht mit Xcode gebaut.

**Urteil: Funktion der App bestanden, kein schwerer und kein mittlerer Mangel in der App.** Offen bleiben die Rückfrage vor dem Entfernen eines Balkens (kommt aus dem Kern, hier nicht gezählt) und N6 als Bedingung vor dem Hochladen.
**Kern-Commit `d582369ad`: so nicht in Rotstift übernehmen (mittel, siehe R1).** Für Briefklar nur kleine Lücken.

## 1. Mängel aus der ersten Prüfung
| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Schwärzung | behoben bis auf Kleines (M1, M2) und die Rückfrage | eigene Zeilen, Abschnitt 2 |
| N2 Beleg | behoben, Rest klein (M3) | `Evidence.swift:8-21`, `Places.swift` `locate`: erfundenes Zitat, 7,5 statt 6,5 %, Foto 3 von 1 werden „bitte prüfen“; kein Treffer heißt „Auf deinem Foto nicht gefunden“; Begriffe tragen „Von der KI erklärt, bitte prüfen“ |
| N3 Runde | behoben | `Deck.resting`, nachgerechnet: drei nicht fällige Stellen, erste „Nochmal“: grau 2, 2, 1, 0; auch im Quellenblatt und in VoiceOver |
| N4 Karte ändern | behoben | `CardFields.write`: Stelle wird gelöscht und neu gesucht, alte Begründung fällt weg |
| N5 ohne KI-Adresse | behoben | `AppRecipe.demoResult` ist im Verkaufsbau immer `nil`; `AnalysisClient.swift:111` wirft vor dem Senden, `ScanFlow.swift:678` (Zähler) wird nicht erreicht. Meldung stimmt |
| N6 KI-Anweisung | **offen** (vom Bauer so gemeldet) | Sammelzweig `870de4ef400432dcd8a17221da86944d56ae6c23` hat Version 1, die App braucht Version 2 |
| N7 C617.1 | behoben | `PrivacyInfo.xcprivacy`, Datei eingelesen: CA92.1 und C617.1 |
| K1, K5, K13 Texte | behoben | 8 Sprachen; Datenschutzseite nennt Ausbildungsrichtung und Sprache |
| K2 Aufzählung | behoben | „Fieber, Husten, Atemnot“ ganz verdeckt, auch über zwei Zeilen; englisches Beispiel ebenso |
| K3, K4 Hinweis, Fotonummer | behoben | nachgerechnet: Hinweis bleibt, Foto 3 wird 0 |
| K6 Lerntag | behoben | 23:59, 1:00, beide Zeitumstellungen, New York, Tokio, Auckland: fällig ab 4 Uhr am richtigen Kalendertag; „Nochmal“ auf die Minute |
| K7 Lernplan | behoben | Beginn 14.12., Prüfung 23.03.: „Stoff sammeln“ endet immer am 13.02. |
| K8, K9, K10, K11, K14 | behoben | gelesen: `AnkiExport.notes`, `StudyStore.delete` (Ordner stimmt mit `ResultCache.directory` überein), überall Fragen gezählt, `ownKeys`, `LearnView.press` |
| K12 Neustart | behoben, neuer kleiner Fehler (M4) | Ablage nachgerechnet, Wiederöffnen nur gelesen |

## 2. N1 mit eigenen Zeilen (vor Ansicht von Muster und Tests geschrieben)
| Satz | vorher | jetzt |
|---|---|---|
| 107 Skriptzeilen, 8 Sprachen: schwarz | 31 | 18 |
| 73 Patientenköpfe, 8 Sprachen: offen | 48 | 4 |

Die Skriptzeilen sind absichtlich nah an Feldwörtern gewählt; die Quote gilt nicht für ein übliches Skript.
Das Ziel „nichts Wichtiges schwarz, nichts offen“ ist also nicht ganz erreicht; der Bauer meldet mit seinen Zeilen 0 und 0.

**Name mit Datum ohne Feldwort: klein.** Vor dem Senden sieht der Mensch das ganze Foto mit allen Balken und den Satz „Bitte keine echten Patientenunterlagen. Erkannte Angaben sind überdeckt, prüfe den Rest selbst“. Balken lassen sich ziehen, „So geht es hinaus“ zeigt genau das gesendete Bild. Dazu kommen Zustimmung, Kamera-Tipp und Datenschutzseite. Die App verspricht nirgends Vollständigkeit.

## 3. Kern-Commit `d582369ad`, alt gegen neu
Frage: Wird ein Name, der bisher geschwärzt wurde, jetzt nicht mehr geschwärzt? **Ja.**

**R1 mittel, Rotstift (Stand `b048eff028d8029b7c593eab640aa8211eb1d86e`, eigene Wortliste):** Mehrzahl und zusammengesetzte Feldwörter fallen heraus.
- Jetzt offen: „Namen: Lena, Max“, „Vornamen: …“, „Names: …“, „Students: …“, „Apellidos: García“, „Alumnos: …“, „Alunos: …“, „Élèves : …“, „Prénoms : …“, „Leerlingen: …“; ohne Doppelpunkt „Familienname Beispiel“, „Schülername Lena“, „Surname Smith“, „Voornaam Daan“, „Achternaam Jansen“; auch das Feldwort allein („Apellidos“, „Achternaam“, „Schülername“), wenn der Name handschriftlich daneben steht und als eigene Zeile erkannt wird.
- Häufigkeit: Gruppenarbeit und gedruckte Namensfelder sind Alltag. Folge: Kindernamen gehen hinaus, wenn man die Vorschau nur durchwinkt.
- Der Rotstift-Test `Lauf6Tests.swift:238` merkt es nicht: Er sucht selbst mit `contains` statt über `Redaction.rects`.
- Lösung: Feldwort am Zeilenanfang auch als Wortende gelten lassen (`^\p{L}*wort(?!\p{L})`) und die Mehrzahlformen in `nameFields` und in Rotstifts Liste aufnehmen. Test: die Zeilen oben über `Redaction.rects`, alt schwarz = neu schwarz. Danach die Skriptzeilen von MedizinWissen erneut laufen lassen.
- Gewollt frei geworden: „Klassenarbeit Nr. 2“, „Klassenlehrer: …“, „Klassenstufe 7“. Steht der Name in derselben Zeile („Klassenarbeit Lena Beispiel 7b“), bleibt er jetzt auch lesbar.

**R2 klein, Briefklar (Stand `23295c1341d6656c698e01a908e08c0b9c82eb80`):** Kein Name betroffen. Offen werden Nummern: „Krankenversichertennummer (KVNR) A123…“, „… lautet A123…“, „… – A123…“, „Versichertennummern: …“, „Rentenversicherungsnummern 12“. Lösung: „krankenversichertennummer“ und Mehrzahl in die Liste, oder die Regel aus R1. In `letterFields` zusätzlich „Accountinhaber Erika Beispiel“, „Kundennummern 4711“, „Umsatzsteuernummer DE…“.

## 4. Kleine Mängel in der App
- **M1** Lernzeilen mit Feldwort und Doppelpunkt werden schwarz: „Patient: a 45-year-old man with chest pain“ (ebenso fr, es, it, pt, nl, pl), „Name: Diabetes mellitus Typ 1“, „Generic name: atorvastatin; brand name: Lipitor“, „Der Patient: Rechte und Pflichten“, dazu „Rudolf Virchow, geb. 1821“. Sichtbar und durch Antippen umkehrbar, sonst fehlen Karten zur Zeile. Lösung: „drug name“, „generic name“, „brand name“ ausnehmen; Feld nur am Zeilenanfang; nach „Patient:“ keine Schwärzung bei Artikel, Alter oder Kleinschreibung. „geb.“ mit bloßer Jahreszahl nicht.
- **M2** Offen bleiben „Geb.dat.: 12-03-1950“ (war vorher schwarz), „NHS No: …“, „Nº historia clínica: …“, „Anschrift: …“. Ohne Doppelpunkt sind „Patient Müller, Hans“, „Patientin Erika Beispiel“, „Patientendaten: …“, „Versichertennummer (KVNR): A123“, „Fallnummer/Station 4711“, „MRN-1234“ jetzt offen, früher schwarz. Klein aus denselben Gründen wie in Abschnitt 2. Lösung: Formen ergänzen; „patient“/„patientin“ am Zeilenanfang vor „Nachname, Vorname“ oder vor Alter/Datum zählen lassen.
- **M3** Belegprüfung vergleicht nur Zahlen. Skript „Kalium ist bei Addison erhöht“, Zitat und Antwort der KI „erniedrigt“: kein „bitte prüfen“, und das Quellenblatt zeigt den falschen Satz in Anführungszeichen (vier von fünf Wörtern reichen als Treffer). Das Foto daneben zeigt das Richtige. Selten, weil die KI wörtlich zitieren soll. Lösung: fehlt ein Inhaltswort des Zitats auf dem Foto, Wortlaut des Fotos zeigen und markieren. Umgekehrt markiert die App unnötig bei „3 Lappen“ gegen „drei Lappen“ und bei falsch gelesenem „CO₂“.
- **M4 neu** Prüfung abbrechen: `ExamView.swift` setzt `isFinished = true` vor dem Schließen, deshalb erscheint beim Herunterfahren kurz die Auswertung mit den Lösungen. Nur gelesen. Lösung: eigenes Kennzeichen „verworfen“ statt `isFinished`. Test: Kennzeichen, danach wird kein Stand mehr abgelegt.

## 5. Datenbank, Tests, Übersetzen
- **Alte Datenbank:** neue Felder `evidenceChecked` und `dueZone` haben Vorgaben, keine Umbenennung, keine neue Klasse, kein entferntes Feld. Nach Lesart ohne Verlust; mit einer echten alten Datei nicht geprüft, ein Test fehlt. Alte Karten ohne Zeitzone behalten ihren Termin. Schon als geprüft bestätigte alte Karten können einmal wieder „bitte prüfen“ tragen (vom Bauer genannt).
- **Tests:** drei neue Dateien, kein alter Test geändert oder entfernt. Es fehlen: alte Datenbank, ganzer Ablauf ohne KI-Adresse, Abbruch der Prüfung, Schwärzung mit den Listen von Rotstift und Briefklar.
- **Übersetzen:** `swiftc -parse` für alle Quellen und Tests ohne Fehler; Rechenteile unter Linux übersetzt. In den geänderten Ansichten beim Lesen kein Typfehler gefunden. `check_strings.py`: „Übersetzungen OK“. KI-Rezept unverändert gegenüber der ersten Prüfung.

## 6. Verlorene Funktionen
Keine gefunden.

## 7. Nicht prüfbar
Xcode-Bau und Testlauf, Texterkennung auf echten Seiten (die Schwärzung liest nur Deutsch und Englisch, andere Sprachen können Akzente verlieren), Wiederöffnen nach Beenden durch iOS, Umstellung einer echten alten Datenbank, veröffentlichte KI-Anweisung.
**Wartet auf Fotos:** Schwärzen mit neuem Hinweis in größter Schrift, Karte „Auf deinem Foto nicht gefunden“, Runde mit grauen Streifen, Fallfrage ohne Begründung.

# 28.12., Kern-Schwärzung und Rückfrage
Stand `650227aff6cbcef4a6a8123394bf800b4cadb5c6` gegen `514e5c1a890ba1d60c79b9da20ea0da16d73ab8e`. „Alt“ ist der Kern vor `d582369ad` (`c6dc4be75`). Unter Linux nachgerechnet, nicht mit Xcode gebaut. Alle Kopf- und Harmlos-Zeilen in Abschnitt 1 sind neu und vor Ansicht von Muster und Tests geschrieben; der Nachtrag entstand danach, um Lücken gezielt zu suchen.

## Empfehlung
| Kern-Commit | übernehmen? |
|---|---|
| `d582369ad` + `af0e80ddc` (Wortsuche) | **Nein, noch nicht.** Es bleiben Namen lesbar, die der alte Kern geschwärzt hat (S1, mittel). Kleine Ergänzung nötig, unten nachgerechnet. `d582369ad` allein nie übernehmen |
| `d378dc054` (Rückfrage) | **Ja** |
| `3632b5fb7` (nicht in die Sicherung) | **Ja**, geänderte Zeilen gleich `2937236bb` |

MedizinWissen selbst kann beide Such-Commits behalten: eigene Wortliste, siehe Abschnitt 4.

## 1. Wortsuche: alt gegen neu
| Zeilen | alt schwarz | neu schwarz | verloren |
|---|---|---|---|
| 117 Kopfzeilen, Rotstift-Liste | 109 | 102 | 7 |
| 71 Kopfzeilen, Briefklar-Liste | 38 | 36 | 2 |
| 71 Kopfzeilen, `letterFields` | 51 | 50 | 1 |
| 25 Kopfzeilen Nachtrag, Rotstift-Liste | 23 | 10 | 13 |
| 92 harmlose Aufgabenzeilen, Rotstift | 72 | 30 | keine neu schwarz |
| 50 harmlose Briefzeilen, Briefklar | 4 | 3 | keine neu schwarz |
| 50 harmlose Briefzeilen, `letterFields` | 16 | 11 | keine neu schwarz |

R1 der vorigen Runde ist damit zum größten Teil behoben („Namen: Lena, Max“, „Apellidos: García“, „Achternaam Jansen“, „Surname Smith“ sind wieder schwarz), und gewöhnlicher Text bleibt viel öfter lesbar.

**S1 mittel (Rotstift): Diese Namen bleiben jetzt lesbar:**
- „Zuname: Muster“, „Vor- und Zuname: Mia Muster“, „Vor-/Zuname: …“, „Zuname“ allein. Häufig auf deutschen und österreichischen Blättern. Ursache: Vor dem Feldwort werden mindestens drei Buchstaben verlangt (wegen „Update“), „Zu“ hat zwei.
- „Namen der Gruppe: Mia, Ben“, „Namen aller Gruppenmitglieder: …“, „Names of group members: …“.
- Klein geschriebene Einträge nach der Mehrzahl: „Namen lena, max“, „Leerlingen daan en eva“, „Alumnos ana y luis“, „Apellidos garcía“.
- „Klassenarbeit Nr. 1 Mia Muster 7b“, „Klassenarbeit von Mia Muster“, „Klassenbuch-Nr. 12 Mia Muster“. Nummern: „Schülernummer 4711“, „Schülernr. 12“, „Leerlingnummer 12345“.
- Der Mensch sieht das Blatt vorher; der Schaden entsteht, wenn er sich auf die Balken verlässt.

**Lösung (mit den Zeilen dieser und der vorigen Runde nachgerechnet, nicht mit Xcode):** „zuname“ in `nameFields`; dazu vier Muster in `announces`:
1. Mehrzahl am Zeilenanfang, dann höchstens 30 Zeichen bis zum Doppelpunkt.
2. Mehrzahl am Zeilenanfang, dann ein Wort und Komma oder „und/and/et/y/e/en/i“.
3. Feldwort als Wortanfang am Zeilenanfang, dann höchstens 12 Zeichen und zwei großgeschriebene Namen am Ende oder vor Komma, Klammer, Ziffer.
4. Feldwort + „nummer/nr/number“ + Ziffer.

Ergebnis bei Rotstift: 237 Kopfzeilen, 4 statt 25 verloren („Apellidos garcía“, „Classmate: Max“ und zwei zusammengeklebte: „NameLena“, „DatumLena“). Harmlose Zeilen 31 statt 30 schwarz. Test: die Zeilen oben fest in `testEveryHeaderCoveredBeforeStaysCovered`.

**S2 klein (Briefklar):** Kein Name betroffen, nur „Versichertennummern der Kinder A123, B456“, „Sozialversicherungsnummern der Kinder: 12, 13“ und zusammengeklebt „VersichertennummerA123456789“; in `letterFields` auch „Accountnummer 4711“, „IBANDE12 3456“.

**S3 klein, neu: Zeile unter einem alleinstehenden Feldwort.** Ist „Name:“ leer oder die Handschrift nicht erkannt, wird die kurze Zeile dicht darunter schwarz: Überschrift „Bruchrechnen“, „Die Eiszeit“, oder eine Rechnung „3+4=7“ unter „Datum:“. Bei größerem Abstand nicht. Im Brief mit Feldwörtern nebeneinander und Werten darunter wird rechts vom Geburtsdatum auch „120,00 Euro“ schwarz. Sichtbar und antippbar, dafür sind echte Namen in eigener Zeile jetzt verdeckt, die der alte Kern offen ließ. Lösung: Zeilen mit Rechenzeichen ausnehmen, Balken einer Zeile darunter nur so breit wie die Zeile selbst.

**S4 klein: Tempo.** MedizinWissen hat jetzt 7316 Stichwörter; 50 Zeilen brauchen unter Linux 1,3 s, die alte Suche mit derselben Liste 0,4 s. Bei vier dichten Seiten wartet man spürbar vor dem Senden (am iPhone nicht gemessen). Rotstift: 0,04 s für 200 Zeilen. Lösung: `line.lowercased()` einmal je Zeile statt je Stichwort.

## 2. Rückfrage `d378dc054`
- **Andere Apps unverändert: bestanden (gelesen).** Neuer Parameter mit Vorgabe `nil`, alte Aufrufe übersetzen weiter; ohne Vorgabe ist `asksBeforeRemoving` immer `false`, Antippen und „Rückgängig“ entfernen sofort wie bisher. Nur MedizinWissen setzt die Rückfrage. `RedactionView` erscheint nur bei Apps mit `redaction` (`ScanFlow.swift:561`).
- **Knopf: bestanden (gelesen).** Antippen und „Rückgängig“ gehen denselben Weg; selbst gezogene Balken verschwinden sofort. Der Knopf arbeitet mit dem übergebenen Wert, nicht mit dem beim Schließen geleerten Zustand.
- **Zwei Seiten: bestanden (gelesen).** Seite und Balken werden zusammen gemerkt, erkannte Balken je Seite; entfernt wird auf der richtigen Seite.
- **VoiceOver:** Balken behalten Namen und Hinweis, Doppeltippen führt zur selben Rückfrage, Frage und Knopf sind gewöhnlicher Text. Am Gerät nicht prüfbar. Klein, schon vorher so: Der Balken wird nicht als Taste angesagt.
- Texte in 8 Sprachen vorhanden und ehrlich („Dann werden sie mitgeschickt“). **Der Rest von N1 ist damit erledigt.**

## 3. Sicherung `3632b5fb7`
Geänderte Zeilen Zeichen für Zeichen gleich mit `2937236bb8a0cabc16895ff62481c88ee0a48842`. Die App nimmt zusätzlich ihren eigenen Ordner für Angefangenes aus.

## 4. App: M1 bis M4
| Punkt | Ergebnis |
|---|---|
| M1 | „geb. 1821“ bleibt lesbar; 17 statt 18 von 107 Skriptzeilen schwarz. Rest („Generic name: …“, „Patient: a 45-year-old man“) als vorsichtige Seite entschieden, nicht gezählt |
| M2 | behoben: „Geb.dat.:“, „NHS No:“, „Anschrift:“, „Patient Müller, Hans“, „Versichertennummer (KVNR)“, „MRN-1234“. Von 90 Köpfen offen: 6 („Patienten-Name Erika Beispiel“, „Patientenaufkleber …“, „Patienteninformation …“, „Geburtsdatum/-ort 01.02.1950“, zwei mit Lesefehler). Klein |
| M3 | behoben für ein fehlendes Wort („erniedrigt“ statt „erhöht“: markiert, Wortlaut des Fotos), „3/drei“ und „CO₂“. Klein bleibt: vertauschte Wörter („TSH erniedrigt, fT4 erhöht“ statt umgekehrt) fallen nicht auf; ein einziges falsch gelesenes Wort im Zitat führt jetzt zu „bitte prüfen“ |
| M4 | behoben (gelesen): eigenes Kennzeichen `isDiscarded`, keine Auswertung beim Schließen, kein Stand abgelegt; Test ergänzt |

Kein alter Test entfernt oder abgeschwächt. `check_strings.py`: „Übersetzungen OK“. Schreibprüfung der Quellen und Tests ohne Fehler. Keine verlorene Funktion gefunden.

## 5. Prüflauf 52205177022
Beim Abschluss **noch ohne Ergebnis**: Übersetzungen und Proxy bestanden; Kern-Tests und App-Bau warten auf einen Mac-Rechner. Der Lauf baut `0fa8d85529bb8b506224178eca1b52f8d6496004`, das sich von diesem Stand nur in `ci.yml`, `screenshots.yml` und `aktive_apps.txt` unterscheidet. Auch das „Ja“ für `d378dc054` und `3632b5fb7` gilt erst mit grünen Kern-Tests.
