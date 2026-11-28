# Erlebnis-Kennzahlen: Spaß, Nutzen, Finden, Wiederkommen

Stand 2026-11-28 · Vorschlag des Strangs „Funktionen der Konkurrenz-Apps vergleichen“ an den Messlatten-Strang
(„Apps zum Branchenführer optimieren“). Gilt erst, wenn er in `docs/MESSLATTE.md` und `docs/SCHLEIFE.md` übernommen ist.

**Anlass (Inhaber, 28.11.):** Die bisherigen Kennzahlen (Kontrast, Startzeit, Abstürze, Erkennungsrate) sind
Standard. Sie sagen, ob die App *funktioniert*, nicht, ob man sie *gern benutzt*. Gesucht sind Zahlen für Gefühl und
Nutzen, mit einem menschlichen Anteil.

**Ehrliche Grenze vorweg.** Ob etwas Spaß macht, weiß am Ende nur ein Mensch. Maschinen können drei Dinge:
(1) zählen, was Spaß und Nutzen nachweislich verhindert (Umwege, Wartezeit, Unterbrechungen, leere Ergebnisse),
(2) Varianten und Konkurrenten nach festen Regeln *vergleichen* und (3) schlechte Lösungen aussortieren. Simulierte
Urteile sind deshalb immer **Abstände** („besser oder schlechter als die beste Konkurrenz-App“), nie absolute
Wahrheiten. Die fünfte Gruppe unten (echte Menschen) ist der Beweis; die ersten vier sind der Filter davor.

## Die Erlebnis-Zahl (0 bis 100)

Zweite Zahl neben der Messlatte, je App. Fünf Gruppen zu je 20 Punkten. Jede Kennzahl hat eine Schwelle; erreicht =
volle Punkte, halb erreicht = halbe, sonst 0. Solange Gruppe 5 nicht gemessen ist, ist die Zahl bei 80 gedeckelt und
heißt „vorläufig (ohne Menschen)“.

| Gruppe | Frage des Nutzers | Punkte |
| --- | --- | --- |
| 1 Nutzen | „Hat mir das etwas gebracht?“ | 20 |
| 2 Finden | „Komme ich sofort dahin, wo ich hin will?“ | 20 |
| 3 Gefühl | „Macht das Spaß, fühlt sich das gut an?“ | 20 |
| 4 Wiederkommen | „Warum sollte ich morgen wieder öffnen?“ | 20 |
| 5 Menschen | Urteil echter Personen | 20 |

## Gruppe 1: Nutzen

| Nr. | Kennzahl | Schwelle (Start) | Wie gemessen |
| --- | --- | --- | --- |
| N1 | **Zeit bis zum ersten echten Nutzen.** Sekunden vom ersten Öffnen bis zu einem Ergebnis, mit dem man etwas tun kann (nicht: bis irgendein Bildschirm erscheint) | unter 60 s, und schneller als die schnellste Konkurrenz-App laut Video | Rundgang-Roboter; Konkurrenz aus Store-Videos gestoppt |
| N2 | **Handlungsquote.** Anteil der Testfoto-Ergebnisse mit genau einem klaren nächsten Schritt, der eine Zahl, ein Datum oder eine fertige Sache enthält („für 24 € bei Vinted einstellen“, nicht „Preis vergleichen“) | mindestens 90 % | Testfotos; Prüfregel: Schritt enthält Verb + Zahl/Datum/Dokument. Ebenso richtig ist ein klarer Prüfschritt, wenn die Entscheidung nicht möglich ist („bitte das ganze Etikett fotografieren“) |
| N3 | **Besser als die Frage an ChatGPT.** Dasselbe Foto mit einer Ein-Satz-Frage an eine allgemeine KI; zwei Prüfer wählen blind das hilfreichere Ergebnis | wir gewinnen in mindestens 7 von 10 Fällen | 10 Testfotos je App, Blindvergleich (Zweitmodell + simulierte Nutzer), wenige Cent |
| N4 | **Nutzen in Zahlen sichtbar.** Anteil der Ergebnisse, die dem Nutzer seinen Gewinn selbst zeigen (gesparte Euro, gewonnene Minuten, abgewendetes Risiko) und eine Summe über die Zeit („bisher 86 € herausgeholt“) | Ergebnis: mindestens 80 %; Summe im Verlauf vorhanden | Bildschirmfotos |
| N5 | **Funktions-Abdeckung gegen den Bestand.** Anteil der Funktionen mit Urteil „übernehmen“ oder „besser machen“ aus `docs/branche/funktionen/<App>.md`, die unsere App erfüllt | 100 % der Muss-Funktionen, 70 % aller; dazu mindestens 2 Funktionen, die keine Konkurrenz-App hat | Funktionstabelle, Spalte „Wir heute“ |
| N6 | **Ballast.** Zahl der Funktionen oder Anzeigen in der App, die in der Funktionstabelle „weglassen“ heißen oder gar nicht vorkommen | 0 | Abgleich Bildschirmfotos gegen Tabelle |

