# Wiederwert (Etikami) – Nachprüfung
Lauf 2, 23.12.

**Stand:** `claude/project-thread-e4wcma` e70264d1a. Mac-Lauf 51183773375 grün (1128 Tests, 1 übersprungen, 0 Fehler), Prüf-Commit 1de5a84fe; danach nur `screenshots.txt` geändert. Pfade ab `Apps/Wiederwert/`.
Formulare selbst in Chromium ausgeführt, nicht auf echten Börsen-Seiten: `boersen-formulare.js` 7 von 7, `schwere-formulare.js` 18 von 18, dazu 15 eigene Fälle (`nachpruefung2/qa/eigen.js`) und ein echtes React-Formular (`qa/r/run.js`).

| ID | Ergebnis | Beleg |
|---|---|---|
| K2 / N1 Kleinanzeigen-Titel | bestanden | `windowTitle` → `payload(title:)`, `wanted` verlangt ihn immer; Test baut die Daten für alle 7 Börsen mit den echten App-Funktionen und würde ohne Titel rot |
| K3 / N3 späte und mehrstufige Formulare | bestanden | „10 s“ und „Mehrstufig“ selbst gefüllt; Lücke bei Seiten, die ihre Felder nachträglich leeren: M1 |
| K4 / N4 schwierige Felder | bestanden | alle 11 alten Fälle; eigene Fälle ok: Vinted-Art, Euro/Cent getrennt, Marke vor Titel, Französisch, Neupreis neben Verkaufspreis, gesperrte Kopie, Kurzbeschreibung, Titel als Auswahlfeld, vom Blur formatierter Preis. Falsch gefüllt: M2 |
| K6 / N2 Stand nach dem Fenster | bestanden | Frage beim Schließen → `finishWindow` → online bzw. übergeben; ein schon eingestelltes Teil fällt bei „Noch nicht“ nicht zurück (`handingOver`); zweites Öffnen warnt; Tagesgrenze gilt. Lücke: M3 |
| K7 / N5 neue Fenster, Rückfragen | bestanden | `WKUIDelegate`; WebKit-Tests für Link, Anmelde-Fenster, Ja/Nein/unbeantwortet |
| W2, W4 / N6 Verkauf und Betrag | bestanden | `Amount.parse` ist der einzige Leser; Auswahl und „noch online“ aus allen 7 Börsen; Tests würden mit dem alten Leser rot |
| K8 echte Seiten, eBay direkt, App Store | offen (Inhaber) | Fenster weiter nur in Testfassungen |

**Zählung:** durchgefallene IDs K2, K3, K4, K6, K7, W2, W4: 7 bestanden, 0 durchgefallen · N1–N6: 6 bestanden · offen 1 (K8)

## Neue Aufgaben
**Wiederwert-M1 „Eingetragen“, obwohl die Felder leer sind (schwerster Befund, stand schon vor Lauf 2 so)** · Nachgestellt mit echtem React 18: Die Seite kommt fertig vom Server, ihr Programm startet erst 1,5 s später. Etikami füllt vorher aus. Sobald der Nutzer etwas auf der Seite tippt, sind Titel, Beschreibung und Preis leer, die Seite kennt 0 Fotos. Die App sagt weiter „Eingetragen: Titel, Beschreibung, Preis, Fotos“ (`done.formUnion`, wird nie zurückgenommen) und füllt nicht nach, weil `data-ww` das Leeren dem Nutzer zuschreibt. Der Knopf füllt die Texte wieder, **die Fotos nie** (`data-ww-fotos` sperrt auch bei `again`). Dasselbe Foto-Problem, wenn dieselbe Seite ein neues leeres Formular zeigt: 0 Fotos, gemeldet „Fotos“. Ob eine der sieben Börsen so arbeitet, ist nur an der echten Seite zu klären. · Änderung: nur `data-ww-nutzer` gilt als Nutzer-Eingriff; geleerte Felder bis zu 3-mal nachfüllen; Meldung aus dem jetzigen Stand; Knopf darf Fotos erneut übergeben. · Abnahme: `run.js` mit 0/1,5/3 s: Seite kennt alle Texte und 2 Fotos.

