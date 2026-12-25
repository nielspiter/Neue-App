# Funktionsvergleich: Menüwahl (Foto der Speisekarte: Was bestelle ich am besten?)

Stand 2026-11-28 · Methode, Kürzel und Noten: `README.md` in diesem Ordner · Keine fremde App wurde installiert.

## Das Wichtigste

1. **Die Nische ist jung und winzig, aber nicht leer.** Der direkte Konkurrent heißt Menu Order AI (USA, 4,6 Sterne,
   80 Bewertungen): Karte fotografieren, drei Empfehlungen in etwa zehn Sekunden, dazu Bestell-Kniffe („Smart Tweaks“).
   Das ist fast genau unser Kern. Im deutschen Store hat er 2 Bewertungen und keinen deutschen Text.
2. **In Deutschland gibt es seit Oktober 2026 MenuWizard** (Avyree GmbH, 4,9 Sterne, 9 Bewertungen): Restaurants in der
   Nähe mit „passt zu dir“ in Prozent. Klein, aber deutsch und mit einer Idee, die wir nicht haben (vor dem Hingehen).
3. **Die zweite Gruppe sind Karten-Übersetzer** (fünf Apps, alle unter 25 Bewertungen): Gericht erklären, Bild zeigen,
   Allergene markieren. Sie empfehlen nichts. Wir können beides in einer App.
4. **Die beste fremde Idee kommt von VikSchewa** (deutscher Einzel-Entwickler): Wenn die Karte ein Allergen nicht nennt,
   es aber zum klassischen Rezept gehört, steht das in einem eigenen Satz. Dazu ein „Reise-Pass“ für 3, 7 oder 14 Tage
   statt Abo. Beides passt genau zu unserer seltenen Nutzung.
5. **Warnung aus den großen Allergie-Apps:** Fig (17.000 Bewertungen, geschrieben nur 4,1) wird vorgeworfen, Unsicheres
   als sicher markiert zu haben. Unser Satz im Fragebogen „Gerichte, die nicht passen, schlage ich nicht vor“ ist
   deshalb gefährlich und muss weg.
6. Von neun Muss-Funktionen haben wir vier ganz. Es fehlen vor allem: mehr Allergene, freie „mag ich nicht“-Einträge,
   die Anzeige „so viele Gerichte gelesen“ und der Allergie-Satz für die Bedienung.

## Die Apps

| Kürzel | App | US-Store | DE-Store | Geschrieben (US / DE) | Deutsch | Preise (Käufe in der App) | Letzte Fassung |
| --- | --- | --- | --- | --- | --- | --- | --- |
| MO | **Menu Order AI** (direkter Konkurrent) | 4,6 / 80 | 5,0 / 2 | 4,5 (nur 4) | nein | Woche 2,99 bis 7,99 €, Monat 4,99 und 9,99 €, Jahr 17,99 und 34,99 €, dazu „Geburtstags-Angebot“ 129,99 € | 25.11.2026 |
| MW | **MenuWizard** (deutsch) | nicht im US-Store | 4,9 / 9 | – / 4,8 (5) | ja | keine Käufe gemeldet | 15.11.2026 |
| SE | SeEat | 5,0 / 17 | keine | 5,0 (10) | nein | Guthaben-Pakete 0,99 / 3,99 / 22,99 € | 09.09.2026 |
| NE | Nellie | 5,0 / 12 | keine | zu wenige | nein | einmalig 9,99 €, Abo 22,99 € | 14.07.2026 |
| GP | GradePlate | keine | 5,0 / 1 | keine | ja | Monat 5,99 €, Jahr 44,99 € | 04.11.2026 |
| SÜ | Speisekarten Übersetzer App | 4,3 / 12 | 4,7 / 20 | – / 5,0 (nur 3) | ja | Abo 3,99 / 6,99 / 29,99 € | 30.07.2026 |
| VS | VikSchewa | 5,0 / 1 | 5,0 / 2 | zu wenige | ja | Reise-Pass 3 / 7 / 14 Tage für 2,99 / 4,99 / 6,99 €; Abo 7,99 €, Jahr 44,99 € | 04.11.2026 |
| MG | Speisekarten Übersetzer AI | 5,0 / 1 | 5,0 / 2 | keine | ja | Woche 4,99 €, Monat 9,99 €, Jahr 39,99 € | 23.11.2026 |
| SY | Übersetzer Speisekarte Essen | keine | 5,0 / 2 | keine | ja | Woche 5,99 und 8,99 €, Monat 9,99 und 17,99 €, Jahr 44,99 und 59,99 € | 27.10.2026 |
| MC | MyCalorieCoach | keine | 5,0 / 4 | – / 5,0 (4) | ja | Monat 9,99 €, Jahr 29,99 € | 05.10.2026 |
| FG | Fig (Lebensmittel-Scanner für Unverträglichkeiten, nur USA) | 4,7 / 17.033 | nicht im DE-Store | 4,1 (50) | nein | Monat 5,99 bis 7,49 $, Jahr 39,99 bis 69,99 $ | 24.11.2026 |
| SP | Spoonful (ebenso) | 4,6 / 1.888 | nicht im DE-Store | 4,2 (50) | nein | Monat 4,99 $, Jahr 29,99 $ | 19.10.2026 |

