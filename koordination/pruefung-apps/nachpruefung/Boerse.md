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

# Lauf 4, nachgeprüft 23.12.2026: Funktion bestanden, Noten 8/8/8/8/7, noch nicht fertig

## Funktion
# Boerse (Belego): Nachprüfung
**Lauf 4, 23.12.** · Zweig `claude/boerse-leitbild` @ 4461e1574 · Pfade ab `Apps/Boerse/`. Nur Quelltext, Läufe und Fotos gelesen, nichts auf einem iPhone gesehen.

**Funktion: BESTANDEN**, soweit ohne echte Belege prüfbar. Mac-Lauf 51238625056: grün, 64 Tests, 0 Fehler. Unterschied zum Endstand nur `scripts/aktive_apps.txt`.

| ID | Ergebnis | Beleg |
|---|---|---|
| Runde 3 | keine O-Punkte | – |
| P1 echte Belege | offen (Inhaber) | weiter nur erfundene Muster |

**Umbau gelesen:** Die neue Rechnung im Belegblatt erscheint nur, wenn Stück × Kurs auf den Cent aufgeht (`Views/BelegBlatt.swift` `rechnung`), und verschwindet bei „Beträge ausblenden“. Die Kosten-Einzelheiten sind hinter „So gerechnet“ erreichbar, nicht verloren. Rechenkern unverändert. 371 Texte in 8 Sprachen, Platzhalter stimmen.
**Tests:** Sie prüfen die echten Funktionen mit im Test gebauten Belegen und den eingebauten Beispieldaten, kein echter Bank-Beleg.

## Neue Aufgaben
- **Boerse-O1** (klein, neu) „Aus 16 Belegen“ unter dem Depotwert kann zu viel versprechen. `Views/DepotView.swift:151` zählt alle eingelesenen Belege, auch für Ausschüttungen und verkaufte Papiere, und lässt Eingaben von Hand weg. Ein Beleg und vier Positionen von Hand ergeben „Aus 1 Beleg“. Lösung: Sind Buchungen zu gehaltenen Positionen von Hand dabei, „Aus X Belegen und eigenen Eingaben“ in 8 Sprachen. Abnahme: Test mit gemischtem Depot.

## Weißes Foto 5-ausschuettungen: keine Ursache gefunden
Belegt:
- Auch die Menüleiste fehlt, sichtbar ist nur die Statusleiste. Das Foto ist Byte für Byte gleich mit dem weißen von Paketlotse. Leer ist also das ganze Fenster, nicht nur die Seite.
- `Views/AusschuettungenView.swift` ist seit Runde 3 unverändert. Dieselben Daten in größter Schrift erscheinen im selben Lauf richtig; auf dem Foto vom 18.12. war die Seite in normaler Schrift da.
- Kein `ViewThatFits`, kein `GeometryReader`, kein Rückweg über gespeicherte Werte in dieser Datei. Das einzige `minimumScaleFactor` (Zeile 127) steht in einer senkrechten Anordnung. In den Säulen sind nur Texte fester Größe. Die Menüleiste des Kerns misst zwar ihre Höhe und gibt sie weiter, ihre Höhe hängt aber nicht davon ab: keine Schleife.
- Keine Warteschlange, die den Start anhält. Synchron vor dem ersten Bild laufen nur Schriften anmelden, Beispieldaten anlegen und ein Schlüsselbund-Zugriff des Kerns.

Nicht ausgeschlossen: Eine Schleife oder Blockade im allerersten Bild sähe genauso aus. Größte Schrift ist eine andere Anordnung, daher ist die Seite in normaler Schrift nicht ganz so klar entlastet wie bei Paketlotse.
Nur Verdacht, gemeinsam für alle Apps: der Schlüsselbund-Zugriff beim Start (`Packages/PhotoCore/Sources/PhotoCore/Access/Purchases.swift:30`) wartet auf einen Systemdienst, oder der Simulator zeigt das erste Bild nicht an.

**So klärt es sich:** In `scripts/screenshots.sh` beim leeren Foto vor dem Beenden der App `sample "$(pgrep -nx "$APP")" 3` und die Rechenlast mit `ps -o %cpu,state` sichern, danach die App einmal neu starten und neu fotografieren. Hauptfaden voll beschäftigt mit Layout → Schleife; wartet im Schlüsselbund → Kern; ruht in der Ereignisschleife → Simulator.

