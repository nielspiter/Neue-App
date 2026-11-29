# Funktionsvergleich: Pfotencheck (Foto vom Tier: Muss das zum Tierarzt, und wie schnell?)

Stand 2026-11-28 · Methode, Kürzel und Noten: `README.md` in diesem Ordner · Keine fremde App wurde installiert.

## Das Wichtigste

1. **Im deutschen Store gibt es keine eingeführte App für unsere Frage.** Die deutschen Apps sind Akten mit
   KI-Gespräch: FellAkte (4,6 Sterne, 25 Bewertungen, seit März 2026), Pawrate (4,8 / 22, seit Juli 2026),
   AnimalChat (4,6 / 22), Pet Manager (4,7 / 12). Alle sind klein und jung. Die drei Apps aus dem Soll-Konzept
   (TTcare, Joii und eine weitere) sind weder im deutschen noch im US-Store zu finden.
2. **Unser Kern ist schon stärker als im Bestand belegt:** vier Stufen der Dringlichkeit mit Grund, feste
   Notfall-Liste, Kontrollfoto mit Vergleich. Von zehn Muss-Funktionen haben wir acht ganz.
3. **Die beste fremde Idee** stammt von VetGPT (USA, seit April 2026): jede Antwort beginnt mit dem Urteil, dann
   „das eine Zeichen, auf das du achten sollst“, dann „das tust du jetzt“. Und von Voyage: die App merkt sich die
   Geschichte des Tiers („der dritte Husten seit dem Frühjahr“).
4. **Echte Tierärzte per Chat lösen das Problem nicht:** Pawp (4,9 Sterne, aber geschriebene Bewertungen 3,1)
   gilt nicht in allen US-Staaten und nicht im Notfall; bei Dr.Tail kam einmal drei Wochen keine Antwort. Eine
   sofortige, vorsichtige Einschätzung hat ihren eigenen Platz.
5. **Schwäche bei uns: Es gibt wenig Grund wiederzukommen.** Die Akten-Apps binden mit Impfpass, Medikamenten und
   Erinnerungen. Wir brauchen dafür etwas Kleines, das zu uns passt: die Erinnerung ans Kontrollfoto.
6. **Offen bleibt (rechtlich, für Niels):** die Warnzeichen-Liste hat noch keine Tierärztin gesehen.

## Die Apps

| Kürzel | App | US-Store | DE-Store | Geschrieben (US / DE) | Deutsch | Preise (Käufe in der App) | Letzte Fassung |
| --- | --- | --- | --- | --- | --- | --- | --- |
| VG | VetGPT | 4,8 / 30 | keine | 4,7 (12) | nein | 2,99 und 5,99 € im Monat, 22,99 und 44,99 € im Jahr | 16.11.2026 |
| VO | Voyage | 4,9 / 27 | keine | 4,7 (12) | nein | Monat 7,99 € (ein Tier) oder 17,99 € (Familie), Jahr 59,99 / 99,99 €, einmalig 99,99 / 199,99 € | 02.11.2026 |
| PC | Pet Check AI | 5,0 / 2 | keine | zu wenige | nein | Monat 5,99 bis 9,99 € in vier Stufen (eine davon „ohne Tier-Grenze“), Jahr 59,99 € | 03.09.2026 |
| PA | Pet AI: Tierarzt Assistent | keine | keine | keine | ja | keine Käufe gemeldet | 01.05.2026 |
| FA | **FellAkte** (Akte, deutsch) | nicht im US-Store | 4,6 / 25 | – / 4,6 (17) | ja | Pro 3,99 € im Monat / 39,99 € im Jahr, Premium 8,99 / 89,99 €, einmalig 151,99 und 169 € | 08.11.2026 |
| PR | **Pawrate** (Begleiter, deutsch) | keine | 4,8 / 22 | – / 5,0 (14) | ja | „Paw AI+“ 11,99 € | 26.11.2026 |
| AC | AnimalChat (Praxis-Chat, deutsch) | nicht im US-Store | 4,6 / 22 | – / 3,2 (9) | Store-Text deutsch | keine Käufe gemeldet | 23.11.2026 |
| PM | Pet Manager (deutsch) | keine | 4,7 / 12 | – / 5,0 (nur 3) | Store-Text deutsch | Monat 4,99 €, Jahr 39,99 €, einmalig 299,99 € | 09.10.2026 |
| PW | Pawp (echte Tierärzte, nur USA) | 4,9 / 15.292 | nicht im DE-Store | 3,1 / – | nein | Mitgliedschaft außerhalb des Stores | 27.11.2026 |
| DT | Dr.Tail (Fragen an Tierärzte) | 4,8 / 683 | 5,0 / 2 | 4,8 / – | nein | keine Käufe gemeldet | 23.06.2026 |
| CM | CatsMe (Schmerz-Zahl aus dem Katzengesicht) | 3,8 / 6 | 2,4 / 7 | – / 1,0 (nur 2) | Store-Text deutsch | 14,99 und 59,99 €, dazu viele kleine Pakete | 08.11.2026 |
| PB | Petcube (Kamera mit Tierarzt-Chat) | 3,7 / 1.041 | 2,7 / 7 | 2,5 / 4,3 (7) | ja | Gerät und Mitgliedschaft | 18.11.2026 |

