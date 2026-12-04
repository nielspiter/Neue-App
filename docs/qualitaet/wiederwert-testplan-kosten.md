# Wiederwert: Gesamtplan für bezahlte Tests bis zur Marktreife

Stand 3.12.2026. Pflicht Nr. 2 aus `wiederwert-luecken-2026-12-03.md`. Lehre aus GainPlate: bezahlte Tests nur nach einem
Plan mit Zweck, Anzahl, Summe und festem Ende; dazu die Kosten je Test-Nutzer und je Abonnent gegen den Erlös.

## Kurzfassung

1. Vorschlag: **4 € fest** für alle bezahlten Tests von Wiederwert bis zur Einreichung. Danach ist Schluss, auch wenn noch etwas offen ist.
2. Verplant sind davon rund 1,95 €. Der Rest (rund 2,05 €) ist Reserve und wird nur mit einem neuen Eintrag in diesem Plan angefasst.
3. Bisher ausgegeben: rund 0,65 € im November (vor diesem Plan). Sie zählen nicht in die 4 €.
4. Ein Test-Nutzer kostet höchstens 17 Cent, ein üblicher Abonnent 11 Cent im Monat bei 1,84 € Erlös.
5. Dieser Plan ist ein Vorschlag. Er gilt erst mit dem Ja des Inhabers. Bis dahin läuft kein bezahlter Test.

## 1. Was bisher ausgegeben wurde (vor dem Plan)

| Wann | Wofür | Aufrufe | Kosten | Beleg |
| --- | --- | --- | --- | --- |
| 28.11. | Hauptablauf im Simulator, 2 Teile | 2 | rund 0,01 € | `Wiederwert/hauptablauf.md` |
| 29.11. | Messung Wiederholbarkeit und Preise | 50 | rund 0,26 € | `Wiederwert/messung-2026-11-29.md` |
| 29.11. | Nachmessung im selben Bericht | nicht genannt | rund 0,15 € | `Wiederwert/messung-2026-11-29.md` |
| 29.11. | Verdeckter Freigabesatz und Entwicklungssatz | etwa 53 | rund 0,23 € | `Wiederwert/ki-lauf-2026-11-29.md` |
| | **Summe** | über 105 | **rund 0,65 €** | |

Alle Beträge sind aus gezählten Tokens mit einer Preis-Annahme gerechnet, nicht von der Rechnung des Anbieters abgelesen.
Der Lücken-Bericht nennt „rund 0,50 €“; nachgezählt aus den drei Berichten sind es rund 0,65 €.

## 2. Der Plan: was noch bezahlt getestet wird

Gerechnet mit 0,57 Cent je Auswertung mit einem Foto (`Wiederwert/kennzahlen.md`) und zur Sicherheit 1 Cent je
Auswertung mit drei Fotos. Die Gegenlese-Runde des zweiten Modells ist mit einer Annahme angesetzt, weil es für
Wiederwert dazu noch keinen abgelesenen Betrag gibt.

| Nr. | Zweck | Anzahl | Höchstbetrag | Wann | Ende |
| --- | --- | --- | --- | --- | --- |
| T1 | Ein Aufruf mit drei Fotos (Teil, Etikett, Mangel): Kosten ablesen statt schätzen. Davon hängt die Monatsgrenze ab (150 oder 120). | 1 | 0,02 € | vor allem anderen | nach dem einen Aufruf |
| T2 | Verdeckter KI-Lauf am Einreich-Stand (W-11): 28 Fälle, dreifach. Geprüft wird der ausgegebene Text. | 84 | 0,50 € | nach grünem Bau, einmal | nach einem Lauf |
| T3 | Wiederholung von T2, nur wenn T2 einen Sperrfehler zeigt und er behoben ist. Vorher an gespeicherten Antworten prüfen. | 84 | 0,50 € | höchstens einmal | nach einem Lauf, auch wenn wieder etwas offen ist |
| T4 | Hauptablauf im Simulator mit echter Auswertung für die Bildfolgen a und b (je 2 Teile) und ein Wiederholungslauf. | 8 | 0,08 € | nach grünem Bau | nach zwei Läufen |
| T5 | Eine Gegenlese-Runde des zweiten Modells: Bildfolgen a bis e und die 30 Fragen. | 1 Runde, etwa 40 Bilder | 0,85 € (Annahme) | nach den neuen Bildschirmfotos | nach einer Runde |
| | **Verplant** | | **1,95 €** | | |
| | **Reserve** (nur mit neuem Eintrag hier, mit Zweck und Anzahl) | | **2,05 €** | | |
| | **Festbetrag** | | **4,00 €** | | |

Nichts kosten: Bau, Tests und Bildschirmfotos in der CI (dort läuft das Beispiel-Ergebnis ohne KI), der Gerätetest der
Übergabe durch den Inhaber und die Navigationskarte.

