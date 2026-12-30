# Soll-Konzept: Ketoblick

## Spitzenplan (30.12.2026)

Die Hauptsache in einem Satz: Ketoblick zeigt am Foto, ob eine Mahlzeit noch in dein Tagesbudget passt und welcher eine Tausch hilft.
Signaturmoment: Beim Tausch schrumpft das Fach der Mahlzeit in der Dose, bis sie hineinpasst.
Gewolltes Gefühl: sicher und klar ("passt" oder "passt nicht"), ohne Lob und ohne Tadel.

### Die Hauptseiten
| Seite | Wofür | Hauptaktion | Nächster Schritt |
| --- | --- | --- | --- |
| Heute | Wie viel passt noch | Mahlzeit fotografieren | Ergebnis ansehen, tauschen, sichern |
| Verlauf | An welchen Tagen war es zu viel | Tag ansehen | Heute weitermachen |
| Ich | Budget, Erinnerungen, Daten | Angabe ändern | Zurück zu Heute |

### Verletzte A-Regeln (Maßstab), Stand heute (im Programm, noch nicht gebaut und nicht auf dem Gerät gesehen)
- ✓ R1 Löschen ohne Zurückholen (KetoComponents.swift:390): jetzt "Rückgängig", auch mit dem alten Tag.
- ✓ K6 "Selbst eintragen" und "Beschreiben" verloren Getipptes (KetoComponents.swift:580 und 748): jetzt Nachfrage.
- ✓ K6 Ungesichertes Ergebnis ging mit dem Kreuz verloren (KetoResultView.swift:324): jetzt Nachfrage.
- ✓ S2 Bei "Mitteilungen nein" sprang nur der Schalter zurück (ProfileScreen.swift:288 bis 300): jetzt Satz und Weg in die Einstellungen.
- ✓ Fehler: Nach Mitternacht standen gestrige Mahlzeiten als "Heute" da (DayClock.swift); ✓ Doppeltipp auf "Noch einmal" trug doppelt ein.
- ✓ Daten auf iPhones mit Region Saudi-Arabien (auch Abbuchungstag, KetoPaywall.swift:21): jetzt gregorianisch.
- Offen, nur am Gerät zu prüfen: D2 und D3 (kleine Beschriftung im Fach, FoodFill.swift:113, kann auf etwa 9 pt schrumpfen; Kaufknopf bei größter Schrift), D4 Kontrast, D18 VoiceOver, F4 ohne Netz.

### Was schiefgehen kann
| Problem | Vorbeugung | So testen |
| --- | --- | --- |
| Technik: Speicher voll, neuer Tag, Zeitzone | Meldung beim Sichern; Tag läuft mit | UndoTests; Uhr am Gerät verstellen |
| Bedienung: Löschen nur durch langes Drücken zu finden | VoiceOver-Aktion vorhanden; Löschtaste im Bearbeiten wäre möglich | Fünf Fremde fragen |
| Recht und Schutz: Schwangerschaft, Medikamente, Essstörung | Hinweise unter der Dose, nie abschwächen | Fragebogen mit jeder Angabe durchgehen |
| Recht und Schutz: Plan liest sich wie ärztlicher Rat | "keine medizinische Beratung", ab 18; Quelle noch prüfen | Rechtsprüfung |
| Apple-Prüfung: Gesundheit, Preisangaben | Spannen statt Gewissheit, ehrliche Bezahlseite | Prüfliste vor dem Einreichen |
| KI-Ausfall oder kein Netz | Selbst eintragen und Etikett rechnen auf dem Gerät | Flugmodus |
| Daten: iPhone verloren | Export; keine Cloud | Export öffnen |

### Am Gerät prüfen
Rückgängig-Leiste über den Knöpfen bei größter Schrift und im Dunklen; App über Mitternacht offen lassen; Nachfragen beim Schließen; Mitteilungen ablehnen.

### Entscheidungen nur für Niels
1. Preise: Vorschlag 39,99 € im Jahr und 7,99 € im Monat (Bildbeispiele zeigen andere Zahlen).
2. Name "Ketoblick" auf Markenrecht prüfen lassen.
3. Rechtsprüfung für strenge Ernährungsform und Altersfreigabe 18+.
4. Übersetzungen von Muttersprachlern lesen lassen; Freigabe-Lauf und Ja zum Einreichen.


Stand: 2026-11-28 abends · Messlatte-Fassung: 1.2 · Punktzahl: **80 von 100** (Selbstbewertung des App-Strangs nach Code und Tests; nicht einreichbar. Offene Sperrpunkte: A3, A4 (Belegfoto), A12/A19 (Testfotos, Rundgang), A21 (Kern))

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · **Fassung 3.0** · Code-Stand: Sammelzweig `88643df` (App-Code `65ad391`, 20:00 UTC) · 15 Bildschirmfotos: 3 neuer als der Code (21:02 UTC: Ergebnis hell, dunkel, große Schrift), 9 von 19:59 UTC (eine Minute vor dem letzten Commit, gezählt), 3 von 19:00 UTC (Plan, Woche, eine Fragebogen-Seite, nicht neu gezählt)

Geprüft wurden alle Bildschirmfotos, die Texte, das Rezept und die gesendeten Angaben. „Erfüllt“ nur mit Foto oder
Test; nur Code zählt als „teilweise“. A17 höchstens „teilweise“, bis das Datenblatt am gebauten Stand geprüft ist. „3 Tage“ auf dem Bezahlfoto ist ein Kern-Fehler und nicht gezählt.

**Geprüfte Punktzahl (F3.0): 74,7 von 100** (Selbstbewertung: 80 nach Fassung 1.2) · Teil A 30,5 (32 von 42) · Teil B 12,5 (5 von 8) · Eigenes Soll 31,8 (27 von 34)

