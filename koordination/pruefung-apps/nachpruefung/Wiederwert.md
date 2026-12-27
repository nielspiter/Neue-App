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


# Wiederwert (Etikami): Funktionsprüfung Runde 5
25.12.2026 · Stand 09e54109b (Vergleich c744348c8, Kern 1b6e10e5b) · Pfade ab `Apps/Wiederwert/Sources/`

## Urteil: NICHT BESTANDEN
G2 bis G8 sind behoben, G1 auf dem Hauptweg auch. Offen sind drei mittlere Punkte: ein Nebenweg führt weiter ohne Warnung zum zweiten Inserat (H1), nach dem ersten „online“ kommt keine weitere Börse mehr dazu (H2), und ein falsches „online“ lässt sich nicht zurücknehmen (H3). Alle drei gab es schon vorher, sie sind bisher nicht aufgefallen. Kein schwerer Punkt.

## 1 Punkte der letzten Runde
| Punkt | Ergebnis | Beleg |
|---|---|---|
| G1 zweites Inserat ohne Warnung | im Veröffentlichen behoben, Nebenweg offen (H1) | `Video12.swift:346-372`, `Views/Video12OfferViews.swift:684-741`. Altes ohne Wegangabe und App beendet nach dem Ausfüllen: Warnung kommt |
| G2 „Ist online“ je Börse | behoben | `Views/StackView.swift:1409-1423, 1459`; bei mehreren wartenden nur in der Zeile der Börse |
| G3 Alle Daten löschen | behoben | `DataReset.swift:30-47`, `Views/OtherViews.swift:513`; Test liest alle Schlüssel aus dem Quelltext. Zähler bleibt, die Rückfrage nennt ihn |
| G4 Preis mit Cent | behoben | `MarketWindow.swift:228-260`; 5 neue qa-Fälle gut, eigene Eingabe bleibt |
| G5 Fotos doppelt | behoben | `MarketWindow.swift:347`; 2 neue qa-Fälle gut |
| G6 unlesbarer Preis je Börse | behoben | `MissingFlow.swift:183-196`, `Views/PreviewFlowViews.swift:274, 321` |
| G7 Frage nach dem Neuladen | behoben | `MarketWindow.swift:679-683`; Test nur am Quelltext |
| G8 Texte | behoben | Satz zu den Testtagen nur noch beim Abo mit Test; Zustimmung nennt die Gerätekennung; `STORE.md` angepasst |

## 2 Offene Punkte
**H1 MITTEL, Rest von G1: „Bei mehreren Börsen einstellen“ öffnet ein zweites leeres Formular ohne Warnung.** Start, „…“ (ab 2 Teilen und 2 Börsen, `Views/StackView.swift:410-416, 566`). Ablauf: Teil an die Vinted-App übergeben, dort abgeschickt, in Etikami noch nicht bestätigt. In der Tafel ist Vinted für dieses Teil vorausgewählt, ohne Hinweis auf die Übergabe, denn `isAlreadyOn` kennt nur „online“ und „verkauft“ (`BoerseBoard.swift:44-52, 95-100`). Danach öffnet `copyAndOpen` die Börse direkt, ohne `mayBeOnline` und ohne `BoerseSafety` (`Views/BoerseAssistantView.swift:396-420`). Der Satz in `Video12.swift:344` („öffnet kein Weg ein Formular ohne Warnung“) stimmt also nicht. Dazu kopiert dieser Weg die allgemeinen Angaben: Ein eigener Preis oder Titel je Börse fehlt ohne Hinweis (`:212-225`, `legacySteps` ohne Entwurf). · **Lösung:** Nach der Tafel fehlende Inserate anlegen und dieselbe Reihe öffnen wie „Veröffentlichen“ (`OfferPublishSheet`); vielleicht schon vorhandene Inserate nicht vorwählen und mit „übergeben, schon online?“ kennzeichnen. Test: übergebenes Teil ist nicht in `preselected`.

**H2 MITTEL: Ist ein Teil bei einer Börse online, lässt sich auf der Teil-Seite keine weitere hinzufügen.** Ablauf: nur Vinted angehakt, veröffentlicht, online; eine Woche später Kleinanzeigen antippen. Der Haken erscheint, aber es gibt keinen Knopf dazu: Ab „online“ steht unten nur „Verkauf eintragen“ (`Views/StackView.swift:1388`), „Angebot erstellen“ (`:1383-1387, 1397`) kommt nur, wenn noch ein anderes Inserat offen ist. Die Börsen werden aber bis zum Verkauf zum Antippen angeboten (`:1324-1327`). Umwege: die Tafel aus H1 (erst ab 2 Teilen, ohne Fenster) oder „Einen Schritt zurück“ im Fahrplan (nimmt „online“ zurück). · **Lösung:** Im Zweig „online“ bei angehakten neuen Börsen zusätzlich „Angebot erstellen“ zeigen. Test für die Knöpfe je Stand.

