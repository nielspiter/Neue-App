# Boerse (Belego): Nachprüfung
**Lauf 3, 23.12.** · Zweig `claude/boerse-leitbild` @ cd5eecc5c · Pfade ab `Apps/Boerse/`. Nur Quelltext, Läufe und Fotos gelesen und nachgerechnet, nichts auf einem iPhone gesehen.

Mac-Lauf 51156252312: grün, 61 Tests, 0 Fehler, Commit c4406106a (Prüf-Zweig). Unterschied zum Endstand nur `scripts/aktive_apps.txt`. Fotos vom Endstand gibt es inzwischen (Lauf 51218851385); der Bauer-Bericht ist hier veraltet.

Ergebnis: 1 bestanden, 0 durchgefallen, 1 offen (Inhaber). **Funktion: BESTANDEN**, soweit ohne echte Belege prüfbar.

| ID | Ergebnis | Beleg |
|---|---|---|
| P1 echte Belege | offen (Inhaber) | weiter nur erfundene Muster |
| M1 Verkauf und Rückkauf am selben Tag | bestanden | `Sources/Rechner.swift` `zeitlich` je Wertpapier, von `verkaeufe` und `position` gleich benutzt. Nachgerechnet: Verkauf zuerst 100 € Gewinn, Einstand 1.200 €; Kauf zuerst 0 €, Einstand 1.100 €; Teilverkauf 4 von 10 → 80 € gegen 35 €. Ohne Uhrzeiten fragt das Depot, die Antwort (`Verbuchung.ordne`) ändert Ergebnis und Bestand und ist über die Uhrzeit der Buchung korrigierbar. Die Tests enthalten die fremde Ausschüttung und beide Reihenfolgen, wären beim alten Stand rot |

## Neue Aufgaben
Keine. Im Umbau (Depotzeilen, Belegblatt, Löschen, Steuererklärung im Blatt) kein Fehler gefunden, den ein Nutzer bemerkt oder der Geld betrifft.


---

# Design neu benotet (blind), Lauf 3

# Börse (Belego): Design-Blindprüfung
| Kriterium | Note | Beleg im Bild |
|---|---|---|
| leicht/modern | 8 | `3-depot`: weiß, eine dünne große Zahl, Liste ohne Karten. Dagegen graublauer Textkasten in `3e-position` und viel Kleintext in `3d-auswertung`. |
| menschlich statt KI | 8 | „Wofür sind die 1,50 €?“ (`6-wissen`) mit eigener Rechnung wirkt geschrieben. `2-startplan` ist dagegen eine Baukasten-Liste. |
| eigenständig | 8 | Die markierte Belegzeile zieht sich von `1-begruessung` bis `3c-depotwert`. Auf dem Depot ist sie nur ein Kasten um eine Zahl; Petrol und Menüleiste mit runder Mitteltaste gibt es im Haus öfter. |
| Klarheit | 8 | Depotwert und Verteilung sofort lesbar. Dass die Zahl antippbar ist, sieht man nicht; `3b-belegzeile` hat keine Überschrift. |
| Handwerk | 7 | `3b`/`3c`: untere Hälfte des Blatts leer, Namen mittig gekürzt („Vanguard FTSE Al…UCITS“). `3d`: zwei kaum trennbare Petroltöne. |