Die Zahlen sind durchweg klein. Wo unter „Geschrieben“ weniger als 15 Bewertungen stehen, ist die Note nur ein Hinweis.

## Funktionen

★ = Muss-Funktion. „Wir heute“ nach `Apps/Pfotencheck/SOLL.md` und den Bildschirmfotos `docs/screenshots/Pfotencheck-*.jpg`.

### Einschätzung

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 1 ★ | Foto und kurze Angaben ergeben eine Einschätzung | VG 2 (S, F: „Found a lump? Snap a photo“), VO 2 (S; B: gelobt bei Hautproblemen), PC 2 (S), PA 2 (S), FA 2 (S: „Symptome einordnen“) | gleichwertig | ja | haben wir; mit Testfotos messen |
| 2 ★ | Zuerst das Urteil: wie dringend, mit Grund | VG 3 (V: Urteil zuerst, „the one sign to watch“, „what to do now“), PC 2 (V: nächste Schritte mit Zeitangabe), VO 2 (S: „Notfall oder bis morgen warten?“) | VetGPT | ja: Leiste „Beobachten, Bald, Heute, Sofort“ mit einem Satz warum (Foto Ergebnis) | haben wir; **übernehmen:** direkt darunter zwei feste Zeilen „Achte auf …“ und „Das tust du jetzt“ |
| 3 ★ | Feste Notfall-Liste, die ohne KI sofort warnt | bei niemandem belegt | – | ja (`Triage.swift`, eigener Reiter) | **Vorsprung;** tierärztlich prüfen lassen |
| 4 ★ | Zwei Rückfragen vor dem Foto (seit wann, wie wirkt das Tier) | VO 2 (S), PB 2 (S: Fragen-Check), PC 2 (S) | gleichwertig | ja | haben wir |
| 5 ★ | Tierprofil mit Gewicht und Vorerkrankungen, das in die Einschätzung eingeht | VO 3 (S: kennt die Allergie von vor vier Monaten, zählt mit), PR 2 (S), PM 2 (S: über 170 Rassen), VG 2 | Voyage | teilweise: Art, Alter, Name; Gewicht und Vorerkrankungen fehlen (Soll P3) | **übernehmen:** beide Angaben, und frühere Checks desselben Tiers fließen ein („zweites Mal an dieser Stelle“) |
| 6 | Kleintiere, Vögel, Exoten | VG 3 (S, F: 64 Arten), PM 2 (über 20), PA 2; alle anderen nur Hund und Katze | VetGPT | ja: Hund, Katze, Kaninchen, Kleintier, Vogel | haben wir; im Store-Text nennen, das hat in Deutschland sonst kaum jemand |
| 7 | Schlechtes Foto: um ein besseres bitten statt raten | bei niemandem belegt | – | teilweise: Hinweis, wertet aber aus und zählt den Check (Soll V4) | **Vorsprung;** fertig bauen |
| 8 | Zeigen, worauf sich die Einschätzung stützt | VO 2 (V: „shows its work“) | Voyage | ja: drei Beobachtungen am Foto, „Was dahinterstecken könnte“ mit „häufig“ | haben wir |
| 9 | Eine Zahl für Gesundheit oder Schmerz | VG 2 (F: „Health Score 88“), CM 1 (DE 2,4 Sterne) | – | nein | **weglassen:** eine Zahl beruhigt falsch |
| 10 | Echte Tierärztin per Chat oder Video | PW 2 (B: nicht überall erlaubt, nicht für Notfälle, drängt mit Nachfragen), DT 1 (B: drei Wochen keine Antwort, „very slow“), AC 2 (S: Chat mit der eigenen Praxis), PB 2 | Pawp | nein | **weglassen;** stattdessen im Notfall-Reiter der kürzeste Weg zum tierärztlichen Notdienst |

