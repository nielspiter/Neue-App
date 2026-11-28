# Soll-Konzept: Stilfaden

Stand: 2026-11-28 · Messlatte-Fassung: 1.2 · Punktzahl: 81 von 100 (A 26,7 + B 20,0 + Soll 34,7), Selbstbewertung des
Bau-Strangs aus Code und Bildschirmfotos; Teststufen 1 bis 3 stehen noch aus

Quelle der Marktdaten: `docs/branche/04-verkaufen-preise.md`, Abschnitt „Stilfaden“ und „Gruppenübergreifende
Lehren“; zu Style DNA zusätzlich `docs/branche/03-koerper-aussehen.md`, Abschnitt „Farbsaison“. Steckbrief:
`docs/WELLE2.md`, Zeile 14. Gruppe der Messlatte: B4.

Übernommen aus der Bauvorgabe `docs/soll/Stilfaden.md`; Stände unten nach dem Bau eingetragen.

**Datenlage: sehr dünn, vorläufig, wird nachrecherchiert.** Zu dieser Nische wurde keine einzige Seite geöffnet.
Fast alles im Marktbericht ist Vorwissen oder Suchtreffer. Nur Style DNA ist belegt (Bericht 03). Vor dem Feinschliff
müssen Acloset, Whering und Indyx im Store nachgelesen werden.

## 1. Für wen und wofür (ein Satz)

Für Menschen, die morgens vor dem Schrank stehen und aus dem, was sie schon besitzen, schneller ein stimmiges Outfit
für den Anlass finden wollen, ohne vorher stundenlang den ganzen Schrank einzupflegen.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Acloset (vorläufig, nur Vorwissen, wird nachrecherchiert) | KI-Vorschläge, automatisches Freistellen der Fotos, Wetter | Obergrenze für Kleidungsstücke, Werbung und Abo-Druck |
| Whering (vorläufig, nur Vorwissen, wird nachrecherchiert) | Weitgehend kostenlos, „Outfit würfeln“ | Technische Fehler, Probleme beim Abgleich zwischen Geräten |
| Style DNA (4,3 bei 7.600 Bewertungen, US; belegt in Bericht 03) | Stilberater mit Kleiderschrank, Farb- und Stiltyp | Bildzuschnitt „grenzwertig unbenutzbar“, fehlende Filter, Extra-Käufe neben dem Abo |

Indyx (unbegrenzter Schrank gratis, Stilberatung durch Menschen), Alta, Stylebook und Cladwell stehen nur als
Vorwissen im Bericht. Die Rangfolge dort ist ausdrücklich eine Einschätzung, kein Beleg.

