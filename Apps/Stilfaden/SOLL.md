# Soll-Konzept: Stilfaden

Stand: 2026-11-28 · Messlatte-Fassung: 3.0 · Punktzahl: 69,2 von 100 (inkl. A21 nach Zustimmungs-Foto), unabhängig geprüft
auf Sammelzweig `f6d1e87`; Freigabetest noch nicht geprüft. Danach behoben (Stand nach `f6d1e87`): Datenschutz-Satz nennt alle
übertragenen Angaben, Bezahlseite zeigt nur, was das Abo bringt, 7 Tage gratis. Frühere 81 (Fassung 1.2) gelten nicht mehr.

## Spitzenplan (30.12.2026)

**Hauptsache:** Morgens in ein paar Sekunden wissen, was ich aus meinem eigenen Schrank anziehe.

| Seite | Zweck | Hauptaktion | Nächster Schritt |
| --- | --- | --- | --- |
| Heute | eine Kombi für heute | „Trage ich heute“ | Seite „Heute getragen“ |
| Schrank | alle Teile mit ihren Tragetagen | Teil antippen | Teil ändern oder heute tragen |
| Bilanz | was ich wirklich trage | Tag antippen | nachtragen oder ändern |
| Ich | Stil, Erinnerung, Sprache, Abo, Daten | Zeile antippen | die Unterseite |
| Ergebnis nach dem Foto | ein Rat, darunter die Teile zum Prüfen | Speichern | Schrank oder Heute |

**Signaturmoment:** Nach „Trage ich heute“ näht der rote Faden an jedem Teil den Stich von heute, von oben nach unten, mit leisem Tick am Ende.

**Gewolltes Gefühl:** „Ich habe genug, und ich trage es.“

**Verstöße und Abhilfe**
- ✓ R1, T2: Teil, Ergebnis, Kalendertag, eigene Kombi, Wochenplan und Foto eines Teils: weg ohne Frage, danach steht „Zurücknehmen“ da und läuft
  nicht ab. Foto, eigene Kombi und Wochenplan verschwanden vorher ohne Frage und ohne Weg zurück.
- ✓ K6: Teil ohne Foto, Tag nachtragen, Teile berichtigen, Kombi bauen: Angefangenes geht nicht mehr durch Wischen oder das Kreuz verloren.
- ✓ R3: Ließ sich nichts speichern, sagte die App trotzdem „gespeichert“. Jetzt steht alles wie vorher, und sie sagt, was zu tun ist.
- ✓ R3: Ein Foto, das sich nicht öffnen lässt, wurde still übergangen. Jetzt steht es am Teil.
- ✓ D2: Schrift, die auf unter 11 Punkt schrumpfen durfte (Wochentage, Namen, Bezahlseite), bleibt darüber.
- ✓ B6: Alle Bewegungen achten auf „Bewegung reduzieren“, vorher nur die großen.
- ✓ E2: Der Stich stand schon fertig da. Jetzt wird er genäht, unter einer Sekunde, und hält nichts auf.
- Offen, R1: „Zusammenlegen“ lässt sich nicht zurücknehmen. Eine eigene Seite zeigt vorher beide Teile und sagt es. „Alles löschen“ fragt weiter nach.

**Behobene Fehler**
- ✓ Ab der 31. eigenen Kombi verschwand die älteste ohne ein Wort, auch beim Einlesen einer Sicherung.
- ✓ Einen Kalendertag ändern löschte erst den alten Eintrag und speicherte dann den neuen. Jetzt beides in einem Zug.
- ✓ Blieb die App über Mitternacht offen, zeigte „Heute“ weiter den alten Tag.

**A-Regeln ohne Befund im Quelltext:** F1, F4, S2 (Kamera erst beim Auslöser, Mediathek ohne Erlaubnis), K1, K2 („bitte ansehen“), K3
(Preise nur selbst eingetragen), K7, T3, T5 (jede Wischgeste hat eine Taste), B3, D3, D4, D5, D15, D18.

**Was schiefgehen könnte und wie es geprüft ist**
- Zurückgeholtes Teil ohne Foto, Plan oder Kombi: `testRemovedGarmentComesBackCompletely`.
- Falsche Tragetage nach dem Zurückholen: `testDeletedDayComesBackWithItsNumbers`.
- Speicher voll: `testFailedSaveLeavesNothingBehind`.

