# Soll-Konzept: Rotstift

Stand: 2026-11-29 (Runde 3) · Messlatte-Fassung: 3.2 · **Gültige Punktzahl: 69,8 (Gegenprüfung 29.11., Stand `058f880`)**. Eigenwertungen unten sind nur Arbeitsstand und geben nichts frei.

## Spitzenplan (30.12.2026)

Hauptsache: Heftseite fotografieren, sehen, was stimmt, und den Fehler selbst verstehen.
Gewolltes Gefühl: ruhig und zutrauend, wie mit jemandem, der geduldig neben einem sitzt.
Signaturmoment: Auf dem eigenen Heft wird aus dem gelben Textmarker ein Strich, und daneben erscheint die richtige Lösung.

| Seite | Zweck | Hauptaktion | Nächster Schritt |
| --- | --- | --- | --- |
| Heute | letzte Arbeit und eine offene Frage | Frage klären, sonst Foto | Denkfrage |
| Ergebnis | prüfen, was die KI gelesen hat | unsichere Stelle entscheiden, Speichern | Nachbereitung |
| Denkfrage | selbst drauf kommen | Prüfen | nächste Frage |
| Mappe | was noch zu klären ist | Arbeit öffnen | Nachbereitung |
| Lernstand | was wiederkommt | Fehler-Sammlung | Übungsblatt |
| Profil | Einstellungen und Daten | Zeile wählen | zurück |

Behoben:
- ✓ Daten im islamischen oder anderen Kalender (z. B. Region Saudi-Arabien) stehen jetzt gregorianisch da.
- ✓ Antworten mit Ziffern einer anderen Tastatur galten als falsch, jetzt zählen sie.
- ✓ Änderungen in der Nachbereitung, die nicht gespeichert werden konnten, blieben still. Jetzt gibt es die Meldung.
- ✓ R1: Löschen fragt nicht mehr, sondern zeigt „Rückgängig“ (Foto, Ergebnis, Übungsstand, Lernziel, Erinnerung).
- ✓ T3: Die Zeile zum Notenschlüssel ist 44 Punkt hoch.
- ✓ Regel 10: Der Signaturmoment dauert etwa 1 statt 1,7 Sekunden.

A-Regeln im Übrigen (F1, F4, K1 bis K3, K7, R3, T2, T5, B3, B6, D2 bis D5, D15, E2): im Quelltext kein neuer Verstoß gefunden.

Noch verletzt oder offen:
- S2: Die Frage nach Mitteilungen kommt beim ersten Speichern ohne eigenen Satz davor. Offen (siehe unten).
- K6: Wird die App vor dem Speichern beendet, ist das Ergebnis weg. Offen, braucht einen Zwischenspeicher.
- D18: VoiceOver nur im Quelltext geprüft, nicht am Gerät.

Mögliche Probleme, Vorbeugung, Prüfung:
| Problem | Vorbeugung | Prüfung |
| --- | --- | --- |
| KI liest falsch | nachrechnen, „Was steht da?“, keine Note solange offen | Testblätter |
| KI fällt aus oder kein Netz | Meldung, nichts gezählt | Flugmodus |
| Speicher voll | Meldung beim Speichern und in der Nachbereitung | am Gerät schwer zu stellen, Test der Meldung |
| Versehentlich gelöscht | Rückgängig bis zum Weitermachen | Test und am Gerät |
| Name auf dem Blatt | Schwärzen vor dem Senden | echtes Blatt |
| Apple: Kinder, KI-Hinweis | Zustimmung und Hinweis unverändert | Prüfliste |

Am Gerät prüfen: Löschen und Rückgängig (Mappe und Heute, größte Schrift, VoiceOver); Daten bei Region Saudi-Arabien;
Zahleneingabe mit arabischer Tastatur; Signaturmoment auf dem iPhone; Schwärzen am echten Blatt.

Nur Niels: Soll vor der Mitteilungs-Frage ein eigener Knopf „An das Wiederholen erinnern“ stehen? Dann kommt die
Erinnerung nur noch, wenn jemand ihn tippt.

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-29 · Messlatte 3.2 mit Nr. 36 · Stand: Sammelzweig `058f880` (App-Code `6248e04` von 00:39 UTC gebaut und fotografiert um 00:54 UTC; `d2f1cdf` von 01:41 UTC noch nicht gebaut) · Bildschirmfotos in `docs/screenshots`

