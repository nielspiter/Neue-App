# GainPlate – Zweitmeinung zum Sollbereich

Stand 9.12.2026. Vorab: Ich konnte die Quellen nur über die Web-Suche lesen (Auszüge), die Volltexte ließen sich hier nicht öffnen.

## A. So würde ich es bauen

**1. Wochenleiste.** Oben 7 Tage, heute hervorgehoben, ein Punkt unter Tagen mit Einträgen. Das Kalender-Symbol klappt den Monat auf und schiebt den Inhalt nach unten; Dreiecke wechseln den Monat, künftige Tage sind grau. Jahresansicht weglassen: Tipp auf den Monatsnamen zeigt die 12 Monate, das reicht.

**2. Ziel-Bildschirm.** Eine Skala von −1.000 bis +1.000, in der Mitte „dein Tagesbedarf“, darauf ein Band mit zwei Griffen. Drei Knöpfe (Abnehmen, Halten, Zunehmen) setzen das empfohlene Band. Darunter groß: „1.750 bis 2.050 kcal am Tag“. Der Hinweis erscheint unter der Skala, ohne Sperr-Fenster. Keine Zusage „x kg pro Woche“ (siehe C).

**3. Startseite, Kalorien.** Statt Ring eine „Tagesbahn“: waagerechter Streifen, der Sollbereich als Zone, ein Zeiger bei den gegessenen Kalorien. Weil man tagsüber fast immer noch drunter liegt, gibt es für heute nur drei Zustände:
- unterwegs (neutral): „Noch 620 bis 920 kcal bis in deinen Bereich“
- im Bereich: „Du bist drin. Bis zur Obergrenze noch 180 kcal“
- darüber: „240 kcal über deinem Bereich“

„Darunter“ und „weit darunter“ gibt es erst für abgeschlossene Tage, also ab dem nächsten Morgen.

**4. Nährstoffe.** Zweite Karte „Eiweiß, Kohlenhydrate, Fett – zur Orientierung“. Drei dünne Balken mit Gramm und Anteil in Prozent, alle in einer ruhigen Farbe, kein Haken, kein Ziel.

**5. Heute eingetragen.** Zuerst „+ Mahlzeit eintragen“, dann die Liste mit Bild, Name und klein rechts die kcal.

**6. Mahlzeiten als Verbund.** Oben fest ein Streifen „Heute noch 620 bis 920 kcal“. Darunter Reiter nach Tageszeit (die Uhrzeit wählt vor), darin zwei Blöcke: „Passt noch in deinen Tag“ und „Zuletzt gegessen“. Jede Zeile zeigt kcal; beim Tippen läuft der Streifen sichtbar herunter. Ist der Bereich erreicht, steht dort neutral „Dein Bereich für heute ist erreicht“; Eintragen bleibt möglich.

**7. Fortschritt.** Reihenfolge: Woche, Monat, Zahlen.
- Woche: 7 Säulen, dahinter der Sollbereich als durchgehendes Band. Das ist „Ziel gegen tatsächlich“ und „Wochenbilanz“ in einem Bild; darunter: „Wochenschnitt 1.910 kcal, im Bereich“. Der laufende Tag ist nur umrandet.
- Monat: Farbfelder, aber anders als gewünscht (siehe B); Tage ohne Eintrag bleiben leer.
- Zahlen: Tage im Bereich, Wochenschnitt, eingetragene Tage.

**8. Profil, meine Reihenfolge.** Ziel und Sollbereich, Meine Angaben, Erinnerungen, Darstellung und Einheiten, Export und Sicherung, Hilfe und Fragen, Datenschutz und Rechtliches, ganz unten abgesetzt Alles löschen. Begründung: oben, was man oft braucht, unten, was Schaden anrichten kann.

## B. Ehrliche Kritik

