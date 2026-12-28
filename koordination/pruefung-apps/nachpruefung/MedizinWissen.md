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

# 28.12., Kern-Commit 5
Stand `4c94e5c379f1eddfe348e12a026d3170fb0158dd` gegen `650227aff6cbcef4a6a8123394bf800b4cadb5c6`; „alt“ ist der Kern vor Commit 1 (`c6dc4be75`). Unter Linux nachgerechnet, nicht mit Xcode gebaut. Die 42 neuen Kopfzeilen entstanden vor Ansicht der Änderung.

## Empfehlung: JA
**Kern-Commits 1 bis 5 (`d582369ad`, `d378dc054`, `3632b5fb7`, `af0e80ddc`, `4c94e5c37`) zusammen in Rotstift, Briefklar und die Foto-Apps übernehmen, sobald die Kern-Tests im Lauf 52209552991 grün sind.** Nur zusammen, nie Commit 1 allein. Offen sind nur kleine Punkte.

## S1 Namen: behoben, Rest klein
| Zeilen | alt schwarz | jetzt schwarz | verloren |
|---|---|---|---|
| 237 bekannte Kopfzeilen, Rotstift-Liste mit „zuname“ | 221 | 217 | 4 (Stand davor 25) |
| 42 neue Kopfzeilen, Rotstift-Liste | 41 | 37 | 4 |
| 104 Kopfzeilen, Briefklar-Liste | 54 | 52 | 2, nur Nummern |
| 104 Kopfzeilen, `letterFields` | 77 | 74 | 3, nur Nummern |
| 92 harmlose Aufgabenzeilen, Rotstift | 72 | 31 | dazu gegen Stand davor: „Dates and times: write them out.“ |
| 50 harmlose Briefzeilen, Briefklar / `letterFields` | 4 / 16 | 3 / 11 | nichts dazu |

Keine einzelne Kopfzeile, die der Stand davor schwärzte, ist jetzt offen. Gegenüber dem alten Kern wird keine harmlose Zeile neu schwarz.
- Noch lesbar (klein, seltene Schreibweisen): „Klassenarbeit Nr. 4 - Mia Muster - 7b“, „Namen der Partner Mia und Ben“, „Apellidos garcía“, „Apellidos ejemplo muestra“, „Classmate: Max“, „Schülerkürzel MM12“, zusammengeklebt „NameLena“, „DatumLena“. Freiwillig: im Muster „Klassenarbeit … Name“ hinter dem Namen auch einen Strich zulassen.
- Nummern: „Versichertennummern der Kinder A123“, „VersichertennummerA123456789“, „IBANDE12 3456“.
- MedizinWissen, klein: Die eigene Wortliste kennt „Zuname:“ nicht, „Vor- und Zuname: Mia Muster“ bleibt dort offen (auch früher). Lösung: „zuname“ in `PatientFields.labels`.

## S3 Zeile unter einem leeren Feld: vertretbar, klein
- Frei sind jetzt: Bruchrechnen, Die Eiszeit, Der Igel, 3+4=7, 12:4=3, Beträge. Schwarz bleiben „Das Wetter“, „Geometrie“, „Im Wald“, „Brüche kürzen“, „Simple Past“ und eine einzelne Zahl („42“).
- **Ja, lieber zu viel:** Die App kann „Das Wetter“ nicht sicher von „Das Gupta“ unterscheiden. Es trifft nur eine kurze Zeile dicht unter einem leeren oder nicht erkannten Feld im oberen Drittel, ist in der Vorschau sichtbar und in Rotstift mit einem Tipp weg. Die Überschrift ist für die Korrektur selten nötig; ein übersehener Kindername wäre schlimmer.
- Der Balken ist nur noch so breit wie die Zeile, „120,00 Euro“ daneben bleibt frei.
- Klein, kein Rückschritt gegen den alten Kern: Steht neben „Geburtsdatum“ ein fremdes Feld („Betrag“, „Zahlbar bis“), hält der Kern dieses für den Eintrag. Das Datum darunter bleibt dann lesbar. Im Stand davor war es in einem Beispiel zufällig vom breiten Balken der Nachbarspalte verdeckt. Lösung: auch bei einem Nachbarn darunter suchen, wenn der Nachbar keine Angabe ist.