### Akte und Wiederkommen

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 11 ★ | Akte je Tier mit früheren Checks und Fotos | FA 3 (S, F), VO 3 (S), PR 2, VG 2, PC 2 | FellAkte | ja | haben wir |
| 12 ★ | Zusammenfassung für die Praxis | PC 2 (S: „Prepared Vet Visits“), AC 2 (S: Fotos und Befunde im Chat teilen), DT 2 (S) | gleichwertig | teilweise: Text ohne Fotos und ohne die Antworten (Soll V2) | **übernehmen:** ein Blatt mit Foto, Datum, Antworten, Verlauf |
| 13 | Kontrollfoto mit Vergleich vorher und nachher | bei niemandem belegt | – | ja | **Vorsprung;** Kontrollfoto darf keinen Gratis-Check kosten |
| 14 | Erinnerung an die Kontrolle | FA 2 und PR 2 erinnern an Impfung und Medikamente; an ein Kontrollfoto erinnert niemand | – | nein | **übernehmen, als eigener Grund wiederzukommen:** „In drei Tagen noch einmal fotografieren“ |
| 15 | Impfpass, Medikamente, Termine | FA 3 (F: „Den Impfpass immer dabei“), PR 2, PM 2, VG 2, PC 2, DT 2 | FellAkte | nein | später, höchstens „nächste Impfung“ als eine Zeile; die volle Akte ist ein anderes Produkt |
| 16 | Veränderungen früh bemerken (Gewicht, Trinken, Appetit gegen die eigenen Werte) | FA 3 (V) | FellAkte | nein | später: einmal im Monat drei Fragen „Wie geht es Bello?“ |
| 17 | Futter prüfen | FA 2 (S: „Futter bewerten“), VO 2 (B) | – | nein (Soll V3) | **übernehmen wie im Soll:** Etikett oder Lebensmittel fotografieren, feste Gift-Liste schlägt an |
| 18 | Dokumente und Rechnungen einlesen, Kosten | FA 3 (S, F), VG 2 (S: Rezept-Etikett; Arztgespräch aufnehmen) | FellAkte | nein | weglassen |
| 19 | Mit Partner oder Tiersitter teilen | PR 2 (V), AC 2 (S: „Pflegekreis“) | – | nein | später; bis dahin Bericht als Text teilen |
| 20 | Mehrere Tiere ohne Aufpreis | PC 1 (eigene Preisstufe „ohne Tier-Grenze“), VO 1 (Familien-Preis doppelt so hoch) | – | nicht geprüft | sicherstellen und auf der Bezahlseite sagen |

