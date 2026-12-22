# Preiswacht (LimitBell): Nachprüfung
**Lauf 2, 22.12.** · Zweig `claude/preisalarme-leitbild` @ e879eab2b · Pfade ab `Apps/Preiswacht/`. Nur Quelltext gelesen und nachgerechnet, nichts auf einem iPhone gesehen.

Mac-Lauf 50987031086: grün, 41 Tests, 0 Fehler, Commit e4cd4f16f (Prüf-Zweig). Unterschied zum Endstand nur `scripts/aktive_apps.txt`; der Endstand ist damit gebaut.

Ergebnis: 6 bestanden, 1 durchgefallen; P2 und P3 bleiben offen (Inhaber). **Funktion: NICHT BESTANDEN** (N3/M1).

| ID | Ergebnis | Beleg |
|---|---|---|
| P2, P3 | offen (Inhaber) | unverändert |
| P4 Ausführung | bestanden | siehe N1 |
| N1 „ab“-Preis | bestanden | `Sources/WatchService.swift` `apply`: kein Messpunkt, kein Alarm; `settle` schließt „from“ aus; beim Anlegen über Link wird er nicht übernommen; Hinweis mit Weg zu „Von Hand“ in der Shop-Zeile. Test 79–129 € bei Wunsch 100 € wäre beim alten Stand rot. Anzeige danach siehe M2 |
| N2 ohne Netz | bestanden | `lastCheck` bleibt bei Netzfehler stehen, `refreshAll` sperrt den Doppellauf; beide Tests echt |
| N3 Währungen | **durchgefallen** | Der Test (Euro-Wache mit CHF-Shop) stimmt. Die Änderung schaltet aber Alarme außerhalb des Euro ab: „Kauf eintragen“ (`Views/BoughtView.swift:187`) legt immer eine Euro-Wache an, weil keine Währung übergeben wird. Früher übernahm die Prüfung die Währung der Seite (alter Stand `WatchService.swift:139`), jetzt nur noch, solange kein Preis da ist. Ein polnischer Kauf für 399 zł mit Shop-Link zeigt „399 €“, der Shop heißt „andere Währung, nicht verglichen“, und die Nachkauf-Wache meldet nie. Einzelheiten M1 |
| N4 Texte | bestanden | `STORE.md` und `intro.3`: „Shops, die ihren Preis lesbar mitliefern“, „bei der nächsten Prüfung“; Zusagen-Tabelle vorhanden |
| N5 Nachkommastellen | bestanden | `Sources/PriceFetcher.swift` `machineNumber` für Shop-Daten und Meta-Angaben; „1299.000“ → 1.299, „49.990“ → 49,99, Eingabe „1.299“ bleibt 1.299 |
| N6 Frist, Bau | bestanden | `Sources/Models.swift` `alert` vergleicht Kalendertage; Test 9 Uhr/20 Uhr; Endstand gebaut |

Umbau: Goldlinie schreibt den Wunschpreis und setzt den gemeldeten Preis zurück (`WatchDetailView.swift` `setTarget`), Ziehen und Tippen führen zum selben Wert.

## Neue Aufgaben
- **Preiswacht-M1** (zu N3, schwer) Falsche Währung ohne Ausweg, still ohne Alarm. Drei Wege: (a) „Kauf eintragen“ ist immer Euro (siehe N3); (b) geteilter Link mit „ab“-Preis: Die Währung der Seite wird verworfen (`WatchService.apply`, Fall `isFromPrice`), der danach von Hand eingetragene Preis steht in Euro; (c) Handeingabe mit Link: Die Währung kommt vom iPhone, bei Schweizer iPhone und Euro-Shop wird nie verglichen. Die Währung ist nirgends wählbar. Betrifft Polen, Schweiz, Großbritannien. Änderung: Währung im Preisfeld sichtbar und wählbar (auch später); bei „Kauf eintragen“ Währung des iPhones; solange nur Handpreise da sind und genau eine Shop-Währung gelesen wurde, diese vorschlagen; Währung auch beim „ab“-Preis merken. Abnahme: Test: Kauf 399 PLN mit Link, Seite 349 PLN → 1 Mitteilung, Anzeige in zł; geteilter Link „ab“ in PLN, Preis von Hand → zł.
- **Preiswacht-M2** Liste fordert weiter „Bitte Ihren Preis eintragen“, obwohl er eingetragen ist. `WatchListView.swift` `status` prüft `lastError == "from"` vor dem Abstand; bei Seiten mit „ab“-Preis steht der Fehler nach jeder Prüfung wieder da, „noch X € bis Y €“ erscheint nie. Änderung: Hinweis nur, solange kein eigener Preis vorhanden ist. Abnahme: Test: Wache mit Handpreis 120 €, Ziel 100 €, Seite „ab“ → Zeile nennt 20 € Abstand.
- **Preiswacht-M3** „Alle Daten löschen“ verspricht auch „Einstellungen“; Sprache, Aussehen und Alarm-Schalter bleiben (`Views/ProfileView.swift` `deleteAll`). Änderung und Abnahme wie Startbahn-M3.


---
# Design neu benotet (blind), Lauf 2

# Preiswacht (LimitBell) – Design-Blindprüfung
Geprüft: alle 19 Bilder, einschließlich Dunkel (Wache, Detail), Englisch (Wache), Polnisch (Detail, Gekauft), größter Schrift (Wache, Detail, Gekauft, Bezahlseite).