**H3 MITTEL: Ein falsches „online“ ist endgültig.** Ablauf: „Ist bei Vinted online“ oder „Ja, abgeschickt“ getippt, die Börse hat die Anzeige aber abgelehnt, sie ist abgelaufen, oder es war ein Fehltipp. Danach heißt es immer „online“, und die Seite bietet nur „Weiter“ oder „Fertig“ (`Video12.swift:331`); die Zeile hat keine Aktion (`Showcase/ShowcaseOffers.swift`, letzter Zweig von `row`). „Einen Schritt zurück“ ändert nur das Teil, nicht das Inserat (`Views/SellPlanView.swift:998-1012`). Zurücknehmen kann nur die alte Einstell-Hilfe (`Views/BoerseAssistantView.swift:457-468`), und die Tafel lässt „schon eingestellt“ nicht mehr hinein (`Views/BoerseBoardSheet.swift:83-85`). Es bleibt nur: Teil löschen und neu anlegen. Gerade beim wichtigsten Schritt, dem echten Online-Stehen, reißt der Weg so ab. · **Lösung:** „Doch nicht online“ an der Zeile und im „…“ der Veröffentlichen-Seite, über das vorhandene `recordListed(listed: false)`; ist keine Börse mehr online, das Teil eine Stufe zurück. Danach mit Warnung neu einstellen. Test hin und zurück.

**H4 KLEIN: Preisfeld bei „Angebot prüfen“ schwer zu treffen.** Das Feld ist nur so breit wie die Ziffern, leer also eine einzelne „0“; ein Tipp daneben tut nichts (`Views/BargainView.swift`, `showcasePrice`: `contentShape` ohne `onTapGesture`; das Preisfeld in „Fehlendes ergänzen“ hat ihn). · **Lösung:** ganze Spalte setzt den Cursor, je Feld ein eigener Fokus-Wert.
**H5 KLEIN, schon länger: Cent werden an manchen Stellen gerundet.** Der Augenblick des Verkaufs zeigt 40,50 €, die Summe über der Liste gerundet auf ganze Euro (`Showcase/ShowcaseStart.swift:438`), ebenso Zeilen (`StackRowContent.swift:49`), Fahrplan und Monate; „2,50 € über dem Vergleichspreis“ steht als ganzer Betrag da (`Selling.swift:894`). Gespeichert und gerechnet wird genau. · **Lösung:** überall `cents: value != value.rounded()`, wie auf der Teil-Seite.
**H6 KLEIN, Kern: Bezahlseite auf dem kleinen iPhone (w12m).** Der feste Bereich verdeckt das Monatsabo ganz. Nicht irreführend: Preis des vorgewählten Jahresabos steht an der Karte und am Kaufknopf, Abbuchungstag, Verlängerung und Kündigung direkt darunter. Man muss für die zweite Wahl scrollen, und nichts zeigt das an. · **Lösung:** im Kern die drei Verweise bei wenig Höhe in eine Zeile oder in den scrollenden Teil.

## 3 Geprüft und in Ordnung
- **Hauptweg:** Foto, ohne Netz oder von Hand → Fehlendes → Preis → Veröffentlichen → „online“ → Verkauf → Einnahmen, am Quelltext. „Kein Gratis-Teil verbraucht“ stimmt: Der Kern zählt nur nach brauchbarem Ergebnis (`ScanFlow.swift:739-741`). Ohne Foto-Prüfung geht es mit denselben Fotos von Hand weiter.
- **Fehlendes ergänzen:** jede Angabe einmal für alle Börsen, Überspringen und Schließen jederzeit, Antwort sofort gespeichert. Ein Vorschlag ist als solcher benannt und gilt erst nach „Weiter“; ohne Schätzung bleibt das Feld leer. „Trotzdem veröffentlichen“ sagt den fehlenden Preis vor dem Öffnen und im Fenster.
- **Wo der Weg sonst abreißen kann und was die App sagt:** Anmeldung nötig, Google sperrt, kein Netz, Absturz der Seite, Feld nicht erkannt, Börsen-App fehlt: jeweils eigene Meldung mit Weg weiter. Ob die Anzeige wirklich steht, behauptet die App nie selbst, sie fragt.
- **Rechnungen:** Monatssumme beim Verkauf vorher und nachher, rückdatiert, verschenkt, erster Verkauf: gleiche Regel wie die Einnahmen. Monate erst ab 5 Verkäufen in 2 Monaten, mit Lücken. Gegenangebot etwa 15 % darunter, nie über dem Vergleichs- oder dem verlangten Preis; ohne Vergleichspreis kein Urteil. Bei gemischten Währungen warnt die Einnahmen-Seite, der kurze Verkaufs-Augenblick nicht.
- **VoiceOver (Quelltext):** Zeilen nennen auch, was fehlt; Auslassen einer Börse als Aktion; kurze Aufschriften werden ganz vorgelesen; Säulen mit Monat und Betrag; Fehlerseite sagt sich einmal an.
- **Kern-Änderung:** ein freiwilliger letzter Wert mit Vorgabe leer. Alle 30 Aufrufe in den Apps nutzen benannte Werte, keiner ändert sein Verhalten. Andere Apps wurden in diesem Lauf nicht gebaut; das kommt beim Zusammenführen.
- **Datenschutz:** nichts Neues verlässt das Handy außer der eBay-Suche nach Verkauftem (Marke, Art, Größe), jetzt im Browser der App. Angaben im Fenster gehen nur an die Seite der Börse, nach Zustimmung je Börse. Passwortseiten bleiben unberührt. `released = false` unverändert.
- **qa selbst ausgeführt (Chromium):** `boersen-formulare.js` 9/9, `schwere-formulare.js` 45/45. `check_strings.py`: OK, 8 Sprachen.
- **Tests:** 1303 → 1327 Namen (App und Kern), keiner verschwunden, 24 neu. `WWRound4` prüft die Zeichen je Stand jetzt strenger; `DataSheetTests` erlaubt eine Stelle mehr (eBay-Suche), begründet.
- **CI 51645193277:** selbst gelesen: grün, macos-26. App 1203 Tests, 0 Fehler, 1 übersprungen; Kern 113 Tests, 0 Fehler. App-Ordner (e8a9d8aab) und Kern (34d4f25b5) sind gleich 09e54109b; der Prüf-Commit ändert nur Ablauf, Foto-Skript, Schlüssel und App-Liste.

