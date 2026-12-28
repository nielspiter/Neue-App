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


# Boerse (Belego): Funktionsprüfung Runde 7
24.12. · `de338fdea` gegen `4461e1574` · Pfade ab `Apps/Boerse/`, V = `Sources/Views/`. Nur Quelltext, Tests, Protokoll und Fotos gelesen, einzelne Regeln in Python nachgerechnet (`boerse_check.py` daneben); nichts bedient.

**Urteil: NICHT BESTANDEN.** Drei mittlere Punkte (B1 bis B3), nichts Schweres. Alle drei sind älter als dieser Umbau und wurden bisher übersehen. O1 ist behoben.

**O1 behoben:** `DepotView.quellen` (V`DepotView.swift:359`) zählt nur Belege gehaltener Papiere und erkennt Handbuchungen und Handkurse. Ein Beleg und vier Positionen von Hand ergeben „1 Beleg und eigene Eingaben“, auch „Ich“ zählt so. Test mit gemischtem Depot vorhanden (`Tests/WirkungTests.swift:489`). Nicht widerlegbar.

## Offene Punkte
| ID | Schwere | Befund und Beleg | Lösung |
|---|---|---|---|
| B1 | **mittel** | **Zahl mit drei Nachkommastellen wird das Tausendfache, wo der Punkt das Komma ist** (Englisch; iPhone mit Region Schweiz). Die App füllt das Feld selbst mit „0.587“ oder „92.344“, beim Speichern macht `DokumentLeser.zahl` (`Sources/DokumentLeser.swift:527-530`) daraus 587 Stück oder 92.344 € Kurs. Betroffen: alle Felder beim Erfassen (V`ErfassenView.swift:478-482,595-600`), Buchung korrigieren (`:460`), Kurs und TER der Position (V`PositionView.swift:385,395`: dort genügt „Speichern“ ohne Änderung), TER-Frage (V`ErfassenView.swift:101`). Beim Beleg warnt nur die Rechenprobe, Speichern geht trotzdem; bei Korrektur, Handeingabe und Kurs warnt nichts. Drei Stellen sind üblich, sogar das Beispieldepot hat 92,344. Auf einem Schweizer Beleg liest auch die Texterkennung „CHF 102.345“ als 102345. Der Erbauer hat nur „Ich“ repariert | Eine Funktion `eingabe(_:locale:)` für alle Felder: Dezimal- und Tausenderzeichen der App-Sprache, dazu das Zeichen der iPhone-Tastatur. `zahl` nur noch für Belegtext, bei CHF-Belegen mit Punkt als Komma. Kurs nur übernehmen, wenn der Text geändert wurde. Test: `genau` und `eingabe` hin und zurück für 0,587 · 10,125 · 92,344 in 8 Sprachen und de_CH |
| B2 | **mittel** | **Österreich: „Einbehaltene KESt“ lässt die KESt aus Verkäufen weg.** `freibetrag` nimmt nur Ausschüttungen (`Sources/Rechner.swift:247,375-379`), obwohl die Steuer des Verkaufsbelegs gespeichert ist. Verkauf mit 100 € KESt und Dividende mit 27,50 € zeigen 27,50 € statt 127,50 €. Das Blatt darunter zählt den Verkaufsgewinn aber bei den Erträgen mit. Betrifft zahlende Nutzer nach jedem Verkauf mit Gewinn | Für AT `steuern` aus Verkäufen dazuzählen; CH unverändert (Verrechnungssteuer nur auf Erträge). Test mit Verkauf und Dividende |
| B3 | **mittel** | **Ladentext verspricht in 7 Sprachen, was der Leser nicht kann.** Französisch „avis d’opéré“, Spanisch, Polnisch usw. (`STORE.md:61,98,135,172,209,246,283`; auch in der App: `fr.lproj:248`). Gesucht wird nur nach deutschen Wörtern (`Sources/DokumentLeser.swift:340-359`). Ein nachgebauter französischer Beleg ergibt nur Kennung und Name; das reicht als „gelesen“ und verbraucht eine von drei Gratis-Auslesungen (V`ErfassenView.swift:275-279`) | „Liest Abrechnungen in deutscher Sprache (Deutschland, Österreich, Schweiz)“ in Ladentext, Erfassen und Hilfe, 8 Sprachen. Gratis-Auslesung erst zählen, wenn Art und Stück oder Betrag gelesen sind |
| B4 | klein | **Teilfreistellung fehlt.** Aktienfonds zählen voll statt zu 70 % (`Rechner.swift:182-186,246`). Beispieldepot: 480 € statt rund 445 €. Weicht zur vorsichtigen Seite ab und heißt „Schätzung“, nennt den Grund aber nirgends; „übersteigen den Freistellungsauftrag“ kann falsch erscheinen | In `allowance.note` für Deutschland: „Die Teilfreistellung für Fonds (bei Aktienfonds 30 %) und die Vorabpauschale sind nicht berücksichtigt.“ |
| B5 | klein | **Falsch gespeicherter Freistellungsauftrag „1“** (alter Fehler auf Englisch) bleibt stehen. Er ist erkennbar: Einen Auftrag über 1 € oder 2 € vergibt praktisch niemand | Einmal beim Start: genau 1 → 1.000, genau 2 → 2.000 |
| B6 | klein | **Derselbe Verkauf mit zwei Beträgen:** in der Position vor Steuern (`Rechner.swift:488`), unter „Belege“ nach Steuern (`Sources/Depotblatt.swift:38`) | In V`PositionView.swift:184` auch `Depotblatt.ausmachend` der Buchung zeigen |
| B7 | klein | **Ladentext: Test für „monatlich oder jährlich“** (`STORE.md:43` und 7 Sprachen). Die Bezahlseite bietet ihn beim Monatsabo nicht an (Foto 8) | „jährlich mit 7 Tagen gratis oder monatlich“ |
| B8 | klein | **Webseiten ungenau** (`docs/belego/`): Datenschutz nennt erst Fotos und PDFs als gespeichert, dann „nicht aufbewahrt“. „Alle Daten“ löscht der Knopf nicht: Land, Auftrag, Gebühr und Sprache bleiben (V`ProfilView.swift:289`). Hilfe spricht noch von „Freibetrag-Uhr“ | Fotos und PDFs aus der Aufzählung nehmen; Löschen ergänzt die Einstellungen; „Freistellungsauftrag“ |
| B9 | klein | **Kleine Texte:** „Laut Ihren … Auszügen“ (`analysis.source`), Auszüge liest die App nicht, Kurse können von Hand sein. „Von Hand eingeben … immer frei“ endet bei der elften Position. VoiceOver sagt bei „Auswertung“ und „Verkaufte Positionen“ „Erklärung öffnen“ (V`DepotView.swift:552`). Beispieldepot Schweiz zieht 35 % Verrechnungssteuer auf deutsche und irische Papiere ab, die fällt nur auf Schweizer Erträge an | „Laut Ihren Belegen und Eingaben“; „bis 10 Positionen“; Hinweis als Wert übergeben; im Beispiel für CH 0 |

## Durchgesehen, in Ordnung
- **Unterschied zum Kaufpreis:** alle Bedingungen aus G stehen im Code und einzeln im Test; nach dem ersten Beleg keine Zeile. 27.380,50 − 22.155,00 = 5.225,50 €, Gutschriften 479,95 € netto. Der Rechenkern ist unverändert: Teilverkauf nach Durchschnitt, verkaufte Papiere, Reihenfolge am selben Tag. Durchschnitt statt FIFO sagt nur „Verkaufte Positionen“.
- **Jahreswechsel, Beispieldepot, alte Daten:** Uhr stellt sich um Mitternacht; der erste eigene Beleg entfernt alles Beispielhafte und beendet dessen Plus. Keine gespeicherten Felder oder Schlüssel geändert.
- **Funktionen:** selbst verglichen, keine verloren, kein toter Knopf. Einen Tipp weiter liegen Kurs und Gebühr je Kauf, Steuer je Gutschrift und Steuerhinweis. Zeitraum der Ausschüttungen je Position entfiel.
- **Datenschutz:** Die App sendet nichts. `AnalysisClient` ist die einzige Netzstelle des Kerns und wird hier nicht benutzt, also gehen auch Sprache, Land und Kennung nicht hinaus. „Nur auf diesem iPhone“ stimmt in 8 Sprachen. „Nur das Foto“ steht nur in der internen `LEITBILD.md:119`.
- **Beratung:** keine Empfehlung oder Zusage gefunden; Gewichtssatz und Annahmen sind gekennzeichnet.
- **Bezahlseite:** Preis, erste Abbuchung, Verlängerung, Kündigung und Erinnerung an Tag 5 stimmen mit dem Code überein.
- **Bedienhilfen, Sprachen:** Anteil je Position in der VoiceOver-Beschriftung, „Bewegung reduzieren“ überall abgefragt, Texte in 8 Sprachen vollständig (`check_strings.py`).

## Tests und Lauf
- 64 Namen in Runde 4, jetzt 85: keiner verschwunden, 21 neu. Angepasst: `testDepotSourceSaysWhereTheValueComesFrom` (neue Regel, nicht schwächer) und `testBandAndColumnsAreTrueToScale` (Säulenhöhe, gleichwertig). Echte Regeln. Lücken: `testGermanNumbersAndISINCheckDigit` schreibt „2.960“ = 2960 fest, kein Test speichert drei Nachkommastellen auf Englisch oder für die Schweiz; keiner prüft KESt aus Verkäufen.
- **Lauf 51438120534 selbst gelesen:** grün, Prüfstand `732782e1d`, 85 Tests, 0 Fehler. App-Ordner (`7f793e9cf`) und `Packages` (`c7631cc2e`) haben dieselbe Git-Kennung wie der Endstand. Die Kern-Tests liefen dort nicht.

## Nur am iPhone prüfbar
Echte Belege, Kamera, Kauf, Mitteilung an Tag 5, VoiceOver, Bewegungen, Uhr nach Mitternacht; B1 auf einem Gerät mit Region Schweiz.
## Braucht den Inhaber
Anonymisierte echte Abrechnungen (DE, AT, CH). Entscheidung zu B3: Ladenländer und Sprachen. Test nur beim Jahresabo einrichten. Name, Anschrift und E-Mail auf den Webseiten. Rechtsprüfung laut `APP.md:43`.

## Design Runde 6
Noten: leicht/modern 8 · menschlich 9 · eigenständig 8 · Klarheit 8 · Handwerk 7

**Muss bleiben:** Depot als Blatt auf einem Belegstapel (3-depot); Textmarker als einzige Zierde; kein Kursrausch, kein Rot/Grün; Rechnung „5 × 126,10 € = 630,50 €“ unter dem Beleg (3b); Depotwert zum Nachrechnen (3c); 100 Punkte für 100 € (3d); „Wofür sind die 1,50 €?“ (6); Marker-Weg vom Beleg zum Depot (2-startplan); Dunkelansicht.

**D1 – Prüfen ist die wichtigste Seite und sieht aus wie ein Systemformular** (4b-pruefen)
- Stört: kein Beleg zu sehen, gegen den man prüfen könnte; Beträge roh als „126,1“, „630,5“, „1,5“; Name abgeschnitten („Vanguard FTSE All-…“); „bitte / prüfen“ bricht winzig um; Hinweis blassgrau; Speichern nicht sichtbar; andere Ränder (33 statt 21 pt) als alle anderen Seiten.
- Lösung: Titel „Stimmt das so?“ (28 pt, wie andere Seiten). Darunter der Ausschnitt des fotografierten Belegs, 140 pt hoch, Rahmen 1 pt #BFD5DB; der Marker #CFE8F1 liegt auf der Zeile, die unten gerade gewählt ist. Dann ein Blatt wie in 3b: Wertpapier (zweizeilig erlaubt), Datum, Stück 5, Kurs 126,10 €, Kurswert 630,50 €, Gebühr 1,50 €. Haken entfallen; nur Unsicheres trägt rechts „Steuern prüfen“ in #A3195B, 15 pt, und steht zuoberst. ISIN, Art, Uhrzeit unter „Weitere Angaben“. Fester Fußknopf „Speichern“, 58 pt, #005A6B.
- Abnahme: Beleg und Zahlen gleichzeitig sichtbar, jeder Betrag mit zwei Stellen und €, nichts gekürzt, Speichern ohne Scrollen, 21 pt Seitenrand.

**D2 – Marker streicht Text durch statt ihn zu markieren** (1-begruessung, 2-startplan, 2c-leer, 3b-belegzeile hell/dunkel, 3c-depotwert, 6-wissen, 8-bezahlseite)
- Stört: In kleinen Zeilen ist der Marker nur rund 6 pt hoch, läuft durch die untere Schrifthälfte und durch die leere Mitte; das wirkt wie „gestrichen“, bei Geldbeträgen das falsche Signal. In 2-startplan sieht er aus wie ein Rohr.
- Lösung: Bei Zeilen bis 20 pt Schrift Marker 22 pt hoch, volle Zeilenhöhe hinter dem Text, durchgehend von 6 pt vor bis 6 pt nach dem Text, Enden leicht schräg wie bei der großen Zahl. Hell #DDF0F6, dunkel #164650. In 2-startplan ebenfalls 22 pt, in der Kurve außen ohne harte Innenkante. Große Zahlen unverändert.
- Abnahme: Kein Buchstabe wird von einer Farbkante geschnitten; Zeile wirkt hervorgehoben, auch dunkel und zweizeilig auf 9-pl-erfassen.