- **Acht Farbstufen sind zu viele und gehen in die falsche Richtung.** Eine Reihe von Grün bis Rot unterscheidet „zu wenig“ nicht von „zu viel“. Mein Vorschlag: 5 Stufen, im Bereich grün, darunter blau, darüber orange, kein Rot. Dazu immer ein Zeichen (Punkt, Pfeil hoch, Pfeil runter). Grund: etwa 8 % der Männer europäischer Herkunft sehen Rot und Grün schlecht [9]. Rot heißt bei Essen „versagt“; in einer Klinik-Befragung sagten 73 % der Nutzer einer Zähl-App, sie habe zu ihrer Essstörung beigetragen [10]. Die Studienlage ist gemischt.
- **„Dunkelgrün = enger Korridor“ täuscht Genauigkeit vor.** Foto-Schätzung und Bedarfsformel sind ungenau. Ehrlicher ist der Wochenschnitt.
- **Minus 1.000 frei einstellbar passt nicht zu den Schutzregeln.** Inzwischen entschieden: Die Untergrenze ist hart, zu wenig lässt sich nicht einstellen. Offen bleibt mein Rat, bei Untergewicht keinen Abnehm-Bereich anzubieten. „Aus medizinischen Gründen“ klingt nach ärztlichem Rat; Apple prüft Gesundheits-Apps mit möglichen Fehlangaben strenger (Richtlinie 1.4.1, nur über Entwickler-Zitate belegt [11]). Besser: „außerhalb dessen, was Fachgesellschaften ohne ärztliche Begleitung empfehlen“.
- **Bezug: fester Tagesbedarf aus den Angaben.** Inzwischen entschieden: Bewegung wird nur zusätzlich erfasst und verändert das Tagesziel nicht. Das stützt die Quelle: Armbänder lagen beim Kalorienverbrauch im besten Fall 27 %, im schlechtesten 93 % daneben [8]. Ein Ziel, das sich täglich bewegt, verwirrt.
- **Kcal oder Prozent:** Intern in Prozent rechnen, dem Nutzer kcal zeigen. 500 kcal sind bei 1.500 kcal Bedarf ein Drittel, bei 3.000 ein Sechstel.
- **Wort „Energiebilanz“:** Die App kennt den Verbrauch nicht. Besser „Woche gegen Sollbereich“.

## C. Berechnung – was belegt ist

- **Grundumsatz:** Mifflin-St Jeor: 10 × kg + 6,25 × cm − 5 × Alter, plus 5 (Männer) oder minus 161 (Frauen); abgeleitet an 498 gesunden Erwachsenen [1]. Von vier verglichenen Formeln traf sie am häufigsten auf 10 % genau; bei Einzelnen bleiben Fehler [2].
- **Aktivität:** Tagesbedarf = Grundumsatz × Faktor. DGE: 1,4–1,5 nur sitzend, 1,6–1,7 sitzend mit etwas Gehen, 1,8–1,9 überwiegend gehend und stehend, plus 0,3 bei Sport an 4–5 Tagen [3]. FAO/WHO/UNU schneidet anders: 1,40–1,69, 1,70–1,99, 2,00–2,39 [4]. Die Faktoren 1,2 bis 1,9 vieler Apps habe ich nicht geprüft.
- **Abnehmen:** 500 oder 750 kcal Minus am Tag [5]; rund 600 kcal, 0,5–1 kg pro Woche [6]; 500–1.000 kcal [7]. Deutsche Leitlinie: 2014 etwa 500, Standard 500–800; Fassung 2024 laut Berichten 500–600, Wortlaut nicht geprüft [12].
- **Untergrenzen:** Verordnungen von 1.200–1.500 kcal (Frauen) und 1.500–1.800 kcal (Männer); unter 800 kcal nur ärztlich überwacht [5]. MyFitnessPal setzt mindestens 1.200 und 1.500 [13]. Widerspruch: Ältere NHLBI-Seiten nennen 1.000–1.200 und 1.200–1.600 [7].
- **Zunehmen:** etwa 10–20 % über Bedarf, 0,25–0,5 % Körpergewicht pro Woche (für Kraftsportler) [14]. Eine zweite Übersicht sagt: der nötige Überschuss ist unbekannt [15].
- **Halten:** keine Leitlinienzahl gefunden.
- **kg pro Woche:** Die Faustregel „3.500 kcal = 1 Pfund“ überschätzt den Verlust [16].

### Vorschlag (meine Empfehlung, gestützt auf)

| Ziel | Vorschlag | Stütze |
|---|---|---|
| Halten | Bedarf −200 bis +200 | keine Quelle, Beispiel des Inhabers |
| Abnehmen | Bedarf −700 bis −400 | [5] [6] [12] |
| Zunehmen | Bedarf +5 % bis +15 %, in kcal gezeigt | [14] [19] |

Hinweis ab: Untergrenze tiefer als −750 [5], Obergrenze höher als +20 % [14]. Feste Sperre: Untergrenze unter 1.200 kcal (Frauen) oder 1.500 kcal (Männer) [5] [13]. Bei BMI unter 18,5 (Untergewicht laut WHO [17]) kein Abnehm-Bereich. Einzelheiten und Begründung im Abschnitt „Recherche Zielbereiche“.

## Recherche Zielbereiche

Nachtrag auf Wunsch des Inhabers. Wieder gilt: gelesen über die Web-Suche (Kurzfassungen, Hilfeseiten), Volltexte nicht geöffnet. „Nicht belegt“ heißt: Ich habe dazu keine Quelle gefunden.