## 4 Nur am Gerät · braucht den Inhaber
- **Gerät:** Anmeldung, Ausfüllen und Foto-Annahme auf jeder echten Börse (die Formulare sind Nachbauten), Google-Anmeldung, Rückkehr aus der Börsen-App, App beenden mitten im Fenster, echter Netzausfall, VoiceOver, Mitteilungen. Oberflächen-Tests liefen nicht.
- **Inhaber:** nach H1 bis H3 ein echtes Inserat je genutzter Börse, Kleinanzeigen zuerst, einmal mit Cent-Preis; vor der Freigabe des Fensters der Satz in der öffentlichen Datenschutzseite.

## Design Runde 5
Noten 9/8/9/8/8. Einzelheiten der neuen Oberfläche bleiben vertraulich.


# Wiederwert – Funktionsprüfung Runde 6, 26.12.
Stand 8a9f4d134, verglichen mit 09e54109b, Kern unverändert. Pfade ab `Apps/Wiederwert/Sources/`. Geprüft am Quelltext, mit Nachbau und Testlauf, nicht am Gerät.

## Urteil: NICHT BESTANDEN
H1 bis H6 sind an den gemeldeten Stellen behoben, keine Funktion ist verloren gegangen. Offen sind zwei mittlere Punkte (P1, P2): Der Preis im Inseratstext kann vom Preis im Preisfeld abweichen. Beide gab es schon vorher, sie standen in keiner früheren Prüfung. Kein schwerer Punkt.

## 1 Punkte der letzten Runde
| Punkt | Ergebnis | Beleg |
|---|---|---|
| H1 Tafel ohne Warnung | behoben: gleiche Reihe wie „Veröffentlichen“, Zweifelhaftes nicht vorgewählt, Warnung beim Anwählen und noch einmal vor dem Formular | `BoerseBoard.swift:44-50, 78-87`, `Views/BoerseBoardSheet.swift:146-160, 214-233` |
| H2 weitere Börse nach „online“ | behoben | `Views/StackView.swift` `mainStep`, `createMarkets` |
| H3 „Doch nicht online“ | behoben, danach kommt die Warnung; Nebenweg siehe P3 | `Video12.swift:379-388`, `Showcase/ShowcaseDraft.swift:384-394` |
| H4 Preisfeld treffen | behoben, je Feld ein eigener Cursor | `Views/BargainView.swift` `askingEntry`, `comparisonRow` |
| H5 Cent | auf den genannten Seiten behoben; im Inseratstext nicht (P1) | `Showcase/ShowcaseKit.swift:9` |
| H6 Bezahlseite klein | behoben durch eigene Seite; Kauf und Wiederherstellen weiter über den Kern | `Showcase/Bezahlseite.swift` |

## 2 Offene Punkte
**P1 MITTEL, Rest von H5: Die Beschreibung nennt einen gerundeten Preis.** `PriceKind.swift:40` schreibt „Preis: …“ ohne Cent in den Inseratstext (`Selling.swift:372`), das Preisfeld bekommt den genauen Betrag. Ablauf: 12,50 € eintippen, veröffentlichen. Im Preisfeld steht 12,50, in der Beschreibung „Preis: 12 €“. Nachbau: 7,50 → 8 €, 19,99 → 20 €, 0,50 → 0 €. Das geht so in die öffentliche Anzeige, ohne Hinweis; in der Liste der Angaben ist die Beschreibung nach vier Zeilen abgeschnitten. Nicht schwer, weil das Preisfeld stimmt und höchstens 50 Cent fehlen. · **Lösung:** dort `Money.exact`; ebenso in „Preise anpassen“ (`Views/BulkPriceSheet.swift:87-88`). Test: Teil mit 12,50 €, Preisfeld und Beschreibung nennen denselben Betrag, für jede Börse.