## Nur am iPhone prüfbar
- Echte Belege; Start direkt nach dem Beenden (20-mal), Reiter „Erträge“ in normaler Schrift; Marke im Belegblatt mit „Bewegung reduzieren“; Depotwert mit VoiceOver.

## Design (blind)
# Boerse (Belego) – Design-Blindprüfung
Noten: leicht/modern 8 · menschlich 8 · eigenständig 8 · Klarheit 8 · Handwerk 7

Stark: Der Beleg mit markierter Zeile (3b-belegzeile) macht jede Zahl nachprüfbar, das ist ein echter eigener Gedanke. „Von je 100 €“ als 100 Punkte (3d-auswertung) ist vorbildlich.
Schwach: Der überstehende Erfassen-Knopf verdeckt Inhalt, Fragebogen und Leerbild sind Standard, viele kleine graue Zeilen.

**Boerse-D1 – Menüleiste verdeckt Inhalt** (3-depot, 3-depot-dunkel, 9-en-depot, 3e-position)
Stört: Der runde Knopf ragt in „Freistellungsauftrag 480 € / 1.000 €“; die Zeile ist halb abgeschnitten, ebenso „Bestand 85 Stück“ in 3e.
Lösung: Knopf in die Leiste setzen: 48 pt Kreis, Oberkante 6 pt unter der Trennlinie, Wort „Erfassen“ entfällt. Unterer Innenabstand der Seite Leistenhöhe + 24 pt. Depotliste enger: Namen einzeilig „Vanguard FTSE All-World“, Zusatz „Dist · 85 Stück · 39,9 %“ in Zeile zwei.
Abnahme: Kein Text berührt den Knopf; „Freistellungsauftrag“ steht vollständig.

**Boerse-D2 – Markenzeichen: ein Textmarker, der den Beleg findet** (3-depot, 3b-belegzeile, 3c-depotwert, 6-wissen, 2-startplan)
Stört: Zwei Sprachen: im Depot weicher Marker hinter der Zahl, im Beleg ein umrandeter Kasten wie ein Eingabefeld.
Lösung: Überall derselbe Markerstrich: #CFEAF2, ohne Rand, untere 60 % der Zeile, 6 pt über den Text hinaus, linke und rechte Kante leicht schräg (3°). Tippt man auf eine Zahl, wandert ihr Strich in 0,45 s mit in den aufgehenden Beleg und legt sich dort von links nach rechts auf die Quellzeile. Dunkel: #164A57. Es gibt je Bild nur einen Strich.
Abnahme: Kein umrandeter Markierungskasten mehr; Zwischenbild zeigt den Strich zwischen Depotwert und Beleg.

**Boerse-D3 – Zweites Bild wiederholt das erste** (1-begruessung, 2-startplan)
Stört: Zweimal derselbe Beleg mit 2.960,50 €, dann das übliche 1-2-3 mit großer Leere dazwischen, zwei Knöpfe und Kleintext.
Lösung: Schrittliste streichen. 2-startplan zeigt eine Umwandlung: oben Belegausschnitt 120 pt mit markiertem Kurswert, darunter dieselbe Zahl als Depotzeile „Vanguard … 2.960,50 €“, verbunden durch eine senkrechte Linie 2 pt #005A6E. Titel „Aus Ihrem Beleg wird Ihr Depot.“ 28 pt. Hinweis 13 pt eine Zeile.
Abnahme: keine Ziffern 1, 2, 3; Beleg und Depotzeile auf einem Bild.

**Boerse-D4 – Leeres Depot sieht nach Laden aus** (2c-leer)
Stört: „Depot“, „Depotwert“, „–“, gestrichelter Balken und graue Balken wirken wie eine hängende Seite.
Lösung: Gerippe und Strich weg. Leerer Beleg, weiß, 1 pt #D5DEE3, 300×200 pt, vier Zeilenwörter (Stück, Kurs, Kurswert, Gebühren) in #7C8994 ohne Werte, Kurswert mit Marker. Darunter „Der erste Beleg macht den Anfang.“ 22 pt und Hauptknopf; „Beispieldepot ansehen“ bleibt.
Abnahme: keine grauen Platzhalter-Balken.