### Was Fachquellen empfehlen

**Abnehmen**
- 500 oder 750 kcal Minus am Tag, oder feste Mengen von 1.200–1.500 kcal (Frauen) und 1.500–1.800 kcal (Männer); unter 800 kcal nur ärztlich überwacht [5].
- Rund 600 kcal Minus, 0,5–1 kg pro Woche [6]. CDC: etwa 1–2 Pfund pro Woche [31].
- 500–1.000 kcal Minus (ältere Leitlinien für Menschen mit Adipositas) [7] [23].
- Tempo als Anteil am Körpergewicht: 0,5–1 % pro Woche, um Muskeln zu halten [21]. Im Versuch mit Spitzensportlern nahm die Muskelmasse bei 0,7 % pro Woche sogar zu (+2,1 %), bei 1,4 % blieb sie gleich [20].
- Je mehr Körperfett, desto größer darf das Minus sein; bei schlanken Menschen schützt langsameres Abnehmen die Muskeln [18].
- DGE: eigene Zahl zum Defizit nicht belegt. Die deutsche Leitlinie steht in [12].

**Zunehmen (Muskelaufbau mit wenig Fett)**
- Etwa 10–20 % über Bedarf, Zunahme 0,25–0,5 % des Körpergewichts pro Woche; Fortgeschrittene am unteren Ende [14].
- Versuch über 8 Wochen mit 5 % gegen 15 % Überschuss: Der größere Überschuss brachte vor allem mehr Fett, nicht mehr Muskeldicke (nur 17 Teilnehmer) [19].
- Zu viel Zusatzenergie erhöht bei Sportlern das Körperfett [22]. Wie groß der Überschuss sein muss, ist wissenschaftlich offen [15].
- Eiweiß zum Aufbau: 1,4–2,0 g je kg Körpergewicht am Tag [24].
- Eine feste kcal-Zahl aus Aragon/Schoenfeld oder Slater: nicht belegt.

**Halten**
- Eine kcal-Spanne für „halten“: nicht belegt. Belegt ist nur die Definition über das Gewicht: Gewicht gilt als gehalten bei weniger als 3 % Veränderung [23].

### Wie es die großen Apps machen

| App | Tempo und Rechnung | Mindestkalorien |
|---|---|---|
| MyFitnessPal | fragt nach Tempo pro Woche und zieht ab oder schlägt auf [26]; Formel Mifflin-St Jeor nur von Nutzern genannt | 1.200 (Frauen), 1.500 (Männer) [13] |
| Yazio | Mifflin-St Jeor mal Aktivität; Standard ±0,5 kg pro Woche = etwa 375 kcal am Tag, 1 kg = 750 kcal [25] | nicht belegt |
| Lose It | Tempo 0,5–2 Pfund pro Woche, Rechnung aus dem Tagesbedarf [29] | 1.200 und 1.500 nur als Rat in einer Fremdquelle, nicht belegt |
| Cronometer | Tempo bis 2 Pfund (0,9 kg) pro Woche; freies Kalorienziel möglich [28] | keine feste Grenze gefunden; eine Ernährungsberaterin des Hauses rät: nie unter dem Grundumsatz [28] |
| MacroFactor | Tempo als Anteil am Körpergewicht pro Woche; empfohlen 0,25–1 % beim Abnehmen; beim Aufbau 0,24–0,38 % pro Woche (dann etwa 70–75 % Muskel) [27] | keine feste Grenze gefunden; rät, das Tempo zu senken [27] |
| Noom (zum Vergleich) | – | 1.200 (Frauen), 1.400 (Männer) [30] |
| Cal AI | Tempo-Regler in der Befragung: nicht eindeutig belegt | nicht belegt |

Auffällig: Yazio rechnet 0,5 kg mit 375 kcal, die übliche Faustregel käme auf etwa 500. Die Faustregel überschätzt ohnehin [16]. Deshalb keine kg-Zusage in der App.

### Vorschlag fester Standardwerte (meine Empfehlung)

**Tagesbedarf:** Grundumsatz nach Mifflin-St Jeor [1] mal Aktivitätsfaktor der DGE [3]. Eingaben: Geschlecht, Alter, Größe, Gewicht, Alltag in drei Stufen (1,4 / 1,6 / 1,8), dazu die Frage nach regelmäßigem Sport (plus 0,3). Ergebnis auf 50 kcal runden (Rundung: meine Empfehlung).

