# Soll-Tabelle: Lächelcheck

Stand 2026-11-30 · erzeugt aus `daten/Laechelcheck.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Zähne fotografieren, im Abstand von Wochen: Werden sie heller? Ehrlich, ohne Versprechen (ab 16)

Die Nische ist fast leer. Die größte reine Zahnfarben-App (Yellow Teeth) hat 170 Bewertungen, in Deutschland hat keine mehr als drei. Ein ganz neuer deutscher Konkurrent trifft unser Konzept fast genau: Enamel (geführter Scan, eine Skala, Woche für Woche). Verglichen wird mit Enamel, WhiteSmile (deutsch, Skala 1 bis 16, Pflege-Begleiter), Tooth Shade Scanner (ehrlichste Wortwahl, fairster Preis), Yellow Teeth (größte, mit Aufhellungs-Routine) und Dental Monitoring (größte Zahn-App überhaupt, aber nur mit Zugangscode der Praxis; Vorbild für die Foto-Einweisung). Die Nachfrage ist die kleinste belegte aller Nischen.

**Unser Preis:** Vorschlag: Monat 3,99 €, Jahr 19,99 €, 7 Tage kostenlos (Jahr etwa 13 % unter Tooth Shade Scanner; fehlt in PREISE.md, so im Steckbrief) · **Geprüfte Punktzahl:** 72,9 von 100 (unabhängiger Prüfer, 28.11.), seitdem gebaut und mit Testfotos geprüft, noch nicht neu bewertet

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| Enamel | Deutschland | neu, noch keine Bewertungen | Woche 7,99 €, Jahr 39,99 € | Hauptvorlage: geführter Scan, eine Skala, Verlauf |
| WhiteSmile | Deutschland | noch keine Bewertungen | mit Werbung gratis; ohne Werbung Monat 5,99 €, Jahr 59,99 € | Skala 1 bis 16, Vorher-Nachher, Pflege-Begleiter |
| Tooth Shade Scanner | international | 4,8 Sterne (11 USA), 5,0 (3 DE) | Woche 5,99 €, Jahr 22,99 € | Ehrlichste Wortwahl, fairster Preis |
| Yellow Teeth | international (USA) | 4,2 Sterne (170 USA) | Woche 3,99 €, Monat 14,99 €, Jahr 69,99 € | Größte reine Zahnfarben-App |
| Dental Monitoring | Deutschland / international | 4,7 Sterne (985 DE), 4,8 (14.239 USA) | keine Käufe, nur mit Praxis | Größte Zahn-App, beste Foto-Einweisung |

## Design und Optik

| Unterkategorie | Merkmal | Enamel | WhiteSmile | Tooth Shade Scanner | Yellow Teeth | Dental Monitoring | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Ergebnis: eine große Stufe, ein Satz in Worten | ●●● „9 / 16“, Satz | ●● 1 bis 16 | ●● | ●● | k. A. | Grobe Gruppe groß (sehr hell bis dunkler), Stufe als Spanne auf eigener Leiste | **Umgesetzt** | Bild „3-ergebnis“ |
| Erscheinungsbild | Eigenes Gesicht (Farbe, Aufbau), auch dunkel gut | k. A. | ● Werbung | k. A. | k. A. | k. A. | Eigene Farbe und Aufbau, dunkle Ansicht gut lesbar | **Gebaut, Test offen** | Vom Prüfer gelobt; Urteil von Niels am iPhone steht aus |
| Erscheinungsbild | Nichts verdeckt Inhalte | k. A. | k. A. | k. A. | k. A. | k. A. | Kamera-Knopf verdeckt keine Zeile | **Teilweise** | Prüfer fand verdeckte Zeilen; Neubau seitdem nicht geprüft |
| Tonfall | Ehrliche Wortwahl („wie die Farbe auf dem Foto erscheint“) | ● wirbt mit „gemessen“ | k. A. | ●●● | ● „in 3 Monaten weißer“ | ●● ärztlich | „So erscheint die Farbe auf dem Foto“, „Handyfoto, kein Messgerät“ | **Umgesetzt** | Vom Prüfer belegt |
| Tonfall | Kein Versprechen in Tagen | ● Aufhellungs-Plan | k. A. | k. A. | – „weißer in 90 Tagen“ | k. A. | Nie „weißer in x Tagen“ | **Umgesetzt** |  |

## Usability

| Unterkategorie | Merkmal | Enamel | WhiteSmile | Tooth Shade Scanner | Yellow Teeth | Dental Monitoring | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Erstes Ergebnis ohne Bezahlen | k. A. | ●● mit Werbung | k. A. | k. A. | – nur mit Praxis | Drei Gratis-Auswertungen, ab dem zweiten Foto der Vergleich | **Umgesetzt** |  |
| Einstieg | Ohne Konto nutzbar | ●●● | k. A. | k. A. | k. A. | – Zugangscode der Praxis | Kein Konto | **Umgesetzt** |  |
| Einstieg | Deutsch | ●●● | ●●● | – | – | ●●● | Deutsch und Englisch | **Umgesetzt** |  |
| Einstieg | Kurzer Fragebogen zu Ziel und Methode | ●●● Quiz, Plan mit Begründung | k. A. | k. A. | k. A. | k. A. | Ziel, Gewohnheiten, Aufhellung, letzter Zahnarzt-Besuch | **Umgesetzt** | Bild „1-fragebogen“ |
| Ablauf | Einweisung vor dem ersten Foto | k. A. | k. A. | k. A. | k. A. | ●●● eigene Schulung | Vier Schritte: Fenster, weißes Blatt, Blitz aus, breit lächeln | **Umgesetzt** | Im Code |
| Ablauf | Wenige Tipper beim nächsten Foto | ●● etwa 2–3, dazu abdunkeln | k. A. | k. A. | k. A. | ● Hochladen dauert | Kamera, Auslöser, Nahaufnahme, Auswerten, Speichern: 5 | **Teilweise** | Am Code gezählt, nicht gemessen |
| Ablauf | Mund-Schablone in der Kamera | k. A. | k. A. | k. A. | k. A. | ●● | Rahmen für den Mund | **Geplant** | Wartet auf den Kern; heute nur Ecken-Rahmen |
| Ablauf | Vorher-Foto durchscheinend in der Kamera | k. A. | k. A. | k. A. | k. A. | k. A. | Letztes Foto halb durchsichtig als Vorlage | **Geplant** | Der Kern kann das schon (Haarbild nutzt es); Lächelcheck gibt das letzte Foto noch nicht an die Kamera |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | Enamel | WhiteSmile | Tooth Shade Scanner | Yellow Teeth | Dental Monitoring | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Ergebnis in Sekunden | k. A. | k. A. | k. A. | k. A. | ● Hochladen dauert Stunden | Zwei bis drei Sekunden im Foto-Test | **Gebaut, Test offen** | Am echten iPhone nicht gemessen |
| Auswertung | Licht beherrschen | ●●● Bildschirm als Licht | k. A. | ● nur Hinweis | k. A. | ●● | Weißes Blatt im Bild, iPhone misst den Farbstich nach | **Teilweise** | Echter Weißabgleich vor dem Senden fehlt (Kern) |
| Auswertung | Farbstich oder Blitz: zählt nicht im Verlauf | ●●● lehnt unstimmige Scans ab | k. A. | k. A. | k. A. | k. A. | Fotos mit Farbstich gelten als „kaum vergleichbar“, gehen in keinen Trend | **Umgesetzt** | Test |
| Auswertung | Gleiches Foto, gleiche Stufe | k. A. | k. A. | k. A. | k. A. | k. A. | Wiederholung stabil | **Umgesetzt** | Foto-Test 29.11.: 11 von 11 |
| Auswertung | Schlechte Fotos ablehnen, zählen nicht | ●●● | k. A. | k. A. | k. A. | ●● | Mund zu, kein Mund, Tierzähne, zu dunkel werden abgelehnt | **Umgesetzt** | Foto-Test 29.11. |
| Auswertung | Einschätzung stimmt bei anderem Licht | ●● | k. A. | k. A. | k. A. | k. A. | Gleiches Lächeln bei Tages- und Lampenlicht in derselben oder der Nachbar-Stufe | **Teilweise** | Licht-Paar ergab verschiedene Stufen; nur günstiges Testmodell |
| Daten | Fotos bleiben auf dem iPhone | ●●● ausdrücklich | k. A. | k. A. | k. A. | – an die Praxis | Alles lokal, Tagebuch wird nie gesendet | **Umgesetzt** |  |
| Daten | Alle Daten löschen mit einem Knopf | ●●● | k. A. | k. A. | k. A. | k. A. | „Alle Daten löschen“ im Profil | **Umgesetzt** |  |

## Funktionsumfang

| Unterkategorie | Merkmal | Enamel | WhiteSmile | Tooth Shade Scanner | Yellow Teeth | Dental Monitoring | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Farbe einschätzen | Zahnfarbe als Stufe auf einer Leiste | ●●● | ●● 1 bis 16 | ●● | ●● | k. A. | Eigene Leiste 1–16 mit Spanne, nicht die Skala der Zahnärzte | **Umgesetzt** |  |
| Farbe einschätzen | Sicherheit der Einschätzung | k. A. | k. A. | k. A. | k. A. | k. A. | Höchstens „mittel“, bis Testfotos das Licht messen | **Umgesetzt** | Test |
| Farbe einschätzen | Ehrlich „unverändert“ | ●●● „keine klare Veränderung“ | – | k. A. | k. A. | k. A. | Veränderung erst über der Schwankung (2 oder 3 Stufen) | **Umgesetzt** | Test |
| Farbe einschätzen | Vergleichbarkeit je Foto | ●● | k. A. | ● | k. A. | k. A. | Karte „Wie vergleichbar ist dieses Foto?“ | **Umgesetzt** | Vom Prüfer belegt |
| Farbe einschätzen | Nachfragen zum Ergebnis | k. A. | k. A. | k. A. | k. A. | k. A. | Frage zum Ergebnis, direkte Antwort | **Geplant** | Der Kern bietet Nachfragen schon (Haarbild, Haltungscheck nutzen es); in Lächelcheck nicht eingebaut |
| Farbe einschätzen | Note für das Lächeln | k. A. | k. A. | k. A. | k. A. | k. A. | Bewusst nicht: keine Note für den Menschen | **Bewusst nicht** |  |
| Farbe einschätzen | Aussagen zu Karies, Zahnfleisch, Stellung | k. A. | k. A. | k. A. | k. A. | ●●● ärztlich | Bewusst nicht: Apple-Regel 1.4.1; nur „mit dem Zahnarzt ansehen“ | **Bewusst nicht** |  |
| Farbe einschätzen | Weiß gemalte Vorschau | k. A. | k. A. | k. A. | k. A. | k. A. | Bewusst nicht: täuscht | **Bewusst nicht** |  |
| Vergleichen und Verlauf | Vorher und nachher nebeneinander | ●● | ●● | ●● | k. A. | k. A. | Erstes oder letztes Foto gegen heute | **Umgesetzt** | Bild „5-verlauf“ |
| Vergleichen und Verlauf | Vorher-Nachher mit Schieberegler | k. A. | k. A. | k. A. | k. A. | k. A. | Schieber über beide Fotos | **Umgesetzt** | Im Code |
| Vergleichen und Verlauf | Verlauf Woche für Woche | ●●● | ●● | k. A. | k. A. | k. A. | Kurve mit Spanne je Foto, Vergleichbarkeit als Punktgröße | **Umgesetzt** |  |
| Vergleichen und Verlauf | Verlauf nach Aufhellungs-Methode | ●●● je Zyklus | k. A. | k. A. | k. A. | k. A. | Bilanz-Karte seit Beginn der Aufhellung | **Teilweise** | Abgleich „im üblichen Rahmen / weniger als üblich“ fehlt |
| Vergleichen und Verlauf | Ursachen-Spur: Tagebuch neben der Farbkurve | – | – | – | – | – | „In den 2 Wochen davor: 14 × Kaffee“, nur als Zusammenhang | **Geplant** | Geplant (V4), erst nach der Entscheidung über den Familien-Verlauf |
| Pflege-Begleiter | Färbe-Tagebuch (Kaffee, Tee, Rotwein, Rauchen) | ●● Getränke heute | ●● | k. A. | k. A. | k. A. | Ein Tipp je Getränk, Wochen-Summe | **Umgesetzt** | Bild „6-tagebuch“ |
| Pflege-Begleiter | Tipps passend zum eigenen Tagebuch | k. A. | k. A. | k. A. | k. A. | k. A. | „Weil du Kaffee trinkst: …“ zuerst | **Umgesetzt** | Test |
| Pflege-Begleiter | Putzen morgens und abends abhaken, Serie | ●●● fünf Zeichen, Serie | ●● | k. A. | ●● Routine | k. A. | Putz-Protokoll mit Serie, Erinnerung morgens und abends | **Umgesetzt** |  |
| Pflege-Begleiter | Aufhellungs-Programm mit Timer und Anwendungen | ●●● Zyklus mit Timer | k. A. | k. A. | ● tägliche Aufgaben, für Kinder ungeeignet | k. A. | Bewusst nicht: Nähe zum Heilversprechen; nur Start und Methode festhalten | **Bewusst nicht** |  |
| Pflege-Begleiter | Fragen-Seite (Kronen, Zahnpasta, Daten) | ●● | k. A. | k. A. | k. A. | k. A. | Kurze Antworten zu Skala, Kronen, Zahnpasta, Daten | **Geplant** | Übernahme-Liste Nr. 5; nicht gebaut |
| Pflege-Begleiter | Kasten „Wann in die Zahnarztpraxis?“ | ●●● | k. A. | k. A. | k. A. | ●●● | Hinweis bei Schmerz oder Schwellung, Kontrolltermin | **Umgesetzt** |  |

## Drumherum

| Unterkategorie | Merkmal | Enamel | WhiteSmile | Tooth Shade Scanner | Yellow Teeth | Dental Monitoring | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erinnern und Weitergeben | Erinnerung zum nächsten Foto | ●● Wochen-Scan | k. A. | k. A. | k. A. | ●● Zwang zu Mitteilungen | Takt 7, 14 oder 28 Tage, freiwillig | **Gebaut, Test offen** | Mitteilungen nur am iPhone prüfbar |
| Erinnern und Weitergeben | Zahnarzt-Erinnerung | k. A. | k. A. | k. A. | k. A. | k. A. | Letzter Besuch, alle 6 oder 12 Monate erinnern | **Gebaut, Test offen** | Test für das Datum; Mitteilung nur am iPhone prüfbar |
| Erinnern und Weitergeben | Kleines Fenster auf dem Startbildschirm (Widget) | ●●● Farbe und Tag | k. A. | k. A. | k. A. | k. A. | Kleines Fenster mit letzter Stufe und nächstem Foto | **Geplant** | Übernahme-Liste Nr. 3; nicht gebaut, kein Widget im Ordner |
| Erinnern und Weitergeben | Export | k. A. | k. A. | k. A. | k. A. | k. A. | Tabelle ohne Farbcode | **Umgesetzt** |  |
| Erinnern und Weitergeben | Verlauf als Blatt für die Zahnarztpraxis | k. A. | k. A. | k. A. | k. A. | ●●● Fotos gehen an die Praxis | Blatt als Datei mit Fotos, Stufen, Methode und Tagebuch zum Mitnehmen | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Erinnern und Weitergeben | Vorher-Nachher als Bild teilen | k. A. | k. A. | k. A. | k. A. | k. A. | Bild mit Hinweis „Handyfoto, keine zahnärztliche Aussage“ | **Gebaut, Test offen** | Teilen an andere Apps nur am iPhone prüfbar |
| Erinnern und Weitergeben | Abzeichen | k. A. | k. A. | k. A. | k. A. | k. A. | Abzeichen für Tagebuch und Fotos | **Umgesetzt** |  |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | Enamel | WhiteSmile | Tooth Shade Scanner | Yellow Teeth | Dental Monitoring | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | Woche 7,99 € | 5,99 € ohne Werbung | Woche 5,99 € | 14,99 € | keine Käufe | 3,99 € (Vorschlag) | **Geplant** | Fehlt in PREISE.md; Frage an Niels offen; bei Apple noch nicht angelegt |
| Preis | Preis im Jahr | 39,99 € | 59,99 € | 22,99 € | 69,99 € | keine Käufe | 19,99 € (Vorschlag) | **Geplant** |  |
| Fairness | Kostenlos testen | k. A. | k. A. | k. A. | k. A. | k. A. | 7 Tage kostenlos, Abbuchungstag als Datum | **Umgesetzt** |  |
| Fairness | Kein Wochenabo, keine Werbung | ● Wochenabo | ● Werbung | ● Wochenabo | ● Wochenabo | ●●● | Nur Monat und Jahr, nie Werbung | **Umgesetzt** |  |

## Schutz

| Unterkategorie | Merkmal | Enamel | WhiteSmile | Tooth Shade Scanner | Yellow Teeth | Dental Monitoring | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verantwortung | „Ersetzt keinen Zahnarzt“, nicht für Kinder | k. A. | k. A. | k. A. | ● Kinder nutzen die Routine | ●●● | Hinweis an jedem Ergebnis, Mindestalter 16 | **Umgesetzt** |  |
| Verantwortung | Keine Produkte, keine Marken | k. A. | k. A. | k. A. | k. A. | ●●● | Keine Produktnamen, keine Links | **Umgesetzt** |  |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | Enamel | WhiteSmile | Tooth Shade Scanner | Yellow Teeth | Dental Monitoring | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Ehrlicher Farbverlauf | Weißabgleich mit einem Blatt Papier, ohne Abdunkeln | ● Raum abdunkeln | – | – | – | – | Blatt neben den Mund, normales Licht | **Teilweise** | Echter Abgleich vor dem Senden fehlt (Kern) |
| Ehrlicher Farbverlauf | Ursache in Worten statt nur Farbe | – | – | – | – | – | Tagebuch und Kurve zusammen erklärt | **Geplant** | Siehe Ursachen-Spur |
| Ehrlicher Farbverlauf | Ehrliche Bilanz je Methode | ● | – | – | – | – | „Im üblichen Rahmen“ oder „weniger als üblich“ | **Teilweise** | Bilanz-Karte steht, Vergleich mit der Erwartung fehlt |
| Ehrlicher Farbverlauf | Schneller als ein neuer Chat mit ChatGPT | – | – | – | – | – | Alle früheren Fotos, Methode, Tagebuch sind gemerkt | **Umgesetzt** | Direktvergleich mit ChatGPT ruht bis vor dem Einreichen |

## Widersprüche und Auswahl

- Licht beherrschen durch Abdunkeln (Enamel) gegen einfache Aufnahme: Abdunkeln ist umständlich. Wir nehmen ein weißes Blatt bei normalem Licht und rechnen auf dem iPhone nach.
- Aufhellungs-Programm mit Timer (Enamel, Yellow Teeth) gegen Ehrlichkeit: Das ist nah an einem Heilversprechen. Wir halten Methode und Start fest und zeigen ehrlich, was sich zeigt.
- Gratis mit Werbung (WhiteSmile) gegen Ruhe: Nie Werbung; drei Auswertungen gratis, Tagebuch, Verlauf und Export immer frei.
- Zahnärztliche Aussagen (Dental Monitoring) gegen Apple-Regel: Nur die Praxis darf befunden. Wir zeigen Farbe und schicken bei Auffälligem zum Zahnarzt.