**Wiederwert-M2 Füllt Felder, die nicht zum Inserat gehören** · Ausgeführt: Suchseite mit „Preis von“ und „PLZ“ → 1299 und 1010 eingetragen, Meldung „Eingetragen: Preis, Postleitzahl“, beim Schließen „Hast du es abgeschickt?“. Eigener Versandpreis (Gruppe „Versand“, Feld „Preis“) bekommt den Warenpreis 1299, der echte Preis bleibt leer. Ricardo, tutti und Flinkanzeigen starten auf der Startseite, der Nutzer geht dort über normale Seiten. · Änderung: nur füllen, wenn ein Titel-, Beschreibungs- oder Foto-Feld da ist oder schon eines gefüllt wurde; „von/bis/min/max“ ausschließen; Gruppenüberschrift (`legend`) mitlesen. · Abnahme: `eigen.js` Fall A nichts, Fall I richtiges Feld.

**Wiederwert-M3 Selbst ausgefüllt und abgeschickt: App merkt es nicht (klein)** · Hat Etikami kein Feld erkannt, schließt das Fenster ohne Frage (`close()`): Das Teil bleibt „bereit“, die Warnung vor doppelter Anzeige fehlt. · Änderung: immer fragen, wenn das Fenster auf einer Seite der Börse war und der Nutzer dort etwas eingegeben hat. · Abnahme: Test ohne erkanntes Feld, mit Eingabe → Frage erscheint.

**Urteil:** Alle Aufgaben aus Lauf 1 erledigt. Funktion noch **nicht bestanden**: M1 betrifft den Kernwunsch und eine falsche Meldung.


---



---
# Lauf 3 (23.12.)

# Wiederwert (Etikami): Funktionsprüfung „Schaufenster“
23.12.2026 · Stand f7836d649 · Pfade ab `Apps/Wiederwert/Sources/`

## Urteil: NICHT BESTANDEN
M1 bis M3 sind behoben. Im Kernweg steht aber eine neue Sackgasse (F1), und der sichtbare Preis kommt nicht im Formular an (F2). Kein Inserat ist je auf einer echten Börsen-Seite belegt.

## 1 Offene Punkte der letzten Prüfung
| Punkt | Ergebnis | Beleg |
|---|---|---|
| M1 „Eingetragen“ bei leeren Feldern | behoben | `MarketWindow.swift:192-216, 285-291, 633-645`. Echtes React 18, Start nach 0 / 1,5 / 3 s: Seite kennt alle Texte und 2 Fotos. Rest: F4 |
| M2 fremde Felder | behoben | `:226-235, 260-263`. Eigene Fälle A (Suchfilter) nichts, I (Versandpreis) richtiges Feld |
| M3 selbst ausgefüllt | behoben | `:341-348, 551-554, 865`; Frage beim Schließen kommt |

`boersen-formulare.js` 7/7, `schwere-formulare.js` 32/32, 12 eigene Fälle ok, alles in Chromium selbst ausgeführt. **Die Formulare sind Nachbauten.** Sie decken Bauarten gut ab (React, Shadow DOM, Schritte), belegen aber keine echte Börse. Nur Kleinanzeigen hat feste Feldnamen, aus einem fremden offenen Projekt. Es fehlen: Foto-Feld erst nach Tipp, Kategorie als Pflichtschritt vor dem Formular, Rahmen fremder Herkunft (dort trägt die App nichts ein).

## 2 Kernweg je Börse
| Börse | Start im Fenster | App füllt | Bleibt dem Nutzer |
|---|---|---|---|
| Kleinanzeigen | Schritt-2-Seite | Titel, Text, Preis, Preisart, PLZ, bis 6 Fotos | Anmelden, Kategorie, Versand, Abschicken |
| Vinted, eBay | Einstell-Seite | Titel, Text, Preis, Zustand (nur bei gleichem Wort in einer echten Auswahlliste), Fotos | Anmelden, Kategorie, Marke, Größe, Versand, Abschicken |
| willhaben | Anzeigenaufgabe | wie Vinted, dazu PLZ | wie Vinted |
| Flinkanzeigen, Ricardo, tutti | **nur Startseite** | erst, wenn der Nutzer das Formular selbst findet (Flinkanzeigen, tutti auch PLZ) | dazu „Inserieren“ suchen |