Außer Fig und Spoonful sind alle Zahlen so klein, dass Sterne nichts beweisen. Bewertet wird deshalb vor allem nach
Store-Text (S) und Store-Fotos (F).

## Funktionen

★ = Muss-Funktion. „Wir heute“ nach `Apps/Menuewahl/SOLL.md`; Bildschirmfotos unserer App gibt es noch nicht.

### Karte lesen und empfehlen

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 1 ★ | Karte fotografieren, Gerichte werden gelesen | alle außer FG, SP (S) | gleichwertig | ja | haben wir; mit Testkarten messen |
| 2 ★ | Mehrere Seiten auf einmal | SÜ 3 (V: „mehrseitige Karten auf einmal“, Fotos aus anderen Apps teilen), MO 2 | Speisekarten Übersetzer App | ja, bis drei Seiten | haben wir; **übernehmen:** Foto aus anderer App teilen (Karte von der Webseite) |
| 3 ★ | Zeigen, wie viele Gerichte gelesen wurden | MG 2 (V: Zahl steht oben am Ergebnis) | MenuGuide | nein | **übernehmen:** „27 Gerichte gelesen“, antippbar zur ganzen Liste |
| 4 ★ | Drei Empfehlungen mit Grund | MO 3 (S, F: „3 Recommendations in Seconds“), NE 2 (S: Rangliste mit Sicherheits-Punkten), GP 2 (S: beste Wahl der Karte) | Menu Order AI | ja: Top 3 mit Satz, dazu „Lieber nicht“ | haben wir; „Lieber nicht“ hat sonst keiner |
| 5 ★ | Profil: Ziel, Allergien, Abneigungen | NE 3 (S: 18 Einschränkungen), VS 3 (S: 29 kritische Zutaten), MO 2 (Ziele wie viel Eiweiß, wenig Kohlenhydrate), FG 3 | Nellie, VikSchewa | teilweise: 3 Ziele, 7 Einschränkungen, keine freien Einträge | **übernehmen:** alle 14 Allergene der EU-Liste, dazu freie „mag ich nicht“-Wörter |
| 6 ★ | Bestell-Kniffe je Gericht | MO 3 (S: „Smart Tweaks“), NE 2 (S: Anweisungen für die Bestellung) | Menu Order AI | ja: ein bis drei Tipps | haben wir |
| 7 | Ganze Karte gefiltert ansehen (Hauptgericht, Vorspeise, Getränk; vegetarisch) | GP 2 (V), SÜ 2 (V) | – | nein | übernehmen, klein: unter den Top 3 „alle Gerichte“, sortiert nach Passung |
| 8 | Gericht erklären und übersetzen | VS 3 (S, F), MG 2, SY 2 (90 Sprachen), SÜ 2 (80 Sprachen), SE 2 | VikSchewa | ja: Originalname plus Übersetzung | haben wir; im Store-Text nennen |
| 9 | Bild, wie das Gericht aussehen könnte | SE 2, MG 2, VS 2 (F: „Die KI zeigt, wie das Gericht aussehen könnte“) | – | nein | **weglassen:** erfundene Bilder versprechen etwas, das dann anders auf den Tisch kommt |
| 10 | Nährwerte je Gericht als Zahl | MO 2, MW 2 (S: Makros), VS 2 (F: „ca.“), MG 2 | – | Spanne mit „ca.“; teils Einzelzahl | **besser machen:** nur Stufen (leicht, mittel, schwer), keine Einzelzahl |
| 11 | Passung als Zahl oder Schulnote | MW 2 (S: Prozent), GP 2 (S: A bis F), NE 2 (Punkte), MO 2 (GLP-1-Punkte) | – | Zahl 0 bis 100 groß | **besser machen:** Wort statt Zahl („passt sehr gut“), wie im Soll |
| 12 | Restaurants in der Nähe vorab prüfen | MW 3 (S), MO 2 (F: „Find the Healthiest Meals Nearby“, Ketten-Liste) | MenuWizard | nein | später; braucht Standort und fremde Daten. Jetzt: Foto der Karte von der Webseite reicht |

