# 27.12., Funktion nach Umbau: Wohnidee (Etapio, Zimmer einrichten)

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext gelesen, Übersetzungsprüfung und Tests des KI-Rezepts ausgeführt. Kein iPhone, kein Mac, keine echte KI-Antwort. Die Swift-Tests der App liefen nicht; Rechenwege sind am Quelltext nachvollzogen.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter grüner Prüflauf | `f81ff23b4` (18.12.) | Läufe 50413543990 (CI) und 50413631407 (Fotos); 5 Tests im Quelltext |
| Letzte Läufe zum Hochladen | 18.12. und 19.12. (`9cdbefef1`) | 50267082321 und 50476640960, beide **fehlgeschlagen** |
| Letzter Stand mit grünen Tests laut Commit-Text | `94242b32d` (26.12., 02:05) | „77 Tests grün“, kein Lauf dazu bei GitHub |
| Heute | `c22d7d7b8` (26.12., 14:57) | **kein Prüflauf**; 7 Commits später, mehrere als „ungetestet“ bezeichnet; 79 Tests im Quelltext |

Zweig `claude/einrichten-leitbild`. Pfade ohne Ordner liegen unter `Apps/Wohnidee/Sources/` oder `Sources/Views/`, Kern = `Packages/PhotoCore/Sources/PhotoCore/`. „alt“ = `f81ff23b4`.

**Urteil: noch nicht bestanden.** Die App behauptet beim Foto nicht mehr, als sie kann, und Budget, Farbbedarf und Möbelabstände haben richtige Formeln. Ein schwerer Mangel (N1) trifft jeden Bau ohne KI-Adresse. Dazu kommen fünf mittlere (N2 bis N6). Der heutige Stand ist ungetestet.

## 1. Was die App zum Foto leistet und was nur Beispiel ist

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Kein umgestaltetes KI-Bild; die App liefert Schritte, Farben, Preise und Stellen im Foto | bestanden, wird nirgends versprochen | STORE.md:8 „Fassung 1 ohne Bild der Umgestaltung“ |
| Farbprobe färbt die Wand auf dem iPhone | bestanden, heißt „Farbprobe, nur die Wand“, nie „Nachher“ | WallPaint, PaintView |
| Beispielbilder gekennzeichnet | bestanden: „Beispielbild“, „Beispiel nach Schritt n“, „Beispiel, fertig“, auch auf der Bezahlseite | StylePickerView, IdeasView, EtapioPaywall |
| Stellen im Foto als geschätzt bezeichnet | bestanden | ProposalView |
| Eigenes Foto zeigt nie ein Beispielergebnis | **nicht bestanden** | N1 |
| Text „zurzeit nicht möglich“ | **fehlt in der App**; der Kern hätte eine Meldung, sie kommt hier nie | N1 |

## 2. Funktionen vorher und heute

| Funktion | Heute | Ergebnis, Beleg |
|---|---|---|
| Foto, Stil, Budget, Vorschlag; Fassade, Garten, Farbe, „Ein Teil ändern“, Stil aus einem Foto | da, dazu Korrektur | bestanden am Quelltext, StylePickerView, Recipe |
| Farbkarte teilen | da | bestanden, ProposalView:629, Models:100 |
| Farbcodes mit einem Tipp kopieren | eigener Knopf weg, Kopieren über „Teilen“ | klein |
| Budgetvergleich im Vorschlag („passt“, „bis zu … darüber“) | Text weg, nur Spanne und Marke am Balken | klein, K2 |
| Fahrplan, Abhaken, Nachher-Foto, Teilen, Abzeichen | da | bestanden, PlanTab, RoomsView; Rest N3 |
| Neu: eigene Räume und Schritte, Einkaufsliste, Ausgaben, Farbprobe, Möbel stellen, Foto vom Stand | da | bestanden bis auf N2, N3, N6 |

**Keine Hauptfunktion ist verloren.**