Anmeldung: wird erkannt und gesagt. Leeres oder geändertes Formular: „kein passendes Feld gefunden“, aber erst nach Tipp auf den Knopf. „Bei X einstellen“ mit „Etikami füllt aus. Abschicken tust du.“ ist ehrlich; „(Test)“ fehlt jetzt am Knopf. Online bestätigen, Verkauf eintragen und Einnahmen sind im Quelltext durchgängig.

## 3 Punkte nach Schwere
**F1 HOCH, neu: Nach „Noch nicht“ kommt man nicht mehr ins Fenster.** `finishWindow(sent: false)` setzt „übergeben“; `mainAction`/`otherActions` (`Views/Video12OfferViews.swift:553, 572-574`) zeigen dann nur „Ist bei X online“, die Börsen-App und „Nächstes Inserat“. Auch die Teil-Seite bietet nichts (`OfferRows` sperrt die Zeile). In e70264d1a blieb der Fenster-Knopf stehen. Wer sich nur anmeldet oder unterbricht, sitzt fest; die Warnung „Trotzdem öffnen“ ist so kaum noch erreichbar. · **Lösung:** bei `.handedOver` und verfügbarem Fenster „Bei X weitermachen“ als Hauptknopf (`openWindow(again: true)`), „Ist online“ darunter; auf der Teil-Seite dieselbe Wahl. Test: Fenster, „Noch nicht“, Knopf da.

**F2 HOCH: Großer Preis „30 €“, aber das Inserat hat keinen.** Der Vorschlag steht groß in der Fotoecke; „Vorschlag“ steht nur weiter unten in der Zeile „Preis“. Gespeichert wird er als offen (`ResultPreselect.stored`), im Inserat steht „Fehlt noch: Preis“. „Veröffentlichen“ geht trotzdem. Das Fenster lässt den Preis leer und **sagt es nicht**: `wanted` (`MarketWindow.swift:440`) zählt ihn dann nicht (nachgestellt). Der Stift korrigiert ihn nur je Börse. Keine Sackgasse, aber unverständlich. · **Lösung:** Knopf „Angebot für 30 € erstellen“; der Tipp übernimmt den Preis über `setDecision`, darüber „Vorschlag, antippen zum Ändern“. „Fehlt noch: Preis“ antippbar zur Preisseite. Im Fenster „Noch offen: Preis“, außer bei bewusst „Ohne Preis“.

**F3 HOCH: Ohne Foto-Erkennung geht von Hand nichts.** Die Meldung bei Pause ist verständlich (`error.paused`, nichts gezählt, zurück zum Stapel). Ein neues Teil lässt sich aber nicht anlegen, das Foto wird nicht abgelegt; dazu gibt es nur ein Konzept (`docs/konzept-eintippen-ohne-foto.md`). Schon vor diesem Umbau so. · **Lösung:** auf der Fehlerseite „Selbst ausfüllen“: Teil mit Foto, Titel, Text, Zustand, Preis; danach derselbe Weg.

**F4 MITTEL: Ausfüllen kann beim Nutzer einmalig ausbleiben (wackelnder Test).** Rot war `done == []` nach 20 s. Sicher ist die Schwachstelle: Der Beobachter meldet einen Feldstand nur einmal (`:335-337`), ein Fehler beim Ausfüllen wird verschluckt (`try?`, `:605`), einen zweiten Versuch gibt es nicht. Nachgestellt: erste Ausführung verloren, 12 s lang nichts, Titel leer. Es bleibt „Melde dich an …“ stehen, obwohl das Formular offen ist. In 25 Chromium-Läufen derselben Seite fiel es nie aus; im roten Lauf meldete WebKit Prozess-Drosselung, das ist ein Hinweis, kein Beweis. **Also nicht nur ein Testproblem.** Verwandt: Ändert sich die Seite öfter als alle 1,5 s, bricht `keepLooking` (`:621-629`) jeden Nachblick ab; „Eingetragen“ erscheint nie. · **Lösung:** Fehler von „kein Feld“ trennen und nach 1, 2, 4 s wiederholen; laufenden Nachblick nicht abbrechen; im Test Fehler und Status ausgeben.