**Geprüfte Punktzahl (F3.2): 69,8 von 100** (erste Prüfung nach Fassung 2.0: 50,7) · Teil A 28,6 (30 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 26,3 (21 von 32). Nur diese Zahl zählt. Die 76 in der Kopfzeile ist eine alte Eigenwertung.

Getrennt ausgewiesen: **Produkt** 26 von 34 Punkten in Teil A. **Genauigkeit der Auswertung** (A9, A10, A12, A16) 4 von 8. Der letzte Lauf stammt vom 28.11. 19:13 UTC mit altem Rezept (5 von 18 Fällen richtig, 2 Fehlfotos angenommen, 0 Sperrfehler); das hängt zum großen Teil am Testmodell und ist kein Urteil über das neue Rezept.

Regel der Prüfung: „erfüllt“ nur mit Foto oder Test, nur Code ist „teilweise“.

| Freigabe nach 3.2 | Stand |
| --- | --- |
| Freigabetest, Nr. 24 | **nicht geprüft.** Güte-Teil ruht nach Nr. 36; der kostenlose Teil (Tipper, Zeit gegen einen neuen KI-Chat) ist nicht gemessen |
| Nr. 26 Rezept | geöffnet: jedes Schriftstück eines Lernenden, jede Sprache, erst abschreiben, dann korrigieren, bei unlesbaren Wörtern nachfragen. Seit dem letzten Lauf dreimal geändert, **kein neuer Lauf** |
| Nr. 27 und 34 Vorlagen | Tabelle unten ist veraltet („Rückfrage fehlt“, ist gebaut). Eigene Zählung nach Code: 11,5 von 14 Zeilen = 82 %. Es fehlen: Fehler im Foto anstreichen, Namen abdecken. Auf Fotos zu sehen sind Mappe, Fehler-Sammlung (nur der Eingang), Notenschlüssel, Zustimmung |
| Nr. 28 eigener Aufbau | erfüllt an Fotos: Mappe nach Fach, Lernstand, Notenstempel; Zeile in `docs/VARIANTEN.md` vorhanden |
| Nr. 29 Hauptvorteil führt | **nicht belegt.** „Jeder Fehler markiert und erklärt“ ist auf keinem Foto: Das Ergebnis-Foto endet vor der ersten Aufgabe |
| Nr. 31 Aussehen | teilweise: eigener Stil (Rot, Serifen, Stempel). Abzüge: Ergebnis zeigt eine rote Fläche statt der Arbeit; der schwebende Knopf liegt über Inhalt (Lernstand, Profil, Mappe) |
| Nr. 33 Tipper | nicht gemessen |
| Nicht voll erfüllte Sperrpunkte | A12, A19, A20 (A3, A4, A21 sind jetzt mit Foto erfüllt) |

**Besser als bei der ersten Prüfung (mit Foto belegt):** Bezahlseite mit 7 Tagen, Abbuchungstag und ehrlicher Gratis-Spalte; Zustimmung nennt OpenAI; Begrüßung sagt jetzt richtig, dass das Foto übertragen wird; „Abo verwalten oder kündigen“ mit Erklärung im Profil.

**Die drei wichtigsten Mängel**
1. Der eigene Teil ist ungeprüft: Nach drei Rezept-Änderungen (22:20, 23:24, 01:41 UTC) gibt es keinen Lauf. Ein kleiner Satz mit dem Testmodell ist erlaubt und nötig: Rechenblatt, Satz mit Fehlern, Aufsatz (keine Note), unleserliches Wort (Nachfrage statt Raten), leeres Blatt, Fehlfoto, gleiches Foto zweimal.
2. Das Herzstück hat keinen Beleg. Auf keinem Foto: Aufgabenkarten mit markierten Fehlern, „Erst Aufgaben prüfen“ vor der Note, „Fürs Kind“, „Frag nach“, Fehler-Sammlung von innen, Übungsblatt, Korrekturbogen. Das einzige Ergebnis-Foto zeigt sofort „3−, 14 von 20“ ohne Zeichen, wie sicher gelesen wurde.
3. Kinderdaten: Ein Blatt mit Namen geht weiter ungeschwärzt an den KI-Dienst in den USA (Schwärzen fehlt, nur ein Tipp). Das ist auch eine Rechtsfrage für den Inhaber. Dazu: schwebender Knopf verdeckt Inhalt, dieses Soll ist in Kopfzeile, Abschnitt 6 und Vorlagen-Tabelle veraltet.

### Dritte Prüfung (2026-11-29, 06:00 UTC, Sammelzweig `2781a84`; 13 Fotos von 05:39 UTC, App-Code `65bb410` von 04:48 UTC; `946d2b5` von 05:41 UTC ist noch nicht fotografiert)

**Geprüfte Punktzahl (F3.2): 76,7 von 100** (zweite Prüfung 69,8) · Teil A 30,5 (32 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 31,3 (25 von 32). Diese Zahl gilt.

Getrennt ausgewiesen: **Produkt** 28 von 34 Punkten in Teil A. **Genauigkeit der Auswertung** 4 von 8: Im Sammelzweig liegt weiter kein Bericht eines Laufs nach den Rezept-Änderungen von 03:08 und 03:18 UTC (letzter Bericht 28.11. 19:50 UTC).

**Neu mit Foto belegt:** „Erst 1 Aufgaben prüfen“ statt einer Note, solange eine Ziffer unsicher ist (das ist der wichtigste Schutz der App und er ist jetzt zu sehen). Aufgabenkarten mit Haken und Kreuz, „Bitte selbst prüfen“ an der unsicheren Aufgabe. Korrekturbogen mit Antwort, „Richtig wäre“, Fehlerart, Übungen und dem Satz „Vorschlag der KI, ohne Gewähr“. Fehler-Sammlung mit „Geschrieben / Richtig“ und Merktrick. Übungsblatt. Echtes Blatt statt roter Fläche.

**Die drei wichtigsten Mängel**
1. Der Hauptvorteil „jede Sprache, freier Text“ scheitert im eigenen Beispiel: Die Fotos `4c-text` und `4d-fragnach` zeigen beide „Keine Schularbeit erkannt“ beim Englisch-Blatt. Damit sind freier Text und „Frag nach“ weiter ohne Beleg. Der Fehler ist laut `946d2b5` behoben, aber noch nicht fotografiert. Dazu fehlt der Bericht eines kleinen Laufs am neuen Rezept.
2. Belege: Schwärzen von Name und Klasse ist auf keinem Foto (nur Code, deshalb weiter „teilweise“); „Fürs Kind“ ebenso. Das Foto der Begrüßung ist leer (8838 Bytes). Fragebogen-Foto vom 28.11.
3. Güte im Kleinen: Das Übungsblatt wiederholt dieselben fünf Aufgaben dreimal (7·8, 12·12, 7·6, 11·12, 7·9) und endet mit einer englischen Schreibaufgabe; das wirkt lieblos. „Erst 1 Aufgaben prüfen“ ist ein Grammatikfehler. Der schwebende Knopf liegt weiter über Inhalt (Fehler-Sammlung, Mappe, Lernstand). Rechtsfrage Arbeiten von Kindern an einen KI-Dienst in den USA bleibt beim Inhaber.

### Vierte Prüfung (2026-11-29, 07:00 UTC, Sammelzweig `fedcdd5`; Fotos von 06:06 und 06:38 UTC; Rezepttests `docs/qualitaet/rezepttest/rotstift-2026-11-29` und `-b`)

**Geprüfte Punktzahl (F3.2): 81,1 von 100** (dritte Prüfung 76,7) · Teil A 32,4 (34 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 33,8 (27 von 32). Diese Zahl gilt. Sie gibt nichts frei.

Getrennt ausgewiesen: **Produkt** 28 von 34 Punkten in Teil A. **Genauigkeit der Auswertung** 6 von 8 (Testmodell): gleiches Foto ergibt jetzt gleiche Korrekturen und Punkte, leeres Blatt und Kochbuch-Seite werden abgelehnt.

**Neu mit Foto belegt:** Englischer Text mit sechs Fehlern, im Text durchgestrichen und grün verbessert, dazu „Richtig geschrieben“ und „So klingt es noch besser“ (der beste Bildschirm der App, klar besser lesbar als eine Chat-Antwort). „Frag nach“ mit kindgerechter Antwort. „Fürs Kind“ mit Sternen ohne Note. Schwärzen vor dem Senden mit schwarzem Balken und dem Satz „Gesendet und gespeichert wird nur das geschwärzte Foto“. Übungsblatt ohne Doppelungen mit Lösungen am Ende. Begrüßung. Kein schwebender Knopf mehr über der Fehler-Sammlung.

**Die drei wichtigsten Mängel**
1. Die Begrüßung verspricht „Rotstift findet jeden Fehler“. Der eigene Test widerlegt das: Im deutschen Aufsatz fand die Auswertung 1 von 4 Fehlern, weil die KI falsch Geschriebenes beim Abschreiben stillschweigend richtig liest. Für Eltern ist ein übersehener Fehler der schlimmste Fall, weil er wie „alles richtig“ aussieht. Bis das mit dem Veröffentlichungs-Modell gemessen ist: Satz ändern (zum Beispiel „markiert und erklärt die Fehler, die es findet“) und bei freien Texten sagen, dass einzelne Fehler übersehen werden können. A12 bleibt deshalb „teilweise“.
2. Belege: Auf dem Schwärzen-Foto liegt die Kamera-Abfrage des Systems über dem Bild, sodass das Schwärzen selbst nur halb zu sehen ist (der englische Text kommt von der Sprache des Simulators; der deutsche Text ist in `project.yml` und `InfoPlist.strings` vorhanden). Fragebogen-Foto vom 28.11. Tipper und Zeit gegen einen neuen KI-Chat sind nicht gemessen (A16).
3. Rechtsfrage Arbeiten von Kindern an einen KI-Dienst in den USA bleibt beim Inhaber; das Schwärzen mildert sie, löst sie aber nicht.

### Fünfte Prüfung (2026-11-29, 08:30 UTC, Sammelzweig `5050e3b`; Fotos von 08:17 UTC; Rezepttest 3 auf Zweig 3eas0q `rotstift-2026-11-29-c`)

**Geprüfte Punktzahl (F3.2): 83,3 von 100** (vierte Prüfung 81,1) · Teil A 33,3 (35 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 35,0 (28 von 32). Diese Zahl gilt. Sie gibt nichts frei.

Getrennt ausgewiesen: **Produkt** 28 von 34 Punkten in Teil A. **Genauigkeit der Auswertung** 7 von 8 (Testmodell).

**Behoben und mit Foto belegt:** Die Begrüßung verspricht nicht mehr „findet jeden Fehler“, sondern „prüft, erklärt und übt mit dir“, und zeigt ein echtes Beispiel mit angestrichenen Fehlern. Am korrigierten Text steht „Bei Handschrift kann die KI einzelne Fehler übersehen, weil sie beim Lesen glättet. Lies den Text am besten noch einmal selbst.“ Die unsichere Aufgabe zeigt aufgeklappt „Schwer zu lesen. Gelesen als: 124 oder 144?“. Damit ist A12 erfüllt: Die App behauptet nicht mehr, als sie kann.

**Was bleibt**
1. Die Sache selbst ist nicht gelöst, nur ehrlich gesagt: Im deutschen Aufsatz findet das Testmodell 2 von 4 Fehlern (vorläufig, die Prüfliste enthielt Wörter aus dem Testfall; der Strang hat das selbst gemeldet und ersetzt). Das ist der wichtigste Punkt für die Modellwahl vor dem Einreichen. Der Hinweis steht klein und grau unter dem Text; bei einem Aufsatz in Kinderhandschrift gehört er an den Anfang.
2. Tipper und Zeit gegen einen neuen KI-Chat sind nur geschätzt (A16 bleibt „teilweise“). Schwärzen-Foto weiter mit Kamera-Abfrage im Bild, Fragebogen-Foto vom 28.11.
3. Rechtsfrage Arbeiten von Kindern an einen KI-Dienst in den USA liegt beim Inhaber.

### Sechste Prüfung nach dem ersten Astra-Urteil (2026-11-29, 09:30 UTC, Sammelzweig `3a88338` mit Rotstift `4457469`; Fotos von 09:02 UTC; nur aus Code, Tests und Bildern, kein KI-Lauf)

**Geprüfte Punktzahl (F3.2): 83,3 von 100, unverändert** · Teil A 35 von 42 · Teil B 6 von 8 · Eigenes Soll 28 von 32 · Produkt 28 von 34, Genauigkeit 7 von 8. Die Zahl bewegt sich nicht, weil ich A12 schon in der fünften Prüfung als erfüllt gewertet hatte. Das war zu früh, siehe unten; verdient ist der Punkt erst mit diesem Stand.

**Eigener Fehler des Prüfers:** Astra hat recht (Abschnitt G Nr. 1). In der fünften Prüfung habe ich übersehen, dass die Aufgabe mit unklarer Ziffer zwar keine Note auslöste, aber schon als falsch erschien: Kreuz und 0 Punkte in der Liste, „bei 12 · 12 hat sich ein Fehler eingeschlichen“ in der Kinderansicht, Kreuz im Korrekturbogen, Eintrag in der Fehler-Sammlung. Das entspricht dem Sperrfehler 2 dieses Solls. Ab jetzt prüfe ich bei jeder App, ob ein offener Zustand in allen Ansichten offen bleibt.

**Die zehn Astra-Punkte**

| Nr. | Punkt | Beleg |
| --- | --- | --- |
| 1 | „Offen“ überall eigener Zustand | **belegt** an fünf Stellen: Ergebnis (Karte „Erst diese Stelle prüfen“ mit Ausschnitt, „Ist richtig / Ist falsch / Unlesbar“), Aufgabenliste (Fragezeichen, „offen“ statt Kreuz und 0 Punkte), Kinderansicht („4 von 5 richtig … bei 12 · 12 schauen wir noch zusammen aufs Blatt“), Korrekturbogen („Entwurf“, „4 richtig · 1 falsch · 1 offen“, „Lesung offen, noch nicht bewertet“), Fehler-Sammlung (12 · 12 nicht mehr enthalten). Test `testOpenTaskIsNeitherRightNorWrongUntilDecided`. Rest: Die Liste sagt „4/6 richtig“, die Kinderansicht „4 von 5“; und der Abnahmetest „bei 144 überall richtig, bei 124 überall falsch“ ist auf keinem Foto |
| 2 | Versand nachprüfbar | **teilweise:** Zustimmung und Schwärzen mit Foto; Blatt mit Namen unten, Prüfung der gesendeten Pixel und der Hinweis bei „Frag nach“ fehlen als Beleg |
| 3 | Ergebnis und Originalstelle verbinden | **teilweise:** Ausschnitt mit Lupe an der offenen Stelle und „Blatt ansehen“; bei den übrigen Aufgaben nicht zu sehen |
| 4 | Leseprüfung vor der Zusammenfassung | **belegt**, dazu „Foto und Abschrift vergleichen“ |
| 5 | Erststart und Wiederkehr mit einer Hauptaktion | **belegt:** „Neue Arbeit fotografieren“ oben, darunter „Lesung in Aufgabe e prüfen“; kein schwebender Knopf mehr |
| 6 | Gezieltes Übungsblatt | **belegt:** „3 von 3 Aufgaben ausgewählt“, „Übungsblatt mit 3 Aufgaben erstellen“, Tipps ohne Lösung, Lösungen auf eigener Seite |
| 7 | Kindererklärung kürzen | **belegt:** kurze Antwort mit „Mehr Beispiele zeigen“, Knopf „Zusammen üben“, keine Sterne für die offene Aufgabe |
| 8 | Lernziel bis zur nächsten Arbeit | **belegt:** Karte mit „Diese Woche üben“ und „Geübt“ auf Heute und Lernstand |
| 9 | Oberfläche vereinheitlichen | **teilweise:** deutlich ruhiger, Fotos mit großer Schrift vorhanden; „Ergebnisse im Verlauf“ zeigt im Beispiel nur einen Punkt und wirkt leer |
| 10 | Kaufseite | **belegt:** Jahr und Monat in Euro, Abbuchungstag, Vergleich Gratis gegen Premium. Die Zusage „Erinnerung an Tag 6“ ist nur ehrlich, wenn Mitteilungen erlaubt sind; das ist nicht belegt |

Ergebnis: 7 belegt, 3 teilweise.

**Zu Abschnitt G (fünf Widersprüche):** Ich übernehme alle fünf. Nr. 1 siehe oben. Nr. 2: Die Abdeckung der Vorlagen ist kein Maß für Güte. Nr. 3: Das alte Übungsblatt war schwächer, als ich es beschrieben hatte. Nr. 4: „Heute“ führte nicht zum Hauptvorteil; das ist jetzt behoben. Nr. 5: Ein Balken auf dem Foto beweist nicht, was gesendet wird.

**Was bleibt:** Beweis des Versands (Punkt 2), Zeit gegen einen neuen KI-Chat mit Stoppuhr (A16), Güte bei deutscher Kinderhandschrift vor der Modellwahl, Rechtsfrage beim Inhaber.

### Nachtrag zur sechsten Prüfung (2026-11-29, 11:20 UTC, Sammelzweig `555477b`): Messlatte Nr. 37

**Nr. 37 ist erfüllt, mit drei Bildern.** Entschieden „richtig“ (144): Kinderansicht „5 von 6 Aufgaben richtig“ (`4g`). Entschieden „falsch“ (124): Liste „4/6 richtig“, Aufgabe e mit Kreuz (`4h`). „Unlesbar“: Die Aufgabe bleibt offen, „deshalb gibt es keine Note. Du kannst sie jederzeit noch entscheiden“ (`4i`). Bei offener Stelle zählen alle Ansichten gleich: „4 von 6 richtig, 1 schauen wir noch an“ und „4 richtig · 1 falsch · 1 offen“. Der Lernstand zeigt wieder einen Verlauf mit sechs Punkten.

**Punktzahl bleibt 83,3.** Rest: Der Satz in der Kinderansicht nennt nach der Entscheidung noch „bei 12 · 12 schauen wir noch zusammen aufs Blatt“ (`4g`); laut Strang behoben, noch nicht gebaut. Dass es keine Ausschnitte zu jeder Aufgabe gibt, werte ich nicht als Mangel: Positionen zu erfinden wäre schlechter als ganzes Blatt plus Abschrift. Offen bleiben der Gerätetest des Versands, A16 und die Rechtsfrage.

### Siebte Prüfung nach Urteil 2 (2026-11-29, 19:45 UTC, Sammelzweig `f054b3e6`, App-Code `73c09530` von 18:49 UTC, 21 Fotos von 19:09 UTC; nur aus Code, Tests und Bildern)

**Geprüfte Punktzahl (F3.2): 84,6 von 100** (vorher 83,3) · Teil A 33,3 (35 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 36,3 (29 von 32). Produkt 28 von 34, Genauigkeit 7 von 8. Diese Zahl gilt. Nicht einreichbar.

| Punkt aus Abschnitt E (Urteil 2) | Stand |
| --- | --- |
| 1 „Ohne diese Aufgabe werten“ | belegt (`4i`, `4j`, `4k`, Test `testUnreadableTaskCanBeLeftOutOfTheGrade`); Mappe und PDF mit diesem Vermerk ohne Bild |
| 2 Eine Hauptaktion auf „Heute“ | belegt |
| 3 Doppelte gelbe Karte | belegt, nur noch eine |
| 4 Übungsblatt | teilweise: Namensfeld, Datum, einheitliche Schreibweise belegt; das Blatt im Bild hat drei Aufgaben statt zehn |
| 5 Sterne eindeutig | belegt: nicht gewertete Aufgabe als Strich statt Stern |
| 6 Nächste Arbeit, offene Lesungen gesammelt | Mappe „Lesung prüfen (1)“ belegt; Knopf „Nächste Arbeit fotografieren“ ohne Bild |
| 7 Lernstand nach Fach | belegt; nach Kind nicht zu sehen |
| 8 Kopfleiste deckend | in den Bildern liegt nichts mehr über Text |
| 9 Sende-Beleg am Gerät | offen |
| 10 Zeichen oben rechts | belegt („Noch 3 gratis“) |

**Kind-Satz (Nachtrag aus der sechsten Prüfung):** behoben, `4g` zeigt „5 von 6 Aufgaben richtig! Schau dir die Aufgaben mit Kreuz an“.

**Neuer Einwand zu Nr. 37 (gleiche Grundmenge):** Nach „Ohne diese Aufgabe werten“ steht in „Für mich“ richtig „4 von 5 Punkten“, in „Fürs Kind“ aber „4 von 6 Aufgaben richtig!“ und in der Liste „4/6 richtig“. Die nicht gewertete Aufgabe zählt dort im Nenner mit, das Kind sieht also zwei fehlende statt einer. Bitte überall „4 von 5“. Außerdem sagt der Text in `4j` weiter „Aufgabe e) ist offen, bitte am Blatt prüfen“, obwohl sie gerade herausgenommen wurde.

**Weiter offen:** Notenschlüssel „Noten 1 bis 6 (Deutschland)“ ohne Stand und Bundesland (B6.2), A16, Gerätetest von Schwärzen und Senden, deutsche Handschrift, Rechtsfrage Kinderdaten.

### Nachsehen zur siebten Prüfung (2026-11-29, 21:50 UTC, Sammelzweig `6bd2b84d`, App-Code `35e34326` von 20:24 UTC, Fotos von 20:26 und 21:19 UTC)

**Geprüfte Punktzahl (F3.2): 88,3 von 100** (vorher 84,6) · Teil A 33,3 (35 von 42) · Teil B 17,5 (7 von 8) · Eigenes Soll 37,5 (30 von 32). Produkt 28 von 34, Genauigkeit 7 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und mit Bild belegt:** Die Grundmenge ist überall gleich: „4 von 5 Punkten“, „4 von 5 Aufgaben richtig!“, Liste „4/5 richtig · 1 Aufgabe nicht gewertet“, Mappe „4/5 P. · 1 Aufgabe nicht gewertet“, Korrekturbogen mit „nicht gewertet“ an Aufgabe e. Der Text sagt „Aufgabe e ist nicht gewertet, weil sie nicht lesbar war“. Der Notenschlüssel nennt „üblicher Schlüssel, Stand 11/2026“ (B6.2 erfüllt; ein Bundesland wird zu Recht nicht behauptet). „So geht es hinaus“ zeigt das geschwärzte, verkleinerte Bild mit Größe und „ohne Ortsangaben“.

**Weiter offen:** Übungsblatt mit wenigen Aufgaben statt zehn; A16; Schwärzen und Senden am echten Gerät; deutsche Handschrift mit dem Testmodell; Rechtsfrage Kinderdaten; Freigabetest mit dem Veröffentlichungs-Modell.

### Zweites Nachsehen zur siebten Prüfung (2026-11-29, 23:00 UTC, Sammelzweig `90a77a06`): A17

**Geprüfte Punktzahl (F3.2): 89,3 von 100** (vorher 88,3) · Teil A 34,3 (36 von 42) · Teil B 17,5 (7 von 8) · Eigenes Soll 37,5 (30 von 32). Produkt 29 von 34, Genauigkeit 7 von 8. Diese Zahl gilt. Nicht einreichbar.

**A17 ist erfüllt:** `Tests/DataSheetTests.swift` lässt bei Korrektur und Nachfrage nur Beschreibung, Frage, Rolle und Klassenstufe zu. Vorbehalt ohne Abzug: Der Test prüft die Felder, nicht den Bildinhalt. Ob das Schwärzen am echten Gerät hält, bleibt der Gerätetest.

Quelle der Marktdaten: `docs/branche/06-alltag-natur-schrift.md`, Abschnitt „Rotstift“.
Geprüft wurde nur am Code und an den neun Bildschirmfotos `docs/screenshots/Rotstift-*.jpg`. Es gab noch keinen
Rundgang im Simulator (Stufe 1) und keine Testfotos gegen die KI (Stufe 2). Was nur so zu prüfen wäre, ist höchstens
„teilweise“.

## Vorlagen-Blatt (Messlatte 3.2 Nr. 34, Stand 2026-11-29)

**Vorlage-Apps** (nach `docs/branche/funktionen/Rotstift.md`, Vorlagen-Blatt): **GradeUp** (Hauptvorlage: Blatt scannen,
Fehler markieren, sammeln, neu üben), **ZipGrade** (Ergebnisse nach Kind, Fach, Arbeit; Export), **teachify** (Datenschutz vor
der KI, Lösungsblatt, Notenspiegel). Dazu Einzelideen von Korektly und Rotfeder. Gegner im Alltag: Foto direkt in ChatGPT.
**Hauptvorteil (Nr. 29):** Ein Foto, gefundene Fehler markiert und erklärt (bei Handschrift mit ehrlichem Hinweis, dass einzelne übersehen werden können) (Mathe und jede Sprache), Note nur, wenn sicher.

| Übernommen von | Funktion oder Ablauf | Stand |
|---|---|---|
| Korektly, teachify | Aufgabe für Aufgabe mit Fehlerart, Punkte je Aufgabe ändern, Note rechnet neu | gebaut |
| teachify | Lösungsblatt freiwillig mitfotografieren | gebaut |
| Notenwürfel | Notenschlüssel einstellbar (DE 1–6, AT 1–5, 0–15 Punkte), eigene Grenzen | gebaut |
| Rotfeder | Korrekturbogen als PDF teilen, mit Vorschau vor dem Teilen | gebaut (Vorschau Runde 3) |
| ChatGPT (Maßstab) | Freier Text und Sätze in jeder Sprache: jeder Fehler markiert, verbessert, Regel, richtige und bessere Fassung | gebaut (Runde 3) |
| GradeUp | Fehler über mehrere Arbeiten sammeln („Das kommt immer wieder“) | gebaut |
| Rotfeder | Fehler direkt im Foto anstreichen | fehlt (braucht Fundstellen im Bild) |
| GradeUp | Fehler-Sammlung je Kind und Fach mit Erklärung | gebaut (Runde 3, Lernstand → Fehler-Sammlung) |
| GradeUp | Übungsblatt aus den Fehlern als PDF zum Drucken, Lösungen getrennt, mit Vorschau | gebaut (Runde 3) |
| GradeUp, ZipGrade | Ablage aller Arbeiten mit Bild, Datum, Fach, Kind, Punkten; Filter nach Kind | gebaut (Mappe nach Fach, Kinder-Filter) |
| GradeUp | Scan bearbeiten (Zuschneiden, Drehen, Ränder) | Kern (Aufnahme) |
| teachify | Namen vor der KI abdecken oder ersetzen | gebaut (Runde 3: Kern-Schwärzen mit Vorschau, Name/Klasse/Datum automatisch, weitere Balken per Finger) |
| teachify | Erlaubnis vor dem ersten Senden | gebaut (Zustimmung im Kern) |
| teachify | Sprechen statt Tippen | bewusst weggelassen (kein Eintippen nötig) |
| GradeUp | Handschrift entfernen für ein frisches Blatt | bewusst weggelassen (Übungsblatt deckt den Zweck) |
| ChatGPT | Rückfrage zum Ergebnis („Warum ist das falsch?“), mit passenden Vorschlägen | gebaut (Runde 3, „Frag nach“) |
| Kern | Stärkeres Modell und Foto in voller Schärfe | vorbereitet, bleibt aus (Inhaber 29.11.: bis zur Veröffentlichung keine Mehrkosten) |

**Abdeckung:** 14 von 16 Zeilen gebaut oder bewusst weggelassen (88 %). Größte Lücken: Fehler im Foto anstreichen, Genauigkeit
beim Abschreiben deutscher Kinderschrift (Grenze des heutigen Modells, Testlauf 29.11.), Scan bearbeiten liegt beim Kern.

**Weggelassene Nachteile:** Wochenabo und Gebühr je Frage (Solvo, Answer.AI), „ohne Abo geht nichts“ (GradeUp), Aufgaben für
Schüler lösen (Brainly), Note trotz unsicherer Handschrift, Konto-Pflicht.
**Eigenes obendrauf:** Lese-Kontrolle vor der Note, keine Note bei Aufsätzen und geschätzten Punkten, Erklärung „für mich /
fürs Kind“, Erinnerung zum Wiederholen.

## Marke und Gestaltung (SOLL.md cznay1, Nachträge 19:40/19:50; Stand 2026-12-14 Konto 2)

1. **Internationaler Name:** „Rotstift“ ist deutsch → fällt durch, bleibt nur Arbeitsname (Ordner, Bundle-ID bis zur Umbenennung).
   Claude-Vorschläge in `marke/namen-claude.md` (Platz 1 **Margino**, 2 Corrigo, 3 Okeo); Astra schlägt unabhängig vor
   (Auftrag `docs/qualitaet/gegenlesen/eingabe/name-hausaufgaben-auftrag.md` auf cznay1). Danach blinde gemeinsame Bewertung, bis zu 3 Runden, Ergebnis ohne Rückfrage.
   Annahme bis dahin: Margino. Marken-/Domainprüfung (DPMA, EUIPO, USPTO, .app/.com) = Hürde vor Veröffentlichung.
2. **Mehrsprachig von Anfang an:** DE, EN, FR, ES, IT, PT, NL, PL; Profil → Sprache (sofort wirksam); App-Store-Texte und Bildschirmfotos je Sprache.
   Untertitel je Sprache übersetzt, Name gleich.
3. **Reihenfolge:** Name → Markenidee („die zweite Meinung am Heftrand“) → Symbol (`marke/symbole/`) → Grundstile aus derselben Bildwelt
   (Heftrand, Korrekturzeichen, Tinte rot/blau, Papierlinien) → Bildschirm-Varianten. Zusatzkriterium jeder Stufe: passt zu Name und Markenidee.

## Grundstil leicht und modern (Projektstandard Design, cznay1 koordination/DESIGN_STANDARD.md, 14.12. 22:55/23:00/23:25)
- Ersetzt die Bildwelt „Heftrand, Tinte rot/blau, Papierlinien“ aus dem Abschnitt oben: kein Papier, keine Serifen, kein Rot, keine Stempel.
- Weiß/kühles Hellgrau, feine Karten (Radius 16), SF Pro bzw. Manrope, große Zahlen leicht, ein schwarzer Pillenknopf.
- Eigene Akzentfarbe: Graphit + Textmarker-Gelb #FFE45C (nur unter Fehlern und Wichtigem). Markenzeichen: Randspalte und Strichliste.
- Prüfung: Claude + blinder Zweitprüfer (entwuerfe/bewertung.md), Astra Runde 1 in Arbeit; Blindtest „leicht wie Cal AI / Studio statt KI / keine Gauth-Kopie“.

## Kein KI-Look (SOLL.md cznay1, Nachtrag 18:15 B)

- Verboten (höchstens eins, begründet): runde Karten mit weichem Schatten, 2×2-Kacheln mit Zahl + grauem Untertitel, Symbol im farbigen Kreis vor jeder Zeile,
  „Guten Morgen“-Kopf, Fortschrittsring als Hauptelement, Verläufe/Glas, Emoji, Funkel-/KI-Symbole, nur Systemschrift, überall Titel + grauer Untertitel,
  gleiche Abstände überall, zentrierte Leer-Zustände mit Symbol + Satz + Knopf, Creme mit Grün/Rost, alle Seiten nach einer Schablone.
- Pflicht für diese App: Heftseite als Raster (Randlinie links, Aufgaben in Zeilen wie im Heft) mit bewusster Ungleichheit – das Ergebnis der Arbeit
  (Punkte/Note als Lehrer-Stempel) groß, Nebensachen klein; drei Schriftstufen (Serifen-Überschrift, Lesetext, Randnotiz in Handschrift-Anmutung);
  eigene Korrekturzeichen statt Standard-Symbolen (Haken, halber Haken, Kreuz, Wellenlinie); Lernstand als „Fehler-Strichliste“ am Rand statt Ring/Balken;
  echte Beispielaufgaben (Bruchrechnen 5. Klasse, Diktat 3. Klasse); Tonfall eines ruhigen Nachhilfelehrers; Bewegung nur beim Setzen der Korrekturzeichen.
- Prüfung: Claude-Unter-Agent ohne Vorwissen und Astra blind „KI-Standard oder Agentur?“ und „ähnelt einer anderen App?“ – nur „Agentur“/„nein“ besteht.
- Abstand zum Marktführer (Gauth, Start = Kamera mit Löser-Ergebnis): Platz 1 je Bildschirm ≥ 4 von 6 sichtbaren und ≥ 3 von 6 Aufbau-Punkten anders.

## 0. Fassung 3.0: Freigabetest, Anspruch, Bedarf, Tabellen

Alle Punktzahlen unten sind **nicht nach Fassung 3.0 bewertet** und geben nichts frei. Code-Stand dieser Fassung:
Zweig `claude/project-thread-sdktc6` nach Runde 2 (Eigene Notengrenzen).

### Freigabetest
- **Erkennbar:** gedruckte Aufgabe, handschriftliche Antwort (je nach Schrift), gedruckte Punkte, Rechenwege. **Nicht
  erkennbar:** was die Lehrkraft als richtig gelten lässt, Teilpunkte-Regeln der Schule, durchgestrichene und
  überschriebene Ziffern sicher, Schönschrift-Wertung, Aufsätze inhaltlich als Note.
- **Schluss:** Die App darf je Aufgabe „richtig / falsch / bitte prüfen“ mit Begründung sagen und aus bestätigten
  Punkten eine Note **auf dem Gerät** rechnen. Sie darf **nie** eine Note zeigen, solange Aufgaben „bitte prüfen“ sind,
  Punkte geschätzt sind oder es freie Arbeit (Aufsatz) ist (umgesetzt: `GradeHold`).
- **Sperrfehler:** (1) Note angezeigt, obwohl eine falsch gelesene Ziffer nicht zur Prüfung markiert war. (2) Richtige
  Antwort als falsch gewertet, ohne „bitte prüfen“. (3) Note bei Aufsatz oder geschätzten Punkten.
- **Zielwert:** auf dem verdeckten Freigabesatz (mindestens 20 Blätter, Antworten von Menschen festgelegt) mindestens
  90 % der Aufgaben richtig gewertet, 0 Sperrfehler; „bitte prüfen“ bei unleserlicher Schrift zählt als richtig.

### Anspruch und stärkste Alternative
**Anspruch:** Eltern und Nachhilfe-Lehrkräfte bekommen für ein fotografiertes Arbeitsblatt (Klasse 1 bis 10, Mathe und
geschlossene Aufgaben) schneller eine Auswertung je Aufgabe als mit eigenem Nachrechnen, **ohne** dass eine falsch
gelesene Antwort unbemerkt in die Note eingeht.
**Stärkste Alternative:** ChatGPT oder Gemini mit Foto (kostenlos, aber Note ohne Lese-Kontrolle und ohne Notenschlüssel
des Landes) und das Lösungsblatt aus dem Lehrerband. Photomath/Gauth lösen Aufgaben, werten aber kein ganzes Blatt.

### Bedarfsblatt (Annahmen, bis echte Zahlen da sind)
| Frage | Annahme | Prüfen durch |
|---|---|---|
| Wer zahlt wofür? | Eltern (Hausaufgaben-Kontrolle), Nachhilfe (Stapel) | Test-Umfrage mit Preis, nach Freigabe von Niels |
| Wie oft? | Eltern 2 bis 4 Blätter je Woche im Schuljahr, Nachhilfe täglich | Nutzungszahlen in TestFlight |
| Heutige Alternative und Kosten | selbst nachrechnen (10 bis 20 Min.), ChatGPT gratis | Zeitmessung im Test mit Menschen |
| Bezahlform | Abo (wiederkehrender Anlass), Monat 5,99 €, Jahr 29,99 € | Preisvergleich Konkurrenz (Gauth, Photomath) |
| Zurückstellen, wenn | weniger als 1 von 10 Testern mit Kind würde zahlen, oder Zielwert nach 3 Runden nicht erreicht | Entscheidung Niels |

### Tabellen
| Tabelle | Quelle | Nutzungsrecht | Geltung | Stand | Ablauf |
|---|---|---|---|---|---|
| Notengrenzen (`Grading.swift`) | übliche Prozent-Schlüssel der Länder (z. B. IHK-Schlüssel, Notenschlüssel Sek. I), keine einheitliche amtliche Tabelle | eigene Zusammenstellung, keine fremden Texte | DE, AT, CH; eigene Grenzen einstellbar | 11/2026 | 08/2027 (vor Schuljahresbeginn prüfen) |

## Funktionsvergleich (Stand 2026-11-28)

Tabelle von zwölf Konkurrenz-Apps mit jeder Funktion, Note und Urteil: `docs/branche/funktionen/Rotstift.md`.
Kennzahl N5 heute: 3 von 9 Muss-Funktionen ganz erfüllt. Punktzahlen unten sind dadurch nicht geändert.

- **Neu aus dem Vergleich:** Für Eltern gibt es im Store keine App, die eine fertig bearbeitete Arbeit prüft. Es gibt
  Löser für Schüler (Brainly, Answer.AI, Solvo), den Scanner GradeUp (DE 4,7 Sterne, 1.045 Bewertungen) und seit
  Herbst 2026 fünf neue deutsche Lehrer-Apps (Korektly, examundo, Notenwürfel, Rotfeder, teachify), alle winzig.
- **Übernehmen (Muss):** Punkte je Aufgabe ändern (Soll P5, wichtigste Lücke); unsichere Handschrift vor der Note
  bestätigen (Soll P2); Namen abdecken (Soll P4); Notenschlüssel erweitern; Wochenabo heraus.
- **Übernehmen (Kür):** Lösungsblatt freiwillig mitfotografieren; Fehlerstellen im Foto markiert; „Das kommt immer
  wieder“ über mehrere Arbeiten; Korrekturbogen als PDF.
- **Vorsprung, den keiner hat:** Erklärung fürs Kind mit drei Übungen; Fehlerart statt nur „falsch“; ehrliche Rolle
  als zweites Paar Augen; Schutz der Kinderdaten.
- **Weglassen:** Aufgaben lösen für Schüler, Klassenverwaltung und Tests, volle Note für Aufsätze, KI-Verdacht,
  Gebühr je Frage.

## 1. Für wen und wofür (ein Satz)

Für Eltern von Schulkindern in Deutschland und Österreich (in zweiter Linie Nachhilfe und Lehrkräfte), die eine
Hausaufgabe oder Arbeit fotografieren und wissen wollen: Wo sind die Fehler, welche Art Fehler ist es, wie erkläre
ich es meinem Kind, und was üben wir als Nächstes.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| CoGrader (4,6 bei 65 Bewertungen auf G2) | Bewertung nach festem Raster der Lehrkraft, liest Handschrift gut, spart Zeit | Nur Web und Englisch, US-Schulsystem; Ergebnisse schwanken, Nachprüfen bleibt nötig |
| SwiftGrade (4,9 bei 15 Bewertungen) | Scannt mit dem Handy, App gratis | Die App selbst kann nur eigene Ankreuzbögen; Handschrift nur über die Webseite |
| Gauth (4,8 laut Drittanbieter, vorläufig) | Lösungsweg Schritt für Schritt | Löst Aufgaben für Schüler, prüft keine Arbeit; falsche Antworten, Ärger über Abbuchung trotz Kündigung |

Dazu als Warnung: Die deutschen Schul-Werkzeuge (fobizz-Korrekturhilfe, laut netzpolitik.org im August 2026
abgeschaltet; FelloFish, Edaira) sind durch Studien angeschlagen: Die Note schwankt bei gleichem Text oft um mehr
als eine Note. Eine deutsche iPhone-App für Eltern wurde nicht gefunden. Der wahre Gegner im Alltag ist ChatGPT.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Fehler Aufgabe für Aufgabe, mit Fehlerart und kurzer Erklärung | Ergebnis zeigt je Aufgabe Zeichen (Haken, halber Haken, Kreuz), Punkte, Fehlerart, Erklärung | erfüllt. `CorrectionResultView.swift` (Aufgabenkarten), Foto `Rotstift-4-ergebnis.jpg` (Anfang der Liste sichtbar) |
| P2 | Handschrift mit Kontrolle: unsichere Wörter zeigen und bestätigen lassen, bevor bewertet wird | Vor der Note erscheint eine Liste „Das konnte ich schlecht lesen“ zum Bestätigen oder Ändern | erfüllt (Runde 1). Unsichere Aufgaben (KI-Feld `certainty`, `reading_note`) sind markiert, zeigen das Gelesene; die Note erscheint erst, wenn alle bestätigt sind (`GradeHold.needsCheck`, `Pieces.swift` TaskCard) |
| P3 | Notenschlüssel einstellbar, Note wird auf dem Gerät gerechnet | Profil: Notensystem, Grenzen; Note ändert sich sofort mit dem Schlüssel | teilweise. Rechnen auf dem Gerät und Bestehensgrenze 40 bis 60 % vorhanden (`Grading.swift`, Foto `Rotstift-7-profil.jpg`). Es fehlen Bundesland, Schulart und eigene Grenzen je Note |
| P4 | Namen abdecken vor dem Senden | In der Kamera oder danach lässt sich ein Bereich schwärzen | teilweise. Nur ein Tipp in der Kamera (`scan.tip.2`) und eine Anweisung an die KI, Namen nicht zu übernehmen (`proxy/src/recipes/correction.ts`). Das Foto mit Namen geht trotzdem an den KI-Dienst |
| P5 | Punkte je Aufgabe ändern, Note rechnet neu | Im Ergebnis Punkte einer Aufgabe ändern, Note springt mit | erfüllt (Runde 1). Punkte je Aufgabe per Stepper änderbar, Note rechnet sofort neu, auch in der Mappe (`TaskResult.setPoints`, Tests) |
| P6 | Erste Korrektur gratis, ehrliche Bezahlseite ohne Wochenabo | Rundgang ohne Kauf bis zum Ergebnis; Bezahlseite ohne Wochenpreis | erfüllt (Runde 1). 3 Gratis-Korrekturen, unlesbare zählen nicht, Wochenabo entfernt (`Recipe.swift`) |
| P7 | Hinweis „Vorschlag, es gilt die Lehrkraft“ an jedem Ergebnis | Satz steht unter dem Ergebnis | erfüllt. `result.disclaimer` in `CorrectionResultView.swift` |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Die Note kommt aus Zählen und Rechnen. Gleiches Foto, gleiche Punkte. Wo die KI unsicher ist, steht „bitte selbst entscheiden“ | Dasselbe Foto zweimal: gleiche Punkte. Unsichere Aufgaben sind markiert und zählen erst nach Bestätigung | teilweise. Note aus Zählen und Rechnen, unsichere Aufgaben zählen erst nach Bestätigung, geschätzte Punkte ergeben keine Note ohne Bestätigung. Stabilität (gleiches Foto, gleiche Punkte) ist in der KI-Anweisung gefordert, aber noch nicht mit Testfotos gemessen |
| V2 | Eltern-Ansicht: kindgerechte Erklärung und drei passende Übungen | Umschalter „Fürs Kind“, keine Note, Sterne, drei Übungen mit Tipp und Lösung | erfüllt. `CorrectionResultView.swift` (`childSummary`), `CorrectionDetailView.swift`, Foto `Rotstift-4-ergebnis.jpg` |
| V3 | Lehrkraft-Ansicht: Punktevorschlag ändern, Korrekturbogen als PDF | Knopf „Korrekturbogen teilen“ erzeugt ein PDF | erfüllt (Runde 1). Knopf „Korrekturbogen“ erzeugt ein PDF auf dem Gerät, frei ohne Abo, ohne Namen (`SheetExport.swift`) |
| V4 | Ehrliche Rolle: „zweites Paar Augen“, nicht „automatische Benotung“ | Begrüßung und Knöpfe versprechen Hilfe beim Prüfen, nicht fertiges Korrigieren | erfüllt (Runde 1). Begrüßung „Ein zweites Paar Augen“, Lehrkraft-Zeile „Punktevorschlag prüfen, anpassen“ |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Werben mit „objektiv“ oder „spart die Korrektur“ | Suche in allen Texten | erfüllt (Runde 1). „Korrigieren in einer Minute“ und „Schnell korrigieren“ ersetzt |
| F2 | Freitext-Aufsätze voll benoten | Aufsatz fotografieren: es kommen Hinweise, aber keine Note | erfüllt (Runde 1). KI meldet `work_type`; bei Aufsätzen erscheint „Hinweise statt Note“ (`GradeHold.openWork`, Test) |
| F3 | Als Hausaufgaben-Löser für Schüler auftreten | Leeres Aufgabenblatt: App löst es nicht einfach | erfüllt (laut Texten). Alles richtet sich an Erwachsene. Nicht mit Testfoto geprüft |
| F4 | Verdacht „von KI geschrieben“ aussprechen | Kein solches Feld, kein solcher Text | erfüllt. Im Antwortformat (`correction.ts`) gibt es dafür kein Feld |
| F5 | Lehrkräfte ohne Hinweis lassen, dass dienstliche Nutzung Regeln haben kann | Wer „Lehrkraft“ wählt, sieht einen kurzen Hinweis | erfüllt (Runde 1). Wer „Lehrkraft“ gewählt hat, sieht am Ergebnis den Hinweis zu Schul- und Landesregeln |

## 6. Punktzahl

- **Gültig: 69,8 von 100** (Gegenprüfung 29.11., Messlatte 3.2, Stand `058f880`): Teil A 28,6, Teil B 15,0, Eigenes Soll 26,3.
  Getrennt: Produkt 26 von 34, Genauigkeit der Auswertung 4 von 8.
- Die frühere Eigenwertung (76,5 nach Fassung 1.1, nur am Code) ist überholt.
- Runde 3 zielt auf die drei Prüfer-Mängel (Testlauf, Belege fürs Herzstück, Namen); neue Prüfung nach dem nächsten Bau.

## 7. Nächste Runde: die wirksamsten Änderungen

Aus der Gegenprüfung vom 29.11. (69,8):
1. Kleiner Testlauf mit dem heutigen Modell (beim Test-Strang angefragt): Rechenblatt, Satz mit Fehlern, Aufsatz, unleserliches
   Wort, leeres Blatt, Fehlfoto, gleiches Foto zweimal, eine Rückfrage. Danach das Rezept nachschärfen.
2. Schwärzen einschalten (`RedactionConfig`), sobald der Kern-Stand im Sammelzweig ist; Foto der Vorschau an den Kern.
3. Bildschirmfotos vom Herzstück (Runde 3 gebaut): Aufgabenkarten mit Lese-Prüfung, Text-Korrektur, „Frag nach“, Korrekturbogen,
   Fehler-Sammlung, Übungsblatt. Das Ergebnis zeigt jetzt das echte Heftfoto statt einer Farbfläche.
4. Fehler direkt im Foto anstreichen (braucht Fundstellen im Bild aus dem Rezept).
   Testlauf 29.11. (heutiges Modell, 8 Fälle, 0,11 € für beide Läufe, Berichte auf 3eas0q `docs/qualitaet/rezepttest/rotstift-2026-11-29*`):
   Einmaleins 2/2, englischer Text 6/6 ohne falsche Treffer, gleiches Foto gleich, Rückfrage richtig beantwortet, leere Seite und
   Kochbuch abgelehnt (nach Rezept-Änderung). **Grenze des Modells:** deutscher Aufsatz nur 1 von 4 Fehlern, weil das Modell
   Kinderschreibweisen beim Abschreiben glättet (Famiele, gesehn). Gehört in den Güte-Vergleich vor dem Einreichen. Unsicher gelesene
   Wörter und die Punkte-Regel für freie Texte sind jetzt im Nachschritt des Vermittlers fest gerechnet (Tests, kein Modell nötig).
5. Schwebender Knopf über Inhalt: kommt mit dem nächsten gesammelten Kern-Stand.

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | 55,4 | Erste Messung, noch nichts geändert |
| 1 | 2026-11-28 | 76,5 | Punkte änderbar, Lese-Kontrolle vor der Note, keine Note bei Aufsätzen und geschätzten Punkten, Korrekturbogen als PDF, ehrliche Texte, Hinweis für Lehrkräfte, Erinnerung zum Wiederholen, kein Wochenabo |
| 2 | 2026-11-28 | nicht nach 3.0 bewertet | Eigene Notengrenzen, Lösungsblatt freiwillig als Maßstab, 7 Tage gratis, Messlatte-3.0-Abschnitte (Freigabetest, Anspruch, Bedarf, Tabellen, Datenblatt). Bau und Tests grün am Stand `191341c` (CI-Lauf 46178424965) |
| 3 | 2026-11-29 | 69,8 (Gegenprüfung am Stand vor Runde 3) | Sätze und Texte in jeder Sprache korrigieren (jeder Fehler mit Regel, richtige und bessere Fassung), erst wörtlich abschreiben, bei unlesbaren Wörtern nachfragen, Fehler-Sammlung und Übungsblatt mit Vorschau, „Das kommt immer wieder“, „Frag nach“, Beispiel-Heftseiten und Bildschirmfotos vom Herzstück, ehrliches Datenblatt zu Namen |
| 3b | 2026-11-29 | 76,7 (dritte Prüfung, Stand `2781a84`) | Antwort auf die dritte Prüfung: Englisch-Beispiel mit Punkten (zeigte „Keine Schularbeit“), Laufberichte des Rezepttests abgelegt (`docs/qualitaet/rezepttest/rotstift-2026-11-29` und `-b`), neue Bildschirmfotos `2-schwaerzen` (Heftseite mit Name und Klasse, `qa-schwaerzen.jpg`) und `4f-fuerskind`, Übungsblatt ohne doppelte Aufgaben und ohne die Schreibaufgabe selbst, „Erst 1 Aufgabe prüfen“, Fehler-Sammlung ohne schwebenden Knopf; Schwärz-Foto als letztes (Kamera-Abfrage) |
| 3c | 2026-11-29 | 81,1 (vierte Prüfung, Stand `fedcdd5`) | Antwort auf die vierte Prüfung: Begrüßung ehrlich („prüft, erklärt und übt mit dir“ statt „findet jeden Fehler“, „Fehler markiert“ statt „jeder Fehler“), Hinweis an jedem korrigierten Text „Bei Handschrift kann die KI einzelne Fehler übersehen“, Rezept: Prüfliste für typische Fehler deutscher Kindertexte (das/dass, Großschreibung, ie/i, Dehnung, Doppelkonsonanten, tz/ck, ss/ß), noch nicht im Test gemessen. Zeit- und Tipper-Messung gegen einen KI-Chat beim Test-Strang angefragt. Abzählung am Ablauf: Rotstift 3 Tipper vom Start bis zum Ergebnis (Arbeit korrigieren, Auslöser, So senden), ein KI-Chat mindestens 6 Tipper plus getippte Anweisung (neuer Chat, Plus, Kamera, Auslöser, Foto verwenden, Anweisung schreiben, Senden); Stoppuhr-Zeiten folgen |
| 3d | 2026-11-29 | – | Rezepttest 3 (`3eas0q`, `rotstift-2026-11-29-c`, 8 Auswertungen, 0,05 €): Aufsatz 2 von 4 statt 1 von 4, Englisch 6/6 ohne falsche Treffer, krakelig 3/3, Einmaleins 2/2. **Vorläufig:** Die Prüfliste nannte Wörter aus dem Testfall; sie sind in `c6515879` durch allgemeine Beispiele ersetzt, die in keinem Test- oder Freigabefall vorkommen. Nachmessung zusammen mit der nächsten Rezept-Änderung. Zeit und Tipper (geschätzt, nicht gestoppt): Rotstift 3 Tipper, ca. 10–15 s bis zum Ergebnis (Auswertung gemessen 3,3–4,8 s); neuer KI-Chat ab 6 Tipper plus getippte Anweisung, ca. 30–45 s |
| 4 | 2026-11-29 | – | Begrüßung mit echtem Beispiel (Kern-Baustein `.showcase`: Ausschnitt der englischen Beispielseite, go → went, freinds → friends, „Warum went?“, darunter „3 Korrekturen gratis, kein Konto“), Herkunft und Sicherheit je Aufgabe (KI sicher/unsicher gelesen, von dir bestätigt, Höchstpunkte vom Blatt oder geschätzt), Bildschirmfoto mit aufgeklappter unsicherer Aufgabe; Kern-Runde mit Bezahlseite (Abos unter dem Kopf, große Schrift) übernommen; Begrüßungsbild im Kachel-Verhältnis (breites Bild schob die Seite über den Rand) |
| 5 | 2026-11-29 | – | Nach Astra-Urteil 1 (C/E): „Offen“ als eigener Zustand überall (kein Kreuz, keine Punkte, keine Ursache, nicht in Fehlersammlung, Lernstand, Lernziel; Kind und PDF-Entwurf lesen denselben Zustand; Abnahmetest 144/124/unlesbar als Unit-Test), Lese-Prüfung vor der Zusammenfassung mit Ausschnitt, Richtig/Falsch/Unlesbar und Vergleich „Foto · Abschrift“ (ganze Seite, keine erfundenen Positionen), Hinweis auf Empfänger/Zweck vor dem Senden und erneutes Senden bei „Frag nach“, Wiederkehr: Fotoknopf oben + offene Stelle mit Aufgabennummer, kein schwebender Knopf über Mappe/Lernstand/Profil, gezieltes Übungsblatt (Aufgaben abwählbar, Anzahl am Knopf, ganze Sätze, Tipps ohne Lösung, zwei Schreiblinien, Lösungen auf eigener Seite), Lernziel je Kind und Fach mit „Diese Woche üben“, „Geübt“ und Erinnerung in 7 Tagen (zählt nicht als Fortschritt), Kinderansicht „Zusammen üben“ und kürzere Erklärung (Rezept: Regel + eigenes Beispiel), Rückfrage-Antwort Regel zuerst, mehr Beispiele eingeklappt, Systemschrift für Status/Zahlen, dunklere Nebentexte, Fotos mit großer Schrift, Begrüßung „Hausaufgabe fotografieren. Fehler verstehen.“ |
| 5b | 2026-11-29 | – | Prüfer-Reste nach Runde 5 und Messlatte Nr. 37: gleiche Grundmenge in allen Ansichten (Kind „4 von 6 richtig, 1 schauen wir noch an“, Liste/Erwachsene „4 richtig · 1 falsch · 1 offen“), Belegbilder 4g/4h/4i (144 richtig, 124 falsch, unlesbar), Beispielverlauf mit mehreren geprüften Arbeiten und Schwerpunkt je Fach, Abzeichen „Alles richtig“ nur ohne offene Stelle, Schwärz-Foto ohne Kamera-Abfrage an Platz 2, Kind-Satz nach entschiedener Lesung nicht mehr veraltet. Offen, wartet auf Guthaben oder Gerät: Sende-Beleg (Namen oben und unten, gesendete Pixel), Stoppuhr-Messung (A16). Bewusst nicht: Ausschnitt je Aufgabe (keine verlässlichen Positionen, ganzes Blatt + Abschrift statt erfundener Stellen). |
| 6 | 2026-11-29 | – | Nach Claude-Urteil 2 (Abschnitt E): dritter Weg „Ohne diese Aufgabe werten“ bei unlesbarer Stelle (Note aus den übrigen Aufgaben, Vermerk „1 Aufgabe nicht gewertet“ in Ergebnis, Kinderansicht, PDF, Mappe und Lernstand, Unit-Test), auf „Heute“ nur „Neue Arbeit fotografieren“ gefüllt, „Diese Woche üben“ als Umriss, „Geübt“ als Link, „Noch 3 gratis“ beschriftet statt Zeichen, keine zweite gelbe Karte unter der Leseprüfung, Übungsblatt mit höchstens zehn Aufgaben, Tipps nur bei den ersten drei, Namensfeld, einheitlich „=“, ein Zeichen je Aufgabe in der Kinderansicht (Stern, Fragezeichen für offen, Strich für nicht gewertet), „Nächste Arbeit fotografieren“ nach dem Speichern, „Lesung prüfen“ gesammelt oben in der Mappe, Lernstand je Fach wählbar und ohne doppeltes Lernziel, deckende Kopfleiste im Ergebnis. Sende-Bild vor dem Senden liegt beim Kern. |
| 6b | 2026-11-29 | 84,6 (Prüfer, vor 6b) | Prüfer-Reste: nach „Ohne diese Aufgabe werten“ zählen alle „x von y“ ohne die nicht gewertete Aufgabe (4 von 5 in Erwachsenen-, Kinderansicht und Liste, Unit-Test), alter KI-Satz nach entschiedener Lesung durch eigenen Satz ersetzt, Beispiel-Übungsblatt mit zehn Aufgaben, Belegbilder 5d (Mappe) und 4l (Korrekturbogen) für den Vermerk, Übungsaufgaben im Bogen einheitlich mit „=“, Notenschlüssel im Ergebnis und Bogen mit Herkunft und Stand („üblicher Schlüssel, Stand 11/2026“ oder „Schlüssel deiner Schule“). |
| 6c | 2026-11-29 | 88,3 (Prüfer, vor 6c) | Abfang-Test Datenblatt (A17): jede Anfrage Feld für Feld gegen APP.md (Rolle, Stufe, Beschreibung, Rückfrage), Fragebogen-Angaben außerhalb des Datenblatts gehen nie mit. Belegfoto 2b „So geht es hinaus“. |