| Prüfpunkt | Ergebnis | Beleg |
|---|---|---|
| Budget: bezahlt, geplant, Rest, „mind.“/„bis zu“; Schritt löschen rückt die Haken mit | bestanden | Etappen:177-235, mehrere Tests |
| Preis als Spanne, vertauschte und negative Werte abgefangen | bestanden | Models:55-57 |
| Herkunft der Preise | bestanden im Vorschlag („grobe Schätzungen, keine Angebote“); Einkaufsliste K3 | `result.disclaimer` |
| Farbbedarf: Fläche × Anstriche ÷ Reichweite, auf halbe Liter aufgerundet | Formel bestanden, Verhalten N2 | WallPaint:1470-1487, Test |
| Möbel: Abstände, Überschneidung, Türbereich | bestanden | RoomPlan, Tests |
| Einheiten: cm, m², Liter, Euro in allen Sprachen | bestanden für den EU-Markt | |
| Ohne Netz: Meldung mit „Noch einmal“, Fotos bleiben, nichts gezählt | bestanden am Quelltext | Kern ScanFlow |
| Farbprobe, Möbel, eigene Räume, Einkauf ohne Netz | bestanden | rechnet auf dem Gerät |
| Gratis: 3 Vorschläge; unbrauchbares Foto, Netzfehler und bis zu 3 Korrekturen zählen nicht | bestanden | Kern ScanFlow:675-678 |
| Erinnerung vor Testende | bestanden am Quelltext | EtapioPaywall:262, 328 |
| 8 Sprachen | bestanden, „Übersetzungen OK“, 391 Texte je Sprache | `scripts/check_strings.py` |
| C617.1 im Datenblatt | **nicht bestanden** | N5 |
| Was das Gerät verlässt | Datenschutzseite vollständig; Liste in der App lückenhaft | K8 |

## 3. Mängel

### N1, schwer: Ohne KI-Adresse zeigt das eigene Foto ein Beispielergebnis und verbraucht einen Gratisvorschlag
- **Häufigkeit:** Jedes Foto, aber nur in einem Bau ohne Adresse. Mit Adresse tritt es nicht auf. Der Ablauf zum Hochladen bricht ohne Adresse nicht ab, er warnt nur (`testflight.yml:52`).
- **Ablauf:** Eigenes Foto machen, Vorschlag starten. Über dem eigenen Zimmer stehen fünf Schritte und Nummern aus dem Beispielzimmer. Nur eine kleine Zeile sagt „Beispiel, nicht aus Ihrem Foto“ (ProposalView:271). Der Vorschlag lässt sich sichern, der Zähler steigt.
- **Ursache:** WohnideeApp:21 übergibt das Beispiel immer. Kern `AnalysisClient.swift:111-116` liefert es ohne Adresse zurück, Kern `ScanFlow.swift:677-678` zählt es.
- **Lösung:** Beispiel nur bei automatischen Bildschirmfotos übergeben. Dann greift die vorhandene Meldung des Kerns, nichts wird gezählt. Text: „Zurzeit nicht möglich, es wurde nichts verschickt“. Beim Hochladen ohne Adresse abbrechen.
- **Test:** Ohne Adresse und ohne Bildschirmfoto-Start: Fehler statt Ergebnis, Gratiszähler bleibt 0.