## S4 Tempo: behoben
50 Zeilen mit der Liste von MedizinWissen: 0,40 s statt 1,27 s, fast wie die alte Suche (0,36 s).

## Tests und Lauf
Neue Tests decken die gemeldeten Zeilen und die Zeile unter einem leeren Feld ab, kein alter Test abgeschwächt. Schreibprüfung ohne Fehler, alle Aufrufe an die geänderte Funktion angepasst.
Lauf 52209552991: **beim Abschluss noch ohne Ergebnis**, Kern-Tests und App-Bau warten auf einen Mac-Rechner; Übersetzungen und Proxy bestanden. Er baut `b6b46376a85c4da4b36a975e7ff7acd9da0808b6`, Unterschied zu diesem Stand nur `ci.yml`, `screenshots.yml` und `aktive_apps.txt`.

**Beim Übernehmen:** `Redaction.swift` und `ResultCache.swift` waren vor den Commits auf den geprüften Ständen von Rotstift (`b048eff02`) und Briefklar (`23295c134`) gleich wie hier, `CoreTests.swift` nicht; dort sind Überschneidungen möglich, die neuen Tests dabei nicht verlieren.

## Anhang: eigene Listen (alle Namen und Nummern erfunden)
**42 neue Kopfzeilen**
```
Vor- und Zuname des Kindes: Mia Muster
Zu- und Vorname Muster Mia
Zuname, Vorname: Muster, Mia
Zuname mia muster
ZUNAME: MUSTER
Name d. Kindes: Mia
Name u. Klasse: Mia, 4b
Namen und Klassen: Mia 4a, Ben 4b
Namen der Partner Mia und Ben
Teamnamen: Mia, Ben
Unsere Namen: Mia + Ben
Von: Mia Muster, Klasse 4b
Klassenarbeit Mathematik Mia Muster
Klassenarbeit Nr. 4 - Mia Muster - 7b
Klassenarbeit am 3.5. Mia Muster
Klassentest Mia Muster
Klassensprecherin: Mia Muster
Schülerin Nr. 14
Schülernamen Mia, Ben
Schülerkürzel MM12
Name of student Tom Sample
Student: tom sample
Students tom and ann
Classwork Tom Sample
Class teacher: Mrs Sample
Date of test 5/3 Tom Sample
Nom de l'élève Léa Exemple
Prénom et nom Léa Exemple
Noms et prénoms : Léa Exemple, Tom Essai
Élèves léa et tom
Classe de Mme Exemple
Nombre y curso: Ana, 4º B
Apellidos ejemplo muestra
Alumnas ana y eva
Cognome e nome Esempio Rita
Alunni rita e marco
Nome completo do aluno Rita Exemplo
Turma da professora Ana Exemplo
Voor- en achternaam Daan Voorbeeld
Imię ucznia: Jan Przykład
Nazwisko i imię Przykład Jan
Uczennica: ola przykład
```
**237 Kopfzeilen Schule**
```
Vor- u. Zuname Mia Muster
Vor-/Zuname: Mia Muster
Vorname, Zuname: Mia Muster
Zu- und Vorname: Muster Mia
Zuname
Namen lena, max
Namen der Kinder: Lena, Max
Namen aller Gruppenmitglieder: Lena, Max
Schülername lena
Schülerin: lena
Leerlingen daan en eva
Name der Schülerin Mia
Alumnos ana y luis
Apellidos garcía
Prénoms des élèves : Léa, Tom
Nombres de los alumnos: Ana, Luis
Nomi degli alunni: Rita, Marco
Nomes dos alunos: Rita, Rui
Namen van de leerlingen: Daan, Eva
Imiona uczniów: Ola, Jan
Student names: Tom, Ann
Klassenarbeit Nr. 1 Mia Muster 7b
Klassenarbeit von Mia Muster
Klassenbuch-Nr. 12 Mia Muster
Schülernr. 12
Name: Mia Muster
Name Mia Muster
Name
Name, Vorname: Muster, Mia
Vor- und Zuname: Mia Muster
Zuname Muster
Zuname: Muster
Namen der Gruppe: Mia, Ben
Gruppennamen: Mia, Ben
Nachnamen: Muster, Probe
Kindername: Mia
Dein Name: Mia
Mein Name ist Mia Muster
Name/Klasse: Mia 4b
Name: Mia Klasse: 4b Datum: 3.5.
Schülernummer 4711
Schüler: Mia Muster
Schülerinnen und Schüler: Mia, Ben
Schüler-ID 4711
Schülerausweis Mia Muster
Klasse 4b, Mia Muster
Klassen: 4a, 4b
Klassenname: 4b
Klasse/Kurs 10c Mia
Datum: 3. Mai Mia Muster
Datum 3.5.26 Name Mia
Abgabedatum: 3.5. Mia
Student: Tom Sample
Student ID: 12345
Student No. 12345
Student number 12345
Studentin Mia Muster
Studenten: Mia, Ben
Full name Tom Sample
Fullname Tom Sample
Last name: Sample
First Name / Last Name Tom Sample
Pupil's name: Tom
Name(s): Tom, Ann
Names of group members: Tom, Ann
Class: 5B Tom Sample
Class 5B
Classes 5B
Date: 5/3 Tom
Nickname Tom
Prénom : Léa
Prénom Léa Exemple
Prénoms Léa Marie
Nom : Exemple
Nom et prénom : Léa Exemple
NOM ET PRÉNOM LÉA EXEMPLE
Classe : CM2 Léa
Classe CM2
Classes : CM1 et CM2
Élève : Léa Exemple
Élèves Léa et Tom
Élève Léa Exemple
Eleve Lea Exemple
Eleves : Lea, Tom
Nombre: Ana Ejemplo
Nombre y apellidos: Ana Ejemplo
Nombre y apellidos Ana Ejemplo
Apellido Ejemplo
Apellidos Ejemplo Muestra
Curso: 4º B Ana
Curso 4º B
Cursos: 4º A y B
Fecha: 3/5 Ana
Fecha de nacimiento 3/5/2015
Alumno: Luis Ejemplo
Alumna Ana Ejemplo
Alumnado: Ana, Luis
Alumnas: Ana, Eva
Alumnos Ana y Luis
Nome: Rita Esempio
Nome e cognome Rita Esempio
Cognome Esempio
Cognomi: Esempio, Prova
Alunno: Rita
Alunna Rita Esempio
Alunne: Rita, Eva
Alunni Rita e Marco
Classe 3A Rita
Data: 3/5 Rita
Apelido: Exemplo
Apelidos: Exemplo, Teste
Turma: 5B Rita
Turmas: 5A e 5B
Aluno: João Exemplo
Aluno(a): João
Alunas: Rita, Eva
Alunos João e Rita
Naam: Daan Voorbeeld
Naam Daan Voorbeeld
Namen: Daan, Eva
Voornaam: Daan
Achternaam: Voorbeeld
Voornamen Daan Pieter
Leerling: Daan
Leerling Daan Voorbeeld
Leerlingen Daan en Eva
Leerlingnummer 12345
Klas: 6 Daan
Imię: Ola
Imię i nazwisko: Ola Przykład
Imię i nazwisko Ola Przykład
Imie i nazwisko Ola
Imiona: Ola, Jan
Nazwisko Przykład
Nazwiska: Przykład, Próba
Klasa: 3b Ola
Klasa 3b
Klasy: 3a i 3b
Uczeń: Jan Przykład
Uczennica Ola Przykład
Uczennice: Ola, Ewa
Uczniowie Ola i Jan
Apellidos
Apellidos: García
Nombre y apellidos: Ana García
Nombre: Ana
Alumnos: Ana, Luis
Alumno/a: Ana
Alumno(a): Ana
Cursos 5
Élèves : Léa, Tom
Nom de l'élève : Léa
Nom de famille : Dupont
Nom Dupont Prénom Léa
Nom, Prénom : Dupont Léa
Prénoms : Léa
Classe de 5e B
Nome do aluno: Rita
Alunos: Rita
Nome Rita Turma 5
Nome e cognome: Rita
Alunni: Rita
Data di oggi 1/2
Voornaam: Daan
Voornaam Daan
Voornaam
Achternaam
Achternaam Jansen
Naam Daan
Leerlingen: Daan
Leerlingnaam Daan
Leerlingnaam
Imiona: Anna
Imię Anna
Nazwiska: Nowak
Uczniowie: Anna
Klasa 3
Surname
Familienname
Schülername
Namen
Namen:
Lastname
Name: Lena Beispiel
Name Lena Beispiel
NameLena Beispiel
Name.Lena Beispiel
Namen: Lena, Max
Namen Lena und Max
Eure Namen: Lena, Max
Vornamen: Lena, Max
Vorname Lena
Nachname Beispiel
Familienname Beispiel
Familienname: Beispiel
Schülername Lena Beispiel
Schülername: Lena Beispiel
Name des Schülers: Lena
Name des Kindes: Lena
Schüler Lena Beispiel
Schülerin Lena Beispiel
Schülers Name Lena
Schüler/in Lena
SchülerIn: Lena
Schüler*in Lena
SchülerInnen: Lena, Max
Unterschrift Schülerin
Rufname Lena
Rufname: Lena
Kindname Lena
Surname Smith
First name Lena
Firstname Lena
Lastname Smith
Student name Lena
Students: Lena, Max
Student's name Lena
Studentname Lena
Names: Lena, Max
Names Lena and Max
Classmate: Max
Klasse 7b Lena Beispiel
Klasse7b Lena
Klassen 7b
Klassenstufe 7 Lena Beispiel
Klassenarbeit Lena Beispiel 7b
1. Klassenarbeit Mathe Name Lena
Klassenarbeit Nr. 2 Lena Beispiel
Klassenlehrer: Herr Muster
Klassenlehrerin Frau Muster
Datum 1.2. Lena
DatumLena
Geburtsdatum 1. Februar
Datum/Name Lena
NAME LENA
NAME LENA KLASSE 7B
NameLenaBeispiel Klasse 7b
```
**104 Kopfzeilen Brief**
```
Geburtsdatum: 12.03.1950
Geburtsdatum 12.03.1950
Geburtsdatum
Ihr Geburtsdatum lautet 12.03.1950
Name, Geburtsdatum: Muster, Eva, 12.03.1950
Eva Muster, geb. 12.03.1950
Eva Muster geb. Probe
Eva Muster (geb. am 12.03.1950)
Eva Muster, geb.12.03.1950
Versicherte: Eva Muster geb. 1950
Versichertennummer A123456789
Versichertennummer: A 123 456 789
Ihre Versichertennummer lautet A123456789
Versichertennummer/KVNR A123456789
Krankenversichertennummer A123456789
Krankenversichertennummer: A123456789
Krankenversichertennummer (KVNR): A123456789
Krankenversichertennummer – A123456789
Ihre Krankenversichertennummer lautet A123456789
Ihre Krankenversichertennummer A123456789
Ihre neue Krankenversichertennummer: A123456789
Pflegeversichertennummer P123
Ihre Pflegeversichertennummer lautet P123
Sozialversicherungsnummer 12 120350 M 123
Ihre Sozialversicherungsnummer lautet 12 120350 M 123
SOZIALVERSICHERUNGSNUMMER 12 120350 M 123
Rentenversicherungsnummer: 12 120350 M 123
Rentenversicherungsnummer 12 120350 M 123
Rentenversicherungsnummern: 12, 13
Rentenversicherungsnummer(n) 12 120350
Sozialversicherungsnummern der Kinder: 12, 13
Versichertennummern der Kinder A123, B456
Geburtsdatums 12.03.1950
Geburtsdaten: 12.03.1950
Date of birth: 12 March 1950
Your date of birth 12/03/1950
DATE OF BIRTH 12/03/1950
Social Security Number 078-05-1120
Social security no. 078-05-1120
Socialsecurity 078-05-1120
Kundennummer 4711
Ihre Kundennummer: 4711
Kundennummern: 4711, 4712
Geschäftskundennummer 4711
Ihre Geschäftskundennummer lautet 4711
Kunden-Nr. 4711
Kunden-Nr 4711
Aktenzeichen 12 O 34/26
Aktenzeichen: 12 O 34/26
Unser Aktenzeichen 12 O 34/26
Geschäftsaktenzeichen 12/26
IBAN DE00 1234 5678
IBAN: DE00 1234 5678
Ihre IBAN DE00 1234 5678
IBAN-Nummer DE00 1234
IBANs: DE00, DE01
Steuernummer 12/345/67890
Steuernummern: 12/345, 12/346
Umsatzsteuernummer 12/345
Ihre Steuernummer lautet 12/345/67890
Lohnsteuernummer DE 123
Customer number 4711
Customer numbers 4711, 4712
Account 12345678
Account number: 12345678
Account holder Eva Sample
Account name Eva Sample
Accounts: 12345678
Your account 12345678
Subaccount 12345678
Bankaccount: 12345678
Geburtsdatum: 01.02.1950
geb.01.02.1950
Erika Beispiel, geb.Muster
Geburtsdatum des Versicherten 01.02.1950
Krankenversichertennummer A123456789
Krankenversichertennummer lautet A123456789
Krankenversichertennummer (KVNR) A123456789
Krankenversichertennummer – A123456789
Krankenversichertennummer Erika Beispiel A123456789
Rentenversichertennummer 12 010250 B 123
Versichertennummern: A123
VersichertennummerA123456789
Rentenversicherungsnummer12 010250
Rentenversicherungsnummern 12
Aktenzeichens 12 O 34/20
Kundennummern 4711
Kundennummer/Vertragskonto 4711
Kunden-Nr.4711
Kunden-Nummer 4711
Großkundennummer 4711
Accountnummer 4711
Accountname Erika Beispiel
Accountinhaber Erika Beispiel
Kontoinhaber/IBAN Erika
IBAN DE12
IBANDE12 3456
IBAN-Nr. DE12
Steuernummern 12/345
Umsatzsteuernummer DE123
Bankaccount Erika
Accounts 4711
Date of birth 01/02/1950
social security number 123
```
**92 harmlose Aufgabenzeilen**
```
Klassenarbeit Nr. 3: Bruchrechnen
2. Klassenarbeit im Fach Deutsch
Klassenstufe 5, Arbeitsblatt 7
Klassenfahrt an die Nordsee
Klassenzimmer und Pausenhof
Klassenregeln: leise sein, melden
Klassische Musik von Mozart
Berechne den Mittelwert der Klassen.
In der Klasse 5b sind 24 Kinder.
Der Schüler rechnet 3 + 4.
Schülerzeitung: Schreibe einen Bericht.
Schülerrat und Schülersprecher
Namenwörter schreibt man groß.
Namenwort, Tunwort, Wiewort
Nenne die Namen der vier Jahreszeiten.
Setze die Namen der Tiere ein.
Vornamen und Nomen unterscheiden
Straßennamen richtig schreiben
Eigennamen schreibt man groß.
Ortsnamen: Setze ein.
Ländernamen und Hauptstädte
Spitznamen: Wie heißt der Hund?
Tiernamen: Hund, Katze, Maus
Monatsnamen auf Englisch
Substantive sind Namen für Dinge.
Benenne die Teile der Pflanze.
Im Namen der Freiheit
Welches Datum ist morgen?
Datumsangaben im Brief
Schreibe das Datum richtig auf.
Name the parts of the plant.
Name three animals.
Rename the file and save it.
The names of the months
What are the names of the planets?
Place names: fill in the gaps.
Surnames and first names in Britain
Brand names and prices
Classify the animals.
Classroom objects: pen, book, ruler
Classical music
My classmates are friendly.
In my class there are 24 pupils.
Update your notes.
The candidate won the election.
Dates and times: write them out.
Students go to school by bus.
The student has 5 apples.
Students' opinions on uniforms
Username and password: stay safe online
Tournament rules
Les noms propres et les noms communs
Le nom est masculin ou féminin.
Entoure le nom et le verbe.
Les élèves partent en voyage.
L'élève a 5 pommes.
Dans la classe il y a 24 élèves.
Classe les mots dans le tableau.
Classer les nombres du plus petit au plus grand
Trouve un prénom de fille.
Les nombres décimaux
El nombre es un sustantivo.
Nombres propios y comunes
Los alumnos van a la escuela.
El alumno tiene 5 manzanas.
Curso de matemáticas, tema 3
El curso del río
¿Qué fecha es hoy?
Pon nombre a los animales.
Il nome è maschile o femminile.
Nomi propri e comuni
Gli alunni vanno a scuola.
La classe ha 24 alunni.
Classifica gli animali.
Os alunos vão à escola.
O aluno tem 5 maçãs.
A turma tem 24 alunos.
Nomes próprios e comuns
De leerlingen gaan naar school.
De leerling heeft 5 appels.
Zelfstandige naamwoorden en namen
Klassieke muziek
Plaatsnamen: vul in.
Uczniowie idą do szkoły.
Uczeń ma 5 jabłek.
Klasa liczy 24 uczniów.
Klasyfikuj zwierzęta.
Nazwiska znanych poetów
Imiona zwierząt
Klasówka z matematyki
Ergebnis: 12 Äpfel
Lena hat 5 Äpfel und gibt 2 ab.
```
**50 harmlose Briefzeilen**
```
Sehr geehrte Frau Muster,
wir danken für Ihr Schreiben vom 3. Mai.
Ergeb. der Prüfung: Nachzahlung 120 Euro
Vergeben Sie bitte einen neuen Termin.
Bitte geben Sie den Betrag an.
Der Bescheid wird bekannt gegeben.
Zahlungsfrist: 14 Tage
Bitte überweisen Sie bis zum 15.06.2026.
Gegen diesen Bescheid können Sie Widerspruch einlegen.
Die Versicherten zahlen 14,6 Prozent.
Versicherungsnehmer und Vertragsbeginn
Ihre Rentenversicherung informiert
Die Sozialversicherung teilt mit
Bitte prüfen Sie die Geburtsurkunde.
Steuerbescheid für 2025
Umsatzsteuer 19 %
Die Steuer beträgt 340 Euro.
Kundendienst: Mo bis Fr 8 bis 18 Uhr
Kundenservice erreichen Sie täglich.
Kundenkarte sperren
Bitte halten Sie Ihre Akten bereit.
Das Aktenzeichen steht oben rechts.
Bitte geben Sie immer das Aktenzeichen an.
Bitte nennen Sie Ihre Kundennummer.
Die Steuernummer finden Sie auf Seite 1.
Bitte teilen Sie uns Ihre IBAN mit.
Halten Sie Ihre Versichertennummer bereit.
Das Geburtsdatum des Kindes fehlt.
Accounting department
Please account for all costs.
Taking into account your income
On account of the delay
We are accountable to you.
Your accountant can help.
Social security benefits increase in 2026
Social services will contact you.
Customer service is open daily.
Customers with questions call us.
Invoice number 2026-17
Payment is due by June 15.
Date of decision: 3 May 2026
Liban und Syrien
Libanon: Reisehinweise
Kaliban und Prospero
Stromzähler ablesen
Mahngebühr 5,00 Euro
Abschlag 85 Euro im Monat
Vertragsnummer im Kopf des Schreibens
Rechtsbehelfsbelehrung
Mit freundlichen Grüßen
```