### Bezahlen und Schutz

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 21 ★ | Erste Einschätzung gratis und ohne Konto | CM 1 (B DE: „kostenlose Testversion gibt es nicht“, Anmeldung scheitert), AC 1 (B DE: Bestätigungs-Code kommt nicht), DT 1 (B: plötzlich kostenpflichtig) | – | ja: 3 Gratis-Checks, kein Konto | haben wir |
| 22 ★ | Notfall-Hilfe immer frei | bei niemandem belegt | – | ja | **Vorsprung** |
| 23 ★ | Deutlich: ersetzt keinen Tierarzt, keine Diagnose, keine Medikamente | PA 2 (S), FA 2; VO 1 (B: nennt Krankheiten beim Namen) | – | ja; unterste Stufe sagt aber „Nichts Beunruhigendes zu sehen“ (Soll F1) | haben wir; Satz der untersten Stufe vorsichtiger fassen |
| 24 | Daten bleiben privat | FA 2 (S: verschlüsselt auf Rechnern in der EU), PM 2 (V: Hinweis auf die KI) | – | auf dem iPhone, kein Konto | haben wir |

### Was wir bewusst nicht bauen

| Funktion | Wer hat sie | Warum weglassen |
| --- | --- | --- |
| Gesundheits- oder Schmerz-Zahl | VG, CM | täuscht Genauigkeit vor |
| Krankheitsnamen als Befund, Medikamente, Mengen | VO (aus Bewertungen) | Diagnose gehört in die Praxis |
| Tierarzt-Chat | PW, DT, AC, PB | teuer, langsam, rechtlich heikel |
| Volle Akte mit Dokumenten und Kosten | FA, VG, PM | anderes Produkt; FellAkte ist dort voraus |
| Freies Gespräch mit einer KI zu allem | PR, AC, PM, PA | verwässert die eine klare Frage |
| Kamera, Zubehör | PB | – |

## Design und Bedienung

Nebeneinander gelegt wurden die Store-Fotos von VetGPT und FellAkte.

| App | Note 1 bis 5 | Was auffällt (Beleg F) |
| --- | --- | --- |
| VetGPT | 3 | dunkel und bunt, sehr dicht; große Zahl „88“ als Blickfang; viele Kacheln |
| FellAkte | 4 | warmes Orange, freundlich, klare Karten; ein Versprechen je Store-Bild |
| Wir | noch ohne Note | Ergebnis ist ruhig und sofort lesbar: Leiste mit vier Stufen, ein fetter Satz, drei Beobachtungen |

Aus Bewertungen: gelobt wird „alles an einem Ort“ und Übersicht (FA, PR). Beklagt wird Anmeldung, die scheitert
(AC, CM), und eine Startseite, die nach einem Update etwas anderes zeigt (PB). Den Blindvergleich unseres
Ergebnis-Bildschirms gegen VetGPT übernimmt der Prüf-Strang (Kennzahl G2).

## Was Nutzer ärgert (Klage-Liste für Kennzahl G4)

| Ärger | Bei wem (Beleg) | Bei uns |
| --- | --- | --- |
| Anmeldung oder Bestätigung scheitert | AC, CM (B DE) | kein Konto |
| Antwort kommt zu spät | DT (B) | Einschätzung in Sekunden |
| „Ist kein Notfall-Dienst“ wird erst im Notfall klar | PW (B) | Notfall-Reiter immer frei; Satz dazu im Plan |
| Abo zu teuer für das Gebotene | FA (B DE) | 3 Gratis-Checks; Preis prüfen |
| Preis je weiteres Tier | PC, VO (Preisliste) | sicherstellen: mehrere Tiere ohne Aufpreis |
| „Ich kenne mein Tier, dafür brauche ich keine App“ | FA (B DE) | Nutzen ist die Entscheidung im Zweifel, nicht das Verwalten |
| Dienst drängt mit Nachfragen | PW (B) | Mitteilungen nur zur Kontrolle, abschaltbar |

## Lücken unserer App gegen den Bestand

Muss-Funktionen: 10. Davon haben wir 8 ganz (1, 2, 3, 4, 11, 21, 22, 23), 2 teilweise (5, 12), keine fehlt.
**N5 heute: 8 von 10 ganz erfüllt.**

Reihenfolge nach Wirkung:

