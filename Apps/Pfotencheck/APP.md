# Pfotencheck (Arbeitsname)

**Zweck:** Haustier fotografieren (Haut, Auge, Ohr, Maul, Fell, Figur, Pfote) und eine verständliche Einschätzung
bekommen: Was ist zu sehen, und **muss das zum Tierarzt, und wie schnell?** Dazu eine Gesundheits-Akte je Tier.
Orientierung, keine Diagnose.

**Zielgruppe:** Hunde-, Katzen- und Kleintierhalter in Deutschland und Österreich, die unsicher sind,
ob etwas harmlos ist oder in die Praxis gehört.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.pfotencheck` |
| Proxy-ID | `pethealth` (`proxy/src/recipes/pethealth.ts`) |
| Abos | `pfotencheck.premium.yearly` (Vorschlag 35,99 €, 7 Tage gratis), `pfotencheck.premium.monthly` (4,49 €), siehe `docs/PREISE.md` |
| Gratis | 3 Foto-Checks. Immer frei: Kontrollfotos, Fotos bei angekreuztem Warnzeichen, Notfall-Bereich, Gift-Liste zum Eintippen, Prüfung der Notiz auf Notfälle, Akte, Impfungen und Termine, Monatsblick, Praxis-Bericht |
| Sprachen | DE EN FR ES IT PT NL PL, Umschalter im Profil (`Sources/L10n.swift`); Texte nur über `tools/texte.py`, Beispielantworten über `tools/beispiele.py` ändern |
| Motiv | Das eigene Tier, freigestellt vom Hintergrund. Ein Ring sitzt an der Stelle, seine Farbe ist die Dringlichkeit; das Wort steht immer dabei. Antippen wählt die Stelle. Regeln: `LEITBILD.md` |
| Aufbau | Vier Bereiche in der Systemleiste (Start, Akte, Notfall rot, Profil). Start: das Tier groß und genau ein nächster Schritt. Ergebnis: Nahaufnahme über die volle Breite mit Ringbogen, Dringlichkeit, „Sofort zum Tierarzt, wenn …“ und der Rat unter „Das tust du jetzt“ offen und ohne Rollen, dann die Handgriffe und „Warum zum Tierarzt“ zum Aufklappen. Akte: Körperkarte mit den offenen Stellen, darunter erstes Foto und Kontrollfoto der wichtigsten nebeneinander, anderes Offene als Zeile, dann zwei Zeilen („Erledigte Stellen“, „Vorsorge und Figur“). „Wo ist es?“: das Tier füllt die Seite, „Als Liste“ ist der Ausweg. Fragebogen: Tierart am Gesicht, dann das Alter (`PetQuestions`); die letzte Vorsorge steht in der Akte. Keine Karten |
| Farben | Weiß, kühles Hellgrau `#F1F5F9` hinter dem Tier, Tinte `#10233A`, Blau `#1467C8` (dunkel `#7DB8FF`) für Aktionen; Rot, Orange, Gelb, Grün nur für die Dringlichkeit, Grau = erledigt |
| Datenschutz | `docs/pfotencheck/privacy.html`, `docs/pfotencheck/support.html` |

## Eigener Nutzen (anders als die anderen Apps)
- **Kurz-Abfrage vor dem Foto:** Tier, Bereich, vier Ja/Nein-Fragen mit den übrigen Warnzeichen je Tierart auf einer Seite („Nichts davon“ ist ein Tipp), Allgemeinzustand, seit wann.
  Wer ein Warnzeichen ankreuzt (Atemnot, Krampf, Blutung, Gift, Hitzschlag ...), kommt **sofort** zur Notfall-Seite,
  ohne auf die KI zu warten.
- **Eigene Worte** („Was ist dir aufgefallen?“, höchstens 300 Zeichen) prüft das iPhone vor dem Foto selbst, ohne Netz, in acht Sprachen, auch
  Umgangssprache, Marken und Tippfehler (`Sources/NoteCheck.swift`). Klares führt zur Notfall-Seite, Unklares zu einer Nachfrage. Das gilt auch, wenn
  das Foto kein Tier zeigt. Der Notfallknopf steht auf jeder Seite der Abfrage.
- **Tierarzt-Ampel** mit vier Stufen: sofort, heute, bald, beobachten. Die App-Regeln können die KI-Einschätzung
  nur **dringender** machen (z. B. Tier wirkt krank, Problem seit über einer Woche, Kaninchen oder Senior, unscharfes Foto,
  unsichere Einschätzung).