**Boerse-D5 – Position: Eigenes zuerst** (3e-position)
Stört: Zwei Absätze Lehrbuch vor der Frage „Was habe ich?“; der Wert der Position fehlt auf dem ersten Blick; dreistöckige Kaufzeilen.
Lösung: Unter dem Namen „10.914,00 €“ 44 pt dünn mit Marker, darunter „85 Stück“ 17 pt. Dann Käufe: Datum und Stück 16 pt, Betrag 13 pt; Gebühr nur im Beleg. „Was ist das?“ ans Ende, zwei Zeilen und „Mehr“.
Abnahme: Wert und Stückzahl stehen in der oberen Bildhälfte, mindestens drei Käufe ganz sichtbar.

**Boerse-D6 – Große Schrift und Kleingedrucktes** (10-ich-groesste-schrift, 7-ich, 3-depot)
Stört: „Freistellungsauftr/ag“ bricht mitten im Wort, der Betrag darunter ist verdeckt; Fußtexte in 7-ich und Stückzeilen sind um 11 pt.
Lösung: Trennstelle „Freistellungs-/auftrag“ hinterlegen, Betrag in eigene Zeile. Kleinste Inhaltsschrift 13 pt, #4E5B66; Steuerhinweis in 7-ich hinter „So gerechnet“ legen.
Abnahme: korrekte Trennung mit Bindestrich, kein Fußtext länger als zwei Zeilen.

# Lauf 5, Design blind benotet 23.12.2026: 9/8/7/8/7, noch nicht fertig (Funktion folgt)

# Boerse (Belego) – Design-Blindprüfung

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 8 | 7 | 8 | 7 |