1. Erinnerung ans Kontrollfoto; Kontrollfoto kostet keinen Gratis-Check (13, 14).
2. Profil mit Gewicht und Vorerkrankungen; frühere Checks fließen ein (5).
3. Blatt für die Praxis mit Foto und Antworten (12).
4. Unter dem Urteil zwei feste Zeilen „Achte auf …“ und „Das tust du jetzt“ (2).
5. Schlechtes Foto: neues erbitten, ohne zu zählen (7).
6. Futter- und Gift-Check (17).

## Zusatznutzen, den keine der zwölf Apps zeigt

1. **Feste Notfall-Liste, immer frei**, unabhängig von der KI.
2. **Kontrollfoto mit Vergleich und Erinnerung:** „Ist es besser geworden?“ als eigener, einfacher Ablauf.
3. **„Im Zweifel eine Stufe dringender“**, offen erklärt.
4. **Auf Deutsch, auch für Kaninchen, Kleintier und Vogel**, ohne Konto.
5. **Gift-Check für Futter und Lebensmittel** mit fester Liste (noch zu bauen).

## Vorlagen-Blatt (Stand 2026-11-28)

Für die Methode „beste Vorlage“ (`docs/MESSLATTE.md`, Nr. 34). **Belegt:** Store-Text (S), Store-Fotos (F),
Versionshinweise (V), Bewertungen (B). **Vermutet:** aus den Fotos geschlossen. Keine App wurde installiert; Tipper
sind Schätzungen.

### Die drei Vorlagen

| Vorlage | Wofür | Warum gerade diese |
| --- | --- | --- |
| **1. FellAkte** (deutsch, DE 4,6 / 25, geschrieben 4,6) | **Hauptvorlage:** das ganze Drumherum und der Erfassungs-Ablauf | Größte deutsche App im Feld und die gründlichste Akte: Impfpass, Medikamente, Kosten, Symptom-Check, Teilen mit der Praxis. Genau das, was uns zum Wiederkommen fehlt |
| **2. VetGPT** (USA, geschrieben 4,7) | Aufbau der Antwort | Beste Antwort-Form: erst das Urteil, dann „das eine Zeichen, auf das du achten sollst“, dann „das tust du jetzt“ (aus der Tabelle oben; die gleichnamige App im deutschen Store ist eine andere, für Tierärzte) |
| **3. Pawrate** (deutsch, DE 4,8 / 22, geschrieben 5,0) | Ton und Begleitung | Ruhigster Auftritt: Antworten mit dem Wissen über das eigene Tier, kurze Anleitungen, mit der Familie teilen |

### Ablauf der Hauptvorlage FellAkte: „Etwas zum Tier festhalten“ und „zum Tierarzt mitnehmen“

| Schritt | Was man sieht | Was man tippt | Beleg |
| --- | --- | --- | --- |
| 1. Start | „Hallo …“, Tiere als Kacheln mit Foto, **Gesundheits-Wert im Ring (100)** und „8 Sachen offen“. **„Diese Woche“**: Aufgaben mit Uhrzeit („Bruno: Surolan Ohrentropfen, heute 08:00“) zum Abhaken. Oben Knopf **„Notfall“** und Glocke. Menü mit großem Plus in der Mitte | Plus (1 Tipper) | F |
| 2. „Was möchtest du erfassen?“ | Oben Tier wählen. Großer Knopf **„Dokument scannen: Befund, Rechnung, Impfpass, die KI liest aus“**. „Eintrag hinzufügen“ mit Marken: Gewicht, Symptom, Medikament, Verdauung, Notiz, Mehr. Unten „Termin“ und **„Einsprechen: Feli macht daraus Einträge“** | Art wählen (1 Tipper) | F |
| 3. Symptom-Check | fragt gezielt nach Dauer, Stärke und Warnzeichen, schätzt die Dringlichkeit, Weg zur Videosprechstunde | einige Antworten | S |
| 4. Akte | Tier wählen, Kopf mit Foto, Rasse, Alter, Gewicht. Knöpfe **Teilen, Notfallpass**. Reiter Übersicht, Gesundheit … | – | F |
| 5. Impfpass | Hinweis-Karte oben („Auffrischung fällig in 25 Tagen“) mit **„Termin eintragen“ und „Schon erledigt“**. Reiter „Aktiv 3“, „Verlauf 3“. Karten je Impfung: geimpft am, gültig bis, Impfstoff, Marke „Fällig“ oder „Gültig“. Knopf „Impfpass scannen“ | 1 Tipper | F |
| 6. Mit der Praxis teilen | Drei Wege: **„Akte jetzt zeigen“** (Code, gilt 30 Minuten, Praxis braucht kein Konto), dauerhaft teilen, eigene Adresse für Befunde | 2 Tipper | F |

