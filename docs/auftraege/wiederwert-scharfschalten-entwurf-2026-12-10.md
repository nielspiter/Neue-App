# Wiederwert: Entwurf „Scharfschalten“ (ohne Code)

Stand: 10.12.2026, Konto 1 Dauerlauf Wiederwert, auf e4wcma f7a94aa3 plus Stapel F+G+H (WW-0237–0245, Lauf ausstehend).
Nur Entwurf. Es wird nichts umgeschaltet, bevor der Inhaber je Punkt Ja gesagt hat. Eingereicht wird nur nach der
Freigaberegel der Messlatte.

## 1. Die Schalter heute

| Schalter | Ort | Ab Werk heute | Wirkt nur mit |
|---|---|---|---|
| `NewSurface` (neue Oberfläche, Stufe 1) | `Sources/NewSurface.swift`, `released = false` | App Store AUS, TestFlight EIN | – |
| `NewFlow` (Startseite mit Zahlen und Schritten, „Deine Börsen“ im Profil, „Börsen wählen“) | `Sources/NewFlow.swift` | überall AUS | NewSurface |
| `PreviewFlag.ads` („Anzeige je Börse prüfen und ändern“, Durchläufe Prüfen/Übergeben) | `Sources/PreviewPage.swift` | AUS | NewSurface |
| `PreviewFlag.after` („Nach dem Übergeben“ an der Sache, Löschbitte nach Verkauf) | ebenda | AUS | NewSurface |
| `PreviewFlag.earnings` („Erlös je Börse“ unter dem Ring) | ebenda | AUS | NewSurface |
| Seite „Vorschau“ im Profil | `PreviewPage.allowedInSource = true` + nur Test-Beleg | nur TestFlight | – |
| Name des Bereichs (`AreaName`) | Vorschau-Seite | ab Werk „Stapel“ | – |

## 2. Was ab Werk gelten würde (Vorschlag in Stufen)

Jede Stufe ist eine eigene Entscheidung des Inhabers und ein eigener Lauf mit Rundgang und Bedienhilfen-Prüfung.

| Stufe | Ab Werk EIN | Folge für Nutzer |
|---|---|---|
| A | `NewSurface.released = true` | Neue Oberfläche für alle (heute nur TestFlight). Voraussetzung für alles Weitere. |
| B | `NewFlow` ab Werk EIN | Startseite mit Zahlen und fünf Schritten; „Deine Börsen“ im Profil; „Börsen wählen“ für alle Sachen auf einmal; „Alle auswerten“ in „Fotos sortieren“; Löschbitte nach Verkauf auch für übergebene Anzeigen. |
| C | `PreviewFlag.ads` ab Werk EIN | „Anzeigen prüfen“ und „Übergeben“ führen in die neuen Durchläufe statt in die Häkchen-Tafel; Einstell-Hilfe folgt der geprüften Anzeige; Zählung „geprüft“ mit aktuellen Werten. |
| D | `PreviewFlag.after` ab Werk EIN | Karte „Nach dem Übergeben“ an jeder Sache; Änderungen seit dem Übergeben. |
| E | `PreviewFlag.earnings` ab Werk EIN | „Erlös je Börse“ unter dem Ring. |
| F | `PreviewPage.allowedInSource = false` | Vorschau-Seite verschwindet (Pflicht vor jeder Einreichung, steht in `STORE.md`). |

Empfehlung: A bis E zusammen erst nach einem Inhaber-Durchgang auf TestFlight mit allen Vorschau-Schaltern an; F immer.

## 3. Alte Wege und Dateien, die danach wegfallen könnten

Wegfallen erst in einem eigenen Schritt NACH dem Scharfschalten und nach einer Runde ohne Befunde, nie im selben Lauf.