## Gruppe 2: Finden

| Nr. | Kennzahl | Schwelle (Start) | Wie gemessen |
| --- | --- | --- | --- |
| F1 | **Erster Tipp richtig.** Fünf feste Aufgaben je App (z. B. „Ergebnis von gestern öffnen“, „Marke berichtigen“, „als Datei teilen“, „Abo kündigen“, „neues Foto“). Der Prüfer sieht nur das Bildschirmfoto und nennt die Stelle, die er antippen würde | mindestens 4 von 5 beim ersten Tipp richtig, je Rolle | simulierte Nutzer (5 Rollen), Gegenprüfung; später echte Tester |
| F2 | **Umweg-Faktor.** Tipps bis zum Ziel geteilt durch den kürzesten Weg, über die fünf Aufgaben | höchstens 1,3; jede Hauptfunktion in höchstens 3 Tipps | Rundgang-Roboter |
| F3 | **Fünf-Sekunden-Test.** Startbildschirm und Ergebnis je fünf Sekunden: „Wofür ist das? Was ist die wichtigste Aussage? Was tust du als Nächstes?“ | 3 von 3 Antworten richtig bei 4 von 5 Rollen | simulierte Nutzer nur mit dem Foto, ohne Vorwissen |
| F4 | **Kernaussage zuerst.** Die Antwort auf die Frage des Nutzers steht ohne Scrollen im oberen Drittel, in höchstens 25 Wörtern | bei 100 % der Ergebnis-Arten | Bildschirmfotos |
| F5 | **Sackgassen und Unterbrechungen.** Bildschirme ohne erkennbaren Weiter-Weg; Unterbrechungen vor dem ersten Ergebnis (Fragen, Erlaubnis-Fenster, Bezahlseite, Bewertungs-Bitte) | 0 Sackgassen; höchstens so viele Unterbrechungen wie die sparsamste Konkurrenz-App | Rundgang-Roboter, Store-Videos |
| F6 | **Wiederfinden.** Ein Ergebnis von vor 30 Tagen unter 50 Einträgen finden (Suche, Filter, Sortierung) | unter 10 Sekunden oder 3 Tipps | Rundgang mit gefülltem Verlauf |

## Gruppe 3: Gefühl