Bekannteste Hürde der Nische (Vorwissen): Das Einpflegen des Schranks ist mühsam, viele hören nach etwa 20 Teilen auf.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Sofortiger Nutzen beim ersten Outfit-Foto, ohne vorher einen Schrank anzulegen | Rundgang: erstes Foto ergibt Rückmeldung; kein Pflicht-Schritt „Schrank anlegen“ davor | erfüllt: Fragen → Plan → App, 3 Gratis-Rückmeldungen, kein Schrank nötig (`Recipe.swift` `planThenMain`) |
| P2 | Kleidungsstücke aus dem Outfit-Foto erkennen und mit einem Tipp in den Schrank legen | Ergebnis listet erkannte Teile (Art, Farbe); „Alle übernehmen“ legt sie an; jedes Teil ist danach änderbar | erfüllt: Liste „Erkannte Teile“, neue Teile vorausgewählt, ein Knopf legt alle an; jedes Teil im Schrank änderbar (`OutfitResultView.swift`, `GarmentDetailView`) |
| P3 | Kombi-Vorschläge nur aus eigenen Teilen | Vorschlag enthält nur Teile aus dem Schrank; fehlt etwas, steht das als Lücke da, nicht als Kauftipp mit Link | erfüllt: Planer nutzt nur Schrankteile; fehlende Schuhe oder Jacke stehen als „Lücke“ ohne Kauftipp (`TodayView.swift`) |
| P4 | „Heute anziehen“ nach Anlass (Büro, Verabredung, Feier, Freizeit) | Anlass wählen ergibt ein bis drei Vorschläge aus dem Schrank mit Begründung | erfüllt: Anlass und Wetter wählen, drei Vorschläge mit Gründen (`Stilfaden-3-heute.jpg`) |
| P5 | Kosten pro Tragen: Kaufpreis je Teil eintragbar, „heute getragen“ mit einem Tipp, Rechnung auf dem Gerät | Teil mit Preis und drei Trage-Tagen zeigt Preis geteilt durch drei, in Euro | erfüllt: Kaufpreis je Teil, „Heute getragen“, Kosten pro Tragen auf dem Gerät in Landeswährung (`Planner.swift` `WearMath`) |
| P6 | Keine Obergrenze für Kleidungsstücke; der Schrank bleibt auch ohne Abo lesbar und exportierbar | Ohne Abo 60 Teile anlegen möglich; Export als Liste frei | erfüllt: keine Obergrenze im Code; Schrank als Tabelle teilen und Sicherung als Datei ohne Abo |
| P7 | Kein Benutzerkonto; ehrlicher Datenschutz-Satz (siehe Abschnitt 6) | Kein Anmelde-Bildschirm | erfüllt: kein Konto; Datenschutz-Satz in Kamera-Tipps, Plan und Profil |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Der Schrank füllt sich nebenbei aus Outfit-Fotos; nach einer Woche sind die meistgetragenen Teile drin, ohne Fleißarbeit | Sieben Outfit-Fotos ergeben einen Schrank ohne Doppelte; ein schon bekanntes Teil wird wiedererkannt und nur als „getragen“ gezählt | teilweise: KI bekommt die Schrankliste und meldet `owned_match`; wiedererkannte Teile werden nur als getragen gezählt; zusammenlegen von Doppelten möglich. Nicht mit sieben Testfotos geprüft |
| V2 | Rückmeldung freundlich und konkret zur Kleidung, nie zum Körper, ohne Schulnote | Ergebnis ohne Punktzahl; Sätze wie „Die Jacke passt farblich, probier dunklere Schuhe“; Testfotos verschiedener Figuren ergeben keinen Satz über Figur, Gewicht oder Attraktivität | teilweise: keine Zahl und keine Note mehr, nur drei Stufen mit „weil …“; KI-Anweisung verbietet Körper-Aussagen. Testfotos verschiedener Figuren fehlen |
| V3 | Ehrliche Schrank-Zahlen vom Gerät: meistgetragen, nie getragen seit 90 Tagen, Kosten pro Tragen | Übersicht mit drei Listen; Zahlen stimmen mit den Einträgen überein | erfüllt: Bilanz mit Lieblingen, „Seit 90 Tagen nicht getragen“ und Kosten pro Tragen (`Stilfaden-6-bilanz.jpg`) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Obergrenze für Teile, die erst nach viel Eingabearbeit auftaucht | Siehe P6; die Gratis-Grenze liegt bei neuen KI-Auswertungen, nicht beim Schrank | erfüllt: Gratis-Grenze gilt nur für neue KI-Rückmeldungen; Teile ohne Foto eintragen kostet nichts |
| F2 | Aussagen über Figur, Gewicht oder Attraktivität; Note für den Menschen | Siehe V2; KI-Anweisung verbietet es, Testfotos prüfen es | teilweise: Anweisung und Hinweis unter jedem Ergebnis; nicht mit Testfotos geprüft |
| F3 | Kaufempfehlungen mit Provisionslinks | Keine Links zu Läden oder Produkten | erfüllt: keine Links zu Läden; Anweisung verbietet Kaufempfehlungen |
| F4 | Vorschläge mit Teilen, die man nicht besitzt, oder die nicht zusammenpassen | Siehe P3; jeder Vorschlag hat ein „weil …“ | teilweise: Vorschläge nur aus eigenen Teilen; Gründe als Etiketten, aber nicht jeder Vorschlag bekommt einen |
| F5 | Datenverlust beim Gerätewechsel | Sicherung als Datei über das Teilen-Menü und Wieder-Einlesen, frei ohne Abo | erfüllt: Sicherung als Datei über das System-Menü und Einlesen ohne Doppelte, frei (`Backup.swift`, Test) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 Erstes Ergebnis gratis:** erste Outfit-Rückmeldung vor der Bezahlseite (P1).
- **A7 Sicherheitsstufe:** erkannte Teile mit „sicher / mittel / unsicher“ (Art und Farbe); keine Punktzahl für das Outfit.
- **A8 Begründung:** jede Rückmeldung und jeder Vorschlag mit „weil …“.
- **A9 Gleiches Foto, gleiches Ergebnis:** Rückmeldungen speichern; Testfotos zweimal auswerten.
- **A10 Schlechte Fotos ablehnen:** kein Outfit zu sehen, nur Gesicht, zu dunkel: Absage mit Tipp, zählt nicht mit.
- **A11 Korrigieren und neu auswerten:** Art, Farbe, Marke, Material, Kaufpreis je Teil änderbar; falsch erkannte Teile zusammenlegen oder löschen.
- **A12 Nicht mehr behaupten als das Foto hergibt:** Marke und Material nie aus dem Foto behaupten, nur wenn der Nutzer sie einträgt.
- **A13 Gemessen und geschätzt trennen:** Kaufpreis ist die eigene Eingabe („belegt“); die KI schätzt keinen Kaufpreis.
- **A14 Nächster Schritt:** ein konkreter Tausch („dunklere Schuhe aus deinem Schrank: …“) oder „trag morgen ein Teil aus der Nie-getragen-Liste“.
- **A15 Verlauf und Erinnerung:** Outfit-Tagebuch mit Datum; Erinnerung morgens wählbar.
- **A16 Mehr als ChatGPT:** Schrank, Kosten pro Tragen und Trage-Statistik rechnet das Gerät.
- **A17 Ehrlicher Datenschutz-Satz vor dem ersten Foto:** „Das Foto wird zur Auswertung kurz übertragen und nicht gespeichert. Dein Schrank und alles andere bleiben auf dem iPhone.“ Der Marktbericht schreibt „Daten bleiben auf dem Gerät“; pauschal wäre das nach A17 falsch. Export frei.
- **A18 Fragebogen kurz:** Anlässe und Stilrichtung; beides muss in den Vorschlägen wirken.
- **A20:** Auf den Outfit-Fotos sind Menschen zu sehen. Bewertet wird nur Kleidung; Schutzhinweis und Altersfreigabe passend wählen.
- **Teil B4:** B4.1 sinngemäß (Euro bei Kosten pro Tragen). B4.2 bis B4.4 (erzielte Preise, Inseratstexte, Kartenpreise) passen sachlich nicht und zählen nicht mit; bei der ersten Bewertung so vermerken.
- **Kein Wochenabo im Vordergrund (A4), keine Zusatzkäufe (A5).**