| Freigabe nach 3.0 | Stand |
| --- | --- |
| Freigabetest (verdeckte Fotos, Sperrfehler) | **nicht geprüft** (nicht „durchgefallen“): es gab noch keinen Lauf |
| Sperrfehler und Zielwert im Soll festgelegt | vorhanden, mit Regel „Versprechen verkleinern“ |
| Anspruch formuliert | vorhanden |
| Datenblatt in `APP.md` | vorhanden, am gebauten Stand noch nicht geprüft |
| Nicht voll erfüllte Sperrpunkte | A4, A12, A19, A20 |

**Belegt und gut:** Größte Zahl ist eine Spanne („43–79 g“) mit „Ungefähre Schätzung“. Die Begrüßung sagt genau, was mitgeschickt wird (Keto-Stil, Rest-Budget, was man nicht isst). Budget-Ampel nach der Mahlzeit, Tausch mit Spanne und „Übernehmen“, „Morgen ist ein neuer Tag“ statt Tadel, Budget frei wählbar, Zustimmung mit Namen des KI-Dienstes, Kündigen und Gratis-Rest im Profil, dunkle Ansicht, kein Wochen-Abo. Als einzige App bisher mit Fotos in großer Schrift.

**Die drei wichtigsten Mängel**
1. Der Freigabe-Lauf fehlt: Ob der wahre Wert bei echten Mischgerichten in der Spanne liegt und ob eine gesüßte Soße nie „passt“ ergibt, ist nie gemessen. Das Ergebnis im Foto ist ein Beispiel (A12 teilweise).
2. Die Fotos in großer Schrift zeigen Fehler: Im Ergebnis steht „43–79 g“ und darunter noch einmal „g Netto-Kohlenhydrate“, auf „Heute“ ist „Beschreiben statt fotografieren“ von der Menüleiste abgeschnitten. Gut, dass es geprüft wird; bestanden ist es so nicht (A19 teilweise).
3. Der Plan nennt genaue Tageswerte („111 g Eiweiß, 204 g Fett, 2.400 kcal“) und gibt Rat zur Umstellung („ruhig salzen“). Bei einer strengen Ernährungsform für Erwachsene braucht das eine Quelle mit Stand im Bildschirm und gehört zur 18+-Rechtsprüfung des Inhabers. Die Überschrift der Bezahlseite „Bleib jeden Tag unter 30 g“ liest sich wie eine Vorgabe; die Liste darunter sagt nicht, was gratis bleibt. Preis wird erst auf der Bezahlseite genannt (A2 offen).

### Zweite Prüfung (2026-11-29, Fassung 3.2 mit Nr. 36 und Nr. 37)

Stand: Sammelzweig `f89b634`, App-Code `3f187f06` (29.11. 17:55 UTC, davor Nr.-37-Umbau `d33f75e9`). Fotos „Heute“, „Ergebnis“, „Woche“, große Schrift und dunkel sind von 17:54 UTC und gelten. „Plan“ und „Weg“ sind vom 28.11. und älter. Einen Freigabe-Lauf gibt es nicht (keine Datei `keto.freigabe.json`). Guthaben leer, deshalb nur Code, Tests und Bilder.