| Nr. | Kennzahl | Schwelle (Start) | Wie gemessen |
| --- | --- | --- | --- |
| G1 | **Sechs Skalen von 1 bis 7:** Spaß, Nutzen, Vertrauen, Klarheit, Lust wiederzukommen, „würde ich zahlen“. Jede Note braucht eine Begründung an einer Stelle im Foto | Mittel mindestens 5,5; keine Skala unter 4,5 | simulierte Nutzer (5 Rollen); zweiter Durchgang prüft jede Begründung am Foto |
| G2 | **Abstand zum Besten.** Dieselben sechs Skalen auf die Store-Fotos des stärksten Konkurrenten; dazu Blindvergleich Ergebnis gegen Ergebnis | wir liegen auf jeder Skala gleichauf oder vorn; Blindvergleich mindestens 6 von 10 | wie G1; Konkurrenz nur aus Store-Fotos und Videos (kein Installieren möglich, das steht dabei) |
| G3 | **Freude-Momente.** Stellen, an denen die App eine gute Nachricht feiert oder überrascht (Entdecken-Moment beim Ergebnis, „bisher gespart“, Serie, Abzeichen, kleine Bewegung, spürbares Tippen). Keiner davon darf künstlich warten lassen | mindestens 1 beim ersten Ergebnis, mindestens 3 in der ersten Woche | Rundgang, Durchsicht |
| G4 | **Ärger-Momente.** Stellen, die laut Konkurrenz-Bewertungen wütend machen: Bezahlseite vor Nutzen, Bewertungs-Bitte vor Nutzen, Werbung, Zwangs-Anmeldung, verlorene Eingaben, Belehrungs-Texte | 0 | Abgleich mit der Klage-Liste der Nische in der Funktionstabelle |
| G5 | **Ton.** Sätze kurz und persönlich, kein Amts- oder Werbedeutsch, schlechte Nachrichten mit Ausweg | Mittel höchstens 14 Wörter je Satz; 0 Floskeln aus der Sperrliste; jede schlechte Nachricht hat einen nächsten Schritt | Text-Prüfung über alle `T()`-Texte und 10 KI-Ergebnisse |
| G6 | **Wartegefühl.** Was sieht man während der Auswertung? Echte Zwischenschritte statt Drehkreis; Ergebnis baut sich auf | gefühlte Wartezeit: Rollen schätzen sie im Mittel kürzer als die echte | simulierte Nutzer mit Bildfolge; später echte Tester |

## Gruppe 4: Wiederkommen

| Nr. | Kennzahl | Schwelle (Start) | Wie gemessen |
| --- | --- | --- | --- |
| W1 | **Echte Anlässe.** Gründe, die App erneut zu öffnen, die vom Leben des Nutzers kommen (Frist läuft ab, Preis prüfen, nächste Mahlzeit, Vergleichsfoto fällig), nicht von uns (Serie retten) | mindestens 2 je App, einer mit Datum und Erinnerung | Durchsicht `SOLL.md`, Rundgang |
| W2 | **Zweiter-Tag-Test.** Rundgang mit vorgestelltem Datum (+1 Tag, +7 Tage): Zeigt der Startbildschirm etwas Neues und Persönliches? | an beiden Tagen ja | Rundgang-Roboter mit gestelltem Datum |
| W3 | **Wert wächst mit der Nutzung.** Gibt es eine Sache, die mit jedem Foto wertvoller wird (Sammlung mit Gesamtwert, Verlauf mit Kurve, Vorrat, Mappe)? | ja, auf dem Startbildschirm sichtbar | Bildschirmfotos nach 1, 5, 20 Einträgen |
| W4 | **Zweite Nutzung billiger als die erste.** Tipps für die zweite Auswertung gegenüber der ersten | höchstens die Hälfte | Rundgang-Roboter |
| W5 | **Eigene Bilanz auf dem iPhone.** Die App zählt lokal (nichts verlässt das Gerät): Auswertungen, „hat geholfen“-Antworten, genutzte nächste Schritte. Der Nutzer sieht das als „Deine Bilanz“; Tester können es freiwillig mitschicken | vorhanden; Anteil „hat geholfen“ mindestens 80 % bei Testern | Kern-Baustein (Wunsch an den Kern), TestFlight-Rückmeldung |
| W6 | **Nach dem Start:** Rückkehr an Tag 1, 7, 30, Sterne, Anteil Zahler | besser als der Median der Nische | Zahlen aus App Store Connect (kommen von Apple, kein eigener Server) |