**P2 MITTEL: Eigener Preis je Börse, aber alter Preis im Text.** Ablauf: Teil 30 €, bei Vinted unter „Angaben“ 28 € eintragen, veröffentlichen. Preisfeld 28, Beschreibung weiter „Preis: 30 €“. `BoerseDrafts.applying` (`BoerseDrafts.swift:49-66`) ersetzt nur das geänderte Feld, das Fenster nimmt beide Werte so (`MarketWindow.swift:103-107`). Dasselbe gilt für die Preisart (Feld „Festpreis“, Text „VB“). Der Käufer liest zwei Preise, der Unterschied kann beliebig groß sein. Die Tafel wirbt jetzt sichtbar mit dem eigenen Preis je Börse, der Fall wird also häufiger. · **Lösung:** Die Preiszeile im neuen Ablauf ganz aus der Beschreibung nehmen, alle Börsen haben ein Preisfeld (löst P1 mit); oder sie aus dem Preis dieser Börse bilden, solange der Nutzer den Text nicht selbst geändert hat. Test: eigener Preis 28, Text enthält nicht „30 €“.

**P3 KLEIN, neu: „Als verkauft eintragen“ im „…“ macht ein Teil schon vor dem Verkauf „online“.** `Views/StackView.swift:1531-1532` ruft erst `markOnline` und öffnet dann das Blatt. Ablauf: „Doch nicht online“, dann „…“, „Verkauf eintragen“, Abbrechen. Das Teil steht danach unter „Online“ und „Seit heute im Verkauf“, obwohl der Nutzer gerade das Gegenteil gesagt hat; mit Schalter ist auch die Ladenhüter-Erinnerung geplant. Zurück geht es nur über „Einen Schritt zurück“ im Fahrplan. „Diese Teile sind online.“ (`earn3.online`) behauptet es dann auch; vorher stand dort „laut deiner Angabe“. · **Lösung:** das Blatt auch vor „online“ öffnen und den Stand erst mit „Verkauft“ setzen; „laut deiner Angabe“ zurückholen. Test: Abbrechen lässt den Stand unverändert.

**P4 KLEIN, neu: Nach dem Kauf geht das Gewählte verloren.** Gratis-Teile verbraucht, in „Fotos sortieren“ auf Auswerten: Die Bezahlseite kommt, nach dem Kauf öffnet sich die leere Kamera statt dieser Fotos (`Views/RootView.swift:383-392, 443-448, 254-260`). Die Fotos bleiben in der Liste. Schließt man ohne Kauf nach „Noch einmal so ein Teil“, bleibt die Vorlage gemerkt und kann beim nächsten Teil Versand und Börse vorgeben (`RepeatStore.pending`, nur Zeile 209 und 438 leeren sie). · **Lösung:** den gewählten Eintrag merken und nach dem Kauf mit `startEntry` öffnen; beim Schließen ohne Kauf die Vorlage leeren.

**P5 KLEIN, neu: Fehlermeldung unsichtbar.** Steht ein Inserat auf „Noch nicht abgeschickt“ und lässt sich die Börse nicht öffnen, bleibt dieser Satz stehen; „ließ sich nicht öffnen“ wird nur angesagt (`Views/Video12OfferViews.swift:784-789`). Bisher war die Meldung zu sehen. · **Lösung:** `opened == .failed` zuerst prüfen.

## 3 Geprüft und in Ordnung
- **Preis-Spanne und Herkunft:** Vorschlag heißt bis zum Übernehmen „Vorschlag“. Die Preisseite zeigt die Spanne als „Geschätzt“; Quelle, Stand und schwache Trefferquote stehen unter „Wie verlässlich ist das?“. Auf der Seite des Teils steht die Spanne nicht mehr, nur noch dort. Ohne Schätzung keine Zahl.
- **Weg zu den Börsen:** kein automatisches Einstellen behauptet („Etikami füllt aus. Abschicken tust du.“). „Online“ setzt nur der Nutzer; wo die App es nicht weiß, fragt sie. „Noch nicht“ öffnet ohne Warnung, weil gerade verneint; nach App-Übergabe oder „Doch nicht online“ kommt die Warnung immer.
- **Verkauf und Einnahmen:** Erlös, Monatssumme, Ziel, Rücknahme und Löschbitten rechnen wie vorher, jetzt mit Cent. „Weiter“ im Verkaufs-Augenblick erscheint auch ohne Bewegung und mit VoiceOver.
- **Funktionsliste A bis O** des alten Stands im neuen Code verdrahtet gefunden. Gespeicherte Daten unverändert lesbar, keine Änderung am Datenmodell; der Einstieg nutzt denselben Schlüssel wie der Kern.
- **Bezahlseite:** abgebuchter Betrag, erster Abbuchungstag, Verlängerung, Kündigung, Schließen, Wiederherstellen da; Beispielpreise nur im Testbau. Wer keinen Anspruch auf den Test hat, liest trotzdem die Zeile „In der Testzeit“ (war vorher auch so).
- **`released = false`** unverändert (`NewSurface.swift:9`). Kern, Proxy und qa-Dateien ohne Änderung.
- **Tests:** 1203 → 1224 Namen in der App; 4 ersetzt, 21 dazu. Geänderte Erwartungen folgen neuen Texten und Maßen, keine Funktionsregel abgeschwächt. Kein Test vergleicht Preisfeld und Beschreibung, darum fielen P1 und P2 nicht auf.
- **Lauf 51786557581** selbst gelesen: grün (4. Anlauf). App 1224 Tests, 0 Fehler, 1 übersprungen; Kern 113, 0 Fehler. App-Ordner (be64d12b7) und Packages (34d4f25b5) gleich 8a9f4d134. Fotolauf 51786698072 grün.
- **Selbst ausgeführt:** `check_strings.py` OK; Formular-Programme im Browser 9/9 und 45/45.