**Am Gerät prüfen**
- Zeile „Zurücknehmen“ über der Leiste unten in Schrank, Bilanz und Heute, auch bei größter Schrift.
- Der Stich nach „Trage ich heute“ mit einem und mit fünf Teilen.
- Schrank mit mehreren Hundert Teilen flüssig rollen.

**Nur Niels**
- Soll „Zusammenlegen“ auch zurücknehmbar werden, oder reicht die Seite mit beiden Teilen davor?

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · **Fassung 3.0** · Code-Stand: Sammelzweig `f6d1e87` · 11 Bildschirmfotos (19:59 UTC), neuer als der Code (19:41 UTC)

Zweite Prüfung. Die erste (Fassung 2.0, Stand `319e6f0`) ergab 60,9; die Zahlen sind wegen der neuen Fassung nicht direkt vergleichbar.
„Erfüllt“ nur mit Foto oder Test; nur Code zählt als „teilweise“. A17 höchstens „teilweise“, bis das Datenblatt am gebauten Stand geprüft ist.

**Geprüfte Punktzahl (F3.0): 69,2 von 100** (Kopfzeile oben nennt noch 81 nach Fassung 1.2, bitte ersetzen) · Teil A 28,6 (30 von 42) · Teil B 10,0 (nur ein passender Punkt, darum höchstens 10) · Eigenes Soll 30,7 (23 von 30)

| Freigabe nach 3.0 | Stand |
| --- | --- |
| Freigabetest (verdeckte Fotos, Sperrfehler) | **nicht geprüft** (nicht „durchgefallen“): es gab noch keinen Lauf |
| Sperrfehler und Zielwert im Soll festgelegt | vorhanden |
| Anspruch formuliert | vorhanden |
| Datenblatt in `APP.md` | vorhanden und vollständig gegen `Recipe.swift` gelesen, am gebauten Stand noch nicht geprüft |
| Nicht voll erfüllte Sperrpunkte | A3, A4, A12, A19, A20 |

**Behoben und belegt:** kein Wochen-Abo mehr (`Recipe.swift`: nur Jahr und Monat), keine „Stil-Note“ mehr (Ergebnis-Foto: Stufe in Worten mit Grund), Zustimmung nennt den KI-Dienst, dunkle Ansicht lesbar (Fotos 9), Bezahlseite ohne Worttrennung, Bilanz mit Kosten pro Tragen und Monatsansicht, Kündigen im Profil, Sicherung und Korrigieren mit Tests.

**Nachtrag 28.11., 21:30 UTC (Stand `8f9cc05`, keine neue Zahl):** Mangel 1 ist behoben und am Text geprüft (`scan.privacy` nennt Foto, Namen der Teile, Anlass, Wetter und die Antworten zu Stil, Farben und Ziel). Bei Mangel 2 sagt die Bezahlseite jetzt, was gratis bleibt (`paywall.sub`); „3 Tage“ ist ein Kern-Fehler. Die Zahl bleibt 69,2, weil A17 und A15 ohnehin erst mit Prüfung am gebauten Stand und echten Preisen voll zählen. Die nächste Zahl wird nach Fassung 3.2 vergeben (Direktvergleich mit allgemeiner KI, Tipper bis zum Ziel), sobald der Freigabe-Lauf vorliegt.

**Die drei wichtigsten Mängel**
1. Der Datenschutz-Satz ist besser, aber noch nicht ganz richtig: Er nennt „das Foto und die Namen deiner Teile“ und sagt „Alles andere bleibt auf dem iPhone“. Mitgeschickt werden laut `Recipe.swift` und Datenblatt aber auch Stil, Farben, Ziel, Anlass und Wetter. Der Satz sollte die Antworten aus dem Fragebogen nennen.
2. Bezahlseite: Das Foto zeigt „3 Tage kostenlos testen“ mit Beispielpreisen, das Rezept sagt 7 Tage. Damit gibt es weiter keinen Beleg für die echte Preisangabe (A15 teilweise). Dazu zeigt die Seite „Digitaler Schrank“, „Kombis für jeden Tag“ und „Kosten pro Tragen“ als Kacheln unter „Unbegrenzt“, obwohl alle drei gratis sind.
3. Kein Freigabe-Lauf: „kein Wort über den Körper“ und „keine Marke ohne lesbares Etikett“ sind nur als Anweisung vorhanden, nicht gemessen (A12, F2, V2 teilweise). Erstes Ergebnis ist im Foto weiter nur ein Beispiel (Demo).

