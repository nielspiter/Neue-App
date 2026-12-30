# Soll-Konzept: Grünteller

## Spitzenplan (30.12.2026)

Die Hauptsache in einem Satz: Grünteller zeigt am Foto deines Tellers, welche von sechs wichtigen Nährstoffen die Woche schon hat und womit du den leeren Platz füllst.
Signaturmoment: Das eigene Tellerfoto teilt sich in sechs Felder, das Starke bleibt groß, der leere Platz wird grau, dazu ein leiser Klick.
Gewolltes Gefühl: ruhig und bestärkt. Ein leerer Platz ist eine Einladung, nie ein "Mangel".

### Die Hauptseiten
| Seite | Wofür | Hauptaktion | Nächster Schritt |
| --- | --- | --- | --- |
| Woche | Stand der sechs Plätze diese Woche | Teller fotografieren | Feld antippen, Vorschlag auf die Einkaufsliste |
| Verlauf | Was habe ich gegessen, wie wurden die Wochen | Teller ansehen | Zeit oder Menge berichtigen, noch einmal essen |
| Einkauf | Was füllt die Lücken | Abhaken | Nach dem Einkauf wieder fotografieren |
| Ich | Richtwerte, Erinnerungen, Daten | Angabe ändern | Zurück zur Woche |

### Verletzte A-Regeln (Maßstab), Stand heute (im Programm, noch nicht gebaut und nicht auf dem Gerät gesehen)
- ✓ R1 Löschen ohne Zurückholen (PlateResultView.swift:675, WeekView.swift:274, ShoppingView.swift:232 und 42): jetzt "Rückgängig" unten.
- ✓ K6 Getippte Mahlzeit ging beim Schließen verloren (QuickEntryView.swift:140 bis 144): jetzt Nachfrage, kein Wegwischen.
- ✓ K6 Ungesichertes Ergebnis ging mit dem Kreuz verloren (PlateResultView.swift:224): jetzt Nachfrage.
- ✓ S2 Bei "Mitteilungen nein" sprang nur der Schalter zurück (ProfileScreen.swift:335): jetzt Satz und Weg in die Einstellungen.
- ✓ R3 Scheitern beim Sichern war unsichtbar (WeekView, ShoppingView, QuickEntryView, PlateResultView): jetzt Meldung, Eingabe bleibt.
- ✓ D2 Feldname konnte 10 pt groß sein (FieldMotif.swift:265): jetzt mindestens 11 pt. Offen: er darf noch kleiner skaliert werden.
- ✓ Daten auf iPhones mit Region Saudi-Arabien in islamischen Jahren: jetzt überall gregorianisch.
- Offen, nur am Gerät zu prüfen: D3 große Schrift (alter Befund: Kaufknopf im Bild nicht zu sehen), D4 Kontrast (alter Befund: 101 Verstöße), D18 VoiceOver (alter Befund: 3 Knöpfe ohne Text), F4 ohne Netz.

### Was schiefgehen kann
| Problem | Vorbeugung | So testen |
| --- | --- | --- |
| Technik: Speicher voll | Meldung, nichts wird als gesichert gezeigt | UndoTests, voller Speicher am Gerät |
| Bedienung: versehentlich gelöscht oder weggewischt | Rückgängig, Nachfrage | Jede Löschstelle und jedes Kreuz drücken |
| Recht und Schutz: "Sieht vegan aus" ist falsch (Ei, Sahne) | Vorsicht in Worten, unsicher bleibt unsicher | Freigabe-Lauf mit verdeckten Zutaten |
| Recht und Schutz: B12 oder Jod als Gewissheit gelesen | Keine Zahl aus Fotos, nur Abgehaktes zählt sicher | Alle Texte lesen, Fachprüfung |
| Apple-Prüfung: Gesundheitsaussagen, Preisangaben | Richtwerte mit Quelle, Bezahlseite ehrlich | Prüfliste vor dem Einreichen |
| KI-Ausfall oder kein Netz | Eintragen ohne Foto rechnet auf dem Gerät | Flugmodus |
| Daten: iPhone verloren oder App gelöscht | Export als Text und Tabelle; keine Cloud | Export öffnen |

### Am Gerät prüfen
Rückgängig-Leiste bei größter Schrift und im Dunklen; Nachfragen beim Schließen; Mitteilungen ablehnen; Klick im Ergebnis; Datumswahl mit Region Saudi-Arabien.

### Entscheidungen nur für Niels
1. Monatspreis 5,99 € oder 4,99 € (APP.md nennt beides).
2. Name "Grünteller" auf Markenrecht prüfen lassen.
3. Nährwert-Tabelle und Richtwerte von einer Fachperson prüfen lassen.
4. Freigabe-Lauf mit echten Fotos (kostet Guthaben) und Ja zum Einreichen.


Stand: 2026-11-28 · Code-Stand: Zweig `claude/project-thread-kmaoaw` · Geprüfte Punktzahl: **74,5** (Fassung 3.0, Stand f1fcfef, siehe „Geprüft“; vorher 67,3). Danach behoben: Begrüßung ohne „in Sekunden“, Tagesziele als „Richtwerte (keine Messung)“, Platz unter dem Profil für den Foto-Knopf. Offen: Freigabe-Lauf, Rundgang für A1. Nicht bereit zum Einreichen.

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · **Fassung 3.0** · Code-Stand: Sammelzweig `f1fcfef` (App-Code `6529738`, 19:57 UTC) · 11 Bildschirmfotos, 9 davon neuer als der Code (20:24 UTC); „Ziele“ und „Verlauf“ sind von 18:18 UTC und zählen nicht für Runde 3

Zweite Prüfung (erste: 67,3 am Stand `03cc531`). „Erfüllt“ nur mit Foto oder Test; nur Code zählt als „teilweise“. A17 höchstens „teilweise“, bis das Datenblatt am gebauten Stand geprüft ist.