## 4 Nur am Gerät
Echte Börsen-Seiten, Anmeldung, Foto-Annahme, Kauf, VoiceOver, die Menüs „Weitermachen“ und „Doch nicht online“. Oberflächen-Tests liefen nicht.

## Design Runde 6 (Mittel 9/9/9/8/8)


# Wiederwert – Funktionsprüfung Runde 7, 26.12. (zweite)
Stand f8fd39be4, verglichen mit 8a9f4d134, Kern unverändert. Pfade ab `Apps/Wiederwert/Sources/`. Geprüft am Quelltext, mit Nachbau, Testlauf und Fotos, nicht am Gerät.

## Urteil: NICHT BESTANDEN
P1 bis P5 sind an den gemeldeten Stellen behoben, keine Funktion ist verloren gegangen. Offen ist ein mittlerer Punkt (Q1): Wird ein eigener Text auf alle Börsen übernommen, können Text und Preisfeld wieder verschiedene Preise nennen. Kein schwerer Punkt, zwei kleine.

## 1 Punkte der letzten Runde
| Punkt | Ergebnis | Beleg |
|---|---|---|
| P1 Cent im Text | behoben, auch in „Preise anpassen“ | `PriceKind.swift:40-41`, `Views/BulkPriceSheet.swift:86-88` |
| P2 eigener Preis und Preisart je Börse | behoben, solange der Text nur bei einer Börse geändert wird; Rest siehe Q1 | `PriceLine.swift:36-62`, `BoerseDrafts.swift:49-67` |
| P3 Verkauf eintragen, abbrechen | behoben: Der Stand ändert sich erst mit „Verkauft“; „laut deiner Angabe“ ist zurück | `Views/StackView.swift:1539-1541`, `Views/SellPlanView.swift:1062-1082` |
| P4 nach dem Kauf weiter | behoben, Fälle siehe Abschnitt 3 | `Views/RootView.swift:253-271, 391-406, 512-527` |
| P5 Fehlermeldung | behoben | `Video12.swift:435-437`, `Views/Video12OfferViews.swift:772-774` |

## 2 Offene Punkte
**Q1 MITTEL, Rest von P2: „Für diese Sache auf allen Börsen übernehmen“ verteilt eine feste Preiszeile.** Der Schalter steht beim Ändern der Beschreibung unter „Angaben“, sobald es zwei Inserate gibt (`Views/PreviewFlowViews.swift:280-317`). Gespeichert wird je Zielbörse. `BoerseDrafts.overriding` (`BoerseDrafts.swift:86-90`) erkennt dort nur die Zeile, die diese Zielbörse gerade selbst zeigt, nicht die der Börse, aus der der Text kommt (`PriceLine.masked`, `PriceLine.swift:50-53`). Dann bleibt der Betrag als fester Text stehen.
- Ablauf A (neu in dieser Runde): Teil 30 €, bei Vinted eigener Preis 28 €. Dort die Beschreibung ergänzen, Schalter an, speichern. eBay und Kleinanzeigen haben im Preisfeld 30, im Text „Preis: 28 €“. Vorher blieb der Text dort bei 30.
- Ablauf B (ohne eigenen Preis): Teil 30 € verhandelbar. Beschreibung bei Kleinanzeigen ergänzen, Schalter an. Vinted und eBay bekommen „Preis: 30 € VB“ als festen Text. Danach den Preis auf 25 € senken: Preisfeld 25, Text „30 € VB“. Umgekehrt (von Vinted nach Kleinanzeigen) genauso.
- Der Nutzer bekommt keinen Hinweis; der Text ist in der Liste nach vier Zeilen abgeschnitten. Nachbau: mit Preisart sind nach dem Senken in jeder Richtung zwischen Kleinanzeigen und den anderen Börsen Inserate betroffen.
- **Lösung:** Den Text einmal mit den gezeigten Feldern der Ausgangsbörse in den Platzhalter umwandeln und diese Fassung an alle Ziele geben. Sicherer: jede Zeile erkennen, die genau dem Muster von Etikami entspricht („Preis: Betrag“, wahlweise mit Festpreis oder VB), gleich welcher Betrag und in allen acht Sprachen. Das löst Q2 mit. Test: beide Abläufe über alle Börsenpaare und Preisarten, danach Preis senken.

**Q2 KLEIN: Vor diesem Stand gespeicherte eigene Texte.** Die alte Zeile zieht mit, solange sie genau dem gemeinsamen Preis entspricht (30 € bleibt richtig, auch mit eigenem Preis je Börse). Wird der gemeinsame Preis später geändert, bleibt „Preis: 30 €“ neben Preisfeld 25; bei alten Cent-Beträgen bleibt „12 €“ neben 12,50. Die App warnt bei zwei verschiedenen Preisen nicht. Es trifft nur, wer schon einen eigenen Text gespeichert und das Teil noch offen hat: laut `APP.md` nur Tester, im App Store ist diese Oberfläche aus. Darum klein. · **Lösung:** wie Q1; dazu vor dem Öffnen des Formulars ein Hinweis, wenn eine Preiszeile im Text vom Preisfeld abweicht (hilft auch bei selbst umgeschriebenen Zeilen).