- Ergebnis: was zu sehen ist, mögliche Ursachen (als Möglichkeiten gekennzeichnet), „Sofort zum Tierarzt, wenn …“,
  sichere Schritte bis zum Termin (nie Medikamente), Fragen für die Praxis zum Teilen, Figur-Wert 1 bis 9.
- **Kontrollfoto** nach einigen Tagen mit Erinnerung und Vergleich vorher/nachher.
- **Gesundheits-Akte** je Tier (mehrere Tiere), Notizen „Was hat die Praxis gesagt?“, Figur-Verlauf,
  **Bericht für die Praxis** zum Teilen.
- **„Darf mein Tier das?“:** Eintippen prüft gegen die feste Gift-Liste (ohne Netz, 23 Gifte und Giftgruppen, acht Sprachen), ein Foto liest zusätzlich die
  Zutaten. Die Liste kann das Urteil nur verschärfen. Nicht gefunden heißt nie „ungiftig“; Medikament, Haushaltsmittel und Pflanze werden nie grün.
- **Monatsblick:** Appetit, Trinken, Energie, Gewicht im Vergleich mit den eigenen früheren Antworten; Gewicht auch gegen
  den höchsten Wert der letzten 12 Monate. Jede Abweichung wird benannt.
- **Impfungen, Wurmkur, Termine** (schlicht): Datum, nächste Fälligkeit laut Praxis, Erinnerung am Tag davor. Keine eigenen Abstände.
- **Verstorben:** Akte und Fotos bleiben, Erinnerungen und Vorschläge hören auf, jederzeit rückgängig (Profil, Tier bearbeiten).
- **Notfall-Bereich** immer frei: eigene Praxis anrufen (Nummer nur auf dem iPhone), Notdienst in der Nähe über Karten,
  Warnzeichen je Tierart, Tipps für den Weg.
- Vorsorge-Erinnerung (jährlich, Senioren halbjährlich) und wöchentlicher Rundum-Check.

## Besonderheiten
- Kein Mindestalter. Eigener Hinweis „ersetzt keinen Tierarzt“ (der Hinweis des Kerns spricht von Ärzten für Menschen
  und ist deshalb ausgeschaltet).
- KI-Anleitung verbietet Medikamente, Dosierungen, Hausmittel und Eingriffe; im Zweifel immer die dringendere Stufe.
- App-Store-Hinweis für Niels: In der Beschreibung „Einschätzung, keine Diagnose“ schreiben. Kategorie Lifestyle
  oder Gesundheit (nicht Medizin).

