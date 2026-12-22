# Boerse (Belego): Nachprüfung
**Lauf 2, 22.12.** · Zweig `claude/boerse-leitbild` @ 39a1a2133 · Pfade ab `Apps/Boerse/`. Nur Quelltext gelesen und nachgerechnet, nichts auf einem iPhone gesehen.

Mac-Lauf 51006082673: grün, 58 Tests, 0 Fehler, Commit c04391675 (Prüf-Zweig). Unterschied zum Endstand nur `scripts/aktive_apps.txt`. Der Fotolauf 51050149228 ist abgebrochen, der zweite Teil der Fotos vom Endstand fehlt.

Ergebnis: 9 bestanden, 0 durchgefallen, 1 offen (Inhaber). **Funktion: BESTANDEN**, soweit ohne echte Belege prüfbar.

| ID | Ergebnis | Beleg |
|---|---|---|
| P1 echte Belege | offen (Inhaber) | weiter nur erfundene Muster in `Tests/` |
| P2 Bestand | bestanden | Sortierung nach Kalendertag, Kauf zuerst `Sources/Rechner.swift:525-536`; Test mit Kauf 18 Uhr und Verkauf 12 Uhr in beiden Reihenfolgen, wäre beim alten Stand rot. Sonderfall siehe M1 |
| P4 Fremdwährung | bestanden | Gebühren und drei Steuerfelder laufen über `inHeim` (`Sources/DokumentLeser.swift`, `parse`); ohne Kurs leer und gesperrt (`Views/ErfassenView.swift:722`). Nachgerechnet: 10 USD bei 1,25 → 8,00 €, Ende 808,00 € |
| P8 Zusagen | bestanden | Tabelle `STORE.md:307-325`; „Jede Zahl…“, „in einem Satz“, „Balken“ nicht mehr vorhanden; die Belegzeile gibt es wirklich (`Views/BelegBlatt.swift`) |
| N1 geteilte Belege | bestanden | `Views/RootView.swift` `onOpenURL` → `Sources/Eingang.swift` `hole` liest in den Speicher und löscht sofort, also auch bei Abbruch oder Bezahlseite; Altreste beim Start, Export und Ordner bei „Daten löschen“ (`ProfilView.swift`). Tests echt. Teilen aus fremder App nur am Gerät sichtbar |
| N2 gleicher Tag | bestanden | wie P2; Hinweis „Hier fehlt ein Kauf“ auch bei leerem Depot (`DepotView.swift:36,155`) |
| N3 Gebühren, Steuern | bestanden | wie P4; vertauschtes Paar: 25 USD → 23,04 € statt 27,13 € und Rückfrage auf allen Feldern. Ohne Euro-Endbetrag auf dem Beleg nicht erkennbar, dann wird nur der Betrag rückgefragt |
| N4 Name, Art | bestanden | `Sources/Models.swift` `aendere`/`benenne`, Feld in `PositionAngabenView`; Test prüft Position und alle Buchungen |
| N5 Store-Texte | bestanden | siehe P8 |
| N6 Netto-Säulen | bestanden | `Rechner.erwartetProMonat` netto (100 − 26 = 74), Beträge als vorlesbare Zeile `AusschuettungenView.swift` |

Neu gespeicherte Belegzeilen: Der Filter lässt nur Zeilen mit bekannter Beschriftung oder ISIN durch und sperrt Name-, Konto- und Adresswörter; der Text in der App sagt das richtig.

## Neue Aufgaben
- **Boerse-M1** Verkauf und Rückkauf am selben Tag ergeben ein falsches Verkaufsergebnis (geht in die Steuerübersicht ein). Bestand 10 Stück zu 1.000 €, morgens 10 verkauft für 1.100 €, nachmittags 10 gekauft für 1.200 €: richtig 100 € Gewinn, die App zeigt 0 €. Uhrzeiten eintragen hilft nur, wenn **jede** Buchung dieses Tages eine hat, auch die anderer Wertpapiere: `verkaeufe` ruft `zeitlich` mit allen Buchungen auf (`Rechner.swift:201,530`), `position` nur mit dem einen Wertpapier (`:541`). Bestand und Ergebnis widersprechen sich dann. Änderung: Uhrzeit-Regel je Wertpapier und Tag, Ausschüttungen nicht mitzählen; hat ein Tag Kauf und Verkauf desselben Papiers bei schon vorhandenem Bestand und fehlen Uhrzeiten, danach fragen. Abnahme: Test mit obigen Zahlen, gesetzten Uhrzeiten und einer Ausschüttung eines anderen Papiers am selben Tag → Ergebnis 100 €.


---
# Design neu benotet (blind), Lauf 2

# Boerse (Belego) – Design-Blindprüfung
Geprüft: alle 12 vorhandenen Bilder, darunter Dunkel (Depot), Englisch (Depot), Polnisch (Erfassen), größte Schrift (Erträge, Bezahlseite). Nicht vorhanden, daher nicht bewertet: Auswertung, Wissen, Position im Detail, Ergebnis nach dem Erfassen, Erfassen auf Deutsch, leeres Depot, Bezahlseite in Normalgröße, Depot in größter Schrift. Bild 3-depot-oesterreich zeigt nur den nach unten gescrollten Zustand.

