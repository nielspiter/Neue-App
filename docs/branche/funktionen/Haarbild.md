# Funktionsvergleich: Haarbild (Fotos vom Kopf im Abstand von Wochen: Wird es dünner oder nicht?)

Stand 2026-11-28 · Methode, Kürzel und Noten: `README.md` in diesem Ordner · Keine fremde App wurde installiert.

## Das Wichtigste

1. **Zwei große Apps, beide mit schlechtem Ruf:** Hair Snap (USA 9.161 Bewertungen, Deutschland 321; Sterne 4,7 und
   4,5, geschriebene Bewertungen 2,6 und 2,0) und Hair Scan (1.566 / 68; geschrieben 2,9). Die Klage ist immer
   dieselbe: Fotos machen, alles eingeben, und das Ergebnis gibt es erst nach dem Bezahlen.
2. **Daneben ein Dutzend kleiner Tracker** unter 50 Bewertungen. Sie teilen sich in zwei Lager: „Haar-Wert von 0 bis 10“
   (BaldingAI, HairKit, Kera) und „Routine und Medikamente abhaken“ (Regrowl, Plume, TrackHair).
3. **Unser Kern ist besser als alles Belegte:** feste Aufnahmepunkte, Vergleich nur wenn die Fotos vergleichbar sind,
   ehrlich „kein Unterschied“, keine Zahl. Ein Nutzer schreibt über BaldingAI: gleiches Foto, anderer Wert. Folik wirbt
   sogar damit, keine „Ihr Haar-Wert ist 7,2“-Zahlen zu zeigen. Der Verzicht auf die Zahl ist also ein Verkaufsargument.
4. **Beste fremde Ideen:** HairKit führt die Aufnahme mit Neigungssensor und Gesichtserkennung (immer gleicher Winkel).
   Hairly ist gratis und wird dafür gelobt, die verstreuten Kamerafotos zu ordnen. Regrowl fragt nach, wenn eine
   Behandlung nicht abgehakt wurde.
5. **Schwäche bei uns:** Die deckungsgleiche Aufnahme (Vorlage halb durchsichtig) ist erst teilweise fertig, und im
   Text stehen noch Reste von „1 bis 10“.
6. Von zehn Muss-Funktionen haben wir acht ganz.

## Die Apps

| Kürzel | App | US-Store | DE-Store | Geschrieben (US / DE) | Deutsch | Preise (Käufe in der App) | Letzte Fassung |
| --- | --- | --- | --- | --- | --- | --- | --- |
| HS | **Hair Snap** | 4,7 / 9.161 | 4,5 / 321 | 2,6 (50) / 2,0 (8) | nein | nicht auslesbar; laut Bewertung 5 $ je Woche | 26.10.2026 |
| HC | Hair Scan | 4,6 / 1.566 | 4,4 / 68 | 2,9 (20) / zu wenige | ja | nicht auslesbar | 31.12.2025 |
| KE | Kera | 4,6 / 197 | nicht im DE-Store | 4,1 (9) | nein | nicht auslesbar | 18.01.2026 |
| RA | Regrow AI | 4,3 / 45 | 4,4 / 9 | 3,9 (11) | nein | laut Bewertung 10 $ im Monat | 21.10.2026 |
| HO | HairCode | 4,6 / 35 | keine | zu wenige | Store-Text deutsch | 4,99 / 6,99 / 21,99 € | 21.09.2025 |
| FO | Folik | 5,0 / 21 | keine | keine | Store-Text deutsch | Woche 8,99 €, Jahr 44,99 € | 02.09.2026 |
| HL | Hairly (gratis, ohne Werbung) | 5,0 / 17 | nicht im DE-Store | zu wenige | nein | keine | 06.11.2023 |
| HW | HairWise | 4,1 / 11 | 3,0 / 2 | keine | nein | Woche 5,99 und 9,99 €, Monat 9,99 €, Jahr 44,99 und 59,99 € | 01.07.2026 |
| BA | BaldingAI | 3,0 / 2 | 5,0 / 1 | zu wenige | Store-Text deutsch | Woche 5,99 €, Jahr 49,99 € | 30.05.2026 |
| TH | TrackHair (Behandlungen) | 3,7 / 3 | 5,0 / 1 | keine | ja | Woche und Monat 5,99 €, Jahr 9,99 bis 34,99 €, einmalig 22,99 und 44,99 € | 24.11.2026 |
| RG | Regrowl | 3,9 / 7 | keine | 4,3 (6) | nein | Woche 5,99 €, Monat 9,99 €, Jahr 49,99 € | 27.11.2026 |
| PL | Plume | 5,0 / 4 | keine | zu wenige | nein | Monat 17,99 €, Jahr 69,99 € | 09.09.2026 |
| HK | HairKit | keine | keine | keine | ja | Woche 5,99 €, Monat 9,99 €, Jahr 48,99 € | 20.04.2026 |
| KH | Keep Hair | keine | keine | keine | ja | Woche 5,99 €, Monat 9,99 €, Jahr 34,99 und 49,99 € | 18.10.2026 |