| Note | Wert | Bilddetail |
|---|---|---|
| Leicht/modern | 9 | 2-wache: Weiß, eine große dünne Zahl, keine einzige Karte, nur Haarlinien. |
| Menschlich statt KI | 8 | Preistreppe über gelber Wunschlinie ist eine klare Handschrift. 2c-leer fällt mit „01 02 03“ und drei Textabsätzen in das übliche Muster zurück. |
| Eigenständig | 8 | Treppe zieht sich durch Begrüßung, Wache, Detail und Bezahlseite. Leiste mit Turm eigen; das Türkis liegt nah an Boerse (#027A83 gegen #02596D). |
| Klarheit | 8 | „noch 1,90 € bis 75,00 €“ sagt alles. Dass die gelbe Pille verschiebbar ist (4b-ziehen), sieht man nicht; „Watch“ auf Englisch liest sich als Armbanduhr. |
| Handwerk | 7 | 4-detail: rund 60 pt Leere zwischen gelber Linie und Datum; „76,90 €“ sitzt 4–5 pt weiter rechts als „Stehleuchte“; in 2-wache liegt der Kopfhörer-Punkt auf der Ziellinie, obwohl 5 € fehlen. |

## Aufgaben nach Wirkung
### Preiswacht-D1 · 4-detail.jpg, 4b-ziehen.jpg, 3b-von-hand.jpg · Wunschpreis greifbar
- Stört: Die Pille sieht wie ein Etikett aus, nichts verrät das Ziehen; darunter ein Loch bis zur Datumszeile.
- Lösung: Pille 44 pt hoch, rechts darin zwei kleine Pfeile auf und ab (10 pt, #10203A), beim ersten Öffnen einmal 8 pt auf und ab wippen. Diagramm 200 pt hoch statt etwa 100; Datumszeile 8 pt unter die tiefste Linie. Beim Ziehen zeigt eine gestrichelte Linie #C9CED6 den alten Wert. In größter Schrift Pillentext mindestens 20 pt.
- Abnahme: Pfeile in der Pille sichtbar, Abstand Linie zu „16. Nov.“ höchstens 12 pt außerhalb des Ziehens.
### Preiswacht-D2 · 2-wache.jpg und Mitteilung · Markenzeichen: Treffer-Moment
- Stört: Die Treppe steigt nur ab. Der Moment, für den man die App lädt (Wunschpreis erreicht), kommt in keinem Bild vor.
- Lösung: Bei Treffer fällt die letzte Stufe in 0,6 s auf die gelbe Linie, diese wird von 2 auf 6 pt stark (#EFBE00) und schwingt einmal wie eine angeschlagene Glocke (3 pt Ausschlag, 0,5 s, ein Tippgefühl). Darüber „75,00 € erreicht“ in 34 pt, Hauptknopf „Zum Shop“ (#027A83). Das getroffene Produkt steht oben. Bei „Bewegung reduzieren“ nur die dicke Linie.
- Abnahme: Neues Bild „wache-treffer“ zeigt die Treppe auf der dicken gelben Linie, eine Überschrift, einen Knopf.
### Preiswacht-D3 · 2-wache.jpg, 9-wache-en.jpg · Kleine Treppen ehrlich zeichnen
- Stört: Beim Kopfhörer berührt der Punkt die gelbe Linie, obwohl noch 5,00 € fehlen; das wirkt wie „erreicht“. „€5.00 to go to €279.00“ ist holprig.
- Lösung: Vor Erreichen immer mindestens 5 pt Abstand zwischen Punkt und Linie; Punkt 5 pt statt 7 pt. Text rechts: „noch 5,00 €“ in 15 pt, Zielpreis nur im Detail; Englisch „€5.00 to go“. Bereichsname Englisch „Prices“ statt „Watch“.
- Abnahme: Zwischen jedem Punkt und der Linie ist Weiß sichtbar, jede rechte Nebenzeile hat höchstens drei Wörter.
### Preiswacht-D4 · 2c-leer.jpg · Leerer Anfang
- Stört: Sieben Zeilen Anleitung, darunter 270 pt nichts.
- Lösung: Nummern und Absätze weg. Leere Treppe als gestrichelte Linie #C9CED6 über durchgezogener gelber Linie, 160 pt hoch, randlos wie in 1-willkommen. Darunter „Was soll billiger werden?“ 28 pt, Knopf „Preisschild fotografieren“, Textknopf „Link einfügen“. Den Teilen-Weg aus Safari erst nach dem ersten Eintrag erklären.
- Abnahme: Höchstens 15 Wörter außer Titel und Leiste, Knopf im unteren Drittel.
### Preiswacht-D5 · 10-gekauft-, 10-wache-, 10-detail-groesste-schrift.jpg · Knopf in Sicht
- Stört: „Erstattung anfragen“ wird von der Leiste halb verdeckt; Kernaussage „noch 1,90 €“ in der Wache ebenso.
- Lösung: In Bedienungshilfen-Größen: Gekauft: Betrag, „Noch 8 Tage“, Knopf, danach Einzelheiten und Linie. Wache: Versandzeile nach unten, „noch 1,90 €“ direkt unter den Preis, dann Treppe. Titel höchstens 40 pt.
- Abnahme: Knopf und „noch 1,90 €“ sind ohne Scrollen vollständig sichtbar.
### Preiswacht-D6 · 2-wache, 4-detail, 5-gekauft, 6-ich · Feinschliff
- Lösung: Große Zahlen um ihren linken Leerraum (4–5 pt) nach links rücken. In „Ich“ die Überschrift „Noch 1,90 € bis zur ersten Ersparnis“ durch „Preise auf Wache: 4“ (echte Anzahl) ersetzen (28 pt). In „Gekauft“ bei nur einem Kauf die Linie 160 pt statt 65 pt hoch, „399 €“ und „369 €“ daran.
- Abnahme: Die „7“ steht bündig unter dem „S“ von „Stehleuchte“; die Fläche unter „Kauf hinzufügen“ ist kleiner als 170 pt.


---