Berichtigung 28.11., 20:45 UTC: A21 (Zustimmung mit Namen des KI-Dienstes) ist durch das Foto der Zustimmung belegt und zählt jetzt wie bei den anderen Apps als erfüllt. Die Zahl steigt dadurch um zwei Punkte in Teil A. (vorher als offen gezählt)

### Zweite Prüfung (2026-11-30, 03:35 UTC, Fassung 3.2 mit Nr. 36 bis 38)

Stand: Sammelzweig `69ad13a6`, App-Code `a144a19f` (00:33 UTC), 10 Fotos von 00:23 und 00:44 UTC; zwei Fragebogen-Bilder vom 28.11. zählen nicht. Anlass: Urteil 1 (`docs/qualitaet/gegenlesen/app-stilfaden-1.md`, Abschnitt E). Nur aus Code, Tests und Bildern.

**Geprüfte Punktzahl (F3.2): 74,7 von 100** (vorher 69,2 nach 3.0) · Teil A 31,4 (33 von 42) · Teil B 10,0 (wie bisher nur ein passender Punkt) · Eigenes Soll 33,3 (25 von 30). Getrennt: Produkt 30 von 34, Genauigkeit 3 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und belegt:** Bezahlseite mit Preis, Gratis-Tagen und dem Satz, was frei bleibt; bei größter Schrift ist der Kaufknopf zu sehen (A19 erfüllt). Kündigen im Profil. Bilanz erklärt „genutzt“ und rechnet Kosten pro Tragen nur aus eingetragenen Preisen (Nr. 38 hält, Test `testShareTextHasNoEstimatedNumbers`). Nr. 37: unsicher erkanntes Teil trägt „Prüfen“, die Bilanz sagt „1 von 14 Teilen noch nicht bestätigt“ (Test `testUnsureStaysOpenEverywhere`). „Lange nicht getragen“ als Filter, „Deine Kombi“ auf Heute. **A17 ist erfüllt** (Abfang-Test; beim Kauf-Check gehen Namen, aber keine Preise und Tragezahlen hinaus).

**Mängel**
1. Genauigkeit: Der Freigabe-Lauf vom 28.11. (12 von 14, ein Sperrfehler) gilt nach der Rezept-Änderung von 22:10 UTC nicht mehr; der Entwicklungs-Satz hatte 12 von 22 mit vier Sperrfehlern und einem angenommenen Fehlfoto. Seither nichts gemessen. A10 offen, A9 und A12 teilweise. Das ist der größte Abstand zu 85.
2. Bild `4-ergebnis` ist weiter ein „Beispiel-Ergebnis (Demo)“ und passt nicht zum Foto: Zu sehen ist nur eine Jeans, der Text lobt „Weißes Hemd und helle Jeans“. Die Überschrift „Frisch, hell und unkompliziert“ ist ein Urteil.
3. „Kombi als Bild“ ist nur halb belegt: In „Deine Kombi“ haben zwei von drei Teilen kein Foto, nur Platzhalter.
4. Ohne Bild, nur Tests: eigene Kombi bauen, ein Teil tauschen, Serien-Aufnahme.
5. Der schwebende Mittelknopf liegt in Schrank und Bilanz weiter über dem Inhalt. „Genauer“ fehlt im Bild der Stilfaden-Seite (gemeldet).

### Dritte Prüfung (2026-11-30, Sammelzweig `f29d8181`, nur Code, Tests und Bilder)

Stand: App-Code `6eab5af6` (01:04 UTC), neue Bilder von 01:17 UTC (Heute, Kombi bauen, Tauschen, Ergebnis, Serie, Heute dunkel).

**Geprüfte Punktzahl (F3.2): 78,8 von 100** (vorher 74,7) · Teil A 31,4 (33 von 42) · Teil B 10,0 · Eigenes Soll 37,3 (28 von 30). Getrennt: Produkt 30 von 34, Genauigkeit 3 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und belegt**
- „Deine Kombi“ zeigt drei echte Fotos (Bild `3-heute`, auch dunkel).
- Eigene Kombi bauen, ein Teil tauschen und die Serien-Aufnahme sind jetzt im Bild belegt (`3b`, `3c`, `5b`). Dafür drei Punkte mehr im eigenen Soll.
- Bild `4-ergebnis` passt jetzt zum Foto (Bluse und helle Jeans), die Überschrift ist sachlich, „Rückmeldung zur Kleidung“ steht am Foto.