| Note | Wert | Bilddetail |
|---|---|---|
| Leicht/modern | 8 | 3-depot: weißer Grund, dünne große Summe, Liste ohne Kästen. Der 57 pt hohe, dunkle Verteilungsbalken ist der schwerste Teil und wiederholt die Prozente der Liste. |
| Menschlich statt KI | 8 | Die markierte Belegzeile „Kurswert 2.960,50 €“ ist eine echte Idee. 3-depot-oesterreich endet dagegen mit sechs Zeilen grauem Kleintext in einem Kasten. |
| Eigenständig | 7 | Markierte Zeile ist eigen, kommt auf dem Depot aber nur als dünner Strich unter der Summe an. Runder Mittelknopf wie bei Kartenwert, Handfest, Pfotencheck. |
| Klarheit | 8 | Summe, Verteilung und Knopf „Erfassen“ sofort verständlich. 5-ausschuettungen: „479,95 € netto“ und „479,95 € brutto“ wirken wie ein Doppel. |
| Handwerk | 6 | 3c-depotwert: Zeilen in #B1B1B1 auf Weiß (Kontrast etwa 2,1:1), Beträge mal rechts, mal links unten, letzte Zeile „Position“ abgeschnitten. |

## Aufgaben nach Wirkung
### Boerse-D1 · 3c-depotwert.jpg · Rechenweg lesbar machen
- Stört: Das Vertrauensblatt ist der schwächste Bildschirm: blassgrau, Beträge springen, Text unten angeschnitten.
- Lösung: Blatt beim Öffnen auf Inhaltshöhe (mindestens 560 pt). Name 15 pt #10201F, einzeilig, bei Platzmangel in der Mitte gekürzt. Darunter „85 × 128,40 €“ 13 pt #50535C. Betrag immer rechtsbündig in fester Spalte, 15 pt, Ziffern gleich breit. Das Datum steht einmal oben statt fünfmal. Innerer Rahmen entfällt. 12 pt Luft vor der Summenzeile. Die Zeile „Stück × letzter bekannter Kurs“ ganz weglassen.
- Abnahme: Alle fünf Beträge stehen exakt untereinander, nichts angeschnitten, Kontrast mindestens 4,5:1.
### Boerse-D2 · 3-depot.jpg, 3c-depotwert.jpg · Markenzeichen „Textmarker-Zeile“
- Stört: Das beste Motiv der App (markierte Zeile) lebt nur im Einstieg und im Blatt.
- Lösung: Jede belegte Zahl trägt dieselbe Marke: Fläche #DCEEF3, Ecken 6 pt, Rand 1 pt #02596D, 6 pt Innenabstand; dunkel Fläche #12343C, Rand #5CC1D3. Auf dem Depot ersetzt sie den Strich unter der Summe. Antippen: Die Marke gleitet in 0,35 s als dieselbe Form an ihre Stelle im Beleg oder Rechenweg. Sonst nirgends markieren, höchstens eine Marke je Bildschirm.
- Abnahme: 3-depot zeigt die Summe in genau der Marke, die auf 1-begruessung um „Kurswert“ liegt.
### Boerse-D3 · 3-depot.jpg, 3-depot-dunkel.jpg · Balken leichter
- Stört: 57 pt hoher Block, dazu fünf ähnliche Blaugrüntöne; die beiden hellsten Punkte sind kaum zu unterscheiden.
- Lösung: Balken 16 pt hoch, Ecken 5 pt, Lücken 2 pt. Punkte in der Liste durch 3 × 32 pt hohe Striche in der Segmentfarbe ersetzen; hellster Ton nicht heller als #8DBECB. Gewonnene 41 pt gehen an den Abstand zwischen Summe und Verteilung (je 20 pt).
- Abnahme: Die Summe ist das stärkste Element, jede Farbe ist ihrer Zeile auf den ersten Blick zuzuordnen.
### Boerse-D4 · 1-begruessung.jpg, 2-startplan.jpg · Zweimal dasselbe Bild
- Stört: Beide Seiten zeigen dieselbe Belegskizze mit grauen Balken; darunter je etwa 200 pt Leere; der Beleg selbst hat unten einen leeren Rest.
- Lösung: Seite 1: Beleg mit vier echten Beispielzeilen (Stück 10, Kurs 296,05 €, Kurswert 2.960,50 € markiert, Gebühr 4,90 €), 15 pt, Höhe nach Inhalt, darunter der Satz „Kurswert = Stück × Kurs“. Seite 2 ganz ohne Skizze: drei kurze Zeilen „Fotografieren · Prüfen · Fertig“ in 20 pt. Steuerhinweis erst im Bereich „Ich“.
- Abnahme: Kein Bild kommt doppelt vor, Seite 1 enthält lesbare Zeilen statt grauer Balken.
### Boerse-D5 · 5-ausschuettungen.jpg, 10-ertraege-groesste-schrift.jpg · Kopf ordnen
- Stört: Netto und Brutto gleich, Nebensatz bricht mit hängendem „·“ um; in größter Schrift füllt er vier Zeilen.
- Lösung: Unter der Zahl nur „netto erhalten · 7 Gutschriften“ (13 pt #50535C). Brutto nur zeigen, wenn es abweicht. „Stand“ ans Listenende. In größter Schrift kein „·“, sondern eigene Zeilen. Julibalken trägt „365 €“ in 12 pt darüber.
- Abnahme: Höchstens eine Nebenzeile normal, zwei in größter Schrift, kein Zeilenende mit „·“.
### Boerse-D6 · 3-depot-oesterreich.jpg · Steuerkasten entlasten
- Lösung: Kasten auflösen; zwei Zeilen mit Trennlinie #E3E9EC: „Einbehaltene KESt 0,00 €“ und „Gebühren, 12 Monate 16,20 €“, 17 pt. Erklärungen erst nach Antippen im Blatt aus D1.
- Abnahme: Kein Absatz mit mehr als einer Zeile auf dem Depot.


---