### Allergien und Bedienung

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 13 ★ | Hinweis: bei Allergie immer das Personal fragen | VS 2 (S), NE 2; FG 1 und SP 1 (B: Unsicheres als sicher markiert, ungenaue Angaben) | VikSchewa | ja, am Ergebnis und je Gericht; aber Fragebogen verspricht zu viel | **besser machen:** den Satz „schlage ich nicht vor“ streichen |
| 14 ★ | Versteckte Zutat aus dem klassischen Rezept nennen | VS 3 (V: eigener Satz unter der Warnung) | VikSchewa | „Nachfragen: …“ je Gericht, nicht verlässlich | **übernehmen:** eigene Zeile „Steht nicht auf der Karte, ist aber oft drin: …“ |
| 15 | Fertiger Satz für die Bedienung, in der Landessprache, mit Vorlesen | VS 3 (F: „Allergie-Pass“ in fremder Schrift, ohne Netz), MG 2 (bestellt in der Landessprache), SY 2 (Gerichtsnummer zum Zeigen) | VikSchewa | teilweise: Karte mit Übersetzung und Vorlesen; die Allergie steht nicht verlässlich drin | **übernehmen:** bei eingestellter Allergie steht sie immer im Satz; Karte auch ohne Netz |
| 16 | Besuche merken, Lieblingsgerichte | MO 2 (F: Mahlzeit mit einem Tipp eintragen), VS 2 (F: Sammelkarten der Gerichte) | – | Verlauf der Karten | später: „hat geschmeckt“ je Gericht, fließt in die nächste Empfehlung |
| 17 | Kalorien-Tagebuch, Schritte, Abnehm-Spritzen-Begleiter | MO 2 (F), MC 2 | – | nein | **weglassen;** das ist GainPlate oder ein anderes Produkt |

### Bezahlen

| Nr. | Funktion | Wer hat sie (Note, Beleg) | Beste Umsetzung | Wir heute | Urteil |
| --- | --- | --- | --- | --- | --- |
| 18 ★ | Erste Karte gratis und ohne Konto | MG 2 (V: ein Gratis-Scan, Rest gesperrt), SE 2 (Guthaben) | – | ja: 3 Karten gratis, kein Konto | haben wir; **Vorsprung** |
| 19 | Bezahlen passend zu seltener Nutzung | VS 3 (Reise-Pass 3 / 7 / 14 Tage), NE 3 (einmalig 9,99 €), SE 2 (Pakete); MO 1 (neun Preise, Wochenabo bis 7,99 €) | VikSchewa, Nellie | Wochenabo 2,49 € eingerichtet | **übernehmen:** kein Wochenabo; günstiges Jahr und ein Urlaubs-Pass für 14 Tage (Entscheidung für Niels, siehe unten) |

### Was wir bewusst nicht bauen

| Funktion | Wer hat sie | Warum weglassen |
| --- | --- | --- |
| Erfundene Bilder der Gerichte | SE, MG, VS | täuschen |
| Punkte für Abnehm-Spritzen („GLP-1“) | MO | medizinische Nähe, in Deutschland heikel |
| Kalorien-Tagebuch und Schritte | MO, MC | anderes Produkt |
| Sammelkarten, Spiel-Elemente | VS | lenkt am Tisch ab |
| Coach-Gespräch | MC | verwässert die eine Frage |
| Wort „sicher“ bei Allergien | FG, SP, NE („Safety Score“) | genau das werfen Nutzer Fig vor |

