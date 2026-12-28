# Fundwert (Estimaro): Nachbesserung 1 nach der Funktionsprüfung vom 28.12.

# Runde 4: Gestaltung (28.12., gilt vor allem, was darunter steht)

**Stand:** `claude/fundwert-leitbild`, Commit `e95976264abad03e4a7c2c7fdb7a3d62ac82b99e`.
**Prüfzweig:** `claude/pruef-fundwert4`, Commit `7c8e0b5eb15152efa3fb20151f4d423e05fe646c`.
**Läufe:** Bau und Tests [52270887255](https://github.com/nielspiter/Neue-App/actions/runs/52270887255), voller Fotosatz [52270899858](https://github.com/nielspiter/Neue-App/actions/runs/52270899858). 52207606894 aus Runde 3 ist abgebrochen.
**Offen bei Übergabe: ob die App baut und alle Tests durchlaufen.** Keine Oberfläche dieser Runde wurde bisher gesehen; Höhen und Zeilen sind gerechnet, nicht am Bild geprüft.

| Punkt | Änderung | Test (`GestaltungTests`) |
| --- | --- | --- |
| E1 Preisspanne | Eine Funktion (`Geld.range`) für alle Orte: Zeichen vor der Zahl nur vor dem ersten Betrag, Zeichen dahinter nur nach dem zweiten. Portugiesisch rechnet jetzt mit Portugal („150–400 €“), vorher galt „pt“ als Brasilien. | `testTheRangeFollowsTheSystem…` (8 Sprachen, 5 Währungen gegen `NumberFormatter`), `testTheRangeInPlainSight` |
| E2 Ergebnis | „Blau reicht …“ weg (steht noch im Profil); Reihenfolge Nachbau, So verkaufen, Verkaufte Stücke mit Satz, Woran erkannt; Schäden unter „Woran erkannt“; Stück niedriger. Zeilen, die unten nicht ganz passen, fehlen ganz; eBay-Zeile und ihr Satz erscheinen nur zusammen. Der Klärungs-Hinweis ist zugeklappt eine Zeile mit Gruppe und vollem Satz zur Behörde, aufgeklappt wie bisher. | `testReproductionAndSelling…`, `testTheHintFits…`, `testTheHintAndItsLink…` |
| E3 Zustimmung | Eigene Seite: Fund auf dem Brett, drei Absätze, beide Datenschutz-Links und „Mehr dazu“ (Vermittler Cloudflare, Training, Widerruf). | `testConsentStaysComplete` |
| E4 Merkmale | Kompakte Zeilen, ein Kamera-Zeichen, Punkte weg, Grund erst nach Tippen. | `testCheckRowsFitOneScreen` |
| E5 Stand | Name der Prüfung, „Ist es echt, lohnt es sich bis …“, eine kleine Zeile. Nachbau-Zeile dort nur noch, wenn nichts zu prüfen ist. Ist etwas mit der Behörde zu klären, steht statt der Prüfung dieser Hinweis. | `testTheStallAdviceIsThreeLines` (Breite von Satz und kleiner Zeile) |
| E6 Aufteilen | „Wert fehlt“ und „Wert eintragen“; Ausgleich erst, wenn alle zugeteilten Stücke einen Wert haben, auch im geteilten Text. Möbel haben dafür einen eigenen Wert, auch in Sicherung und Tabelle. Möbel-Titel fest 17 pt, Kamera-Satz 13 pt und kürzer. | `testNoSettlement…`, `testAMissingValue…`, `testAFurnitureValue…`, `testTheShelfShows…`; Schriftgrößen ohne Test |
| E7 leere Kapsel | War die Systemleiste von `TabView` unter iOS 26. Jetzt eigener Seitenwechsel ohne `TabView`. | `testTheMainAreaHasNoSystemTabBar` |
| Klein 1 | Nach „Habe nachgefragt“ bringt dasselbe Wort in Notiz oder Name den Hinweis nicht zurück, ein anderes schon. | `testAnAnsweredWord…` |
| Klein 2 | Notizen gelten erst, wenn das Feld verlassen wird, die Seite zugeht oder die App in den Hintergrund geht. | keiner; Augenschein |
| Klein 3 | „van luipaard“ und „van jaguar“ nur mit bont, jas oder vel. | `testDutchAnimalsNeedAFur` |
| Fotoskript | Reiter wird erst nach dem Anlegen der Beispiele gewählt, Blätter öffnen verzögert; `G-ergebnis-klaeren-gross` schiebt zum Hinweis. Neu: `10-standpreis-klaeren`, `3-zustimmung-pl`, `3-zustimmung-gross`. Ob die fünf falschen Bilder stimmen, zeigt erst der Fotosatz. | keiner |

**Geprüft unter Linux (mit Ersatzteilen):** 7 Tests aus `GestaltungTests`, 30 `NachpruefungTests`, 31 `FundwertTests`, 18 `PruefungTests`, 16 `FurnitureTests`, 0 Fehler. Acht der 15 neuen Tests brauchen den Mac und sind noch nie gelaufen, darunter alle Höhentests. Alle Swift-Dateien nur auf Schreibweise geprüft. `check_strings.py` ohne Fehler. Die Wortlisten des Prüfers habe ich nach Klein 3 nicht noch einmal durchgerechnet.

**Geänderte ältere Tests:** Zwei Aufteil-Tests erwarten jetzt den Wartesatz und „Wert fehlt“ statt „noch kein Ausgleich nötig“ und „unbekannt“, wie in E6 verlangt. Der Vergleich mit `Money.range` in `PreisbrettTests` ist durch die Prüfung gegen das System ersetzt.

**Befunde im gemeinsamen Kern (nicht geändert)**
- **Preisspanne:** Der Fehler kommt aus dem Kern, `Money.range` in `Packages/PhotoCore/Sources/PhotoCore/Pricing/PriceModels.swift`. Betroffen sind auch Handfest (5 Dateien), Verkaufsklar (1), Wiederwert (2) und die Kern-Ansicht `PriceViews`, in Sprachen mit dem Zeichen vor der Zahl.
- Die Zustimmungsseite des Kerns lässt sich nicht ersetzen; Fundwert zeigt seine Seite davor.
- Der Satz unter dem Auslöser ist im Kern fest 11 pt. Fundwert hebt dafür die Schriftstufe der ganzen Kamera an.
- Andere Apps mit ausgeblendeter `TabView`-Leiste können unter iOS 26 dieselbe leere Kapsel zeigen. Nicht nachgesehen.

**Entscheidungen**
- Stücke in fremder Währung sperren den Ausgleich nicht, sie bleiben als nicht eingerechnet genannt.
- Wer aus einem noch offenen Notizfeld heraus teilt, teilt womöglich den Stand vor der letzten Eingabe.

**Offen:** Rezepte `antique` und `furniture` vor dem Hochladen veröffentlichen; App Store Connect um Geräte-Kennung und „Andere Benutzerinhalte“ ergänzen; neue Texte in sieben Sprachen gegenlesen; echte KI ungeprüft.

---

# Runde 3 (28.12.)

**Stand:** `claude/fundwert-leitbild`, Commit `02c5404ad95c3f095f703bd77d781a0397617484`.
**Prüfzweig:** `claude/pruef-fundwert3`, Commit `a7bccde50255432536817d156e92f9a205042944`.
**Läufe:** Bau und Tests [52207606894](https://github.com/nielspiter/Neue-App/actions/runs/52207606894), voller Fotosatz [52207621999](https://github.com/nielspiter/Neue-App/actions/runs/52207621999). 52206619331 und 52206633596 aus Runde 2 sind abgebrochen, bevor die App gebaut wurde.
**Offen bei Übergabe: ob die App baut und alle Tests durchlaufen.** Keine Oberfläche der Runden 1 bis 3 wurde bisher gesehen.

| Punkt | Änderung | Test (`NachpruefungTests`) |
| --- | --- | --- |
| M2 Satz im Fragen-Blatt | Fester Satz mit Leitfaden unter jeder Antwort, auch bei alten Antworten. | keiner; nur Fotos und Augenschein |
| M2 Meldung aus der Antwort | Eine Gruppe, die die KI mit der Antwort meldet, kommt zum Stück; der Hinweis steht danach überall. Der Rest der Einschätzung bleibt unverändert. | `testAnAnswerBringsTheHintToThePiece` |
| k1 eBay im Ergebnis | Satz direkt unter der eBay-Zeile. Der Menüpunkt „…“ öffnet dieselbe Seite und trägt den Satz nicht, dort ist kein Platz für einen Text. | keiner; nur Fotos |
| k2 Hinweis kommt wieder | Beim Aufheben merkt sich die App, worauf der Hinweis beruht. Kommt ein Beleg dazu (neues Wort, dasselbe Wort an weiterer Stelle, erste Meldung der KI) oder meldet eine neue Einschätzung die Gruppe, steht er wieder da. | `testALiftedHintReturns…` |
| k3 Fehlalarme | „im römischen Stil“ (8 Sprachen), „Ikone der Popkultur“, dazu das französische Spielzeuggewehr. | `testFalseAlarmsAreGone` |
| k4 Wörter | Die neun genannten Beispiele und Entsprechungen. | `testOverlooked…` |

**Geprüft unter Linux (mit Ersatzteilen):** 30 Tests aus `NachpruefungTests`, 31 aus `FundwertTests`, 18 aus `PruefungTests`, 16 aus `FurnitureTests`, 0 Fehler; acht Tests liefen dort nicht. `check_strings.py` ohne Fehler. Am Proxy hat sich nichts geändert.
**Listen des Prüfers nachgerechnet:** 75 heikle: 0 übersehen; 67 harmlose: 0 Fehlalarme; 19 neue heikle: 5 übersehen (Fuchs und Nerz, laut Prüfung vertretbar); 11 neue harmlose: 0 Fehlalarme. Die Wörter sind anhand dieser Listen ergänzt; über andere Stücke sagt das nichts. Dafür ist der feste Satz da.

**Entscheidungen**
- Der Hinweis kommt nach „Trifft nicht zu“ und nach „Habe nachgefragt“ gleichermaßen wieder. Auch eine eigene Notiz, die das Wort noch einmal nennt, bringt ihn zurück; ein Tipp hebt ihn auf.
- Wiederholt die KI in einer Antwort nur, was schon aufgehoben ist, bleibt er aufgehoben.
- Beim Teilen einer Antwort geht der feste Satz nicht mit.

**Offen:** wie in Runde 2 (Rezepte `antique` und `furniture` veröffentlichen, App Store Connect, Gegenlesen). Ohne die neuen Rezepte meldet die KI auch in Antworten nichts.

---

# Runde 2

**Stand:** `claude/fundwert-leitbild`, Commit `c5e234a7fe6643650839294d470b90144b794b0d`.
**Prüfzweig:** `claude/pruef-fundwert2`, Commit `55a521644d6dbb6bc515dddbef2c77abf3a34586`.
**Läufe:** Bau und Tests [52206619331](https://github.com/nielspiter/Neue-App/actions/runs/52206619331), voller Fotosatz [52206633596](https://github.com/nielspiter/Neue-App/actions/runs/52206633596). Die Läufe 52203833629 und 52203850713 aus Runde 1 sind abgebrochen, bevor die App gebaut wurde.
**Offen bei Übergabe: ob die App baut und alle Tests durchlaufen.** Keine Oberfläche dieser Runde wurde bisher gesehen.

| Punkt | Änderung | Test (`NachpruefungTests`) |
| --- | --- | --- |
| M1 fester Satz | „Bei Tierprodukten, Waffen, Militaria, Ausgrabungsfunden und altem Kulturgut vor dem Verkauf bei der Behörde nachfragen.“ mit Verweis auf den Leitfaden, 8 Sprachen: unter „So verkaufen“, in der vollständigen Einschätzung, beim Nachsehen verkaufter Stücke im gesicherten Stück, über Anzeigen- und Anfragetext, bei den Möbel-Verkaufswegen, im Schritt „Inserieren“ und über dem Möbel-Anzeigentext. Steht nicht im kopierten Text selbst. | `testAPieceWithoutAnyHit…` (Texte), `testTheFixedSentenceIsDrawn` (Baustein). Dass er an jeder Stelle steht, prüft kein Test, nur Fotos und Augenschein |
| M1 vierte Gruppe | Ausgrabungsfunde und Kulturgut in App, Leitfaden (fünfter Abschnitt) und beiden KI-Rezepten; dort auch Koralle, Krokodil- und Schlangenleder, Felle, Pottwalzahn, leere Geschosshülsen, Orden der NS-Zeit. | je ein Proxy-Test, `testOverlooked…` |
| M1 Wörter | Die im Prüfbericht genannten übersehenen Beispiele lösen den Hinweis aus, die 10 Fehlalarme und „kein Elfenbein“ nicht mehr. Die vollen Listen des Prüfers (75 und 67) lagen nicht vor. | `testOverlooked…`, `testFalseAlarmsAreGone` |
| k1 Aufheben | „Trifft nicht zu“ oder „Habe nachgefragt“, je Stück, schon vor dem Sichern. Danach sind Verkaufswege und Anzeigentext wieder da; der Hinweis bleibt klein mit „Zurücknehmen“, der feste Satz bleibt. In Bericht und Sicherung enthalten. | `testTheOwnerCanLift…`, `testTheFurnitureListing…` |
| k2 Datenschutz-Datei | „Other User Content“, nicht verknüpft, kein Tracking, App-Funktion. | `testPrivacyFileNames…` |
| k3 Auktionshaus | Nicht mehr genannt, solange der Hinweis offen ist; ebenso der Gutachter-Hinweis bei Möbeln. | `testNoAuctionHouse…` (Regel, Fundstücke) |
| k4 Sicherung | Beschädigte Personen zählen mit. | `testABrokenEntry…` |
| k5 Möbel-Beispiel | Währungsfeld in der Tabelle leer. | `testTheFurnitureExample…` |

**Geprüft unter Linux (mit Ersatzteilen):** 28 Tests aus `NachpruefungTests`, 31 aus `FundwertTests`, 18 aus `PruefungTests`, 16 aus `FurnitureTests`, 0 Fehler. Zwei neue Darstellungstests und sechs alte Tests liefen dort nicht. Proxy 97 Tests ohne Fehler, Typprüfung und `check_strings.py` ohne Fehler. Dabei fiel eine Zeile in `Backup.swift` auf, die der Übersetzer nicht verarbeiten konnte; sie ist geändert.

**Entscheidungen**
- Aufgehoben sind nur die Gruppen, die dann dastehen. Meldet eine neue Einschätzung oder eigene Angabe eine weitere, erscheint der Hinweis wieder.
- Die KI nennt bei einem Hinweis keinen Verkaufsweg. Nach dem Aufheben steht deshalb „Die Einschätzung nennt für dieses Stück keinen Verkaufsweg“ statt „Behalten“; der Möbel-Anzeigentext entsteht dann aus der Bestimmung.
- „Römische Münze“ und Ähnliches zählt nur, wenn Zeit und Gegenstand zusammen genannt sind. Bei Möbeln zählen Kulturgut-Wörter außer Ikonen nur über die KI. Alte Gefäße ohne solche Wörter deckt nur der feste Satz ab.
- Antworten der KI auf Fragen zum Stück tragen den festen Satz nicht.

**Offen**
- Vor dem Hochladen veröffentlichen: Rezepte `antique` und `furniture`.
- App Store Connect: Geräte-Kennung und „Andere Benutzerinhalte“ angeben.
- Neue Texte in sieben Sprachen nicht gegengelesen.

**Quellen Kulturgut (nur über die Websuche gefunden, Seiten nicht im Volltext gelesen):** [Kulturgutschutzgesetz](https://www.gesetze-im-internet.de/kgsg/BJNR191410016.html), [§ 41](https://www.gesetze-im-internet.de/kgsg/__41.html), [§ 42](https://www.gesetze-im-internet.de/kgsg/__42.html), [Handreichung der Bundesregierung](https://www.bundesregierung.de/resource/blob/974430/445498/25fefab3862065478b87ab635c69ed2d/2017-05-10-handreichung-kgsg-kurzfassung-data.pdf?download=1). Fundmeldung regeln die Länder; die App nennt deshalb keine Vorschrift.

---

# Runde 1

**Stand:** Zweig `claude/fundwert-leitbild`, Commit `61d348c47667ebad5ad8e846a25ad5df1e0e1cb8` (vorher `83be11f453a2b0b519cfa6b4ea50c49a8927ef09`).
**Prüfzweig:** `claude/pruef-fundwert1`, Commit `146f8dc2cf98a4f2bfdc861badf388847c80b629`.
**Läufe:** Bau und Tests [52203833629](https://github.com/nielspiter/Neue-App/actions/runs/52203833629), voller Fotosatz [52203850713](https://github.com/nielspiter/Neue-App/actions/runs/52203850713).
Stand bei Übergabe (28.12., etwa 02:52 Wien): Übersetzungen und Proxy-Tests im Lauf ohne Fehler; Bau der App und Fotos warten noch auf einen Mac von GitHub. **Ob die App baut und alle Tests durchlaufen, ist damit offen.**

## Was geprüft ist und was nicht
- KI-Rezepte: alle 97 Proxy-Tests ohne Fehler, Typprüfung ohne Fehler. `check_strings.py`: Übersetzungen in Ordnung.
- Rechen- und Textlogik mit Swift unter Linux gebaut und ausgeführt, mit Ersatz für Speicher, KI-Dienst und Kern-Teile: 21 der 22 neuen Tests, dazu 31 Tests aus `FundwertTests`, 18 aus `PruefungTests`, 16 aus `FurnitureTests`, ohne Fehler. Einzelne alte Tests brauchen Oberfläche und liefen dort nicht mit.
- **Die Oberfläche (SwiftUI), die echte Datenbank und die Übernahme vorhandener Daten hat erst der Lauf auf GitHub zu zeigen.** Unter Linux ist davon nur die Schreibweise geprüft.
- Mit der echten KI wurde nichts geprüft.

## Schwere und mittlere Punkte
| Punkt | Änderung | Test (`NachpruefungTests`) |
| --- | --- | --- |
| N1 Beispiel als eigenes Ergebnis | Beispieldaten gibt es nur noch in der Entwicklerfassung mit Foto-Startargument (`Beispiel.swift`). Ohne Adresse erscheint „Einschätzung gerade nicht möglich, nichts gezählt“; Neu einschätzen, Fragen und Möbel ebenso. Schon gesicherte Beispiele werden beim Start und nach dem Einspielen einer Sicherung erkannt (Prüfsummen aller 50 je ausgelieferten Fassungen), als „Beispiel, zählt nicht mit“ gezeigt und aus Summe, Aufteilen, Abzeichen, Kaufrat und Tabellenwerten herausgehalten. Gelöscht wird nichts; „Neu einschätzen“ macht daraus eine echte Einschätzung. | `testWithoutTheService…`, `testAnalysisWithoutAddress…`, `testSavedExamples…` (8 Sprachen), `testARealAssessment…` |
| N2 Datenschutz-Datei | `FileTimestamp` mit `C617.1` ergänzt; dazu die zufällige Geräte-Kennung als „Device ID“ (nicht verknüpft, kein Tracking), die bisher fehlte. | `testPrivacyFileNames…` |
| N3 Elfenbein, Waffen, Zeichen | Feste Wortliste in 8 Sprachen (`Klaerung.swift`) und neues Feld `clarify_before_sale` in beiden KI-Rezepten. Bei Treffer: Hinweis „Vor dem Verkauf klären“ mit Leitfaden; kein Verkaufsweg, Anzeigentext, Anfragetext, eBay-Verweis und kein Kaufrat. Auch im Bericht. | `testProtectedPieces…`, `testOrdinaryPiecesStayFree`, `testNothingIsSold…`, `testTheHintNeverClaims…`, je ein Proxy-Test |
| N4 Aufteilen | Jedes zugeteilte Stück ohne Wert steht als Zeile da („Gemälde: noch ohne Wert, bei Bernd“), in App und geteilter Liste. „Gerecht verteilt“ nur, wenn alles zugeteilt ist und einen Wert hat. „Unbekannt“ statt 0. PDF und Tabelle der Sammlung nennen unklare Stücke und Währungen. | `testAnUnclearPainting…`, `testOnlyOpenPieces…`, `testForeignCurrency…` |

## Kleine Punkte
| Nr. | Änderung | Test |
| --- | --- | --- |
| k1 Metallwert | Fester Satz bei Silber und Schmuck: Stempel suchen, wiegen, beim Händler fragen. Keine Zahl. | `testSilverAndJewelry…` |
| k2 Andere Währung | Eigener Text mit Währung statt „Wert unklar“. | `testForeignCurrency…` |
| k3 PDF und Tabelle | Währungen genannt, statt 0 „Noch keine Summe“, neue Spalte „Währung“. | `testMixedCollection…` |
| k4 Cent | 12,50 bleibt 12,50, auch beim Wiederöffnen, in 8 Sprachen hin und zurück. | `testCentsSurvive…` |
| k5 Kleine Preise | Stufen 1, 2, 3; Gebot nie über dem verlangten Preis; Preise unter 1 lassen sich prüfen. | `testSmallAmounts…` |
| k6 Ausgleich | Satz „gerundet, Unterschiede unter 5 € weggelassen“, mit Währung. | `testTheSettlement…` |
| k7 Summe | „3 nicht mitgezählt“ steht direkt bei der Summe. | Zahl in `testMixedCollection…`; die Anzeige selbst nur im Foto |
| k8 Alle Fotos | Alle Fotos einer Einschätzung werden gesichert, gezeigt, sind einzeln entfernbar, stehen im Bericht und gehen bei Neu einschätzen und Fragen mit (höchstens 4). | `testAllPhotos…` |
| k9 Sicherung | Beschädigte Einträge werden übersprungen und gezählt; Inserat-Erinnerung wird neu gesetzt. | `testABrokenEntry…` |
| k10 Gebot | Selbst nachgesehener Wert geht der Schätzung vor. | `testTheOwnLookedUpValue…` |
| k11 Möbelpreise | Gleiche feste Stufen, auch bei schon gesicherten Möbeln. | `testFurnitureUsesTheSameSteps` |

**Entfernter Darstellungstest:** `testPieceStandsBesideATooNarrowRange` prüfte eine Regel, die es nicht mehr gibt. Ersatz für die neue Regel: `testPieceNeverVanishesOnNarrowRanges` (läuft erst auf GitHub).
**Zusätzlich:** „Alle Daten löschen“ entfernt auch schon zugestellte Inserat-Mitteilungen. Sieben neue Fotos (`-shotCase clear | open | example`).

## Ursache der roten Läufe vom 22./23.12.
- 51171655777, 51208862418, 51171836585: GitHub teilte keinen Mac zu („job was not acquired by Runner“). Kein Fehler der App. Der Prüfzweig nutzt deshalb `macos-26-intel`.
- 51129139731: `testLanguageSwitchReachesPaywallBadgesAndCoreTexts` erwartete einen alten Text; war im folgenden Commit schon angepasst.
- 51170571934, 51129410804, 51021085681: abgebrochen.

## Entscheidungen
- Alte Beispiele werden gekennzeichnet statt gelöscht, weil eigene Fotos und Notizen daran hängen können.
- Die Hinweise sagen nie „erlaubt“ oder „verboten“, nur „je nach Land gelten Regeln, vorher bei der zuständigen Behörde fragen“.
- Bei Bildern, Figuren, Porzellan und Spielzeug zählt eine dargestellte Waffe nicht, eigene Angaben schon. Bei Möbeln zählt eine Waffe nur, wenn die KI sie meldet. Mehrdeutige Wörter („Büchse“, „Karabiner“) lösen nichts aus.
- Datenblatt, Datenschutzseite und Store-Texte (acht statt sieben Leitfäden) sind nachgezogen.

## Offen
- **Vor dem Hochladen zu veröffentlichen: Rezepte `antique` und `furniture`** (`proxy.yml`). Ohne das greift bei N3 nur die Wortliste.
- Die Wortliste erkennt nicht alles; das steht auch im Leitfaden.
- In App Store Connect muss bei den Datenschutz-Angaben die Geräte-Kennung zur Datei passen.
- Die sieben nicht deutschen Fassungen der neuen Texte hat niemand gegengelesen.

## Quellen (Stand 28.12.2026, über die Websuche gefunden)
- Elfenbein: [EU-Leitfaden 2021/C 528/03](https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:52021XC1230(03)), [EU-Kommission, 16.12.2021](https://germany.representation.ec.europa.eu/news/kommission-will-elfenbeinhandel-der-eu-weiter-einschranken-2021-12-16_de), [Bundesamt für Naturschutz](https://www.bfn.de/regelungen)
- Waffen: [Waffengesetz](https://www.gesetze-im-internet.de/waffg_2002/WaffG.pdf), [§ 20](https://www.gesetze-im-internet.de/waffg_2002/__20.html), [Polizei Berlin, geerbte Waffen](https://www.berlin.de/polizei/_assets/service/hinweise-fuer-personen-die-waffen-geerbt-haben.pdf)
- Zeichen: [§ 86a Strafgesetzbuch](https://www.gesetze-im-internet.de/stgb/__86a.html)
