# Fangbuch (Finmetra): Nachbesserung 3 nach der Funktionsprüfung vom 28.12.

**Stand:** Zweig `claude/fangbuch-leitbild`, Commit `7e319920a4901918359b99b159f92fb705dcdbf2` (vorher `5c9afb76f01f59c86f9d760682136a753d152bbe`).
**Prüfzweig:** `claude/pruef-fangbuch3` (aus diesem Commit, Wegwerf-Zweig).
**Läufe:** Bau und Tests [52203475989](https://github.com/nielspiter/Neue-App/actions/runs/52203475989), voller Fotosatz [52203740105](https://github.com/nielspiter/Neue-App/actions/runs/52203740105).
Bei der Übergabe lief der Bau noch und die Fotos warteten. Es gibt also noch **kein** Ergebnis von Bau, Tests und Fotos.

## Was geprüft ist und was nicht
- `check_strings.py`: Übersetzungen in Ordnung. Übersetzungen und Proxy-Tests im Lauf ohne Fehler.
- Unter Linux gebaut und ausgeführt: Regeln, Artliste und Namenszuordnung. Alle Artnamen der App in 8 Sprachen führen zur richtigen Art. 35 568 Kombinationen aus Land, Art, Sicherheit, Tag und Länge mit unbestätigter Art: kein Grün. Hecht 49,76 bis 49,999 cm in Bayern: „unter dem Schonmaß“.
- Alle anderen Swift-Dateien und die neuen Tests: unter Linux nur auf Schreibweise geprüft, nicht gebaut.
- Nicht ausgeführt: die neuen Tests gegen den alten Stand. Die meisten benutzen neue Bausteine und ließen sich dort nicht bauen.
- Nichts auf einem iPhone, nichts mit der echten KI geprüft.

## Schwere und mittlere Punkte (Tests in `NachpruefungTests`)
| Punkt | Änderung | Test |
| --- | --- | --- |
| N1 Beispiel als eigenes Ergebnis | Das Beispiel gibt es nur noch im Testbau mit Startargument für Fotos. Sonst: „Zurzeit nicht möglich, es wurde nichts verschickt.“ Ein Beispiel verbraucht kein Gratis-Foto und lässt sich nicht sichern. | `testWithoutAddress…`, `testAnExample…`; `FairCapTests.testFailureAndDemoDoNotCount` prüft jetzt den Wert, den er vorher verwarf |
| N2 Artzuordnung | Eine Stelle (`FishNames.swift`) für Kennung, Namen in 8 Sprachen, Zweitnamen und lateinische Namen. Rekorde, Auswertung, Schonzeit und Schonmaß benutzen sie. Mehrdeutiges („Forelle“, „Weißfisch“) bleibt ohne Regel. Widersprechen sich Kennung und Name, gilt die Art als unsicher. | `testEveryTitle…`, `testSecondNames…`, `testRecordsAndRules…`, `testContradiction…` |
| N3 Unsichere Art | Ohne Bestätigung nie Haken, nie „Entnommen“ als Vorauswahl. Hauptknopf „Art bestätigen“, außer bei klarem Verbot, „knapp“ oder „Gewässer prüfen“. Feste Verwechslungsliste in der App: Ist eine solche Art gerade geschont, gilt bei „mittel/niedrig“ deren Verbot, bei „hoch“ steht ein Hinweis. | `testUnconfirmedSpecies…`, `testFixedLookalikes…` |
| N4 Mediathek | Neuer Weg „Foto aus der Mediathek“ liest Aufnahmezeit und ungefähren Ort aus der Datei, nur auf dem iPhone. Fehlt die Zeit, fragt die App und lässt ohne Antwort nicht weiter. Jetziges Wetter und jetziger Standort nur bei Kamera oder „Gerade eben, hier“. Wird der Tag um mehr als 2 Stunden geändert, fallen automatisches Wetter und Standort weg. Gilt auch bei „Ohne Foto eintragen“. `APP.md` und Datenschutzseite angepasst, keine neue Freigabe nötig. | `testTimeAndRoughPlace…`, `testMomentOfAPhoto`, `testOriginOfAPhoto`, `testPlaceOfThePhoto…`, `testChangedDay…` |
| N5 Gewicht | Aus den Store-Texten (8 Sprachen), den Hinweisen für Apple und `APP.md` gestrichen. | kein Test, reine Textdateien |
| N6 Datenschutz-Datei | `FileTimestamp` mit `C617.1`. | `testPrivacyFile…` |

## Kleine Punkte
| Punkt | Änderung | Test |
| --- | --- | --- |
| K1 | Gemessene Längen stehen genau da, ab der dritten Nachkommastelle abgeschnitten, nie aufgerundet. | `testMeasuredLength…` |
| K2 | Saisonliste fasst Schreibweisen eines Gewässers zusammen. | `testSeasonList…` |
| K3 | Gleichstand: beide oder keiner; „Anderer“ ist nie bester Köder. | `testTies…` |
| K4 | Der Satz im leeren Profil verweist nach oben, 8 Sprachen. | `testEmptyProfile…` |
| K5 | „Nachmessen“ beginnt leer, die Schätzung steht nur daneben. | `testMeasuringStartsEmpty` |
| K6 | Sicherung mit 1000 Fängen samt Foto; ältere Sicherungen bleiben lesbar. | `testThousandCatches…`, `testOldBackup…` |

## Entscheidungen
- Keine Gewichtsschätzung, weil keine Formel mit belegter Quelle vorliegt. Das KI-Rezept liefert das Feld weiter, die App zeigt es nicht.
- Bestehender Test geändert: `testCatchTableTexts` verlangte, dass 31,4 cm als 31,5 erscheint. Das widerspricht K1, er verlangt jetzt 31,4.
- Die feste Verwechslungsliste ist mein Fachwissen, **nicht amtlich belegt**. Folge: In Hessen, Baden-Württemberg und Niedersachsen zeigt eine Bachforelle mit Sicherheit „mittel“ bis zur Bestätigung „geschont“, weil Lachs oder Meerforelle dort geschützt sind.
- Das Fotomotiv „measured“ bestätigt jetzt die Art. Motiv 08 zeigt „Art bestätigen“, Motiv 11 beginnt leer.

## Offen
- **Vor dem Hochladen veröffentlichen: Rezept `fishing`.** Der Stand auf dem Sammelzweig (`870de4ef400432dcd8a17221da86944d56ae6c23`) kennt `fish_ends` (Maul und Schwanzende) noch nicht. Ob der laufende Dienst es schon hat, ist nicht geprüft. In dieser Runde wurde kein Rezept geändert.
- Der Kern hat an der Kamera einen eigenen Mediathek-Knopf, der die Aufnahmezeit verliert. Dort fragt die App immer. Mit dem neuen Weg gibt es zwei Zugänge; sauberer wäre, der Kern gäbe die Aufnahmezeit weiter.
- Dass ein Foto von diesem Kern-Knopf kommt, erkennt die App an Größe und Ausrichtung. Das gehört auf einem iPhone geprüft.
- Auf dem iPhone zu prüfen: Auswahl aus der Mediathek mit und ohne Ort, Wetter beim Sichern, Sicherung mit 1000 echten Fotos (Speicher, Dauer).

## Nachtrag 28.12., nach dem roten Lauf 52203475989 (207 von 210 Tests grün)
**Neuer Stand:** `claude/fangbuch-leitbild`, Commit `55aa9918697629e3f91af7ce1055cf9c157211e8`. **Prüfzweig:** `claude/pruef-fangbuch4`, nur Bau und Tests: [52258053887](https://github.com/nielspiter/Neue-App/actions/runs/52258053887), bei der Übergabe noch ohne Ergebnis. Der Fotolauf 52203740105 (Stand `7e319920a…`) läuft weiter; an den Fotomotiven ändert sich nichts.

- **„Pike“ statt „Dorsch“ und „pike“ statt „other“: ein echter Fehler der App, von mir in Runde 3 eingebaut.** Nicht schuld waren Testreihenfolge und Sprache. Kannte die App Kennung und Namen nicht, nahm sie den lateinischen Namen. Beide Tests lassen aus der Beispielantwort „Esox lucius“ stehen, und so wurde aus dem Dorsch ein Hecht mit dessen Schonzeit. Die echte KI könnte ebenso widersprüchlich antworten.
- **Behoben in `FishNames` und `CatchAnalysis.cleaned`:** Ohne bekannte Kennung entscheidet allein der Name, sonst bleibt der Fisch „andere“ mit seinem eigenen Namen. Widersprechen sich Kennung, Name und lateinischer Name, gilt die Art als unsicher („niedrig“), und der andere Name steht beim Bestätigen dabei. Beide alten Tests blieben unverändert. Neu: `testAnUnknownFishNeverBecomesAKnownOne`.
- **Kein Fisch erkannt:** Die App zeigt dann keine Karte mit Art, sondern „nichts gefunden“; Sichern geht nicht. Das war auch in Runde 3 so.
- **Restfall:** Bei Kennung „Hecht“ und Name „Dorsch“ steht oben weiter „Hecht“, aber unsicher, mit „Art bestätigen“ und „Dorsch“ in der Liste der Verwechslungen.
- **Polnisch:** Der Text „u góry“ (oben) ist richtig, mein Test suchte die falsche Wortform. Nur das gesuchte Wort im Test ist berichtigt.
- **Zusätzlich laut ergänzten Regeln:** zufällige Geräte-Kennung in `PrivacyInfo.xcprivacy`, `APP.md` und `STORE.md` genannt, mit Test. Sie muss auch in den Datenschutz-Angaben von App Store Connect stehen.
- Unter Linux wirklich gebaut und ausgeführt: Zuordnung, Aufräumen der Antwort und Regeln mit elf Fällen, darunter die drei oben. Die Tests selbst liefen dort nicht.