| Ziel | Standard-Bereich um den Tagesbedarf | In Quellen so angegeben | Stütze |
|---|---|---|---|
| Halten | −200 bis +200 kcal | Gewicht ±3 % | kcal nicht belegt; [23] |
| Abnehmen | −700 bis −400 kcal | 0,5–1 % Körpergewicht oder 0,5–1 kg pro Woche | [5] [6] [20] [21] |
| Zunehmen | +5 % bis +15 % (bei 2.500 kcal: +125 bis +375) | 0,25–0,5 % Körpergewicht pro Woche | [14] [19] [27] |

Beim Zunehmen gehe ich bewusst unter die 10–20 % aus [14], weil „möglichst ohne Fett“ gewünscht ist [19] [22].

**Grenzen**
- Harte Untergrenze: 1.200 kcal (Frauen), 1.500 kcal (Männer) [5] [13]. Zusätzlich nie mehr als 1.000 kcal unter Bedarf [7].
- Hinweis (einstellbar bleibt es): Untergrenze tiefer als −750 [5] oder unter dem Grundumsatz [28].
- Harte Obergrenze: +1.000 kcal über Bedarf. Dafür gibt es keine Quelle, das ist der Rahmen des Inhabers. Hinweis ab mehr als +20 % [14].
- Bei BMI unter 18,5 kein Abnehm-Bereich [17].

### „Ziel neu berechnen“ im Profil

Aufbau: Profil, „Ziel und Sollbereich“, dort der Knopf „Ziel neu berechnen“. Ein Bildschirm mit sechs Feldern, vorausgefüllt mit den letzten Angaben. „Berechnen“ zeigt eine Ergebnis-Karte: Tagesbedarf, Sollbereich auf der Skala aus Punkt 2, aufklappbar „So wurde gerechnet“ mit Formel und Zahlen. Anpassen nur innerhalb der Grenzen, dann „Übernehmen“. Der neue Bereich gilt ab heute; vergangene Tage behalten im Fortschritt ihren alten Bereich. Die App erinnert an eine Neuberechnung, wenn sich das Gewicht um mehr als 3 % geändert hat (Schwelle angelehnt an [23], meine Empfehlung).

Gegen eine KI statt fester Formel spricht:
- Gleiche Eingaben müssen immer dasselbe Ergebnis geben. Eine KI kann schwanken.
- Die Formel ist eine Zeile, geprüft an 498 Menschen [1] und in Yazio im Einsatz [25]. Eine KI rechnet nicht besser, nur schlechter nachprüfbar.
- Gewicht, Alter und Größe müssten das Gerät verlassen. Das widerspricht „Daten bleiben lokal“.
- Es bräuchte Netz und kostet je Anfrage.
- Apple verlangt bei Gesundheitswerten offengelegte Methoden (nur über Entwickler-Zitate belegt [11]). „So wurde gerechnet“ geht nur mit fester Formel.
- Die Schutzgrenzen müssten ohnehin als fester Code dahinterstehen.

Mein Rat: feste Formel. Die KI bleibt beim Foto.

## Quellen