**Q3 KLEIN: Der Zustand ist geschätzt, und der Hinweis „noch zu prüfen“ steht jetzt seltener da.** Der von der KI geschätzte Zustand geht ohne Bestätigung in Text und Feld (`Selling.swift:364`, `BoerseAssistant.swift:122-126`), das war schon vorher so. Neu: Solange noch irgendeine Frage offen ist, verschwindet an der Zeile „Angaben“ der Hinweis, dass Angaben unbestätigt sind (`Views/ItemResultView.swift:708-710`, `Views/StackView.swift:1391-1393`). Wer eine Frage überspringt und trotzdem veröffentlicht, sieht ihn gar nicht mehr. Der Zustand steht unter dem Namen und in „Angaben“, darum klein. · **Lösung:** den Hinweis auch neben offenen Fragen zeigen, oder den Zustand als vorbelegte Frage stellen.

## 3 Geprüft und in Ordnung
- **Preis und Preisart, eine Börse:** Nachbau mit 1728 Fällen (6 Beträge von 0,50 bis 1299, ohne Art, Festpreis, VB, zu verschenken, 4 Börsen-Arten, eigener Preis, eigener Text, später gesenkt): keine Abweichung, kein Platzhalter sichtbar. Preis senken und „Preise anpassen“ ändern den gemeinsamen Preis; Texte dieses Stands ziehen mit. Eine Börse mit eigenem Preis behält ihn, in Feld und Text gleich. Zu verschenken: kein Betrag, bei Kleinanzeigen die Zeile dazu. Auktion gibt es in der App nicht.
- **Vorschläge:** Kategorie, Paketgröße und Preis sind vorbelegt, Kategorie und Paketgröße gelten erst mit „Weiter“ auf ihrer Seite. Der vorgeschlagene Preis gilt wie bisher mit dem Anlegen, sichtbar als „Vorschlag“. Marke und Größe werden nie vorbelegt; ins Inserat kommen sie nur mit Fundstelle oder Bestätigung. Die KI-Kategorie für eBay wird nicht ins Formular eingetragen.
- **Nichts verloren:** Größe, andere Größe, ohne Größe, Funktion, Maße, Versand, Paket, Marke, Kategorie, Postleitzahl, Börsenwahl, Fotos, Angaben und Hinweise sind erreichbar. „Andere Größe“ gibt es jetzt auch bei Schuhen als Wort.
- **„Weiter“ ohne Größe:** Die Größe wird danach gefragt, wenn Vinted oder eBay dabei ist; „Ohne Größe“ wird gemerkt und nicht noch einmal gefragt. Nur mit Kleinanzeigen kommt keine Frage (dort kein Größenfeld), nachtragen geht unter „Alle Angaben“.
- **Nach dem Kauf:** Kauf und Wiederherstellen öffnen das gewählte Teil oder die ganze Folge. Abbruch öffnet nichts, die Fotos bleiben, die Vorlage ist geleert. Teil inzwischen weg: Kamera. App zwischendurch beendet: Fotos bleiben gespeichert, der Nutzer tippt das Teil neu an.
- **Verkauf:** Abbrechen ändert nichts. Zurücknehmen löscht Erlös und Datum (Einnahmen stimmen wieder); ein nie eingestelltes Teil geht auf den Stand davor zurück, ein eingestelltes auf „online“.
- **Gespeicherte Daten:** kein Feld am Datenmodell geändert, alte Inserate lesbar. Keine neue Anzeige hängt an einer laufenden Bewegung.
- **`released = false`** unverändert (`NewSurface.swift:9`). Kern, Proxy und qa-Dateien ohne Änderung.
- **Tests:** 1224 → 1237, 13 neue, keiner entfernt. Geänderte Erwartungen folgen neuen Texten und Maßen; eine wurde strenger (gleiche Fragen in gleicher Reihenfolge). Kein Test prüft das Übernehmen auf alle Börsen, darum fiel Q1 nicht auf.
- **Lauf 51922075271** selbst gelesen: grün im ersten Anlauf, 1237 Tests, 0 Fehler, 1 übersprungen; Kern-Tests grün. App-Ordner (96a00ac2b) und Packages (34d4f25b5) gleich f8fd39be4. `check_strings.py` selbst ausgeführt: Übersetzungen OK.

## 4 Nur am Gerät
Echte Börsen-Seiten, Kauf und Wiederherstellen, VoiceOver, Schließen und Öffnen der Blätter nacheinander. Oberflächen-Tests liefen nicht.

## Design Runde 7 (Mittel 9/9/9/8/8)


# Lauf 8, 27.12., Funktion
Stand 45013bb4c, verglichen mit f8fd39be4 (Lauf 7), Kern unverändert. Pfade ab `Apps/Wiederwert/`. Geprüft am Quelltext, mit Nachbau in Python und am Testprotokoll, nicht am Gerät und ohne Fotos (Abschnitt 4).

## Urteil: BESTANDEN, mit drei kleinen Punkten
Q1 bis Q3 ließen sich nicht widerlegen, keine Funktion ist verloren gegangen. Kein schwerer und kein mittlerer Punkt offen. R1 ist neu durch die Lösung von Q1 entstanden und sollte in der nächsten Runde mit.