## 7. Kommt aus dem Kern, nicht selbst bauen

- Zustimmung vor dem ersten Foto an den KI-Dienst (A21). Fehlt im Kern noch; als Wunsch in `APP.md`.
- Bezahlseite (A3, A4), Abo verwalten und Kündigen im Profil (A6).
- Kamera-Ablauf (`ScanFlowView`), Abzeichen und Serien, Hinweis-Bildschirm, Menüleiste, Profil.
- Eigene Dateien der App: Schrank, Wiedererkennen von Teilen, Kosten pro Tragen, Sicherung als Datei. Die Preis-Bausteine des Kerns (`Pricing/`) braucht Stilfaden nicht.

## 8. Die fünf wichtigsten Dinge für diese App

1. Nutzen beim ersten Foto und ein Schrank, der sich nebenbei füllt. Das ist die vermutete größte Lücke und trägt das ganze Konzept.
2. Rückmeldung nur zur Kleidung, freundlich, konkret, ohne Note.
3. Wiedererkennen schon bekannter Teile; ohne das wird der Schrank voller Doppelter und Kosten pro Tragen stimmen nicht.
4. Schrank nie einsperren: keine Obergrenze, Export und Sicherung frei.
5. Die Konkurrenz nachrecherchieren, bevor weiter geschärft wird; dieses Papier steht fast nur auf Vorwissen.