1. Mifflin u. a., A new predictive equation for resting energy expenditure, Am J Clin Nutr 1990, https://pubmed.ncbi.nlm.nih.gov/2305711/ ; Formel nach MSD Manual, https://www.msdmanuals.com/professional/multimedia/clinical-calculator/mifflin-st-jeor-resting-energy-expenditure-ree
2. Frankenfield u. a., Comparison of predictive equations for resting metabolic rate, J Am Diet Assoc 2005, https://pure.psu.edu/en/publications/comparison-of-predictive-equations-for-resting-metabolic-rate-in-/
3. DGE/ÖGE-Referenzwerte, zitiert nach gesundheit.gv.at, https://www.gesundheit.gv.at/leben/ernaehrung/info/grundumsatz.html und Verbraucherzentrale NRW, https://www.verbraucherzentrale.nrw/node/102519 (Original der DGE nicht geprüft)
4. FAO/WHO/UNU, Human energy requirements (2001), https://www.fao.org/4/y5686e/y5686e07.htm
5. 2013 AHA/ACC/TOS Guideline for the Management of Overweight and Obesity in Adults, https://pubmed.ncbi.nlm.nih.gov/24222017/
6. NHS, Calorie counting, https://www.nhs.uk/better-health/lose-weight/calorie-counting/ ; Obesity treatment, https://www.nhs.uk/conditions/obesity/treatment
7. NHLBI, Clinical Guidelines on Overweight and Obesity in Adults (1998), https://www.ncbi.nlm.nih.gov/books/NBK2004/
8. Shcherbina u. a., J Pers Med 2017; Stanford Medicine, https://med.stanford.edu/news/all-news/2017/05/fitness-trackers-accurately-measure-heart-rate-but-not-calories-burned.html
9. Birch, Worldwide prevalence of red-green color deficiency, 2012, https://pubmed.ncbi.nlm.nih.gov/22472762/
10. Levinson u. a., My Fitness Pal calorie tracker usage in the eating disorders, 2017, https://pubmed.ncbi.nlm.nih.gov/28843591/
11. Apple, App Review Guidelines, https://developer.apple.com/app-store/review/guidelines/
12. DAG, S3-Leitlinie Adipositas, https://register.awmf.org/assets/guidelines/050-001l_S3_Praevention-Therapie-Adipositas_2024-10.pdf ; Berichte: https://www.ptaheute.de/aktuelles/2024/12/02/adipositas-leitlinie-was-hilft-zur-gewichtsabnahme (2024), https://www.pharmazeutische-zeitung.de/ausgabe-152016/abnehmen-aber-richtig/ (Fassung 2014)
13. MyFitnessPal, updated nutrition goals, https://support.myfitnesspal.com/hc/en-us/articles/360032626031-A-Message-about-MyFitnessPals-updated-nutrition-goals
14. Iraki u. a., Nutrition Recommendations for Bodybuilders in the Off-Season, Sports 2019, https://pubmed.ncbi.nlm.nih.gov/31247944/
15. Slater u. a., Is an Energy Surplus Required…, Front Nutr 2019, https://www.frontiersin.org/articles/10.3389/fnut.2019.00131/full
16. Hall u. a., Lancet 2011, https://pubmed.ncbi.nlm.nih.gov/21872751/
17. WHO, Nutrition Landscape Information System, https://www.who.int/data/nutrition/nlis/info/malnutrition-in-women
18. Aragon u. a., ISSN position stand: diets and body composition, 2017, https://pubmed.ncbi.nlm.nih.gov/28630601/
19. Helms u. a., Effect of Small and Large Energy Surpluses…, Sports Med Open 2023, https://pubmed.ncbi.nlm.nih.gov/37914977/
20. Garthe u. a., Effect of two different weight-loss rates…, Int J Sport Nutr Exerc Metab 2011, https://www.paulogentil.com/pdf/Effect%20of%20Two%20Different%20Weight-Loss%20Rates%20on%20Body%20Composition%20and%20Strength%20and%20Power-Related%20Performance%20in%20Elite%20Athletes.pdf
21. Helms, Aragon, Fitschen, Evidence-based recommendations for natural bodybuilding contest preparation, 2014, https://pubmed.ncbi.nlm.nih.gov/24864135/
22. Garthe u. a., Effect of nutritional intervention on body composition and performance in elite athletes, 2013, https://pubmed.ncbi.nlm.nih.gov/23679146/
23. ACSM Position Stand (Donnelly u. a. 2009), https://pubmed.ncbi.nlm.nih.gov/19127177/ ; ältere Fassung 2001, https://pubmed.ncbi.nlm.nih.gov/11740312/ ; Stevens u. a. 2006, https://www.nature.com/articles/0803175.pdf
24. Jäger u. a., ISSN Position Stand: protein and exercise, 2017, https://pubmed.ncbi.nlm.nih.gov/28642676/
25. Yazio, How does Yazio calculate my calorie goal, https://help.yazio.com/hc/en-us/articles/4410156873233-How-does-Yazio-calculate-my-calorie-goal
26. MyFitnessPal, How does MyFitnessPal calculate my initial goals, https://support.myfitnesspal.com/hc/en-us/articles/360032625391-How-does-MyFitnessPal-calculate-my-initial-goals
27. MacroFactor, https://help.macrofactorapp.com/en/articles/222-how-does-macrofactor-make-adjustments-for-a-weight-gain-or-weight-loss-goal ; https://macrofactor.com/bulking-calculator/ ; https://macrofactor.com/tips-low-calories/ ; https://macrofactor.com/wp-content/uploads/2025/11/MacroFactor-Fat-Loss-Handbook.pdf
28. Cronometer, https://cronometer.com/blog/weight-goal ; Forum, https://forums.cronometer.com/discussion/711/why-is-my-calorie-target-lower-than-my-bmr und https://forums.cronometer.com/discussion/comment/12404
29. Lose It, About Lose It!, https://loseit.zendesk.com/hc/en-us/articles/54516668028564-About-Lose-It ; Fremdquelle: https://www.comparably.com/companies/lose-i/faqs
30. Noom, Calorie Goals at Noom, https://www.noom.com/blog/in-the-news/calorie-goals-at-noom/
31. CDC, Steps for Losing Weight, https://www.cdc.gov/healthy-weight-growth/losing-weight