## Design und Bedienung

Nebeneinander gelegt wurden die Store-Fotos von Menu Order AI und VikSchewa.

| App | Note 1 bis 5 | Was auffällt (Beleg F) |
| --- | --- | --- |
| Menu Order AI | 4 | hell, grün, sehr klar: ein Versprechen je Bild („Stuck at the Menu?“); Ergebnis als kurze Liste; ab Bild 5 wird es zum Tagebuch und verliert den Faden |
| VikSchewa | 4 | dunkel mit Gold, edel; Allergie-Pass als rote Karte in fremder Schrift ist sofort verständlich; Nährwert-Seite dicht |
| Wir | noch ohne Note | es gibt kein Bildschirmfoto; laut Code Top 3, „Lieber nicht“, Bestell-Karte |

## Was Nutzer ärgert (Klage-Liste für Kennzahl G4)

| Ärger | Bei wem (Beleg) | Bei uns |
| --- | --- | --- |
| Unsicheres als passend angezeigt | FG, SP (B) | nie „sicher“ sagen; Satz im Fragebogen streichen |
| Anmeldung, ausgesperrt, Kündigen schwer | FG, SP (B) | kein Konto |
| Gratis-Ergebnis zeigt nur einen Teil | MG (V) | drei ganze Karten gratis |
| Viele Preise, Wochenabo | MO, SY (Preisliste) | zwei klare Preise |

Für die kleinen Apps gibt es zu wenige geschriebene Bewertungen, um Klagen zu belegen.

## Lücken unserer App gegen den Bestand

Muss-Funktionen: 9. Davon haben wir 4 ganz (1, 2, 4, 6) und mit 18 fünf; 3 teilweise (5, 13, 14), 1 fehlt (3).
**N5 heute: 5 von 9 ganz erfüllt.**

Reihenfolge nach Wirkung:

1. Satz „Gerichte, die nicht passen, schlage ich nicht vor“ streichen (13).
2. Alle 14 Allergene und freie „mag ich nicht“-Einträge (5).
3. Eigene Zeile für versteckte Zutaten aus dem klassischen Rezept (14).
4. Allergie steht immer im Satz für die Bedienung; Karte auch ohne Netz (15).
5. „So viele Gerichte gelesen“ und ganze Liste (3, 7).
6. Passung als Wort, Kalorien als Stufe (10, 11).
7. Preis ohne Wochenabo (19).

## Zusatznutzen, den keine der zwölf Apps zeigt

1. **Empfehlen und Übersetzen in einer App:** Die einen empfehlen nur auf Englisch, die anderen übersetzen nur.
2. **„Lieber nicht“ mit Grund**, neben den Top 3.
3. **Drei ganze Karten gratis, ohne Konto.**
4. **Ehrliche Stufen statt Scheinzahlen** (nach Umbau).
5. **Ziel aus GainPlate, Ketoblick oder Grünteller übernehmen** (Soll V4, noch offen): das kann nur eine App-Familie.

## Offene Entscheidung (für Niels, mit den anderen Preisfragen gebündelt)

Urlaubs-Pass für 14 Tage (einmal zahlen, kein Abo) zusätzlich zum Jahrespreis: ja oder nein? Empfehlung: ja.

## Vorlagen-Blatt (Stand 2026-11-28)

Für die Methode „beste Vorlage“ (`docs/MESSLATTE.md`, Nr. 34). **Belegt:** Store-Text (S), Store-Fotos (F),
Versionshinweise (V), Bewertungen (B). **Vermutet:** aus den Fotos geschlossen. Keine App wurde installiert; Tipper
sind Schätzungen.

### Die drei Vorlagen

| Vorlage | Wofür | Warum gerade diese |
| --- | --- | --- |
| **1. Menu Order AI** (US 4,6 / 80, geschrieben 4,5) | **Hauptvorlage:** Karte scannen, Rangliste, merken | Direkter Konkurrent mit derselben Aufgabe: Karte lesen, jedes Gericht für die eigene Essweise einordnen, die besten oben, mit Änderungs-Tipps |
| **2. MenuWizard** (deutsch, DE 4,9 / 9) | Ziel, Restaurants, Tagebuch | Deutsche App mit dem breitesten Drumherum: Ziel einmal sagen, Restaurants in der Nähe mit Passung in Prozent, Tagebuch, Favoriten |
| **3. VikSchewa** (klein) | Allergene und Reise | Beste Einzelideen aus der Tabelle oben: versteckte Allergene je Gericht, Karte zum Vorzeigen im Ausland |