## Gruppe 5: Menschen

Kostenlos über TestFlight-Link (Bekannte), bezahlt nur mit vorherigem Ja des Inhabers (`docs/branche/07-menschen-tests.md`).
Fünf Personen reichen, um die meisten Bedien-Probleme zu finden; für belastbare Zahlen mindestens 20 je App.

Fragebogen nach der ersten Nutzung (zwei Minuten, in jeder App gleich, damit die Apps vergleichbar sind):

| Nr. | Frage | Skala | Schwelle |
| --- | --- | --- | --- |
| M1 | „Wie viel Spaß hat dir das gemacht?“ | 1 bis 7 | Mittel mindestens 5,5 |
| M2 | „Hat dir das Ergebnis etwas gebracht, das du vorher nicht wusstest oder nicht konntest?“ | 1 bis 7 | Mittel mindestens 5,5 |
| M3 | „Wie sehr vertraust du dem Ergebnis?“ | 1 bis 7 | Mittel mindestens 5 |
| M4 | „Wie leicht war das?“ | 1 bis 7 | Mittel mindestens 6 |
| M5 | „Würdest du die App Freunden empfehlen?“ | 0 bis 10 | Empfehler minus Kritiker mindestens +30 |
| M6 | „Wie enttäuscht wärst du, wenn es die App morgen nicht mehr gäbe?“ | sehr / etwas / gar nicht | mindestens 40 % „sehr“ (üblicher Richtwert für „Produkt trifft Bedarf“) |
| M7 | „Was wäre dir das im Monat wert?“ | 0 € / 1 € / 3 € / 5 € / 8 € / mehr | Mittelwert der Antworten über unserem Preis bei mindestens 30 % |
| M8 | „Was hat gefehlt, was hat verwirrt?“ | freier Text | jede Nennung von 2 Personen wird Aufgabe |

Dazu, wo möglich: Beobachtung der ersten Minute (wo zögert die Person, wo tippt sie falsch) und Blindvergleich
unser Ergebnis gegen das des stärksten Konkurrenten.

In der App selbst (lokal, ohne Server): unter jedem Ergebnis ein Tipp „Hat dir das geholfen?“ zusätzlich zu
„War das richtig?“. Das erste misst Nutzen, das zweite Genauigkeit; beide sind verschieden.

## Wie das in die Messlatte passt (Vorschlag)

1. Die Erlebnis-Zahl steht in jedem `SOLL.md` neben der Messlatten-Punktzahl.
2. Stufe „Einreichbar“ (ab 85) zusätzlich: Erlebnis-Zahl mindestens 60 (vorläufig), N1, N2, F1, G4 erfüllt.
3. Stufe „Gemessen“ (bis 92) zusätzlich: Erlebnis-Zahl mindestens 70, N3 und G2 gewonnen.
4. Stufe „Von Menschen bestätigt“ (bis 96) zusätzlich: Gruppe 5 mit mindestens 20 Personen, M6 mindestens 40 %.
5. Neue Teil-A-Punkte, die sich daraus ergeben: „Nutzen in Zahlen sichtbar“ (N4), „Wert wächst mit der Nutzung“ (W3),
   „Hat dir das geholfen?“ und „Deine Bilanz“ als Kern-Bausteine (W5), jeweils in mehreren Ausführungen (Varianz-Regel).

## Was zuerst (billig, ohne Mac, ohne Menschen)

1. N5 und N6 aus den Funktionstabellen (`docs/branche/funktionen/`), entstehen gerade.
2. F1, F3, G1, G2 mit simulierten Nutzern an den vorhandenen Bildschirmfotos.
3. N2 und N3 mit den vorhandenen Testfotos.
4. N1, F2, F5, W2, W4 im Rundgang-Roboter (Test-Strang).
5. Gruppe 5 kostenlos über TestFlight, sobald der Inhaber Tester einladen möchte.