**F5 MITTEL: Kein Netz oder abgestürzte Seite = weißes Fenster** mit „Melde dich an …“. `didFail…` und `webViewWebContentProcessDidTerminate` fehlen; `restart()` setzt `working` und `waiting` nicht zurück. · **Lösung:** beide behandeln: „Seite nicht geladen · Noch einmal“, Zustand ganz zurücksetzen.

**F6 MITTEL: Erinnerung zum Gratis-Test zu spät.** e5e4f9f78 fehlt im Zweig. Bei 7 Tagen kommt sie 24 Stunden vor Ende (`Reminders.swift:89-95`), die Bezahlseite verlangt Kündigung spätestens 24 Stunden vorher. · **Lösung:** Commit übernehmen (Kern, 8 Sprachen, mit Test). Sonst nennen die Texte Preis, Datum der ersten Abbuchung, Verlängerung, Kündigen und Wiederherstellen.

**F7 MITTEL: Übergabe an die App erklärt nichts mehr.** Nach dem Tipp steht nur „X ist offen. Dort abschicken.“ (`:534, 611`). Dass Fotos in der Mediathek und Texte in der Zwischenablage liegen, sagte e70264d1a. Der Text verweist auf „Deine Inserate je Börse“ im Teil, das dort nicht steht. · **Lösung:** `handOverNoteKey` wieder anhängen, Verweis streichen.

**F8 MITTEL: Datenschutz.** „Alle Daten löschen“ lässt die Börsen-Anmeldung im Fenster bestehen (kein `WKWebsiteDataStore`-Aufruf im Quelltext). Der Datenschutz-Text im Profil nennt das Fenster nicht, `DATENSCHUTZ_ABGLEICH.md` Teil E sagt „nicht gebaut“. Zustimmungsblatt und Passwort-Aussage passen zum Code. · **Lösung:** beim Löschen die Webdaten entfernen, Texte vor Freigabe des Fensters ergänzen.

**F9 KLEIN: „Eingetragen: Fotos“ auch bei weniger Fotos.** Höchstens 6 von bis zu 10, bei Einzel-Feldern nur 1. · **Lösung:** „Fotos (6 von 9)“.

**F10 KLEIN: „Ist das Inserat online?“ vor dem ersten Einstellen.** Erscheint nur, wenn schon übergeben wurde und es kein Inserat je Börse gibt (`Views/StackView.swift:1294`), also bei Altbestand und Beispieldaten; beim normalen neuen Teil nicht. Keine Sackgasse, aber neben „Angebot erstellen“ verwirrend. · **Lösung:** Karte weg, dafür unter „…“ „Ist schon online“; Beispieldaten berichtigen.

## 4 Funktionen gegenüber e70264d1a
**Da:** Suche, Filter, Sammelprüfung, Preise anpassen, Fotostapel, Tafel, CSV, Inserate-Liste, Saison, Ladenhüter, Größe, Freistellen, Teilen-Karte, Ohne Preis, Verschenken, letzter Verkauf, eBay-Suche, Fahrplan, Löschen, Verkauf, Einnahmen je Zeitraum. **Neu:** Maße, „Funktioniert es?“, Foto neu. **Halb:** Übergabe an die App (F7), Doppel-Warnung (F1). **Weg:** Fenster nach „Noch nicht“ (F1). **Tot:** nichts gefunden. Alte Oberfläche: Zweige im Quelltext erhalten, `released = false`; nicht neu fotografiert.

## 5 Tests und Übriges
- Lauf 51306279988: App-Code genau f7836d649 (Prüf-Commit 4a7a40bd7 ändert nur Schlüssel und App-Liste). Versuch 1 rot, 2 bis 4 abgebrochen, 5 grün: 1157 Tests, 1 übersprungen.
- 29 neue Testnamen, verschwunden nur `testOrchidIsCurrent`, ersetzt durch `testShowcaseIsCurrent` (neue Werte, strengere Farbregel; feste Prüfung von Radius und Linienstärke entfallen). `testCardsWithoutShadow` prüft jetzt „kein Rand“, die Ablegen-Wege 6 statt 4: durch das Design begründet, nicht abgeschwächt. Überwiegend echte Regeln; `testOldSurfaceStays` sucht nur Textstellen. **Kein Test** deckt F1, F2, F4, F5.
- Alte Daten: Datenmodell und Sicherung unverändert. 8 Sprachen: je 1500 Texte, Prüfprogramm ohne Fehler. VoiceOver-Namen und 44-pt-Flächen im Quelltext vorhanden. Größte Schrift auf 4 Bildern lesbar; beim Veröffentlichen liegen Titel und Preis unter dem Knopf, erst nach Scrollen sichtbar.