### Ablauf der Hauptvorlage Menu Order AI: „Karte scannen und bestellen“

| Schritt | Was man sieht | Was man tippt | Beleg |
| --- | --- | --- | --- |
| 1. Einmalig | Eine einzige Frage: was zählt gerade (Eiweiß, weniger Kohlenhydrate, pflanzlich, Portion) | 1 Tipper | S |
| 2. Start | Zwei große Knöpfe: **„Scan or take photo of Menu“** und „Find Restaurant/Order“. Darunter „Your wellness“ mit drei Zeilen (Gewohnheiten des Tages, Eiweiß und Kalorien, Schritte). Menü: Home, Karte, Scan-Verlauf, Einstellungen | 1 Tipper | F |
| 3. Aufnahme | Kamera mit Rahmen um die Karte; auch Foto vom Handy oder Bildschirmfoto der Liefer-App | 1 bis 2 Tipper | F, S |
| 4. Ergebnis | Oben Restaurant mit Bild, Sternen, Entfernung. **„AI Recommendations“**: Karten in Stufen („Optimal“), Marke („Extremely Filling“), ein Satz Begründung, das Gericht mit kcal, Eiweiß, Kohlenhydraten, Fett und Knopf **„Track it“**. Dazu je Gericht „Smart Tweaks“ (Brötchen weglassen, Beilage tauschen, Soße extra) | lesen, 1 Tipper | F, S |
| 5. Eintragen | Bestätigung „Food Recorded Successfully“, „Done“ | 1 Tipper | F |
| 6. Merken | Gerichte, die gepasst haben, speichern; nächstes Mal sofort | 1 Tipper | S |

**Tipper vom Öffnen bis zur Empfehlung:** 2 bis 3. Geschätzt.

### Drumherum der Vorlagen (das ist Pflicht-Umfang)

| Funktion | Bei wem | Tiefe | Beleg |
| --- | --- | --- | --- |
| **Scan-Verlauf** | Menu Order AI | eigener Menüpunkt mit allen gescannten Karten | F |
| **Favoriten** | beide | Gerichte und Restaurants merken | S |
| **Restaurants in der Nähe** | beide | Liste oder Karte; bei MenuWizard mit Passung in Prozent, beste Gerichte oben, Alternativen darunter | F, S |
| **Ziel und Tageswerte** | MenuWizard | Ziel einmal nennen, Tageswerte daraus | S |
| **Tagebuch** | beide | Restaurant-Gericht mit einem Tipper eintragen; Wochen-Balken für Kalorien, Eiweiß; Tages-Ringe | F, S |
| **Ernährungsweise ausblenden** | MenuWizard | vegetarisch, vegan, pescetarisch | S |
| **Bestell-Tipp je Gericht** | beide | wie das Gericht besser passt | S |
| **Ohne Konto starten** | Menu Order AI | gratis scannen ohne Konto | S |

### Nachteile der Vorlagen, die wir weglassen

- Menu Order AI: zugeschnitten auf Abnehm-Spritzen (eigener Wert „GSR“), Schritte, Ärzte in der Nähe; alles Englisch.
- MenuWizard: Restaurant-Suche braucht hinterlegte Karten; alles im Abo.

### Was das für unser Soll heißt (Übernahme-Liste)

1. **Eine Frage vorab** statt Fragebogen; Start mit einem großen Knopf „Karte fotografieren“.
2. **Rangliste in Stufen** mit einem Satz Begründung und **Bestell-Tipp** je Gericht.
3. **Verlauf aller Karten** und **Favoriten** (Gericht, Restaurant).
4. **Ernährungsweise und Allergene** als Profil, das ausblendet und warnt.
5. Weglassen: Kalorien-Tagebuch, Schritte, Restaurant-Karte.
6. Eigenes obendrauf: versteckte Allergene je Gericht, Karte zum Vorzeigen, Übersetzung, Urlaubs-Pass.