## Funktionen

★ = Muss-Funktion. „Wir heute“ nach `Apps/Haarbild/SOLL.md`.

### Aufnehmen und vergleichen

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 1 ★ | Feste Aufnahmepunkte am Kopf | HK 3 (S: vier Regionen, Gesichtserkennung, Neigungssensor), PL 2 (S: Bereiche wählen), KH 2 | HairKit | teilweise: vier Punkte mit Rahmen; Vorlage des letzten Fotos noch nicht überall | **fertig bauen** und **übernehmen:** Neigung des Handys anzeigen („etwas weiter kippen“) |
| 2 ★ | Vergleich zweier Termine | PL 2 (S: Ausgangsfoto gegen Nachkontrolle, mit den Originalfotos), KH 2, HW 2, RG 2, HL 2 | gleichwertig | ja: nebeneinander oder überblenden, Zeitstrahl je Zone | haben wir; Überblenden hat sonst keiner belegt |
| 3 ★ | Prüfen, ob zwei Fotos vergleichbar sind | BA 2 (V: „bessere Erkennung bei schwierigem Licht“); sonst niemand | – | teilweise (Soll V1) | **Vorsprung, fertig bauen** |
| 4 ★ | Ehrlich „kein Unterschied“ | BA 1 (B: gleiches Foto, anderer Wert), HO 1 (B: „Random results“), HC 1 (B: volles Haar, App meldet Rückgang) | – | ja: Veränderung erst, wenn sie deutlich ist | **Vorsprung**; mit doppeltem Foto messen |
| 5 | Haar-Wert als Zahl | HS 2, BA 2 (0 bis 10 für Dichte, Dicke, Ecken), HK 2 („echte Zahlen“), KE 2; FO wirbt gegen die Zahl | – | keine Zahl; Reste „1 bis 10“ in drei Texten | **weglassen;** Textreste entfernen |
| 6 ★ | Muster einordnen (Norwood für Männer, Ludwig für Frauen) | FO 2 (S: Norwood-Test gratis), HK 2, KH 2 (Stadium) | Folik | Bereich mit Schaubild, für Männer und Frauen | haben wir; Frauen bedient sonst kaum jemand |
| 7 ★ | Begründung am eigenen Foto | bei niemandem belegt | – | ja, je Zone ein Satz | **Vorsprung** |
| 8 | Frisuren ausprobieren | HS 2, HC 2 (S) | – | nein | weglassen |