## 1 Punkte der letzten Runde
| Punkt | Ergebnis | Beleg |
|---|---|---|
| Q1 Text auf alle Börsen | bestanden: Die Preiszeile wird vor dem Verteilen einmal zum Platzhalter, danach am Muster erkannt, gleich welcher Betrag | `Sources/BoerseDrafts.swift:86-104`, `Sources/PriceLine.swift:52-61, 103-131`, `Sources/Views/PreviewFlowViews.swift:312-317`; Test `testTextForAllMarketsNeverCarriesAForeignPrice` (`Tests/WWRound8Tests.swift:70`) |
| Q2 alte eigene Texte | bestanden: Eine alte feste Zeile zieht mit, in 8 Sprachen und mit Cent. Hinweis bei abweichendem Preis steht vor dem Formular; Lücken in der Worterkennung siehe R2 | `Sources/PriceLine.swift:162-204`, `Sources/Views/Video12OfferViews.swift:613, 761-773`; Tests `Tests/WWRound8Tests.swift:93, 134` |
| Q3 Hinweis „noch prüfen“ | bestanden: steht auch neben offenen Fragen, auf beiden Seiten des Teils; der geschätzte Zustand zählt zu den Angaben, die ihn auslösen | `Sources/Showcase/ShowcaseDraft.swift:50-53`, `Sources/Views/ItemResultView.swift:709`, `Sources/Views/StackView.swift:1393`, `Sources/Selling.swift:302, 314-316`; Test `Tests/WWRound8Tests.swift:154` |

**Nachbau Q1/Q2:** 94.080 Inserate (8 Sprachen, 7 Ausgangsbörsen, je alle 7 Ziele, ohne Art/Festpreis/VB, 4 eigene Preise, 4 Ausgangspreise, danach zweimal gesenkt, danach eigener Preis je Börse, danach andere Preisart): 0 Abweichungen, kein Platzhalter sichtbar, keine falsche Warnung. Dazu 29.040 Preiszeilen in allen Regionen der 8 Sprachen und 5 Währungen: Euro, Franken und Zloty immer erkannt. Nicht erkannt nur Pfund in fünf kleinen englischen Regionen („GB£“) und US-Dollar in Kanada auf Französisch; ohne Bedeutung für die sieben Börsen.

## 2 Offene Punkte
**R1 KLEIN, neu: Eine selbst geschriebene Preiszeile wird ohne Hinweis gelöscht oder geändert.** Jede Zeile genau nach dem Muster („Preis: 25 €“, auch mit VB oder Festpreis, und „Zu verschenken“) gilt jetzt als Zeile von Etikami (`Sources/PriceLine.swift:80-90, 124-129`). In Lauf 7 blieb sie stehen, weil nur die gerade gezeigte Zeile ersetzt wurde. Mit Nachbau bestätigt:
- Ablauf A: Teil „ohne Preis“. Bei Vinted unter „Angaben“ in die Beschreibung „Preis: 25 €“ schreiben, speichern. Die Zeile ist weg, weil es keinen Preis zum Einsetzen gibt (`PriceLine.swift:113, 134`). Ebenso „Zu verschenken“ bei einem verschenkten Teil auf willhaben.
- Ablauf B: Teil 30 €. Im Text „Preis: 30 €“ in „Preis: 25 €“ ändern, speichern. Es steht wieder 30 € da, ohne ein Wort dazu.
- Ablauf C: Die Zeile von Etikami löschen und für ein zweites Teil „Preis: 20 €“ schreiben. Daraus wird „Preis: 30 €“.
- Klein, weil Text und Preisfeld sich nie widersprechen, der Preis auf der Veröffentlichen-Seite neben dem Titel steht und es genau dieses Muster braucht. Ärgerlich, weil der Text öffentlich wird und die Liste ihn nach vier Zeilen abschneidet.
- **Lösung:** Beim Speichern nur dann einen Platzhalter setzen, wenn der Betrag einer der gerade geltenden ist (eigener, gemeinsamer, der der Ausgangsbörse). Bei anderem Betrag die Zeile behalten und fragen: „Preis auf 25 € ändern?“; der Hinweis vor dem Formular greift dann auch hier. Ohne Preis am Teil nichts ersetzen. Alte gespeicherte Texte (Q2) weiter beim Lesen erkennen, dort aber ohne Preis die Zeile stehen lassen. **Test:** Abläufe A bis C; der geschriebene Satz steht danach noch da oder es gibt einen Hinweis; die Tests zu Q1 und Q2 bleiben grün.

**R2 KLEIN: Der neue Hinweis kennt gängige Wörter nicht.** Preisfeld 30 €, im Text „25 € VHB“, „VHB 25 €“, „Preis: VHB 25 €“, „25 € verhandelbar“ oder „25,- VB“: kein Hinweis. „VHB“ ist üblich, „Verhandelbar“ ist sogar das Wort der App selbst (`show.price.negotiable`); die Liste nimmt nur `price.kind.*`, „Verhandlungsbasis“ und „FP“ (`Sources/PriceLine.swift:189-191`), und „,-“ gilt nur nach „Preis“ (`:197, 200`). Umgekehrt meldet „Neupreis 80 € VB“ einen Widerspruch, das ist selten und nur ein Hinweis. · **Lösung:** „VHB“ und `show.price.negotiable` aller Sprachen dazunehmen, „,-“ auch vor und nach der Preisart. **Test:** die fünf Zeilen in `testMismatchIsSaidOnlyWhereThereIsOne`.