**D3 – Nach dem ersten Beleg endet der Weg** (3a-ein-beleg)
- Stört: Halbe Seite leer; der Balken mit nur einem Teil sagt nichts; 630,50 € steht doppelt; kein nächster Schritt.
- Lösung: Bei einer Position Balken weglassen. In der Zeile statt des doppelten Betrags „5 × 126,10 €“. Unter „1 Beleg“ und „Freistellungsauftrag“ mit 28 pt Abstand Knopf „Nächsten Beleg erfassen“ (58 pt, #005A6B); verschwindet ab dem dritten Beleg.
- Abnahme: 630,50 € nur einmal, ein klarer Hauptknopf; 3-depot unverändert.

**D4 – Begrüßung verspricht Erklären, zeigt es aber nicht** (1-begruessung, 11-begruessung)
- Stört: „Belego erklärt jede Zeile“ steht unter einem unerklärten Beleg, darunter rund 320 pt leer.
- Lösung: Marker auf „Ordergebühr 1,50 €“, darunter mit 20 pt Abstand die Antwort aus 6: „Wofür sind die 1,50 €?“ (22 pt fett) und „Ihre Bank berechnet sie für die Ausführung des Kaufs.“ (17 pt). Alter Satz wird kürzer: „Foto rein, jede Zeile erklärt.“ direkt unter dem Titel.
- Abnahme: Frage und Antwort stehen sichtbar beim markierten Betrag, auch auf dem kleinen Gerät ohne Scrollen.

**D5 – Markenzeichen: die Zahl führt zu ihren Belegen** (3e-position, 3e-position-dunkel)
- Stört: Der Marker-Weg aus 2-startplan, die beste eigene Idee, kommt im Alltag nie wieder vor. Auf 3e muss man selbst merken, dass 5 + 20 + 60 die 85 Stück sind, und die Zeilen zeigen nicht, dass Belege dahinterliegen.
- Lösung: „85 Stück“ unter der großen Zahl markieren; Marker läuft am rechten Rand (8 pt breit, #CFE8F1, 6 pt neben den Zeilen) hinunter zu einer neuen Summenzeile „= 85 Stück“ / „9.180,00 €“ unter den drei Käufen, gleiches Markerband. Zeile „Anschaffungswert“ unten entfällt, ihr Zusatz „mit 11,30 € Gebühren“ wandert in die Summenzeile. Jede Kaufzeile bekommt einen Pfeil und öffnet ihren Beleg (3b). Beim Öffnen zeichnet sich der Weg einmal in 0,6 s.
- Abnahme: Von „85 Stück“ führt ein durchgehender Marker zur Summe, kein Betrag wird verdeckt; größte Schrift: nur die zwei Markierungen ohne Randweg.


# Boerse (Belego): Funktionsprüfung Runde 8
24.12. · `b9c00453b` gegen `de338fdea` · Pfade ab `Apps/Boerse/`, V = `Sources/Views/`. Quelltext, Tests, Protokoll und Fotos gelesen, Regeln in Python nachgebaut (`boerse_check9.py` daneben); nichts bedient.

**Urteil: NICHT BESTANDEN.** B1 bis B9 sind im Kern behoben. Zwei mittlere Punkte sind offen: C1 (neuer Beleg-Ausschnitt) und C2 (ein falscher Satz im Datenschutz). Nichts Schweres, keine falsche Rechnung gefunden.

## B1 bis B9
| ID | Stand | Beleg |
|---|---|---|
| B1 | behoben, Rest C3 | `Sources/Eingabe.swift:11`. Alle Zahlenfelder nutzen sie. Selbst gerechnet: 14 Sprach- und Regionsformen × 14 Tastaturen, 9.408 vorbelegte Zahlen (auch 0,587, 1.234,50, 12.846,90) hin und zurück, 0 Fehler. Punkt, Komma, beide Apostrophe, normales, geschütztes und schmales Leerzeichen gelesen. Kurs ohne Änderung bleibt (V`PositionView.swift:549`) |
| B2 | behoben | `Sources/Rechner.swift:278`: 100 + 27,50 = 127,50 €; mit 41,25 € Gutschrift 86,25 €. DE und CH unverändert |
| B3 | behoben | `STORE.md` in 8 Sprachen, V`ErfassenView.swift:293`; gezählt wird erst mit Art und Stück oder Betrag |
| B4–B7 | behoben | `allowance.note.de`; `Rechner.swift:76` (einmalig); V`PositionView.swift:247`, Rest C4; `STORE.md:43` |
| B8 | teilweise | Aufzählung, Hilfe und Löschen der Einstellungen stimmen. Neuer falscher Satz: C2, Reste C6 |
| B9 | behoben | Alle vier Texte und Hinweise, Beispiel Schweiz 0 % |

## Offene Punkte
| ID | Schwere | Befund und Beleg | Lösung |
|---|---|---|---|
| C1 | **mittel** | **Der Marker im Beleg-Ausschnitt zeigt bei Datum und Summen oft auf die falsche Zeile.** V`ErfassenView.swift:711-740` nimmt ohne Zahlentreffer die erste Zeile mit irgendeinem Stichwort. Datum: Steht oben „Datum 19.11.2026“ (Briefdatum) und darunter „Schlusstag 18.11.2026“, liest die App richtig den 18., markiert aber den 19. Steuern: 60,92 € ist eine Summe und steht nirgends; markiert wird die erste Zeile mit „Kapitalertrag…“, bei „Berechnungsgrundlage für die Kapitalertragsteuer 231,00“ also 231,00. Gebühren 6,40 €: markiert ist nur „Provision 4,90“. Seit dieser Runde gilt das für jedes angetippte Feld. Gespeichert wird das Richtige, aber der Nutzer sieht einen Widerspruch und „berichtigt“ womöglich richtige Werte | Datum: die Zeile suchen, die genau das gelesene Datum enthält, in der Rangfolge von `DokumentLeser.datum`; sonst kein Marker. Steuern und Gebühren: alle Zeilen markieren, aus denen die Summe entstand, sonst keine; „Bemessung“ und „Grundlage“ ausschließen, das Stichwort „steuer“ allein streichen. Test: Briefdatum über Schlusstag, zwei Gebühren, KapESt mit Soli |
| C2 | **mittel** | **Falsche Löschzusage im Datenschutz.** „Das Löschen der App entfernt auch ihn“ (den Zähler), englisch „until you delete the app“ (`docs/belego/privacy.html:20,24`). Er liegt im Schlüsselbund und bleibt gerade absichtlich nach Neuinstallation (`Packages/PhotoCore/…/Access/Keychain.swift:4`, `Purchases.swift:223`). Wer neu installiert, findet „Gratis-Auslesungen aufgebraucht“ | „Der Zähler bleibt auch nach dem Löschen der App im Schlüsselbund Ihres iPhones. Er enthält nur eine Zahl.“ DE und EN; Kommentar `Rechner.swift:83` passt schon |
| C3 | klein | **Rest von B1:** Löscht man im Feld Kurswert, Gebühren oder Steuern nur die Nachkommastellen („1.234,50“ → „1.234“), wird bei App-Sprache Deutsch und iPhone-Region Schweiz (ebenso Englisch und Region Deutschland) daraus 1,234. Beim Beleg warnt die Rechenprobe, von Hand nichts. Grund: Geldfelder rufen `Eingabe.zahl` ohne `stellen: 2` (V`ErfassenView.swift:745-750`) | Für Betrag, Gebühren, Steuern, Quellensteuer `stellen: 2`; unveränderten Text wie beim Kurs nicht neu lesen. Test dazu |
| C4 | klein | **Neu durch B6:** Zwei Käufe am selben Tag mit gleicher Stückzahl, aber anderem Kurs zeigen beide den Betrag des einen (V`PositionView.swift:247,284`). Vorher stimmte die Zeile; die Summe darunter bleibt richtig | Kennung der Buchung im Schritt mitführen statt sie zu suchen |
| C5 | klein | **Tippfläche der Zeilen auf der Prüfseite nur rund 22 hoch:** `contentShape` und Geste sitzen innen, die 44 kommen erst außen dazu (V`PruefBlatt.swift:107-117,196,269`). Menüs 40 (`:250`, V`ProfilView.swift:227`) | `frame(minHeight: 44)` vor `contentShape`; Menüs 44 |
| C6 | klein | **Datenschutz, Reste:** „Nur auf Ihrem iPhone gespeichert“ verschweigt die iCloud-Sicherung, in der die Daten liegen können. „Es bleibt nur ein Zähler“: Es bleiben auch zwei Merker für die Bewertungsfrage (`core.positiveMoments`, `core.reviewAskedVersion`), `depot.freistellung.berichtigt` und eine geplante Test-Erinnerung (`core.trial`) | Satz zur Sicherung ergänzen. Merker mitlöschen oder nennen; Erinnerung nennen, sie gehört zum weiterlaufenden Abo |
| C7 | klein, vor dem Hochladen Pflicht | **`PrivacyInfo.xcprivacy` ohne Datei-Zeitstempel (C617.1).** Der mitgelieferte Kern fragt ihn ab (`AI/ResultCache.swift:40-41,62-65`), der Kern hat keine eigene Datei. Apple kann das Hochladen ablehnen. „Keine Daten gesammelt“ stimmt | `NSPrivacyAccessedAPICategoryFileTimestamp` mit C617.1 ergänzen |
| C8 | klein | **Leeres Feld in „Ich“:** Wer die Depotgebühr löscht, behält ohne Hinweis den alten Betrag, das Feld zeigt grau „0“ (V`ProfilView.swift:250`); älter | Leer = 0; Unlesbares farbig zeigen |
| C9 | klein | **Prüfseite, älter:** Wird die Art nicht erkannt und „Steuer“ oder „Gebühr“ gewählt, müssen Stück und Kurs trotzdem gefüllt werden (V`ErfassenView.swift:514-523,545`). Quellensteuer eines Verkaufs wird mitgerechnet, steht aber nicht zum Prüfen da (`:600`) | `offenePruefung` auf Felder der gewählten Art beschränken; gelesene Quellensteuer auch beim Verkauf zeigen |

## Durchgesehen, in Ordnung
- **Rechnen:** Depotwert, Gewinn, Teilverkauf nach Durchschnitt, verkaufte Positionen, Reihenfolge am selben Tag, Ausschüttungen, Gebühren und Fremdwährung unverändert. Der Weg im Bild steht nur, wenn alle Schritte sichtbar sind und die Stückzahl aufgeht; bei Verkauf ohne Betrag. Foto Teilverkauf: 60 + 20 + 5 − 10 = 75.
- **Ausschnitt:** nur im Arbeitsspeicher, nichts zusätzlich gespeichert. Keine Funktion verloren, kein toter Knopf. Gespeicherte Felder unverändert; Jahreswechsel und Zeitzonen unberührt.
- **Beratung, Bezahlseite, Laden:** keine Empfehlung oder Zusage; Preis, erste Abbuchung, Erinnerung an Tag 5 und Kündigung stimmen, Test nur beim Jahresabo. `STORE.md` verspricht nichts Fehlendes.
- **Netz:** App benutzt `AnalysisClient` nicht; Foto, Sprache, Land und Kennung verlassen das iPhone nicht. Eine KI-Zustimmung ist deshalb nicht nötig. Texte in 8 Sprachen vollständig (`check_strings.py`).

## Tests und Lauf
- 85 Namen vorher, 106 jetzt: keiner verschwunden, 21 neu, echte Regeln. Geändert: `testGermanNumbersAndISINCheckDigit` (ergänzt), `testThousandsAreAlwaysSeparated` (neue Funktion, gleiche Werte), `testBandHasNoGap` (neue Maße, eher strenger). Keiner abgeschwächt. Lücke: Der Ausschnitt-Test nutzt einen Beleg ohne Briefdatum und mit nur einer Gebühr, darum fiel C1 nicht auf.
- **Lauf 51527786845 selbst gelesen:** grün, Prüfstand `ceebd50b2`, 106 Tests, 0 Fehler. App-Ordner (`ac20d48c4`) und `Packages` (`c7631cc2e`) gleich `b9c00453b`. Kern-Tests liefen nicht.

**Nur am iPhone prüfbar:** echte Belege, Kamera, Tippen mit Region Schweiz, VoiceOver, Bewegungen, Kauf, Mitteilung, Neustart nach „Alle Daten löschen“.
**Braucht den Inhaber:** anonymisierte echte Abrechnungen (DE, AT, CH; auch KESt-Gutschrift), Name, Anschrift und E-Mail auf den Webseiten, Test nur beim Jahresabo in App Store Connect, Rechtsprüfung (`APP.md:43`).

## Design Runde 7
| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

**Gesamteindruck:** Weiß, eine Farbe, feine Linien, große dünne Zahlen. Der Textmarker auf der Belegzeile ist ein echtes Markenzeichen aus dem Thema. Die Schwächen sitzen fast alle beim Prüfen und Eingeben, also dort, wo Vertrauen entsteht.

**Muss bleiben:** Markerstrich unter der großen Zahl (3-depot, 3e-position) · Markerband von „= 85 Stück“ nach oben (3e-position, auch dunkel und klein sauber) und vom Beleg zum Depot (2-startplan) · Belegstapel unter der Depotkarte · Rechenzeile „5 × 126,10 € = 630,50 €“ · 100 Punkte für 100 € (3d-auswertung) · Frage „Wofür sind die 1,50 €?“ (1-begruessung, 6-wissen) · Listen ohne Symbolkästchen · ruhige Leere auf 1-begruessung und 2-startplan · Dunkelfassung.
## Aufgaben nach Wirkung (alle Bildnamen mit Vorsatz „Boerse-“)
**Boerse-D1 – Markenzeichen: Das Markerband verbindet Beleg und gelesene Zahl** (4b-pruefen, 4b-pruefen-dunkel, 11-pruefen, 9-en-pruefen)
- Stört: Zwei Kästen mit fast denselben Zeilen stehen unverbunden untereinander. „Kurswert“ ist in beiden markiert, der Zusammenhang muss erraten werden. Gerade hier fehlt das Band, das 2-startplan verspricht.
- Lösung: Beide Kästen rechts um 32 pt schmaler (wie 2-startplan). Von der markierten Belegzeile läuft ein 14 pt breites Band rechts außen, Eckradius 16, in die markierte Feldzeile; hell #CFE8F1, dunkel #184A55, hinter dem Text. Tippen auf ein Feld versetzt Marker, Band und Belegausschnitt auf diese Zeile (0,3 s; bei „Bewegung reduzieren“ ohne Animation). Steht die Zeile nicht auf dem Beleg: kein Band. Sonst nichts hinzufügen.
- Abnahme: 4b zeigt ein durchgehendes Band von „EUR 630,50“ zu „630,50 €“; ein zweites Bild mit gewähltem „Kurs“ zeigt es auf 126,10. Auf 11-pruefen bleibt die Rechenzeile über „Speichern“ sichtbar.

**Boerse-D2 – Unsichere Angaben ehrlich und eindeutig zeigen** (4c-pruefen-unsicher)
- Stört: Das heutige Datum 24.12.2026 steht markiert da, als sei es gelesen, daneben „Stimmt so“: Ein Tipp speichert ein falsches Kaufdatum. Direkt darüber zeigt der Beleg „Schlusstag 18.11.2026“ und „Kurs EUR 126,10“, die App meldet „nicht gefunden“ und „nicht gelesen“. „nicht gelesen“ und „Kurs prüfen“ sagen dasselbe doppelt.
- Lösung: Kein Datum vorbelegen. Offene Felder je eine Zeile, 52 pt hoch: links Name, rechts „Datum wählen“ bzw. „Kurs eintragen“ in #00596B, 17 pt halbfett; darunter einmal „Auf dem Beleg nicht erkannt“, 13 pt, #A3195B. „Stimmt so“ und „Kurs prüfen“ entfallen. Marker nur auf Gelesenem oder Bestätigtem. Ergibt Kurswert ÷ Stück einen Kurs, diesen als „126,10 € übernehmen“ anbieten. Testbeleg so wählen, dass Datum und Kurs dort wirklich unlesbar sind.
- Abnahme: Kein heutiges Datum im Bild, genau ein Rottext je offenem Feld, Beleg und Meldung widersprechen sich nicht.

**Boerse-D3 – Beleg auch bei größter Schrift zeigen** (10-pruefen-groesste-schrift)
- Stört: Der Belegausschnitt fehlt ganz. „Stimmt das so?“ und „Auf dem Beleg nicht gefunden“ sind ohne Beleg nicht prüfbar.
- Lösung: Unter „Kauf“ den Ausschnitt in voller Breite, 112 pt hoch, auf die 2–3 Zeilen um das aktive Feld vergrößert (Text auf dem Bild mindestens 17 pt); Tippen öffnet den ganzen Beleg. Kein Band in dieser Größe, nur gleicher Marker.
- Abnahme: Beleg und erstes Feld stehen zusammen über „Speichern“, nichts abgeschnitten.

**Boerse-D4 – Leere Felder als Eingabefelder erkennbar machen** (4d-von-hand)
- Stört: Sieben graue Zeilen mit „–“ sehen aus wie ein fertiges Ergebnis ohne Werte. Pflicht und Kür sind nur unten im Kleingedruckten getrennt; „Speichern und weiter“, „Verwerfen“ und „Speichern“ konkurrieren.
- Lösung: Reihenfolge Buchung, ISIN, Stück, Datum, Kurs, Gebühren, Wertpapier. Statt „–“ rechts „eintragen“ (#00596B, 17 pt) bei ISIN und Stück, „optional“ (#5F6F75) bei den übrigen. Marker auf dem Feld, das gerade dran ist. Kurswert aus den Feldern nehmen und als Rechenzeile unter dem Kasten zeigen, sobald Stück und Kurs da sind. „Speichern und weiter“ erst zeigen, wenn gespeichert werden kann; „Verwerfen“ erst, wenn etwas eingetragen ist.
- Abnahme: Im leeren Zustand kein „–“, genau zwei Zeilen mit „eintragen“, nur eine Aktion unten.

**Boerse-D5 – Anteilsbalken lesbar machen** (3-depot, 3-depot-dunkel, 10-depot-groesste-schrift)
- Stört: Fünf Abstufungen derselben Farbe ohne Zuordnung zu den Zeilen; die letzten zwei Stücke sind fast gleich hell und auf Weiß kaum zu sehen. So ist der Balken Schmuck.
- Lösung: Links vor jedem Namen ein senkrechter Strich 4 × 18 pt, Radius 2, in der Farbe des Balkenstücks, 10 pt Abstand zum Text. Hell: #00596B, #2F7D8C, #5B9DAA, #7FB3BE, #9CC4CD; dunkel gespiegelt, dunkelstes Stück mindestens #3A7480. Keine Prozentzahlen ergänzen.
- Abnahme: Jedes Balkenstück ist einer Zeile zuzuordnen; das hellste hebt sich in beiden Fassungen klar vom Grund ab.

**Kleinigkeit, keine Aufgabe:** 9-fr-position mischt „Quantité : + 5“ mit „= 85 titres“; besser „+ 5 titres“. **Prüfen:** 8-bezahlseite nennt den 30.12.2026 als erste Abbuchung, 4c zeigt als heutigen Tag den 24.12.; stammen beide vom selben Tag, wäre nach 7 Tagen der 31.12. richtig.


# Boerse (Belego): Funktionsprüfung Runde 9
24.12. · `d6c20b4a1` gegen `b9c00453b` · Pfade ab `Apps/Boerse/`, V = `Sources/Views/`. Quelltext, Tests, Protokoll und Fotos gelesen, Leser für 10 eigene Mustertexte in Python nachgebaut (`leser10.py` daneben); nichts bedient.

**Urteil: NICHT BESTANDEN, wegen eines Punkts.** C1 bis C9 sind behoben, der Marker zeigt in allen Mustern die Zeile, aus der gelesen wurde, oder nichts. Offen ist ein mittlerer Punkt: Der Leser kennt „Ausführungstag“ nicht und nimmt dann ohne Rückfrage die Valuta (D1). Nichts Schweres.

## C1 bis C9
| ID | Stand | Beleg |
|---|---|---|
| C1 | behoben | `Sources/DokumentLeser.swift:48,342`, V`ErfassenView.swift:817`. Briefdatum über Schlusstag: 18. gelesen und markiert. Gleicher Betrag mehrfach: Kurs-, Kurswert- und beide Gebührenzeilen richtig. Summe Gebühren und KapESt + Soli: genau diese Zeilen, nie die Berechnungsgrundlage. Wert in der nächsten Zeile: diese markiert. PDF: Marker nur, wenn Text und Bild denselben Wert ergeben. Fotos 4b-datum, 4b-summe stimmen |
| C2 | behoben | `docs/belego/privacy.html:22,27` (DE, EN), Löschfrage in 8 Sprachen |
| C3 | behoben | V`ErfassenView.swift:657-675,907`, `Sources/Eingabe.swift:36,46` |
| C4 | behoben | V`PositionView.swift:284`, Kennung aus `Sources/Models.swift:207` |
| C5 | behoben | V`PruefBlatt.swift:216-223,329`, V`ProfilView.swift:236`. Neue Stelle: D4 |
| C6 | behoben | Sicherung, Merker, Erinnerung genannt; Bewertungs-Merker gelöscht (`Sources/Rechner.swift:88`). Rest: Der Kern hält den alten Zähler bis zum Neustart im Speicher, unerheblich |
| C7 | behoben | `Resources/PrivacyInfo.xcprivacy:21-28`, Test liest die Datei aus der App |
| C8 | behoben | `Sources/Rechner.swift:92`, V`ProfilView.swift:252` |
| C9 | behoben | V`ErfassenView.swift:578,693,884` |

## Offene Punkte
| ID | Schwere | Befund und Beleg | Lösung |
|---|---|---|---|
| D1 | **mittel** (älter, jetzt erst gefunden) | **Falscher Tag ohne Rückfrage.** `Sources/DokumentLeser.swift:600` kennt nur Schlusstag, Handelstag, Zahltag, Valuta, Ex-Tag. Steht auf dem Beleg „Ausführungstag / -zeit 18.11.2026“ und „Valuta 20.11.2026“, speichert die App den 20. und nennt ihn eindeutig; es kommt keine Rückfrage, obwohl es sie seit dieser Runde gibt. Verkauf am 30.12.2026 mit Valuta 04.01.2027: Er zählt in Steuerübersicht und „Ergebnis im Jahr“ für 2027 statt 2026 (`Sources/Rechner.swift:269,289`). Der Marker liegt ehrlich auf „Valuta“, das Feld heißt aber nur „Datum“. Dass Banken so schreiben (nach meiner Kenntnis die ING), konnte ich hier nicht mit einer Quelle belegen; der Ablauf im Code ist sicher | „ausführungstag“, „ausführungsdatum“, „ausführung“ und „handelsdatum“ gleich nach „handelstag“ aufnehmen, auch in `belegZeilen` (`:743`) und `beschrifteteZeile` (V`ErfassenView.swift:864`). Gilt bei Kauf oder Verkauf nur die Valuta und nennt der Beleg noch einen anderen Tag: `eindeutig = false`. Tests: beide Fälle, dazu Jahreswechsel |
| D2 | klein (älter) | **Gebühren still falsch.** Steht die Zahl erst in der Zeile unter „Provision“, liest `betraege` (`Sources/DokumentLeser.swift:729`) nichts; das Feld zeigt „optional“, gespeichert wird 0. Steht dieselbe Gebühr auf zwei Seiten, zählt sie doppelt (9,80 statt 4,90). Der ausmachende Betrag steht daneben und würde beides verraten, geprüft wird er nur bei Fremdwährung (`:300`) | Nächste Zeile lesen wie in `betrag(nach:)`. `probe` für jeden Beleg nutzen; geht sie nicht auf, Gebühren und Steuern als „prüfen“ zeigen. Zwei Tests |
| D3 | klein (neu durch „nächste Zeile“) | **Spaltenkopf „Valuta   Schlusstag“** und darunter „20.11.2026   18.11.2026“: gelesen wird der 20. und gilt als eindeutig (`:601`). Vorher kam derselbe Tag heraus, richtig markiert ist die Zeile | Stehen in der Folgezeile mehrere Tage, nachfragen |
| D4 | klein | **Rückfrage „Welche Zahl ist gemeint?“ unter „Angaben“:** Die 44 Punkte liegen außen am Knopf und vergrößern die Tippfläche nicht (V`PositionView.swift:490`) | Wie `kurzTaste`: Höhe und `contentShape` in die Beschriftung |
| D5 | klein (älter) | **Buchung korrigieren:** Ändert man nur die Stückzahl, bleibt der alte Kurswert ohne jeden Hinweis stehen; `rechenprobe` gibt dort nichts zurück (V`ErfassenView.swift:748`). Dasselbe gilt, wenn von Hand ein unpassender Kurswert eingetragen wird | Auch dort „Stück × Kurs = …, eingetragen sind …“ zeigen, ohne zu sperren |

## Durchgesehen, in Ordnung
- **Rückfrage zur Zahl:** nur bei Stück und Kurs, nur wenn eine in der App gewählte Sprache und die Region des iPhones verschieden schreiben, und nur bei genau drei Stellen nach dem Zeichen („1.234“). Ein Tipp löst sie, danach ist die Zahl eindeutig. Beträge, Gebühren und Steuern fragen zu Recht nicht: dort heißt es immer tausend. „0.587“, „1.23“, „1.234,50“ gehen ohne Frage durch.
- **Datum:** leer statt heute, von Hand und beim Lesen Pflicht; „Speichern und weiter“ behält den Tag; gespeicherte Buchungen haben immer einen.
- **„übernehmen“:** nur mit sicherem Kurswert und Stück und wenn es auf den Cent aufgeht.
- **Rechnen, Bestand, Daten:** Teilverkauf, Fremdwährung, zwei gleiche Käufe, Löschen unverändert oder richtig; gespeicherte Felder gleich, alte Buchungen behalten jede Angabe. Keine Funktion verloren, kein toter Knopf.
- **Gratisgrenze:** gezählt wird erst mit Art und Stück oder Betrag (V`ErfassenView.swift:295`).
- **Beratung, Bezahlseite, Laden:** keine Empfehlung oder Zusage, Stand und Quelle stehen dabei. 19,99 € / 2,99 €, Test nur beim Jahresabo, Tag der ersten Abbuchung, Erinnerung an Tag 5 nur bei erlaubten Mitteilungen, Kündigung ehrlich. `STORE.md` verspricht nichts Fehlendes.
- **Netz:** Bestätigt: Foto und Kennung verlassen das iPhone nicht. Die Kennung entsteht nur in `AnalysisClient.swift:136`, und die App ruft ihn nie auf. „Keine Daten erfasst“ stimmt.
- **Bedienung:** 8 Sprachen vollständig (`check_strings.py`), „Bewegung reduzieren“ beachtet; Fotos kleines iPhone und größte Schrift lesbar, nichts abgeschnitten.

## Tests und Lauf
- 106 Namen vorher, 127 jetzt, keiner weg, 21 neu, echte Regeln. Die vier geänderten sind berechtigt angepasst: zwei strenger (Datum Pflicht, bestätigt reicht nicht), eine neue Reihenfolge, einmal nur das jetzt freiwillige Datum ausgepackt. Lücke: kein Beleg mit „Ausführungstag“, darum fiel D1 nicht auf.
- **Lauf 51587940027 selbst gelesen:** grün, 127 Tests, 0 Fehler. Prüfstand `44e19acbd`: App-Ordner (`478eec334`) und `Packages` (`c7631cc2e`) gleich `d6c20b4a1`. Kern-Tests liefen nicht. Das Protokoll zeigt nur einen Teil der Testnamen.

**Nur am iPhone prüfbar:** echte Belege und PDFs, Kamera, Tippen mit Region Schweiz samt Rückfrage, Band in Bewegung, VoiceOver, Kauf, Mitteilung, Neustart nach „Alle Daten löschen“.
**Braucht den Inhaber:** anonymisierte echte Abrechnungen mehrerer Banken (klärt D1 bis D3), Name, Anschrift und E-Mail auf den Webseiten, Rechtsprüfung, Test nur beim Jahresabo in App Store Connect.

## Design Runde 8
| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

**Eindruck:** Weißer Grund, feine Linien, eine Farbe. Das Textmarker-Band vom Beleg zur Zahl gibt es in keiner anderen App des Hauses und es erklärt wirklich etwas. Abzüge: Die Spur vom Betrag zum Beleg endet einmal auf der falschen Zeile, zwei Zahlen stehen ohne Erklärung da, und die Begrüßung verliert bei größter Schrift ihre Aussage.

**Muss bleiben:** Band in 4b-pruefen (auch zwei Zeilen zu einer Summe, 4b-pruefen-summe) und 3e-position; Depot als Blatt mit Papierstapel (3-depot, hell und dunkel); dünne große Zahl mit Markerstrich; Rechenweg im Klartext („5 × 126,10 € = 630,50 €“, 3c-depotwert); 100 Punkte für 100 € (3d-auswertung); Linien statt Karten in 5-ausschuettungen und 7-ich; ehrliche Abbuchungszeile (8-bezahlseite); heller Beleg im Dunkelmodus (4b-pruefen-dunkel).

## Aufgaben nach Wirkung (Maße in pt, gemessen am Bild ungefähr)

**Boerse-D1 · 3b-belegzeile, 3b-belegzeile-dunkel · Marker auf der falschen Zeile**
Stört: Die Liste zeigt 632,00 €, der geöffnete Beleg markiert aber „Kurswert 630,50“. Der gesuchte Betrag steht grau und unmarkiert ganz unten; die Rechnung darunter endet ebenfalls bei 630,50 €.
Lösung: Beim Öffnen aus Belegliste oder Position „Ausmachender Betrag“ markieren (hell #DDEFF4, dunkel wie jetzt; Text halbfett wie bisher beim Kurswert). „Kurswert“ wird normale Zeile. Darunter zwei Rechenzeilen in jetziger Größe, 6 Abstand: „5 × 126,10 € = 630,50 €“ und „630,50 € + 1,50 € = 632,00 €“. Beim Verkauf Gebühren und Steuern mit richtigem Vorzeichen; ohne Abzüge nur die erste Zeile.
Abnahme: Der Betrag der angetippten Zeile ist im Blatt genau einmal markiert und das Ergebnis der letzten Rechenzeile.

**Boerse-D2 · 1-begruessung, 9-en-begruessung, 11-begruessung · MARKENZEICHEN ab der ersten Sekunde**
Stört: Das Beste der App, das Band, erscheint erst nach dem Fragebogen (2-startplan). Die Begrüßung zeigt nur eine markierte Tabellenzeile; dass die Frage darunter dazu gehört, muss man selbst verbinden.
Lösung: Vorhandenes Band-Bauteil aus 2-startplan verwenden. Belegkarte rechts um 32 schmaler; Band #CFE8F1, 14 breit, Außenradius 20, von „Ordergebühr 1,50 €“ rechts hinaus, abwärts und als Markerstrich unter die Zeile „Wofür sind die 1,50 €?“ zurück. Abstand Karte zu Frage von etwa 24 auf 40. Einmal in 0,6 s von oben nach unten zeichnen, bei „Bewegung reduzieren“ sofort fertig. Kein neuer Text, kein weiteres Element.
Abnahme: Auf dem Standbild verbindet ein durchgehendes Band die Gebühr mit der Frage, ohne Text zu überdecken; auf dem kleinen Gerät bleibt der Knopf ohne Scrollen sichtbar.

**Boerse-D3 · 10-begruessung-groesste-schrift · Aussage verschwindet**
Stört: Sichtbar sind nur Kauf, Stück, Kurs und Kurswert. Die markierte Gebühr und die Erklärung, also das ganze Versprechen, liegen unter der Fußleiste.
Lösung: Ab den Bedienungshilfen-Schriftgrößen nur „Kurswert“ und „Ordergebühr“ (markiert) in der Karte zeigen, Zeilenabstand 12; Frage direkt darunter. Ohne Band, nur Marker. Antworttext darf gescrollt werden; Fußleiste unverändert.
Abnahme: „Ordergebühr 1,50 €“ markiert und „Wofür sind die 1,50 €?“ stehen ohne Scrollen vollständig über der Fußleiste.

**Boerse-D4 · 4c-pruefen-unsicher, 10-pruefen-groesste-schrift · Vorschlag ohne Herkunft**
Stört: Unter „Auf dem Beleg nicht erkannt“ steht „126,10 € übernehmen“. Woher die Zahl kommt, sagt niemand; das widerspricht dem Versprechen „Sie bestätigen jede Zahl“.
Lösung: Links in dieselbe Zeile „630,50 € ÷ 5“, 15 regulär, #4A5A60 (dunkel: vorhandenes Sekundärgrau), rechts „126,10 € übernehmen“ wie jetzt. Bei größter Schrift Rechnung als eigene Zeile direkt über dem Knopf.
Abnahme: Rechnung und Vorschlag stehen nebeneinander (groß: untereinander), nichts umbricht in 4c.

**Boerse-D5 · 3e-position, 3e-position-dunkel, 9-fr-position, 11-position · 9.180 € ohne Bedeutung**
Stört: Oben 10.914,00 € für 85 Stück, unten im gleichen Band „= 85 Stück 9.180,00 €“. Dass der zweite Betrag der bezahlte ist, steht nirgends; 3e-position-teilverkauf beantwortet genau das mit „Was habe ich bezahlt?“.
Lösung: Kleine Zeile unter dem Band von „mit 11,30 € Gebühren“ auf „bezahlt, mit 11,30 € Gebühren“ ändern und rechtsbündig unter 9.180,00 € setzen (Größe und Grau wie jetzt), alle Sprachen. Teilverkauf unverändert.
Abnahme: „bezahlt“ steht direkt unter 9.180,00 €, einzeilig auch auf Französisch und auf dem kleinen Gerät.

**Keine sechste Aufgabe.** Freier Raum in 1-fragebogen-land, 2c-leer und 3a-ein-beleg stört nicht; Fragebogen, Erträge, Wissen, Ich und Bezahlseite nicht umbauen.


# Boerse (Belego): Funktionsprüfung Runde 10
24.12. · `5fafe6ea1` gegen `d6c20b4a1` · Pfade ab `Apps/Boerse/`, V = `Sources/Views/`. Quelltext, Tests, Protokoll und Fotos gelesen. Leser samt Probe in Python nachgebaut (`arbeit/leser11.py`) und über 19 eigene Mustertexte sowie 73 anonymisierte Bankbelege laufen lassen, die das Programm „Portfolio Performance“ öffentlich als Testdateien führt (Ordner `arbeit/pp`). Nichts bedient. Die Texte dort stammen aus PDFs; Fotos können in der Zeilenfolge abweichen.

**Urteil: NICHT BESTANDEN, wegen zweier mittlerer Punkte.** D1 bis D5 sind behoben, D1 auch an echten ING-Belegen. Neu ist eine falsche Warnung bei jedem Beleg von Trade Republic mit Gebühr; folgt man ihr, wird die Gebühr als 0 gespeichert (E1). Älter, erst an echten Belegen sichtbar: Bei der DKB wird der Name des Kunden mitgespeichert, obwohl die Datenschutzseite das ausschließt (E2). Nichts Schweres.

## D1 bis D5
| ID | Stand | Beleg |
|---|---|---|
| D1 | behoben, Rest E3 | `Sources/DokumentLeser.swift:676-701`. „Ausführungstag / -zeit“ steht so auf 8 von 9 geprüften ING-Käufen und -Verkäufen und wird richtig gelesen. Beim neunten steht nur die Valuta: Frage. Verkauf 30.12., Valuta 4.1.: zählt 2026. Zwei Ausführungstage, „Handelstag/Valuta“ mit zwei Tagen, „Geschäftstag“, „Orderdatum“: Frage |
| D2 | behoben, Nebenwirkung E1 | `:347,488-508,841`. Nächste Zeile gelesen, Doppeltes einmal gezählt. DKB „Übertragungs-/Liefergebühr“, die früher still fehlte, führt jetzt zur Frage |
| D3 | behoben | `:705-715`, beide Reihenfolgen der Spaltenköpfe fragen |
| D4 | behoben | V`PositionView.swift:506`, Tippfläche 44 Punkte in der Beschriftung |
| D5 | behoben | V`ErfassenView.swift:806-814`, Hinweis ohne Sperre |

## Offene Punkte
| ID | Schwere | Befund und Beleg | Lösung |
|---|---|---|---|
| E1 | **mittel** (neu durch D2) | **Falsche Warnung bei Trade Republic.** Der Beleg nennt „GESAMT“ zweimal: zuerst den Kurswert („GESAMT 484,80 EUR“), dann „Fremdkostenzuschlag -1,00 EUR“, dann „GESAMT -485,80 EUR“. `betrag(nach:)` nimmt die erste Zeile (`Sources/DokumentLeser.swift:464,816-825`), die neue Probe geht deshalb nicht auf. Betroffen sind alle 16 geprüften Käufe und Verkäufe mit Gebühr. Ablauf: Unter dem Blatt steht „Mit Gebühren und Steuern ergibt das 485,80 €, der Beleg nennt 484,80 €. Bitte prüfen.“ (V`PruefBlatt.swift:409`), das ist falsch; die richtig gelesene Gebühr ist als unsicher markiert. Löscht man sie, geht die Probe auf, jede Warnung verschwindet, und es wird 0 € Gebühr gespeichert (V`ErfassenView.swift:624-628`). Beim Verkauf ohne Steuer (2 der 16) sperrt zusätzlich „Zum Speichern fehlt: Steuern“, bis man 0 eintippt. Umgekehrt verdeckt die falsche Zeile eine nicht lesbare Gebühr: Die Probe geht auf, gespeichert wird 0 ohne Frage. Der einzige Neobroker-Test hat keine Gebühr (`Tests/BoerseTests.swift:87`), darum fiel es nicht auf | Alle Zeilen mit einer dieser Beschriftungen sammeln und die letzte nehmen; geht eine andere nur ohne Gebühr oder Steuer auf, zählt sie nicht als Beweis. Trifft eine Zeile nach Gebühren und Steuern den Betrag auf den Cent, gilt sie. Zeilen im Steuerteil („Berücksichtigte Ordergebühren“, Scalable Capital, Verkauf) nicht als Gebühr zählen: Dort sind es sonst 2,97 statt 0,99, ebenfalls mit Sperre bei „Steuern“. Tests: Trade-Republic-Kauf, Verkauf mit und ohne Steuer, Gebühr ohne Zahl |
| E2 | **mittel** (älter, jetzt erst gefunden) | **Der Name wird gespeichert.** DKB und S Broker drucken „Schlusstag/-Zeit 07.11.2019 11:11:56 Auftraggeber Max Mustermann“ in eine Zeile. Sie beginnt mit einem erlaubten Wort, „Auftraggeber“ steht nicht unter den verbotenen (`Sources/DokumentLeser.swift:877-896`). Die ganze Zeile wird zur Buchung gespeichert und beim Antippen angezeigt: 8 Belege der Stichprobe (7 DKB, 1 S Broker). `docs/belego/privacy.html:10` sagt: „nicht Name, Adresse oder IBAN“. Es bleibt auf dem iPhone und in dessen Sicherung, aber die Aussage ist falsch | Von Tageszeilen nur Beschriftung, Tag und Uhrzeit behalten. „auftraggeber“, „depotbezeichnung“, „adresszeile“ und „verrechnungskonto“ dazu ausschließen. Schon gespeicherte Zeilen beim Start einmal ebenso kürzen. Test mit der DKB-Zeile |
| E3 | klein (Rest von D1) | **Briefdatum statt unlesbarem Handelstag.** „Datum: 04.01.2027“ und „Schlusstag 3O.12.2026“ (O statt 0), „30.12.26“ oder „30. Dezember 2026“: Es bleibt ein einziger lesbarer Tag, die App nimmt ihn ohne Frage, das Steuerjahr kippt (`:693-698`). Braucht einen Lesefehler oder eine seltene Schreibweise | Steht ein Wort für den Handelstag da, aber kein lesbarer Tag dahinter: als Nebentag werten, also fragen. Test |
| E4 | klein (neu) | **Leere Gebühr oder Steuer lässt sich nicht bestätigen.** Unter dem offenen, leeren Feld fehlt der Knopf „Stimmt so“ (V`PruefBlatt.swift:140`); dass „0“ gilt, steht nirgends. Trifft zum Beispiel „Provisionsfreier Handel“ ohne ausmachenden Betrag. Bei Stückzinsen bietet die App deren Betrag als Gebühr an (V`ErfassenView.swift:740-745`) | Bei Gebühren und Steuern einen Knopf „Keine“ zeigen, der 0 einträgt. Nennt der Beleg „Stückzinsen“, keinen Vorschlag für die Gebühr. „provisionsfrei“ nicht als Gebühr zählen |

Kein Mangel, aber lohnend: Trade Republic und Consorsbank schreiben „Kauf am 15.02.2022“. Die App kennt das nicht und fragt jedes Mal nach dem Tag (wie vorher).

## Durchgesehen, in Ordnung
- **Rechnen:** Teilverkauf, Freibetrag, Jahreswechsel unverändert. „Netto erhalten“ zieht jetzt auch eine Gebühr auf die Ausschüttung ab, in Liste, Monat, Jahr und Position gleich. Cent-Angleich bei Fremdwährung nur, wenn die Probe eng aufgeht; das Feld bleibt zu bestätigen.
- **Belegblatt:** markiert den Betrag aus der Liste, Rechenzeilen stehen nur da, wenn sie auf den Cent aufgehen. Fotos Verkauf, Gutschrift, Position, Auswertung stimmen rechnerisch.
- **Gespeicherte Daten, Löschen:** keine Felder geändert, alte Buchungen bleiben lesbar, Löschen und Dublettenprüfung unberührt.
- **Bezahlseite, Gratisgrenze:** unverändert; 19,99 € / 2,99 €, Tag der ersten Abbuchung stimmt. „Noch 3 Belege gratis“ in allen Sprachen aus richtiger Mehrzahl gebaut.
- **Netz:** kein Netzaufruf in `Sources/`, nur die zwei Adressen für Datenschutz und Hilfe. „Keine Daten erfasst“ stimmt weiter; E2 betrifft nur das Speichern auf dem Gerät.
- **Texte:** neun neue Schlüssel in 8 Sprachen vorhanden, `check_strings.py` ohne Fehler. Keine toten Knöpfe gefunden. Kern, Webseiten und `STORE.md` unverändert.

## Tests und Lauf
- 127 Namen vorher, 138 jetzt, keiner weg, 11 neu. Eine alte Erwartung geändert, berechtigt („Handelstag“ statt „Datum“). Nichts abgeschwächt. Lücke: kein Beleg mit zwei „GESAMT“ und keiner mit „Auftraggeber“.
- **Lauf 51650795670 selbst gelesen:** grün, 138 Tests, 0 Fehler. Prüfstand `12dabc48d`: `Apps/Boerse` (`6443ae967`) und `Packages` (`c7631cc2e`) gleich `5fafe6ea1` und `44cdb30d1`; Abweichung nur in zwei Ablaufdateien und `scripts/aktive_apps.txt`. Kern-Tests liefen nicht. Das Protokoll zeigt 51 der 138 Testnamen einzeln.

**Nur am iPhone prüfbar:** Kamera und Fotos echter Belege, eingebetteter PDF-Text auf dem Gerät (Zeilenfolge), Band in Bewegung, VoiceOver, Kauf, Mitteilung.
**Braucht den Inhaber:** Name, Anschrift und E-Mail auf den Webseiten, Rechtsprüfung, Test nur beim Jahresabo in App Store Connect. Echte Abrechnungen sind für E1 bis E3 nicht mehr nötig: Die öffentlichen Musterbelege reichen zum Nachstellen; vor dem Übernehmen in die Tests eigene Texte im gleichen Aufbau schreiben.

## Design Runde 9
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- leicht 9: weißer Grund, eine Akzentfarbe, dünne große Zahl, viel Luft (3-depot, 5-ausschuettungen).
- menschlich 9: Textmarker, Belegstapel und ausgeschriebene Rechnung kommen aus dem Thema; keine Symbolkästchen.
- eigenständig 9: Das Markerband vom Beleg zur Zahl (2-startplan, 4b-pruefen, 3e-position) hat keine andere App des Hauses.
- Klarheit 8: In 3-depot ist den fünf Positionen nicht anzusehen, dass man sie öffnen kann; die Zeilen darunter haben Pfeile. Der Aufnahme-Knopf in der Leiste hat als einziger keinen Namen.
- Handwerk 8: Erklärung zur Sperre steht unter der falschen Zeile (7-ich); Belegausschnitt ohne Aussage und viel Kleintext auf 8-bezahlseite; Band drängt an die Pfeile (3e-position).

## Aufgaben nach Wirkung
**Boerse-D1 · Markenzeichen: Der neue Beleg fließt ins Depot** (3-depot, 3a-ein-beleg)
Stört: Nach dem Speichern steht das Depot still da; das starke Band aus dem Einstieg fehlt auf dem wichtigsten Bildschirm.
Lösung: Nur beim ersten Anzeigen nach dem Speichern die betroffene Position mit Marker #D0E8F2 (24 pt hoch) hinterlegen und das Band am rechten Kartenrand (14 pt breit, Außenradius 16 pt) zur Unterstreichung der Gesamtsumme führen. Karte dafür rechts 32 pt schmaler, wie in 2-startplan. Band in 0,6 s zeichnen, Summe zählt gleichzeitig hoch, nach 3 s blendet es aus und die Karte wird voll breit. Bei „Bewegung reduzieren“ ohne Bewegung zeigen. Kein weiterer Text.
Abnahme: Neues Bild „3-depot-nach-speichern“ zeigt ein durchgehendes Band von der Zeile zur Summe, keine Zahl verdeckt; 3-depot bleibt im Ruhezustand unverändert.

**Boerse-D2 · Positionen sichtbar antippbar** (3-depot, 3-depot-schweiz, 3a-ein-beleg)
Stört: Pfeile nur an den unteren Zeilen; die Positionen wirken wie reine Anzeige.
Lösung: Rechts in jeder Positionszeile ein Pfeil, 12 pt, #5B6B70, 8 pt Abstand zum Betrag; Beträge enden bündig davor. Ganze Zeile mindestens 44 pt hoch antippbar. Reicht die Breite nicht (CHF), Namen auf zwei Zeilen umbrechen, nie abschneiden.
Abnahme: Fünf Pfeile exakt untereinander; Name und Betrag vollständig, auch in CHF.

**Boerse-D3 · Bezahlseite entrümpeln** (8-bezahlseite)
Stört: Oben ein angeschnittener Zettel nur mit „Kurswert 630,50 €“, der nichts über Plus sagt; darunter vier Kleintexte und eine Tabelle dicht an dicht.
Lösung: Zettel samt Stapel streichen. „Belego Plus“ 28 pt, 16 pt unter dem Schließen-Kreuz. Tabelle direkt unter den Untertitel, danach Jährlich/Monatlich mit 12 pt Abstand, dann der Erinnerungssatz. „Von Hand eingeben … immer frei“ als letzte Tabellenzeile „Von Hand eingeben, Wissen“ mit Haken in beiden Spalten; Grenze „10“ steht schon bei Positionen. Kleinster Text 13 pt, #4A5A5F. Preis und Datum der ersten Abbuchung bleiben am Knopf.
Abnahme: Kein Zettel, höchstens drei Kleintexte (Monatspreis, Erinnerung, Abbuchung), beide Preise ohne Scrollen sichtbar.

**Boerse-D4 · Aufnahme-Knopf benennen** (alle Bilder mit Menüleiste, z. B. 3-depot)
Stört: Vier Einträge haben Namen, der wichtigste nur ein ungewohntes Zeichen.
Lösung: Petrolfläche auf 48 × 32 pt (Radius 10 pt, #00566B), Zeichen 20 pt weiß, darunter „Erfassen“ 11 pt #00566B auf derselben Grundlinie wie die anderen Namen. Antippfläche mindestens 48 × 48 pt.
Abnahme: Fünf Namen auf einer Linie, der mittlere farblich hervorgehoben.

**Boerse-D5 · Hinweis zur richtigen Zeile** (7-ich)
Stört: „Beim Öffnen fragt die App nach Face ID …“ steht unter „Depot als CSV teilen“, gehört aber zu „Beim Öffnen sperren“ zwei Zeilen höher.
Lösung: Als Unterzeile unter „Beim Öffnen sperren“: „Mit Face ID, Touch ID oder Gerätecode“, 13 pt #4A5A5F, 2 pt Abstand, Schalter mittig. Absatz am Ende streichen.
Abnahme: Unterzeile in der Schalterzeile; unter der CSV-Zeile folgt nach 32 pt direkt „Abo“.

**Boerse-D6 · Band frei von den Pfeilen führen** (3e-position, 3e-position-teilverkauf)
Stört: Das Band läuft nur wenige Punkte neben den Zeilenpfeilen und dicht am Bildschirmrand; rechts wirkt es gedrängt.
Lösung: Liste „So ist Ihr Bestand entstanden“ rechts 28 pt schmaler (Linien, Beträge, Pfeile). Band 14 pt breit, Außenkante auf dem 20-pt-Seitenrand, mindestens 12 pt Luft zu den Pfeilen. „85 Stück“ endet vor der Rundung.
Abnahme: Weißer Streifen von mindestens 12 pt zwischen Pfeilen und Band; Band endet bündig mit den Linien der Abschnitte darunter.


# Boerse (Belego) – Funktionsprüfung Runde 10, 26.12.
Stand `d4ffd6ff8` gegen `155106432` (Leser, E1–E4) und `5fafe6ea1` (letzte Prüfung). Pfade ab `Apps/Boerse/Sources/`, V = `Views/`. Quelltext, Tests, Protokolle, Fotos gelesen, nichts bedient.
**Neue Gegenprobe:** 316 Musterbelege, die der Bauer nicht hatte (Testdateien von „Portfolio Performance“, 33 Banken, EUR und CHF), gegen die Sollwerte aus deren Testcode. Gerechnet mit dem Python-Nachbau des Bauers, den ich vorher gegen `DokumentLeser.swift` gelesen habe. Es sind PDF-Texte; auf Fotos kann die Zeilenfolge abweichen.

**Urteil: NICHT BESTANDEN.** 1 schwer (F1), 1 mittel (F2), 4 klein. E1 bis E4 sind behoben, die neue Oberfläche hat keine Funktion verloren. F1 und F2 sind älter, die 73 Belege des Bauers („0 falsch ohne Rückfrage“) zeigten sie nicht.

## Offene Punkte
**F1, schwer: Erkennt die App die Endsumme nicht, speichert sie falsche Gebühren und Steuern ohne Frage.**
- Ursache: „zugunsten Konto-Nr. …“, „zulasten Konto-Nr. …“ (Consorsbank, ein Wort) und „Netto zugunsten IBAN“, „Zu Gunsten/Lasten IBAN“ (Consorsbank, Hello bank, Raiffeisen) fehlen in `summenMuster` (`DokumentLeser.swift:643-645`). Ohne Summe ist `abgleich` leer (`:354`), dann gibt es weder Frage noch Warnung (`:589-593`).
- Consorsbank Verkauf 2021 (`Verkauf09`): vier Steuerzeilen, zusammen 110,08 €. Gelesen wird nur die erste je Steuerart (`:482-484`): **55,04 €**, „Speichern“ ist frei.
- Consorsbank Verkauf 2023 (`Verkauf13`): „Handelsplatzkosten 1,95“ ist unbekannt (`:1020-1025`): **12,98 € statt 14,93 € Gebühr**, keine Frage.
- Consorsbank Dividende in Dollar (`Dividende09`): Kurs verkehrt herum gerechnet, **Quellensteuer 2,69 € statt 1,88 €**, je Stück 0,72 € statt 0,50 €. Gefragt wird nur nach dem Bruttobetrag, vorgeschlagen sind 17,94 € statt 12,54 €. Ebenso `Dividende11`.
- Raiffeisen `Dividende09`: 0,79 € Steuer, die KESt von 9,29 € fehlt; gefragt wird nur nach dem Betrag. `Kauf11`: 2,09 € „Transaktionsservice“ fehlen, gefragt wird nur nach der Art.
- Auch bei Trade Republic: Ist die zweite Summe nicht mit auf dem Foto, gilt die Gebühr ungeprüft (Rest von E1).
- Ausmaß: 10 von 28 Belegen der Consorsbank und alle 10 der Hello bank haben für die App keine Summe. Mindestens 8 Belege wurden still falsch gelesen.
- **Lösung:** (1) `summenMuster` um `^(?:netto )?zu ?(?:gunsten|lasten) (?:konto|iban)` ergänzen. (2) Bei Kauf, Verkauf und Ausschüttung ohne erkannte Summe immer Gebühren fragen, bei Verkauf und Ausschüttung auch Steuern und Quellensteuer. (3) „handelsplatzkosten“ und „transaktionsservice“ als Gebühr aufnehmen. (4) Mehrere Zeilen derselben Steuer zusammenzählen, wenn die Summe nur so aufgeht. Mit (1), (2) und „handelsplatzkosten“ im Nachbau gegengeprüft: Alle genannten Fälle werden gefragt oder stimmen. Tests: die drei Consorsbank-Formen, eine „Zu Gunsten IBAN“, ein Beleg ohne Summe.

**F2, mittel (älter): Zwei Belege in einem Durchgang, der zweite geht ohne Hinweis verloren.** Alle Seiten einer Kamera-Aufnahme oder eines PDF gelten als ein Beleg (V`ErfassenView.swift:70-73`, `DokumentLeser.swift:149-189`). Ablauf: zwei Käufe nacheinander scannen, „Fertig“. Der erste wird fehlerfrei gelesen, die App fragt nichts und meldet „Gespeichert“; der zweite fehlt im Depot. Ein Hinweis kommt erst ab drei Kennungen und nennt es dann fälschlich „Depotauszug“ (`:693-698`). Lösung: Nennt der Text zwei gültige Kennungen mit je eigenem Kurswert oder zwei Abrechnungsköpfe, je Beleg teilen; mindestens sagen „Hier sind mehrere Belege, bitte einzeln aufnehmen“ und keine Gratis-Auslesung zählen.

**F3, klein: Beleg-Ausschnitt fliegt beim Öffnen winzig ein. Echter Fehler, keine reine Foto-Eigenheit.**
- V`BelegAusschnitt.swift:215` bewegt bei jeder Änderung von `lage`. Darin steckt auch die Fenstergröße. Beim Öffnen misst iOS zuerst fast 0, dann die echte Breite; dieser Sprung wird 0,3 s lang mitbewegt. Das Foto passt dazu: 41 statt 372 Punkte breit, also rund 11 % des Wegs.
- Der langsame Test-Mac hat ihn nur festgehalten. Dieselbe Ansicht ist auf den übrigen angesehenen Fotos richtig, danach steht der Ausschnitt also. Dass er hängen bleibt, ist nicht belegt; am iPhone einmal ansehen.
- **Lösung, eine Zeile:** `.animation(ruhig ? nil : .easeInOut(duration: 0.3), value: feld)` statt `value: lage`. Dann bewegt nur der Wechsel des Felds; die Breite für das Band bewegt schon V`PruefBlatt.swift:133`. Ebenso V`PruefBlatt.swift:690` (`value: feld` statt `r`), das erklärt vermutlich das fehlende Band in Durchgang 3. Die Sperre „erste 0,6 s ohne Bewegung“ des Bauers hilft auf langsamen Geräten nicht sicher.

**F4, klein (neu): Falscher Satz unter den Kennzahlen.** „Bisher ging nichts ab, darum ist es derselbe Betrag wie netto“ prüft nur die letzten 12 Monate (V`AusschuettungenView.swift:187,203-206`), oben steht aber das gewählte Kalenderjahr. Im Juni mit Gutschriften aus dem Vorherbst oder im Vorjahr sind die Beträge verschieden, und früher kann etwas abgegangen sein. Lösung: „In den letzten 12 Monaten wurde nichts abgezogen.“

**F5, klein: Unmöglicher Tag und Storno.** „31.02.2026“ (Lesefehler) wird still zum 3. März (`DokumentLeser.swift:880-886`); Tage in der Zukunft werden nicht gefragt. „Storno der Wertpapierabrechnung“ wird als neuer Kauf gelesen; nur wenn das Original schon erfasst ist, warnt „Schon erfasst?“. Lösung: Tag auf Gültigkeit prüfen, Zukunft fragen, bei „Storno“ die Art fragen.

**F6, klein (neu): Band nach dem Speichern einer Ausschüttung oder Gebühr.** Das Band führt vom neuen Beleg unter den Depotwert, obwohl sie dort nicht mitzählt (V`DepotView.swift:231-268`; früher lief die Bewegung nur, wenn die Zahl der Bestandsbelege stieg). Lösung: Band nur bei Kauf, Verkauf und Kapitalmaßnahme, sonst nur den Streifen zeigen.

## E1 bis E4
- **E1 behoben:** Kauf bei Trade Republic mit zwei „GESAMT“ ergibt 1,00 € Gebühr, Summe 485,80 €, keine Warnung. In der neuen Stichprobe fehlt die Gebühr nur bei zwei englischen Belegen; dort fragt die App nach fast allem. Rest siehe F1.
- **E2 behoben:** 2.608 zu speichernde Zeilen aus allen Musterbelegen im Nachbau erzeugt, keine mit Name, IBAN oder langer Kontonummer. Alte Zeilen werden einmal beim Start gekürzt (`Models.swift:257`), Beträge bleiben, bei Fehler neuer Versuch.
- **E3 behoben:** „3O.12.2026“ und „30.12.26“ neben einem Briefdatum: Frage. **E4 behoben:** „Keine Gebühren“/„Keine Steuern“ trägt 0 ein; bei Stückzinsen kein Vorschlag.
- **Tag und Stück beim Kauf und Verkauf:** kein Beleg, der sich ohne Rückfrage mit falschem Tag oder falscher Stückzahl speichern ließe. Der Kurs ist nur über Stück × Kurs = Kurswert geprüft. Beim S Broker (`Verkauf02`, `03`) steht im PDF-Text der Abzug als Kurswert da; die App fragt nach Gebühr, Kurs und Steuern und warnt, markiert den Kurswert aber nicht. Bei Ausschüttungen nimmt die App den Zahltag, das Prüfprogramm oft die Wertstellung zwei bis fünf Tage später; das Feld heißt „Zahltag“, also richtig.

## Oberfläche
Eigene Zählung alt/neu: Tasten 65/66, Wege 5/5, Blätter und Meldungen 19/19, Eingaben 10/10, Schalter 2/2, Teilen und Wählen 3/3, Löschen 1/1. Alle Kennungen da (neu: `mitPlus`), kein Aufruf zum Speichern, Löschen oder Kaufen entfallen. Bereiche A bis T im Programmtext wiedergefunden. Datenfelder unverändert, alte Daten lesbar. Außer F3 hängt kein Inhalt an einer Bewegung, nur Schmuckbänder. Der dunkle Streifen im Lesemoment ist reine Optik.

## Tests und Lauf
- Namen 138, dann 158, jetzt 175; keiner entfallen. Vier alte Tests an neue Maße angepasst, keine Rechenerwartung geändert. Lücke: kein Beleg mit „zugunsten“, keiner ohne Summe mit falscher Gebühr, keiner mit zwei Abrechnungen.
- **Lauf 51787187731 selbst gelesen:** grün, 175 Tests, 0 Fehler. `Apps/Boerse` (`6e8d35f19`) und `Packages` (`c7631cc2e`) gleich dem Programmstand. Lauf 51691796923 (158 Tests, 0 Fehler) passt zu `155106432`. Kern-Tests übersprungen. `check_strings.py`: Übersetzungen OK.
- **Nur am iPhone prüfbar:** Kamera, echte Fotos, Bewegungen, VoiceOver, Kauf.

## Design Runde 10 (Mittel 9/9/9/9/8)

### Prüfer 1
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 8 | 9 | 9 | 9 | 8 |

Geprüft: Blatt + 22 Einzelbilder (hell, dunkel, klein, größte Schrift).
Eindruck: Der Textmarker, der eine Belegzeile mit ihrer Bedeutung verbindet, ist ein starkes, eigenes Markenzeichen und erklärt den Nutzen ohne Text.
Leicht 8, weil: 4b-pruefen zeigt dieselben Zahlen zweimal in zwei Kästen (11 Zeilen); der wichtigste Schritt wirkt wie ein Formular.
Handwerk 8, weil: In 10-pruefen-groesste-schrift stößt die rote Zeile „Auf dem Beleg nicht erkannt“ an die Markierung und klebt an der Zeile darüber.

#### Aufgaben nach Wirkung
**Boerse-D1 – Prüfen: ein Beleg statt zwei Kästen** (4b-pruefen, 4c-pruefen-unsicher-dunkel, 12-320-pruefen-unsicher)
- Stört: Kurs, Stück, Kurswert und Gebühr stehen doppelt; das Auge springt zwischen zwei Rahmen.
- Lösung: Oben nur ein Ausschnitt des Belegfotos mit der gerade gewählten Zeile (Höhe 72 pt, je eine Nachbarzeile auf 40 % Deckkraft). Darunter ohne Rahmen die Werte, Zeilenhöhe 48 pt, Trennlinie 1 pt #DCE6E9, Zahl 20 pt. Marker #CFE7F1 verbindet beide wie bisher; Antippen einer Zeile schiebt den Ausschnitt mit.
- Abnahme: Auf 4b ist nur ein gerahmtes Feld zu sehen, vom Beleg höchstens drei Zeilen; alle Werte und „Speichern“ passen ohne Rollen.

**Boerse-D2 – Fehlende Angaben sauber setzen** (10-pruefen-groesste-schrift, 4c-pruefen-unsicher-dunkel)
- Stört: Hinweis berührt die Markierung, Feld und Hinweis bilden einen Klumpen.
- Lösung: 8 pt Abstand zwischen Feld und Hinweis, 24 pt bis zum nächsten Feld. Hinweis nur einmal über den fehlenden Feldern: „2 Angaben nicht lesbar“ (hell #A3195B, dunkel #F48FB8), Einzelhinweise entfallen. Vorschlag als eine Zeile „126,10 € übernehmen“, Rechnung „630,50 € ÷ 5“ 13 pt darunter.
- Abnahme: Kein roter Text berührt den Marker; der Hinweis steht einmal im Bild.

**Boerse-D3 – Mittlerer Menüpunkt wirkt immer ausgewählt** (3-depot, 5-ausschuettungen, 6-wissen, 7-ich)
- Stört: „Erfassen“ ist gefüllt und farbig beschriftet, auch wenn man auf „Depot“ ist; der wirklich aktive Punkt ist nur schwarz.
- Lösung: Beschriftung „Erfassen“ #5B676C wie die übrigen, gefülltes Feld bleibt. Aktiver Bereich: Symbol und Name #005A6B plus Markerstrich #CFE7F1, 28 × 8 pt, hinter dem Namen.
- Abnahme: Auf jedem Bild trägt genau ein Name Farbe und Markerstrich.

**Boerse-D4 – Markenzeichen im Depot nutzen** (3-depot, 3c-depotwert)
- Stört: Auf dem Startbild ist der Marker nur Unterstreichung; dass jede Zahl zu einem Beleg führt, sieht man nicht.
- Lösung: Antippen einer Position zieht den Marker von ihrer Zeile um den rechten Rand zur Summe (12 pt breit, 0,4 s) und blendet dort „85 × 128,40 €“ in 17 pt ein; zweites Antippen öffnet die Position. Beim ersten Start einmal mit der größten Position vorführen; bei „Bewegung reduzieren“ ohne Bewegung.
- Abnahme: Ein Bild „Depot, Position gewählt“ zeigt den Marker von der Zeile bis zur Summe samt Rechnung.

**Boerse-D5 – Bestand-Ansicht entflechten** (3e-position)
- Stört: Marker und „85 Stück“ stehen neben zwei grauen Zeilen, der Bogen läuft dicht an den Pfeilen vorbei.
- Lösung: „85 Stück × 128,40 €“ als eigene Zeile 20 pt unter die Summe; „39,9 % Ihres Depots · Stand 18.12.2026“ darunter 13 pt. Liste rechts 32 pt einrücken, Bogen 12 pt breit.
- Abnahme: Zwischen Pfeilen und Bogen sind mindestens 12 pt frei; neben „85 Stück“ steht kein grauer Text.

### Prüfer 2
Noten: leicht/modern 9 · menschlich 9 · eigenständig 9 · Klarheit 9 · Handwerk 8

Begründung
- Leicht, menschlich, eigenständig: Das hellblaue Textmarker-Band, das eine Belegzeile mit ihrer Erklärung oder Summe verbindet, trägt die ganze App (1-begruessung, 4b-pruefen, 3e-position, 6-wissen). Weißer Grund, feine Linien, ein Hauptknopf.
- Klarheit: „Stimmt das so?“ mit Beleg oben und Werten unten versteht man sofort.
- Handwerk 8: In 10-pruefen-groesste-schrift klebt „Auf dem Beleg nicht erkannt“ am Wert darüber und berührt die Markierung. In 12-320-pruefen ist der Belegausschnitt sehr klein gesetzt. Im Lesebildschirm (4-erfassen-liest) bleibt die untere Hälfte leer.

Aufgaben nach Wirkung
**Boerse-D1** · 10-pruefen-groesste-schrift
- Stört: Der rote Hinweis sitzt ohne Abstand unter „Datum wählen“ bzw. „Kurs eintragen“, die Markierung schneidet ihn an.
- Lösung: 8 pt Abstand zwischen Wert und Hinweis, 20 pt zwischen zwei Feldern. Markierung endet 4 pt unter der Grundlinie des Wertes.
- Abnahme: Zwischen Markierung und rotem Text ist ein weißer Streifen sichtbar; Handelstag und Kurs lesen sich als zwei Gruppen.

**Boerse-D2** · 4-erfassen-liest (Markenzeichen)
- Stört: Der spannendste Moment zeigt nur einen Rahmen und „Dokument wird gelesen …“, darunter leere Fläche.
- Lösung: Das Band wandert zeilenweise über den Beleg. Jede gelesene Zeile läuft über das Band (#CFE6F0, 24 pt breit) in eine Liste darunter: Stück, Kurs, Kurswert, Gebühr, 17 pt, Zeilenhöhe 44 pt. Der Datenschutzsatz rückt mit 13 pt an den unteren Rand. Bei „Bewegung reduzieren“ erscheinen die Zeilen ohne Lauf.
- Abnahme: Im Bild stehen unter dem Beleg mindestens zwei gelesene Werte, mit der markierten Zeile durch das Band verbunden.

**Boerse-D3** · 12-320-pruefen
- Stört: Die Belegzeilen oben sind deutlich kleiner als alles andere; genau sie soll man vergleichen.
- Lösung: Belegausschnitt auf mindestens 13 pt Schriftwirkung vergrößern und nur drei Zeilen zeigen, Innenabstand oben und unten von etwa 20 auf 12 pt.
- Abnahme: „EUR 630,50“ oben wirkt höchstens eine Stufe kleiner als „630,50 €“ unten.

**Boerse-D4** · 2c-leer
- Stört: Der gestrichelte Kasten mit vier grauen Wörtern ohne Werte sieht wie ein nicht geladenes Formular aus.
- Lösung: Rechts in jede Zeile einen grauen Strich setzen (56 × 2 pt, #C9D6DB), in der Zeile „Kurswert“ das Band nach unten bis unter die Überschrift „Der erste Beleg macht den Anfang.“ führen.
- Abnahme: Kasten und Überschrift sind durch das Band verbunden, jede Zeile hat eine sichtbare leere Wertstelle.

**Boerse-D5** · 3-depot, 3-depot-dunkel
- Stört: Die letzten drei Abschnitte des Anteilbalkens sind fast gleich blaugrün; Balken und Zeilen lassen sich dort kaum zuordnen.
- Lösung: Stufen weiter spreizen: #00566A, #2F8596, #6FB0BC, #A3CDD5, #CFE4E9, Trennfugen 3 pt. Dunkel dieselbe Reihenfolge von hell nach dunkel.
- Abnahme: Allianz, Siemens und Münchener Rück sind im Balken ohne Zählen unterscheidbar.

### Prüfer 3
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

Gesehen: Blatt und 30 Einzelbilder (hell, dunkel, klein, 320 breit, größte Schrift, Französisch).
Stark: Der Textmarker führt sichtbar von der Belegzeile zur Zahl im Depot. Dieses Markenzeichen erklärt zugleich die App. „Stimmt das so?“ mit Beleg oben und Werten unten ist vorbildlich.
Handwerk 8 wegen 10-pruefen-groesste-schrift und 10-pruefen-sicher-groesste-schrift: Bezeichnung und Wert stehen ohne Gruppierung untereinander, der Marker berührt den roten Hinweis.

#### Aufgaben nach Wirkung
**Boerse-D1 · 10-pruefen-sicher-groesste-schrift**
- Stört: „Handelstag / 18.11.2026 / Stück / 5 / Kurs / 126,10 €“ läuft in gleichem Abstand durch. Man sieht nicht, welche Zahl zu welchem Wort gehört, und das auf dem Prüfbildschirm.
- Lösung: 2 pt zwischen Bezeichnung und Wert, 16 pt zwischen den Paaren, dazwischen eine Linie 1 pt #DCE6E9. Kurze Paare (Stück, Kurs, Gebühren) nebeneinander, sobald beide in eine Zeile passen.
- Abnahme: Jedes Paar ist durch eine Linie getrennt; „Stück 5“ steht in einer Zeile.

**Boerse-D2 · 10-pruefen-groesste-schrift**
- Stört: Der hellblaue Marker unter „Datum wählen“ reicht in „Auf dem Beleg nicht erkannt“. Beide Hinweise kleben am Wert darüber.
- Lösung: Marker nur hinter dem Wert „Datum wählen“, 4 pt Überstand oben und unten; Hinweis 8 pt darunter.
- Abnahme: Zwischen Markerkante und rotem Text ist Weiß zu sehen.

**Boerse-D3 · 4c-pruefen-unsicher, 4c-pruefen-gebuehr-offen**
- Stört: „Weitere Angaben“ und „Verwerfen“ sind von der Fußleiste mittendurch geschnitten. Der Hinweis „Zum Speichern fehlt …“ wiederholt, was oben rot steht.
- Lösung: Hinweiszeile über dem Knopf streichen, der Knopf selbst heißt im gesperrten Zustand „Handelstag und Kurs fehlen“ (17 pt, #3E5157 auf #DCE6E9). Tippen springt zum ersten fehlenden Feld.
- Abnahme: Keine angeschnittene Zeile über der Fußleiste; der gesperrte Knopf nennt die Lücke.

**Boerse-D4 · 4d-von-hand-voll**
- Stört: „Speichern und weiter“ schwebt als dünner blauer Text links in der Leere und wirkt vergessen.
- Lösung: Als Textknopf mittig direkt unter „Speichern“ in die Fußleiste, 17 pt halbfett, #00586B, Trefferfläche 44 pt.
- Abnahme: Beide Speicher-Wege stehen zusammen unten.

**Boerse-D5 · 5-ausschuettungen (Markenzeichen weiterführen)**
- Stört: Der einzige Hauptbildschirm ohne den Marker; Säulen und Liste stehen unverbunden.
- Lösung: Säule antippen: Der Marker (#D0E8F1, 24 pt breit) läuft von der Säule rechts am Rand zu den Gutschriften dieses Monats. Beim Öffnen ist der jüngste Monat gewählt, sein Betrag steht über der Säule.
- Abnahme: Neues Bild zeigt Juli mit Marker auf 28.7., 24.7. und 16.7.


# Boerse (Belego) – Funktionsprüfung Runde 11, 26.12. (zweite)
Stand `5d4f308b6` (Fotosatz `2b1290d1c`) gegen `d4ffd6ff8`. Pfade ab `Apps/Boerse/Sources/`, V = `Views/`, L = `DokumentLeser.swift`. Den echten Swift-Leser habe ich aus meinem Arbeitsbaum unter Linux selbst übersetzt; nichts am iPhone bedient.

**Urteil: NICHT BESTANDEN.** 0 schwer, 2 mittel (G1, G2), 3 klein. F1 bis F6 sind in der gemeldeten Form behoben, der Beweis ist ein großer Fortschritt. G1 und G2 sind älter und betreffen den normalen Gebrauch großer Anbieter.

## Offene Punkte
**G1, mittel (älter): „Zu Ihren Gunsten vor Steuern“ gilt als Beweis, dass keine Steuer abging.**
- comdirect (alle Verkäufe) und Commerzbank drucken eine Summe **vor** Steuern; die Steuer steht auf einer weiteren Seite („Steuerliche Behandlung“) oder einem eigenen Schreiben. `summenMuster` (L`:678`) nimmt „zu ihren gunsten“, liest „vor Steuern“ nicht, und V`ErfassenView.swift:707-709` fragt dann nichts.
- Beispiel comdirect-Verkauf vom 11.08.2022: 13.886,00 € minus 10,40 € = 13.875,60 €. „Speichern“ ist frei, Steuern leer. Einbehalten wurden laut Steuerseite **626,14 €**.
- Häufigkeit: 26 neue comdirect-Verkäufe mit Steuerseite: 12 ohne jede Frage, davon **8 mit falscher Steuer** (3 einbehalten, 5 erstattet). Eine nachgebaute inländische Dividende dieser Form wird ebenso ohne Frage nach der Steuer gelesen. Steuer, „Netto erhalten“ und Freistellung werden dadurch falsch.
- Nicht schwer, weil das Feld „Steuern“ sichtbar leer steht und die Belegzeile „vor Steuern“ sagt. Mittel, weil es bei einer großen Bank ständig vorkommt und die App nichts dazu sagt.
- **Lösung:** Steht „vor Steuern“ in der Summenzeile oder der Zeile darüber, bei Verkauf und Ausschüttung `steuerDanach = true` setzen (Frage nach Steuern) und sagen: „Die Steuer steht auf der Steuermitteilung.“ Test: beide Formen.

**G2, mittel (älter, jetzt mehr Fragen): Heutige Ausschüttungen von Trade Republic und Scalable werden praktisch nicht gelesen.**
- Alle 14 deutschen Trade-Republic-Dividenden ab 2024 und alle 9 deutschen von Scalable (2025/26): **5 bis 6 Fragen** (früher im Schnitt 2). Bei je 5 davon ist der vorgeschlagene Bruttobetrag oder die Steuer falsch; ein Tipp auf „Stimmt“ speichert das.
- Umrechnungskurs: „1.0759“ zerfällt in 1.075 und 9, „1.073“ wird 1073 (L`:1014`, `:1052`). UnitedHealth mit 25,20 $: Vorschlag 95,46 € brutto und 75,49 € Quellensteuer statt 23,49 € und 3,52 €. Darunter steht „Umgerechnet: 1 USD = 19,97 EUR laut Beleg“: Das sagt der Beleg nicht. Ein Zweifelshinweis steht dabei.
- Eine Warnung zur Summe kommt nie, weil der Bruttobetrag aus den falschen Abzügen zurückgerechnet ist. Bei Scalable wird „Gesamt 2,62“ (Steuertabelle) statt „Gesamtbetrag 7,31“ genommen: Vorschlag 5,24 € statt 9,93 €, ohne jeden Zweifelshinweis.
- „Stücke“ und „Datum der Zahlung“ sind unbekannt (L`:699`, `:863`): Stückzahl fehlt ohne Nachfrage, statt des Zahltags steht das Briefdatum da (wird gefragt).
- Still falsch gespeichert wird nichts. Mittel, weil die Grundfunktion bei zwei der größten Neobroker bei jeder Ausschüttung ausfällt und falsche Euro-Beträge anbietet.
- **Lösung:** Kurs neben dem Währungspaar als Dezimalzahl lesen, Richtung aus „21.42 USD … 19.97 EUR“ bestimmen; „Stücke“ und „Datum der Zahlung“ aufnehmen; „GESAMT … USD“ und die Zeile „Gutschrift … Gesamt“ als Brutto, „Gesamtbetrag“ vor einem bloßen „Gesamt“; bei zweifelhaftem Kurs Felder leer lassen statt raten.

**G3, klein: Unmögliches Jahr.** „1025“ oder „0024“ (eine Ziffer verlesen) gilt ohne Frage (L`:947-955`). Lösung: Jahr vor 1990 wie einen unlesbaren Tag behandeln.
**G4, klein: Sammelabrechnung eines Fonds-Sparplans.** Mehrere Käufe derselben Kennung (DKB, Deutsche Bank, S Broker: 5 von 5) meldet `mehrereBelege` nicht (`Belegbeweis.swift:228` verlangt zwei Kennungen). Es kommen 5 bis 6 Fragen, aber kein Wort, dass weitere Käufe fehlen. Selten, meist Jahresbelege. Lösung: mehrere Buchungszeilen mit eigenem Tag ebenso melden.
**G5, klein, sehr selten: Centkurse.** 3.040 × 0,001 € gilt noch als 3,00 € (`Belegbeweis.swift:182`, bis 4,5 Cent Spielraum); ebenso 5.904 × 0,01 € als 59,00 €. Lösung: bei Kursen unter 5 Cent die Stückzahl fragen, sobald es nicht genau aufgeht.

## Messung nachgerechnet
- **Zahlen des Bauers bestätigt:** A 104/91/0, B 107/87/0, C 71/91/0, mit meinem Bau des Programmstands gleich. Geänderte Sollwerte einzeln angesehen (Verlustausgleich, anrechenbare Steuer, Umsatzsteuer, Zahltag): zu Recht, der Beleg sagt es so.
- **Ausnahme:** „getrennt gebuchte Steuer“ bei comdirect/Commerzbank verdeckt G1. Zwei Käufe mit Steuerausgleich (onvista, Weberbank) zählen als „nachgefragt“, obwohl unter „Steuern“ ungefragt 14,10 € und 293,10 € stehen; das eine ist ein Sammelbeleg und wird ohnehin abgewiesen, das andere eine seltene Anleihe.
- **Neue Probe D:** Es gab doch ungesehene Belege: 301 weitere echte Muster (14 Banken). Ergebnis 105 richtig, 189 nachgefragt, 7 abweichend. Davon 3 echt still falsch, alle G1 (dazu 5 Erstattungen, die der Maßstab des Bauers durchließ, also **8 von 301, alle dieselbe Ursache**). 2-mal ist der Sollwert strittig, 2-mal wird ohnehin mehrfach gefragt.
- **Störprobe auf 105 fragenfreien Belegen:** Zeile fehlt (1.421), Komma fehlt (895), Wort unbekannt (960): 0 still falsch. Ziffer verlesen (4.263): 88, fast nur Tage und Bruchteile einer Stückzahl, kein Geldbetrag um mehr als 4 Cent.
- **Zufällig aufgehende Aufteilung:** Tauschen genau zwei benachbarte Zeilen ihre Zahlen, geht die Summe weiter auf (47 von 369; Gebühr gegen Steuer, Brutto gegen Quellensteuer; bei Kurswert gegen Gebühr wird nach Stück und Kurs gefragt). Der Beweis kann das nicht erkennen. Rutscht bei schiefem Foto die ganze Zahlenspalte um eine Zeile (660 Fälle): 3 falsche Beträge, dabei wird nach Stück und Kurs gefragt. Kein Punkt.

## Zu viele Fragen?
Nein, außer G2. Gut lesbare Belege ohne Frage: Käufe Scalable 19 von 19, Consorsbank 21 von 29, Trade Republic 11 von 16, ING 8 von 16; Verkäufe ING 7 von 7, Scalable 4 von 4; Ausschüttungen ING 14 von 18, DKB 10 von 12, DZ-Gruppe 7 von 7. Fast alles gefragt wird bei Erste Bank, Saxo, WIR Bank und fremdsprachigen Belegen.
Art falsch und dann richtig gewählt, oder das Wort „Kauf/Verkauf“ unlesbar (178 Fälle): kein zusätzlicher Fehler, nie still die falsche Art.

## Teilen
763 Einzelbelege: keiner fälschlich als mehrere gemeldet, 233 mehrseitige bleiben zusammen. 1.455 Paare je gleicher Bank: 600 von 600 sicher lesbaren geteilt, 181 ungeteilte betreffen zu 86 % Saxo, WIR Bank, Bank SLM und Erste Bank, wo ohnehin gefragt wird; nur ein Paar blieb ohne Frage und Hinweis. Kein Punkt. Gezählt wird je gelesenem Beleg, ein gemeldeter zählt nicht; reicht der Rest nur für einen, sagt die App es. „Überspringen“ führt zum nächsten.

## F1 bis F6, Oberfläche, Tests, Lauf
- F1 bis F6 im Quelltext und Leser bestätigt; F3 auf dem französischen Foto richtig. Eigene Zählung alt/neu: Tasten 72/72, Menüs 7/7, Wege 6/6, Blätter 20/20, Eingaben 14/14, Teilen 3/3, Löschen 8/8, Kennungen 15/15, kein Text entfallen. Datenfelder unverändert, alte Daten lesbar. Kein Inhalt hängt an einer Bewegung.
- **Geänderte Erwartungen: alle berechtigt.** Fünf sind strenger (ohne Summe wird gefragt). Drei fragen weniger; dort geht Stück × Kurs und die Summe auf den Cent auf, nachgerechnet. Die ergänzten Belegzeilen halten den eigentlichen Prüfzweck. Lücken: G1, G2.
- **Lauf 51905753445 selbst gelesen:** grün, 195 Tests, 0 Fehler (vorher 175, keiner entfallen). `Apps/Boerse` (`9645d2d3b`) und `Packages` (`c7631cc2e`) gleich dem Programmstand. Kern-Tests übersprungen. `check_strings.py`: Übersetzungen OK.
- **Nur am iPhone prüfbar:** Kamera, echte Fotos (alle Muster sind PDF-Texte), Bewegungen, VoiceOver, Kauf.

## Design Runde 11 (Mittel 9/9/9/8/8)

### Prüfer 1
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

Geprüft: Blatt und 36 Einzelbilder (hell, dunkel, kleines iPhone, größte Schrift, Französisch).
- Leicht 9: weißer Grund, feine Linien, ein Hauptknopf, große dünne Zahl. Nichts stört.
- Menschlich 9: Fragen in Klartext, Rechnung ausgeschrieben, keine Symbol-Kästchen.
- Eigenständig 9: Der Textmarker, der die Belegzeile mit der Zahl verbindet, gehört nur dieser App.
- Klarheit 8: `4c-pruefen-nachfrage` zeigt vier gleich starke Textknöpfe für zwei Fragen; unten steht nur „fehlt: Gebühren“, obwohl auch das Datum offen ist. `4-erfassen-unlesbar` zeigt das misslungene Foto nicht.
- Handwerk 8: `5-ausschuettungen-ohne-plus` schneidet die große Zahl hart unter dem Titel ab; `4c-pruefen-nachfrage` halbiert die Rechenzeile an der Fußleiste.

#### Aufgaben nach Wirkung
**Boerse-D1 · 4c-pruefen-nachfrage (auch 9-fr)** – Zwei Fragen, vier lose Links, rote Texte dazwischen.
Lösung: je offene Zeile ein Block: Name und Wert (17 pt), darunter ein Satz (15 pt, #A3134F), darunter höchstens zwei Antworten nebeneinander als Umrissknöpfe (44 pt hoch, Radius 22, Rand 1 pt #00596B, Text 16 pt #00596B, Abstand 8). Datum: „Stimmt so“ | „Ändern“. Gebühren: „1,50 € übernehmen“ | „Keine Gebühren“; „eintragen“ entfällt, Antippen der Zeile öffnet die Eingabe. 28 pt zwischen den Blöcken. Fußzeile: „Noch 2 Angaben prüfen: Handelstag, Gebühren.“
Abnahme: zwei klar getrennte Blöcke mit je zwei Knöpfen; Fußzeile nennt beide.

**Boerse-D2 · 4-erfassen-unlesbar** – Man erfährt nicht, was am Foto schlecht war; das Bild ist weg, die untere Bildhälfte leer.
Lösung: an der Stelle des Beispielbelegs das eigene Foto im Eckrahmen (314 × 202 pt), unlesbare Zeilen als 24 pt hohe Markerstreifen #F6D5DF. Titel „Das war nicht lesbar“, darunter ein Satz 17 pt #45545A: „Näher heran, Beleg flach hinlegen.“ Hauptknopf „Noch einmal fotografieren“. Der rote Absatz entfällt.
Abnahme: eigenes Foto mit markierten Stellen über dem Knopf, kein roter Fließtext.

**Boerse-D3 · 5-ausschuettungen-ohne-plus** – Beim Scrollen wird „479,95 €“ mitten in den Ziffern vom Titel gekappt, ohne Trennung.
Lösung: Kopf „Erträge“ mit Jahreswahl deckend #FFFFFF (dunkel: Grundfarbe), 12 pt Luft darunter, beim Scrollen 1-pt-Linie #DDE5E8. Sobald die große Zahl den Kopf berührt, blendet sie aus und erscheint als 17 pt halbfett neben „Erträge“.
Abnahme: gescrolltes Bild zeigt keine angeschnittenen Ziffern, die Summe steht im Kopf.

**Boerse-D4 · 3e-position-teilverkauf** – Verkauf „− 10 Stück“ steht mit 1.267,10 € wie ein Kauf in derselben Spalte; „= 75 Stück“ hat rechts keine Summe.
Lösung: unter jeden Betrag 13 pt #45545A „bezahlt“ bzw. „erhalten“, Verkauf mit „+“ in #00596B. In der Zeile „= 75 Stück“ rechts „8.100,00 €“, darunter „Anschaffungswert“; die gleiche Zeile unter „Was habe ich bezahlt?“ entfällt.
Abnahme: Verkauf ohne Nachdenken erkennbar, Markerzeile hat links und rechts einen Wert.

**Boerse-D5 · 4c-pruefen-nachfrage, 12-320-pruefen-unsicher** – Rechenzeile bzw. „Gebühren“ liegt halb unter der Fußleiste und wirkt kaputt.
Lösung: über der Fußleiste 24 pt weiche Ausblendung von Grundfarbe 0 auf 100 %, Trennlinie weg; am Listenende 32 pt Freiraum. Auf 320 pt Breite „630,50 € ÷ 5“ und „126,10 € übernehmen“ in einen Knopf fassen, das spart eine Zeile.
Abnahme: keine scharf halbierte Zeile über „Speichern“.

**Boerse-D6 · Markenzeichen: 3-depot-nach-speichern, 10-startplan/10-position-groesste-schrift** – Der Marker ist das Beste der App, bleibt nach dem Speichern aber folgenlos: Er zeigt auf die Summe, nicht auf die geänderte Position. Bei größter Schrift reißt die Verbindung ganz.
Lösung: Markerband (24 pt, #CFE7F1, dunkel #1B4B57) läuft vom neuen Beleg rechts herunter zur Zeile „Vanguard FTSE All-World“ und unterlegt sie; dort steht 2 s „+ 5 Stück“, dann der Betrag. Danach schiebt sich der Beleg in den Stapel unter der Karte. Bei größter Schrift dasselbe Band 12 pt breit im rechten Seitenrand (20 pt) führen statt weglassen. Bei „Bewegung reduzieren“ nur das Endbild.
Abnahme: Band endet an der geänderten Position; auch bei größter Schrift durchgehend verbunden.

### Prüfer 2
Gesehen: Blatt, beide Hausvergleiche, rund 50 Einzelbilder (hell, dunkel, kleines iPhone, 320 pt, größte Schrift, EN/FR/PL).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- Leicht 9: weißer Grund, feine Linien, eine Akzentfarbe, ein Hauptknopf.
- Menschlich 9: Papierbeleg, Stapelkanten und Textmarker haben einen Sinn, keine Symbolkästchen.
- Eigenständig 9: Das Markerband von der Belegzeile zur Zahl hat keine andere App des Hauses.
- Klarheit 8: Fehlt eine Angabe, stehen bis zu vier gleich aussehende blaugrüne Textlinks nebeneinander; der beste Weg sticht nicht heraus (`4c-pruefen-nachfrage`, `4c-pruefen-gebuehr-offen`).
- Handwerk 8: Die Hauptzahl wird beim Rollen unter dem Titel hart durchgeschnitten (`5-ausschuettungen-ohne-plus`); leere Belegzeile (`4c-pruefen-gebuehr-offen`).

Nicht gewertet: graue Seitenstreifen auf den 320er-Bildern (vermutlich Prüfaufbau).

#### Aufgaben nach Wirkung

**Boerse-D1 · `4c-pruefen-gebuehr-offen`, `4c-pruefen-nachfrage`, `12-320-pruefen-unsicher`, `10-pruefen-gebuehr-groesste-schrift`**
Stört: „eintragen“, „Keine Gebühren“, „1,50 € übernehmen“ und „Stimmt so“ sind gleich laut.
Lösung: Je offener Angabe genau ein Vorschlagsknopf über die Feldbreite, 44 pt hoch, Radius 22, Fläche #D0E7F1, Text #00596A 17 pt halbfett: „1,50 € übernehmen“ bzw. „Stimmt so“. Rechenweg 13 pt #46565C direkt darüber. „Keine Gebühren“ darunter als Textlink 15 pt normal. „eintragen“ bleibt in der Feldzeile. Dunkel: Fläche #184A55, Text #FFFFFF.
Abnahme: Je offener Angabe ist genau eine gefüllte Fläche zu sehen; „Keine Gebühren“ ist deutlich leiser.

**Boerse-D2 · `5-ausschuettungen-ohne-plus`**
Stört: „479,95 €“ ist unter „Erträge“ halb abgeschnitten, ohne Kante, und wirkt wie ein Fehler.
Lösung: Die feste Kopfzeile bekommt beim Rollen eine deckende Fläche (#FFFFFF, dunkel #0D1013), 8 pt Luft unter dem Titel und eine 1-pt-Linie #DCE5E8. Die große Zahl blendet auf den letzten 24 pt vor der Kante aus; danach steht „479,95 €“ mit 15 pt halbfett neben dem Titel.
Abnahme: Auf dem gerollten Bild ist keine angeschnittene Ziffer zu sehen, die Summe steht klein im Kopf.

**Boerse-D3 (Markenzeichen) · `10-begruessung-`, `10-startplan-`, `10-pruefen-groesste-schrift`**
Stört: Bei größter Schrift verschwindet das Markerband; übrig bleiben zwei lose Farbflecke ohne Verbindung.
Lösung: Das Band bleibt immer, in schmaler Form: 8 pt breit, #D0E7F1 (dunkel #184A55), rechts am Rand im 20-pt-Seitenabstand, Eckradius 8, von der markierten Belegzeile bis zur Zielzahl. Karten rechts um 12 pt einrücken, Text nie überdecken.
Abnahme: Auf allen drei Bildern verbindet ein durchgehendes Band Beleg und Ziel; kein Wort ist zusätzlich abgeschnitten.

**Boerse-D4 · `3-depot-nach-speichern`, `12-320-depot-nach-speichern`**
Stört: Der stärkste Moment zeigt nur das Endergebnis; was der Beleg am Depot verändert hat, sieht man nicht.
Lösung: Das Band läuft in 0,6 s vom neuen Beleg zur Depotzahl, die Zahl zählt vom alten zum neuen Stand, danach gleitet der Beleg in den Stapel und eine Kante kommt dazu. Als Standbild im Beleg unter „+ 5 Stück“ der Zusatz „Bestand 80 → 85“, 13 pt #46565C. Bei reduzierter Bewegung nur überblenden.
Abnahme: Das Standbild zeigt „80 → 85“; die Bildfolge zeigt Band, Zählen und Stapel nacheinander.

**Boerse-D5 · `4c-pruefen-gebuehr-offen`, `10-pruefen-gebuehr-groesste-schrift`**
Stört: Im Belegausschnitt bleibt unter zwei Zeilen ein leerer Streifen, als fehle etwas.
Lösung: Höhe folgt dem Inhalt: Zeilenzahl × 30 pt plus je 12 pt oben und unten, keine feste Höhe.
Abnahme: Abstand über der ersten und unter der letzten Zeile ist gleich.

**Boerse-D6 · `10-begruessung-`, `10-pruefen-`, `bezahlseite-groesste-schrift`**
Stört: Der Text wächst stark, Hauptknopf und Hinweise („Zum Speichern fehlt“, Abbuchung) bleiben klein.
Lösung: Bei den Bedienungshilfe-Größen Knopftext 22 pt, Knopfhöhe mindestens 64 pt, Hinweise 17 pt; längere Hinweise rollen im Inhalt mit, Preis und Abbuchungstag bleiben am Knopf.
Abnahme: Der Knopftext ist mindestens so groß wie der Fließtext der normalen Ansicht mal 1,25; nichts ist abgeschnitten.

### Prüfer 3
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- **Leicht 9:** Weißer Grund, feine Linien, eine große Zahl, ein Hauptknopf (3-depot, 2c-leer, 5-ausschuettungen).
- **Menschlich 9:** Sprache und Form kommen vom Beleg; keine Symbol-Kästchen, keine Verläufe (3e-position, 6-wissen).
- **Eigenständig 9:** Der Textmarker, der eine Belegzeile mit ihrer Bedeutung verbindet, ist unverwechselbar; keine andere App auf den Vergleichsblättern hat ihn.
- **Klarheit 8:** 4c-pruefen-gebuehr-offen bietet für eine fehlende Zahl drei gleich kleine Textlinks an; der beste steht zuletzt. In 3-depot-nach-speichern führt der Marker von „+ 5 Stück“ zur Gesamtsumme statt zur gewachsenen Position.
- **Handwerk 8:** 5-ausschuettungen-ohne-plus: große Zahl beim Rollen hart durchgeschnitten. 4b-pruefen: Nachbarzeilen des Belegs sehr blass. 4c-pruefen-gebuehr-offen: leerer Streifen unten im Beleg.

Farben unten sind aus den Bildern geschätzt; vorhandene Farbwerte der App haben Vorrang.

#### Aufgaben nach Wirkung
**Boerse-D1 · 4c-pruefen-gebuehr-offen, 9-fr-pruefen-gebuehr-offen, 4c-pruefen-unsicher**
Stört: „eintragen“, „Keine Gebühren“ und „1,50 € übernehmen“ konkurrieren, alle etwa 15 pt.
Lösung: Unter der markierten Zeile zuerst der errechnete Vorschlag als Knopf über die ganze Breite, 48 pt hoch, Rand 1,5 pt #00596B, Text 17 pt halbfett „1,50 € übernehmen“, darüber 13 pt „632,00 € − 630,50 €“. Darunter eine Zeile mit zwei Textlinks 15 pt, je 44 pt hoch: links „Anders eintragen“, rechts „Keine Gebühren“. „eintragen“ in der Markerzeile wird zu „fehlt“ (#A3155B); die Zeile „Auf dem Beleg nicht erkannt“ entfällt. Beim Kurs gleich, ohne rechten Link.
Abnahme: Je fehlender Zahl genau ein umrandeter Vorschlag, klar größer als die Links; „Speichern“ bleibt ohne Rollen sichtbar.

**Boerse-D2 · 3-depot-nach-speichern, 12-320-depot-nach-speichern (Markenzeichen)**
Stört: Der Marker sagt „5 Stück = 27.380,50 €“. Der schönste Moment der App erklärt das Falsche.
Lösung: Marker endet auf der Positionszeile „Vanguard FTSE All-World 10.914,00 €“ (volle Zeilenbreite, 28 pt hoch, #D0E7F1), läuft rechts außerhalb des Rahmens an der Summe vorbei. Unter dem Namen 13 pt „80 + 5 = 85 Stück“. Die Unterstreichung der Summe entfällt in diesem Zustand. Der Marker zieht sich einmalig in 0,6 s vom Beleg zur Zeile; bei reduzierter Bewegung sofort da. Bei nur einem Beleg (3a) ebenfalls Positionszeile.
Abnahme: Beide Marker-Enden liegen auf demselben Wertpapier; die Summe ist unmarkiert, kein Pfeil oder Betrag ist verdeckt.

**Boerse-D3 · 5-ausschuettungen-ohne-plus**
Stört: „479,95 €“ steht halb abgeschnitten direkt unter dem Titel, ohne Kante; wirkt wie ein Fehler.
Lösung: Sobald gerollt wird, unter der Titelzeile 8 pt Abstand und eine Linie 1 pt #DDE5E8 über die volle Breite; Inhalt verschwindet unter ihr. Die große Zahl blendet auf den letzten 24 pt aus. Danach steht „479,95 €“ mit 15 pt halbfett neben dem Jahr. Gleiches für Depot, Wissen und Ich.
Abnahme: Im gerollten Bild keine angeschnittenen Ziffern unter „Erträge“; feine Linie sichtbar.

**Boerse-D4 · 4b-pruefen, 4c-pruefen-unsicher, 12-320-pruefen, 4c-pruefen-gebuehr-offen**
Stört: Nachbarzeilen im Beleg-Ausschnitt etwa #A0A0A0 auf Weiß, zum Vergleichen zu schwach. Bei offener Gebühr bleiben unten rund 35 pt leer.
Lösung: Nachbarzeilen auf #667378 abdunkeln, markierte Zeile #0B1719. Ausschnitt in der Höhe an die Zeilen anpassen, oben und unten je 12 pt Rand.
Abnahme: Alle drei Zeilen bequem lesbar; oberer und unterer Rand im Kasten gleich.

**Boerse-D5 · 4-erfassen-unlesbar**
Stört: Das misslungene Foto ist weg; niemand sieht, was falsch war. Unten ein Drittel leer.
Lösung: Sucher-Ecken wie in 4-erfassen behalten, darin das eigene Foto (200 pt hoch). Darunter 17 pt halbfett #0B1719 „Zu unscharf zum Lesen“, 15 pt #4A5A60 „Beleg flach hinlegen, näher heran.“ Knopf „Neu fotografieren“. Der rote Absatz und „Sie prüfen jede Zahl …“ entfallen.
Abnahme: Eigenes Foto, Grund und Hauptknopf stehen untereinander; kein roter Fließtext.


# Boerse (Belego) – Funktionsprüfung Runde 12, 27.12.
Programmstand `89369d147` (Fotosatz `7954ba778`) gegen `5d4f308b6`. Pfade ab `Apps/Boerse/Sources/`, V = `Views/`, L = `DokumentLeser.swift`. Den Swift-Leser und die Prüfseite (`Entwurf`) habe ich aus meinem Arbeitsbaum unter Linux selbst übersetzt; nichts am iPhone bedient.

**Urteil: BESTANDEN.** 0 schwer, 0 mittel, 4 klein (H1 bis H4). G1 bis G5 sind behoben, auch in den Randfällen. H1 sollte vor dem Einreichen weg: Es trifft jeden versteuerten Beleg von comdirect und Commerzbank.

## Offene Punkte
**H1, klein, aber häufig: Wer die Steuer richtig einträgt, bekommt eine falsche Warnung.**
- Ablauf: comdirect-Verkauf ohne Steuerseite, die App fragt nach der Steuer. Der Nutzer trägt 626,14 € aus der Steuermitteilung ein. Danach steht orange da: „Mit Gebühren und Steuern ergibt das 13.249,46 €, der Beleg nennt 13.875,60 €. Bitte prüfen.“ (V`ErfassenView.swift:839-844`, V`PruefBlatt.swift:586-588`). Die 13.875,60 € sind aber vor Steuern. Das falsche „Keine Steuern“ bleibt dagegen ohne Warnung.
- Häufig: jeder Verkauf und jede Ausschüttung beider Banken, bei denen Steuer abging oder zurückkam und die Steuerseite nicht dabei ist (sonst kommt sie als eigenes Schreiben).
- Klein, weil der eingetragene Wert bleibt, „Speichern“ frei ist, richtig gespeichert wird und 13.249,46 € auf der Mitteilung wiederzufinden ist.
- **Lösung:** Bei `erkannt.vorSteuern` den Abgleich ohne Steuer rechnen (Betrag minus Gebühren und Quellensteuer) und das Ergebnis nach Steuern nur nennen: „Nach Steuern: 13.249,46 €“. Test: Steuer eingetragen, `abgleich?.passt != false`.

**H2, klein: „Erstattung eintragen“ lässt sich an derselben Stelle nicht zurücknehmen.** Der Tipp setzt `steuerGutgeschrieben` sofort (V`PruefBlatt.swift:281-286`). Schließt man die Tastatur und trägt danach 626,14 über „Eintragen“ ein, wird −626,14 gespeichert. Die Zeile heißt dann „Steuergutschrift“, das ist der einzige Hinweis; zurück geht es nur über den Schalter in „Weitere Angaben“. Selten. **Lösung:** Bei gesetzter Erstattung an derselben Stelle „Es wurde Steuer abgezogen“ anbieten, oder das Merkmal beim Schließen ohne Eingabe zurücksetzen.

**H3, klein: Neues Wort bei Trade Republic.** Seit Mitte 2026 heißt die Gebühr „Abwicklungspauschale“ statt „Fremdkostenzuschlag“ (2 deutsche Verkäufe und ein englisch beschrifteter Kauf vom 30.06.2026 in Probe D). Das Wort fehlt in `gebuehrWoerter` (L`:1205`): Jeder Kauf fragt nach der Gebühr (1,00 € wird richtig vorgeschlagen), jeder Verkauf nach Gebühr **und** Steuer, obwohl beide lesbar dastehen (76 von 76 meiner Nachbauten). Nichts wird falsch gelesen. **Lösung:** Wort aufnehmen; außerdem die gelesene Steuer wieder einsetzen, sobald die eingetragene Gebühr die Summe aufgehen lässt (wie `holeZurueck` bei Stück und Kurs).

**H4, klein, sehr selten: Zwei Lücken bei schlecht lesbaren Fotos.**
- Liegt eine Steuerseite bei, die nicht aufgeht oder nicht passt, und sind zugleich „vor Steuern“ und der Verweis auf die Steuermitteilung unlesbar, bleibt die Steuer ohne Frage leer (L`:576`). Dafür müssen zwei Stellen gleichzeitig ausfallen. **Lösung:** `else if vorSteuern || seite != nil`.
- „Umrechnung laut Beleg: 1 USD = 1,073 EUR“ steht verkehrt herum da, wenn Trade Republic „USD/EUR“ druckt und der Euro-Betrag daneben verlesen ist: L`:618-624` prüft den Kurs an einem Betrag, der mit ihm selbst errechnet wurde. Alle Beträge sind dann leer und gefragt. In 290 echten Belegen mit Kurs kam es nie vor. **Lösung:** nur mit Beträgen belegen, die nicht umgerechnet sind.

## Messung nachgerechnet (richtig / nachgefragt / still falsch; falsche Vorschläge)
- Mit meinem Bau genau die Zahlen des Bauers: A 111/84/0; 2, B 115/79/0; 5, C 73/89/0; 8, D 132/167/2; 12, E 127/200/1; 6, T 12/9/0; 0, U 8/12/0; 0.
- **Die 7 strittigen sind zu Recht herausgenommen.** Einzeln angesehen: Fünfmal rechnet das Prüfprogramm eine nur angerechnete oder sofort zurückgegebene Steuer dazu, zweimal nennt es einen anderen Betrag, als gedruckt ist (56,07 € und 3,00 €). In allen sieben liest die App, was dasteht und ankam.
- **Die drei still falschen kommen im Alltag praktisch nicht vor:** Fondskauf bei ecetra/Erste Bank von 2009 (die Gebühr steckt unbenannt im Preis, der gezahlte Betrag stimmt), Barausgleich bei onvista von 2013, acht justTRADE-Belege von 2020 als ein Text. Als PDF mit acht Seiten trennt die App letztere richtig. Bei allen dreien ist „Speichern“ bis zu 3 bis 5 Antworten gesperrt.
- **Eigene neue Belege:** 1.420 Nachbauten (Trade Republic, Scalable, comdirect, Commerzbank, ING, DKB, Consorsbank, Flatex, Erste Bank, Raiffeisen; mit und ohne Steuer, Erstattung, Teilausführung, Mischkurs, Dollar): **0 falsche Vorschläge, 0 still falsch**, außer 76 absichtlich zerstörten Fällen aus H4. Kein Fehlalarm „mehrere Belege“.

## Steuerseite, „laut Beleg“, Fragenzahl
- **Fremde Steuerseite:** nie zugeordnet (andere Kennung, ein Cent Abweichung, zwei Seiten: 114 von 114 fragen; Ausnahme siehe H4). Die Reihenfolge der Seiten ist egal. Die Steuerseite allein ergibt keine Buchung, sondern Fragen.
- **„Laut Beleg“:** steht nur bei gedrucktem Kurs; Ausnahme siehe H4. „Die Abrechnung nennt“ und „auf der Steuermitteilung“ ebenso nur, wenn es dasteht.
- **Fragen bei echten deutschen Belegen ab 2022:** ING-, Consorsbank- und Scalable-Käufe und -Verkäufe meist 0, Trade-Republic-Dividenden 13 von 20 ohne Frage, comdirect und Commerzbank Dividende 2, mit Steuerseite 0 bis 1. DKB fragt bei Käufen in Fremdwährung und Anleihen 2 bis 3. Fast alles gefragt wird weiter bei fremdsprachigen Belegen. Vertretbar.

## Oberfläche
- **Fragenblöcke:** Vorschlag übernehmen, selbst eintragen, „Keine …“, anderer Tag und Bestätigen wirken im echten Entwurf richtig; Mängel nur H1 und H2. Die Fußzeile nennt Fehlendes und zu Bestätigendes vollständig. Gespeichert wird erst, wenn nichts offen ist.
- **Unlesbares Foto:** nur im Speicher (`ErfassenView.swift:29`), weg bei neuem Foto, Handeingabe oder Schließen. In der App gibt es keinen Weg ins Netz, geschrieben wird nur die Ausfuhr-Datei. Es kostet keinen Gratis-Beleg.
- **Marker nach dem Speichern:** Teilverkauf „85 − 10 = 75 Stück“; erste Position „5 Stück“; ganz verkauft endet er unter der Summe; letzte Position verkauft: kein Marker, leeres Depot; Ausschüttung: Zettel mit Betrag, kein Band. Der Name bleibt auch ohne Bewegung stehen, kein Inhalt hängt an ihr.
- **Funktionen alt/neu:** Wege 5/5, Blätter 13/13, Eingaben 18/18, Teilen 1/1, Löschen 3/3, Rückfragen 6/6; Tasten 66/68, Menüs 3/4. Nichts entfallen. Datenmodell unverändert, alte Daten lesbar. Erstattete Steuer zählt bei Ausschüttungen jetzt richtig im Netto.

## Tests und Lauf
- Lauf 51995619615 selbst gelesen: grün, **210 Tests, 0 Fehler** (vorher 195, keiner entfallen, 15 neu). `Apps/Boerse` (`75c655b80`) und `Packages` (`c7631cc2e`) gleich dem Programmstand. Kern-Tests übersprungen (Kern unverändert). Die zwei geänderten alten Erwartungen sind strenger, der umgeschriebene Band-Test passt zur neuen Lage. `check_strings.py`: Übersetzungen OK.
- **Nur am iPhone prüfbar:** Kamera, echte Fotos (alle Muster sind PDF-Texte), Bewegungen, VoiceOver, Kauf.

## Design Runde 12 (Mittel 9/9/9/8/8)

### Prüfer 1
Gesehen: Blatt + 36 Einzelbilder (hell, dunkel, 320 pt, größte Schrift, FR). Dateinamen ohne Vorsatz „Boerse-“.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- Leicht 9: weiß, feine Linien, eine große Zahl, ein Hauptknopf (3c-depotwert, 4-erfassen).
- Menschlich 9: das Textmarker-Band erklärt, statt zu schmücken; kaum Kästen, keine Symbolkreise.
- Eigenständig 9: Band vom Beleg zur Zahl und Papierstapel hat keine andere App auf den Vergleichsblättern.
- Klarheit 8: 4c-pruefen-nachfrage zeigt zwei Lücken mit fünf Aktionen zugleich; das Band führt zu „fehlt“, obwohl ein Datum gelesen wurde.
- Handwerk 8: 10-pruefen-groesste-schrift schneidet „übernehmen“ im Knopf ab; 5-ausschuettungen-ohne-plus lässt „netto erhalten“ ohne Zahl stehen; Zahlenspalte springt zwischen 4b-pruefen und 4c-pruefen-gebuehr-offen.

#### Aufgaben nach Wirkung
**Boerse-D1 · 4c-pruefen-nachfrage, 12-320-pruefen-nachfrage, 9-fr-pruefen-nachfrage** – Zwei Rückfragen offen, fünf Aktionen, „fehlt“ widerspricht „Gelesen: 20.11.2026“.
Lösung: immer nur EINE Rückfrage öffnen. Zeile „Handelstag“ rechts „prüfen“ (#A3195B, 16 pt) statt „fehlt“; darunter 15 pt #0F1A1C: „Auf dem Beleg steht nur die Valuta: 20.11.2026.“ Ein Umrissknopf 48 pt „Anderes Datum wählen“, darunter Textknopf „20.11.2026 übernehmen“ (Trefffläche 44 pt). „Gebühren“ bleibt eine Zeile mit „fehlt“ und öffnet sich erst nach der ersten Antwort; das Band wandert mit.
Abnahme: ein einziger Umrissknopf im Bild, kein „fehlt“ neben einem gelesenen Wert, bei 320 pt alle Aktionen der offenen Frage über „Speichern“ sichtbar.

**Boerse-D2 · 4b-pruefen, 4b-pruefen-dunkel, 4c-pruefen-zwei-summen (Markenzeichen)** – Die Rechnung endet beim Kurswert; der Betrag, den man vom Konto kennt (632,00 €), fehlt. Der stärkste Beweis „alles richtig gelesen“ bleibt ungenutzt.
Lösung: das Band wird zur Rechenprobe. Statt der einen Formelzeile zwei Zeilen 17 pt, rechtsbündig auf der Zahlenspalte: „5 × 126,10 € = 630,50 €“, „+ 1,50 € Gebühren“. Darunter 28 pt dünn „632,00 €“, Marker #CFE7F1 (dunkel #1B4B55), links „Wie auf dem Beleg“ 15 pt mit Haken #00596B. Beim Öffnen zieht das Band einmal in 0,6 s vom „Ausmachenden Betrag“ im Belegausschnitt dorthin; danach springt es wie bisher zur angetippten Zeile. Bei Abweichung kein Marker, sondern „1,00 € Unterschied zum Beleg“ in #A3195B. Bei „Bewegung reduzieren“ steht das Band sofort.
Abnahme: Endbetrag steht groß unter der Liste, Band verbindet ihn mit derselben Zahl auf dem Beleg.

**Boerse-D3 · 10-pruefen-groesste-schrift, 10-pruefen-sicher-groesste-schrift** – Knopf „126,10 € übernehmen“ wird vom Ausblenden über „Speichern“ zerschnitten, ebenso die Zeile „Kurswert“; das Band endet im Nichts.
Lösung: ab Bedienungshilfen-Größen scrollt die Fußleiste (Hinweis + „Speichern“) als letztes Element mit statt festzustehen; nur eine Rückfrage offen (D1), Knopftext „Übernehmen“, der Wert steht darüber in der Rechenzeile „630,50 € ÷ 5 = 126,10 €“.
Abnahme: kein Knopftext halb ausgeblendet, jeder Knopf einzeilig.

**Boerse-D4 · 5-ausschuettungen-ohne-plus** – Beim Rollen wandert „479,95 €“ klein in die Kopfzeile, „netto erhalten · 7 Gutschriften“ bleibt verwaist zurück.
Lösung: große Zahl und Unterzeile als ein Block wegrollen; „479,95 €“ (15 pt, #44565B) erscheint erst in der Kopfzeile, wenn auch die Unterzeile verschwunden ist.
Abnahme: in keinem Rollzustand steht „netto erhalten“ ohne Zahl direkt darüber.

**Boerse-D5 · 4b-pruefen gegen 4c-pruefen-gebuehr-offen** – Mit Band endet die Zahlenspalte rund 33 pt weiter links als ohne; Belegrahmen und „Verwerfen“ springen mit und fluchten nicht mit dem Knopf „Speichern“.
Lösung: eine feste Aufteilung für beide Zustände: Belegrahmen und Zahlenspalte immer wie in 4b-pruefen, rechts 33 pt Bahn für das Band freihalten; „Verwerfen“ bündig zum rechten Rand von „Speichern“.
Abnahme: beide Bilder übereinandergelegt, Zahlen stehen auf derselben rechten Kante.

### Prüfer 2
Geprüft: Blatt, 55 Einzelbilder (320er-iPhone, dunkel, größte Schrift, FR/PL), Vergleich start-1/start-2. Die grauen Seitenstreifen der 320er-Bilder sind als Testrahmen gewertet, nicht als Mangel.

| Note | Wert | Begründung |
|---|---|---|
| leicht/modern | 9 | Weiß, feine Linien, eine Farbe, ein Hauptknopf; Einstellungen als ruhige Liste statt Kartenstapel. |
| menschlich statt KI | 9 | Echte Belegzeilen, sichtbare Rechnung „5 × 126,10 €“, knappe Sätze, keine Symbolkästchen. |
| eigenständig | 9 | Das Textmarker-Band vom Beleg zur Zahl hat keine andere App auf den Vergleichsblättern und es erklärt etwas. |
| Klarheit | 9 | „Stimmt das so?“ mit Quelle, fehlendem Wert und Vorschlag ist sofort verständlich. |
| Handwerk | 8 | Größte Schrift: Band und Zeile „Kurswert“ laufen halb verblasst in den Speichern-Knopf (10-pruefen-sicher-groesste-schrift). Nach dem Speichern klebt das Band fast am Bildschirmrand und übermalt die Kartenrahmen (3-depot-nach-speichern). |

#### Aufgaben nach Wirkung
**Boerse-D1 · 10-pruefen-sicher-groesste-schrift, 10-pruefen-groesste-schrift**
Stört: Das Band endet in einer zerschnittenen Zeile „Kurswert 630,50 €“, auch „126,10 € übernehmen“ ist halb weg. Die markierte Zahl ist nicht lesbar, während „Speichern“ schon aktiv ist.
Lösung: Nur bei Bedienungshilfen-Schriftgrößen die markierte Zeile als erste direkt 16 pt unter den Belegausschnitt setzen, danach Wertpapier, Handelstag, Stück, Kurs, Gebühren. Unterzeile „Kauf · Zahl antippen …“ auf „Kauf“ kürzen. Verblassung über der Fußleiste entfernen, dafür Trennlinie 1 pt #DCE5E9 (dunkel #2A3238) wie auf der Bezahlseite.
Abnahme: Beleg, Band und „Kurswert 630,50 €“ vollständig ohne Rollen sichtbar; kein halb verblasster Text.

**Boerse-D2 · 3-depot-nach-speichern, -dunkel, 12-320-, 10-depot-nach-speichern-groesste-schrift**
Stört: Das Band ragt über die Karten hinaus bis rund 4 pt an den Bildschirmrand, die Kartenrahmen schneiden sichtbar durch die Farbe. Auf 1-begruessung und 4b-pruefen endet es sauber am Seitenrand.
Lösung: Aufbau wie 2-startplan: beide Karten rechts um 33 pt schmaler (320er und größte Schrift 20 pt), Band außen genau am rechten Seitenrand (20 pt), Bandbreite 14 pt. Rahmenlinie an den beiden Durchtrittsstellen aussparen. Beim Verschwinden des Bandes wachsen die Karten in 0,25 s auf volle Breite.
Abnahme: 20 pt Weiß rechts vom Band, keine Linie im Band, Betrag und Pfeil nicht umbrochen.

**Boerse-D3 · 4-erfassen-liest(-dunkel), 12-320-erfassen-liest – Markenzeichen**
Stört: Der wichtigste Moment der App ist ein kleiner Beleg, ein Wartesatz und darunter fast die halbe Seite leer.
Lösung: Das Textmarker-Band beim Lesen arbeiten lassen. Unter dem Beleg vier Zeilen (Handelstag, Stück, Kurs, Kurswert, je 44 pt, Text 17 pt). Sobald eine Zeile wirklich erkannt ist, springt der Marker (#CFE7F1, dunkel #1B4B57) auf dem Beleg dorthin, das Band läuft rechts herunter und der Wert erscheint; je 0,35 s, leichte Vibration. Offene Zeilen: Strich 48 × 2 pt #DCE5E9. Der Datenschutz-Absatz entfällt hier, er steht schon auf 4-erfassen. Bei „Bewegung reduzieren“ nur einblenden.
Abnahme: Bild mitten im Lesen zeigt zwei gefüllte und zwei offene Zeilen, genau ein Band, keine Textwüste.

**Boerse-D4 · 10-begruessung-, 10-pruefen-, 10-startplan-groesste-schrift, bezahlseite-groesste-schrift**
Stört: Der feste Hauptknopf und die Hinweise darüber bleiben klein (rund 18 und 15 pt), während „Noch einmal fotografieren“ mitwächst. Gerade die Pflichtinfo zum Speichern oder Preis ist am kleinsten.
Lösung: Knopftext bis 26 pt mitwachsen lassen, höchstens zwei Zeilen, Knopf mindestens 64 pt hoch; Hinweise und Abbuchungstext auf 20 pt. Auf der Bezahlseite „Wiederherstellen · Bedingungen · Datenschutz“ ans Ende des rollenden Inhalts, damit die Fußleiste nicht wächst.
Abnahme: Knopf und Hinweis sichtbar größer als bei Normalschrift, nichts abgeschnitten.

### Prüfer 3
Geprüft: 44 Einzelbilder in Nutzerreihenfolge (hell, dunkel, 320, kleines iPhone, größte Schrift, EN/FR/PL), danach das Blatt. Maße in pt, Bildbreite etwa 414.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- Leicht 9: weißer Grund, ein Hauptknopf, feine Linien, große ruhige Zahl (`3-depot`, `8-bezahlseite`).
- Menschlich 9: Belegzeile, Rechnung und Erklärung hängen sichtbar zusammen; keine Schmucksymbole.
- Eigenständig 9: Der Textmarker vom Beleg zum Ergebnis (`1-begruessung`, `4b-pruefen`, `3e-position`) gehört keiner anderen App des Hauses.
- Klarheit 8: `4c-pruefen-nachfrage` meldet „fehlt“, obwohl das Datum gelesen wurde, und bietet fünf Aktionen vor dem gesperrten Speichern. `5-ausschuettungen` sagt oben „netto erhalten“, unten steht dieselbe Zahl „Vor Steuern“.
- Handwerk 8: In `3-depot-nach-speichern` läuft der Marker über den Kartenrand bis 4 pt an die Bildschirmkante. In `4c-pruefen-gebuehr-offen-dunkel` blendet ein reinweißer Beleg. In `10-pruefen-groesste-schrift` ist der Vorschlagsknopf halb verdeckt.

#### Aufgaben nach Wirkung
- **Boerse-D1 · `4c-pruefen-nachfrage`, `11-…`, `12-320-…`, `9-fr-…`: Rückfrage vereinfachen.** Stört: „fehlt“ widerspricht „Gelesen: 20.11.2026“; der gelesene Wert ist nur ein kleiner Link; zwei Rückfragen stehen gleichzeitig offen.
Lösung: Immer nur eine Rückfrage öffnen, die nächste erst nach der Antwort. Rechts statt „fehlt“ den Wert „20.11.2026?“ in #A3004F, 17 pt. Darunter eine Zeile, 15 pt, #44545A: „Auf dem Beleg steht Valuta. Ist das auch der Handelstag?“ Dann nebeneinander zwei Umrissknöpfe, je 48 pt hoch, Abstand 12: „Ja, übernehmen“ und „Anderes Datum“; ab großer Schrift untereinander. Der Link „20.11.2026 übernehmen“ entfällt. Gebühren stehen bis dahin als normale Zeile mit „offen“. Über Speichern: „Noch 2 Angaben prüfen“.
Abnahme: Eine offene Frage, genau zwei Antworten, kein „fehlt“ neben einem gelesenen Wert; auf 320 ist beides ohne Rollen vollständig sichtbar.
- **Boerse-D2 · `5-ausschuettungen`: Markenzeichen in die Erträge bringen (außergewöhnlich).** Stört: Hier fehlt der Marker ganz; woraus die 365 € im Juli bestehen, muss man selbst zusammensuchen.
Lösung: Diagramm und Liste enden rechts bei x = 360. Der gewählte Monat (Start: stärkster) bekommt den Marker #CFE7F1 (dunkel #1A4A52): ab „365 €“ über dem Balken waagerecht nach rechts, 14 pt breit bei x = 379–393 nach unten, Ecken 12 pt, dann als eine Fläche hinter den drei Juli-Zeilen (28.7., 24.7., 16.7.). Tippen auf einen anderen Balken zieht den Marker in 0,35 s um; bei „Bewegung reduzieren“ ohne Bewegung. Größte Schrift: nur Balkenwert und Zeilen markieren, keine Verbindung.
Abnahme: Ein durchgehender Marker verbindet „365 €“ mit genau 80,00 + 54,40 + 231,00 €; er berührt keinen anderen Balken und keinen Text.
- **Boerse-D3 · `3-depot-nach-speichern`, `3a-ein-beleg-nach-speichern`, `12-320-depot-nach-speichern`: Marker sauber führen.** Stört: Er schneidet beide Kartenränder und klebt fast an der Bildschirmkante, anders als in `2-startplan`.
Lösung: Solange die Verbindung sichtbar ist, beide Karten rechts bei x = 360 enden lassen, Steg 14 pt breit bei x = 379–393 wie im Startplan. Beim Ausblenden Karten in 0,3 s auf volle Breite. Auf 320 Steg 10 pt und 16 pt Randabstand.
Abnahme: Rechts vom Marker mindestens 16 pt frei; der Steg liegt vollständig außerhalb der Karten.
- **Boerse-D4 · `5-ausschuettungen`, `5-ausschuettungen-unten`: Netto und vor Steuern trennen.** Stört: 479,95 € heißt erst „netto erhalten“, dann „Vor Steuern“.
Lösung: Kopfzeile bei Abzug 0: „erhalten · 7 Gutschriften · keine Steuer abgezogen“. Kennzahl umbenennen in „Letzte 12 Monate, vor Steuern“; Fußnote kürzen auf „Berechnet aus Ihren Gutschriften. Keine Empfehlung.“ Bei Abzug > 0 oben „netto erhalten“ behalten.
Abnahme: Neben jeder Summe steht, ob sie vor oder nach Steuern gilt; die Fußnote ist höchstens zwei Zeilen lang.
- **Boerse-D5 · `4c-pruefen-gebuehr-offen-dunkel`: Beleg im Dunkeln abdunkeln.** Stört: Die weiße Fläche ist das Hellste im Bild und überstrahlt die eigentliche Frage.
Lösung: Belegausschnitt dunkel als Fläche #1A1F26, Rand #3A4650 1 pt, Schrift #E6ECEF. Das helle Original bleibt hinter Antippen in `4b-ganzer-beleg`.
Abnahme: Kein reines Weiß als Fläche; „Gebühren“ und der Vorschlagsknopf fallen zuerst auf.
- **Boerse-D6 · `10-pruefen-groesste-schrift`: Vorschlagsknopf freistellen.** Stört: „126,10 € übernehmen“ verschwindet halb unter dem festen Fuß.
Lösung: Ab größter Schrift Fuß und Speichern mitrollen lassen, solange Angaben fehlen; Kopfhinweis auf „Zahl antippen zum Ändern“ kürzen. Fest wird der Knopf erst, wenn alles geklärt ist.
Abnahme: Beim Öffnen sind Frage und Antwortknopf der ersten Rückfrage ganz lesbar; kein Knopftext liegt im Ausblendbereich.

# Boerse (Belego) – Lauf 13, 27.12., Funktion
Programmstand `55469c333` gegen `89369d147` (Lauf 12). Pfade ab `Apps/Boerse/Sources/`, V = `Views/`, L = `DokumentLeser.swift`. Leser, Zahleneingabe und Prüfseite (`Entwurf`) unverändert unter Linux übersetzt und ausgeführt; am iPhone nichts bedient, Fotos noch nicht gesehen.

**Urteil: NICHT BESTANDEN, nur wegen J1** (0 schwer, 1 mittel, 3 klein). H1 bis H3 sind behoben, H4 auch, aber die Behebung von H4 hat J1 ausgelöst. Kein gelesener Betrag ist schlechter geworden.

## Offene Punkte
**J1, mittel, neu: Umgerechneter Betrag ohne Hinweis auf die Fremdwährung.**
- Ablauf: Dividende in Dollar, bei der auch die Summe in Dollar dasteht. Die App rechnet richtig um (flatex: 25,50 USD zu 1,1348 = 22,47 €) und fragt nach dem Betrag: „Nicht sicher gelesen. Bitte mit dem Beleg vergleichen.“ Auf dem Beleg stehen aber nur 25,50 USD; 22,47 € steht dort nirgends. Dass umgerechnet wurde, sagt die Seite nicht mehr. In Lauf 12 stand hier „Beleg in USD. Umrechnung laut Beleg: 1 EUR = 1,1348 USD“.
- Folge: Wer wie verlangt vergleicht und 25,50 einträgt, speichert 25,50 € statt 22,47 €. Es kommt keine Warnung, „Speichern“ ist frei (nachgestellt, ebenso Baader 3,75 statt 3,43 und flatexDEGIRO 244,80 statt 227,78).
- Ursache: L`:629-634` zeigt den Kurs nicht mehr, wenn nur umgerechnete Beträge ihn stützen. V`PruefBlatt.swift:669-676` nennt die Fremdwährung ohne diesen Kurs nur, wenn ein Betragsfeld leer ist. Hier ist es gefüllt.
- Häufigkeit: 14 von 595 Musterbelegen mit Fremdwährung (Baader/Smartbroker+, flatex, DAB, Swissquote, Schoellerbank, Postbank) verlieren den Hinweis ganz, 9 weitere zeigen statt des Kurses „nicht sicher gelesen“. Bei allen 23 waren die Werte in Lauf 12 dieselben.
- **Lösung:** Ist ein offener Betrag umgerechnet, immer sagen, woher er kommt: „Beleg in USD. Umgerechnet mit dem Kurs auf dem Beleg.“ Dafür in `pruefungen` einen dritten Zweig ergänzen (`nenntKurs`, kein leeres Feld) und in `warum` für Felder aus `erkannt.umgerechnet` nicht „mit dem Beleg vergleichen“ schreiben. Die Richtung muss dafür nicht behauptet werden, H4 bleibt behoben.
- **Test:** Dividendenbeleg nur in USD mit Devisenkurs: Betrag gefüllt und offen, dann ist der Hinweistext nicht leer und nennt USD. Der vorhandene `testConvertedAmountDoesNotProveTheRate` prüft nur den Fall mit leerem Feld.

**J2, klein, neu: „Stimmt so“ bei Abzügen, die nachweislich nicht zur Summe passen.**
- Ablauf: DKB-Verkauf, auf dem „Abwicklungskosten Börse 0,06“ steht. Die App liest 13,22 € Gebühren (richtig 13,28) und fragt „13,22 €?“ mit „Stimmt so“, danach die Steuer. Erst nach beiden Antworten kommt „ergibt 2.051,08 €, der Beleg nennt 2.051,02 €“. Speichern geht trotzdem. In Lauf 12 blieb das Feld leer und musste eingetragen werden.
- Bei Käufen widersprechen sich Zeile und Taste: Raiffeisen zeigt „18,47 €?“ und darunter „49,34 € übernehmen“ (richtig ist 49,34).
- Zahlen: 14 Verkäufe und Ausschüttungen, 12 Käufe unter 2.882 Musterbelegen. Klein, weil die Warnung am Ende stehen bleibt.
- **Lösung:** Gehen die gelesenen Abzüge zusammen nicht auf (`abgleich` mit den fraglichen Werten), den Grund sofort nennen („Mit 13,22 € fehlen 0,06 € zur Summe“) und bei Käufen mit Vorschlag den fraglichen Wert nicht in der Zeile zeigen. „Abwicklungskosten“ in `gebuehrWoerter` (L`:1213-1218`) aufnehmen.
- **Test:** DKB-Verkauf mit dieser Zeile: Gebühren 13,28, nichts offen. Kauf mit zwei Gebühren, eine unbekannt: `vorschlag` und `fraglich` nie zugleich.

**J3, klein, sehr selten: „Keine Steuern“ ohne Wirkung, wenn schon 0,00 dasteht.** `setze` bricht bei gleichem Text ab (V`ErfassenView.swift:1003`), das Feld bleibt offen. Weg: „Ändern“, dann „Keine Steuern“. 2 von 2.882 Belegen (Quirin, VBank, Quellensteuer). „Stimmt so“ hilft. **Lösung:** In `keine` das Feld auch bei gleichem Text bestätigen. **Test:** Quellensteuer 0,00 gelesen und offen, `keine(.quellensteuer)`, danach nicht mehr offen.

**J4, klein: Falscher Satz bei nicht passender Steuerseite.** Steht „vor Steuern“ nicht lesbar da, zählt die eingetragene Steuer richtig nicht mit. Passt dann die Gebühr nicht, heißt es trotzdem „Mit Gebühren und Steuern ergibt das …“, weil V`PruefBlatt.swift:665` nach `vorSteuern` statt nach `steuerDanach` fragt. Nur im Quelltext gelesen. **Lösung:** nach `steuerDanach` entscheiden.

## Offene Punkte aus Lauf 12
| ID | Ergebnis | Beleg |
|---|---|---|
| H1 falsche Warnung nach richtiger Steuer | bestanden | V`ErfassenView.swift:870-884`; `testEnteredTaxDoesNotContradictATotalBeforeTax`. An allen Musterbelegen mit Summe vor Steuern in 23 Kombinationen aus Sprache und Region 1.234,56 eingetippt: 0 falsche Warnungen, „Nach Steuern“ 1.104-mal richtig gerechnet |
| H2 Erstattung zurücknehmen | bestanden | V`ErfassenView.swift:1098`, V`PruefBlatt.swift:347`; `testRefundCanBeTakenBack`; ohne Eingabe bleibt nichts zurück |
| H3 „Abwicklungspauschale“ | bestanden | L`:1218`; drei echte Trade-Republic-Belege (`Kauf22`, `Verkauf15`, `Verkauf16`) lesen jetzt 1,00 €, beide Verkäufe ohne Frage. Eingetragene Gebühr holt die Steuer zurück, falsche nimmt sie wieder weg (`testEnteredFeeBringsTheTaxBack` und Musterbelege) |
| H4 Steuerseite passt nicht | bestanden | L`:578-583`; `testBrokenTaxPageAloneAsksForTheTax`. Kein Musterbeleg fragt dadurch zusätzlich |
| H4 Umrechnung verkehrt herum | bestanden, Nebenwirkung J1 | L`:627-635`; `testConvertedAmountDoesNotProveTheRate` |

## Beträge, Rückfragen, Rechnung bis zur Summe
- **Alt gegen neu an 2.882 öffentlichen Musterbelegen, je mit Euro und Franken:** Stück, Kurs, Betrag, Gebühren, Steuern und Tag gleich, außer 5 Trade-Republic-Belegen mit der neuen Gebühr (alle besser). Keine neue Frage, zwei Belege mehr ohne Frage. Ob jeder Wert stimmt, war hier nicht neu zu messen; das steht in Lauf 12.
- **Rückfragen (bestanden bis auf J1):** Jeden Beleg in 23 Kombinationen durchgespielt: 8 Sprachen, dazu de_CH, de_AT, fr_CH, it_CH, en_CH und Mischungen wie App Deutsch mit Schweizer Tastatur. Antippen und Verlassen ändert nichts. „Stimmt so“ übernimmt über 6.500-mal genau den gelesenen Wert mit richtigem Vorzeichen, kein anderes Feld ändert sich, keine Frage hängt fest.
- **Hin und zurück (bestanden):** Rund 20.500 fertige Buchungen gespeichert, zum Korrigieren geöffnet, jedes Feld angetippt: 0 Abweichungen.
- **„Rechnung führt bis zur Summe des Belegs“ (bestanden):** V`ErfassenView.swift:1201-1215`; 7.751-mal gebildet, endet immer mit der Summe des Belegs, auch mit Quellensteuer und Steuergutschrift. Sie fehlt richtig, wenn es nicht aufgeht, umgerechnet ist oder noch etwas offen ist. `testSumLineEndsWithTheAmountOnTheSlip`.
- **Verlorene Funktionen:** keine Eingabe entfallen. „Keine Gebühren/Steuern“ und „Erstattung“ stehen bei gelesenen Werten jetzt erst nach „Ändern“. Verloren ist nur der Hinweis aus J1.
- **Hinweis:** Bei 365 Musterbelegen ist der gelesene Tag womöglich die Valuta. „Das kann die Valuta sein. Der Handelstag liegt meist davor.“ steht vor der Antwort; das genügt.

## Tests und Lauf
- CI 52118081447 selbst gelesen: grün, **221 Tests, 0 Fehler**, keine übersprungen (vorher 210; keiner entfallen, 11 neu). `Apps/Boerse` (`1c423540d`) und `Packages` (`c7631cc2e`) auf `5ebffa04f` gleich dem Programmstand. Kern-Tests übersprungen, Kern unverändert.
- **`testAmountsMoveBelowTheNamesOnlyWhenNeeded` nicht abgeschwächt:** Alle alten Erwartungen stehen noch da, drei sind dazugekommen. Geändert wurde die App: Sie misst mit den Ziffern, die wirklich dastehen, Lücke und Pfeilabstand sind neben dem Band enger (V`DepotView.swift:257-275`). Der Spielraum ist knapp: rechnerisch 267,4 von 268 Punkten. `testStripBandCoversNoNumber` ist an die neue Lage angepasst und prüft jetzt zwei Breiten.
- Texte: 8 Sprachen je 429, Platzhalter gleich, `check_strings.py` „Übersetzungen OK“.

## Wartet auf Fotos (Lauf 52118204789)
- Schmales iPhone nach dem Speichern: Bleibt „10.914,00 €“ neben „Vanguard FTSE“ in einer Zeile?
- Größte Schrift: Frage und Antworttasten beim Öffnen ganz zu sehen, Fuß rollt mit.
- Zwei Tasten nebeneinander in allen 8 Sprachen; Belegausschnitt im Dunkeln lesbar; Rechnung und Summenzeile ohne Umbruch mitten in einer Zahl.
- Nur am iPhone: Kamera, echte Fotos, Bewegungen, VoiceOver, Kauf.

# Boerse (Belego) – Lauf 14, 27.12., Funktion
Programmstand `688833bc2` gegen `55469c333` (Lauf 13). Pfade ab `Apps/Boerse/Sources/`, V = `Views/`, L = `DokumentLeser.swift`. Leser, Zahleneingabe und Prüfseite (`Entwurf`) unverändert unter Linux übersetzt und an 2.882 öffentlichen Musterbelegen ausgeführt; am iPhone nichts bedient.

**Urteil: NICHT BESTANDEN, nur wegen K1** (0 schwer, 1 mittel, 1 klein). J1 bis J4 sind behoben, kein gelesener Betrag ist schlechter geworden. K1 ist älter als diese Runde: In Lauf 13 kamen dieselben Beträge heraus, der Fehler wurde dort übersehen.

## Offene Punkte
**K1, mittel, alt: Es wird mit einem Kurs umgerechnet, der zu einem anderen Währungspaar gehört.**
- Ablauf Schweiz: Land Schweiz eingestellt, Dividendenbeleg einer deutschen Bank mit „EUR/USD 1,09095“, „Bruttobetrag EUR 15,67“, „Quellensteuer EUR 2,36“. Einen Franken-Kurs nennt der Beleg nicht. Die App teilt die Euro durch den Dollarkurs und zeigt 14,36 CHF und 2,16 CHF. Gefragt wird nur nach dem Betrag, mit „Nicht sicher gelesen. Bitte mit dem Beleg vergleichen.“ Dass umgerechnet wurde, steht nirgends (hier lebt J1 weiter). „Stimmt so“ speichert 14,36, ohne Warnung. Wer den Betrag berichtigt, behält die falsche Quellensteuer.
- Ablauf Deutschland: Swissquote-Beleg „13.52 USD“, „Wechselkurs USD / CHF : 0.94242“. Die App zeigt 14,35 € und sagt „Umgerechnet: 13,52 USD ÷ 0,94242 = 14,35 €. Bitte 13,52 USD und den Kurs 0,94242 mit dem Beleg vergleichen.“ Beides steht so da, also bestätigt man eine falsche Zahl. Der neue Satz macht den Fehler glaubwürdiger.
- Häufigkeit: Land Schweiz 151 der 2.882 Musterbelege, fast alle von deutschen Banken (Baader, flatex, DKB, comdirect, Targobank). Bei `targobank/Dividende09` fehlt sogar die Frage nach dem Betrag, und die App behauptet „1 CHF = 1,3324 USD“; auf dem Beleg steht „USD zu EUR“. Land Deutschland 6 Belege (alle Swissquote).
- Ursache: L`:476` sucht den Kurs nur für die erste fremde Währung, L`:515` wendet ihn mit `{ _ in kursDevise }` auf jede an. `Devisenkurs.swift:47-54` nimmt jede Zeile mit „Devisen“ oder „Wechselkurs“, auch wenn sie ein anderes Paar nennt.
- **Lösung:** Nennt die Zeile zwei Währungen und ist die Heimatwährung nicht dabei, gilt der Kurs nicht. In der `Umrechnung` nur dann einen Kurs liefern, wenn der Code gleich `gedruckt.fremd` ist, sonst `nil`. Dann bleiben die Felder leer, und es kommt der vorhandene Satz „Beleg in EUR ohne Umrechnungskurs. Bitte die Beträge in CHF eintragen.“ Belege ohne Währungspaar in der Kurszeile weiter wie bisher.
- **Test:** beide Belege von oben: `heim: "CHF"` mit EUR/USD-Kurs und `heim: "EUR"` mit USD/CHF-Kurs. Betrag, Kurs, Quellensteuer leer, `brauchtUmrechnung` wahr, `gedruckterKurs` nil. Gegenprobe: dieselben Belege mit passender Heimatwährung wie heute (15,67 € und 12,74 CHF).

**K2, klein, neu: Die Warnung vor Dollar-Beträgen verlangt den genauen Cent.** Steht der Bruttobetrag da, wird aber nicht als solcher erkannt, vergleicht die App mit Stück × Betrag je Stück. `FlatExDegiroDividende09`: gedruckt 231,71 CHF, gerechnet 231,72. Wer 231,71 als Euro einträgt (richtig 241,98), bekommt keine Warnung. Ebenso zwei comdirect-Käufe, bei denen das Feld leer ist (`KaufMitSteuerbehandlung07`, `08`). Klein, weil Rückfrage oder Hinweis die Fremdwährung vorher nennt. V`ErfassenView.swift:929-935`. **Lösung:** „Bruttoausschüttung“ als Bruttobetrag kennen und beim gerechneten Betrag 0,5 Promille, mindestens 2 Cent Abstand zulassen. **Test:** 117,82 × 1,9667 CHF, eingetragen 231,71: Warnung.

## Offene Punkte aus Lauf 13
| ID | Ergebnis | Beleg |
|---|---|---|
| J1 Umrechnung ohne Hinweis | bestanden für Land Deutschland und Österreich; für die Schweiz Rest in K1 | V`PruefBlatt.swift:280`, `:679-682`, V`ErfassenView.swift:895-920`; `testConvertedAmountSaysWhereItComesFrom`, `testForeignNumberIsNotTakenForEuros`. In Euro nennt jeder umgerechnete, offene Betrag aus Kauf, Verkauf und Ausschüttung seine Herkunft. flatex 25,50, Baader 3,75 und Schoellerbank 293.616,00 warnen jetzt. 244,80 aus Lauf 13 war mein Schreibfehler, auf dem Beleg steht 244,72; das warnt |
| J2 Abzüge passen nicht zur Summe | bestanden | L`:1235`, V`ErfassenView.swift:883-891`, `:1011`; `testSettlementCostsAreFees`, `testQuestionNamesTheContradiction`, `testSuggestionAndReadValueNeverContradict`. Zwei verschiedene Zahlen in Zeile und Taste: 12 Käufe vorher, jetzt 0. Die Rückfrage widerspricht nie einer Rechnung, die aufgeht |
| J3 „Keine Steuern“ bei 0,00 | bestanden | V`ErfassenView.swift:1081`; Quirin und VBank wirken jetzt; `testNoTaxConfirmsAZeroThatIsAlreadyThere` |
| J4 falscher Satz | bestanden | V`ErfassenView.swift:880`, V`PruefBlatt.swift:667`; `testSentenceMatchesWhatWasCounted` |

## Beträge, Kurs, Rückfragen, Rechnung bis zur Summe
- **Alt gegen neu:** In Euro genau die 5 genannten Belege anders, in Franken 3 davon. Von Hand nachgerechnet:
  - `dkb/Verkauf06`: 10,00 + 0,06 + 1,55 + 1,67 = 13,28 Gebühren, 20,70 Steuern, 2.085,00 − 13,28 − 20,70 = 2.051,02. Richtig, keine Frage mehr.
  - `dab/Verkauf02`: 13,11 USD ÷ 1,162765 = 11,27, 4.476,39 − 11,27 = 4.465,12, dazu 90,09 Steuer zurück = 4.555,21. Richtig.
  - `dab/Verkauf03`: 36,32 USD ÷ 1,162905 = 31,23, 4.478,44 − 31,23 = 4.447,21, dazu 98,08 = 4.545,29. Richtig.
  - `traderepublic/ipo01`: Gebühr 1,00, 129,32 + 1,00 = 130,32. Richtig; Art und Tag werden weiter gefragt. Im Land Schweiz werden daraus 0,01 CHF (K1).
  - `postbank/Kauf01`: zwei Abrechnungen in einer Datei, 59,61 mischt beide. Das Feld bleibt leer und wird gefragt, wie vorher.
- **Kursrichtung:** 773 angezeigte Umrechnungen nachgerechnet, alle stimmen (einmal 1 Cent durch die gekürzt gezeigte Stückzahl). Rechnung und genannter Kurs widersprechen sich nie in der Richtung.
- **Warnungen bei richtigen Belegen:** keine beim Öffnen und keine, wenn der gelesene richtige Wert neu getippt wird, in 13 Kombinationen aus Sprache und Region mit Euro und Franken. Rund 2.200 gedruckte Heimatbeträge ins Betragsfeld getippt: keine falsche Warnung.
- **Rückfragen, hin und zurück:** 8 Sprachen, de_CH, de_AT, fr_CH und Mischungen (23 Kombinationen): rund 20.500 fertige Buchungen gespeichert und wieder geöffnet, 0 Abweichungen. „Stimmt so“ übernahm rund 5.500-mal genau den gelesenen Wert, kein anderes Feld änderte sich.
- **Rechnung bis zur Summe:** 8.096-mal gebildet, endet immer mit der Summe des Belegs.
- **Verlorene Funktionen:** keine.
- **Warnung über „Speichern“ (nur Quelltext, kein Foto, kein Test der Anzeige):** V`PruefBlatt.swift:788-795`. Normale Schrift: Sie steht im festen Fuß direkt über der Taste, ohne Zeilengrenze, Schrift dort begrenzt; auf 320 Punkten rechnerisch höchstens rund vier Zeilen. Während getippt wird, ist der ganze Fuß samt Taste weg. Größte Schriften: Fuß und Warnung rollen am Seitenende mit, der Text endet direkt über der Taste. Fehlt noch etwas, steht sie unter der Rechnung (`:672`). Es gibt keinen Weg zu „Speichern“, bei dem sie fehlt.

## Tests und Lauf
- CI 52151779747 selbst gelesen: grün, **230 Tests, 0 Fehler** (vorher 221; keiner entfallen, 9 neu). Das Protokoll zeigt nur das Ende mit rund 50 Testnamen; die neuen stehen nicht einzeln darin, aber 230 ist genau die Zahl der Tests im Quelltext. `Apps/Boerse` (`0b44a21ab`) und `Packages` (`c7631cc2e`) auf `44a4cbf6b` gleich dem Programmstand. Kern-Tests übersprungen, Kern unverändert.
- **Test mit „19,90“ nicht abgeschwächt:** Nur die Schreibweise der Eingabe folgt jetzt dem Gerät (`22a706f02`), alle Erwartungen sind gleich (4.406,10 und derselbe Satz). Alte Testdateien sind unverändert.
- `Resources/PrivacyInfo.xcprivacy`: C617.1 (Dateizeit) steht drin, dazu CA92.1.
- Texte: 8 Sprachen je 432, `check_strings.py` „Übersetzungen OK“.
- Fotos (`e1b6e10e9`): `4c-pruefen-dollar-offen` zeigt Rechnung und Kurs vollständig; auf dem 320er iPhone steht „10.914,00 €“ nach dem Speichern neben „Vanguard FTSE“.
- Nur am iPhone: Kamera, echte Fotos, Bewegungen, VoiceOver, Kauf, die Warnung über „Speichern“ im Bild.

# Boerse (Belego) – Lauf 15, 27.12., Funktion
Programmstand `ba90dc176` gegen `688833bc2` (Lauf 14). Pfade ab `Apps/Boerse/Sources/`, V = `Views/`. Leser, Zahleneingabe und Prüfseite (`Entwurf`) unverändert unter Linux übersetzt und an 2.882 öffentlichen Musterbelegen ausgeführt, jeweils mit Euro und Franken; am iPhone nichts bedient. Österreich rechnet im Leser wie Deutschland.

**Urteil: NICHT BESTANDEN, nur wegen M1** (0 schwer, 1 mittel, 3 klein). K1 ist für die gemeldeten Belege behoben, K2 bis auf zwei Belege. Der Lauf (CI 52169879073) ist inzwischen grün; die Fotos daraus sind nicht angesehen.

## Offene Punkte
**M1, mittel, neu (Folge der K1-Behebung): Eine falsche Stückzahl steht ohne Frage da.**
- Ablauf: Land Schweiz, flatex-Kauf in Euro mit „Ausgeführt : 29 St.  Kurswert : 751,68 EUR“. Die App zeigt als Stück 751,68, also den Euro-Kurswert. Gefragt wird nur nach Kurs, Betrag, Gebühren und Steuern. Trägt man den Betrag 699,06 CHF ein, schlägt der Hauptknopf als Kurs 0,93 vor (699,06 ÷ 751,68). Die Rechnung geht auf, keine Warnung, „Speichern“ ist frei: 751,68 statt 29 Stück im Depot. In Lauf 14 blieb das Feld leer und wurde gefragt.
- Wer zuerst den Kurs von Hand einträgt, wird danach nach der Stückzahl gefragt. Der Hauptknopf führt aber nicht dorthin.
- Häufigkeit: 20 der 2.882 Belege, nur mit Land Schweiz: 18 Käufe und Verkäufe von flatex/DEGIRO/FinTech Group (z. B. `FinTechKauf09`, `FlatExDegiroKauf04`, `FlatExVerkauf01`) sowie `baaderbank/Kauf31` (91086) und `Kauf37` (5521), beide Zahlen aus der ISIN. Bei Euro kein Fall.
- Ursache: V`ErfassenView.swift:831` lässt die Stückzahl gelten, sobald Kurs oder Betrag fehlt; `:895` fragt sie bei Kauf und Verkauf nur, wenn ein Kurs da ist. Beide fehlen jetzt, weil es keinen passenden Umrechnungskurs gibt.
- **Lösung:** Fehlt der Kurs nur mangels Umrechnung, die Stückzahl zurückhalten und fragen, außer Stück × Kurs geht in der gedruckten Währung auf.
- **Test:** „Ausgeführt : 20 St.  Kurswert : 500,00 EUR“, „Kurs : 25,000000 EUR“, `heim: "CHF"`: Stück leer, `offenePruefung` enthält `.stueck`; nach Betrag 465,00 kein Kursvorschlag, nicht speicherbar. Gegenprobe: 10 Stück × 100,00 USD = 1.000,00 USD bleibt ohne Frage.

**M2, klein, neu: Ein richtiger Kurs wird verworfen, wenn eine dritte Währung auf dem Beleg steht.** „Devisenkurs EURUSD 1,0850“ oder „Devisenkurs 1,0850“ und irgendwo „CHF“ (Kostenhinweis, Fondsname): Alle Beträge leer, dazu der falsche Satz „Beleg in USD ohne Umrechnungskurs“. Vorher 92,16 richtig. Mit „EUR/USD“ kein Problem. Nur an eigenen Belegen gezeigt, in den Mustern kein Fall; nichts wird falsch gespeichert. `Devisenkurs.swift`, letzte Bedingung in `devisenkurs`. **Lösung:** Nennt die Zeile das passende Paar, gilt der Kurs auch zusammengeschrieben. Ohne Paar den Satz ändern in „Umrechnungskurs unsicher“. **Test:** beide Zeilen mit „Hinweis Kosten in CHF“: die erste ergibt 92,16, die zweite nicht den Satz „ohne Umrechnungskurs“.

**K1-Rest, klein, alt: Zwei Kurse in einer Zeile.** „Devisenkurse EUR/CHF 0,9400 EUR/USD 1,0850“, Land Deutschland, Endbetrag in USD: Die App nimmt 0,94 und schlägt 106,38 € statt 92,17 € vor. Nach dem Betrag wird gefragt, mit „100,00 USD ÷ 0,94“. Steht der Endbetrag in Euro da, bleibt alles leer und wird gefragt. Umgekehrte Reihenfolge und zwei Zeilen sind richtig. Kein Muster enthält so eine Zeile. Ursache: `amPaar` nimmt bei gleich vielen Nachkommastellen die Zahl vor dem Paar. **Lösung:** Gehört die Zahl davor schon zu einem anderen Paar, die dahinter nehmen. **Test:** diese Zeile ergibt den Kurs 1,085.

**K2-Rest, klein, alt: `comdirect/KaufMitSteuerbehandlung07` und `08` warnen weiter nicht.** Wer 28.870,99 (USD) oder 42.720,00 (GBP) als Euro einträgt, bekommt keine Warnung. Beide waren in K2 genannt. Der Betrag steht in der Zeile „Summe“ und wird nicht als fremder Betrag erkannt. Klein, weil das Feld leer ist und der Hinweis die Fremdwährung nennt. **Lösung:** Beträge der Zeile „Summe St.“ zu den fremden Beträgen nehmen. **Test:** 42720 eingetragen: Warnung.

## Je Punkt
| Punkt | Ergebnis | Beleg |
|---|---|---|
| K1 falsches Währungspaar | gemeldete Fälle behoben, aber neuer Mangel M1 | `Devisenkurs.swift:31-73`, `DokumentLeser.swift:478-480`, `:519-521`; `testRateOfAnotherPairIsNeverUsed`, `testRateOfTheRightPairStillCounts`, `testUnmarkedNumberIsNotTakenAsHomeCurrency` |
| K2 Cent-genaue Warnung | bestanden bis auf den Rest oben | V`ErfassenView.swift:978-1006`; `testWarningAllowsForRounding`. 231,71 warnt, 241,97 nicht |
| E1 eine Frage zur Zeit | am Quelltext bestanden | V`PruefBlatt.swift:55-59`, `:210-305`, `:801-822`, V`ErfassenView.swift:1057-1070`, `:1353-1383`; `testEveryOpenFieldIsCountedUntilAnswered`, `testConfirmationNamesItsValue`, `testWarningStaysWhenNothingIsOpen` |
| E2 Band, E3 Zahl beim Rollen, E5 Begrüßung | am Quelltext bestanden | keine verlorene Funktion; `testTitleTakesOverOnlyWhenTheBigNumberIsGone` |
| E4 Lesemoment | am Quelltext bestanden | V`ErfassenView.swift:1386-1405`; `testOnlyRecognisedValuesAppearWhileReading` |
| J1 bis J4 aus Lauf 13 | gelten weiter | Durchlauf unten; die alten Tests dazu bestehen |

**K1 im Einzelnen**
- Alt gegen neu: Euro 90 Belege anders, Franken 613. Ohne jede Frage speicherbar: Euro 592 wie vorher, Franken 14 wie vorher.
- Euro: kein richtig gelesener Geldbetrag schlechter. 23 Belege, die Euro nie nennen, zeigen jetzt keine Euro mehr. `ZKB Dividende04` gab 99,14 USD vorher ohne Frage zum Betrag als Euro aus. `FlatExDegiroDividende09` ist jetzt genauer: 231,71 ÷ 0,9576 = 241,97.
- Franken: 176 Belege, die Franken nie nennen, zeigten falsche Franken, jetzt sind die Felder leer. Weitere 22 nennen Franken und sind jetzt leer; Stichproben (Baader `Dividende19`, Quirin `Kauf04`) waren Euro oder Dollar, also richtig.
- Eigene Belege: beide Richtungen, Kehrwert, „1 EUR = 1,0850 USD“, Pence, Dollarkonto und Kurs ohne Paar richtig; verkehrt beschriftet oder ohne Kurs: leer und gefragt.

**K2 im Einzelnen:** Gelesener richtiger Wert neu getippt: 0 falsche Warnungen in 13 Kombinationen aus Sprache und Region. Rund 2.170 gedruckte Heimatbeträge getippt: eine unnötige Warnung (`dkb/Dividende10`, 2,48 steht nur im Steuerteil, richtig ist 2,09).

**E1 im Einzelnen**
- Jede offene Angabe bleibt als Zeile sichtbar und lässt sich durch Tippen vorziehen; an allen Belegen geprüft, keine unerreichbar. „Speichern“ erscheint erst, wenn nichts mehr offen ist.
- 21.016-mal eine offene Angabe beantwortet und wieder geleert: immer wieder offen, nie speicherbar.
- 23 Kombinationen aus Sprache und Region: rund 20.500 fertige Buchungen, 0 Abweichungen. „… stimmt“ übernahm 5.543-mal genau den gelesenen Wert. 8.096 Rechnungen enden mit der Summe des Belegs.
- Warnung vor fremder Währung: direkt über „Speichern“, solange noch etwas fehlt unter der Rechnung (`:686`).
- Mehrere Belege: jeder beginnt mit frischem Zustand. Größte Schrift: Antwort in der Zeile, „Speichern“ am Seitenende.
- VoiceOver: Die nächste Frage wird angesagt, der Zähler nennt alle offenen Namen. Anregung, kein Mangel: Beim Hauptknopf steht der Feldname nur im Hinweis, und Hinweise lassen sich abschalten; besser in den Namen der Taste nehmen.

**E4 im Einzelnen:** Es erscheinen höchstens drei gelesene, nicht offene Werte, keine Geldwerte bei Fremdwährung, kein erfundener Fortschritt. „Bewegung reduzieren“ zeigt alles sofort, mit VoiceOver geht es direkt zur Prüfung. Abbrechen speichert nichts. Das Lesen läuft dann im Hintergrund zu Ende und kann einen Gratis-Beleg verbrauchen; das war schon vorher so.

**Entfallene Doppeltaste: richtig entfernt.** „Stimmt so“ ist jetzt der Hauptknopf mit Wert („… stimmt“), „Ändern“ bleibt als eigener Textweg, 44 Punkte hoch (V`PruefBlatt.swift:323-330`). Keine verlorene Funktion.

## Tests und Texte
- 240 Tests im Quelltext, vorher 230: 10 neu, 1 ersetzt (`testBigNumberIsNeverCut`, weil E3 das Verhalten ändert), 1 umbenannt. `testStripBandCoversNoNumber` lässt jetzt 4 statt 16 Punkte Rand zu, Folge von E2. Bei Beträgen ist nichts abgeschwächt.
- Unter Linux ausgeführt: die 145 Tests, die ohne Oberfläche und Datenbank laufen, 0 Fehler.
- CI 52169879073 selbst gelesen: grün, **240 Tests, 0 Fehler**. `Apps/Boerse` (`07ec74f06`) und `Packages` (`c7631cc2e`) auf `eaff5bbfd` gleich dem Programmstand. Kern-Tests übersprungen, Kern unverändert.
- 8 Sprachen: `check_strings.py` „Übersetzungen OK“; die neuen Texte stehen überall, `confirm.ok` ist überall entfernt. Kern und `PrivacyInfo` unverändert.

## Wartet auf Fotos (von Lauf 52169879073 angestoßen)
- `4c-pruefen-dollar-warnung`, `12-320-pruefen-dollar-warnung`, `10-pruefen-dollar-warnung-groesste-schrift`: Warnung ganz lesbar über der Taste.
- `4b-/4c-pruefen-*`: eine Frage vorn, übrige Zeilen sichtbar. `10-/11-erfassen-liest`: Lesemoment.
- `3-depot-nach-speichern`, `5-ausschuettungen-gerollt`, `1-begruessung`: Band, kleine Summe beim Rollen, Titel.
- Nur am iPhone: Kamera, Zuschnitt dunkler Ränder an echten Fotos, Bewegungen, VoiceOver, Kauf.

# Boerse (Belego) – 28.12., Funktion nach Lauf 16
Programmstand `d7b265002` gegen `ba90dc176` (Lauf 15). Pfade ab `Apps/Boerse/Sources/`, V = `Views/`, L = `DokumentLeser.swift`. Leser, Zahleneingabe und Prüfseite (`Entwurf`) unverändert unter Linux übersetzt und an 2.882 öffentlichen Musterbelegen ausgeführt, je mit Euro und Franken; am iPhone nichts bedient. Österreich rechnet im Leser wie Deutschland.

**Urteil: BESTANDEN** (0 schwer, 0 mittel, 4 klein, alle vier schon vor dieser Runde da). M1, M2, K1-Rest und K2-Rest sind behoben. Kein gelesener Betrag, Kurs und keine Währung wurde schlechter. Für diesen Stand gibt es noch keinen GitHub-Lauf.

## Je Punkt
| Punkt | Ergebnis | Beleg |
|---|---|---|
| M1 Stückzahl nie der Kurswert | bestanden | L`:850-862`, `:639-655`, V`ErfassenView.swift:838-842`, `:902`. Alle flatex/DEGIRO/FinTech-Belege, die mit Franken eine falsche Zahl zeigten (29 mit den schon vorher betroffenen), nachgerechnet: 28 zeigen die richtige Stückzahl, `FlatExDegiroKauf11` fragt und schlägt richtig 172 vor. Baader `Kauf31` und `Kauf37` fragen und schlagen den gedruckten Nennwert vor statt Ziffern aus der ISIN |
| M2 „EURUSD“, Kurs ohne Paar | bestanden | `Devisenkurs.swift:46`, `:67-74`. EURUSD, USDEUR, „EUR USD“, „EUR-USD“ neben „CHF“: 92,17. Ohne Paar: leer, Satz „unsicher“ statt „fehlt“ |
| K1-Rest zwei Kurse in einer Zeile | bestanden | `Devisenkurs.swift:111-125`. Beide Reihenfolgen, mit und ohne Schrägstrich, drei Paare, Datum dahinter: 1,085 |
| K2-Rest Zeile „Summe St.“ | bestanden | L`:550`. 28.870,99 USD und 42.720,00 GBP als Euro eingetragen: Warnung. Der richtige Betrag 50.527,85 € warnt nicht |

## M1 im Einzelnen
- **Stückzahl gegen die Testdaten von Portfolio Performance**, 979 Käufe und Verkäufe (Zahlen des Bauers bestätigt, er zählt 977):

| | Deutschland vorher | nachher | Schweiz vorher | nachher |
|---|---|---|---|---|
| richtig, ohne Frage | 565 | 596 | 594 | 622 |
| falsch, ohne Frage | 16 | 13 | 46 | 9 |
| falsch vorgeschlagen oder im Feld, mit Frage | 48 | 15 | 18 | 18 |

- **Bis zum Speichern durchgespielt** (873 Belege, immer die Haupttaste, Fehlendes richtig eingetragen, auch mit dem Betrag zuerst): Falsche Stückzahl ohne Frage und ohne Warnung gespeichert, Schweiz vorher 27, jetzt 1; Deutschland vorher 5, jetzt 3. In der vorgegebenen Reihenfolge Schweiz 0, Deutschland 1 (ING-Anleihe, unten).
- **Andere Schreibweisen (eigene Belege):** „29 Stück“, „29 Stk.“, „Order 100 St. Ausgeführt 29 St.“, Zeilenumbruch vor oder nach „Kurswert“, 5'500 St.: richtig. „Menge : 29 St.“, „Ausgeführte Menge“, „Ausgefuehrt“, „29 St“ ohne Punkt: leer und gefragt, nie der Kurswert.

## Was sich an den Musterbelegen geändert hat
- Euro 60 Belege anders (5 davon nur intern), Franken 66. Ohne jede Frage speicherbar: Euro 617 (vorher 592), Franken 14 (gleich).
- **Beträge:** nur in Euro und nur vier: `FlatExDegiroVerkauf04` 3,10, `Verkauf06` 11,15, `FlatExVerkauf03` 10.756,20, `biwAGKauf01` 44,24. Vorher leer, jetzt alle wie gedruckt.
- **Kurse:** 30 neu ohne Frage, alle ergeben mit der Stückzahl den gedruckten Kurswert. Währung und Umrechnungskurs: kein Beleg anders. Gebühren, Steuern, Tag, Kennung: kein Beleg anders.
- **Schlechter, jeder einzeln (nur Schweiz, überall steht die richtige Zahl als Vorschlag da, ein Tipp mehr):** `dzbankgruppe/Kauf05`, `targobank/Kauf01`, `targobank/Kauf02`, `easybankag/Steuerkorrektur01` (Bericht des Bauers), dazu vier, die er nicht nennt: `unicredit/Kauf03`, `dadatbankenhaus/Kontoauszug05`, `fintechgroupbank/FlatExDividende07`, `mlpbank/Dividende02`. Bei diesen vier fragt die App ohnehin nach der Art der Buchung und allen Beträgen. Kein Mangel. Deutschland: keiner schlechter.

## Restliche „falsch ohne Frage“ (Schweiz 9, Deutschland 13)
„Ohne Frage“ heißt hier nur: beim Öffnen nicht gefragt. Keiner dieser Belege ist sofort speicherbar, der Kurs ist immer offen. Passt er nach dem Eintragen nicht zur Stückzahl, fragt die App auch nach ihr, und unter dem Blatt steht „Stück × Kurs = …“ als Warnung.

| Belegart | Belege | Alltag | Sieht man den Fehler vorher? | Schwere |
|---|---|---|---|---|
| Girokontoauszug (S Broker/Sparkasse), „Anzahl Anlagen 2“ als Stück | `GiroKontoauszug01, 03, 08, 39, 40, 42` (beide Länder) | als Beleg für das Depot selten | ja: Tag, Kurs und Betrag sind leer, es ist keine Abrechnung | kein Mangel |
| Sammelabrechnung mit mehreren Fonds | `filfondbank/Fondabrechnung10` (776,84 ist der Betrag), `sutorbankgmbh/Depotauszug09` (600 aus dem Fondsnamen) | selten, die App erfasst je Beleg eine Buchung | ja: fast alles leer; nach dem Kurs wird die Stückzahl gefragt | klein (N3) |
| Anleihe mit Nennwert | `ingdiba/Kauf12, 17, 18, 20` (nur Deutschland) | gelegentlich | Auf dem Beleg steht „Nominale 2.000“, genau das zeigt die App. Portfolio Performance teilt durch 100. Der Betrag stimmt | kein Mangel |
| Zertifikat, „1 STK = NOM 100“ | `erstebank/Kauf12`: 1 statt 45 Stück | selten, 1 von 34 Belegen der Erste Bank | meist ja, siehe N2 | klein |

## Offene Punkte
**N1, klein, alt: St. Galler Kantonalbank, die Hausnummer als Stückzahl.** Alle 8 Musterbelege dieser Bank zeigen „25“ aus „St. Leonhardstrasse 25“. Gefragt wird immer („25 stimmt“), bei Schweizer Käufen steht 25 schon im Feld. Wer trotzdem bestätigt, sieht beim Kauf danach die Warnung, dass Stück × Kurs nicht zum Betrag passt; trägt man den Betrag zuerst ein, schlägt die App einen passenden falschen Kurs vor und die Warnung fehlt. Bei zwei Dividenden (Deutschland) ist es die einzige Frage. Klein, weil gefragt wird und auf dem Beleg „500 N-Akt Nestle“ steht; Kunden dieser Bank trifft es aber bei jedem Beleg, deshalb zuerst beheben. **Lösung:** „St.“ nur als Stück lesen, wenn direkt danach oder davor eine Zahl steht (L`:826`). Dazu „Wir haben für Sie … gekauft“ und darunter „500 N-Akt …“ als Stückzahl lesen. **Test:** Beleg mit „St. Leonhardstrasse 25“ und „500 N-Akt Muster AG“, Euro und Franken: Stück 500 oder leer, nie 25.

**N2, klein, alt: „1 STK = NOM 100,000“ wird als 1 Stück gelesen** (`erstebank/Kauf12`, 45 Stück). Beantwortet man die Fragen der Reihe nach, fragt die App nach dem Kurs 18,69 auch nach der Stückzahl. Wer zuerst den Betrag antippt, bekommt „841,05 € übernehmen“ als Kurs und speichert 1 Stück ohne Warnung. **Lösung:** Zeilen mit „STK = NOM“ überspringen, „STK 45,000“ lesen. **Test:** diese beiden Zeilen ergeben 45.

**N3, klein, alt: Stückzahl aus Sammelbelegen und Orders.** `filfondbank/Fondabrechnung10`, `sutorbankgmbh/Depotauszug09` wie oben. `tradegateag/Kauf02`: „Stück 2.600“ ist die Order, ausgeführt sind 1.560; die App fragt „2.600 stimmt“ und schlägt danach den Kurs 11,61 statt 19,35 vor, ohne Warnung. **Lösung:** „insgesamt 1.560 Stück“ und die Summe von „Stück ausgeführt“ vor der Order lesen; bei mehreren Buchungen in einem Beleg die Stückzahl leer lassen. **Test:** Order 2.600, drei Teilausführungen 600, 600, 360: 1.560.

**N4, klein, alt: `FlatExDegiroVerkauf01`, Umrechnungskurs 1,0 statt 1,045.** Wie der Bauer schreibt. Betrag 4.216,61 €, Steuer und jetzt auch 80 Stück sind richtig; Stück und Kurs werden gefragt. Wer 4.406,40 (Dollar) einträgt, bekommt keine Warnung. Dafür müsste man einen richtigen Wert überschreiben. **Lösung:** Aus Kurswert und Stück × Kurs nur rechnen, wenn beide verschiedene Währungen haben; sonst den gedruckten Kurs nehmen. **Test:** dieser Aufbau mit Devisenkurs 1,045010: Umrechnung 0,9569.

Nur an eigenen, konstruierten Belegen, in den Mustern kein Fall, wird immer gefragt: „WKN 710000 Stück 100“ in einer Zeile schlägt 710000 vor (die Aussage „Ziffern aus der WKN sind nie eine Stückzahl“ gilt also nicht für jede Schreibweise); „Devisenkurse EUR/CHF EUR/USD 0,9400 1,0850“ (erst beide Paare, dann beide Zahlen) nimmt weiter 0,94.

## Tests und Texte
- 248 Tests im Quelltext, vorher 240: 8 neu, keiner geändert, keiner entfallen. Unter Linux laufen 153 davon mit den Texten der App: **0 Fehler**. Damit ist geklärt, dass die 8 Fehlermeldungen des Bauers nur an den fehlenden Texten lagen.
- Neue Tests gegen den alten Leser: 7 von 8 scheitern, der achte ist die Gegenprobe. Sie prüfen die Wirkung.
- Der Bauer weicht bei M1 von der Testvorgabe ab (20 Stück ohne Frage statt leer): richtig, die Zahl steht so da und geht in Euro auf.
- Rückfragen, 23 Kombinationen aus Sprache und Region: 20.585 fertige Buchungen gespeichert und wieder geöffnet, 0 Abweichungen; „… stimmt“ übernahm 4.876-mal genau den gelesenen Wert; 8.142 Rechnungen enden mit der Summe des Belegs. 20.972-mal beantwortet und geleert: immer wieder offen, nie speicherbar.
- `check_strings.py` „Übersetzungen OK“; Texte, Kern und `PrivacyInfo` (C617.1, CA92.1) unverändert. Keine verlorene Funktion.
- Für den nächsten Prüfer: Laufen mehrere Leser zugleich in dieselbe Datei, mischen sich Zeilen. Je Lauf eine eigene Datei schreiben.

## Nicht geprüft
- Kein GitHub-Lauf zu `d7b265002`. Tests mit Oberfläche und Datenbank liefen hier nicht.
- Wartet auf Fotos: die Liste aus Lauf 15, die Oberfläche ist unverändert.
- Nur am iPhone: Kamera, echte Fotos, Bewegungen, VoiceOver, Kauf.

# Boerse (Belego) – 28.12., Funktion nach Runde 17
Programmstand `644f5d14b` gegen `d7b265002` (Runde 16, zuletzt geprüft). Pfade ab `Apps/Boerse/Sources/`, V = `Views/`, L = `DokumentLeser.swift`. Leser, Rechenkern und Prüfseite (`Entwurf`) unverändert unter Linux übersetzt: 2.882 öffentliche Musterbelege, je mit Euro und Franken, dazu eigene Zufallsbelege. Am iPhone nichts bedient, kein Xcode-Bau.

**Urteil: Funktion BESTANDEN** (0 schwer, 0 mittel, 4 klein). **Der Stand ist trotzdem noch nicht grün zu bekommen: Zwei Tests scheitern, darunter der neue zu E4.** Die App rechnet dort richtig, die Tests geben die Schritte in falscher Reihenfolge hinein (T1). GitHub-Lauf 52200299741 stand am Ende der Prüfung weiter in der Warteschlange; mit diesem Stand ist ein roter Lauf zu erwarten.

## Je Punkt
| Punkt | Ergebnis | Beleg |
|---|---|---|
| E1 / (a) „30,00 € stimmt“ | bestanden | V`ErfassenView.swift:1000-1049`, `:1429`; V`PruefBlatt.swift:277-302`. Einzelheiten unten |
| E2 / (b) umgeordnete Abzüge | bestanden | V`ErfassenView.swift:786-794`. 6.000 Zufallsbelege, alte und neue Fassung mit gleichem Ergebnis |
| (c) unbewiesene Stückzahl leer | bestanden | L`:657`; V`ErfassenView.swift:917`, `:1404`. Kein Kauf oder Verkauf mit leerer Stückzahl ohne Frage, keiner speicherbar |
| (d) Reste des Bauers | bestanden, alt | siehe unten: beim Öffnen als sicher gezeigt, keiner sofort speicherbar |
| (e) angepasste alte Tests | einer berechtigt, einer scheitert | T1 |
| E4 / (f) Teilverkauf, Haltepfad | App bestanden, Test nicht | `Depotblatt.swift:55-64`, V`PositionView.swift:31-35` |
| E5 Kosten im Jahr | bestanden | `Depotblatt.swift`, `kostenImJahr`: dieselbe Rechnung wie die Auswertung, keine Zahl bei fehlender Angabe zu einem Fonds; „Beträge ausblenden“ wirkt |
| E3, E6, E7, E8 | am Quelltext ohne Befund | Farben, Lücken, Schwellen nachgerechnet; das Aussehen zeigen die Fotos |
| N1, N2, N3 | bestanden | St. Galler Kantonalbank: alle 5 Käufe und Verkäufe richtig, 25 kommt nicht mehr vor; `erstebank/Kauf12` 45; `tradegateag/Kauf02` 1.560; Sammelbelege leer und gefragt |
| N4 | bestanden | `FlatExDegiroVerkauf01`: 0,9569, 80 Stück, 52,7076 €. Wer 4.406,40 (Dollar) einträgt, wird jetzt gewarnt und bekommt 4.216,61 € angeboten |

## (a) Kann ein Dollarbetrag aus Versehen als Euro gespeichert werden?
Nur mit einem ausdrücklichen Tipp auf „30,00 € stimmt“. 1.500 eigene Belege in USD, GBP, CHF, SEK, JPY, je drei Felder (Betrag, Kurs, Gebühr oder Quellensteuer), 4.500 fremde Zahlen als Euro getippt:
- 4.500-mal gewarnt, nie speicherbar, die Frage steht immer vorn. Auch bei Eingabe Ziffer für Ziffer.
- Mit gedrucktem Kurs bietet der Hauptknopf den umgerechneten Wert an, nie einen falschen. Ohne Kurs heißt er „Betrag ändern“ und nennt keine Zahl.
- Der richtige Eurobetrag löst nie eine Warnung aus.
- Der Ausweg steht klein unter dem Warnsatz, der beide Währungen nennt, und nie auf dem Hauptknopf. Wird die Zahl danach geändert, prüft die App neu.
- Nach dem Ausweg gibt es keine zweite Rückfrage. In 2.152 von 4.500 Fällen zeigt die Rechnung unter dem Blatt den Widerspruch weiter an, in den übrigen nichts mehr. Das ist vertretbar, weil der Tipp selbst die Antwort auf die Warnung ist. Kein Mangel.
- Musterbelege: Zahl der Warnungen in beiden Ländern unverändert.

## (b) Abzüge
- 6.000 Zufallsbelege (Kauf, Verkauf, Ausschüttung; Provision, Entgelt, Kapitalertragsteuer, Soli, Kirchensteuer, Quellensteuer, Steuererstattung; Zeilen gemischt, einzelne unlesbar, fehlend oder ohne Summe). Wer jede Frage richtig beantwortet, speichert immer genau den Beleg, auch das Vorzeichen der Erstattung. Alle Rechnungszeilen enden mit der Summe des Belegs.
- In 1.270 Fällen fragt die App in anderer Reihenfolge als vorher. Das gespeicherte Ergebnis ist in keinem anders als mit der alten Fassung.
- Wer nur den Hauptknopf drückt, obwohl ein Abzug fehlt oder unlesbar ist, speichert zu wenig Abzug. Nennt der Beleg eine Summe, steht die Warnung da; nennt er keine, nicht. Beides war vorher genauso.
- Musterbelege mit Zeilen: bei 201 andere Reihenfolge. 23 Kombinationen aus Sprache und Region, 20.539 fertige Buchungen gespeichert und wieder geöffnet, 0 Abweichungen.

## (c) Leere Stückzahl
- Kauf und Verkauf: „Stück“ steht unter den offenen Fragen, der Knopf heißt „Stück eintragen“, gespeichert wird erst mit einer Zahl über 0.
- Ausschüttung: Fehlt die Stückzahl, wird wie bisher nicht gefragt (287 Musterbelege, vorher 284). Keine Rechnung benutzt sie dort, die Beträge sind davon unabhängig.
- Alle geänderten Musterbelege einzeln angesehen (Euro 55, Franken 54): kein Betrag, keine Gebühr, keine Steuer und kein Tag anders.
- Die Aussage „Kein vorher richtig gelesener Beleg wurde schlechter“ stimmt nur für Käufe und Verkäufe. `baaderbank/Depoteinlieferung01` (1 Stück), `onvista/Kapitalherabsetzung01` und `fintechgroupbank/FinTechWertpapierAusgang03` sind jetzt leer, weil sie mehrere Kennungen nennen. Alle drei werden gefragt, kein Mangel.

| Stückzahl, Käufe und Verkäufe (979) | Deutschland vorher | jetzt | Schweiz vorher | jetzt |
|---|---|---|---|---|
| richtig, ohne Frage | 596 | 608 | 622 | 635 |
| falsch, ohne Frage | 13 | 9 | 9 | 5 |
| falsch vorgeschlagen oder im Feld, mit Frage | 15 | 9 | 18 | 12 |

## (d) Die genannten Reste: sicher oder fraglich?
- **Anleihen `ingdiba/Kauf12, 17, 18` (Deutschland):** 1.000 und 10.000 stehen beim Öffnen ohne Fragezeichen da. Kurs, Betrag und Gebühren sind offen. Sobald der Kurs eingetragen ist, fragt die App nach der Stückzahl, und wer sie bestätigt, sieht die Warnung, dass Stück × Kurs nicht passt.
- **`ingdiba/Kauf20`:** 2.000 bleibt ohne Frage, der Hauptknopf ergänzt 1,00 € als Kurs. Der Wert von 2.000 € stimmt, auf dem Beleg steht der Nennwert 2.000. Dasselbe Papier zeigt beim Verkauf (`Verkauf13`) ebenfalls 2.000. Wie in Runde 16 kein Mangel.
- **Kontoauszüge `sbroker/GiroKontoauszug01, 03, 08, 39, 42`:** 2 oder 3 Stück ohne Fragezeichen („Anzahl Anlagen“). Tag, Kurs und Betrag sind leer, es ist keine Abrechnung. Kein Mangel; wer es beheben will: „Anzahl Anlagen“ nicht als Stückzahl lesen.

## (f) Teilverkauf und Haltepfad
40.000 zufällige Folgen aus Käufen, Teilverkäufen, Komplettverkauf mit Neukauf, Bruchstücken und Splits, der Anschaffungswert unabhängig nachgerechnet, Schritte in der Reihenfolge der Seite:
- 27.991 mit Verkauf: Summe und Anschaffungswert stehen da und stimmen auf Rundung, die Gebühren darin auch.
- Mit Split: Summe ohne Betrag. Mehr verkauft als gekauft oder gekürzte Liste: keine Summe. Passt der Wert nicht, steht keiner da.

## Offene Punkte
**T1, klein für Kunden, aber vor dem nächsten GitHub-Lauf zu beheben, neu: Zwei Tests scheitern.** Hier ausgeführt: `RundeSiebzehnTests.testPathAfterSaleShowsProceedsAndCost` (Zeile 112, Betrag fehlt) und `RundeSiebenTests.testHoldingPathOnlyWhenTheRowsAddUp` in `WirkungTests.swift:1122` (0 statt 7.502,65).
- Ursache: `bestandsweg` erwartet die Schritte seit dieser Runde mit dem neuesten zuerst und dreht sie um (`Depotblatt.swift:58`). Die Seite liefert sie so (V`PositionView.swift:31`), beide Tests geben sie mit dem ältesten zuerst hinein. Ohne Verkauf fällt das nicht auf.
- Der Bauer hat geschrieben, dass Tests mit Oberfläche oder Datenspeicher erst auf GitHub laufen. Diese beiden rechnen nur und lassen sich vorher ausführen.
- **Lösung:** in beiden Tests `schritte.reversed()` übergeben und die Reihenfolge in den Kommentar der Funktion schreiben. Die erwarteten Werte sind richtig: So eingegeben kommt 7.986,12 € heraus, genau der Wert des Rechenkerns.

**N5, klein, neu: Steht unter „Wir haben für Sie gekauft“ ein Datum, wird der Tag zur Stückzahl.** „Wir haben für Sie gekauft“, darunter „3. November 2026“, darunter „Stück 5“: Die App schlägt 3 vor, vorher 5 ohne Frage. Gefragt wird immer. In den Mustern kein Fall. **Lösung:** L`:872`, nach der Zahl keinen Punkt und keinen Monatsnamen zulassen. **Test:** diese drei Zeilen ergeben 5.

**N6, klein, alt: „Ihr Bestand beträgt insgesamt 120 Stück“ schlägt die gekauften 5 Stück.** Ohne gedruckten Kurs steht 120 ungefragt im Feld. Nur an einem eigenen Beleg gezeigt, vorher genauso. **Lösung:** Zeilen mit „Bestand“ oder „bisher“ übergehen. **Test:** diese Zeile neben „Stück 5“ ergibt 5.

**N7, klein, neu sichtbar: „0 € im Jahr“ bei einem Depot nur aus Aktien.** Hat niemand eine Depotgebühr eingetragen, steht das auf der Hauptseite. Die Auswertung rechnet ebenso, dort steht es aber neben der Erklärung. **Lösung:** bei 0 keine Zahl zeigen. **Test:** nur Aktien, Depotgebühr 0: keine Zahl.

## Tests und Texte
- 267 Tests im Quelltext, vorher 248: 19 neu, 2 geändert, keiner entfallen. Unter Linux liefen 171 mit den Texten der App: 169 bestanden, 2 gescheitert (T1).
- `testMissingTaxCanBeNone`: berechtigt. Nur die Reihenfolge ist anders, geprüft werden weiter alle drei Abzüge. Er braucht die Oberfläche und lief hier nicht; dieselbe Reihenfolge prüft `testDeductionsOnTheSlipComeFirst`, bestanden.
- `testHoldingPathOnlyWhenTheRowsAddUp`: Die neue Erwartung ist richtig und strenger als vorher (Wert statt „kein Betrag“), der Test scheitert aber (T1).
- Geänderte Ansichten auf Typ- und Übersetzungsfehler gelesen: keiner gefunden. Das ersetzt keinen Bau.
- `check_strings.py` „Übersetzungen OK“, die 24 neuen Texte stehen in allen 8 Sprachen. Kern und `PrivacyInfo` (C617.1, CA92.1) unverändert. Keine verlorene Funktion.

## Nicht geprüft
- GitHub-Lauf 52200299741 und Fotolauf 52200484060: beide in der Warteschlange, kein Ergebnis.
- Wartet auf Fotos: `4c-pruefen-dollar-warnung` (hell, dunkel, 320, größte Schrift), gerollte Seiten bei größter Schrift, `3d-auswertung-anbieter`, `11-ein-beleg-groesste-schrift`.
- Nur am iPhone: Kamera, echte Fotos, Bewegungen, VoiceOver, Kauf.
