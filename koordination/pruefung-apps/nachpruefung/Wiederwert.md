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