**Muss bleiben:** der hellblaue Textmarker (#CFEAF3) als einziger Akzent; antippbarer Depotwert mit Beleg und Rechenweg (`3c-depotwert`, `3b-belegzeile` mit „5 × 126,10 € = 630,50 €“); „Wofür sind die 1,50 €?“ (`6-wissen`), der stärkste Satz der App; 100 Punkte für 100 € (`3d-auswertung`); dünne große Zahlen auf Weiß; kein Rot/Grün und kein Kursdrama.

## Aufgaben nach Wirkung (Maße in pt)
**Boerse-D1 · Markenzeichen: der Belegstapel** (`3-depot`, `3-depot-dunkel`, `9-en-depot`)
Stört: große Zahl, farbig unterlegt, darunter geteilter Balken und Liste: das hat Handfest im selben Haus fast genauso. Dass die Zahl aus Belegen kommt, steht nur als 14er-Link da.
Lösung: Link ersetzen durch einen Stapel. Vorn der neueste Beleg als Papier, volle Breite, 52 hoch, Ecken 3, Rand #D5DADC, weiß: links „Kauf 18.11.2026“ (15), rechts „632,00 €“ mit Marker. Dahinter je weiterem Beleg eine Papierkante, 3 versetzt, höchstens 8. Darunter „9 Belege“ (13, #46565B), dazu „und eigene Eingaben“. Antippen fächert den Stapel auf, jede Zeile öffnet `3b-belegzeile`. Neuer Beleg gleitet sichtbar obenauf. Der Rechenweg bleibt am Antippen der großen Zahl. Dunkel: Papier #171D21, Rand #3A454B.
Abnahme: unter der Zahl liegt ein Papierstapel mit sichtbaren Kanten; die Startseite ist ohne Namen nicht mit Handfest verwechselbar.
**Boerse-D2 · Depot kürzen** (`3-depot`)
Stört: fünf Positionen, Balken, zwei Überschriften und zwei Steuerzeilen; „Gebühren“ wird von der Menüleiste angeschnitten. Farbstriche links wiederholen den Balken, Töne 4 und 5 (Blau, Graublau) sind als 3-pt-Strich kaum zu trennen.
Lösung: „Wie sich der Wert verteilt“ streichen; Balken 14 hoch, „Auswertung“ rechts darunter. Statt der Striche liegt je Zeile ein eigener Balken unter dem Namen, 3 hoch, Länge = Anteil an der größten Position, einheitlich #005A6C. Abstand nach der Liste 24 statt rund 45.
Abnahme: „Gebühren, 12 Monate“ steht vollständig mindestens 12 über der Leiste; die Reihenfolge der Größe ist ohne Lesen erkennbar.
**Boerse-D3 · Einstieg: Beleg fließt ins Depot** (`1-begruessung`, `2-startplan`, `2c-leer`)
Stört: dreimal fast derselbe Kasten hintereinander. In `2-startplan` schwebt die Allianz-Zeile frei, die Linie endet im Leeren über der Zahl, darüber 105 und darunter 140 tote Fläche. „Keine Anlage- oder Steuerberatung“ doppelt.
Lösung: Startplan: Beleg 24 unter den Text, Markerstreifen läuft als durchgehendes Band (12 breit, #CFEAF3) aus „Kurswert“ nach unten und mündet in „2.960,50 €“ der Depotzeile, auf der er weitergeht; Zeile mit Haarlinien oben und unten, darunter „Ihr Depot 2.960,50 €“ in 44. `2c-leer`: leerer Beleg volle Breite statt eingerückt (jetzt 32 schmaler je Seite), Hinweis dort weglassen.
Abnahme: das Band berührt beide Zahlen; keine leere Fläche über 60 zwischen den Elementen.
**Boerse-D4 · Erfassen ohne Platzhalter-Optik** (`4-erfassen`, `9-pl-erfassen`)
Stört: graue Balken in grauem Kasten sehen nach Ladezustand aus; „Abrechnung hierher“ klingt nach Ablegen, doch das Feld tut nichts. Fotografieren wird nicht angeboten, obwohl die App „Foto“ verspricht.
Lösung: Kasten weg. Echter Beleg (Papier wie in `1-begruessung`, 200 hoch) mit wanderndem Marker, darüber „Abrechnung lesen lassen“ (22). Hauptknopf „Abrechnung fotografieren“, darunter gleichrangige Zeilen: Aus Fotos, PDF oder Bild aus Dateien, Von Hand. „Noch 3 gratis“ unter dem Knopf.
Abnahme: keine grauen Balken; Kamera ist auf einem echten Gerät die erste Wahl (falls sie nur im Testgerät fehlt, Bild vom Gerät nachreichen).
**Boerse-D5 · Größte Schrift** (`10-depot-`, `10-position-`, `10-ertraege-`, `10-ich-groesste-schrift`)
Stört: „· Stand 18.12.2026“ beginnt mit verwaistem Punkt; Farbstrich reicht nur neben die erste Zeile des Namens; Marker stößt an den Rand; Pfeile bleiben winzig; die Zahl ist kaum größer als der Text; Menüleiste ohne Beschriftung. „Ich“: Kopfzeile klein, Rest riesig.
Lösung: bei Umbruch Trennpunkt weg; Strich über volle Zeilenhöhe; Marker höchstens bis 12 vor den Rand; Pfeile 60 % der Schriftgröße; Nebenangaben auf 28 begrenzen; Kurzname „Vanguard FTSE All-World“, voller Name darunter in 24.
Abnahme: keine Zeile beginnt mit „·“; auf `10-position` ist „So ist Ihr Bestand entstanden“ vollständig sichtbar.
**Boerse-D6 · Handwerk** (`3-depot-dunkel`, `3d-auswertung`, `3e-position`, `6-wissen`, `8-bezahlseite`)
Lösung: dunkle Menüleiste #0D1114 statt #000000 (harte Kante), dunkle Einblendung #171D21 statt fast gleicher Grundfarbe (`3b-belegzeile-dunkel`). „0,14 €“ dünn in 44 wie alle Hauptzahlen, jetzt fett. „+ 1.734,00 €“ in 17 #0F1A1D statt kleiner als die Zeilen daneben. „Ordergebühr“ aus „Weitere Begriffe“ streichen, steht direkt darüber. „Gewicht im Depot“ ohne grauen Kasten. Bezahlseite: Tabellenzeile „Positionen“ nicht halb durchsichtig hinter dem Knopf, 16 Abstand.
Abnahme: keine Kante zwischen Seite und Leiste im Dunkeln; alle Hauptzahlen gleich dünn; keine halbe Zeile.
**Bilder, die nicht zum selben Stand zu gehören scheinen:** `3-depot-oesterreich`: Abstand Titel zu „Depotwert“ rund 22 kleiner als bei `3-depot` und `3-depot-dunkel`, alles darunter höher. `9-en-depot`: Datum steht im Link statt in der Zeile „Portfolio value“, also anderer Aufbau. Beide neu aufnehmen oder Abweichung im Bau beheben. Kein Fehler, aber verwirrend: „9 Belege“ (Depot) und „16 Belege“ (`7-ich`).