## 6 Nur am Gerät · braucht den Inhaber
- **Gerät:** Anmeldung und Ausfüllen auf jeder echten Börse, Foto-Annahme, Google-Anmeldung, Rückkehr aus der Börsen-App, VoiceOver, Mitteilungen. Oberflächen-Tests sind für diesen Stand nicht gelaufen.
- **Inhaber:** nach F1, F2, F4 ein echtes Inserat je genutzter Börse (Kleinanzeigen zuerst); Ja zum Weg „Selbst ausfüllen“ (F3); Guthaben für die Erkennung; Freigabe des Fensters für den App Store (heute nur Testfassung).


Design blind benotet: 8/8/9/8/7. Einzelheiten zum Aussehen stehen absichtlich nicht hier (öffentliches Repo).


# Wiederwert (Etikami): Funktionsprüfung Runde 4
24.12.2026 · Stand c744348c8 (Vergleich f7836d649) · Pfade ab `Apps/Wiederwert/Sources/`

## Urteil: NICHT BESTANDEN
F1 bis F10 sind behoben, der Kernweg ist auch ohne Foto-Erkennung durchgängig. Offen sind drei mittlere Punkte: zwei falsche Stände nach der Übergabe (G1, G2) und eine Löschzusage, die nicht stimmt (G3). Alle drei sind kleine Änderungen.

## 1 Punkte der letzten Runde
| Punkt | Ergebnis | Beleg |
|---|---|---|
| F1 zurück ins Fenster | behoben, Nebenwirkung G1/G2 | `Video12.swift:330-342`, `Views/Video12OfferViews.swift:652-660`; Bilder w05f, w05g |
| F2 Preis im Inserat | behoben | `Video12.swift:306-316`, `Views/StackView.swift:1382-1386, 1421`, `ItemResultView.createOffers`; Bild w02h |
| F3 selbst ausfüllen | behoben | `ManualItem.swift`, `Showcase/ManualItemView.swift`; Einstieg Fehlerseite (w10d), Hinweis und „…“ am Start; nichts gesendet, zählt nicht |
| F4 Ausfüllen wiederholen | behoben | `MarketWindow.swift:721-742, 807-823, 856-867`. Ursache des einen roten Laufs bleibt unbewiesen |
| F5 ohne Netz, Absturz | behoben | `:678-689, 946-974`; Bild w06e. Test ruft die Meldungen selbst auf, kein echter Netzausfall |
| F6 Erinnerung | behoben | `Reminders.swift:88-100`: Tag 5 von 7, gleicher Tag auf der Bezahlseite |
| F7 Hinweis nach Übergabe | behoben | `ww277.publish.opened.app/.web`, 8 Sprachen |
| F8 Börsen-Anmeldung löschen | behoben | `Views/OtherViews.swift:504`, `MarketWindow.swift:1026-1031`; Rest G3 |
| F9 Fotozahl · F10 „Ist es online?“ | behoben | `MarketWindow.swift:441-444` · Karte weg, `StackView.swift:1437-1441` |

## 2 Offene Punkte
**G1 MITTEL, neu: Nach der Übergabe an die Börsen-App behauptet Etikami „noch nicht abgeschickt“ und führt zum zweiten Inserat.** „Mit der App von Vinted“ setzt denselben Stand „übergeben“ wie „Noch nicht“ im Fenster (`Video12OfferViews.swift:753`). Wer in der Vinted-App abschickt und die Seite danach schließt oder neu öffnet, liest „Bei Vinted noch nicht abgeschickt. Dort geht es weiter.“ (`:620-622`); Hauptknopf „Bei Vinted weitermachen“ öffnet ein neues, volles Formular und überspringt mit `again: true` die Doppel-Warnung (`:654`). Der Kommentar dort („war schon einmal drin“) stimmt für diesen Weg nicht. `testStepsPerState` prüft nur den Augenblick direkt nach der Übergabe. · **Lösung:** den Weg am Inserat merken (Fenster oder App, altes ohne Angabe = App). Bei „App“: Text „An Vinted übergeben. Schon online?“, Hauptknopf „Ist bei Vinted online“, darunter „weitermachen“ ohne `again`, also mit Warnung (dafür auch in `handOver` das Teil über `BoerseSafety.record(counts: false)` merken). Test dazu.