### Dranbleiben

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 9 ★ | Erinnerung im richtigen Takt | RA 1 (S: tägliche Scans), PL 2 (täglich abhaken, Serien), RG 2 | – | ja: alle 4 Wochen, erklärt warum nicht täglich | **Vorsprung**: Haar ändert sich nicht in Tagen |
| 10 ★ | Behandlungen festhalten, im Verlauf sichtbar | TH 3 (S: Mittel, Dosen, Erholung nach Verpflanzung), RG 3 (V: fragt nach 15 Minuten nach), PL 2 (B: Widgets gelobt) | TrackHair, Regrowl | ja: was, seit wann, bis wann; Linie im Verlauf | haben wir; tägliche Dosis-Erinnerung **weglassen** (Nähe zu Medizin) |
| 11 | Routine oder Pflegeplan | RG 2, KH 2, KE 2 (S) | – | Grund-Routine aus dem Fragebogen, jeder Schritt mit „weil“ | haben wir |
| 12 | KI-Gespräch mit Studien als Quelle | FO 2 (S: über 50 Studien, zu Behandlungen und Nebenwirkungen) | Folik | nein | **weglassen:** Auskunft zu Medikamenten gehört zum Arzt |
| 13 | Fotos ordnen, die schon in der Galerie liegen | HL 3 (B: „meine verstreuten Kamerafotos ordnen“) | Hairly | nicht belegt | **übernehmen:** ältere Fotos mit Datum einlesen, damit der Verlauf nicht bei null anfängt |
| 14 | Fotos löschen können | HC 1 (B: „keine Möglichkeit, Fotos zu löschen“) | – | nicht geprüft | sicherstellen: einzelnes Foto und alles löschen |
| 15 | Verlauf für den Hautarzt ausgeben | bei niemandem belegt | – | nein | **Lücke im ganzen Feld:** ein Blatt mit Fotos, Daten, Behandlungen |

### Bezahlen und Schutz

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 16 ★ | Erstes Ergebnis gratis | HL 3 (ganz gratis); HS 1, HC 1, KE 1, RG 1 (B: „scanned my hair and everything“, dann Bezahlseite; „Do a quick survey and then get hit with a membership“) | Hairly | ja | haben wir; im Store-Text sagen |
| 17 ★ | Preis ohne Wochenabo | PL 2; fast alle anderen mit Wochenabo 5,99 bis 9,99 € | – | ja: nur Monat und Jahr | haben wir |
| 18 ★ | Schutz: 18+, kein Arzt-Ersatz, bei plötzlichem Ausfall zum Arzt | HO 2 (S: „keine medizinischen Ansprüche“); HS 1 (B: Kinder nutzen die App, Freigabe 4+) | – | ja; Store-Einstufung noch offen | haben wir; Einstufung 17+ wählen |
| 19 | Fotos bleiben privat | HW 1 (S: Auswertung in der Cloud), KH 1 (V: Nutzungsstatistik) | – | nur zur Auswertung übertragen, nichts gespeichert | haben wir; klar sagen |
| 20 | Bewertung erbetteln, bevor man etwas gesehen hat | HC 1 (B) | – | nein | weglassen |

### Was wir bewusst nicht bauen

| Funktion | Wer hat sie | Warum weglassen |
| --- | --- | --- |
| Haar-Wert als Zahl | HS, BA, HK, KE | springt von Foto zu Foto |
| Tägliche Scans und Serien | RA, PL | Haar ändert sich in Monaten |
| Dosis-Erinnerung, Auskunft zu Medikamenten | TH, RG, FO | medizinische Nähe |
| Frisuren-Vorschau | HS, HC | anderes Produkt |
| Vorhersage („in drei Jahren“) | im Feld üblich | macht Angst, nicht belegbar |

## Design und Bedienung

Store-Fotos wurden hier nicht nebeneinander gelegt. Aus den Bewertungen: gelobt werden Ordnung und einfache
Bedienung (HL, RG), Widgets (PL). Beklagt wird ein Einstieg, der in einer Schleife hängt (RA), und der Fragebogen
mit Bezahlseite am Ende (HS, HC, KE, RG). Blindvergleich gegen Hair Snap übernimmt der Prüf-Strang (Kennzahl G2).