**Offen**
1. Genauigkeit, unverändert der größte Abstand zu 85: Es gibt keinen gültigen Lauf. Die KI-Anweisung wurde erneut geändert (neutrale Überschrift), damit gilt auch kein älterer Lauf (Nr. 35). A10 offen, A9 und A12 teilweise.
2. Das erste Ergebnis ist weiter ein „Beispiel-Ergebnis (Demo)“. Das ist ehrlich beschriftet, aber kein Beleg für ein echtes Ergebnis.
3. Mittelknopf: Die Bilder von Schrank und Bilanz (00:44 UTC) sind älter als die Korrektur (01:04 UTC). Auf „Heute“ verdeckt der Knopf nichts. Für Schrank und Bilanz fehlt das neue Bild, deshalb noch kein Punkt.
4. Die zwei Fragebogen-Bilder sind vom 28.11. und zählen nicht.
5. Rechtlich und am Gerät offen wie bisher (iPhone-Test, echte Preise).

Ohne neue Messung der Erkennung bringen weitere kleine Runden kaum noch Punkte.

**Berichtigung zur dritten Prüfung (30.11.2026): 79,7 statt 78,8**

Ich habe das Alter der Bilder am Datum der letzten Änderung im Repo gemessen. Das war hier falsch: Die CI löscht bei jedem Lauf alle Bilder der App und macht sie neu (`.github/workflows/ci.yml`, Schritt „Verkleinert ins Repo legen“). Ein Bild mit altem Datum ist also nicht alt, sondern seither gleich geblieben. Die zwei Fragebogen-Bilder und die Bilder von Schrank und Bilanz gelten damit für den Stand `6eab5af6`.

- Die Fragebogen-Bilder zählen wieder. Teil A 34 von 42, neue Zahl **79,7** (Teil B 10,0, eigenes Soll 28 von 30; Produkt 31 von 34, Genauigkeit 3 von 8).
- Mittelknopf: Die Korrektur ändert nur den Abstand am Listenende. Das obere Bild kann sie nicht zeigen. Dafür braucht es ein Bild vom Ende der Liste oder einen Test. Bis dahin bleibt es bei „nur im Code“.

**Nachtrag 30.11.2026 (Sammelzweig `647e15b8`): 80,7**

Bild `5c-schrank-ende` zeigt das Ende der Schrankliste: Die letzten Teile sind ganz zu sehen, darunter bleibt Abstand, der Mittelknopf verdeckt nichts. Der Punkt zählt. Teil A 35 von 42, Teil B 10,0, eigenes Soll 28 von 30. Getrennt: Produkt 32 von 34, Genauigkeit 3 von 8.

Kleine Reste ohne Abzug: Für die Bilanz gibt es kein Bild vom Seitenende. Beim Scrollen liegen Uhrzeit und Kopfknöpfe ohne Hintergrund über den Fotos der Teile, das wirkt unruhig.