**Tipper für einen Eintrag:** 3 bis 4 (Plus, Art, Wert, Sichern). Geschätzt.

### Drumherum der Vorlagen (das ist Pflicht-Umfang)

| Funktion | Bei wem | Tiefe | Beleg |
| --- | --- | --- | --- |
| **Mehrere Tiere** | FellAkte | Wechsel oben, je Tier eigene Akte | F |
| **Wochen-Aufgaben** | FellAkte | Medikamente und Termine zum Abhaken auf dem Start | F |
| **Medikamente mit Erinnerung** | FellAkte | mehrere Uhrzeiten je Mittel, je mit eigener Dosis; Mitteilung nennt die Dosis | S |
| **Impfpass** | FellAkte | aktiv und Verlauf, fällig-Warnung, aus Foto auslesen | F, S |
| **Gewichts-Verlauf, Verdauung, Trinkmenge** | FellAkte, Pawrate | Werte über die Zeit; Vergleich mit den eigenen Werten der letzten Wochen, ruhiger Hinweis bei Auffälligem | S, V |
| **Dokumente und Rechnungen scannen** | FellAkte | Angaben ausgelesen und angelegt, Rechnung wird Kosten-Eintrag | S, F |
| **Kosten** | FellAkte | alle Ausgaben, mit Versicherung | S |
| **Kalender** | FellAkte | Termine erscheinen im eigenen Kalender | S |
| **Notfall** | FellAkte | Knopf oben, Notfallpass in der Akte | F |
| **Teilen mit Praxis und Familie** | FellAkte, Pawrate | Code auf Zeit; gemeinsam eintragen | F, V |
| **Fragen mit Wissen über das Tier** | FellAkte, Pawrate | kennt Akte und Einträge; fragt „soll ich dich erinnern?“ | F, S |
| **Gesundheits-Wert mit Aufschlüsselung** | FellAkte | „Warum dieser Wert?“ je Faktor | S |
| **Futter-Etikett, Portion** | FellAkte | Etikett-Foto mit Allergie-Warnung; Portionsrechner | S |
| **Anleitungen** | Pawrate | kurze Pläne für Alltagslagen | S |

### Nachteile der Vorlagen, die wir weglassen

- FellAkte: Daten auf Servern und mit Konto (passt nicht zu „nur lokal“); Gesundheits-Zahl ohne Beleg; sehr viel auf einmal.
- VetGPT: nur Englisch.
- Pawrate: Karte mit Anbietern und Artikel lenken ab; noch im Aufbau.

### Was das für unser Soll heißt (Übernahme-Liste)

1. **Start mit Tier-Kachel, „Diese Woche“ zum Abhaken und Notfall-Knopf.**
2. **Plus-Blatt „Was möchtest du erfassen?“** mit Foto-Check, Gewicht, Symptom, Medikament, Notiz.
3. **Akte je Tier:** Verlauf aller Checks, Gewichts-Kurve, Medikamente mit Erinnerung, Impfungen mit Fälligkeit.
4. **Dokument-Foto auslesen** (Impfpass, Rechnung) und **Kosten-Liste**.
5. **Blatt für die Praxis** zum Zeigen oder als PDF (bei uns ohne Server).
6. **Antwort im Aufbau von VetGPT:** Urteil, ein Zeichen, nächster Schritt.
7. **Vergleich mit den eigenen Werten** („der dritte Husten seit dem Frühjahr“).
8. Eigenes obendrauf: vier Dringlichkeits-Stufen mit Grund, feste Notfall-Liste, Kontrollfoto.
