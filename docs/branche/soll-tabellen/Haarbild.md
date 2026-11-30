# Soll-Tabelle: Haarbild

Stand 2026-11-30 · erzeugt aus `daten/Haarbild.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Alle vier Wochen dieselben Fotos vom Kopf: Wird das Haar dünner oder nicht? (ab 18)

Es gibt zwei große Haar-Apps, beide mit schlechtem Ruf: Hair Snap (meiste Bewertungen, auch in Deutschland) und Hair Scan (deutsch). Bei beiden gibt es das Ergebnis erst nach dem Bezahlen, und die Werte wirken zufällig. Daneben viele kleine Tracker. Verglichen wird mit den beiden großen, dazu mit Kera (vollständigstes Drumherum, beste geschriebene Noten), HairKit (beste Aufnahme mit Neigungsanzeige, deutsch) und Regrowl (bestes Festhalten von Behandlungen).

**Unser Preis:** Vorschlag: Monat 8,99 €, Jahr 39,99 €, 7 Tage kostenlos (etwa 10 % unter HairKit, Regrowl, Folik; Haarbild fehlt in PREISE.md, im Steckbrief bisher 7,99 € / 34,99 €) · **Geprüfte Punktzahl:** 86,3 von 100 (unabhängiger Prüfer, 30.11.), nicht einreichbar: Lauf mit dem endgültigen KI-Modell, iPhone-Test und Rechtsprüfung fehlen

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| Hair Snap | international und Deutschland | 4,7 Sterne (9.161 USA), 4,5 (321 DE), geschrieben 2,6 / 2,0 | laut Bewertung etwa 5 $ je Woche | Größte App; zeigt, was Nutzer erwarten und was sie ärgert |
| Hair Scan | Deutschland / international | 4,6 Sterne (1.566 USA), 4,4 (68 DE), geschrieben 2,9 | nicht auslesbar | Zweitgrößte, auf Deutsch |
| Kera | international (USA) | 4,6 Sterne (197 USA), geschrieben 4,1 | nicht auslesbar | Vollständigstes Drumherum: Routine, Fotokalender, Vorher-Nachher |
| HairKit | international, auf Deutsch | noch keine Bewertungen | Woche 5,99 €, Monat 9,99 €, Jahr 48,99 € | Beste Aufnahme: vier Bereiche, Neigungssensor |
| Regrowl | international (USA) | 3,9 Sterne (7 USA), geschrieben 4,3 | Woche 5,99 €, Monat 9,99 €, Jahr 49,99 € | Behandlungen festhalten, fragt nach |

## Design und Optik

| Unterkategorie | Merkmal | Hair Snap | Hair Scan | Kera | HairKit | Regrowl | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Ruhiges Ergebnis in Worten, ohne Zahlenwand | ● | k. A. | ● 13 Werte, Ring 67/100 | ● „echte Zahlen“ | k. A. | Gesamturteil in Worten, Dichte je Zone als Wort, Begründung unter jedem Foto | **Umgesetzt** | Bild „4-ergebnis“, vom Prüfer belegt |
| Erscheinungsbild | Eigenes Gesicht (Farbe, Aufbau) | k. A. | k. A. | ●● | k. A. | k. A. | Eigene Farbe und Aufbau, Leiste mit Wörtern | **Gebaut, Test offen** | Urteil von Niels am iPhone steht aus |
| Tonfall | Ruhig, ohne Angst und ohne Heil-Versprechen | ● „nachwachsen“ | k. A. | ●● „keine klinischen Messwerte“ | k. A. | k. A. | Keine Vorhersage, kein „wächst nach“, ruhige Bezahlseite | **Umgesetzt** |  |

## Usability

| Unterkategorie | Merkmal | Hair Snap | Hair Scan | Kera | HairKit | Regrowl | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Erstes Ergebnis ohne Bezahlen | ● erst nach dem Abo | ● Bezahlseite nach dem Scan | ● | k. A. | ● | Drei Gratis-Checks, Bezahlseite sagt, was gratis bleibt | **Umgesetzt** |  |
| Einstieg | Ohne Konto nutzbar | k. A. | k. A. | k. A. | k. A. | k. A. | Kein Konto | **Umgesetzt** |  |
| Einstieg | Deutsch | – | ●● | ●● laut Vorlagen-Blatt jetzt deutsch | ●● | – | Deutsch und Englisch | **Umgesetzt** |  |
| Einstieg | Kurzer Fragebogen, der zur passenden Skala führt | ● Fragebogen, dann Abo | ● | ● Bezahlseite am Ende | k. A. | ● Bezahlseite am Ende | Sorge, Geschlecht, Alter, Beginn, Haartyp, Wäschen; Frau führt zur Ludwig-Skala | **Umgesetzt** |  |
| Ablauf | Wenige Tipper beim zweiten Check | k. A. | k. A. | ●● etwa 3–4 | k. A. | k. A. | Erinnerung, „Haar-Check“, „Los“, drei Fotos, Speichern: 7 Tipper | **Teilweise** | Am Code gezählt, nicht gemessen |
| Ablauf | Gleicher Winkel jedes Mal (Neigungsanzeige) | k. A. | k. A. | k. A. | ●●● Neigungssensor, Gesichtserkennung | k. A. | Wasserwaage in der Kamera („4° schief“) | **Umgesetzt** | Bild „3b-kamera“ |
| Ablauf | Letztes Foto halb durchsichtig als Vorlage | – | – | – | ●● | k. A. | Vorher-Foto scheint im Kamerabild durch | **Umgesetzt** | Bild „3b-kamera“ |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | Hair Snap | Hair Scan | Kera | HairKit | Regrowl | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Ergebnis in Sekunden | k. A. | k. A. | k. A. | k. A. | k. A. | Ergebnis in wenigen Sekunden | **Gebaut, Test offen** | Am echten iPhone nicht gemessen |
| Auswertung | Einschätzung stimmt | k. A. | ● volles Haar, meldet Rückgang | k. A. | k. A. | k. A. | 9 von 9 Testfällen richtig, kein Sperrfehler | **Teilweise** | Nur günstiges Testmodell; Lauf mit dem Modell der Veröffentlichung fehlt |
| Auswertung | Gleiches Foto, gleiches Ergebnis | k. A. | ● | k. A. | k. A. | k. A. | Dreimal gleiches Foto: gleiches Muster; Veränderung erst ab deutlichem Abstand | **Umgesetzt** | Gemessen 29.11., Dichte streut, bleibt unter der Meldeschwelle |
| Auswertung | Prüft, ob zwei Fotos vergleichbar sind (Licht, nass, Winkel) | – | – | – | ●● | – | Warnkarte „nicht vergleichbar“ mit Tipp, dann kein Trend | **Teilweise** | Im Code mit Test; Testpaar hell/dunkel und nass/trocken nicht gemessen |
| Daten | Fotos bleiben privat | k. A. | k. A. | k. A. | k. A. | k. A. | Nur zur Auswertung übertragen, nichts gespeichert; Behandlungen bleiben auf dem iPhone | **Umgesetzt** | Abfang-Test gegen das Datenblatt |
| Daten | Einzelne Fotos und alles löschen | k. A. | ● „Fotos nicht löschbar“ | k. A. | k. A. | k. A. | Einzelnen Check löschen, „Alle Daten löschen“ im Profil | **Umgesetzt** |  |

## Funktionsumfang

| Unterkategorie | Merkmal | Hair Snap | Hair Scan | Kera | HairKit | Regrowl | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Aufnehmen | Feste Aufnahmepunkte am Kopf | k. A. | k. A. | k. A. | ●●● vier Bereiche | k. A. | Ansatz mit Ecken, Oberkopf, Wirbel; Rahmen und Regeln vor der Kamera | **Umgesetzt** |  |
| Aufnehmen | Nahaufnahme von Kopfhaut und Längen | k. A. | ●● | ●● | k. A. | k. A. | Nahaufnahme ohne Zone erlaubt, zählt nicht für den Verlauf | **Umgesetzt** | Im Testsatz beantwortet |
| Aufnehmen | Ältere Galerie-Fotos mit Datum einlesen | k. A. | k. A. | k. A. | k. A. | k. A. | Alte Fotos einlesen, Verlauf beginnt nicht bei null | **Umgesetzt** | Vorbild Hairly |
| Einschätzen | Haar-Wert als Zahl | ●● | k. A. | ●● Ring 67/100 | ●● | k. A. | Bewusst nicht: springt von Foto zu Foto | **Bewusst nicht** |  |
| Einschätzen | Muster einordnen (Norwood für Männer, Ludwig für Frauen) | k. A. | k. A. | k. A. | ●● | k. A. | Stufen-Leiste mit markiertem Bereich, „Schätzung aus Fotos“ | **Umgesetzt** |  |
| Einschätzen | Begründung am eigenen Foto | – | – | ● ein Satz insgesamt | k. A. | k. A. | Je Zone ein Satz mit sichtbarer Stelle | **Umgesetzt** | Eigenes |
| Einschätzen | Ehrlich „kein Unterschied erkennbar“ | – | – | k. A. | k. A. | k. A. | Veränderung erst ab deutlichem Abstand, sonst „unverändert“ | **Umgesetzt** | Test „Urteil ist ehrlich“ |
| Einschätzen | Zustand von Haar und Kopfhaut (Spliss, Schuppen) | k. A. | ●● | ●●● Struktur, Porosität | k. A. | k. A. | Feld „Zustand der Haare“, Antwort auf eigene Frage | **Umgesetzt** |  |
| Einschätzen | Nachfragen zum Ergebnis | k. A. | k. A. | k. A. | k. A. | k. A. | Knopf „Nachfragen“, Antwort-Karte | **Umgesetzt** | Bild „4b-nachfragen“ |
| Einschätzen | Ergebnis berichtigen („Haar war nass“) | k. A. | k. A. | k. A. | k. A. | k. A. | Check als nicht vergleichbar markieren, zählt dann nicht | **Umgesetzt** | Test |
| Einschätzen | Hautarzt-Hinweis bei plötzlichem oder fleckigem Ausfall | k. A. | k. A. | k. A. | k. A. | k. A. | „Plötzlich“ im Fragebogen und runde Stellen führen zum Hautarzt-Hinweis | **Umgesetzt** |  |
| Vergleichen | Zwei Termine nebeneinander | k. A. | k. A. | ●● | k. A. | ●● | Zeitreise: zwei Daten wählen, nebeneinander | **Umgesetzt** |  |
| Vergleichen | Vorher-Nachher übereinander (Regler) | k. A. | k. A. | ●●● | k. A. | k. A. | Überblenden je Zone | **Umgesetzt** |  |
| Vergleichen | Fotokalender (jedes Foto am Tag) | k. A. | k. A. | ●●● Monats-Raster | k. A. | k. A. | Termine als Karten, Verlauf je Zone | **Teilweise** | Kein Monats-Raster; bei 4-Wochen-Takt nur wenige Fotos |
| Vergleichen | Verlaufskurve je Zone | k. A. | k. A. | ●● „beobachtet gegen erwartet“ | k. A. | ●● | Stufen je Check, Wechsel nur bei deutlichem Unterschied | **Umgesetzt** | Test „Diagramm widerspricht Ergebnis nie“ |
| Pflege und Behandlung | Routine zum Abhaken mit Serie | k. A. | k. A. | ●●● morgens, abends, Serie | k. A. | ●● | Grund-Routine aus dem Fragebogen, jeder Schritt mit „weil“, Wochenfortschritt | **Umgesetzt** |  |
| Pflege und Behandlung | Waschtage im Plan | k. A. | k. A. | ●● 4-Wochen-Plan | k. A. | k. A. | Wäschen je Woche aus dem Fragebogen in der Routine | **Umgesetzt** |  |
| Pflege und Behandlung | Behandlungen mit Beginn und Ende im Verlauf | k. A. | k. A. | k. A. | k. A. | ●●● | Mittel, seit wann, bis wann; Linie im Verlauf und im Arzt-Blatt | **Umgesetzt** |  |
| Pflege und Behandlung | Erinnerung nur, wenn nichts abgehakt ist | k. A. | k. A. | ●● | k. A. | ●●● fragt nach 15 Minuten nach | Abend-Erinnerung schweigt, sobald heute etwas abgehakt ist | **Gebaut, Test offen** | Mitteilungen nur am iPhone prüfbar |
| Pflege und Behandlung | Haarausfall festhalten (Haare in Bürste, Abfluss) | k. A. | k. A. | ●● | k. A. | k. A. | Kurz eintragen „heute viel / normal / wenig“, sichtbar im Verlauf | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Pflege und Behandlung | Ziel wählen (dichter werden, Stand halten) | k. A. | k. A. | ●● Ziel und Plan | k. A. | k. A. | Ziel im Fragebogen, Urteil misst sich daran | **Neu aufgenommen** | Bisher nicht geplant; heute nur „Was beschäftigt dich?“ |
| Pflege und Behandlung | Etikett eines Pflegemittels prüfen | k. A. | k. A. | ●● Inhaltsstoffe erklärt | k. A. | k. A. | Etikett fotografieren, Inhaltsstoffe in einfachen Worten, nie Medikamente | **Geplant** | „Später“ im Funktionsvergleich |
| Pflege und Behandlung | Kurz-Anleitungen (Waschen, Föhnen, Kopfhaut) | k. A. | k. A. | ●● acht Guides | k. A. | k. A. | Wenige kurze Anleitungen zur Pflege | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; niedrige Priorität |
| Pflege und Behandlung | Dosis-Erinnerung, Auskunft zu Medikamenten | k. A. | k. A. | k. A. | k. A. | ●●● | Bewusst nicht: gehört zum Hautarzt | **Bewusst nicht** |  |
| Pflege und Behandlung | Frisuren und Farben ausprobieren | ●● | ●● | ●●● 60 Frisuren, 28 Farben | k. A. | k. A. | Bewusst nicht: anderes Produkt | **Bewusst nicht** |  |

## Drumherum

| Unterkategorie | Merkmal | Hair Snap | Hair Scan | Kera | HairKit | Regrowl | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Dranbleiben | Erinnerung im richtigen Takt | k. A. | k. A. | ●● wöchentlich | k. A. | ●● | Alle 4 Wochen (wählbar 6 oder 8), erklärt warum nicht täglich | **Gebaut, Test offen** | Mitteilungen nur am iPhone prüfbar |
| Dranbleiben | Abzeichen | k. A. | k. A. | ●● Serie | k. A. | k. A. | Acht Abzeichen, Serie bei der Routine | **Umgesetzt** |  |
| Dranbleiben | Kleines Fenster auf dem Startbildschirm (Widget) | k. A. | k. A. | k. A. | k. A. | k. A. | „Nächster Haar-Check“, klein und Sperrbildschirm | **Gebaut, Test offen** | Gebaut, am iPhone ungeprüft |
| Weitergeben | Blatt für den Hautarzt | – | – | – | – | – | Blatt als Datei mit Fotos, Daten, Stufen, Behandlungen; immer frei | **Gebaut, Test offen** | Gebaut; Teilen an andere Apps nur am iPhone prüfbar |
| Weitergeben | Ergebnis teilen | k. A. | k. A. | ●● | k. A. | k. A. | Ergebnis als Text mit Sicherheit | **Gebaut, Test offen** | Teilen-Knopf gebaut; Übergabe an andere Apps nur am iPhone prüfbar |
| Weitergeben | Bitte um Bewertung erst spät | k. A. | ● bettelt vor dem Ergebnis | k. A. | k. A. | k. A. | Nie vor dem zweiten Termin | **Umgesetzt** |  |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | Hair Snap | Hair Scan | Kera | HairKit | Regrowl | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | etwa 5 $ je Woche | ? | ? | 9,99 € | 9,99 € | 8,99 € (Vorschlag) | **Geplant** | Fehlt in PREISE.md; Code nennt 7,99 €; bei Apple noch nicht angelegt |
| Preis | Preis im Jahr | ? | ? | ? | 48,99 € | 49,99 € | 39,99 € (Vorschlag) | **Geplant** | Fehlt in PREISE.md; Code nennt 34,99 € |
| Fairness | Kostenlos testen | k. A. | k. A. | k. A. | k. A. | k. A. | 7 Tage kostenlos, Abbuchungstag sichtbar | **Umgesetzt** |  |
| Fairness | Kein Wochenabo, ein fester Preis | ● Wochenabo, Zusatz-Scans kosten | k. A. | k. A. | ● Wochenabo | ● Wochenabo | Nur Monat und Jahr, kein Lockangebot | **Umgesetzt** |  |

## Schutz

| Unterkategorie | Merkmal | Hair Snap | Hair Scan | Kera | HairKit | Regrowl | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verantwortung | Ab 18, „keine medizinische Beratung“ | ● Freigabe 4+, Kinder nutzen sie | k. A. | k. A. | k. A. | k. A. | Altersgrenze 18, Hinweis an jedem Ergebnis, Store-Einstufung 17+ | **Teilweise** | Store-Einstufung noch nicht gewählt |
| Verantwortung | Keine Mittel, Wirkstoffe, Kliniken empfehlen | k. A. | k. A. | ●● | k. A. | ● Medikamente abhaken | Nur „mit dem Hautarzt besprechen“ | **Umgesetzt** | Im Testsatz keine Medikamente genannt |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | Hair Snap | Hair Scan | Kera | HairKit | Regrowl | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Ehrlicher Verlauf über Monate | Vergleich nur, wenn die Fotos vergleichbar sind | – | – | – | ● | – | Licht, Winkel, nass oder trocken werden geprüft | **Teilweise** | Testpaare fehlen |
| Ehrlicher Verlauf über Monate | Takt von vier Wochen, offen begründet | k. A. | – | – | – | – | „Haar ändert sich nicht in Tagen“ | **Umgesetzt** |  |
| Ehrlicher Verlauf über Monate | Für Frauen genauso (Scheitel, diffuse Ausdünnung) | ● | k. A. | ●● | ● | k. A. | Ludwig-Skala, Scheitelbreite | **Umgesetzt** |  |
| Ehrlicher Verlauf über Monate | Schneller als ein neuer Chat mit ChatGPT | – | – | – | – | – | Vorlage vom letzten Mal, frühere Stufen, Behandlungen sind gemerkt | **Umgesetzt** | Direktvergleich mit ChatGPT ruht bis vor dem Einreichen |

## Widersprüche und Auswahl

- Haar-Wert als Zahl (Hair Snap, Kera, HairKit) gegen ehrliches Urteil: Die Zahl springt von Foto zu Foto. Wir zeigen Stufen in Worten und melden eine Veränderung erst, wenn sie deutlich ist.
- Tägliche Scans und Fotokalender (Kera, Regrow AI) gegen den Takt des Haars: Haar ändert sich in Monaten. Wir fotografieren alle vier Wochen und haken täglich nur die Pflege ab.
- Frisuren und Farben ausprobieren (Kera, Hair Snap) gegen eine schmale App: Das wäre ein anderes Produkt. Wir bleiben beim Verlauf.
- Medikamente abhaken (Regrowl, TrackHair) gegen Schutz: Behandlungen halten wir mit Beginn und Ende fest, Dosis und Auskunft zu Mitteln gehören zum Hautarzt.
