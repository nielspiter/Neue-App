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

## Nachtrag 28.12., Fotorunde (E1 bis E6 und acht kleine Punkte)
**Neuer Stand:** `claude/fangbuch-leitbild`, Commit `3c4d5a3e3bf85cef549052c4786cf91c0ded3f58`. **Prüfzweig:** `claude/pruef-fangbuch5` (`e5125999a`), Prüflauf [52279522588](https://github.com/nielspiter/Neue-App/actions/runs/52279522588), bei der Übergabe ohne Ergebnis. Voller Fotosatz: [52279715347](https://github.com/nielspiter/Neue-App/actions/runs/52279715347), wartend. Prüflauf 52258053887 blieb stehen.

**Wie weit geprüft:** Die Oberfläche dieser Runde ist nie übersetzt worden, unter Linux wurde nur ihre Schreibweise geprüft. Wirklich gebaut und ausgeführt wurden Regeln, Artnamen, Ortszeit und Sonnenrechnung. Die Tests selbst liefen noch nicht. Maße und Aussehen sind gerechnet, kein neues Foto liegt vor.

| Punkt | Änderung | Test |
| --- | --- | --- |
| E1 Beißzeit | **Beides:** Der Simulator läuft in Weltzeit, und die App rechnete wirklich mit der Zeitzone des iPhones, auf Reisen also falsch. Jetzt gilt überall die Ortszeit des Gewässers (`WaterTime`): Sonne, Nacht, „Jetzt“, Beißzeiten, Angeltage, Jahre, Fangzeit, Fotozeit, Tabelle. Fänge außerhalb von D/A/CH merken sich ihre Zeitzone, auch in der Sicherung. Schonzeiten rechneten schon vorher mit deutschem Kalendertag. | `OrtszeitTests` (vier Orte, Sommer und Winter, iPhone auf Tokio) |
| E2 Nachmessen | Fisch am Lineal auf der Mitte der Schätzung, Zahl in Grau, Minus/Plus geht von dort aus, ein Satz. Ohne eigene Eingabe bleibt der Hauptknopf gesperrt. | `testSuggestionIsNeverAMeasurement` |
| E3 Fangkarte, Detail | Antwort und genau eine Zeile, Name 28 statt kleiner als die Regel, Abstand zu Foto und Kreuz. Der Vorbehalt der Quelle bleibt immer sichtbar. | `LinealTests` angepasst |
| E4 Bezahlseite | Kleineres Bild, mehr Luft, ein Satz, Mengen klein darunter. Neu und ehrlich: In der Testzeit gelten 10 am Tag und 30 insgesamt. Große Schrift: Leistung, Preise, Bedingung, dann gleich die drei Verweise, Knopf fest. | `testPaywallNamesTheRealLimits` |
| E5 Heute | Fotostreifen weg, jeder Fang einmal, Gewässer einmal unter dem Datum, alle Worte auf einer Höhe, Lineal größer. | `testTodayUsesTheWholePage…` |
| E6 Fotos | 62 Motive. `02-heute` steht nicht mehr am Anfang, `08-ergebnis-geschaetzt` wartet auf das fertige Ergebnis. Kleines iPhone: Die CI hat nur ein großes, darum verkleinert ein Startargument (nur Testbau) das Fenster auf 375 × 667. Ob das im Simulator sauber aussieht, zeigen erst die Fotos 40 bis 48. | `testSmallPhoneForScreenshots` |

**Kleine Punkte:** Huchen bei Bach- und Regenbogenforelle samt Schonzeiten, die nur in bestimmten Gewässern gelten; Satz „App kennt nicht alle geschützten Arten“; Fangzeit beginnt offen und `save()` sperrt selbst; Eintrag ohne Foto wartet auf das ladende Bild; Ladeanzeige; feste Liste nur noch Hinweis; fünf Namen; Datenschutzseite in den sechs fehlenden Sprachen. Tests in `FotorundeTests`, außer Ladeanzeige und Datenschutzseite.

**Regeländerung, alt gegen neu verglichen (Fund 40):** alle Regionen, Arten, Sicherheiten, 24 Tage, 6 Längen, mit und ohne Alternativen. Keine neue Entwarnung, keine unbestätigte Art ohne „Art bestätigen“. **Milder in der Überschrift** ist es bei unsicherer Art: Statt „geschont“ oder „Schonzeit“ wegen einer Verwechslungsart aus der festen Liste steht nun „Art bestätigen“, die geschonte Art direkt darunter. Grund: Sonst stand das Verbot über fast jeder Forelle. „Zurückgesetzt“ bleibt vorgewählt; wer trotzdem „Entnommen“ wählt, sieht die Warnung, und der Fang ist in der Liste markiert. Nennt die Auswertung die geschonte Art selbst, gilt weiter das Verbot. Danach kam nur der Hinweistext auf mehrere Arten dazu; der große Vergleich lief davor.

**Bestehende Tests geändert, weil sich die Anforderung geändert hat:** `testFixedLookalikesCountWithoutTheAnswer` (Hinweis statt Verbot), `testTodayLeavesRoomForPhotos` (Fotostreifen gibt es nicht mehr, ersetzt), Maße des gemeinsamen Lineals, eine Zeile unter der Antwort, Schlüsselliste der Texte.

**Offen**
- Fund 37: Auf keinem der gesehenen Fotos ist eine leere Kapsel. Die App nutzt aber weiter `TabView` mit verborgener Leiste, auf den neuen Fotos bitte darauf achten.
- Nicht gebaut: schwarze Striche in der Fangliste (Bericht A, D6), nur von einem genannt.
- Kern, nur gemeldet: dunkler, unscharfer Ladebildschirm der Auswertung (B, D3).
- Unverändert vor dem Hochladen zu veröffentlichen: Rezept `fishing` (`fish_ends`).