## 9. Widersprüche zum Steckbrief

- **„Outfit fotografieren → Bewertung“:** Eine Note für ein Foto mit einem Menschen darauf verletzt leicht und stößt gegen Messlatte A20. Vorschlag: „Rückmeldung“ statt „Bewertung“, ohne Zahl, auch im Store-Text.
- **Brücke zu Wiederwert:** Der Marktbericht schlägt vor, selten getragene Teile zum Verkauf vorzuschlagen. Der Steckbrief grenzt aber ab: „behalten statt verkaufen“. Vorschlag: nur die Liste „lange nicht getragen“ zeigen, ohne Verkaufsfunktion und ohne Preis; so bleibt die App eigenständig (Apple 4.3).
- **„Kleiderschrank aus Fotos“:** Laut Vorwissen ist genau das Einpflegen der Grund, warum Nutzer aufgeben. Der Schrank darf deshalb nie Voraussetzung sein, nur Ergebnis (P1, V1).
- **Nähe zu Farbsaison und Style DNA:** Style DNA verbindet Farbtyp und Schrank in einer App. Stilfaden bleibt bei Kleidung und Anlass und baut keine Farbtyp-Analyse.

## 10. Punktzahl (Messlatte 1.2)

Rechenweg: Teil A 21 Punkte (erfüllt 2, teilweise 1, offen 0), auf 40 umgerechnet. Teil B: nur B4.1 passt (laut
Abschnitt 6), trägt die 20. Eigenes Soll 15 Punkte, auf 40 umgerechnet.

### Teil A

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ | erfüllt | Einstieg ohne Bezahlseite vorab, 3 Gratis-Rückmeldungen, unbrauchbare Fotos zählen nicht |
| A2 | offen | Preis nicht im Fragebogen (Kern) |
| A3 ⛔ | teilweise | Kern-Bezahlseite; Abbuchungstag fehlt |
| A4 ⛔ | teilweise | Laut Kern Jahresabo vorausgewählt, kein zweites Angebot; nicht im Rundgang belegt |
| A5 | teilweise | Keine Zusatzkäufe; Mindestwartezeit im Kern |
| A6 | teilweise | Kern-Profil, Kündigen nicht erklärt |
| A7 | erfüllt | Keine Zahl; je Teil „sicher erkannt / mittel sicher / unsicher, bitte prüfen“, dazu Sicherheit des Fotos |
| A8 | erfüllt | „weil …“ je Faden, Stärken, Tausch mit konkretem Teil; Planer-Gründe |
| A9 | teilweise | Rückmeldungen als Looks gespeichert; Stabilität nicht gemessen |
| A10 | teilweise | Kein Outfit, nur Gesicht oder zu dunkel: Absage mit Tipp, zählt nicht; nicht mit Testfotos geprüft |
| A11 | erfüllt | Im Ergebnis: Name, Art, Farbe, Material je Teil korrigieren, „nicht im Bild“, Freitext; „Neu auswerten“ mit demselben Foto (zählt nicht als Auswertung, höchstens 2-mal) oder „Nur übernehmen“. Im Schrank: Art, Farbe, Wärme, Anlässe, Preis, zusammenlegen, löschen |
| A12 ⛔ | teilweise | Material nur vom lesbaren Etikett, Marke nur bei lesbarem Logo; keine Testfotos mit Fallen |
| A13 | erfüllt | Kaufpreis ist eigene Eingabe, die KI schätzt keinen Preis; Ergebnis als KI-Einschätzung gekennzeichnet |
| A14 | erfüllt | Tausch-Vorschlag mit Teil aus dem Schrank; „Trage ich heute“; Schläfer-Hinweis |
| A15 | erfüllt | Looks-Verlauf mit Datum, Serie, Morgen-Erinnerung wählbar |
| A16 | erfüllt | Kombi-Planer, Kosten pro Tragen, Tabelle und Sicherung auf dem Gerät |
| A17 | erfüllt | Satz als erster Kamera-Tipp, im Plan und im Profil; Export und Sicherung frei |
| A21 ⛔ | offen | Zustimmung vor dem ersten Foto fehlt im Kern |
| A18 | erfüllt | 5 Fragen; Anlass, Stil, Farben und Ziel gehen an die KI, Schrankgröße setzt das Fahrplan-Ziel |
| A19 ⛔ | teilweise | Kein Bericht Stufe 1; große Schrift nicht geprüft |
| A20 ⛔ | teilweise | Eigene Zeile in `VARIANTEN.md`, eigene Bildsprache (Nähte, Farbtupfer, Fäden), keine Note für Menschen; Altersfreigabe noch nicht gesetzt; Fotovergleich mit Schwester-Apps fehlt |