## Was Nutzer ärgert (Klage-Liste für Kennzahl G4)

| Ärger | Bei wem (Beleg) | Bei uns |
| --- | --- | --- |
| Ergebnis erst nach dem Bezahlen | HS, HC, KE, RG (B) | erstes Ergebnis gratis |
| Ungenau, zufällig, gleiches Foto anderer Wert | HC, BA, HO (B) | keine Zahl; Unterschied erst, wenn deutlich |
| Preis springt („erst 50, dann 30“) | RA (B) | ein Preis, kein Lockangebot |
| Fotos nicht löschbar | HC (B) | prüfen |
| Bitte um Bewertung vor dem ersten Ergebnis | HC (B) | nie vor dem zweiten Termin |

## Lücken unserer App gegen den Bestand

Muss-Funktionen: 10. Davon haben wir 8 ganz (2, 4, 6, 7, 9, 10, 16, 17), 2 teilweise (1, 3); 18 zählt als ganz, sobald
die Store-Einstufung gewählt ist. **N5 heute: 8 von 10 ganz erfüllt.**

Reihenfolge nach Wirkung:

1. Deckungsgleiche Aufnahme fertig, mit Neigungs-Hilfe (1).
2. Vergleichbarkeit prüfen und warnen (3).
3. Textreste „1 bis 10“ entfernen (5).
4. Ältere Fotos mit Datum einlesen (13).
5. Blatt für den Hautarzt (15).
6. Einzelne Fotos löschen sicherstellen (14).

## Zusatznutzen, den keine der vierzehn Apps zeigt

1. **Ehrlich „kein Unterschied erkennbar“** statt jedes Mal ein neuer Wert.
2. **Vergleich nur, wenn die Fotos vergleichbar sind** (Licht, Winkel, nass oder trocken).
3. **Takt von vier Wochen**, offen begründet.
4. **Für Frauen genauso** (Scheitelbreite, diffuse Ausdünnung).
5. **Blatt für den Hautarzt** (noch zu bauen).

## Vorlagen-Blatt (Stand 2026-11-28)

Für die Methode „beste Vorlage“ (`docs/MESSLATTE.md`, Nr. 34). **Belegt:** Store-Text (S), Store-Fotos (F),
Versionshinweise (V), Bewertungen (B). **Vermutet:** aus den Fotos geschlossen. Keine App wurde installiert; Tipper
sind Schätzungen.

### Die drei Vorlagen

| Vorlage | Wofür | Warum gerade diese |
| --- | --- | --- |
| **1. Kera** (US 4,6 / 197, geschrieben 4,1; jetzt deutsch) | **Hauptvorlage:** Analyse, Routine, Verlauf, Ausprobieren | Einzige Haar-App mit ordentlichen geschriebenen Noten und dem vollständigsten Drumherum: Routine zum Abhaken, Fotokalender, Vorher-Nachher-Regler, Etikett-Scan. Sagt ehrlich „keine klinischen Messwerte“ |
| **2. Hair Snap** (US 4,7 / 9.161, geschrieben 2,6) | Umfang, und was man falsch macht | Größte App; zeigt, was Nutzer erwarten (Ziele, Verlauf), und die Fehler: Ergebnis nur im Abo, weitere Scans kosten extra |
| **3. Hairly** (klein, gratis, ohne Werbung) | Preis-Haltung | aus der Tabelle oben |

### Ablauf der Hauptvorlage Kera: „Haar prüfen und Routine führen“