### N2, mittel: Farbbedarf wird beim erneuten Öffnen falsch
- **Häufigkeit:** Immer, wenn man den Bedarf eingestellt hat und die Farbprobe später noch einmal öffnet; naheliegend beim Vergleichen von Farbtönen.
- **Ablauf A (mit Möbelplan):** Mehrere Wände einstellen, z. B. 6,5 Liter, sichern. Später nur den Farbton ändern und sichern: Es wird wieder mit einer Wand gerechnet, die kleinere Literzahl landet in Schritt und Einkaufsliste. Es wird zu wenig Farbe gekauft.
- **Ablauf B (ohne Möbelplan):** Die Seite zeigt den Startwert, gespeichert bleibt die alte Zahl. Anzeige und Einkaufsliste widersprechen sich.
- **Dazu:** Vor jeder Eingabe steht groß „3 Liter für 10 m² Wand“ (angenommen 4 m × 2,50 m) ohne das Wort „angenommen“. Annahmen dürfen nicht als Tatsache erscheinen.
- **Ursache:** PaintView:38-40 beginnt immer neu, PaintView:319 überschreibt die Liter; Wandlänge, Fenster, Anstriche und Reichweite werden nicht gespeichert.
- **Lösung:** Die Angaben mit der Farbprobe speichern. Bis zur ersten Eingabe „Beispiel: eine Wand, 4 m × 2,50 m“ schreiben.
- **Test:** 6,5 Liter sichern, neu öffnen, nur den Ton ändern, sichern: weiter 6,5 Liter.

### N3, mittel: „Gekauft“, „Bezahlt“ und „Erledigt“ widersprechen sich
- **Häufigkeit:** Gelegentlich, bei jedem Zurücknehmen oder Nachtragen eines Preises.
- **A:** Im Schritt „Bezahlt 120 €“ eintragen, Schalter „Gekauft“ aus lassen: Das Budget zählt 120 €, die Einkaufsliste führt die Sache weiter als „Noch zu kaufen“ (StepEditor:180, Etappen:187, Shopping:56).
- **B:** „Doch nicht gekauft“: Der bezahlte Betrag bleibt im Budget; beim nächsten Abhaken fragt die App nicht mehr nach dem Preis (PlanTab:222-232, Models:310). Laut Kommentar Absicht, für Nutzer aber eine falsche Summe ohne Hinweis.
- **C:** Schritt versehentlich abgehakt und wieder geöffnet: Er bleibt gekauft und bezahlt und fehlt unter „Noch zu kaufen“.
- **Lösung:** Betrag eintragen setzt „Gekauft“. Beim Zurücknehmen einmal fragen: „Betrag von 120 € auch entfernen?“
- **Test:** je Fall Budget und Einkaufsliste nach Hin und Zurück vergleichen.

### N4, mittel: Sicherheitshinweise fehlen
- **Häufigkeit:** Bei Lampen und Regalen, also in vielen Vorschlägen.
- **Bestanden:** Die KI darf Fenster, Türen, Wände, Wasser und Leitungen nicht versetzen (`proxy/src/recipes/interior.ts`). Mietwohnung wird abgefragt und mitgeschickt, der Hinweis auf den Mietvertrag vor dem Streichen steht im Vorschlag.
- **Fehlt:** Lampe anschließen (Sicherung aus, Fachkraft), Bohren (Leitungen in der Wand, passender Dübel), hohe Möbel gegen Kippen sichern, Streichen auf Leiter oder an der Fassade, Genehmigung bei Fassade und Mehrfamilienhaus. Weder KI-Anweisung noch App sagen etwas dazu. „Kaufen oder Hilfe holen“ erklärt den Grund nicht.
- **Lösung:** Fester kurzer Satz in der App je Schrittart Licht und Möbel sowie bei Fassade, unabhängig von der KI. In die KI-Anweisung: Festanschluss nie als „selbst machbar“.
- **Test:** Schrittart Licht zeigt den Stromhinweis; Rezept-Test auf die neue Regel.