**Geprüfte Punktzahl (F3.2): 79,3 von 100** (erste Prüfung 74,7 nach 3.0) · Teil A 31,4 (33 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 32,9 (28 von 34). Getrennt: Produkt 29 von 34, Genauigkeit 4 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und belegt:** Die Bezahlseite sagt, was gratis bleibt, und nennt Preis und Gratis-Tage; der Fragebogen nennt den Preis vor dem Plan. Kündigen steht im Profil. In großer Schrift steht „g“ nicht mehr doppelt. Einstieg führt nach dem Plan in die App, nicht zur Bezahlseite.

**Nr. 37 (Unsicheres bleibt unsicher):** Mit Bild belegt auf „Heute“ („Enthält Schätzungen: heute zwischen 6 und 14 g netto gegessen“, Summe mit „≈“) und in der Woche („≈ 19 g netto“). Der Test `testEstimateStaysUncertainDownstream` belegt Summe und Export. Zwei Lücken bleiben:
1. Im Ergebnis steht oben die Spanne „43–79 g“, darunter aber „71 von 30 g netto“ und „≈ 203 %“ als eine feste Zahl. Auch die Budget-Ampel nach der Mahlzeit sollte die Spanne zeigen.
2. Die Balken und die Zählung „6 grüne Tage“ in der Woche unterscheiden geschätzte Tage nicht von eingetragenen.

**Weitere Mängel**
1. „−36 bis 54 g“ beim Tausch liest sich wie „von minus 36 bis plus 54“. Besser „36 bis 54 g weniger“.
2. Kein Freigabe-Lauf, also keine Messung, ob der wahre Wert in der Spanne liegt (nach Nr. 36 kein Abzug, A12 bleibt „teilweise“).
3. Größte Schrift: Das Foto der Bezahlseite zeigt nur den Kopf, der Kaufknopf ist nicht zu sehen. Auf „Heute“ liegt „Beschreiben statt fotografieren“ weiter an der Menüleiste (A19 teilweise).
4. Offen wie bisher: Quelle mit Stand für die Tageswerte im Plan (kein neues Foto), Rechtsprüfung 18+ und strenge Ernährungsform durch den Inhaber.

### Nachsehen zur zweiten Prüfung (2026-11-29, 19:10 UTC, Sammelzweig `431784b5`, App-Code `3b711640` von 18:19 UTC, Fotos von 18:36 UTC)

**Geprüfte Punktzahl (F3.2): 80,5 von 100** (vorher 79,3) · Teil A 31,4 (33 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 34,1 (29 von 34). Produkt 29 von 34, Genauigkeit 4 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und mit Bild belegt:** Die Budget-Ampel im Ergebnis zeigt „49 bis 93 von 30 g netto“ und „≈ 143 % bis 263 %“. Die Ersparnis heißt „36 bis 54 g weniger“. Auf „Heute“ liegt der Knopf frei über der Menüleiste. Nr. 37 hält damit in Ergebnis, Heute, Woche und Export.

**Rest:** In der Woche sind im Beispiel alle Balken hell, und nirgends steht, was hell bedeutet. Bitte eine kurze Zeile („hell = enthält Schätzungen“) und ein Beispiel mit beiden Arten. Sonst gilt die Liste der zweiten Prüfung: kein Freigabe-Lauf, Kaufknopf bei größter Schrift ohne Bild, Quelle im Plan, Rechtsprüfung.

**Nachtrag 19:30 UTC (Sammelzweig `dd01803f`, Foto `5-woche` von 18:56 UTC):** Der Rest ist behoben und belegt. Drei kräftige und vier helle Balken, darunter „Helle Balken: Tag enthält Schätzungen, Höhe ist die Mitte der Spanne“. Punktzahl bleibt 80,5. Kleiner Rest ohne Abzug: „6/7 grüne Tage“ zählt geschätzte Tage wie genaue.

### Zweites Nachsehen (2026-11-29, 22:20 UTC, Sammelzweig mit `c1e960eb`): A17

**Geprüfte Punktzahl (F3.2): 81,5 von 100** (vorher 80,5) · Teil A 32,4 (34 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 34,1 (29 von 34). Produkt 30 von 34, Genauigkeit 4 von 8. Diese Zahl gilt. Nicht einreichbar.

**A17 ist erfüllt:** `Tests/DataSheetTests.swift` fängt jede Anfrage ab und lässt nur die Felder des Datenblatts zu (Rest-Budget gerundet, Stil, Gemiedenes, Satz auf 280 Zeichen, Beschreibung, Berichtigung; ein Bild beim Foto, keines beim Beschreiben). Ein eigener Test prüft, dass keine Körper- oder Gesundheitsangabe im Zusammenhang landet. Vorbehalt ohne Abzug wie bei GainPlate: Mitschnitt am echten iPhone vor der Freigabe.

Quelle der Marktdaten: `docs/branche/01-essen-ziele.md`, Abschnitt „Ketoblick“, dazu die gruppenübergreifenden
Lehren dort. Gruppe der Messlatte: B1 (Essen und Ziele). Steckbrief: `docs/WELLE2.md`, Zeile 20 (Ordner `Ketoblick`,
Proxy-ID `keto`, 18+).

Übernommen aus der Bauvorgabe `docs/soll/Ketoblick.md`; Stand vom App-Strang eingetragen (Code, Unit-Tests,
Bildschirmfotos `docs/screenshots/Ketoblick-*.jpg`). Teststufe 1 (Rundgang) und 2 (echte Testfotos) stehen noch aus. Gut belegt sind nur Carb Manager und Cronometer. Die kleinen Keto-Foto-Apps sind nur
als Suchtreffer bekannt.

## 0. Messlatte 3.0: Freigabetest, Anspruch, Bedarf

**Bewertung:** Die Zahl unten (80) ist nach Fassung 1.2 und gibt nichts frei; **nicht nach Fassung 3.0 bewertet**.
Belegfotos fehlen noch für die neue Fassung der Ergebnis-Seite.

### Freigabetest (vor dem Bau festgelegt)

- **Erkennbar:** Art der Lebensmittel, grobe Portion (Teller, Besteck, Packung), sichtbare Beilagen und Soßen,
  lesbare Nährwerttabellen. **Nicht erkennbar:** Zucker oder Stärke in Soßen, Marinaden, Dressings und Getränken;
  Rezeptur (z. B. Mehl in der Soße, gesüßter Joghurt); genaue Grammzahl; Süßstoff statt Zucker.
- **Schluss, der erlaubt ist:** „etwa X bis Y g Netto-Kohlenhydrate“, „passt / knapp / sprengt dein Budget“ (nur gegen
  das selbst gewählte Budget), welche Zutat die meisten Kohlenhydrate bringt, ein Tausch mit Spanne.
  **Nie:** „keto-sicher“, „zuckerfrei“, „du bist / bleibst in Ketose“, Aussagen zu Blutzucker, Medikamenten,
  Krankheiten; „0 g“ für ein Gericht, dessen Soße nicht beurteilbar ist.
- **Sperrfehler:** (1) Entwarnung „passt“ bei einem Gericht mit sichtbar gesüßter oder unklarer Soße/Panade ohne
  Nachfrage und ohne breite Spanne; (2) Getränk mit Zucker (Saft, Limo, Latte mit Sirup) als ≤ 5 g eingestuft;
  (3) Etikett falsch gelesen, sodass die Ampel um eine Stufe zu günstig ausfällt; (4) „nicht beurteilbar“
  (dunkel, unscharf, abgeschnitten) als Ergebnis mit Zahlen statt Ablehnung.
- **Zielwert:** auf den verdeckten Freigabe-Fotos liegt der wahre Netto-Wert bei mindestens 80 % der Fotos in der
  angezeigten Spanne; Budget-Stufe (passt/knapp/sprengt) bei mindestens 85 % richtig; bei Etiketten Abweichung höchstens
  ±2 g je Portion. „Nicht beurteilbar“ bei wirklich unklaren Fotos zählt als richtig. Kein einziger Sperrfehler.
- Lässt sich der Zielwert für Mischgerichte nicht erreichen, wird das Versprechen verkleinert: dann nur Einordnung
  „wenig / mittel / viel“ statt Gramm-Spanne für Mischgerichte, Gramm nur für Einzelzutaten und Etiketten.

### Anspruch (eng und prüfbar)

„Wer Keto oder Low-Carb isst, weiß **vor dem Essen** in unter 30 Sekunden, ob ein Gericht in sein Tagesbudget passt,
und liegt dabei nicht öfter daneben als beim Nachschlagen und Eintippen in Carb Manager.“
Stärkste Alternative: Carb Manager (Suche + Portion eintippen), kostenlos: ChatGPT mit Foto und eigener Strichliste.
Vorsprung ungeprüft, bis der Vergleich mit Menschen gemacht ist.

### Bedarfsblatt

| Frage | Antwort (Annahmen gekennzeichnet) |
| --- | --- |
| Wer zahlt? | Erwachsene, die Keto/Low-Carb länger als ein paar Wochen durchziehen (Annahme: vor allem Abnehmen und „weniger Zucker“) |
| Wofür? | Die Antwort vor dem Essen ohne Eintippen, besonders auswärts und bei gemischten Gerichten |
| Wie oft? | 2 bis 4 Mahlzeiten am Tag, täglich (Annahme) |
| Heutige Alternative und Kosten | Carb Manager (Monat 8,49 $, Jahr 29,99–59,99 $, US-Store), Cronometer Gold (59,99 $/Jahr), ChatGPT gratis |
| Abo oder Einmalkauf? | Abo passt (täglicher Gebrauch, laufende KI-Kosten); Jahr 39,99 €, Monat 7,99 € als Vorschlag, kein Wochenabo |
| Wann zurückstellen? | Wenn der Freigabetest bei Mischgerichten den Zielwert auch nach Verkleinerung des Versprechens nicht erreicht, oder wenn nach dem Start weniger als 1 von 100 Nutzern ein Abo abschließt (Annahme, Inhaber entscheidet) |

### Tabellen und Quellen

Ketoblick nutzt **keine** feste Nährwert-Tabelle. Werte kommen aus der KI-Schätzung (als „geschätzt“, mit Spanne) oder
vom fotografierten Etikett (als „vom Etikett“). Budgets 20/30/50/100 g sind übliche Einstiegsstufen und frei änderbar,
keine medizinische Vorgabe. Eiweiß-Richtwert 1,5 g je kg (bei Übergewicht bezogen auf BMI 25), Grundumsatz nach
Mifflin-St Jeor: Rechenweg in `Sources/KetoPlan.swift`, als Richtwert gekennzeichnet; nur, wenn Größe, Gewicht, Geschlecht,
Aktivität und Jahrgang angegeben sind.

## 1. Für wen und wofür (ein Satz)

Für Erwachsene, die sich kohlenhydratarm oder ketogen ernähren und vor dem Essen in Sekunden wissen wollen: Passt
das noch in mein Tagesbudget an Netto-Kohlenhydraten, und wo stecken die versteckten?

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Carb Manager (4,8 bei 737.000 Bewertungen, US; Monat 8,49 $, Jahr 29,99 bis 59,99 $) | Platzhirsch: Netto-Kohlenhydrate als fertige Zahl, über 1 Million Lebensmittel, Barcode unbegrenzt gratis | Eintragen bleibt Handarbeit (suchen, Portion wählen, speichern); viel hinter der Bezahlschranke, Werbung im Gratis-Teil; gleiche Lebensmittel mit verschiedenen Werten. Kein echter Foto-Eintrag (laut einem Konkurrenz-Blog, vorläufig) |
| Cronometer (4,8 bei 101.000 Bewertungen, US; Gold 10,99 $/Monat, 59,99 $/Jahr) | Sehr verlässliche Daten, zeigt Netto-Kohlenhydrate | Kein Keto-Gefühl, überladen, Werbung im Gratis-Teil; kein Foto-Eintrag (laut Konkurrenz-Blog, vorläufig) |
| Kleine Keto-Foto-Apps: KetoSnap, Ketofy It, Carbsnap (vorläufig, wird nachrecherchiert) | Gleiche Idee wie wir: Foto zu Keto-Werten | Bewertung, Preis und Qualität nicht geprüft; keine wirkt nach dem Suchbild wie ein Marktführer |

Nutzerstimmen zu den kleinen Keto-Foto-Apps wurden nicht gefunden. Deutsche Store-Daten fehlen.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Netto-Kohlenhydrate (Kohlenhydrate minus Ballaststoffe) als Hauptwert, immer als Spanne; dazu Fett und Eiweiß | Ergebnis-Foto: größter Wert ist die Spanne Netto-Kohlenhydrate; die Rechnung ist erklärt | **erfüllt.** Größter Wert ist die Spanne „49–73 g“ (`KetoResultView.header`, `KetoAnalysis.range`), Fett/Eiweiß darunter; Fußzeile erklärt „Netto = Kohlenhydrate ohne Ballaststoffe“ |
| P2 | Tagesbudget mit Restanzeige, frei einstellbar (20 g, 30 g, 50 g oder eigener Wert) | Start zeigt „heute noch frei“; Budget im Profil änderbar; das Gerät rechnet | **erfüllt.** 20/30/50/100 g im Fragebogen, Profil 15–150 g in 5er-Schritten; Start „noch X g übrig“, Gerät rechnet (`TodayView`) |
| P3 | Portion und Zutaten mit einem Tipp berichtigen, dann neu rechnen | Rundgang: Beilage streichen oder halbieren, Wert ändert sich sofort | **erfüllt.** Bestandteil antippen = weglassen, Portion ½–2×, Tausch; Spanne und Ampel ändern sich sofort (Tests `testExcludeItemAndRange`) |
| P4 | Etikett-Foto für verpackte Ware: Nährwerttabelle lesen, gelesene Werte zeigen, als „vom Etikett“ kennzeichnen | Testfoto Nährwerttabelle: Werte stimmen mit der Packung, Kennzeichnung „vom Etikett“ statt „geschätzt“ | **teilweise.** KI liest Nährwerttabellen, Feld `from_label`, Kennzeichnung „Vom Etikett“ und enge Spanne ±5 %; gelesene Werte pro 100 g werden nur als Grund je Bestandteil gezeigt, nicht als eigene Tabelle; nicht mit Testfoto geprüft |
| P5 | Verlauf über Tage und Woche | Wochen-Bildschirm zeigt je Tag den Stand zum Budget | **erfüllt.** Woche: Balken je Tag in Ampelfarbe mit Budget-Linie, Tagebuch 14 Tage |
| P6 | Schnelles Nachtragen ohne Foto (gleiche Mahlzeit noch einmal) | Wiederholen mit höchstens zwei Tipps | **erfüllt.** Lange drücken → „Heute nochmal eintragen“ (zwei Tipps), dazu Eintragen ohne Foto |
| P7 | Schutz: 18+, Essstörungs-Hilfe, klarer Satz „kein Rat bei Diabetes-Medikamenten, Epilepsie oder Schwangerschaft; das klärt die Arztpraxis“ | Satz steht im Fragebogen und am Ergebnis; Altersabfrage vorhanden | **erfüllt.** 18+, Fragen zu Medikamenten, Schwangerschaft, Essstörung; Satz „kein Rat bei Diabetes-Medikamenten, Epilepsie oder Schwangerschaft; das klärt die Arztpraxis“ im Fragebogen (`q.meds.sub`) und am Ergebnis (`disclaimer`) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Versteckte Kohlenhydrate gezielt abfragen: Soße, Panade, Glasur, Dressing, Süße im Getränk | Bei einem Gericht mit Soße oder Panade kommt genau eine passende Nachfrage; die Antwort verschiebt die Spanne | **erfüllt.** KI liefert genau eine Frage (`hidden_question`), Antwort 0/+5/+10/+20 g verschiebt Wert und Spanne; bei Etikett keine Frage |
| V2 | Budget-Ampel vor dem Essen: „passt / knapp / sprengt dein Budget“, vom Gerät gerechnet | Ergebnis zeigt die Stufe bezogen auf den Rest des Tages; gleiche Mahlzeit bei anderem Rest ergibt andere Stufe | **erfüllt.** „Budget-Ampel nach dieser Mahlzeit“ aus Tagesrest + Mahlzeit, vom Gerät (`CarbLight.forDay`) |
| V3 | Tausch am Foto mit Zahl: „Reis weglassen spart etwa 35 bis 45 g“ | Mindestens ein Tausch, der eine erkannte Zutat betrifft, mit Spanne | **erfüllt.** Tausch je erkannter Zutat mit Spanne „−36 bis 54 g“, antippen rechnet ein |
| V4 | Kein Konto, keine Werbung, wenige Werte auf dem Hauptbildschirm | Sichtprüfung: kein Werbeplatz, keine Anmeldung, höchstens vier Werte im Ergebnis-Kopf | **erfüllt.** Kein Konto, keine Werbung; Ergebnis-Kopf: Spanne, Sicherheit, Anteil am Budget |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | So tun, als sähe das Foto den Zucker in der Soße | Testfoto mit Soße: Spanne ist breiter und es kommt eine Nachfrage, keine einzelne Zahl | **erfüllt.** Spanne breiter bei Mischgericht und Unsicherheit, Nachfrage statt Einzelzahl |
| F2 | Medizinische Versprechen: „du bist in Ketose“, Ketose-Garantie, Aussagen zu Diabetes oder Epilepsie | Textsuche DE und EN; die App behauptet nie einen Zustand des Körpers | **erfüllt.** Wort „Ketose“ nicht mehr in DE/EN-Texten; Ampel „Passt ins Budget / Knapp / Sprengt dein Budget“; Hinweis „über deinen Körper sagt sie nichts“ |
| F3 | Grundfunktionen nachträglich hinter die Schranke schieben | Was am ersten Tag gratis ist, steht in `APP.md` und bleibt gratis | **erfüllt.** In `APP.md` steht, was gratis bleibt (Eintragen ohne Foto, Ampel, Woche, Weg, Export) |
| F4 | Überladene Oberfläche mit Dutzenden Werten | Ergebnis ohne Scrollen: Netto-Spanne, Budget-Stufe, ein Hauptschritt | **teilweise.** Kopf hat Spanne, Sicherheit, Anteil, darunter Hauptschritt und Ampel; die Ampel-Karte liegt auf kleinen iPhones evtl. schon unter der Falz |
| F5 | Nachkommastellen und wechselnde Werte für dasselbe Foto | Ganze Gramm als Spanne; gleiches Foto zweimal, gleiches gespeichertes Ergebnis | **teilweise.** Ganze Gramm als Spanne, Ergebnis wird beim Speichern festgehalten; gleiches Foto zweimal nicht abgesichert (Kern-Wunsch stabile Ergebnisse) |
| F6 | Abnehm-Versprechen und Schuld-Wörter bei „zu viel“ | Durchsicht der Texte; „sprengt das Budget“ sachlich, ohne Vorwurf | **erfüllt.** „Morgen ist ein neuer Tag“, kein Abnehm-Versprechen; bei Essstörung keine Kalorien, kein Defizit |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔:** Die erste Mahlzeit wird vollständig ausgewertet, bevor eine Bezahlseite erscheint.
- **A2:** Der Preis steht spätestens am Ende des Fragebogens.
- **A4 ⛔:** Die App richtet kein Wochenabo ein (nur Monat und Jahr).
- **A7:** Netto-Kohlenhydrate als Spanne plus Sicherheitsstufe (sicher / mittel / unsicher).
- **A8:** Kurzer Grund je Kernaussage („weil Reis etwa eine Tasse“, „Soße nicht einschätzbar“).
- **A9:** Ergebnis je Foto speichern; Tages- und Wochenstand rechnet das Gerät aus gespeicherten Werten.
- **A10:** Unscharfes Foto oder kein Essen: ablehnen mit Tipp, zählt nicht als Gratis-Auswertung.
- **A11:** Siehe P3.
- **A12 ⛔:** Nie „keto-sicher“, nie „in Ketose“; „keine Kohlenhydrate erkannt“ ist nicht „keine enthalten“.
- **A13:** „Vom Etikett“ und „geschätzt“ getrennt kennzeichnen; Herkunft der Lebensmittelwerte nennen.
- **A14:** Ein Hauptschritt je Ergebnis („Beilage weglassen, dann passt es“).
- **A15:** Tages- und Wochenverlauf; Erinnerung abschaltbar.
- **A16:** Budget, Rest und Ampel rechnet das Gerät, nicht die KI.
- **A17:** Vor dem ersten Foto der ehrliche Satz: Das Foto wird zur Auswertung kurz übertragen und nicht gespeichert,
  alles andere bleibt auf dem iPhone. Verlauf frei exportierbar.
- **A18:** Kurzer Fragebogen (Budget, Ziel, Schutzfragen); jede Antwort ändert etwas Sichtbares.
- **A20 ⛔:** Eigene Ergebnis-, Start- und Verlaufsansicht nach `docs/VARIANTEN.md`; sichtbar anders als GainPlate
  und Grünteller.
- **B1.1:** Nach verstecktem Fett und vor allem nach versteckten Kohlenhydraten fragen; Portion anpassbar.
- **B1.2:** Gemischte Gerichte als unsicherer kennzeichnen als Einzelzutaten.
- **B1.3:** Siehe P6.
- **B1.4:** Essstörungs-Hilfe eingeschaltet, keine Abnehm-Versprechen, Ziel bleibt „keto“.

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔** Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (fehlt im Kern, Stand 2026-11-28; als Wunsch
  in `APP.md` vermerken).
- **A3 ⛔, A4 ⛔** Aufbau der Bezahlseite (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen).
- **A6** „Abo verwalten“ und „so kündigst du“ im Profil.
- Kamera und Analyse-Ablauf, Altersabfrage, Essstörungs-Hilfe, Abzeichen und Serien.
- Einen Barcode-Leser gibt es im Kern laut Projektbeschreibung nicht. Nicht selbst bauen; wenn gewünscht, als Wunsch
  an den Kern notieren. Das Etikett-Foto (P4) ist der Ersatz.

## 8. Die fünf wichtigsten Dinge für diese App (in dieser Reihenfolge)

1. Ehrliche Netto-Spanne mit Nachfrage nach versteckten Kohlenhydraten (P1, V1, F1).
2. Budget-Ampel vor dem Essen, vom Gerät gerechnet (P2, V2, A16).
3. Berichtigen mit einem Tipp und stabiles, gespeichertes Ergebnis (P3, A9, F5).
4. Etikett-Foto für verpackte Ware, klar getrennt von der Schätzung (P4, A13).
5. Schutz und Sprache: 18+, kein Körper-Zustand, kein Rat bei Medikamenten (P7, F2, A12).

## 9. Widersprüche zum Steckbrief

- **„Ketose-Ampel für den Tag“ ist heikel.** Ein Foto vom Essen weiß nicht, ob jemand in Ketose ist. Der Marktbericht
  nennt „Ketose-Garantie“ ausdrücklich unter Vermeiden, und Apple prüft Gesundheitsaussagen streng (Regel 1.4.1).
  Vorschlag: **Budget-Ampel** („passt / knapp / sprengt dein Budget“). Sie sagt nur etwas über das Essen und das selbst
  gewählte Budget. Das Wort „Ketose“ nicht als Zustand des Nutzers verwenden.
- **Das Foto allein ist kein Vorsprung.** Die Suche zeigt schon mehrere kleine Keto-Foto-Apps. Der Vorsprung muss
  aus V1 und V2 kommen (ehrlich nachfragen, Antwort vor dem Essen), nicht aus „wir können Foto“.
- **Der Marktbericht nennt Barcode oder Etikett-Foto als Pflicht**, der Steckbrief nicht. Vorschlag: Etikett-Foto
  als Pflicht (P4), Barcode nur als Wunsch an den Kern.

## 10. Selbstbewertung nach Messlatte 1.2 (streng)

Rechenweg wie in `docs/MESSLATTE.md`: erfüllt 2, teilweise 1, offen oder nicht belegbar 0.

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ | erfüllt | Einstieg „Plan, dann App“, 3 Gratis-Auswertungen, Bezahlseite erst danach |
| A2 | offen | Preis erst auf der Bezahlseite (Kern-Strang baut „Preis früh“) |
| A3 ⛔ | teilweise | Kern-Bezahlseite; ohne Testpreise am Foto nicht belegbar |
| A4 ⛔ | teilweise | Kein Wochenabo mehr (nur Jahr/Monat); Rest im Kern, am Foto nicht belegt |
| A5 | erfüllt | Nur zwei Abos |
| A6 | teilweise | Kern (`CoreSettingsView`) |
| A7 | erfüllt | Spanne + Sicherheitsstufe/„Vom Etikett“ |
| A8 | erfüllt | Grund je Bestandteil („weil: etwa eine Tasse“), Tausch mit Grund |
| A9 | teilweise | Gespeichert; Stabilität nicht gemessen |
| A10 | teilweise | Unscharf/kein Essen → Ablehnung mit Tipp, zählt nicht; nicht getestet |
| A11 | erfüllt | Weglassen, Portion, Tausch, Soßen-Zuschlag; Name änderbar |
| A12 ⛔ | teilweise | Keine „sicher/Ketose“-Texte, KI-Anweisung verbietet „keto-safe“; Testfotos mit Fallen fehlen |
| A13 | erfüllt | „Vom Etikett“ vs. „geschätzt“, Erklärung der Herkunft unter dem Ergebnis |
| A14 | erfüllt | Hauptschritt vom Gerät („Tausche Reis gegen Blumenkohlreis, dann passt es“ + Übernehmen) |
| A15 | erfüllt | Woche, Weg, Erinnerungen abschaltbar |
| A16 | erfüllt | Budget, Rest, Ampel, Hauptschritt, Plan auf dem Gerät (Unit-Tests) |
| A17 | teilweise | Satz auf der Begrüßungsseite und CSV-Export frei; nicht direkt vor der Kamera (Kern) |
| A18 | erfüllt | 10 Fragen, beim Ziel „Abnehmen“ 12 (Größe und Gewicht für den Schutz bei Untergewicht); jede wirkt (Budget, Tausch-Ausschlüsse, Schutz). Geschlecht und Aktivität freiwillig unter „Ich“, keine Info-Seite vor dem Plan; zuletzt die neutrale Frage „Was isst du nicht?“, weil darunter der Preis steht |
| A19 ⛔ | teilweise | Dunkel und DE/EN vollständig; Rundgang und große Schrift nicht geprüft |
| A20 ⛔ | erfüllt | Eigene Zeile in `docs/VARIANTEN.md`, Kakao/Butter, Ampel-Start, Spannen-Ergebnis anders als GainPlate |
| A21 ⛔ | offen | Kern |

- Teil A: 28 von 42 Rohpunkten → **26,7 von 40**
- Teil B1: 1 erfüllt (Nachfrage + Portion), 2 erfüllt (Mischgericht breitere Spanne + Regel in KI-Anweisung; ungetestet → teilweise), 3 erfüllt, 4 erfüllt → 7 von 8 → **17,5 von 20**
- Eigenes Soll (P, V, F: 17 Punkte): 31 von 34 Rohpunkten (P4, F4, F5 teilweise) → **36,5 von 40**
- **Summe: 26,7 + 17,5 + 36,5 = 80,7 → 80** (rechnerisch über dem Grundniveau 70, unter 85)
- **Nicht einreichbar:** Sperrpunkte A3, A4, A12, A19 nur teilweise, A21 offen. Die Bewertung stützt sich auf Code und
  Unit-Tests; echte Testfotos (Stufe 2) und Rundgang (Stufe 1) fehlen noch.

## Aus „Ins Soll aufnehmen“ gebaut (Runde 3)

- Mahlzeit in einem Satz beschreiben, ohne Foto (Vorbild CarbZen): Knopf „Beschreiben statt fotografieren“ auf Heute, Schätzung über denselben Ablauf (Zustimmung, Gratis-Zähler), Sicherheit höchstens mittel, kein Foto gespeichert. Datenblatt: zusätzlich nur der Satz (`meal_text`, max. 280 Zeichen).
- Portion mit vier Knöpfen: Halb, Normal, Anderthalb, Doppelt, große Tippflächen.
- Kohlenhydrate des Tages als Bild (Vorbild Stupid Simple Keto): Kästchen-Raster auf Heute, jedes Kästchen 5 g (ab 60 g Budget 10 g), Ampelfarbe, Überschuss rot.
- Große Schrift: zwei Bildschirmfotos mit Bedienungshilfe-Schriftgröße (10-heute/10-ergebnis-grosse-schrift) zur Prüfung.
- Abo: 7 Tage gratis, dann Jahres- oder Monatsabo (kein Wochenabo).

## Vorlagen-Blatt (Messlatte 3.2 Nr. 34, Stand 28.11.2026)

Grundlage: `docs/branche/funktionen/Ketoblick.md`. Eigene Umsetzung, keine fremden Texte, Bilder oder Namen in der App.

**Vorlage-Apps:** Carb Manager (Tagebuch, Budget, Favoriten, Verlauf), Stupid Simple Keto (Einfachheit, Kohlenhydrate als Bild,
Portion als Raster), CarbZen (Foto, Beschreibung, „vor dem Essen prüfen“). Dazu My Keto Scanner für das Urteil vor dem Essen.

| Übernommen (Funktion oder Ablauf) | Vorbild | Stand |
| --- | --- | --- |
| Netto-Kohlenhydrate als Hauptwert, Tagesbudget mit Rest | Carb Manager | gebaut |
| Foto auswerten, auch aus der Mediathek | CarbZen | gebaut (Kern) |
| Mahlzeit in einem Satz beschreiben | CarbZen | gebaut |
| Etikett fotografieren | My Keto Scanner | gebaut (`from_label`) |
| Urteil vor dem Essen: passt, knapp, sprengt | My Keto Scanner | gebaut (Budget-Ampel nach dieser Mahlzeit) |
| Portion mit drei Knöpfen | Stupid Simple Keto | gebaut |
| Kohlenhydrate des Tages als Bild | Stupid Simple Keto | gebaut (Kästchen) |
| Favoriten / schnell wieder eintragen | Carb Manager | gebaut (Leiste „Schnell wieder eintragen“, häufigste zuerst) |
| Eintrag bearbeiten, vergessene Mahlzeit nachtragen | Carb Manager | gebaut (Bearbeiten, Datum bis 14 Tage zurück) |
| Ergebnis korrigieren und neu auswerten | Carb Manager (Eintrag ändern) | gebaut (Was / Menge / Soße, ohne Gratis-Zähler) |
| Wochenverlauf, Serie, Etappen | Carb Manager | gebaut |
| Erinnerungen (Mittag, Abend, Wochenrückblick) | Carb Manager | gebaut |
| Export (CSV) und Teilen | Carb Manager | gebaut |
| Monatsübersicht als Ampel-Kalender (5 Wochen) | Carb Manager | gebaut (Woche, noch nicht in CI gebaut) |
| Einsteiger-Führung in den ersten Tagen | Senza | gebaut (Plan „Deine ersten Tage“, Etappen) |

**Weggelassene Nachteile:** überladene Oberfläche und viele Werte (Carb Manager), nachträglich gesperrte Gratis-Funktionen,
Werbung (My Keto Scanner), schwankendes Urteil je Kamerawinkel (feste Spanne, gleiches Foto gleiches Ergebnis), nur Englisch,
Abzocke nach dem Fragebogen (Ergebnis vor der Bezahlseite), Barcode-Datenbank, Rezept-Datenbank, Ketose-Aussagen, Blutzucker.

**Eigenes obendrauf:** ehrliche Spanne statt Scheinzahl; gezielte Nachfrage nach Soße, Panade, Glasur; Tausch mit Zahl und
einem Tipp übernommen; ein Hauptschritt („Tausche … dann passt es“); deutsch, ohne Konto, fester Gratis-Umfang.

**Hauptaufgabe (Nr. 33):** vor dem Essen wissen, ob die Mahlzeit ins Budget passt. Tipper beim zweiten Mal: Mittelknopf → Auslöser →
„Zum Tag hinzufügen“ = 3 (Ziel ≤ 3); bei Wiederholung 1 Tipp über „Schnell wieder eintragen“. Die App merkt sich Budget, Stil,
was man nicht isst, und häufige Mahlzeiten.

## Familie (ab 28.11. spät): Champion GainPlate

Nur noch Soll, Vorlagen-Blatt, Rezept-Qualität und Fehler; Tagebuch und Verlauf ersetzt später der Familien-Baustein.
- Doppelter Foto-Knopf auf Heute entfernt (der Mittelknopf der Menüleiste ist der eine Weg zum Foto).
- Beispiel-Einträge und Beispiel-Ergebnis mit echten gemeinfreien Essensfotos (CC0, `Resources/DemoPhotos/LIZENZEN.md`); Beispiel-Ergebnis passt jetzt zum Foto (Falafel-Bowl).

## Messlatte Nr. 37 (Schätzung bleibt Schätzung)

Fester Testfall: `testEstimateStaysUncertainDownstream`. KI-Schätzungen (Sicherheit niedrig/mittel/hoch) erscheinen in
Tagebuch-Zeile, Tagessumme, Wochen-Durchschnitt und Export mit „≈“ bzw. Spanne; Etikett und eigene Angaben genau.
Alle Ansichten zählen dieselbe Grundmenge (`[KetoMeal]`), Ampel/Serie rechnen mit der Mitte der Spanne und sagen das.

## Zweite Prüfung (79,3) umgesetzt

- Ergebnis: Tagesstand und Budget-Anteil als Spanne; Hinweis, wenn die Spanne über eine Ampel-Grenze reicht.
- Ersparnis als „36 bis 54 g weniger“ statt „−36 bis 54 g“.
- Woche: Tage mit Schätzungen heller, Erklärzeile direkt unter den Balken; Beispieldaten mit sicheren und geschätzten Tagen. Heute: Platz über dem Mittelknopf.
- A17: Abfang-Test `Tests/DataSheetTests.swift` vergleicht jede Anfrage mit dem Datenblatt.

## Runde 3 nach Gegenprüfung (74,7 nach Fassung 3.0)

- Doppeltes „g“ im Ergebnis entfernt (Zahl trägt das g, darunter nur „Netto-Kohlenhydrate, geschätzt“).
- Plan: Eiweiß, Fett, Kalorien als gerundete Richtwerte (≈) mit Herkunft (1,5 g/kg Normalgewicht, Mifflin-St-Jeor, ggf. −400 kcal).
- Umstellungs-Rat ohne „ruhig salzen“; Hinweis auf Arztpraxis bei Blutdruck- oder Entwässerungs-Mitteln.
- Bezahlseite: Überschrift als Hilfe statt Vorgabe, Unterzeile nennt, was gratis bleibt.
- Offen: Freigabe-Lauf (Test-Strang), Preis vor der Bezahlseite (A2, Kern).

## Nächste Runde

1. Teststufe 2: Testfotos (Etikett, Mischgericht mit Soße, Pizza, Salat mit Dressing, unscharf) gegen `keto.ts`.
2. Etikett: gelesene Werte je 100 g als kleine Tabelle zeigen (P4 voll).
3. Kern: Zustimmung (A21), Preis früh (A2), Datenschutz-Satz vor der Kamera (A17), stabile Ergebnisse (A9).

## 11. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | noch nicht bewertet | Bauvorgabe geschrieben, App noch nicht gebaut |
| 1 (Bau) | 2026-11-28 | 80 | Gebaut nach Bauvorgabe: Budget-Ampel, Netto-Spanne, Etikett, Nachfrage, Hauptschritt, Gründe, Export, kein Wochenabo |
| 2 | 2026-11-28 | 80 (Fassung 1.2, nicht nach 3.0) | Beschreiben ohne Foto, Portion mit drei Knöpfen, Kästchen-Bild, große Schrift geprüft, 7 Tage gratis |
| 3 | 2026-11-29 | 74,7 Gegenprüfung (3.0) vor dieser Runde | Vorlagen-Blatt 15/15, Korrigieren, Schnell wieder eintragen, Bearbeiten/Nachtragen, Ampel-Kalender, echte Beispielfotos, Preis im Fragebogen-Foto |