## Neue Gestaltung zum Testen
„Start“ gibt es zusätzlich mit dem Tierfoto über die ganze Breite, einem Ring an der Stelle und deren Foto groß in einer Lupe (`Sources/Views/BoldStart.swift`).
Ist nichts offen, vergrößert die Lupe das Tierfoto; der Ring ist dann grau und trägt „Als Nächstes“, eine Linie gibt es nur beim Befund. Wären weniger als etwa 85 % des Kopfes zu sehen (niedriges Bild auf dem iPhone SE), steht das freigestellte Tier neben der Lupe; gibt es keinen Ausschnitt, gilt der bisherige Aufbau (in den Beispielen mit dem freigestellten Hund, `DemoPet.usual`). Steht dabei ein Termin aus, bleiben Lupe, Stelle, Alter des Fotos und Befund stehen, und der Kopf beginnt unter der Tierwahl (`tightPage`). Im Notfall, ohne Tierfoto, ohne Foto der Stelle oder ohne sicheren Punkt gilt der bisherige Aufbau.
Ebenso neu (`Sources/Views/BoldAnswers.swift`): „Kein Tier erkannt“ mit dem eigenen Foto im grauen Ring, drei Hilfen fürs Foto und den Notfallknöpfen; ergeben die Angaben „heute“ oder „sofort“, ist das die Überschrift. Und „Darf mein Tier das?“, wenn schon gefressen und nicht auf der Gift-Liste: zuerst der Anruf, darunter, was man am Telefon sagt.
Und das Ergebnis (`Sources/Views/BoldResult.swift`, `CheckResultView.boldContent`, seit 2.1.2027): Das Foto reicht bis unter die Uhr (weiß, solange sie darauf liegt, `ClockTone.swift`), darüber liegt ein Blatt mit runden Ecken. Darauf eine gerade Leiste mit vier Stufen (die gültige dicker, farbig, fett beschriftet), die Aussage, der Befund und der hellrote Kasten „Sofort hin, wenn eins zutrifft“, jedes Zeichen in eigener Zeile; bei „Beobachten“ und „Notiz offen“ stehen dort auch die festen Zeichen zum Anrufen. Bei „Sofort“ entfällt der Kasten, an seiner Stelle steht der rote Anruf (die Zeichen bleiben in der Akte). Im festen Fuß: Hauptknopf, „In der Akte ansehen“ und „Bis zum Termin“ gleich hoch, darunter immer „keine Diagnose“. Das Foto gibt nach, damit alle Zeichen in den ersten Blick passen. Tier, Alter und Stelle stehen bei „Das ist zu sehen“. „Notiz offen“ und „Unklar“ haben eine ungeteilte graue Leiste mit ihrem Wort; passen nicht alle vier Wörter, steht nur die gültige Stufe da.
Umschalten: Profil, letzte Zeile, nur in Testversionen (`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

## Fotos vor dem Store
Bello ist seit 26.12.2026 ein schlanker brauner Hund, Mia eine getigerte Katze, beide mit KI erzeugt (`Resources/Samples/LIZENZEN.md`); die Beispielstelle zeigt die gerötete Pfote desselben Hundes, immer als Beispiel beschriftet.
Handyfotos (Sofa, Garten, Fenster) stehen überall, wo nichts am Tier markiert wird; der freigestellte Hund nur auf Start und an der Körperkarte.
Punkte nach einem Bildwechsel in `Sources/DemoPet.swift` neu setzen.

## Offene Punkte (Niels)
- App-Symbol zeigt noch die alte gezeichnete Linie (`icon_motif.py`); neues Motiv passend zum Ring nötig.
- Name prüfen (Markenrecht, App Store). „Pfotencheck“ ist ein Arbeitsname.
- Datenschutz- und Hilfeseite: Name, Anschrift, E-Mail eintragen (gelb markiert).
- App-ID, App in App Store Connect und die zwei Abos anlegen (wie in `docs/EINRICHTUNG.md`).
- Vor dem Start: Einschätzungen mit echten Fotos testen; ideal wäre ein kurzer Blick einer Tierärztin auf die
  Warnzeichen-Liste (`Sources/Triage.swift`, Texte `flag.*`) und die Gift-Liste (`Sources/FoodSafety.swift`).

## Quellen der festen Regeln (Stand 24.12.2026)
- Warnzeichen: AVMA „13 animal emergencies“; Kaninchen: PDSA, Rabbit Welfare Association; Vögel: MSD Veterinary Manual.
- Gifte: ASPCA „People foods to avoid feeding your pets“, AVMA „Household hazards“, FDA (Lilien).
- Körperzustand 1 bis 9 nur bei Hund und Katze (WSAVA-Skala, MSD Veterinary Manual).
- Hitzschlag erst kühlen, dann fahren: Hall u. a. 2023, PMC10385239.

### Vier Fragen bei jedem Check, Gefahrenwörter heben an (seit Lauf 4, 28.12.2026)
Jeder Check, mit oder ohne Notiz, geht über eine Seite mit vier Ja/Nein-Fragen (`Triage.firstQuestions`): schweres oder lautes Atmen in Ruhe oder blasses, blaues, graues Zahnfleisch;
plötzlich viel schlechter, kommt nicht hoch, krampft; Unfall, schwerer Sturz, Gegenstand verschluckt, überhitzt; Bauch plötzlich dick oder hart, würgt oder presst vergeblich, kein Urin.
Darunter die übrigen Zeichen (`Triage.otherSigns`), je Tierart nur, was passt (`RedFlag.species`, Texte `flag.<Zeichen>.<cat|rabbit|bird|other>`). Seit Lauf 5: Gift auch eingeatmet oder im Fell
(Flohmittel für Hunde bei der Katze, Teflon-Dämpfe beim Vogel), wenig oder kleiner Kot bei Kaninchen und Kleintier, eine Zeile für stockende Geburt, Ausfluss und Vorfall, „sieht nichts mehr“ in der Zeile Auge,
Sabbern in der dritten Frage. Seit Lauf 6: Pilze in der Gift-Zeile, Maden in der Zeile Blutung, eine Fress-Zeile für „Andere“ (Reptilien). Die Zeilen haben beim Hund 116 statt 129 Wörter; `testPageIsShorterThanBefore` hält das in allen Sprachen fest.
Ein „Ja“ führt zur Notfall-Seite. Nach „Nichts davon“, ohne Gefahrenwort in der Notiz und ohne „yes“ der KI bleibt „Weiter beobachten“ mit Begründung zum Foto und den Zeichen zum Anrufen
(`result.callIf`). Versteht die App die Notiz nicht (`CalmNote`), ist das Ergebnis seit Lauf 5 `noted`: neutral grau, „Beobachten, bei Sorge anrufen“, mit dem festen Satz „Deine Notiz hat die App nicht
bewertet. Ist das neu, wird es schlimmer oder macht es dir Sorgen, ruf heute in der Praxis an.“ Hauptknopf ist dort „Fertig“ (schließt den Check, er liegt schon in der Akte), „Praxis anrufen“ steht darunter; die Begründung zum Foto bleibt stehen. Steht ein Gefahrenwort da und die Nachfrage ergibt „Nein“, heißt es `unsure`,
mit demselben Satz. Er steht auch bei „heute“ und „in den nächsten Tagen“. Grün bleibt es nur ohne Notiz oder mit einer verstandenen alltäglichen Notiz.
Trinkt das Tier laut Notiz plötzlich viel, gilt mindestens „in den nächsten Tagen“; danach fragt keine Zeile der Seite.

| Liste (vorher geschrieben) | Erste Messung | Danach |
|---|---|---|
| 104 harmlose (`lauf4Harmlos`), vor dem Umbau | **0 ohne ruhiges Ergebnis** (Ziel höchstens 5 von 100) | unverändert |
| 320 harmlose aus Lauf 3 (`lauf3Blind`, `3`, `4`, `5`) | 1 ohne ruhiges Ergebnis | unverändert |
| 96 Notfälle (`lauf4Gefahr`), vor dem Umbau, davon 40 zu den fünf neuen Zeichen | alter Code: 38 ohne Gefahrenwort und ohne passende Frage; neuer Code: **0 still** | unverändert |
| 40 Sätze zu den fünf neuen Zeichen, blind (`lauf4Gefahr2`), nur nach dem Wort | 4 ohne Wort | 0 |
| 40 weitere, blind (`lauf4Gefahr3`), nur nach dem Wort | **22 ohne Wort**; deshalb stehen vier der fünf Zeichen jetzt auf der Seite selbst | 0 (die Liste hat dabei geholfen, die Zahl ist geschönt) |
| 104 ältere Notfälle (`lauf2Gefahr`, `gegenprobe3`), Antworten vom Bauer zugeordnet | 0 still | unverändert |

Die Antworten auf die vier Fragen hat der Bauer selbst zugeordnet; das ist kein unabhängiger Beleg. Seit Lauf 5 zählen sie in `testNoDangerousNoteStaysQuiet` nicht mehr: Auch bei ungelesenem
„Nichts davon“ und verneinter Nachfrage heißt jede Notfall-Notiz der Listen mindestens „heute“ oder trägt den Satz mit dem Knopf.

**Nutzen (Lauf 6):** Die feste Wortliste kennt jetzt Anlässe ohne Beschwerde (`theme`: Routine, Züchter, Bürste, Zecke entfernt, Kinnakne, Mauser, Häutung). Von `lauf4Harmlos` sind 82 von 104 grün (vorher 9;
**geschönt**, die Liste half beim Erweitern), von `lauf3Blind5` 16 von 80 (vorher 15), von 40 vorab geschriebenen Sätzen (`lauf6Harmlos`) 24 (vorher 9). Der Rest ist neutral mit dem Satz.
`testOccasionNeverCalmsAnEmergency` stellt die Anlässe vor jede Notfall-Notiz der Listen: keine wird grün. Steht nur ein Anlass da, braucht jeder Teilsatz ein eigenes Thema; Liegen und Sitzen ist nur mit „gern“ ruhig,
dünn, hängend und größer nur bei Fell oder einer Stelle. Manche Wortpaare sind nie ruhig (`pairs`: nasses Maul, unter dem Bett, im Kreis, dickes Ohr).

**Fallen (Nachprüfung zu Lauf 6):** „il est tombé“ sieht ohne Akzent aus wie „son poil tombe“. „tombe“, „cae“, „cade“, „cai“, „valt“, „wypada“, „fällt“ und „falls“ sind nur ruhig, wenn Fell, Kralle, Zahn, Feder,
Kruste oder Zecke selbst ausfällt und sonst nichts Unbekanntes im Satzstück steht (`isShedding`). „seit der Zecke fällt er um“, „fällt hin“ und „se cae“ bleiben neutral (`testFallingAfterATickOrWhileGroomingIsNeverCalm`). Salz, Shampoo und Farbe lecken oder trinken fragt in allen 8 Sprachen nach Gift (`testSaltShampooAndPaintAsk`).

**Pilz:** Hautpilz nur mit Körperstelle im selben Teilsatz und ohne Maul, Fressen, Lecken, Garten oder Finden in der ganzen Notiz (`NoteCheck.isSkinFungus`). „Ist das ein Pilz?“ fragt nach Gift.

### Freie Notiz: nur Verstandenes bleibt ruhig (Lauf 2 und 3, in Lauf 4 abgelöst)
Eine Liste des Gefährlichen reicht nicht (ABLAUF Nr. 23). `CalmNote` kennt alltägliche Wörter je Sprache; ist ein Wort unbekannt oder fehlt ein alltägliches Thema
(„kann nur noch liegen“), fragt die App seit Lauf 3: plötzlich viel schlechter? etwas passiert, verschluckt oder zu heiß? Bauch dicker, presst oder würgt vergeblich, kann nicht pinkeln?
(`NoteCheck.fixedQuestions`), dazu was die Notiz selbst nahelegt. Bis zur Antwort gilt „heute“. Nach lauter „Nein“ heißt das Ergebnis `unsure`: „Nicht sicher einzuordnen, im Zweifel heute
anrufen“, in neutralem Grau. Die Antwort der KI zur Notiz (`note_emergency`) hebt nur an; „no“ ändert nichts. Neue Wörter nur aufnehmen, wenn sie in keinem Satz ein Notfall sein können.
Gelb zählt nur bei Zähnen als alltäglich, Weiß und Grau nicht an Auge oder Zahnfleisch.

| Liste (vorher geschrieben) | Erste Messung |
|---|---|
| 76 neue Notfälle, alter Code | 16 erkannt, 1 nur „heute“, 59 still |
| dieselben 76, neuer Code | 0 still; 18 über die Zeichenliste, 58 über die drei Fragen |
| 25 Sätze mit Verneinung (Prüfer), alter Code | 11 Alarm oder Frage, 9 nur „heute“, 5 still; jetzt 25 Alarm |
| 12 Lücken (Prüfer), alter Code | 0; jetzt 12 |
| 28 Notfälle, Gegenprobe nach dem Bau | 1 still („one eye is bigger than the other“), danach behoben |
| 30 harmlose, Gegenprobe | 20 ruhig, 10 mit Fragen; danach 29 ruhig |
| 24 harmlose, zweite Gegenprobe, nichts nachgebessert | 19 ruhig, 5 mit Fragen, kein Alarm |

Lauf 3 (Listen in `Tests/Fallliste.swift`):

| Liste | Erste Messung | Nach dem Ausbau |
|---|---|---|
| 80 Notfälle (`lauf3Gefahr`), vor dem Umbau geschrieben | alter Code: 1 still, 23 ohne passende Frage | 0 still; 26 Alarm, 24 Zusatzfrage, 30 über eine der drei Fragen |
| 80 harmlose (`lauf3Harmlos`), vor dem Umbau geschrieben | alter Code: 79 mit Fragen; nach dem ersten Ausbau 5 | 0 mit Fragen, alle acht Sprachen. **Diese Liste hat beim Ausbau geholfen, die Zahl ist geschönt** |
| 80 harmlose, blind (`lauf3Blind`) | 44 mit Fragen: de 7, en 3, fr 6, es 5, it 6, pt 4, nl 6, pl 7 von je 10 | 2 |
| 80 harmlose, blind (`lauf3Blind3`) | 53 mit Fragen: de 6, en 7, fr 6, es 7, it 6, pt 6, nl 7, pl 8 | 1 |
| 80 harmlose, blind (`lauf3Blind4`) | 52 mit Fragen: de 6, en 6, fr 7, es 6, it 7, pt 6, nl 7, pl 7; darunter 2 falsche Alarme (it, nl), behoben | 3 |
| 80 harmlose, blind (`lauf3Blind5`), danach kein Wort mehr ergänzt | **65 mit Fragen: de 9, en 7, fr 7, es 8, it 8, pt 9, nl 7, pl 10**, kein Alarm | unverändert |
| 64 Notfälle aus Alltagswörtern (`lauf3Alltagswort`) | 4 still (weißes Auge) | 0 still |
| 43 Notfälle nur aus erlaubten Wörtern (`lauf3Gegenprobe`), gezielt gesucht | 12 still | 0 still |
| 64 Notfälle, blind (`lauf3Gefahr2`) | 0 still | unverändert |

**Ehrlich:** Bei neuen, frei formulierten harmlosen Notizen fragt die App weiter meistens nach, nicht nur bei jeder vierten. Solange jedes Wort bekannt sein muss, sinkt das nur mit mehr Wörtern.

### Quellen je Eintrag, Stand 28.12.2026
**Alle nur aus Suchauszügen**, nicht selbst gelesen: Die Seiten sind aus der Arbeitsumgebung gesperrt. Vor dem Start selbst öffnen und tierärztlich
durchsehen lassen (B3).

| Eintrag | Tierarten | Quelle | Stand |
|---|---|---|---|
| Xylit, Trauben, Schokolade, Zwiebel, Macadamia, Alkohol, Koffein, Avocado | wie `FoodSafety.toxins` | ASPCA „People foods to avoid feeding your pets“ | nur Suchauszug |
| Schmerzmittel und andere Medikamente, Köder, Frostschutz, Nikotin, Cannabis, ätherische Öle, Reiniger und Batterien, Verschimmeltes | alle | AVMA „Household hazards“ | nur Suchauszug |
| Lilien | Katze | FDA, ASPCA | nur Suchauszug |
| Permethrin | Katze | PDSA „Permethrin toxicity in cats“, International Cat Care | nur Suchauszug |
| Pflanzen (Maiglöckchen, Oleander, Eibe, Fingerhut, Palmfarn u. a.) | alle | Merck Veterinary Manual „Plants poisonous to animals“, MSD Veterinary Manual, ASPCA-Pflanzenliste | nur Suchauszug |
| Kaugummi | wie Xylit | über Xylit (ASPCA) | nur Suchauszug |
| Wilde Pilze, Dünger | alle | **Quelle offen** | tierärztliche Durchsicht |
| Atemnot, Zusammenbruch, Blutung, Augenverletzung, Hitze, kein Urin, Bruch, Erbrechen | alle | AVMA „13 animal emergencies“ | nur Suchauszug |
| Dicker, harter Bauch | Hund; Kaninchen | AVMA; PetMD „Bloat in rabbits“ | nur Suchauszug; für Katze und Kleintier **Quelle offen** |
| Blut in Urin, Kot, Erbrochenem; Unfall, Verschlucktes, Schwellung im Gesicht, blasses Zahnfleisch | alle | **Quelle offen**, vorsichtige Festlegung | tierärztliche Durchsicht |
| Gewicht: 10 Prozent ungewollter Verlust | alle | AAHA, Leitlinien zur Ernährungsbeurteilung | nur Suchauszug; die Grenzen 7 Prozent (einmal: „noch einmal wiegen“, zweimal in Folge: benannt), 12 Prozent Zunahme und die höheren Grenzen unter 200 g (Anruf erst nach zwei Wägungen 15 Prozent unter dem Schnitt oder einem Sprung um 30 Prozent) sind eigene Festlegungen gegen das Schwanken der Waage |
| Jungtier ohne Zunahme (Hund, Katze, Kaninchen, erste fünf Monate) | s. links | **Quelle offen**, vorsichtige Festlegung | tierärztliche Durchsicht |
| Frage 1: Atmung in Ruhe, Zahnfleisch blass, blau, grau | alle | Merck Veterinary Manual „Clinical signs of respiratory disease in animals“, „Initial triage … of small animal emergency patients“; Cornell „Recognizing and responding to canine respiratory distress“ | nur Suchauszug, zu Hund und Katze |
| Frage 2: plötzlich viel schlechter, kommt nicht hoch, krampft | alle | AVMA „First aid tips for pet owners“ (Krampf, Bewusstlosigkeit); „viel schlechter“ ist eigene Festlegung | nur Suchauszug |
| Frage 3: Unfall, Sturz, Verschlucktes, Hitze | alle | AVMA „First aid tips for pet owners“ (Hitze, Verschlucktes); Unfall und Sturz: AVMA „13 animal emergencies“ | nur Suchauszug |
| Frage 4: Bauch, vergebliches Würgen; kein Urin | alle | VCA „Bloat: gastric dilatation and volvulus in dogs“, Cornell „GDV or bloat“; PDSA „Why is my dog drinking lots of water …“ (Pressen ohne Urin: sofort) | nur Suchauszug, zu Hund; andere Tierarten Durchsicht |
| Grüner Ausfluss, Pressen ohne Junges | alle | Cornell „Dystocia in dogs“, Merck „Dystocia in small animals“ | nur Suchauszug; bei nicht trächtigen Tieren eigene Vorsicht |
| Eitriger Ausfluss | alle | Cornell „Pyometra“, University of Illinois „Pyometra“ | nur Suchauszug |
| Plötzlich blind | alle | Animal Trust „Blindness“, Merck „Acute vision loss in small animals“ | nur Suchauszug |
| Kleine harte Köttel, wenig Kot | Kaninchen, Kleintier | Pet Circle „Gut stasis in rabbits and guinea pigs“ | nur Suchauszug, keine Fachquelle |
| Teflon-Dämpfe | Vogel | VIN/WSAVA | nur Suchauszug des Prüfers |
| Etwas hängt aus der Kloake, kein Ei | Vogel | Merck „Reproductive disorders of pet birds“ | nur Suchauszug des Prüfers |
| Nasser Po, Durchfall, Maden | Kaninchen | PDSA „Flystrike“ | nur Suchauszug des Prüfers |
| Rauch; Vorfall bei Säugetieren; Frisst viel länger nichts (Andere) | s. Zeilen | **Quelle offen**, vorsichtige Festlegung | tierärztliche Durchsicht |
| Blaue Flecken ohne Grund | alle | VCA „Thrombocytopenia in dogs“, Merck „Bleeding disorders of dogs“ | nur Suchauszug |
| Pupillen plötzlich verschieden groß | alle | VCA „Anisocoria in dogs“, „Anisocoria in cats“ | nur Suchauszug |
| Plötzlich starkes Sabbern | alle | PDSA „Drooling in cats“, „Drooling in dogs“, Merck „Disorders of the mouth in cats“ | nur Suchauszug; die Quelle sagt anrufen, die Notfall-Seite ist vorsichtiger |
| Trinkt viel mehr | alle | PDSA „Is my cat drinking and weeing too much?“ (Termin ausmachen), VCA „Testing for increased thirst and urination“ | nur Suchauszug; deshalb „in den nächsten Tagen“ |
| Eiter aus der Scheide, plötzlich blind (seit Lauf 3) | alle | **Quelle offen**, vorsichtige Festlegung | tierärztliche Durchsicht |
| Gelbe Haut, Augen, Zahnfleisch (seit Lauf 3) | alle | PDSA „Are my dog’s gums pale?“, „Leptospirosis in dogs“; Merck „Anemia in dogs“ | nur Suchauszug |
| Schwarzer Kot wie Teer (seit Lauf 3) | alle | **Quelle offen**, vorsichtige Festlegung | tierärztliche Durchsicht |
| Maden im Fell | alle | **Quelle offen**, vorsichtige Festlegung | tierärztliche Durchsicht |

### Nummern (`Sources/PoisonHelp.swift`), Stand 28.12.2026, alle nur aus Suchauszügen
Die eigene Praxis und der Notdienst stehen immer zuerst. Gewählt wird nach der Region des iPhones.

| Land | Stelle und Nummer | Zeiten und Kosten | Beleg |
|---|---|---|---|
| FR | CNITV 04 78 87 10 40 | täglich 8:30 bis 24 Uhr; laut Dritten kostenlos, von der Stelle selbst nicht belegt | vetagro-sup.fr, helloasso.com |
| GB | Animal PoisonLine 01202 509000 | rund um die Uhr; etwa 30 Pfund je Fall | pdsa.org.uk |
| US | ASPCA (888) 426-4435 | rund um die Uhr; Gebühr möglich | aspca.org |
| AT | keine Nummer | Suche nach dem tierärztlichen Notdienst | die Vergiftungsinformationszentrale (01 406 43 43) berät Menschen; Beratung bei Tieren nicht belegt, deshalb seit Lauf 2 weggelassen |
| DE, CH, BE, ES, IT, PT, NL, PL | keine Nummer | Suche nach dem tierärztlichen Notdienst | keine Nummer für Tierhalter belegt |

## Wünsche an den Kern
- Erledigt: einmalige Erinnerung (`Reminders.scheduleOnce`) wird für das Kontrollfoto genutzt.
- `ScanFlowConfig` mit einem Schritt vor der Kamera (Kurz-Abfrage); die App löst das über ein eigenes Blatt vor dem Ablauf.

## Datenblatt (Messlatte 3.0, Stand 2026-12-28)

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden Foto und diese Angaben übertragen:

| Wann | Feld | An wen | Wozu |
| --- | --- | --- | --- |
| Je Auswertung | 1 bis 3 Fotos des Tiers | Proxy → KI-Dienst (OpenAI) | Orientierung |
| Je Auswertung | Körperbereich (`area`; Seite, Gegend und angetippter Punkt bleiben auf dem iPhone), seit wann (`since`), Allgemeinzustand (`general`) | Proxy → KI-Dienst | Dringlichkeit |
| Je Auswertung, wenn angekreuzt, in der Notiz erkannt oder auf Nachfrage bejaht | Warnzeichen als englische Stichworte (`signs`) | Proxy → KI-Dienst | Notfall; das Gerät stuft unabhängig davon selbst auf „sofort“ |
| Je Auswertung, wenn ein Tier angelegt ist | Tierart (`species`), Altersgruppe (`age_group`), Gewicht (`weight_kg`), Vorerkrankungen (`conditions`, freier Text, höchstens 200 Zeichen) | Proxy → KI-Dienst | Einordnung. **Nicht** gesendet: Name des Tiers (seit Runde 1) |
| Nur beim Kontrollfoto | Früherer Befund: vor wie vielen Tagen, Überschrift, Stufe (`previous`) | Proxy → KI-Dienst | Vergleich. **Kann das Urteil färben** (Anker): offen, ob nur „vorher-Foto vorhanden“ gesendet werden soll; Prüfung im Freigabetest mit und ohne `previous` |
| Je Auswertung, wenn eingetragen | Freie Notiz (`description`, höchstens 300 Zeichen) | Proxy → KI-Dienst | Zusatzinfo; das iPhone prüft sie vorher selbst. Die KI antwortet getrennt, ob darin ein Notfall steht (`note_emergency`), das iPhone hebt die Stufe bei „yes“ an und senkt sie nie |
| Nur bei „Darf mein Tier das?“ mit Foto | 1 Foto des Etiketts, Lebensmittels oder der Pflanze, Tierart (`species`), Gewicht (`weight_kg`), „schon gefressen“ (`ate_already`), eingetippter Text (`description`) | Proxy (Rezept `petfood`) → KI-Dienst | Zutaten lesen, Giftiges nennen. Eintippen allein bleibt auf dem iPhone (feste Gift-Liste); nichts davon wird gespeichert |
| Nie | Foto des Tiers für Start und Akte (`Pet.portrait`, `cutout`), erkannte Punkte, angetippte Stellen | bleibt auf dem iPhone | Freistellen und Erkennen macht iOS selbst (Vision); wird mit dem Tier gelöscht |
| Nie | Impfungen, Wurmkuren, Termine, Gewichtsverlauf, „gestorben am“ | bleibt auf dem iPhone | Akte und Erinnerungen |
| Immer (Kern) | App-Kennung, gewählte Sprache der App, Land der Region | Proxy (Cloudflare) → KI-Dienst | Wählt Rezept, Sprache und Preisland |
| Immer (Kern) | Zufällige Geräte-Kennung (`X-Device-Id`), App-Schlüssel | nur Proxy, nicht an den KI-Dienst | Schutz vor Missbrauch (Anfragen je Gerät begrenzt) |

Gespeicherte Antworten: keine (`reusesAnswers: false`, Kern-Paket 2). Dasselbe Foto wird jedes Mal neu ausgewertet, zählt als neue Auswertung und kann etwas anders ausfallen. Der Satz „bis zu 14 Tage“ aus Kern-Paket 1 gilt hier nicht.

Wann: nur nach der Zustimmung (Kern-Runde 1, A21), je Auswertung einmal. Nicht übertragen: Name, Standort, Kontakte,
gespeicherte Verläufe. Ortsangaben im Foto: der Kern verkleinert das Bild vor dem Senden (`ImagePrep`); ob dabei alle
Metadaten wegfallen, ist **am gebauten Stand noch nicht geprüft** (bis dahin A17 höchstens „teilweise“).