### N5, mittel: C617.1 fehlt im Datenblatt für Apple
- **Ursache:** `Apps/Wohnidee/Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1. Der Kern liest Dateidaten (`AI/ResultCache.swift`, `modificationDate`). Nutzer merken nichts, Apple kann den Upload beanstanden.
- **Lösung:** Eintrag für Dateizeitstempel mit C617.1 ergänzen. **Test:** Datei auf beide Einträge prüfen.

### N6, mittel: Eingaben gehen beim Schließen ohne Rückfrage verloren
- **Häufigkeit:** Gelegentlich, z. B. Wischen nach unten beim Tippen.
- **A:** Neuer Schritt, neuer Raum: Wischen oder „Abbrechen“ verwirft alles ohne Rückfrage (StepEditor, ManualRoomSheet).
- **B:** Farbprobe: Das X verwirft alle Tipps ohne Rückfrage (PaintView:126); „Möbel stellen“ fragt dagegen nach.
- **C:** Der Vorschlag wird erst mit „Raum sichern“ gespeichert, der Gratisvorschlag ist dann schon verbraucht. Schließen fragt nach (ProposalView:115-119); beendet aber iOS die App vorher, ist der Vorschlag nicht mehr auffindbar.
- **D:** Nach „neues Foto vom Stand“ die Farbprobe öffnen und ohne Tipp „Sichern“ drücken: Farbton und Liter verschwinden aus Farbprobe und Schritt, obwohl sie laut Kommentar bleiben sollen (Models:344-351, PaintView:322).
- **Lösung:** Rückfrage bei geänderten Eingaben, Vorschlag sofort als Entwurf sichern, „Sichern“ ohne Tipp lässt den Farbton stehen.
- **Test:** D als Modelltest; Entwurf überlebt einen Neustart.

### Kleine Mängel
- **K1** Beträge nur in ganzen Euro; eingefügtes „49,90“ wird 4990 € (StepEditor:195). Die Zifferntastatur hat kein Komma, daher selten.
- **K2** Liegt der KI-Vorschlag über dem Budget, warnt kein Satz mehr; die App prüft die KI-Vorgabe nicht nach.
- **K3** Einkaufsliste, Summe „Noch zu kaufen“ und geteilter Text nennen die Preise nicht „geschätzt“.
- **K4** „Anderen Stil probieren“ nimmt immer das erste Foto, nicht das neueste; der neue Raum heißt gleich.
- **K5** Nach einem neuen Foto mit anderem Ausschnitt sitzen die Nummern an der alten Stelle.
- **K6** Möbel stellen: nur 5-cm-Schritte ohne Zahleneingabe, Raum 1 bis 12 m und nur rechteckig, Möbel höchstens 4 m. Ein Maß wie 392 cm geht nicht.
- **K7** Speicherfehler werden überall still verschluckt (`try? context.save()`).
- **K8** „Was wird übertragen?“ in der App nennt Sprache, Land und zufällige Gerätekennung nicht; die Datenschutzseite nennt alle drei. SOLL Abschnitt 8a ist veraltet.
- **K9** „Alle Daten löschen“ lässt Gratiszähler, einen Merker und die geplante Erinnerung stehen und sagt das nicht (RootView:165-172). Es löscht sofort, das Löschen eines einzelnen Raums wartet dagegen kurz: möglicher Absturz bei zuvor geöffnetem Raum, unsicher, nur am Gerät prüfbar.
- **K10** Ladentext „bleiben nur auf Ihrem iPhone“ erwähnt die iCloud-Sicherung des iPhones nicht.
- **K11** In Datenschutz- und Hilfeseite stehen noch Platzhalter für Name, Anschrift und E-Mail; vor dem Einreichen ausfüllen.
- **K12** Das KI-Rezept auf dem Sammelzweig (`870de4ef4`) ist Fassung 1 ohne Stellen im Foto, dieser Zweig hat Fassung 2. Wird der Vermittlungsdienst vom Sammelzweig veröffentlicht, fehlen Nummern im Foto und die automatische Farbprobe. Die App verträgt das. Vor dem Hochladen abgleichen.

## 4. Tests

Die Angabe „nur 5 Tests“ ist veraltet: 5 waren es in `f81ff23b4`, heute sind es **79**. Alle fünf alten Testnamen sind noch da, keiner wurde entfernt. Zahlen für Beispielpreise und Budgetstufen wurden an die neue App angepasst; eine Abschwächung habe ich nicht gefunden, die alten Prüfungen aber nicht Zeile für Zeile verglichen. KI-Rezept: 5 von 5 Tests grün (selbst ausgeführt).

**Ungetestete Rechenteile:** Farbbedarf beim Wiederöffnen (N2); bezahlt ohne gekauft, Zurücknehmen mit Preis (N3); Beträge mit Komma; Vorschlag über dem Budget; Abstände bei gedrehten Türen in linker und rechter Wand; Summe der Einkaufsliste über mehrere Räume.

**Ungetestete Speicherteile:** Sichern und Neuladen eines Raums aus einer echten Datei (nur im Arbeitsspeicher getestet); Übernahme alter Datenbestände; Sichern aus dem Vorschlag; Foto vom Stand und danach Farbprobe sichern; „Alle Daten löschen“ über alle Schlüssel; Gratiszähler und Verhalten ohne KI-Adresse oder Netz in dieser App.

## 5. Nicht prüfbar, wartet auf Fotos

- **Nicht prüfbar:** Bau und die 79 Tests zum heutigen Stand, Güte echter KI-Vorschläge, Kamera, Käufe, Erinnerung, Löschen am Gerät, ob ein hochgeladener Bau die KI-Adresse enthält, welche Rezeptfassung veröffentlicht ist.
- **Wartet auf Fotos:** Vorschlag, Farbe testen, Möbel stellen, Fahrplan und Einkauf, Bezahlseite, fertiger Raum.

**Reihenfolge:** N1, N2, N3, N4, N5, N6, dann ein Prüflauf für den neuen Stand.

---

# 28.12., Funktion nach Lauf 1

Frischer Prüfer, nichts gebaut. Stand `d09797e21` (Zweig `claude/einrichten-leitbild`) gegen `c22d7d7b8`. Nur Funktion, keine Design-Noten.

**Urteil: nicht bestanden, nur wegen P1 (mittel, neu).** N1 bis N6 sind am Quelltext im gemeldeten Ablauf behoben. Offen bleibt der Beleg durch Xcode.

**Prüflauf:** CI 52193501918 und Fotos 52193500966 auf `claude/pruef-wohnidee1` (App-Stand gleich, nur zwei Ablaufdateien anders). Übersetzungen und Proxy grün, der App-Bau wartete bei Abgabe noch auf einen Mac. **Es gibt also noch keinen Bau und keinen Testlauf zu diesem Stand.**

**Selbst ausgeführt (Linux):** Rechenteile (Budget, Einkaufsliste, Farbbedarf, Beträge, Maße, Hinweise) aus diesem Stand übersetzt und mit eigenen Fällen gerechnet; `check_strings.py` OK; 429 Texte in 8 Sprachen mit gleichen Platzhaltern. Oberfläche und Speicherteile nur gelesen: kein Typ- oder Übersetzungsfehler gefunden. Das ersetzt den Bau nicht.

## N1 bis N6

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 kein Beispiel als eigener Vorschlag | bestanden am Quelltext | WohnideeApp:21 übergibt `DemoProposal.scanResult` (Models:145), ohne Bildschirmfoto-Start `nil`. Kern AnalysisClient:111 meldet dann „nicht eingerichtet“, vor Zählung und Versand. Einziger anderer Weg zum Beispiel ist die gekennzeichnete Beispielseite (IdeasView:243), sie sichert nichts |
| N1 Meldung | bestanden | „Zurzeit nicht möglich. Es wurde nichts verschickt.“ in 8 Sprachen |
| N2 Menge nach Wiederöffnen | bestanden, nachgerechnet | 14 m Wand: 10 l, neu geöffnet 10 l, auf 1 Anstrich geändert 5 l, die kleinere Menge wird benannt |
| N2 Annahme | bestanden, aber siehe P1 | „Angenommen: eine Wand …“, wird nicht als eigene Menge gesichert |
| N3 ein Stand je Posten | bestanden, nachgerechnet | 1.500 Zufallsfolgen mit 60.000 Schritten (anlegen, löschen, abhaken, kaufen, zurücknehmen, wieder öffnen, bearbeiten) gegen eine eigene Rechnung: keine Abweichung bei bezahlt, offen, Rest, Haken und beiden Listen; nie ein Posten in beiden Listen |
| N4 Hinweise | bestanden, kleine Lücken P2, P3 | Lampe, Regal, Schrank, Spiegel, Vorhang, Streichen, Fassade richtig; Sofa, Stuhl, Nachttisch ohne Hinweis |
| N5 C617.1 | bestanden | Datei gelesen, gültig, CA92.1 und C617.1 |
| N6 nichts verloren, nichts doppelt | bestanden am Quelltext | Kern ScanFlow:677 fragt die App vor dem Zählen, dort wird gesichert (RootView:99). Korrektur ersetzt denselben Raum; unbrauchbares neues Ergebnis löscht den alten Vorschlag nicht (RootView:130); Abbruch während der Auswertung zählt nicht |
| Beträge | bestanden, nachgerechnet | 49,90 → 50; 1.299,00, 1'299.00, 1’299.00 und 1 299,00 (auch mit schmalem Leerzeichen) → 1299; Rundung steht am Feld |
| Alte Daten | bestanden | Keine neuen Felder in `SavedRoom`; `need` darf fehlen, alte Liter bleiben; alter Betrag ohne Haken gilt als bezahlt |
| K1 bis K10, zwei Verluste | umgesetzt | K11 (Platzhalter) und K12 (Rezeptfassung) bleiben Auflagen vor dem Hochladen |

**Tests:** 115 im Quelltext (79 alt, 36 neu). Die alte Testdatei ist unverändert, nichts abgeschwächt oder entfernt.

## Mängel

### P1, mittel, neu: Die App verspricht die Farbmenge auf der Einkaufsliste, oft kommt sie dort nie an
- **Häufigkeit:** Alltag. Betrifft jeden Raum ohne KI-Schritt der Art „Streichen“: alle von Hand angelegten Räume, auch mit eigenem Schritt „Wand streichen“ (eigene Schritte bekommen immer die Art „decor“, StepEditor:50), und jeden Vorschlag, der kein Streichen enthält.
- **Ablauf:** Raum von Hand anlegen, Foto dazu, „Farbe testen“, Bedarf öffnen. Dort steht „Stellen Sie Ihre Wände ein, dann kommt die Menge auf die Einkaufsliste.“ 14 m einstellen, sichern. In der Einkaufsliste steht weder Farbton noch Menge, und es kommt kein Hinweis. Nachgerechnet: 10 l gesichert, Liste ohne Farbe.
- **Folge:** Falsche Aussage; die Farbe fehlt beim Einkauf.
- **Ursache:** `applyPaint` (Models:344) bricht ohne Schritt der Art „paint“ still ab. Das war schon vorher so, neu ist das Versprechen (`need.assumed.d`, PaintView, in allen 8 Sprachen).
- **Lösung:** Fehlt der Schritt, beim Sichern anbieten: „Schritt ‚Wand streichen‘ mit 10 l anlegen?“. Der Schritt muss auch ohne Preis in der Einkaufsliste stehen. Eigene Schritte, deren Name Streichen nennt, als „paint“ behandeln. Kleinste Lösung: Satz nur zeigen, wenn es einen offenen Streich-Schritt mit Preis gibt, sonst „dann merkt sich die App die Menge“.
- **Test:** Raum ohne Streich-Schritt, eigene Wände einstellen, sichern: Menge steht in der Liste, oder der Satz erscheint nicht.

### Klein
- **P2** „Klebehaken, hält ohne Bohren“ bekommt den Hinweis „Vor dem Bohren Leitungen suchen“: Die Suche findet „bohr“ auch in „ohne Bohren“ (Sicherheit:29). Bei Mietern naheliegend, aber harmlos. Verneinung ausnehmen.
- **P3** Unpassend oder fehlend: Teppich, Pouf und Lowboard der Art „Möbel“ sowie „Nouveau lit“ bekommen „Hohe Möbel gegen Kippen sichern“; „Nuove tende“ und „TV an die Wand“ bekommen keinen Bohrhinweis. „lit “ und „tende “ werden nur mit Leerzeichen dahinter erkannt.
- **P4** Ergänzt jemand die Farbnotiz am Schritt („… 6,5 l, Baumarkt“), erreicht eine spätere neue Menge die Liste nicht mehr, ohne Hinweis (Models:346). Alt, seit N2 naheliegender.
- **P5** Ist die eigene Wand zufällig genau so groß wie angenommen, muss man einen Wert ändern und zurückstellen, damit die Menge gilt. Knopf „Stimmt so“ genügt.

## Nicht prüfbar
Bau und alle 115 Tests mit Xcode, Kamera, Käufe, Erinnerung, Löschen bei zuvor geöffnetem Raum, Meldung bei vollem Speicher, echte KI-Antworten.
**Wartet auf Fotos:** Bedarf mit „Angenommen“, Hinweise am Schritt, Rückfragen beim Zurücknehmen, Frage nach dem Ausschnitt, Maßeingabe (für die Rückfragen gibt es laut Bauer keine Motive).

**Vor dem Hochladen:** KI-Adresse gesetzt (der Ablauf warnt nur), Rezept Fassung 2 veröffentlicht, Platzhalter in Datenschutz- und Hilfeseite ausgefüllt.

**Nächster Schritt:** CI 52193501918 abwarten, P1 beheben, P2 bis P5 mitnehmen.

---

# 28.12., Nachbesserung Lauf 1

Stand `e2d5dcf09` gegen `d09797e21`, gleicher Prüfer wie beim Abschnitt davor. Nur die Änderungen.

**Urteil: Funktion am Quelltext bestanden, Vorbehalt Xcode.** P1 ist behoben, kein schwerer oder mittlerer Mangel mehr. Bau und Tests fehlen: CI 52197125068 (Prüfstand `1d8ac4ee3`, App gleich) wartete bei Abgabe noch auf einen Mac, der ältere Lauf 52193501918 wurde abgebrochen. Erst ein grüner Lauf macht das Urteil endgültig.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| P1 Menge auf der Liste | bestanden, nachgerechnet | In 8 Sprachen je vier Fälle: ohne Schritt mit „Ja“, eigener Schritt vorher, eigener Schritt danach, „Nur hier merken“. Die Menge steht genau dann in der Liste, wenn sie soll, auch ohne Preis („Preis offen“). Der Satz auf der Seite richtet sich danach (Farbziel `promise`) |
| P1 Zufallsfolgen | bestanden | 3.000 Folgen, rund 120.000 Schritte mit Farbe, Preis, Kaufen, Zurücknehmen, Löschen, Probe entfernen: Budget und Listen widersprechen sich nie, Farbe nie doppelt. Eine seltene Abweichung zur eigenen Rechnung: R4 |
| P2 „ohne Bohren“ | bestanden | hohe Möbel behalten den Hinweis |
| P3 flache Möbel, Vorhänge, TV | gemeldete Fälle bestanden | Teppich, Pouf, Lowboard ohne Hinweis; „Nuove tende“, „TV an die Wand“ mit Hinweis; siehe R1 |
| P4 eigene Notiz | bestanden am Quelltext | Frage mit altem und neuem Text, eigener Text bleibt |
| P5 „Stimmt so“ | bestanden am Quelltext | nur bei reiner Annahme |

**Gelesen:** Oberfläche, Speicherteile und neue Tests, kein Typ- oder Übersetzungsfehler gefunden. `check_strings.py` OK, 444 Texte mit gleichen Platzhaltern in 8 Sprachen. Vorhandene Tests unverändert; die neuen Tests des Bauers habe ich gelesen, nicht ausgeführt.

## Einordnung: „bis zu … über dem Budget“ bei fehlendem Farbpreis
Ja, der Satz ist dann falsch, aber **klein**. Nachgerechnet: Budget 500 €, Schritte 400–600 €, Farbe ohne Preis: „bis zu 100 € über dem Budget“, mit Farbe kann es mehr sein. Nötig sind drei Dinge zugleich: eine Spanne, die das Budget kreuzt, ein Farbschritt und kein Preis dafür. Der Fehler beträgt nur den Farbpreis, die App sagt schon, dass es über das Budget gehen kann, und die Einkaufsliste nennt den fehlenden Preis. In den übrigen gerechneten Fällen stimmt der Text. Lösung: bei fehlendem Preis „kann über dem Budget liegen, Farbpreis fehlt noch“.

## Mängel, alle klein
- **R1, neu, zuerst beheben:** Hängende flache Möbel verlieren den Bohrhinweis. „Schwebendes Lowboard, an der Wand montieren“, „Lowboard an die Wand hängen“, „Floating TV unit“ und „Meuble TV suspendu“ haben jetzt gar keinen Hinweis, vorher hatten sie einen. Gelegentlich, und hier wird wirklich gebohrt; die App behauptet aber nichts Falsches. Lösung: „schwebend, hängend, an der Wand, floating, wall-mounted, suspendu …“ in Name und Beschreibung setzt den Bohrhinweis auch bei flachen Möbeln.
- **R2, neu:** „Yellow cabinet“ gilt als „low cabinet“ und verliert Kipp- und Bohrhinweis. Ebenso „Tv-kast hoog“. Nur ganze Wörter vergleichen.
- **R3:** Satz „bis zu … über dem Budget“, siehe oben.
- **R4, sehr selten:** Farbschritt ohne Preis gekauft, danach Farbprobe entfernt, danach Preis eingetragen: Der Schritt gilt wieder als „noch zu kaufen“ (StepForm, `bought` nur bei Dingen mit Preis).

**Strom:** kein Hinweis weggefallen; Wand- und Deckenlampe behalten ihn auch bei „ohne Bohren“.

**Wartet auf Fotos:** Frage beim Sichern der Farbe, „Preis offen“ in der Liste, „Stimmt so“, Frage zur eigenen Notiz.


---

# 28.12., Nachtrag: kleine Punkte und Kern-Pakete

Stand `b5ce5de02` gegen `e2d5dcf09`. **Am Quelltext bestanden: JA.**

- Sicherheitshinweise alt gegen neu, 10.296 eigene Kombinationen: 8.645 gleich, 1.276 mit mehr Hinweisen, 0 mit weniger, 375 mit ersetztem Hinweis.
- Ersetzt wurde: Strom+Leiter durch Strom+Bohren 214, Leiter durch Kippen+Bohren 140, Bohren+Leiter durch Kippen+Bohren 14, Strom+Bohren durch Strom+Kippen 7.
- Strom und Kippen gehen nie verloren, die Leiter weicht nur Schwererem.
- **Kern-Pakete:** vollständig übernommen. Der Satz „bis zu 14 Tage“ ist wahr. Texte zu Datenschutz und Zwischenspeicher stimmen mit dem Verhalten überein, `check_strings.py`: Übersetzungen OK, Importe vollständig.

**Klein:** Hoher TV-Schrank mit Beleuchtung und Bohren (die 7 Fälle): Der Hinweis auf Leitungen in der Wand weicht dem Kippen, obwohl Sichern gegen Kippen meist Bohren heißt. Selten. Lösung: bei Strom, Kippen und Bohren drei Hinweise zeigen oder Kippen und Bohren zusammenfassen.

**Nicht geprüft:** Dieser Stand mit Kern-Paketen wurde hier nicht mit Xcode gebaut, den Mac-Lauf habe ich nicht angesehen; Oberfläche und Gerät nicht geprüft.
