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
| Aufbau | Vier Bereiche in der Systemleiste (Start, Akte, Notfall rot, Profil). Start: das Tier groß und genau ein nächster Schritt. Ergebnis: Nahaufnahme über die volle Breite mit Ringbogen, Dringlichkeit, „Sofort zum Tierarzt, wenn …“ und der Rat unter „Das tust du jetzt“ offen und ohne Rollen, dann die Handgriffe und „Warum zum Tierarzt“ zum Aufklappen. Akte: Körperkarte mit den offenen Stellen, darunter erstes Foto und Kontrollfoto der wichtigsten nebeneinander, anderes Offene als Zeile, dann zwei Zeilen („Erledigte Stellen“, „Vorsorge und Figur“). „Wo ist es?“: das Tier füllt die Seite, „Als Liste“ ist der Ausweg. Fragebogen: Tierart am Gesicht, Stellen am Beispieltier (`PetQuestions`). Keine Karten |
| Farben | Weiß, kühles Hellgrau `#F1F5F9` hinter dem Tier, Tinte `#10233A`, Blau `#1467C8` (dunkel `#7DB8FF`) für Aktionen; Rot, Orange, Gelb, Grün nur für die Dringlichkeit, Grau = erledigt |
| Datenschutz | `docs/pfotencheck/privacy.html`, `docs/pfotencheck/support.html` |

## Eigener Nutzen (anders als die anderen Apps)
- **Kurz-Abfrage vor dem Foto:** Tier, Bereich, Warnzeichen je Tierart, Allgemeinzustand, seit wann.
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

### Freie Notiz: nur Verstandenes bleibt ruhig (seit Lauf 2, 28.12.2026)
Eine Liste des Gefährlichen reicht nicht (ABLAUF Nr. 23). `CalmNote` kennt alltägliche Wörter je Sprache; ist ein Wort unbekannt, fragt die App nach
Atmung und Bewusstsein, Gift oder Medikament, Krampf, Unfall oder kein Urin (`NoteCheck.fixedQuestions`). Bis zur Antwort gilt „heute“. Nach dreimal „Nein“ bleibt der Satz „Im Zweifel die Praxis
anrufen“ stehen, und „Weiter beobachten“ gibt es nur, wenn auch die KI die Notiz eindeutig harmlos findet. Neue Wörter nur aufnehmen, wenn sie in keinem Satz ein Notfall sein können.

| Liste (vorher geschrieben) | Erste Messung |
|---|---|
| 76 neue Notfälle, alter Code | 16 erkannt, 1 nur „heute“, 59 still |
| dieselben 76, neuer Code | 0 still; 18 über die Zeichenliste, 58 über die drei Fragen |
| 25 Sätze mit Verneinung (Prüfer), alter Code | 11 Alarm oder Frage, 9 nur „heute“, 5 still; jetzt 25 Alarm |
| 12 Lücken (Prüfer), alter Code | 0; jetzt 12 |
| 28 Notfälle, Gegenprobe nach dem Bau | 1 still („one eye is bigger than the other“), danach behoben |
| 30 harmlose, Gegenprobe | 20 ruhig, 10 mit Fragen; danach 29 ruhig |
| 24 harmlose, zweite Gegenprobe, nichts nachgebessert | 19 ruhig, 5 mit Fragen, kein Alarm |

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
| Gewicht: 10 Prozent ungewollter Verlust | alle | AAHA, Leitlinien zur Ernährungsbeurteilung | nur Suchauszug; die Grenzen 7 Prozent (zweimal in Folge, nur benannt), 12 Prozent Zunahme und die höheren Grenzen unter 200 g sind eigene Festlegungen gegen das Schwanken der Waage |
| Jungtier ohne Zunahme (Hund, Katze, Kaninchen, erste fünf Monate) | s. links | **Quelle offen**, vorsichtige Festlegung | tierärztliche Durchsicht |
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
| Je Auswertung, wenn eingetragen | Freie Notiz (`description`, höchstens 300 Zeichen) | Proxy → KI-Dienst | Zusatzinfo; das iPhone prüft sie vorher selbst. Die KI antwortet getrennt, ob darin ein Notfall steht (`note_emergency`), das iPhone wertet das aus |
| Nur bei „Darf mein Tier das?“ mit Foto | 1 Foto des Etiketts, Lebensmittels oder der Pflanze, Tierart (`species`), Gewicht (`weight_kg`), „schon gefressen“ (`ate_already`), eingetippter Text (`description`) | Proxy (Rezept `petfood`) → KI-Dienst | Zutaten lesen, Giftiges nennen. Eintippen allein bleibt auf dem iPhone (feste Gift-Liste); nichts davon wird gespeichert |
| Nie | Foto des Tiers für Start und Akte (`Pet.portrait`, `cutout`), erkannte Punkte, angetippte Stellen | bleibt auf dem iPhone | Freistellen und Erkennen macht iOS selbst (Vision); wird mit dem Tier gelöscht |
| Nie | Impfungen, Wurmkuren, Termine, Gewichtsverlauf, „gestorben am“ | bleibt auf dem iPhone | Akte und Erinnerungen |
| Immer (Kern) | App-Kennung, gewählte Sprache der App, Land der Region | Proxy (Cloudflare) → KI-Dienst | Wählt Rezept, Sprache und Preisland |
| Immer (Kern) | Zufällige Geräte-Kennung (`X-Device-Id`), App-Schlüssel | nur Proxy, nicht an den KI-Dienst | Schutz vor Missbrauch (Anfragen je Gerät begrenzt) |

Wann: nur nach der Zustimmung (Kern-Runde 1, A21), je Auswertung einmal. Nicht übertragen: Name, Standort, Kontakte,
gespeicherte Verläufe. Ortsangaben im Foto: der Kern verkleinert das Bild vor dem Senden (`ImagePrep`); ob dabei alle
Metadaten wegfallen, ist **am gebauten Stand noch nicht geprüft** (bis dahin A17 höchstens „teilweise“).