**R3 KLEIN, schon vorher so, gilt für alle Apps: Beispiel statt Auswertung.** Fehlt im Bau die Adresse des Dienstes, bekommt ein eigenes Foto das Beispielergebnis (`Sources/WiederwertApp.swift:21-22`, Kern `AI/AnalysisClient.swift:110-116`). Es trägt „Beispiel-Ergebnis (Demo)“ und zählt nicht als Gratis-Teil (`Sources/Selling.swift:1684`), die Vorgabe in ABLAUF.md verlangt aber „Zurzeit nicht möglich, es wurde nichts verschickt“. Betrifft nur einen Bau ohne Adresse. · **Lösung:** `demoResult` nur im Testbau und für Belegbilder mitgeben. **Test:** ohne Adresse und ohne Bild-Schalter kommt der Fehler, kein Ergebnis.

## 3 Geprüft und in Ordnung
- **Eine Zählung:** Start, Teil, Inserate und „Fehlendes ergänzen“ rechnen mit derselben Regel (`Sources/MissingFlow.swift:81-101`). Die gemerkte Zahl hängt an allem, was sie ändern kann (Angaben, Preis, Paket, Inserate, Börsenwahl, Voreinstellungen; `:280-292`). Test `Tests/WWRound8Tests.swift:167`.
- **Kategorie:** Nur die offene Hälfte wird gefragt, „Ändern“ öffnet beide, „Für alle“ ist eine Antwort. Für Börsen ohne eigenen Pfad steht die bekannte Kategorie jetzt in Worten da; gewählt wird sie weiter vom Nutzer im Formular (`Sources/MarketWindow.swift:484`).
- **„Noch nicht“** an der Zeile eines begonnenen Inserats ist weggefallen, aber erreichbar: Tipp auf die Zeile, dann „Noch nicht“ auf der Veröffentlichen-Seite, weiter ohne Warnung (`Sources/Showcase/ShowcaseOffers.swift:102-116`, `Sources/Views/Video12OfferViews.swift:836-890`). Ein Tipp mehr. „Online“ setzt weiter nur der Nutzer.
- **Verkauf eintragen:** Zuerst die eigenen Börsen, „Andere“ zeigt alle; die gewählte steht immer da. „Wo ist es noch online?“ entfällt nur, wenn es keine weitere Börse gibt.
- **Der Hinweis zum Preis** erscheint auf jedem neuen Weg zum Formular, auch über die Tafel, weil alle dieselbe Seite benutzen. „Ändern“ führt zu den Angaben dieser Börse.
- **Erinnerung vor Testende:** zwei Tage vorher, mit Weg zum Kündigen (`Sources/Showcase/Bezahlseite.swift:103, 402-404`, Kern `Shell/Reminders.swift:90`).
- **Bezahlseite, sehr große Schrift:** Abbuchung, Verlängerung und Links stehen jetzt im rollenden Teil statt fest unten, nichts fehlt.
- **`released = false`** unverändert (`Sources/NewSurface.swift:9`). Kern (34d4f25b5) und Proxy (2fd9ff13e) gleich wie in Lauf 7.
- **Tests:** 1237 → 1249, 12 neue. Einer umbenannt und an das neue Foto-Verhalten angepasst (`testFurnitureIsShownWhole`), keiner ersatzlos entfernt. Kein Test schreibt eine Musterzeile bei einem Teil ohne Preis, darum fiel R1 nicht auf.
- **CI 52001134917** selbst gelesen: grün, App 1249 Tests, 0 Fehler, 1 übersprungen; Kern 113, 0 Fehler. **Der geprüfte App-Ordner gleicht dem Zweigkopf** (b8eb24a2c in 9c43c3cf1 und 45013bb4c); Unterschiede nur in Ablauf- und Hilfsdateien. `check_strings.py` selbst ausgeführt: Übersetzungen OK.
- **Fotolauf 52001133824:** grün, im Protokoll keine Meldung „Leeres Bildschirmfoto“ und kein fehlendes Ergebnisfoto.

## 4 Nicht prüfbar
- Die Bildschirmfotos liegen nur verschlüsselt im Repo (`qa/privat/`), der Schlüssel fehlt hier. Hochformat-Fotos, Preisschild und Preisskala sind darum nur am Quelltext und an den Rechen-Tests geprüft.
- Die Formular-Programme im Browser liefen hier nicht (Baustein fehlt); in `qa/` und am Ausfüllen hat sich seit Lauf 7 nichts geändert.
- Unsicher: ob „Seit heute im Verkauf“ neu zeichnet, wenn die App über Mitternacht offen bleibt (`Sources/Views/SellPlanView.swift:333, 361`); eine Regel dafür gibt es im Quelltext nicht. War schon vorher so.
- Nur am Gerät: echte Börsen-Seiten, Kauf und Wiederherstellen, VoiceOver. Oberflächen-Tests liefen nicht.