**G2 MITTEL: „Ja, ist online“ unten auf der Teil-Seite merkt sich die Börse nicht.** Der Knopf unter „Weitermachen“ ruft nur `markOnline(item)` (`StackView.swift:1397`): Das Teil steht auf „Online“, das Inserat bleibt „übergeben, noch nicht online“, „Deine Inserate je Börse“ bietet weiter „Weitermachen“ an (doppeltes Inserat). Beim Verkauf wird diese Börse nicht unter „Noch online auf“ vorgewählt (`SoldElsewhere.swift:66-80`). Der gleichnamige Knopf in der Zeile darüber macht es richtig. Den Knopf gab es schon, neu ist die Verbindung mit „Weitermachen“. · **Lösung:** bei genau einem wartenden Inserat `markListed(item, on: waiting[0].boerse, …)`, bei mehreren den unteren Knopf weglassen (die Zeilen haben ihn je Börse). Test: danach `resumable` leer.

**G3 MITTEL, schon länger: „Alle Daten löschen“ lässt „Letzte Prüfungen“ stehen.** `deleteAll` (`OtherViews.swift:490-512`) entfernt `wiederwert.bargains` nicht (`Selling.swift:897-907`: bis zu 50 Einträge mit Name, Preis, Datum); auch der Kern tut es nicht. „Angebot prüfen“ zeigt sie danach weiter, obwohl die Rückfrage „Teile, Verlauf … werden gelöscht“ sagt. Es bleiben auch: Versandart, Ladenhüter-Schalter, letzte Börse, angehakte Börsen. · **Lösung:** diese Schlüssel in `deleteAll` entfernen, Zähler der fairen Obergrenze behalten; Test über alle Schlüssel.

**G4 KLEIN: Preis mit Cent in einem Feld, das nur Ziffern nimmt.** Nachgestellt: 12,50 wird 1250, und die Meldung nennt den Preis weder als eingetragen noch als offen (gilt als Eingabe des Nutzers, `MarketWindow.swift:237`). Ob eine echte Börse so filtert, ist offen; der Betrag ist sichtbar. · **Lösung:** nach dem Setzen vergleichen; passt der Wert nicht und hat der Nutzer nichts berührt, Feld leeren und als offen melden. Kleinanzeigen am Gerät mit 12,50 prüfen.
**G5 KLEIN: „Nochmal ausfüllen“ während des Hochladens kann Fotos doppelt schicken**, wenn die Seite das Feld tauscht und noch keine Vorschau zeigt (nachgestellt: 4 statt 2, `:332`). · **Lösung:** bei `again` Fotos nur neu, wenn sie nachweislich fehlen (`gone`).
**G6 KLEIN: Preis je Börse nimmt jeden Text an** (`Views/PreviewFlowViews.swift:270, 288-313`). „30 Euro“ steht als Angabe da, ins Formular kommt nichts; das Fenster sagt „Noch offen: Preis“. · **Lösung:** Zahlentastatur, „Sichern“ nur bei lesbarem Betrag.
**G7 KLEIN: „Seite neu laden“ vergisst, dass etwas eingetragen war** (`MarketWindow.swift:663-668`). Lädt man nach dem Abschicken neu und erscheint kein Formular (Flinkanzeigen, Ricardo, tutti), fragt „Schließen“ nicht nach. · **Lösung:** `worthAsking` behalten.
**G8 KLEIN: Texte.** Bezahlseite sagt „auch in den Gratis-Tagen“ auch beim Monatsabo ohne Test (Kern, `PaywallView.swift:293`). Das Zustimmungsblatt nennt die Kennung nur in den Einzelheiten. `STORE.md` heißt noch Wiederwert und sagt „Es stellt nichts für dich ein“; vor Freigabe des Fensters anpassen. Größte Schrift trennt „Weiterma-chen“ (w05h) und „Veröffentli-chen“ (w05k), lesbar.