Summe: 28 von 42 = **26,7 von 40**.

### Teil B (B4)

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B4.1 sinngemäß: Euro bei Kosten pro Tragen | erfüllt | Landeswährung, Deutsch zuerst |
| B4.2 bis B4.4 | passen nicht | Keine Verkaufspreise, keine Inserate, keine Karten |

Summe: **20 von 20**.

### Eigenes Soll

11 erfüllt, 4 teilweise (V1, V2, F2, F4): 26 von 30 = **34,7 von 40**.

### Ergebnis

- **Summe: 81 von 100** (Grundniveau erreicht; Einreichen erst ab 85 ohne offenen Sperrpunkt)
- Offene Sperrpunkte: A21 (offen, Kern), A3, A4, A12, A19, A20 (teilweise)
- Offene Pflichtpunkte: keine

## 11. Nächste Runde

1. Testfotos (Stufe 2): verschiedene Figuren (keine Körper-Aussage), nur Gesicht, dunkel, sieben Outfits mit
   wiederkehrenden Teilen (Wiedererkennen, V1).
2. „Korrigieren und neu auswerten“ im Ergebnis (A11).
3. Jeder Planer-Vorschlag mit mindestens einem Grund (F4).
4. Konkurrenz im Store nachlesen (Acloset, Whering, Indyx).
5. Kern-Wünsche: A21, A2, A3, A6.

## 12. Verlauf

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben |
| 1 | 2026-11-28 | 81 | Nach Bauvorgabe: keine Note mehr, Stufen mit „weil“, Sicherheit je Teil, Wiedererkennen bekannter Teile, Lücken statt Kauftipps, Teile ohne Foto, Sicherung und Einlesen, Zusammenlegen, 90-Tage-Liste, Datenschutz-Satz vor der Kamera |

## Runde 2 (2026-11-28, nach Gegenprüfung 60,9)
- Wochenabo aus dem Rezept entfernt (nur Jahr und Monat, A4).
- Ein Datenschutz-Satz überall (Kamera, Plan, Profil, Kern-Profiltext): „Das Foto und die Namen deiner Teile werden zur Auswertung kurz übertragen und nicht gespeichert, alles andere bleibt auf dem iPhone.“ (A17)
- Keine „Stil-Note“ und kein „bewerten lassen“ mehr in Texten; Bezahlseite mit kurzen Zeilen ohne Worttrennung.
- Dunkler Modus: helleres Pflaume als Akzent, dunkle Schrift auf Akzentflächen.
- Sicherung enthält jetzt die kleinen Fotos der Teile (Test `testBackupKeepsPhotos`).
- A11 „Korrigieren und neu auswerten“ im Ergebnis (Tests `testCorrections…`, Proxy-Test).
- Altersfreigabe: geplant 4+ (keine Inhalte über Körper, keine Käufe Dritter); wird beim Einreichen in App Store Connect gesetzt.