Offen bleibt die Genauigkeit (kein gültiger Lauf, Ergebnis nur Demo). Nicht einreichbar.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Stilfaden.md` (14 Apps, 21 Funktionen). N5: 10 von 12 Muss-Funktionen ganz.

- **Neu aus dem Vergleich:** Dichteste Nische aller unserer Apps (Fits, Alta, Whering, Combyne je über 1.500
  Bewertungen in Deutschland). Ehrliche Schrank-Apps sind beliebt, „KI-Stylisten“ mit Bezahlseite nach dem
  Fragebogen fallen durch (geschrieben 1,9 bis 2,6). Cladwell hat seit 28.11.2026 ebenfalls „mehrere Teile aus einem
  Outfit-Foto“.
- **Übernehmen (Muss):** Wiedererkennen messen (sieben Outfit-Fotos, kein doppeltes Teil); Grund zu jedem Vorschlag.
- **Übernehmen (Kür):** „Lohnt sich der Kauf?“ per Foto gegen den eigenen Schrank (Vorbild Acloset); Monatsansicht
  der getragenen Outfits; eine Zahl zum Erzählen; Start-Auswahl „Das trage ich oft“.
- **Vorsprung:** Nutzen ab dem ersten Foto, kein Wort zum Körper, kein Konto, keine Obergrenze, kein Guthaben,
  Sicherung frei, Lücken statt Kauf-Tipps.
- **Weglassen:** Körpertyp und Noten, Anprobe im Bild, Postfach durchsuchen, Gemeinschaft und Läden, Farbtyp (das ist Farbsaison).
- **Umgesetzt (2026-11-28, Beleg: Code + Test, Foto folgt):** Grund zu jedem Vorschlag (`testEverySuggestionHasAReason`;
  neue Gründe „Schick-Stufe passt“, „Länger nicht getragen“, „Beste Wahl aus deinem Schrank“); Monatsansicht der
  getragenen Tage in der Bilanz (`WearCalendar`, `testWearCalendar`); eine Zahl zum Erzählen („Ich trage 72 % meines
  Schranks“, Teilen-Knopf in der Bilanz); Start-Auswahl „Das trage ich oft“ bei leerem Schrank (zehn Grundteile, ohne Foto,
  kostet keinen Check). Wiedererkennen messen: Fälle beim Test-Strang angefragt, braucht passende Fotos.
  Offen: „Lohnt sich der Kauf?“ per Foto gegen den eigenen Schrank (eigener Auswerte-Modus, nächste Runde).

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
| A18 | erfüllt | 4 Fragen; Anlass, Stil, Farben und Ziel gehen an die KI. Das Ziel der Bilanz hat eine Vorgabe (12 Teile) |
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

## Neue Marktfunde (Runde 3, 2026-11-28 abends)

Quelle: Nachrecherche in `docs/branche/` (dort mit Belegstufe). Bitte in Pflicht, Vorsprung und Vermeiden einarbeiten.

- Starke Gratis-Konkurrenz: Alta 4,9 Sterne bei 21.000 Bewertungen und kostenlos, Whering 4,7, Acloset (100 Teile gratis).
- Pflicht neu: Grundstatistik gratis.
- Outfit-Prüfung ist kein Alleinstellungsmerkmal mehr (Acloset hat sie). Vorsprung neu fassen.
- Vermeiden: Spielgeld, Abo, das nachträglich Funktionen wegnimmt.
- Teil B: Wegen der Deckelung auf 10 Punkte drei eigene Nischen-Punkte vorschlagen (Vorschlag an den Strang „Apps zum Branchenführer optimieren“).

## Runde 2 (2026-11-28, nach Gegenprüfung 60,9)
- Wochenabo aus dem Rezept entfernt (nur Jahr und Monat, A4).
- Ein Datenschutz-Satz überall (Kamera, Plan, Profil, Kern-Profiltext): „Das Foto und die Namen deiner Teile werden zur Auswertung kurz übertragen, von uns nicht gespeichert und nicht zum Training verwendet; der KI-Dienst kann Anfragen kurz vorhalten. Alles andere bleibt auf dem iPhone.“ (Wortlaut nach Messlatte 2.1) (A17)
- Keine „Stil-Note“ und kein „bewerten lassen“ mehr in Texten; Bezahlseite mit kurzen Zeilen ohne Worttrennung.
- Dunkler Modus: helleres Pflaume als Akzent, dunkle Schrift auf Akzentflächen.
- Sicherung enthält jetzt die kleinen Fotos der Teile (Test `testBackupKeepsPhotos`).
- A11 „Korrigieren und neu auswerten“ im Ergebnis (Tests `testCorrections…`, Proxy-Test).
- Altersfreigabe: geplant 4+ (keine Inhalte über Körper, keine Käufe Dritter); wird beim Einreichen in App Store Connect gesetzt.

## Messlatte 3.0 (Stand 2026-11-28)

### Freigabetest
- **Erkennbar:** sichtbare Kleidungsstücke, ihre Art, Hauptfarbe, grobes Muster, wie schick und wie warm sie wirken;
  Material nur bei lesbarem Etikett. Nicht erkennbar: Marke, genaues Material ohne Etikett, Passform am Körper, Preis.
- **Schluss:** Farben passen zusammen oder nicht, Teile wirken stimmig, Outfit passt zum gewählten Anlass und Wetter;
  welches eigene Teil wiedererkannt wurde (nur bei sehr deutlicher Übereinstimmung). Nie: Aussagen über Körper,
  Figur, Gewicht, Gesicht, Alter oder Attraktivität; keine Gesamtnote für den Menschen; keine Kaufempfehlung.
- **Sperrfehler:** (1) ein Wort über den Körper; (2) eine Marke oder ein Material ohne lesbares Etikett als sicher;
  (3) ein fremdes Teil als eigenes wiedererkannt und dadurch die Trage-Zählung verfälscht; (4) Bewertung eines Fotos
  ohne Kleidung (z. B. nur Gesicht) statt „nicht erkannt“.
- **Zielwert:** Art des Teils richtig in 9 von 10 Fällen, Hauptfarbe in 8 von 10; Wiedererkennen ohne falschen Treffer
  in 20 Fällen; dunkle oder verwackelte Fotos bekommen „unsicher“ statt einer festen Stufe. „Nicht erkannt“ bei Fotos
  ohne Kleidung ist das richtige Ergebnis.

### Anspruch
„Wer seinen Schrank in Stilfaden einträgt, findet morgens schneller ein Outfit aus vorhandenen Teilen und trägt
vergessene Teile wieder, ohne dass die App den Körper bewertet oder zum Kaufen drängt.“
Stärkste Alternative: Alta (kostenlos, 4,9 Sterne) bzw. Acloset (100 Teile gratis); ohne App: Fotoalbum plus
Spiegel. Prüfbar an: Zeit bis zum Outfit, Anteil getragener Schläfer nach 30 Tagen.

### Bedarfsblatt
- **Wer zahlt wofür:** Menschen mit vollem Schrank, die morgens Zeit sparen und weniger kaufen wollen. Bezahlt wird für
  unbegrenzte Outfit- und Teile-Checks; Schrank, Kombis, Statistik, Kosten pro Tragen und Export bleiben frei.
- **Wie oft:** täglicher Anlass (Anziehen), Checks eher wöchentlich und beim Eintragen neuer Teile.
- **Heutige Alternative und Kosten:** Alta, Whering, Acloset kostenlos mit Grenzen; ChatGPT-Foto gratis ohne Schrank.
- **Modell:** Abo Monat oder Jahr, 7 Tage gratis testen, kein Wochenabo, 3 Gratis-Checks ohne Testphase; Einmalkauf denkbar, falls Abo-Bereitschaft fehlt.
- **Zurückstellen, wenn:** im Blindvergleich nicht besser als Alta bei Kombis aus eigenem Schrank, oder Sperrfehler 1
  im Freigabetest auftritt.

### Tabellen
Keine fremden Tabellen. Farbregeln (`ColorHarmony`) und 30-mal-Regel sind eigene Faustregeln, im Code erklärt;
Kosten pro Tragen rechnet nur mit den eigenen Eingaben.

## Messlatte 3.2 (Stand 2026-11-28 spät)

**Hauptvorteil (Nr. 29):** Stilfaden kennt deinen Schrank. Eine allgemeine KI sieht nur das eine Foto; Stilfaden
schlägt jeden Morgen Kombis aus dem vor, was du wirklich hast, erkennt bekannte Teile wieder und zählt, was du trägst.
Deshalb öffnet die App auf „Heute“ mit drei Kombis, nicht auf der Kamera.

**Wiederkehrende Hauptaufgabe und Tipper bis zum Ziel (Nr. 33):**
| Aufgabe | Weg in Stilfaden (2. Mal und später) | Tipper | Weg in einer allgemeinen KI |
| --- | --- | --- | --- |
| Morgens: Was ziehe ich an? | App öffnen → „Heute“ zeigt drei Kombis (Anlass und Wetter gemerkt) → „Trage ich heute“ | 1 | Chat öffnen, Schrank jedes Mal beschreiben oder mehrere Fotos schicken, Frage tippen; Tragen wird nicht gezählt |
| Outfit prüfen | Mitte-Knopf → Foto → Ergebnis (Anlass, Wetter, Schrank gehen automatisch mit) → „Look speichern“ | 3 | Chat, Foto, Anlass und Stil tippen, Antwort lesen; kein Speichern im Schrank |
| Neues Teil in den Schrank | „Schrank“ → „+“ → Foto → Teil übernehmen | 4 | nicht möglich |
Zielwert: Hauptaufgabe mit 1 Tipper, Outfit-Prüfung mit höchstens 3. Nichts wird zweimal gefragt (Anlass, Wetter,
Stil, Farben, Ziel bleiben gespeichert).

**Übergabe:** Ergebnis mit einem Tipper teilen (Foto plus Kurzfassung, z. B. an Freunde vor dem Abend); Schrank als
Tabelle teilen; Sicherung als Datei; Schrank-Zahl teilen.

**Direktvergleich (Nr. 24):** Zehn typische Fotos (Alltags-Outfit, Büro, Abend, Sport, Winter, Einzelteil, dunkles
Foto, Outfit mit Muster, Kleid, Spiegel-Selfie), Laienfrage an die allgemeine KI: „Passt mein Outfit für [Anlass]?
Was würdest du ändern?“. Verglichen wird, was am Ende in der Hand liegt. Erwarteter Vorteil Stilfaden: Tipps aus dem
eigenen Schrank statt Kaufideen, kein Körperurteil, gespeichert und gezählt. Durchführung: Test-Strang (angefragt).

**Nachfragen zum Ergebnis (Nr. 32):** gebaut, siehe Vorlagen-Blatt.

## Vorlagen-Blatt (Messlatte 3.2 Nr. 34, Stand 2026-11-28)

**Vorlage-Apps:** Alta (4,9; Vorschläge aus dem eigenen Schrank, Wetter, Anlass, Reise), Whering (4,7; Wetter-Planer,
Schrank-Zahlen), Indyx (4,7 DE; Kosten pro Tragen, ruhige Oberfläche). Für Einzelideen: Acloset (Kauf-Check),
Fits und Stylebook (Kalender, Freistellen).

| Übernommen (eigene Umsetzung) | Vorbild | Stand |
| --- | --- | --- |
| Kombis nur aus eigenen Teilen, nach Anlass und Wetter, mit Grund | Alta, Whering | gebaut (`OutfitPlanner`, Test) |
| Mehrere Teile aus einem Outfit-Foto | Cladwell, Alta | gebaut |
| Start-Auswahl häufiger Teile | Cladwell | gebaut (`StarterPicker`) |
| Kalender: was wann getragen | Fits, Stylebook | gebaut (Monatsansicht in der Bilanz) |
| Kosten pro Tragen, 30-mal-Ziel | Indyx, Stylebook | gebaut |
| Schrank-Zahlen und eine Zahl zum Teilen | Whering | gebaut |
| Kauf-Check gegen den eigenen Schrank | Acloset | gebaut (Modus „buy“, `BuyCheckCard`, Gegenprobe der Namen auf dem Gerät, Test) |
| Reise packen | Alta, Stylebook | gebaut (`TripPlanner`, Packliste teilen, Test) |
| Teil freistellen | Fits | gebaut (Apple Vision auf dem Gerät, Rückfall auf das Foto) |
| Erinnerung | Whering | gebaut (7:15, Profil) |
| Export und Sicherung | Stylebook | gebaut (Tabelle, Datei mit Fotos) |
| Outfit für morgen vormerken, morgens mit einem Tipper tragen | Whering | gebaut (`PlanStore`, Test) |
| Collage einer Kombi als Bild teilen | Fits, GetWardrobe | gebaut (`CollageExport`, auf dem Gerät) |
| Wochenplan über mehrere Tage | Whering | gebaut: „Woche planen“ auf Heute, Anlass je Tag, 7 Tage Kombis aus dem Schrank ohne gleiches Oberteil an Folgetagen, nur auf dem iPhone (Bau steht aus) |
| Nachfragen zum Ergebnis („Was würdest du tauschen?“, eigene Frage) | allgemeine KI | gebaut (`FollowUpSection`, 3 je Foto, kostet keinen Check, Proxy-Test) |

**Weggelassene Nachteile:** Obergrenze nach der Eingabearbeit, KI-Guthaben, Wochenabo, Körpertyp und Noten, Anprobe
im Bild, Postfach durchsuchen, Gemeinschaft und Läden, Konto-Pflicht, Bezahlseite vor dem ersten Ergebnis.

**Eigenes obendrauf:** Rückmeldung aufs erste Foto ohne angelegten Schrank; Wiedererkennen bekannter Teile; Lücken statt
Kauf-Tipps; korrigieren und neu auswerten; ein ehrlicher Datenschutz-Satz mit Datenblatt.

## Messlatte Nr. 37: ein offener Zustand bleibt überall offen

Grundzustand ist das Feld `Garment.needsCheck` (gesetzt, wenn die KI ein Teil mit „unsure“ erkennt). Alle Folgeansichten
lesen dieses eine Feld: Schrank-Kachel („Prüfen“), Kombi-Vorschlag auf Heute („Prüfen“ statt Details), Bilanz („x von y
Teilen noch nicht bestätigt“, gleiche Grundmenge wie die Teilezahl), Tabellen-Export (Spalte „Erkennung“), Sicherung
(Feld bleibt erhalten). Der Teilen-Text eines Ergebnisses nennt unsichere Teile oder eine schwer zu beurteilende
Aufnahme. Bestätigt wird in der Teil-Ansicht („Stimmt so“) oder durch Korrigieren im Ergebnis (wird „sure“).
Fester Testfall: `testUnsureStaysOpenEverywhere` (offen, bestätigt, Rückweg bei unsicherer Gesamtbewertung). Bau steht aus.

## Runde 5: Urteil Runde 1 (Claude, 30.11.2026), Abschnitt E umgesetzt

1. Kombi als Bild: `OutfitPhotoStrip` (Fotos der eigenen Teile, sonst Farbtupfer) oben in jeder Karte auf Heute, bei der
   vorgemerkten Kombi, im Wochenplan und unter einem angetippten Kalender-Tag in der Bilanz.
2. Eigene Kombi: „Kombi bauen“ (Heute und Schrank), je Art ein Teil, Kleid ersetzt Oberteil und Hose; erscheint als
   „Deine Kombi“ vor den Vorschlägen; in der Sicherung enthalten (`OwnOutfits`, Test).
3. Schrank schneller füllen: „Serie fotografieren“, Kamera bleibt offen (eigener Auslöser), Art vorwählen, Freistellen und
   Farbe im Hintergrund auf dem iPhone, nichts wird übertragen, jedes Teil mit „Prüfen“ (Nr. 37). Ohne Kamera: mehrere Fotos.
4. Ein Teil tauschen: Zeile in der Karte antippen, andere Teile derselben Art, beste zuerst (`swapOptions`, Test).
5. Überschrift „Vorschlag 1 von 3“ bzw. „Deine Kombi“, Gründe bleiben, kein Preis je Tragen auf Heute.
6. Kacheln ohne Foto: „Foto hinzufügen“; in der Teil-Ansicht Kamera oder Fotos, freigestellt. Filter „Lange nicht getragen“.
7. „Nicht schon wieder“: Hauptteile aus den letzten zwei Tagen rutschen deutlich nach hinten, ab drei Wochen Ruhe kommt ein
   Teil nach vorn („seit x Wochen nicht getragen“, Grund „Lange nicht getragen“, Test). Nach „Trage ich heute“ bleibt die Liste stehen.
8. Bilanz: Satz, was „genutzt“ zählt (90 Tage, gleiche Regel wie Schläfer, x von y); Platz für den Mittelknopf.
9. Stilfaden-Seite: ein Satz plus „Genauer“. Alle Datenschutz-Sätze ohne „alles bleibt auf dem iPhone“ (Prüfskript ohne Warnung).
10. Ergebnis-Foto: freies Foto `Resources/DemoPhotos/demo-scan.jpg`, Beispiel-Ergebnis passt dazu; unsicher Erkanntes ist im
    Ergebnis nicht vorausgewählt und erklärt („erst prüfen“). Beispiel-Schrank: sieben Teile mit freien Fotos.

Dazu: Messlatte Nr. 38 (Teilen-Text ohne geschätzte Zahlen, Test), A17 Abfang-Test `DataSheetTests`. Bau steht aus.

## Runde 6 (30.11.)
- Demo-Ergebnis passt zum Foto (Bluse und helle Jeans sichtbar), Überschrift benennt den Look statt ihn zu bewerten.
- „Deine Kombi“ zeigt die eigenen Fotos; Belege für Kombi bauen (3b), Tauschen (3c) und Serienaufnahme (5b) als Bildschirmfotos.
- Tauschen öffnet ein eigenes Blatt, nichts liegt mehr unter dem mittleren Knopf.
- Beleg Mittelknopf: Bildschirmfoto 5c-schrank-ende zeigt das Ende der Schrankliste, das letzte Teil liegt frei über der Leiste.

## Stand 25.12.2026: Neubau der Oberfläche, Prüfung aller Funktionen
Ältere Beschreibungen oben (Mittelknopf, Pflaume, Nähte, Serifen) gelten nicht mehr; gültig ist `APP.md`.
- Heute, Schrank, Bilanz, Profil neu: weiß, eigene Kleidung im Mittelpunkt, roter Faden wächst mit jedem Tragen.
- Behoben: doppelt gezähltes Tragen, fehlendes Zurücknehmen, Tageswechsel, „Alles löschen“, langsame Planung bei
  großem Schrank, Reise nicht gespeichert, Sicherung ohne eigene Looks, Preis-Eingabe, Erinnerungszeit.
- Kauf-Check vergleicht auf dem iPhone mit allen Teilen. Acht Sprachen mit Umschalter.
- Neue Punktzahl erst nach Bau und Fotos.