## 3. Festes Ende und Regeln

- Bei 4,00 € ist Schluss. Wer mehr braucht, schreibt vorher einen neuen Plan mit Zweck, Anzahl und Summe und holt das Ja des Inhabers.
- Kein Modellvergleich für Wiederwert. Die Modellwahl ist einmal gemessen und bleibt.
- Vor jedem Lauf zuerst **ein** Aufruf, daraus die Kosten hochrechnen. Kostet ein Aufruf mehr als 1 Cent, wird der Lauf nicht gestartet.
- Gemessen wird nur über den Weg, den die App später nimmt (Vermittler, Rezept und Modell des Einreich-Stands).
- Leere Antworten werden nicht wiederholt. Grund und abgerechnete Kosten werden notiert.
- Nach jedem Lauf wird hier die Zeile „ausgegeben“ nachgetragen, mit dem abgelesenen oder gerechneten Betrag und der Quelle.
- Gemessen wird nur nach einer Änderung an Rezept, Modell oder Regeln, nie zur Beruhigung.

| Nr. | Ausgegeben | Datum | Beleg |
| --- | --- | --- | --- |
| T1 | noch nichts | | |
| T2 | noch nichts | | |
| T3 | noch nichts | | |
| T4 | noch nichts | | |
| T5 | noch nichts | | |

## 4. Kosten je Test-Nutzer und je Abonnent gegen den Erlös

Ausgangswerte (aus dem Lücken-Bericht, Abschnitt 3): eine Auswertung rund 0,57 Cent, mit drei Fotos zur Sicherheit 1 Cent
(noch nicht gemessen, siehe T1). Vom Jahresabo (30,99 €) bleiben nach 19 % Umsatzsteuer und 15 % Apple-Anteil 22,14 € im
Jahr, also 1,84 € im Monat. Vom Monatsabo (4,99 €) bleiben 3,56 € im Monat. Die Preise sind die Annahme aus `STORE.md`.
Die Grenzen stehen in `Apps/Wiederwert/Sources/FairCap.swift` (vorläufig, Fragebogen 7.12.).

| Wer | Auswertungen | Kosten | Erlös | Was bleibt |
| --- | --- | --- | --- | --- |
| Ohne Abo: 3 Gratis-Teile | 3 (schlimmstenfalls 12 mit Neubewertungen) | 2 Cent (schlimmstenfalls 7 Cent), einmalig | 0 € | Minus 2 bis 7 Cent je Nichtzahler |
| Test-Nutzer, 7 Tage, üblich | 10 | 6 Cent, einmalig | 0 €, wenn er nicht bleibt | Minus 6 Cent |
| Test-Nutzer an der Grenze (30 insgesamt) | 30 | 17 Cent, einmalig (30 Cent, wenn alle mit drei Fotos) | 0 €, wenn er nicht bleibt | Minus 17 bis 30 Cent |
| Abonnent Jahresabo, üblich (20 Teile im Monat) | 20 | 0,11 € im Monat | 1,84 € im Monat | 1,73 € |
| Abonnent Jahresabo, viel (60 Teile) | 60 | 0,34 € im Monat | 1,84 € im Monat | 1,50 € |
| Abonnent Jahresabo an der Grenze (150 im Monat) | 150 | 0,86 € im Monat | 1,84 € im Monat | 0,98 € |
| Dieselbe Grenze, alle mit drei Fotos | 150 | 1,50 € im Monat | 1,84 € im Monat | 0,34 € |
| Abonnent Monatsabo an der Grenze | 150 | 0,86 € bis 1,50 € im Monat | 3,56 € im Monat | 2,06 € bis 2,70 € |

Lesart: Auch der teuerste erlaubte Abonnent bleibt im Plus. Ein Test-Nutzer, der nicht bleibt, kostet höchstens 30 Cent.
Damit sich ein Test-Nutzer an der Grenze rechnet, muss etwa jeder elfte bis jeder sechste ein Jahresabo für einen Monat halten
(17 bis 30 Cent gegen 1,84 €).

Zwei offene Löcher aus dem Lücken-Bericht bleiben in dieser Rechnung sichtbar: Neubewertungen zählen ohne Abo nicht zu
den 3 Gratis-Teilen (Kern), und der Gratis-Zähler beginnt nach einer Neuinstallation von vorn.

## 5. Was der Inhaber entscheidet

| Frage | Empfehlung | Andere Möglichkeit | Folge |
| --- | --- | --- | --- |
| Festbetrag für bezahlte Tests | 4 € | 3 € (ohne Reserve für eine zweite Gegenlese-Runde) oder 5 € | Ohne Ja läuft kein bezahlter Test |
| Gegenlese-Runde T5 | einmal, nach den neuen Bildschirmfotos | weglassen (spart rund 0,85 €) | Ohne sie fehlt der Abnahme (Pflicht Nr. 10) die zweite Meinung |