| Alter Weg | Wo | Ersetzt durch | Wegfall-Bedingung |
|---|---|---|---|
| Häkchen-Tafel für „Anzeigen prüfen“/„Übergeben“ (`showBoard`, `BoerseBoardSheet`) | `Views/BoerseBoardSheet.swift`, `StackView.startStep` | Durchläufe `AdReviewListSheet`, `HandOverQueueSheet` | Stufe C an; Tafel bleibt als Weg zu „eingestellt“-Häkchen, bis „Online“ anders erfasst wird (Inhaber-Entscheidung 4.3) |
| Erster-Start-Karte ohne Teile (`items.isEmpty, newSurface, !NewFlow.isOn`) | `StackView.swift` | erster Schritt der Schrittliste | Stufe B an |
| Zählung „geprüft“ ohne aktuelle Werte (`FlowSteps.counts` ohne `isChecked`) | `FlowSteps.swift`, `StackView.flowCounts` | eine Regel `AdQueue.checkedNow` | Stufe C an |
| Alte Oberfläche (alles hinter `!NewSurface.isOn`) | viele Ansichten | neue Oberfläche | Stufe A an und eine App-Store-Fassung lang ohne Rückweg-Bedarf |
| Vorschau-Schalter selbst (`PreviewFlag`, `PreviewWatch`, `PreviewPageView`) | `PreviewPage.swift`, `Views/PreviewPageView.swift` | feste Ab-Werk-Werte | nach Stufe C–E |
| Startargumente `-newFlow`, `-newAds` … in UI-Tests | `UITests/*` | Ab-Werk-Werte | mit dem Wegfall der Schalter, Tests anpassen |

## 4. Was mit Daten aus dem alten Ablauf passiert

Alle Daten liegen nur auf dem Gerät. Nichts wird beim Umschalten gelöscht oder umgeschrieben; die neuen Ansichten lesen die
vorhandenen Felder.

| Daten | Heute | Nach dem Scharfschalten |
|---|---|---|
| Bestehende Sachen | `ClosetItem` | unverändert; zählen in den vier Zahlen und in den Schritten |
| Sachen ohne brauchbare Auswertung | im Bestand | zählen bei „Sachen“, nicht bei „Ohne Börse“ (WW-0240); erscheinen nicht in „Börsen wählen“. Offen: eigener Hinweis? (Entscheidung 4.5) |
| Häkchen „eingestellt“ aus der Tafel | `platforms`-Häkchen + Anzeige `listed` (seit WW-0085) | gelten als „online“; ältere Sachen nur mit Stufe ≥ eingestellt und ohne Anzeige zählen als „schon online“ (`legacyOnline`), nicht als „Ohne Börse“ |
| Vorbereitete Anzeigen mit Anzeige je Börse | `listings` mit `draft` | stehen in „Anzeigen prüfen“; „geprüft“ zählt nur mit aktuellen Werten (Stufe C) |
| Vorbereitete Anzeigen OHNE Anzeige je Börse (nur aus wiedergeöffneten Verkäufen alter Test-Fassungen, vor WW-0240) | `listings` `prepared`, `draft == nil` | **vor dem Scharfschalten prüfen:** unsichtbar und ungezählt. Vorschlag: einmalige Reparatur beim Laden (leere Anzeige anlegen) oder bewusst lassen, weil nur Test-Fassungen betroffen sind |
| Übergebene Werte | `handedOverValues` | Grundlage für „Nach dem Übergeben“ (Stufe D) |
| Feste Angaben je Börse | `BoersePreferences`, `BoerseSetup` | unverändert |
| Gespeicherte Vorschau-Schalter (`newFlow`, `newAds` …) | UserDefaults | nach Wegfall der Schalter bedeutungslos; können liegen bleiben |
| Sicherung (Export/Import) | `StackBackup` | enthält `listings` bereits; keine Änderung nötig. Prüfen: Import einer alten Sicherung in die neue Fassung (Rundgang-Punkt) |

## 5. Entscheidungen des Inhabers, je Punkt