## 3 Geprüft und in Ordnung
- **Kernweg im Quelltext:** Foto oder selbst → Preis → Angebot → Fenster → Unterbrechen → „online“ → Verkauf → Einnahmen. Eigene Eingaben überschreibt nichts, abgeschickt wird nichts von selbst. Tote Knöpfe: keine gefunden.
- **qa selbst ausgeführt (Chromium):** `boersen-formulare.js` 9/9, `schwere-formulare.js` 38/38. Eigene 13 Fälle: 11 gut (verlorene Antwort, Formular nach 20 s, Schritt zurück, eigener Titel und Preis, Beträge 1299,50 / 1.299 / 1'299.50), 2 schlecht (G4, G5). Absturz und Wiederholung stehen in Swift: am Quelltext und CI-Test geprüft.
- **Zahlen:** Leseregel nachgebaut, 1008 Fälle hin und zurück, 14 Sprachräume mit de_CH, de_AT, fr_CH: keine Abweichung. „1 234,50“ bleibt 1234,5; „0.587“ wird abgelehnt, nicht 587.
- **Alte Daten, Gratisgrenze:** Datenmodell unverändert, 3 Gratis-Teile unverändert. Gegen f7836d649 keine Funktion verloren; ausführliche Einnahmen-Seite nur noch über die Vorschau, Monate, Verlauf und Ziel bleiben. Alte Oberfläche: Zweige erhalten, `released = false`; nur Texte geändert, nicht fotografiert.
- **Datenschutz:** Begrüßung, Kamera, Profil, `STORE.md` nennen Sprache, Land, Antworten, Text und zufällige Kennung; nirgends „der KI-Dienst speichert nichts“ (er „kann kurz vorhalten“). `PrivacyInfo.xcprivacy` nennt Fotos, Nutzerinhalt und Gerätekennung und passt. Abgleich Teil F passt zum Code.
- **Bezahlseite:** Preis von Apple, Test nur bei Anspruch, Abbuchungstag, 24 Stunden, Wiederherstellen vorhanden.
- **Bedienung:** 8 Sprachen je 1546 Texte, keiner verschwunden, `check_strings.py` OK. Namen für VoiceOver, 44-pt-Flächen, „Bewegung reduzieren“ (`ShowcaseSale.swift:75`) im Quelltext. Kleines iPhone: keine Bilder.
- **Tests:** 1277 → 1302 Namen (App und Kern), keiner verschwunden. `testShadowDOMAndRichTextInWebKit` gleich streng (20 s, gleiche Felder), nur die Fehlermeldung ist länger. `WW0250HowItWorksTests` prüft jetzt den neuen Ort der Börsen-Angaben: begründet. `WW0084` strenger. Teilweise nur Textsuche im Quelltext (`WW0250`, Löschen der Webdaten).
- **CI 51487073972:** selbst gelesen: grün, macos-26, 1181 Tests, 0 Fehler, 1 übersprungen. App-Ordner gleich c744348c8 (aeefed6fe); der Prüf-Commit ändert nur Foto-Ablauf, Schlüssel und App-Liste. Kern-Tests dort übersprungen.

## 4 Nur am Gerät · braucht den Inhaber
- **Gerät:** Anmeldung, Ausfüllen, Foto-Annahme auf jeder echten Börse (die Formulare sind Nachbauten), Google-Anmeldung, Rückkehr aus der Börsen-App, Netzausfall, VoiceOver, kleines iPhone, Mitteilungen.
- **Inhaber:** nach G1 bis G3 ein echtes Inserat je genutzter Börse, Kleinanzeigen zuerst, einmal mit Cent-Preis; Guthaben für die Erkennung; „Verantwortlich“ und das Fenster in der öffentlichen Datenschutzseite vor der Freigabe.

Design blind benotet: 9/8/9/8/8. Einzelheiten zum Aussehen stehen absichtlich nicht hier (öffentliches Repo).