Dunkel, Englisch, Polnisch: sauber, nichts abgeschnitten. Größte Schrift: lesbar, aber `10-ich` verbraucht 6 Zeilen für einen Nebensatz.
## Aufgaben nach Wirkung
### Boerse-D1 · Markenzeichen „Zahl zeigt ihren Beleg“ · `3b-belegzeile`, `3b-belegzeile-dunkel`, `3c-depotwert`
- Stört: nackte Tabelle ohne Titel, darunter rund 300 pt leer. Der stärkste Gedanke der App sieht aus wie ein Datenauszug.
- Lösung: Blatt so hoch wie der Inhalt plus 24 pt. Oben Titel 22 pt halbfett „Kauf vom 18.11.2026“, darunter 13 pt „Vanguard FTSE All-World“; die Zeile „Kauf vom …“ unten entfällt. Die Tabelle wird als Beleg gezeigt: weißes Papier, 1 pt Rand #D5E0E3, Ecken 4 pt, Zeilen 34 pt. Markierte Zeile #DCF0EF über die volle Papierbreite, Rand 1,5 pt #025A64, darunter 15 pt „5 × 126,10 € = 630,50 €“. Beim Antippen wandert die Markierung der Zahl in die Belegzeile (0,35 s; bei „Bewegung reduzieren“ nur Überblenden).
- Abnahme: Titel oben, Beleg mit Papierkante, genau eine markierte Zeile, Rechnung darunter, höchstens 40 pt Leerraum.
### Boerse-D2 · `3-depot`, `3-depot-dunkel`, `9-en-depot`
- Stört: Der umrandete Depotwert sieht wie ein Eingabefeld aus; nichts sagt, dass dahinter die Herleitung liegt.
- Lösung: Umrandung weg, nur Markerstreifen #DCF0EF (dunkel #14343C) hinter der unteren Hälfte der Ziffern, Zahl 44 pt leicht. Die Zeile darunter wird zum Link, 13 pt #025A64: „Aus 16 Belegen · Stand 18.12.2026 ›“, Tippfläche 44 pt. „Depotwert“ von halbfett auf normal 15 pt.
- Abnahme: kein Rahmen um die Zahl, sichtbarer Link mit Pfeil direkt darunter.
### Boerse-D3 · `3d-auswertung`
- Stört: Punkte #006170 und #258EA3 verschwimmen; „0,14 €“ wird von drei Absätzen erdrückt, 37,08 € steht dreimal da.
- Lösung: zweite Gruppe #8FC1CC, dritte #3F6EA6, gleiche Farben an den Strichen der Liste. Unter „0,14 €“ (34 pt) nur eine Zeile 15 pt „37,08 € Fondskosten im Jahr, geschätzt“; Ordergebühren und Erklärung hinter „So gerechnet ›“.
- Abnahme: Grenze bei 64 Punkten auf Armlänge erkennbar, 37,08 € nur einmal, höchstens eine Textzeile unter 0,14 €.
### Boerse-D4 · `2-startplan`
- Stört: drei Textzeilen mit 100 pt Abstand, kein Bild, wirkt unfertig neben der starken `1-begruessung`.
- Lösung: die Belegkarte aus der Begrüßung (Breite voll, 150 pt hoch) mit Markierung oben zeigen, darunter die drei Schritte mit Ziffer 1–3 (20 pt, #025A64), je 64 pt hoch, ohne Trennlinien. Hinweis und Knöpfe bleiben.
- Abnahme: Beleg im Bild, Schritte nummeriert, kein Leerraum über 80 pt zwischen Schritten.
### Boerse-D5 · `8-bezahlseite`
- Stört: Der Streifen „Kurswert 2.960,50 €“ steht ohne Zusammenhang über dem Titel und wirkt wie ein Fehler oder ein Preis.
- Lösung: Streifen weg; stattdessen „Belego Plus“ 28 pt, darunter ein kleiner Beleg mit drei Zeilen (90 pt hoch), mittlere markiert mit „Dividende netto 54,40 €“. Hinweis „Ohne Abo …“ streichen, die Tabelle sagt dasselbe.
- Abnahme: kein loser Betrag über dem Titel, nur noch ein Kleintext-Absatz vor der Tabelle.
### Boerse-D6 · `7-ich`, `10-ich-groesste-schrift`, `10-ich-pl-groesste-schrift`
- Stört: „Gespeichert: Positionen 5, Belege 16.“ klingt nach Maschine und füllt bei größter Schrift zwei Drittel des Bildschirms.
- Lösung: „5 Positionen, 16 Belege“ 20 pt, darunter 13 pt „Nur auf diesem iPhone“; Textstil Body statt Titel, bei größter Schrift auf 34 pt begrenzt. Abnahme: höchstens 4 Zeilen bei größter Schrift, erste Einstellung ganz sichtbar.


---