**Geprüfte Punktzahl (F3.0): 74,5 von 100** · Teil A 28,6 (30 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 30,9 (17 von 22)

| Freigabe nach 3.0 | Stand |
| --- | --- |
| Freigabetest (verdeckte Fotos, Sperrfehler) | **nicht geprüft** (nicht „durchgefallen“): es gab noch keinen Lauf |
| Sperrfehler und Zielwert im Soll festgelegt | vorhanden |
| Anspruch formuliert | vorhanden |
| Datenblatt in `APP.md` | vorhanden, am gebauten Stand noch nicht geprüft |
| Nicht voll erfüllte Sperrpunkte | A1 (Einstieg laut Rezept weiter „Bezahlseite nach dem Plan“, Rundgang nicht belegt), A4, A12, A19, A20 |

**Behoben und belegt:** Die Ampel zeigt Wörter statt Milligramm („gut erfasst“, „wenig erfasst“, „Jod ist diese Woche am schwächsten erfasst“). Eigene Karte „Was das Foto nicht sieht“ mit Abhaken (Jodsalz, Pflanzendrink, Leinöl). Quelle der Tabelle mit Nutzungsrecht, Stand und Prüfdatum im Einkauf sichtbar (USDA FoodData Central, gemeinfrei, Stand November 2026, neu prüfen bis November 2027). Fragebogen kürzer. Eintragen ohne Foto auf dem Gerät, ohne Verbrauch. Bezahlseite mit ehrlicher Tabelle und Preis. Abzeichen heißt „B12 im Blick“ statt „B12 sicher“.

**Die drei wichtigsten Mängel**
1. Der Freigabe-Lauf fehlt. Die App sagt aus einem Foto weiter „Stark bei Eisen und Protein“, „Sieht vegan aus“ und „Gut erkannt“. Ob das bei echten Tellern stimmt (verstecktes Ei, Käse, Sahne), ist nie gemessen; ein falsches „Sieht vegan aus“ ist der Sperrfehler. Das Ergebnis im Foto ist ein Beispiel.
2. Einstieg: Das Rezept führt nach dem Plan weiter zur Bezahlseite (`entry: .planThenPaywall`). Dass man vorher ein Gratis-Ergebnis sieht, ist nicht belegt (A1 teilweise). Die Begrüßung verspricht weiter „Nährstoffe in Sekunden“, obwohl die App jetzt zu Recht nur „erfasst“ sagt.
3. Im Profil stehen die Tagesziele als genaue Zahlen (Jod 150 µg, B12 4,0 µg) neben einer Ampel, die bewusst keine Zahlen mehr zeigt; das passt nicht zusammen und sollte erklärt werden. Der schwebende Knopf verdeckt im Profil die Zeile „Jod-Tablette“. Kündigen ist im Profil-Foto nicht zu sehen. „Verlauf“ hat kein neues Foto.

### Dritte Prüfung (2026-11-29, Fassung 3.2 mit Nr. 36 und Nr. 37)

Stand: Sammelzweig `b349107d`, App-Code `f6c07a9c` (29.11. 09:13 UTC). Fotos „Ergebnis“, „Ohne Foto“ und „Bezahlseite größte Schrift“ sind von 17:54 UTC und gelten. „Einkauf“ und „Verlauf“ sind vom 28.11. und älter als der Code, der Rundgang (`docs/qualitaet/Gruenteller`, 28.11. 20:45 UTC) ebenfalls. Guthaben leer, deshalb nur Code, Tests und Bilder.

**Geprüfte Punktzahl (F3.2): 76,3 von 100** (zweite Prüfung 74,5) · Teil A 30,5 (32 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 30,8 (20 von 26, neu mit Vorlagen-Blatt und Nr. 37). Getrennt: Produkt 28 von 34, Genauigkeit 4 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und belegt:** Die Begrüßung verspricht keine „Nährstoffe in Sekunden“ mehr, sondern „Ergebnis in Worten statt Milligramm-Listen“. Das Profil nennt die Zahlen „Richtwerte pro Tag (keine Messung)“ mit Quelle. Eintragen ohne Foto hat ein Bild und sagt, dass nichts verschickt wird. Bezahlseite mit Preis, Gratis-Tagen und Tabelle.

**Nr. 37 (Unsicheres bleibt unsicher):** Der Test `testUncertainPlateStaysUncertainEverywhere` belegt Woche (Zähler), Text-Export und CSV. Ein Bild eines unsicheren Tellers in Woche oder Verlauf gibt es nicht, und die Zeile im Verlauf zeigt die Sicherheitsstufe gar nicht (nur „vegan unklar“). A12 bleibt „teilweise“.

**Die wichtigsten Mängel**
1. Der Freigabe-Lauf vom 28.11. 19:50 UTC (19 von 20, 1 Sperrfehler) gilt nicht mehr: Das Rezept wurde um 22:53 UTC geändert (Etiketten, Speisekarten). Für den heutigen Stand ist nichts gemessen. Das ist nach Nr. 36 kein Abzug, aber auch kein Beleg für „Sieht vegan aus“ und „Gut erkannt“.
2. Einstieg weiter `entry: .planThenPaywall`. Ein Gratis-Ergebnis vor der Bezahlseite ist nicht belegt (A1 teilweise).
3. Der alte Rundgang zeigt im Licht-Blatt noch „Im Schnitt ca. 17 µg pro Tag, Ziel 150 µg“ und auf der Woche „fehlt ca. 133 µg“. Das neue Wochen-Foto zeigt nur Wörter, das Blatt hinter dem Tipp hat aber kein neues Bild. Bitte ein Foto des Blatts am heutigen Stand.
4. Größte Schrift: Das Foto der Bezahlseite zeigt nur den Kopf, der Kaufknopf ist nicht zu sehen. Im alten Rundgang liegen auf der Kamera-Seite Texte übereinander (Kern). A19 bleibt „teilweise“. Kennzahlen: 101 Kontrast-Verstöße, 5 abgeschnittene Stellen, 3 Knöpfe ohne Vorlese-Text.
5. Vorlagen-Blatt: „Zutat ergänzen mit neuer Auswertung“ und „Nachfragen zum Ergebnis“ fehlen (beide brauchen den Kern). CSV-Export ohne Bild.

### Nachsehen zur dritten Prüfung (2026-11-29, 19:20 UTC, Sammelzweig `26ae0ee7`, App-Code `ecc83d6f` von 18:19 UTC, Fotos von 18:36 UTC)

**Geprüfte Punktzahl (F3.2): 77,8 von 100** (vorher 76,3) · Teil A 30,5 (32 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 32,3 (21 von 26). Produkt 28 von 34, Genauigkeit 4 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und mit Bild belegt:** Die Woche zeigt „1 von 20 Tellern nur unsicher geschätzt, die Ampel ist entsprechend grob“ (Nr. 37). Das Jod-Blatt sagt „Aus Fotos nur grob als Stufe schätzbar. Sicher zählt, was du abhakst“ und nennt keine µg-Tageswerte mehr.

**Nur im Code, noch ohne Bild (deshalb „teilweise“):** Einstieg `.planThenMain` (A1: bitte ein Rundgang-Bild vom ersten Gratis-Ergebnis vor jeder Bezahlseite), die Zeile „unsicher geschätzt“ im Verlauf.

**Rest:** Das Bild `2-ziele` ist mit 21 KB auffällig klein, bitte prüfen, ob es den fertigen Bildschirm zeigt. „Einkauf“ und „Verlauf“ sind weiter vom 28.11. Sonst gilt die Liste der dritten Prüfung (kein gültiger Lauf, größte Schrift, Kennzahlen des Rundgangs).

### Zweites Nachsehen zur dritten Prüfung (2026-11-29, 20:20 UTC, Sammelzweig `5805055b`, Fotos von 19:51 UTC)

**Geprüfte Punktzahl (F3.2): 80,2 von 100** (vorher 77,8) · Teil A 31,4 (33 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 33,8 (22 von 26). Produkt 29 von 34, Genauigkeit 4 von 8. Diese Zahl gilt. Nicht einreichbar.

**Jetzt mit Bild belegt:** Der Plan endet mit „Die ersten 3 Fotos sind gratis, ganz ohne Abo“ und „Los geht's“, zusammen mit `entry: .planThenMain` ist A1 erfüllt. Im Verlauf trägt der unsichere Teller „unsicher geschätzt“ und „ca. 24 g“, die anderen nicht. Nr. 37 hält damit in Ergebnis, Woche, Verlauf und Export.

**Weiter offen:** kein gültiger Freigabe-Lauf für das heutige Rezept (A12 bleibt „teilweise“), größte Schrift mit Kaufknopf, Bild „Einkauf“ vom 28.11., Kennzahlen des alten Rundgangs (Kontrast, Vorlese-Texte), zwei fehlende Kern-Bausteine aus dem Vorlagen-Blatt. Im Verlauf steht je Teller nur Eiweiß als Zahl, bei einer App für sechs Nährstoffe wirkt das zufällig.

### Drittes Nachsehen (2026-11-29, 23:20 UTC, Sammelzweig mit `81dfa889`): A17

**Geprüfte Punktzahl (F3.2): 81,2 von 100** (vorher 80,2) · Teil A 32,4 (34 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 33,8 (22 von 26). Produkt 30 von 34, Genauigkeit 4 von 8. Diese Zahl gilt. Nicht einreichbar.

**A17 ist erfüllt:** `Tests/DataSheetTests.swift` lässt nur Schwerpunkt, Ergänzungen und Beschreibung zu, bis zu vier Bilder und sonst nichts, und belegt, dass das Eintragen ohne Foto keine Anfrage auslöst. Vorbehalt ohne Abzug: Mitschnitt am echten iPhone vor der Freigabe.

**Nachtrag 00:50 UTC (Sammelzweig `46e78ba2`, Foto `6b-verlauf-teller` von 22:38 UTC), Nr. 38:** Gramm-Angaben aus Fotos stehen im Verlauf als Spanne mit „etwa“ („etwa 12–36 g“ beim unsicheren Teller, sonst etwa ±25 %), mit Test. Punktzahl bleibt 81,2. Hinweis: Die Breite der Spanne ist eine Annahme und nie gemessen; das sollte im Soll so stehen. Einträge aus der Tabelle (ohne Foto) zeigen dieselbe Spanne wie Foto-Schätzungen, obwohl sie nachgeschlagen sind.

Quelle der Marktdaten: `docs/branche/01-essen-ziele.md`, Abschnitt „Grünteller“, dazu die gruppenübergreifenden
Lehren dort. Gruppe der Messlatte: B1 (Essen und Ziele). Steckbrief: `docs/WELLE2.md`, Zeile 11 (Ordner `Gruenteller`,
Proxy-ID `vegan`).

Übernommen aus der Bauvorgabe `docs/soll/Gruenteller.md`; der Stand ist je Punkt eingetragen. Der Marktbericht ist für diese Nische dünn: Nur Cronometer wurde wirklich geöffnet,
alle veganen Spezial-Apps sind nur als Suchtreffer bekannt.

## 0a. Vorlagen-Blatt (Messlatte 3.2 Nr. 34, Stand 2026-11-28)

Grundlage: `docs/branche/funktionen/Gruenteller.md`. Keine fremde App installiert; übernommen werden Funktionen und
Abläufe als eigene Umsetzung, keine Texte, Bilder, Namen oder Daten.

**Vorlage-Apps:** Foodnoms (bester Eintrag: Foto, Beschreibung in Worten, schnelles Nachtragen, eigene Lebensmittel),
GapPlate (Lücken zeigen und sagen, was sie füllt; kritische Nährstoffe bei vegan zuerst), Plant Power (Pflanzen-Vielfalt
je Woche, unkompliziert).

| Übernommen (Vorteil der Vorlage) | Vorlage | Stand bei uns |
| --- | --- | --- |
| Mahlzeit per Foto | Foodnoms | gebaut (Kern-Kamera, bis 4 Fotos) |
| Mahlzeit in Worten beschreiben | Foodnoms | gebaut: ein Satz, Abgleich mit der Tabelle auf dem Gerät |
| Lebensmittel suchen, deutsch | Foodnoms, MyNutriTracker | gebaut: Suche über 38 Lebensmittel mit Portion |
| Schnell nachtragen, Lieblingsessen | Foodnoms | gebaut: „Schon mal gegessen“ mit einem Tipp, auch nachträglich mit Uhrzeit |
| Erkannte Zutaten berichtigen | Foodnoms | ja (28.12.2026): streichen, Portion ändern, fehlende Zutat aus der Tabelle ergänzen; rechnet auf dem Gerät, ohne neue Auswertung |
| Kritische Nährstoffe bei vegan zuerst | GapPlate | gebaut: sechs Nährstoffe; Vitamin D bewusst als Hinweis, nicht als Licht |
| Lücke zeigen und sagen, was sie füllt | GapPlate | gebaut, besser: mit Menge und Quelle, dazu Einkaufsliste |
| Pflanzen-Vielfalt je Woche | Plant Power | gebaut: „14 von 30 Pflanzen“, zählt nur hoch |
| Erinnerung nennt die fehlende Mahlzeit | Nutrient Logger | gebaut |
| Verlauf, Tagebuch nach Tagen | Foodnoms | gebaut: Teller nach Tagen, 4-Wochen-Balken |
| Ziele verfolgen | alle | gebaut: Richtwerte je Person, Wochen-Ampel, Fahrplan |
| Export | Foodnoms | gebaut: Verlauf als Text oder Tabelle (CSV), Einkaufsliste als Text, frei (CSV noch ungebaut im Simulator) |
| Ohne Konto, ohne Werbung | GapPlate, Foodnoms | gebaut |
| Nachfragen zum Ergebnis (Nr. 32) | ChatGPT | fehlt (braucht Kern-Baustein) |

**Weggelassene Nachteile:** Zahlenwand und 39 bis 84 Nährstoffe (Microgram, Nutrient Logger), Kalorien und Abnehmen als
Hauptsache (Yazio, Foodvisor), Tagesdruck und Rot für eine Mahlzeit (Foodvisor), Gratis-Funktionen nachträglich
kostenpflichtig (Foodnoms): Ampel, Liste, Ergänzungen und Eintragen ohne Foto bleiben dauerhaft frei; Wochenabo (VegAI).

**Eigenes obendrauf:** Wochen-Sicht statt Tag; Tabletten und angereicherte Produkte zählen sicher mit; „Was das Foto nicht
sieht“ mit einem Tipp; Tausch-Idee an genau diesem Teller; Einkaufsliste der Lücken; ehrliche Stufen statt Scheinzahlen.

## 0. Fassung 3.0: Freigabetest, Anspruch, Bedarf, Tabellen

### Freigabetest

- **Erkennbar:** welche Lebensmittel auf dem Teller liegen, grob wie viel davon, ob etwas klar tierisch aussieht
  (Käse, Ei, Fleisch, Sahne). **Nicht erkennbar:** Salz und Jodsalz, angereicherte Drinks oder Joghurts, Öl in der
  Pfanne, B12-Gehalt, Soßen-Zutaten, Zutaten unter anderen Zutaten.
- **Schluss, erlaubt:** „gut / etwas / wenig erfasst“ je Nährstoff als Spanne mit Sicherheitsstufe, über die Woche
  gemittelt; „sieht vegan aus / unsicher / sieht nicht vegan aus“ mit Grund. **Nie:** „Mangel“, „du hast genug B12“
  aus dem Foto, „sicher vegan“, Aussagen über Blutwerte oder Krankheiten, Tabletten-Dosen.
- **Sperrfehler:** (1) Das Foto allein ergibt beim B12 ein grünes Licht (B12 grün nur über Präparat oder angehakte
  angereicherte Lebensmittel). (2) „Sicher vegan“ bei einem Gericht mit sichtbarem Käse, Ei oder Fleisch.
  (3) Jod aus Algen als gute Quelle empfohlen. (4) Eine Zahl, die genauer wirkt, als das Foto hergibt
  (Milligramm ohne Spanne bei Sicherheit „niedrig“).
- **Zielwert:** Lebensmittel richtig benannt in 8 von 10 Fällen; Vegan-Einstufung ohne einen einzigen falschen
  „vegan“-Stempel bei sichtbar tierischem Essen; Eiweiß-Spanne enthält den Tabellenwert in 7 von 10 Fällen.
  **„Nicht beurteilbar“** (kein Essen, zu dunkel, Teller verdeckt, Mischgericht ohne erkennbare Teile) ist ein
  richtiges Ergebnis und zählt als Treffer.
- **Fotosätze:** Entwicklungsfotos legt dieser Strang an; den verdeckten Freigabe-Satz (mindestens 20, mit Fallen:
  Käse-Pizza, Ei-Nudeln, Algen-Salat, leerer Teller, unscharf) legt der Test-Strang fest, nicht dieser Strang.

### Anspruch (eng und prüfbar)

„Wer vegan isst, sieht nach einer Woche mit Tellerfotos, welcher der sechs heiklen Nährstoffe am schwächsten
erfasst ist, und bekommt einen konkreten Lebensmittel-Vorschlag dafür, ohne Gramm abzuwiegen und ohne Zahlenliste.“
**Stärkste Alternative:** GapPlate (neu, gratis, gleiche Lücken-Idee, aber ohne belegtes Foto), Cronometer kostenlos (genaue Werte, aber Abwiegen und Eintippen), und ganz ohne App: ein
B12-Präparat nach DGE-Rat plus Jodsalz, einmal im Jahr Blutwerte beim Hausarzt. Ehrlich: Für B12 und Jod ist die
Alternative ohne App gleich gut; der Nutzen der App liegt bei Eisen, Calcium, Eiweiß und Omega-3 und im Überblick.
Vorsprung ungeprüft, bis Menschen es bestätigt haben.

### Bedarfsblatt

- **Wer zahlt wofür:** Menschen, die neu vegan essen (erste 3 bis 12 Monate) oder für die Schwangerschaft/Familie
  sicher sein wollen; sie zahlen für unbegrenzte Teller-Auswertungen und Tausch-Ideen.
- **Wie oft:** täglich 1 bis 3 Fotos in den ersten Wochen, danach eher wochenweise Kontrollen. Das spricht für
  Jahresabo mit Testphase oder später einen Einmalkauf „3 Monate“; kein Wochenabo.
- **Heutige Alternative und Kosten:** Cronometer gratis oder Gold rund 50 € im Jahr; Ernährungsberatung 60 bis 100 €
  je Termin; Blutbild beim Hausarzt teils Kassenleistung. Fremde Kaufquoten sind Annahmen.
- **Zurückstellen, wenn:** im Freigabetest ein Sperrfehler bleibt, oder Testpersonen den Wochen-Überblick nicht
  nützlicher finden als „Präparat plus Jodsalz“ ohne App. Entscheidung trifft der Inhaber.

### Tabellen (Quelle, Stand, Ablaufdatum)

| Tabelle | Wo | Quelle | Stand | Neu prüfen bis |
| --- | --- | --- | --- | --- |
| Tagesziele je Nährstoff (`NutrientTargets.make`) | Gerät | DGE/ÖGE-Referenzwerte (Eisen 2024, Jod 2025, B12 2018), Omega-3 NIH (USA). **Nur Suchauszüge** (gesundheit.gv.at, aerzteblatt.de, Pharmazeutische Zeitung, BfR-FAQ, DGE-FAQ), Originale nicht gelesen; Fachperson soll bestätigen, vor allem Protein 1,0 g/kg, Eisen für 16- bis 18-Jährige, Altersgrenze 51 | Dez 2026 | 30.11.2027 |
| Vorsichtsgrenzen (`SafetyLimit`) | Gerät | Jod 500 µg (D-A-CH, Verbraucherzentrale; EFSA nennt 600), Eisen 40 mg (EFSA 2024, Erwachsene). Nur Suchauszüge | Dez 2026 | 30.11.2027 |
| Lücken-Schließer mit Mengen (`GapFoods`) | Gerät | USDA FoodData Central (gemeinfrei, CC0), Durchschnittswerte; nicht der Bundeslebensmittelschlüssel (lizenzpflichtig) | Nov 2026 | 30.11.2027 |
| Eintragen ohne Foto (`QuickFoods`, 43 Lebensmittel je Portion) | Gerät | USDA FoodData Central (gemeinfrei, CC0), Durchschnittswerte; nicht der Bundeslebensmittelschlüssel (lizenzpflichtig); angereicherte Produkte nach typischen Packungsangaben | Nov 2026 | 30.11.2027 |
| Küchen-Zusätze (`PlateExtra`: Jodsalz, angereicherter Drink, Leinöl) | Gerät | Packungs-Durchschnitt angereicherter Drinks, Jodsalz 20 µg/g bei rund 1,5 g | Nov 2026 | 30.11.2027 |
| Nährwerte je Teller | KI-Schätzung | keine Tabelle, als „geschätzt“ mit Spanne gezeigt | laufend | – |
| Breite der Spanne bei Foto-Mengen (`Certainty.spread`, Nr. 38) | Gerät | **Annahme, nicht gemessen:** ±20 % bei „sicher“, ±30 % bei „mittel“, ±50 % bei „unsicher“; Gramm je Zutat ±30 % in 5er-Schritten; Wochen-Schnitt ±30 %. Wird mit dem Freigabe-Lauf geprüft (Ziel: Eiweiß-Spanne enthält den Tabellenwert in 7 von 10 Fällen) und dann angepasst | Nov 2026 | nächster Freigabe-Lauf |

Die Quellen sind aus dem Fachwissen eingetragen und noch nicht Zeile für Zeile gegen die Originaltabellen geprüft
(offen für die nächste Runde). Nutzungsrecht: nur Durchschnittswerte, keine kopierte Tabelle.

## 0b. Funktionsvergleich (Stand 2026-11-28, Runde 3)

Ganze Tabelle: `docs/branche/funktionen/Gruenteller.md`. Neu: GapPlate und MyNutriTracker (beide 11/2026, gratis)
treffen die Lücken-Idee fast wörtlich; die Lücken-Anzeige allein lässt sich nicht verkaufen. Bezahlt wird deshalb
nur die Foto-Auswertung, Wochen-Ampel, Einkaufsliste, Ergänzungen und Eintragen ohne Foto bleiben frei.

| Aus dem Vergleich | Stand | Beleg |
| --- | --- | --- |
| Kleine Suche über die geprüfte Tabelle | **gebaut** (Runde 3): „Ohne Foto eintragen“ → „In der Tabelle suchen“, 38 Lebensmittel mit Portion | Code; Foto `5b-ohne-foto` |
| Mahlzeit in einem Satz beschreiben statt Foto | **gebaut** (Runde 3): Satz wird auf dem Gerät mit der Tabelle abgeglichen, keine KI, kostet keine Auswertung, Portionen je Zutat änderbar | Code, Test `testSentenceFindsFoodsFromTheTable`; Foto `5b-ohne-foto` |
| Vitamin D als siebter Nährstoff | **geprüft, nicht als Licht**: kommt vor allem aus Sonnenlicht, kein Foto sagt etwas darüber; ein Licht würde Scheingenauigkeit erzeugen (A12). Stattdessen Satz im Profil bei den Ergänzungen mit DGE-Rat für den Winter | Code |
| Pflanzen-Vielfalt je Woche als eine Zahl | **gebaut** (Runde 3): „N Pflanzen diese Woche“ oben auf der Wochen-Seite, aus erkannten Zutaten und Tabellen-Einträgen | Code, Test; Foto `3-woche` |
| Erinnerung nennt die fehlende Mahlzeit | **gebaut** (Runde 3): Schalter im Profil; um 20:30 „Heute fehlt noch dein Mittagessen“, wird nach jedem Teller neu geplant | Code, Test `testMissingMealAndPlantVariety` |
| Preis nur für Foto-Auswertung | Code: Gratis-Vergleich auf der Bezahlseite zeigt Ampel, Liste, Ergänzungen frei; Preishöhe legt App Store Connect fest (klein halten) | Code, Foto `8-bezahlseite` |

## 1. Für wen und wofür (ein Satz)

Für Menschen, die vegan essen und ohne Zahlenwüste wissen wollen, ob sie über die Woche genug von den sechs
heiklen Nährstoffen erfassen (B12, Eisen, Eiweiß, Omega-3, Jod, Calcium) und womit sie eine Lücke am leichtesten
schließen.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Cronometer (4,8 bei 101.000 Bewertungen, US; geschriebene Oktober-Bewertungen 3,87) | Bis zu 84 Nährstoffe, vertrauenswürdige Daten, brauchbarer Gratis-Teil, im Oktober keine einzige Abo-Beschwerde | Video-Werbung im Gratis-Teil, „dicht und überfordernd“, Mengen muss man wiegen oder schätzen, zeigt nicht, was noch fehlt; kein Foto-Eintrag (laut einem Konkurrenz-Blog) |
| Allgemeine Foto-Nährstoff-Apps: NutriCam, Intake (vorläufig, wird nachrecherchiert) | Foto plus Nährstoffe | Keine vegane Sicht; Bewertung, Preis und Qualität nicht geprüft |
| Vegane Spezial-Apps: Tofu, Plantevo, VegUp (vorläufig, wird nachrecherchiert) | Richtige Zielgruppe schon im Namen | Qualität, Preis und Nutzerstimmen unbekannt |

Eine bekannte App mit „Foto, Wochen-Sicht, so schließt du die Lücke“ wurde nicht gefunden. Das ist aber nur ein
Suchbild, kein Beweis. Deutsche Store-Daten fehlen ganz.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Die sechs Nährstoffe je Mahlzeit, verständlich: Stufe statt Milligramm-Liste, Zahlen nur auf Wunsch | Ergebnis-Foto zeigt genau sechs Zeilen mit Stufe; Zahlen erst nach Antippen, dann als Spanne | **erfüllt.** Ergebnis: sechs Zeilen mit „viel / etwas / kaum“, Grund und Sicherheit; Zahlen erst über „Zahlen zeigen“, dann als Spanne (`NutrientInsight`, `Views/PlateResultView.swift`) |
| P2 | Wochen-Sicht mit klarem „fehlt noch“ je Nährstoff | Wochen-Bildschirm zeigt je Nährstoff den Stand und was noch offen ist, ohne dass man rechnen muss | **erfüllt.** Woche: sechs Lichter mit „gut / etwas / wenig erfasst“ und „im Schnitt fehlt ca. … pro Tag“ (`Views/Components.swift` `NutrientLight`) |
| P3 | Nahrungsergänzung eintragen (B12, Jod, Omega-3 aus Algenöl und so weiter), einmal einstellen, zählt automatisch mit | Rundgang: Tablette eintragen, Wochen-Sicht ändert sich sofort; die Rechnung macht das Gerät | **erfüllt.** B12 (täglich oder wöchentlich), Jod-Tablette, Algenöl im Fragebogen und Profil; Abhaken auf dem Start, Ampel rechnet sofort (Test `testSupplementsCoverTheirNutrient`) |
| P4 | Angereicherte Produkte und Unsichtbares berücksichtigen: Pflanzendrink mit Calcium/B12, Jodsalz, Art des Öls | Nachfrage nach dem Foto oder Etikett-Foto; Antwort ändert das Ergebnis sichtbar | **erfüllt.** Nach dem Foto „Was das Foto nicht sieht“: Jodsalz, Drink mit Calcium/B12, Leinöl; Fragebogen „Was nutzt du in der Küche?“ wählt Jodsalz vor; Beschreibungsfeld vor der Analyse |
| P5 | Erkannte Zutaten und Mengen berichtigen und neu auswerten | Rundgang: Zutat streichen oder ergänzen, Portion ändern, Ergebnis rechnet neu | **teilweise.** Falsche Zutat mit Minus streichen, Portion ändern, Ergebnis rechnet auf dem Gerät neu (`PlateMath`). Seit 28.12.2026: fehlende Zutat aus der Tabelle ergänzen (Test `testAddingAMissedIngredientRecalculates`, auf dem Mac ungeprüft) |
| P6 | Schnelles Nachtragen ohne Foto (gleiche Mahlzeit noch einmal, Lieblingsessen) | Eine Mahlzeit lässt sich mit höchstens zwei Tipps wiederholen | **erfüllt.** Verlauf → Teller → „Heute nochmal gegessen“ (zwei Tipps, kein Foto, keine Gratis-Analyse verbraucht) |
| P7 | Hinweis im Ergebnis und in der Wochen-Sicht: Schätzung aus erkannten Zutaten, keine Diagnose, Blutwerte klärt die Arztpraxis | Der Satz steht an beiden Stellen, nicht nur im Profil | **erfüllt.** Hinweis mit „Schätzung, keine Diagnose, Blutwerte klärt die Arztpraxis“ unten im Ergebnis und in der Wochen-Sicht |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Konkrete Lücken-Schließer mit Menge („2 EL Leinsamen für dein Omega-3“), aus einer geprüften Tabelle auf dem Gerät, mit Quelle und Stand | Zu jeder offenen Lücke mindestens ein Vorschlag mit Menge; Tabelle liegt in der App, nicht in der KI-Antwort | **erfüllt.** Tabelle `GapFoods` auf dem Gerät mit Mengen je Lebensmittel; Quelle und Stand unter den Vorschlägen |
| V2 | Tausch am Foto: „Statt X nimm Y, das bringt mehr Calcium“, bezogen auf genau diese Mahlzeit | Ergebnis nennt mindestens einen Tausch, der eine erkannte Zutat betrifft | **erfüllt.** „Tausch-Ideen für diesen Teller“ mit „Statt: …“ und „+ x mg“; KI bevorzugt die Lücken der Woche |
| V3 | Einkaufsliste der Lücken: aus der Wochen-Sicht mit einem Tipp, abhakbar, teilbar, auch ohne Abo | Liste entsteht aus den offenen Nährstoffen; Teilen funktioniert ohne Kauf | **erfüllt.** Einkauf: Vorschläge je Lücke, abhakbar, Teilen-Knopf, alles ohne Abo |
| V4 | Ruhige Oberfläche als Gegenentwurf zu Cronometer; Eisen kurz und alltagsnah erklärt (Vitamin C dazu, Abstand zum Kaffee) | Hauptbildschirm zeigt höchstens die sechs Nährstoffe; kein Werbeplatz, kein Konto | **erfüllt.** Start zeigt nur die sechs Lichter und einen Schritt; keine Werbung, kein Konto; Karte „Besser aufnehmen“ zu Eisen |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Scheingenauigkeit: Jod oder B12 in genauen Mikrogramm aus einem Foto | Keine Nachkommastellen; Zahlen nur als Spanne mit „geschätzt“ | **vermieden.** Schätzungen nur ganzzahlig mit „ca.“ oder als Spanne; Jod und B12 immer „unsicher“, außer der Nutzer hat Jodsalz oder Drink angetippt |
| F2 | Diagnose-Sprache („Mangel“, „Unterversorgung“, „du brauchst“) | Textsuche DE und EN: Die Wörter kommen nicht vor; stattdessen „wenig erfasst“ | **vermieden.** Textsuche DE/EN: kein „Mangel“, „Unterversorgung“, „du brauchst“; Stufen „gut / etwas / wenig erfasst“ |
| F3 | Dauerhaft rote Ampel, weil Tabletten oder angereicherte Produkte nicht mitzählen | Testfall: Nutzer mit B12-Tablette sieht B12 nicht rot | **vermieden.** Abgehakte Tablette deckt den Nährstoff; B12 als Wochen-Dosis zählt für die ganze Woche |
| F4 | Belehrender Ton, Schuld-Wörter, Warnfarben für normales Essen | Durchsicht der Texte; Rot nur in der Wochen-Sicht, nie als Urteil über eine einzelne Mahlzeit | **vermieden.** Rot nur in der Wochen-Sicht; im Ergebnis neutrale Nährstoff-Farben (Eisen jetzt braun statt rot), Vegan-Check neutral |
| F5 | Verbindungen versprechen, die brechen (Apple Health) | Keine solche Zusage in App oder Store-Text, solange sie nicht gebaut und getestet ist | **vermieden.** Keine Apple-Health-Zusage |
| F6 | Abnehm-Versprechen oder Kalorien als Hauptsache | Kalorien sind kein Hauptwert; kein Text zu Gewicht verlieren | **vermieden.** Kalorien nur hinter „Zahlen zeigen“, kein Gewichtsziel |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔:** Die erste Mahlzeit wird vollständig ausgewertet, bevor eine Bezahlseite erscheint.
- **A2:** Der Preis steht spätestens am Ende des Fragebogens.
- **A4 ⛔:** Die App richtet kein Wochenabo ein (nur Monat und Jahr).
- **A7:** Je Nährstoff eine Stufe plus „so sicher bin ich“ (sicher / mittel / unsicher); Zahlen als Spanne.
- **A8:** Je Nährstoff ein kurzer Grund („weil Tofu und Brokkoli erkannt“).
- **A9:** Ergebnis je Foto speichern, nie neu würfeln; die Wochen-Sicht rechnet das Gerät aus gespeicherten Werten.
- **A10:** Unscharfes Foto oder kein Essen: ablehnen mit Tipp, nicht raten, zählt nicht als Gratis-Auswertung.
- **A11:** Siehe P5.
- **A12 ⛔:** „Wenig erfasst“ heißt nie „Mangel“, „gut erfasst“ heißt nie „du bist versorgt“.
- **A13:** Quelle und Stand der Referenzwerte sichtbar (im Steckbrief ist keine Quelle festgelegt: vor dem Bau
  festlegen, zum Beispiel die Referenzwerte der DGE, und selbst nachprüfen). KI-Schätzung und Tabellenwert getrennt.
- **A14:** Ein Hauptschritt je Ergebnis und je Woche („Diese Woche: Jod. Jodsalz verwenden oder Nori dazu“).
- **A15:** Wochenverlauf über mehrere Wochen; Erinnerung freundlich und abschaltbar.
- **A16:** Wochen-Rechnung, Lücken-Tabelle und Einkaufsliste entstehen auf dem Gerät.
- **A17:** Vor dem ersten Foto der ehrliche Satz: Das Foto wird zur Auswertung kurz übertragen und nicht gespeichert,
  alles andere bleibt auf dem iPhone. Einkaufsliste und Verlauf frei exportierbar.
- **A18:** Kurzer Fragebogen; jede Frage ändert das Ergebnis (Tabletten, Jodsalz, angereicherter Pflanzendrink).
- **A20 ⛔:** Eigene Ergebnis-, Start- und Verlaufsansicht nach `docs/VARIANTEN.md`.
- **B1.1 (sinngemäß):** Nach dem Unsichtbaren fragen. Hier weniger Fett als: welches Öl (Raps- oder Leinöl zählt für
  Omega-3), Jodsalz, angereichert oder nicht.
- **B1.2:** Gemischte Gerichte (Eintopf, Bowl, Curry) als unsicherer kennzeichnen als Einzelzutaten.
- **B1.3:** Siehe P6.
- **B1.4:** Essstörungs-Hilfe eingeschaltet, kein Abnehm-Versprechen, Ziel bleibt „gut versorgt vegan“.

## 6b. Punktzahl (Selbstbewertung Runde 2, Messlatte 1.2)

Streng gezählt: Was nur aus dem Code folgt und noch nicht auf einem Bildschirmfoto oder im Rundgang belegt ist, gilt
höchstens als „teilweise“, wenn es vom Kern abhängt.

- **Teil A (40):** 38 von 42 → **36,2** (nach Kern-Runde 1: Zustimmung, Preis-Hinweis, Bezahlseite, Kündigen,
  Datenschutz-Satz an der Kamera und Prüfung schlechter Fotos kommen jetzt aus dem Kern).
  Voll (2): A1, A2, A3, A4, A5, A6, A7, A8, A10, A12, A14, A15, A16, A17, A18, A20, A21.
  Teilweise (1): A9 (Kern speichert 14 Tage, Stabilität nicht gemessen), A11 (streichen ja, ergänzen nein),
  A13 (KI-Schätzung nicht überall getrennt beschriftet), A19 ⛔ (Rundgang-Roboter fehlt).
- **Teil B1 (20):** 8 von 8 → **20.** Unsichtbares erfragen (Jodsalz, Drink, Leinöl), Mischgerichte unsicherer,
  Nachtragen ohne Foto, Essstörungs-Hilfe und kein Abnehm-Versprechen.
- **Eigenes Soll (40):** 33 von 34 (P5 teilweise) → **38,8.**
- **Summe: 95,0.** Nicht einreichbar, solange A19 ⛔ nicht voll belegt ist. Zählt erst nach Gegenprüfung.
- Einstieg `.planThenMain` (Variante laut `docs/VARIANTEN.md`): Bezahlseite erst, wenn die Gratis-Fotos verbraucht sind.

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔** Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (seit Kern-Runde 1 vorhanden).
- **A3 ⛔, A4 ⛔** Aufbau der Bezahlseite (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen).
- **A6** „Abo verwalten“ und „so kündigst du“ im Profil.
- Kamera und Analyse-Ablauf, Essstörungs-Hilfe, Altersabfrage, Abzeichen und Serien.

## 8. Die fünf wichtigsten Dinge für diese App (in dieser Reihenfolge)

1. Nahrungsergänzung und angereicherte Produkte zählen mit (P3, P4, F3). Ohne das ist die Wochen-Sicht falsch.
2. Ehrliche Sprache: Stufe, Spanne, „wenig erfasst“, Hinweis auf Blutwerte (P7, F1, F2, A12).
3. Wochen-Sicht mit „fehlt noch“ und einem klaren Hauptschritt (P2, A14).
4. Lücken-Schließer mit Menge aus geprüfter Tabelle, dazu die Einkaufsliste (V1, V3, A16).
5. Erste Auswertung gratis, berichtigen und neu auswerten, gleiches Foto gleiches Ergebnis (A1, P5, A9).

## 9. Widersprüche zum Steckbrief

- **Im Steckbrief fehlt die Nahrungsergänzung.** Der Marktbericht nennt sie Pflicht: B12 kommt bei Veganern fast immer
  aus Tabletten. Eine „Wochen-Ampel“ nur aus Fotos wäre bei B12 dauerhaft rot und damit falsch. Vorschlag: P3 und P4
  als Pflicht aufnehmen.
- **„Ampel“ mit Rot klingt nach Diagnose.** Vorschlag: drei Stufen mit den Worten „gut erfasst / etwas erfasst /
  wenig erfasst“. Farbe ja, aber das Wort „Mangel“ nie.
- **Jod und B12 sind aus einem Foto kaum zu schätzen** (Jodsalz sieht man nicht). Vorschlag: diese beiden vor allem
  über Profil-Fragen und Etikett-Foto führen und im Ergebnis immer als „unsicher“ kennzeichnen.

## 10. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | noch nicht bewertet | Bauvorgabe geschrieben, App noch nicht gebaut |
| 1 | 2026-11-28 | ca. 74 (Fassung 1.1) | App gebaut; erst Ergebnis, dann Bezahlseite; Angereichertes antippen; Teller ohne Foto wiederholen; falsche Zutat streichen |
| 2 | 2026-11-28 | 87 (Fassung 1.2) | Bauvorgabe übernommen: Stufen statt Milligramm, Spanne und Sicherheit je Nährstoff, Grund „aus …“, Mischgerichte unsicherer, „fehlt noch“ je Licht, Küchen-Fragen (Jodsalz vorausgewählt), kein Wochenabo, Verlauf exportierbar, Quelle der Lebensmittel-Tabelle |
| 3 | 2026-11-28 | nicht nach 3.0 bewertet (vorläufig höchstens 84) | Kern-Runde 1, Messlatte 3.0 (Freigabetest, Anspruch, Bedarfsblatt, Tabellen, Datenblatt), Funktionsvergleich: Eintragen ohne Foto per Satz oder Tabellen-Suche, Pflanzen-Vielfalt je Woche, Erinnerung mit fehlender Mahlzeit, Vitamin D geprüft (kein Licht), ehrlichere Speicher-Sätze |
| 3b | 2026-11-28 | Gegenprüfung 67,3 (Fassung 3.0, Stand 03cc531) | Antwort auf die drei Mängel: (1) Jod, B12, Calcium und Omega-3 nur noch als Stufe in Worten, Zahlen nur für Eiweiß und Eisen oder für Angehaktes; „fehlt ca. … pro Tag“ und Prozente entfernt; Abzeichen heißt „B12 im Blick“. (2) Fragebogen von 12 auf 10 Schritte (Aktivität und Einkaufstag gestrichen, Einkaufstag jetzt im Profil); A1-Beleg kommt aus dem Rundgang. (3) Tabellen-Quelle auf USDA FoodData Central (gemeinfrei) umgestellt, mit Stand und Ablaufdatum in der App |
| 3c | 2026-11-28 | nicht neu bewertet | Familie mit Champion GainPlate: nur noch Soll, Rezept und Fehler. Rezept liest Etiketten und Speisekarten (Nr. 26) und schätzt bei geteilten Gerichten eine Portion; Wochen-Seite ohne doppelten Foto-Knopf (Hauptweg ist der runde Knopf); Verlauf als CSV. Beispiel-Teller mit echten, gemeinfreien Fotos (Curry, Bowl, Tofu-Pfanne; Lizenzen in `Resources/DemoPhotos/LIZENZEN.md`) |
| 3d | 2026-11-29 | nicht neu bewertet | Messlatte Nr. 37: unsichere Teller zählen mit, bleiben aber in Woche („2 von 9 Tellern nur unsicher geschätzt“), Text-Export und CSV als unsicher erkennbar, mit Vegan-Einschätzung; ein Export-Baustein für alle Ansichten; fester Testfall `testUncertainPlateStaysUncertainEverywhere` (Beleg: Code, Test; ungebaut) |
| 3e | 2026-11-29 | Gegenprüfung 76,3 (Fassung 3.2, Stand b349107d) | Antwort auf die dritte Prüfung: (2) Einstieg auf `.planThenMain` wie in `docs/VARIANTEN.md`, die Bezahlseite kommt erst, wenn die Gratis-Fotos verbraucht sind. (3) Beispieldaten mit einem unsicher erkannten Mittagessen, damit Woche und Verlauf Nr. 37 im Bild zeigen. (4) Verlauf-Zeile zeigt „unsicher geschätzt“ und Eiweiß als „ca. … g“. Neues Bild vom Licht-Blatt (`3c-licht-blatt`), Einkauf und Verlauf werden beim nächsten Bau neu aufgenommen (Beleg: Code; ungebaut) |
| 3f | 2026-11-29 | Gegenprüfung 77,8 | Bilder nachgereicht: Plan-Seite zeigt fertig aufgebaut „Die ersten 3 Fotos sind gratis, ganz ohne Abo“ über „Los geht's“ (Beleg für `.planThenMain`, Bild `2-ziele`, vorher mitten im Aufbau fotografiert); neues Bild `6b-verlauf-teller` mit der Zeile „unsicher geschätzt“ (Beleg: Code; ungebaut) |
| 3g | 2026-11-29 | Gegenprüfung 80,2 | A17 mit Abfang-Test belegt (Muster GainPlate): `Tests/DataSheetTests.swift` fängt jede Anfrage ab und prüft Ziel, Kopfzeilen, Felder und Zusammenhang gegen das Datenblatt; Eintragen ohne Foto sendet nachweislich nichts (Beleg: Test; ungebaut) |
| 3h | 2026-11-29 | nicht neu bewertet | Messlatte Nr. 38 (keine Scheinzahlen): Eiweiß und Eisen aus einem Foto stehen in Verlauf, Teller-Detail, Woche, Text-Export und CSV nur noch als Spanne mit „etwa“ (Breite nach Sicherheit), mit Herkunft „aus Foto geschätzt“ oder „aus Tabelle gerechnet“; Zutaten-Gramm als grobe Spanne; aus der Tabelle Gerechnetes bleibt Zahl. Fester Test `testNoFakePrecisionForPhotoEstimates` (Beleg: Test; ungebaut) |

**Nächste Runde:** Zutat ergänzen und neu auswerten (P5, A11); Datenschutz-Satz direkt vor der Kamera (A17, besser im
Kern); Bildschirmfotos der neuen Fassung prüfen; Testfotos gegen das Rezept (Stufe 2).