| Nr. | Frage | Vorschlag |
|---|---|---|
| 4.1 | Neue Oberfläche für alle freigeben (Stufe A)? | Ja, nach TestFlight-Durchgang |
| 4.2 | Neuer Ablauf ab Werk (Stufe B)? | Ja, zusammen mit A |
| 4.3 | Häkchen-Tafel ganz ersetzen (Stufe C) oder als „schon online abhaken“ behalten? | Behalten, bis „Online“ einen eigenen Weg hat |
| 4.4 | „Nach dem Übergeben“ und „Erlös je Börse“ ab Werk (D, E)? | Ja |
| 4.5 | Sachen ohne brauchbare Auswertung: eigener Hinweis auf der Startseite? | Ja, eine Zeile „N Sachen ohne Auswertung“ mit Weg zur Sache |
| 4.6 | Name des Bereichs: bei „Stapel“ bleiben oder einen Vorschlag nehmen? | Inhaber wählt auf der Vorschau-Seite |
| 4.7 | Altdaten „vorbereitet ohne Anzeige“ reparieren oder lassen? | Reparieren (klein, einmalig) |
| 4.8 | Vorschau-Seite vor Einreichung aus (`allowedInSource = false`)? | Pflicht, keine Wahl |
| 4.9 | Überall „Sache“ (EN „item“) statt „Teil“/„Artikel“, auch auf Kamera, Bezahlseite und Begrüßung des alten Wegs? Im neuen Ablauf ist es seit WW-0249 schon „Sache“ | Ja, zusammen mit A–E (Koordination 10.12.) |
| 4.10 | Vormerker, keine Frage: `howto.honest` und `flow.step.handOver.explain` sagen „Wiederwert stellt nichts selbst ein“. Das stimmt nur, solange die eBay-Verbindung aus ist. Vor deren Einschalten anpassen (steht auch in WW-0081 und WW-0100) | beim Einschalten von eBay |
| 4.11 | Preis in der Anzeige, wenn er nur von der App vorgewählt ist (Orientierung, nicht bestätigt): mitnehmen (wäre ein empfohlener Preis, zusammen mit B6) oder wie heute „Fehlt“? Ein selbst eingegebener oder bestätigter Preis geht schon heute in jede Anzeige (Test WW0252) | Inhaber; bis dahin „Fehlt“ |
| 4.12 | Fragebogen für den neuen Ablauf: Mit A–E ab Werk braucht er eine eigene Fassung. Seiten „Erfahrung“ und „Monatsziel“ helfen der ersten Anzeige nicht; das Monatsziel setzt das Sparziel (hängt an E5). Die Antwort „Wo verkaufst du schon?“ wählt im neuen Ablauf die Börsen vor (WW-0252) | Inhaber, zusammen mit E5 |
| 4.13 | Eigener Preis geht immer mit: Der Profil-Schalter „Preisorientierung“ steuert nur die Orientierung der App. Im neuen Ablauf geht ein selbst eingegebener oder bestätigter Preis schon jetzt immer in die Anzeige (WW-0255); der alte Weg verschluckt ihn bei ausgeschaltetem Schalter. Mit dem Scharfschalten für alle so | Ja, mit A–E (Koordination 10.12.) |

## 6. Reihenfolge, wenn Ja

1. Inhaber-Durchgang auf TestFlight mit allen Vorschau-Schaltern an (keine Aufgabe von uns an ihn; nur, wenn er es selbst will).
2. Ein Paket „Scharfschalten A–E“: nur Ab-Werk-Werte ändern, Tests der Ab-Werk-Werte anpassen, Lauf mit Rundgang und Bedienhilfen.
3. Freigaberegel der Messlatte (Fassung 3.1 Nr. 11), Ja des Inhabers, F setzen, Einreichung durch die Koordination.
4. Eine Fassung später: alte Wege aus Abschnitt 3 entfernen, je Weg ein Paket.