| Schritt | Was man sieht | Was man tippt | Beleg |
| --- | --- | --- | --- |
| 1. Foto oder Fragen | Foto hochladen; ohne Foto ein Frage-Antwort-Weg | 2 bis 3 Tipper | S |
| 2. Ergebnis „Detaillierte Haaranalyse“ | **„Dein Haarwert“ im Ring: 67 / 100**, Marke „Gut“, ein Satz („Insgesamt stark. Konzentriere dich als Nächstes auf das Volumen“). Darunter Kacheln je Merkmal (Struktur, Porosität, Volumen, Dichte …) mit Wort („Gut“, „Mittel“), Balken und Zahl. Bericht auch zum Anhören | scrollen | F, S |
| 3. Routine | Schritte für morgens, abends, jede Woche; abhaken; Serie; Erinnerungen | je Schritt 1 Tipper | S |
| 4. Verlauf | **Fotokalender:** Monats-Raster mit dem Foto jedes Tages und Haken; Tag 1, 10, 20, 30 hervorgehoben. Grafik „beobachtet gegen erwartet“ | Tag antippen | F, S |
| 5. Vergleich | „Sieh den Unterschied“: Vorher (Woche 1) und Nachher (Woche 12), Regler zum Übereinanderlegen | 2 Tipper | F |
| 6. Ausprobieren | „Look ausprobieren“: eigenes Bild mit Regler alt und neu, Auswahl Frau oder Mann, Frisuren als Kacheln mit Namen. „Farbe ausprobieren“: Gruppen (klassisch, im Trend, mutig), Farbkreise mit Namen | 2 Tipper | F |
| 7. Etikett | „Vor Gebrauch scannen“: Produkt, eine Zeile Urteil („Feuchtigkeit zuerst, immer sanft“), Marke „Mit Vorsicht anwenden“, „Was drinsteckt“ je Inhaltsstoff mit einem Satz | 1 Tipper | F |

**Tipper bis zum Ergebnis:** 3 bis 4. Geschätzt.

### Drumherum der Vorlagen (das ist Pflicht-Umfang)

| Funktion | Bei wem | Tiefe | Beleg |
| --- | --- | --- | --- |
| **Routine zum Abhaken** | Kera | morgens, abends, wöchentlich; Serie; Erinnerungen | S |
| **Fotokalender** | Kera | jedes Foto am Tag abgelegt | F |
| **Vorher-Nachher-Regler** | Kera | zwei Bilder übereinander | F, S |
| **Wöchentliches neues Foto** | Kera, Hair Snap | Wert neu, einzelne Veränderungen | S |
| **Ziele und Plan** | beide | Längenziel mit Plan; Ziel wählen (dichter, erhalten) | S |
| **Waschtage** | Kera | 4-Wochen-Plan mit Erinnerungen | V |
| **Haarausfall festhalten** | Kera | Verlauf | V |
| **Frisuren und Farben** | Kera | 60 Frisuren, 28 Farben; Vorschlag nach Gesichtsform; merken, teilen | S, V |
| **Etikett-Scan** | Kera | Inhaltsstoffe erklärt | F |
| **Kurz-Anleitungen** | Kera | zehn Routinen, acht Guides | S |

### Nachteile der Vorlagen, die wir weglassen

- Kera: 13 Zahlenwerte auf einen Blick wirken genauer, als ein Foto hergibt.
- Hair Snap: Ergebnis erst nach dem Abo, Zusatz-Scans kosten extra, Aussagen zu Haarausfall und „nachwachsen“.

### Was das für unser Soll heißt (Übernahme-Liste)

1. **Ergebnis:** ein Gesamturteil in Worten, ein Satz „als Nächstes“, Merkmale als Kacheln mit Wort und Balken (bei uns ohne Scheingenauigkeit).
2. **Routine zum Abhaken** mit Erinnerungen und Waschtagen.
3. **Fotokalender und Vorher-Nachher-Regler.**
4. **Frisur ausprobieren mit Regler** und Blatt für den Friseur (unser Eigenes).
5. **Etikett-Scan** als Zusatz, später.
6. Eigenes obendrauf: Ergebnis vor der Bezahlseite, ehrliche Vorschau, keine Heil-Versprechen.
