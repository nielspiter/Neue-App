# GainPlate: Konkurrenz-Vergleich und Soll-Konzept-Entwurf

> Hinweis 30.12.2026: Die Probezeit ist inzwischen 7 Tage (App und Texte). Wo unten 14 Tage steht, ist der damalige Stand gemeint.

Stand 7.12.2026 (Zugang 2, Auftrag Niels 7.12. ca. 01:15 UTC, Ergänzung „Bestandteil × Anbieter“ vom 7.12.).
Geprüfter App-Stand: Zweig `claude/project-thread-rszyxa` (Code-Belege mit Dateipfad unter `Apps/GainPlate/`).
Dieses Dokument ist ein **Vorschlag**. `SOLL.md` bleibt unverändert, bis Niels Ja sagt.

## 0. Kurzfassung (für Niels)

- **Branchenführer ist Cal AI** (Leitbild seit 4.12.; 4,8 Sterne bei 378.620 Bewertungen in den USA, 4,7 bei 10.404 in
  Deutschland). Verglichen mit **MacroFactor** (bester Wochen-Abgleich, beste Noten), **Yazio** (Marktführer in
  Deutschland) und **MyFitnessPal** (größte App, Besitzer von Cal AI laut mehreren Quellen).
- **Funktionen haben wir fast alle** (eigene Zählung unten: GainPlate 96 %, MacroFactor 71 %, Yazio 60 %,
  MyFitnessPal 58 %, Cal AI 50 % von 24 Merkmalen). Der Vorsprung entscheidet sich nicht mehr an der Menge,
  sondern daran, ob das Vorhandene **genau, schnell und ruhig** wirkt. Das ist am iPhone noch nicht belegt.
- **Die größte Schwäche von Cal AI ist die Genauigkeit** (10 von 14 Videos, 52 kritische Bewertungen, eine
  Studie der US-Gesundheitsbehörde NIH: im Schnitt 345 kcal je Mahlzeit zu wenig). Gleich danach kommt **Ärger
  mit dem Abo** (71 kritische Bewertungen) und **„erst langer Fragebogen, dann geht nichts ohne Abo“** (54).
- **Unser wichtigster eigener Haken:** Auch bei GainPlate gibt es das Foto nur im Test oder mit Abo
  (`Sources/PremiumRules.swift`, Entscheidung Niels 30.11.). Das ist ehrlicher als Cal AI (alles andere bleibt
  gratis, 14 statt 3 Tage), trifft aber genau die Klage Nr. 3. Vorschlag zur Entscheidung: **ein echtes
  Probe-Foto vor dem Test** (Abschnitt 6, Punkt b1).
- **Acht wichtigste Änderungen** stehen in Abschnitt 7 („Soll-Konzept-Entwurf“), mit Aufwand.

## 1. Wer wird verglichen und warum

| Rolle | App | Warum diese | App Store (abgerufen 7.12.2026) |
| --- | --- | --- | --- |
| Branchenführer | **Cal AI** | Leitbild des Neuaufbaus (Niels 4.12.); „Foto und fertig“ wie wir; größte reine Foto-App | US 4,8 / 378.620; DE 4,7 / 10.404 |
| Konkurrent A | **MacroFactor** | Vorbild für den Wochen-Abgleich und den errechneten Bedarf; beste Bewertungen der Großen; seit 2025 auch Foto | US 4,8 / 24.966; DE 4,7 / 736 |
| Konkurrent B | **Yazio** | Marktführer in Deutschland, deutsche Marken und Sprache; Foto mit Pro | DE 4,6 / 452.134 |
| Konkurrent C | **MyFitnessPal** | Größte Lebensmittel-Liste und meistgenutzte App; Foto („Meal Scan“) mit Premium | US 4,7 / 2.401.617; DE 4,5 / 80.743 |

Nicht als eigene Spalte, aber als Hinweis genutzt: BULKR (deutsche Zunehm-App, `docs/branche/funktionen/GainPlate.md`
auf `cznay1`), SnapCalorie und Cronometer (in zwei Videos genauer als Cal AI), Lose It!.

## 2. Quellen und Vorgehen

| Quelle | Umfang | Hinweis |
| --- | --- | --- |
| YouTube-Videos, ausgewertet mit Gemini (Bild und Ton, je Aufruf **ein** Video, Minute als Beleg) | **59 versucht, 47 ausgewertet, 12 nicht abspielbar** (Fehler 403). 1 davon nicht gezählt (beschreibt offenbar ein anderes Produkt). Tokens: **1.828.191 ein, 59.279 aus (zusammen 1.887.470)** | Liste mit Länge und Art in Abschnitt 9. Zwei Videos über 20 Minuten (22:16, 24:12; Länge war vorher nicht sichtbar). 9 Videos mit Werbung oder Rabattcode, entsprechend vorsichtig gewertet |
| App-Store-Bewertungen (öffentlicher Bewertungs-Feed von Apple, neueste zuerst) | **3.266 Bewertungen**: Cal AI 679 (DE 179, US 500), MacroFactor 587, Yazio 1.000, MyFitnessPal 1.000 | Abgerufen 7.12.2026. Themen per Suchwörtern gezählt (DE und EN), nur kritische Bewertungen (1–3 Sterne) für Schwächen, gute (4–5) für Stärken. Grobe Zählung: eine Bewertung kann mehrere Themen haben; Namen der Schreiber wurden nicht verwendet |
| Studie NIH (vorgestellt NUTRITION 2026, noch nicht begutachtet) | 102 Mahlzeiten, 4 Apps | Berichte: Healio 4.8.2026, ScienceDaily 26.7.2026 (abgerufen über Suche 7.12.2026). Cal AI −345 kcal, MyFitnessPal −327, Lose It! −333 je Mahlzeit; Fett im Schnitt 30 g zu wenig |
| Vorhandene Unterlagen | `SOLL.md`, `docs/calai-test-2026-12-06b.md`, `docs/abgleich-z2.md`; auf `cznay1`: `docs/branche/funktionen/GainPlate.md`, `koordination/projektordner/gainplate/calai-video-auswertung.md` (Niels' Aufnahme), `…/bulkr-video-auswertung.md`, `…/macrofactor-funktionen-vollstaendig.md` | Erst gelesen, dann ergänzt; nichts neu erfunden, was dort schon steht |

Keine fremden Texte, Bilder oder Logos übernommen; alles in eigenen Worten. An Gemini gingen nur öffentliche
Video-Adressen und eine Frage ohne Personendaten.

## 3. Funktions-, Design- und Ablauf-Tabelle

Zeichen: ● vorhanden · ◐ teilweise oder nur mit Einschränkung · ○ fehlt. Beleg in Klammern
(Video-Kennung und Minute, „B“ = App-Store-Bewertungen, „N“ = Niels' Cal-AI-Aufnahme). GainPlate: Code-Beleg.

| Nr. | Merkmal | GainPlate heute (Code) | Cal AI | MacroFactor | Yazio | MyFitnessPal |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Foto → kcal und Eiweiß | ● `Views/MealResultView.swift` | ● | ● (HOXZ 00:55) | ● nur Pro (u9Sq 00:46) | ● nur Premium (SPq 00:11) |
| 2 | Bestandteile einzeln mit Gramm ändern | ● `Views/MealResultView.swift:828–871` | ● „Fix Results“ (VN6b 02:31) | ● (HOXZ 01:22) | ● (gz92 07:11) | ● abhaken (Mziv 01:02) |
| 3 | Frage nach Öl, Butter, Soße / Satz zum Foto | ● `MealResultView.swift:648`, Beschreibung zum Foto (APP.md Datenblatt) | ◐ nur über Korrektur | ● Text zum Foto (ZzzU 00:23) | ◐ Text-Korrektur (B2Il 01:26) | ○ |
| 4 | Eintragen per Text oder Sprache | ● `Sources/P1Speech.swift` (auf dem iPhone) | ● (VN6b 04:18) | ● | ◐ | ● nur Premium+ (oy3G 00:28) |
| 5 | Strichcode | ● `Sources/NewBarcodeLogic.swift` | ◐ in Europa unsicher (VN6b 03:52) | ● sehr schnell (4JB2 01:04) | ● | ◐ nur Premium (UUzg 02:54) |
| 6 | Nährwert-Etikett fotografieren | ● `Sources/P1Label.swift` | ● (VN6b 02:29) | ● (1LdP 03:05) | ○ nicht gezeigt | ○ nicht gezeigt |
| 7 | Lebensmittel-Suche mit deutschen Produkten | ◐ Open Food Facts + Grundlebensmittel (`Sources/GermanFoodSearch.swift`); amtliche Liste wartet auf Niels (D20) | ◐ US-lastig (N §4, B 44) | ◐ EU schwächer (HOXZ 04:45) | ● deutsche Marken (Ajw 03:56) | ● größte Liste (oy3G 00:15) |
| 8 | Eigene Rezepte und Gerichte | ● `Sources/OwnDish.swift` | ● (N §4) | ● (98z6 06:36) | ● | ● |
| 9 | „Wie gestern“, Favoriten, kopieren | ● `Sources/Favorites.swift`, `Sources/Z2EntryCopy.swift` | ● (xbV1 04:40) | ● (98z6 04:49) | ● | ● (e9K9 18:20) |
| 10 | Ziel passt sich wöchentlich am Gewicht an | ● `Sources/WeeklyCheck.swift` | ○ (VN6b 04:34) | ● (9 Videos) | ○ | ○ (_AZO 01:19) |
| 11 | Bedarf aus Essen und Gewicht errechnet | ● `Sources/Expenditure.swift` | ◐ Verbrauchs-Änderung (N §5) | ● (I3hc 04:38) | ○ | ○ |
| 12 | Gewicht als ruhige Trendlinie | ● `Sources/WeightWeekCurve.swift` | ◐ | ● (1LdP 05:15) | ◐ | ◐ |
| 13 | Eigener Weg und Sprache fürs Zunehmen | ● Ziele `Sources/GoalModes.swift`, „noch offen“ | ◐ wählbar, Ton Abnehmen (JexN 05:08) | ◐ wählbar (NIAi 00:23) | ◐ wählbar (eX2f 01:23) | ◐ |
| 14 | Hilfe beim Mehr-Essen (Ideen, Teller aufwerten) | ● `Sources/TodayIdeas.swift`, `MealResultView.swift` | ○ | ○ | ○ | ○ |
| 15 | Wochenplan mit Einkaufsliste | ● `Sources/WeekPlan.swift` | ○ (VN6b 02:30) | ○ | ● (gz92 12:40) | ● Premium+ |
| 16 | Serie und Abzeichen ohne Kauf und Strafe | ● `Sources/Z2Streak.swift` | ◐ Serien-Rettung wird verkauft | ● (z-Ex1 05:05) | ◐ Diamanten (B2Il 03:04) | ◐ |
| 17 | Widget, Uhr, Apple Health | ● `Widget/`, `Watch/`, `Sources/HealthSync.swift` (am iPhone ungeprüft) | ● (VN6b 01:27) | ◐ kein Health-Import (z-Ex1 09:46) | ● | ● |
| 18 | Ohne Konto, Daten nur auf dem iPhone | ● (APP.md Datenblatt) | ○ Konto, Werbepartner (N §6) | ◐ Konto, werbefrei (_AZO 01:48) | ◐ ohne Konto nutzbar (7Y92 02:08) | ○ (_AZO 01:58) |
| 19 | Grundnutzung ohne Abo | ◐ alles ohne KI gratis; Foto nur im Test/Abo (`PremiumRules.swift:8`) | ○ (B 54) | ○ (9 Videos) | ● | ● mit Werbung |
| 20 | Keine Werbung, keine Rabatt-Einblendungen | ● | ◐ Rabatt-Einblendungen (B 10) | ● (I3hc 06:21) | ○ (B 104 + 69) | ○ (B 65) |
| 21 | Schutz (ab 18, Essstörung, niedriges Gewicht) | ● `Sources/Protection.swift` | ○ | ◐ Kalorien-Untergrenze (qSay 03:31) | ◐ | ○ |
| 22 | Vollständig deutsch | ● (`scripts/check_strings.py`) | ◐ englische Reste (N §1–2) | ◐ neu | ● | ● |
| 23 | Umzug aufs neue iPhone | ● verschlüsselte Sicherung `Sources/Backup.swift` | ◐ Konto, Klagen (B 33) | ● | ◐ | ● |
| 24 | Ergebnis zeigt, dass es eine Schätzung ist | ● „ca.“ und Hinweis (`Shared/ApproxDisplay.swift`) | ○ genaue Zahl | ○ | ○ (u9Sq 01:24) | ○ |

**Abdeckung (● = 1, ◐ = ½, von 24):**

```mermaid
xychart-beta
    title "Abdeckung der 24 Merkmale in Prozent"
    x-axis ["GainPlate", "MacroFactor", "Yazio", "MyFitnessPal", "Cal AI"]
    y-axis "Prozent" 0 --> 100
    bar [96, 71, 60, 58, 50]
```

| App | Abdeckung |
| --- | --- |
| GainPlate | `███████████████████░` 96 % (22 ● + 2 ◐) |
| MacroFactor | `██████████████░░░░░░` 71 % |
| Yazio | `████████████░░░░░░░░` 60 % |
| MyFitnessPal | `████████████░░░░░░░░` 58 % |
| Cal AI | `██████████░░░░░░░░░░` 50 % |

Vorsicht beim Lesen: Die Liste ist auf unsere Zielgruppe zugeschnitten (Zunehmen, Schutz, Privatsphäre).
„Vorhanden“ heißt bei GainPlate „im Code und erreichbar“, nicht „am iPhone geprüft“. Die eigene Cal-AI-Zählung
(`docs/calai-test-2026-12-06b.md`) kommt auf 94 % der 86 Cal-AI-Funktionen.

### Ablauf im Vergleich (wie ein Eintrag entsteht)

| Schritt | Cal AI | MacroFactor | Yazio | MyFitnessPal | GainPlate heute |
| --- | --- | --- | --- | --- | --- |
| Erster Start | ca. 17 Fragen, Konto, dann Bezahlseite (JexN 01:12–08:40) | Fragen inkl. Körperfett und Training (1LdP 01:03) | Bezahlseite schon vor der Anmeldung, schließbar (eX2f 01:48) | Konto, dann Premium-Angebot (e9K9 01:25) | Fragebogen ab 18, Plan, dann ruhige Bezahlseite (`Sources/Recipe.swift:21–22`), kein Konto |
| Foto bis Zahl | ca. 4 Tipper (JexN 10:16–10:45), Analyse in Stufen (Zoir 01:05) | Foto oder Satz, Zerlegung in Zutaten (HOXZ 01:22) | Foto, Zahl, Korrektur per Text (B2Il 00:30–01:33) | Kamera schwenken, Zutaten abhaken, „Log“ (Mziv 00:57–01:06) | Foto läuft im Hintergrund weiter (`Sources/PendingMeals.swift`); im Simulator 20–29 s bis ins Tagebuch (SOLL.md, A16) |
| Ergebnis | eine genaue Zahl, Gesundheitswert, „Fix Results“ | Zutaten mit kcal, vor dem Speichern änderbar (NIAi 01:31) | genaue Zahl, Gramm änderbar | genaue Zahl, Liste | Zahl mit „ca.“, Fett-Frage, Bestandteile, „Teller aufwerten“ |
| Danach | Startseite zieht ab („übrig“) | Wochen-Check-in passt Ziel an | Tagebuch, Pro-Banner (Wz6T 01:10) | Tagebuch, Werbung (ZxLj 00:27) | „noch offen“, Ideen, Wochen-Abgleich |

## 4. Bestandteil × Anbieter (Ergänzung Niels 7.12.)

Merkmale: **K** Klarheit im Ablauf · **O** Orientierung · **E** Einfachheit der Bedienung · **T** Tempo, wenige Schritte ·
**G** Genauigkeit, Zuverlässigkeit · **U** Umfang, Anpassbarkeit · **D** Design, Optik · **S** Spaß in der Interaktion
(Animation, Rückmeldung, Belohnung). „+“ Stärke, „−“ Schwäche, Zahl = Anzahl unabhängiger Belege
(Videos; „B“ = kritische bzw. gute App-Store-Bewertungen). Beispiele für Belege in Klammern.

### 4.1 Tabelle

| Bestandteil | Cal AI | MacroFactor | Yazio | MyFitnessPal | GainPlate heute |
| --- | --- | --- | --- | --- | --- |
| **Foto / Scan** | +T +E 8 Videos, B 72 gute „einfach/schnell“ (JexN 11:06, xbV1 02:36); +S Analyse in Stufen 1 (Zoir 01:05); **−G 10 von 14 Videos, B 52, NIH −345 kcal** (mP7j 04:18 Karotten halb so viel; YgYe 07:04 Keks 200 statt 820) | +G Zerlegung inkl. Öl 3 (HOXZ 01:47, FTtu 00:43, ZzzU 00:09–00:40); −G vereinzelt 2 | +G einzelne Lebensmittel 2 (u9Sq 01:44); −G Mischgerichte 3 (u9Sq 02:58 Skyr als Joghurt, 809 statt 360 kcal); −U nur Pro 2 | **−G stark 3** (Mziv 01:28 über 50 % zu wenig; 4wi7 00:48 letzter Platz); −U nur Premium 2; +T Kamera schwenken 1 | Fett-Frage, Satz zum Foto, bis 4 Fotos (Schalter), Tiefensensor (Test), Hintergrund-Auswertung; Genauigkeit und Tempo am iPhone **nicht belegt** (G-15 offen) |
| **Ergebnis / Eintrag-Detail** | +E Korrigieren mit „Fix Results“ 6 (VN6b 02:31, Smw4 00:19); −G Scheingenauigkeit 1 (LdIR 01:50 „Illusion von Präzision“) | +E +U vor dem Speichern änderbar 2 (NIAi 01:31); +K kein Rot, kein Tadel 4 | +E Gramm oder Text 2 (B2Il 00:48) | +E abhaken 2; −G erkennt Zutaten, die nicht da sind 1 (Mziv 02:25) | Bestandteile mit Gramm, „ca.“-Hinweis, Herkunft je Wert, „Teller aufwerten“ (`MealResultView.swift`) |
| **Einstieg / Fragebogen** | −K lang (ca. 17 Fragen) und Abnehm-Ton 2 (JexN 01:12–06:18, 05:08); −G Bedarf zu niedrig für Sportler 1 (mP7j 02:41: 2.574 statt ca. 3.300 kcal); −K **„erst Fragebogen, dann Abo“ B 54**; +O Tempo-Schieber zeigt sofort Datum und kcal (N §1) | +U viele Angaben, drei Steuer-Arten 3 (1LdP 05:58, I3hc 03:54); −E Lernkurve 2 (NIAi 02:39) | +E Ziel „Muskeln aufbauen“ 3; −K Bezahlseite vor Anmeldung 1 (eX2f 01:48) | −G Makro-Vorschläge schlecht 1 (e9K9 03:56) | Ab 18, Schutzfragen, Plan mit „ca.“, kein Konto; 5 Fragebogen-Seiten fehlen noch (Kern, `docs/abgleich-z2.md`) |
| **Persönliche Einstellungen / Ziele** | −U Eiweiß ändern passt Rest nicht an 1 (VN6b 03:34); −U Training und Körperbau fehlen 1 (mP7j 01:37) | **+G +U wöchentliche Anpassung 9 Videos** (I3hc 04:38, NIAi 00:30, _AZO 00:51), B 68 gute; −K Gewicht ändern umständlich 1 (z-Ex1 01:02) | −U Ziele nur in Prozent 1 (7Y92 05:27); Gramm nur Pro 1 | −U Gramm-Ziele nur Premium 2 (UUzg 03:05) | Wochen-Abgleich, Bedarf als Spanne, Ziel sperren, Halten, Pause, Trainingstage (`GoalModes.swift`) |
| **Heute-Seite** | +D +O aufgeräumt 4 (JexN 09:17, qaZh 00:36), B 9 gute | +D dunkel, Balken, anpassbar 2 (98z6 03:06); −D altbacken 1 (4JB2 06:22); −O anfangs überladen 1 (z-Ex1 00:52) | +D übersichtlich 3; **−K Pro-Banner und Angebote 3, B 104 Werbung + 69 Angebote** | −K Werbung 3 (e9K9 10:52), B 65; **−K Umbau nach Updates B 187** | Ring „noch offen“, Ideen (höchstens zwei), Mahlzeiten nach Uhrzeit (`Views/NewTodayView.swift`) |
| **Suche / Strichcode / Etikett** | −G Strichcode in Europa unsicher 1 (VN6b 03:52), B 44 | +T Strichcode sehr schnell 3 (4JB2 01:04); +G geprüfte Liste 3; +E Etikett-Foto 3; −G EU-Marken 1, B 37 | +G deutsche Marken 2 (Ajw 03:56, eX2f 10:40); −G falsche Nutzereinträge 2 (7Y92 10:53) | +U größte Liste 3; −G ungenaue Nutzereinträge 1; −U Strichcode nur Premium 2 | Open Food Facts, Etikett ohne KI, deutsche Grundlebensmittel zuerst; eigene Produkte zum Strichcode nur teilweise (SOLL G-A8) |
| **Verlauf / Fortschritt** | +O Wochen-Energie, Gewichtsverlauf (N §5); −U Gewichts-Wünsche offen 1 (LYFd 01:22) | +O Trendgewicht ohne Panik 2 (1LdP 05:15, NIAi 02:01); +U Grafiken 1; −G keine Prüfung bei Tippfehler (737 kg) 1 (z-Ex1 05:11) | +O einfach 1; −U Auswertungen nur Pro 2 | +T schnelles Wiedereintragen 1 | Trendlinie, Woche/Monat, Kalender, Körpermaße, Fortschrittsfotos (nur App-Ordner) |
| **Motivation / Rückmeldung** | +S Serien, Abzeichen 2 (VN6b 02:45) | **+K kein Druck 4** (1LdP 02:23, qSay 01:14, I3hc 01:24, _AZO 06:06); +S Serien-Animation 1; −Überforderung, Fixierung auf Zahlen 3 (3bL1 04:07, HOXZ 05:50, _AZO 08:21) | +S Diamanten, Challenges, Freunde 3 | +S Gemeinschaft 1 | Serie mit freundlicher Überbrückung, Abzeichen, Haptik (`Z2Streak.swift`, `Z2Haptics.swift`); im Schutzfall aus |
| **Profil / Daten / Konto** | −G Login, neues Handy, Daten weg B 33 + 53; −K Datenweitergabe an Werbepartner (N §6) | +G werbefrei, datenschutzfreundlich 2; −U keine Web-Fassung 2 | +E ohne Konto 1 (7Y92 02:08); −U offline eingeschränkt 1 | −G Datenschutzprobleme 1 (_AZO 01:58) | kein Konto, verschlüsselte Sicherung, Export, Arztbericht (`Backup.swift`, `DoctorReport.swift`) |
| **Bezahlseite / Abo** | **−K Abo-Ärger B 71** (Abbuchung trotz Kündigung), nur 3 Tage 4 Videos (JexN 08:41, VN6b 04:01); −K Rabatt-Einblendungen B 10 | −U keine Gratis-Stufe 9 Videos; −K 7 Tage zu kurz für den ersten Wochen-Abgleich 1 (_AZO 07:04) | +U günstig 3 (gz92 01:28); −K aufdringliche Angebote 3 | −U teuer 2 (NhRs 00:57), B 136; Funktionen hinter Bezahlschranke 2 | 14 Tage Test, Erinnerung vor Testende (Kern `PaywallView.swift:64`), alles ohne KI gratis, kein Wochenabo, Kündigen im Profil (`Views/NewProfileView.swift:586`) |

### 4.2 Folgerungen je Bestandteil für GainPlate

| Bestandteil | Folgerung (eine Linie: „ruhig, ehrlich, fürs Mehr-Essen“) |
| --- | --- |
| Foto / Scan | Hier gewinnt, wer **genau** ist. Messung G-15 mit dem endgültigen Modell fertigmachen; höchstens **eine** Rückfrage bei Verwechslungsgefahr („Skyr oder Joghurt?“, „mit Öl gebraten?“), weil Foto + kurzer Satz die Abweichung in einem Test stark senkt (r6SC 05:53, 09:54, 14:41). Tempo-Ziel: Zahl in höchstens 15 s am ältesten iPhone (Cal AI im Fremdtest ca. 14 s). |
| Ergebnis | Fett-Frage und Bestandteile sind Stärke; die Ergebnis-Seite nicht weiter füllen. „ca.“ beibehalten (Entscheidung Niels 2.12.); ein Satz „Fotos schätzen eher zu wenig, besonders Öl und Soße“ (NIH) passt zur Linie. |
| Einstieg | Kürzer als Cal AI bleiben; kein Abnehm-Ton; Tempo-Schieber zeigt Folge sofort, aber nur mit „ca.“ und ohne Datum-Versprechen. Vor dem Bezahlen ein echtes Ergebnis zeigen (Abschnitt 6, b1). |
| Ziele | MacroFactors Stärke haben wir; sichtbar machen, **wann** der erste Wochen-Abgleich kommt („in 9 Tagen, noch 2 Wiegungen“, Vorbild BULKR/MacroFactor). Weil der Abgleich mit den eingetragenen Werten rechnet, gleicht er eine gleichbleibende Foto-Abweichung von selbst aus; das in einem Satz erklären. |
| Heute | Ruhig wie Cal AI, ohne Banner, ohne Umbau nach Updates (MyFitnessPal B 187). Nichts Neues mehr auf „Heute“, bevor Niels die Seite am iPhone beurteilt hat. |
| Suche | Deutsche Grundwerte (D20, amtliche Liste) sind der Hebel gegen Cal AIs US-Liste; eigenes Produkt zum Strichcode fertig machen. |
| Verlauf | Plausibilitäts-Frage bei auffälligem Gewicht („74,0 oder 740?“), sonst nichts Neues. |
| Motivation | „Kein Druck“ ist bei MacroFactor die meistgelobte Eigenschaft (4 Videos); unsere Serie mit Überbrückung passt. Keine Tageswertung als Note (siehe 6c). |
| Profil / Daten | Unser stärkster Unterschied: kein Konto, nichts beim Anbieter. Sicherung aktiv anbieten (z. B. einmal im Monat ruhig erinnern), weil „Daten weg beim neuen Handy“ bei Cal AI häufig ist. |
| Bezahlseite | 14 Tage reichen für den ersten Wochen-Abgleich (MacroFactors 7 Tage nicht); das auf der Bezahlseite sagen. Nie Rabatt-Einblendungen, nie ein zweites Angebot nach „Nein“. Satz „Kein Konto, kein Tracking, keine Werbung“ (nach dem 11.12., wie in SOLL.md geplant). |

## 5. Schwächen des Branchenführers nach Häufigkeit

Grundlage: 14 auswertbare Videos mit Cal AI, 430 kritische Cal-AI-Bewertungen (von 679), NIH-Studie, Niels' Aufnahme.

```mermaid
xychart-beta
    title "Cal AI: kritische App-Store-Bewertungen je Thema (von 430)"
    x-axis ["Abo-Ärger", "Fragebogen dann Abo", "Fehler/Daten weg", "Werte falsch", "Liste/Strichcode", "Kundendienst", "Konto/Login", "Ziel passt nicht", "Sprache"]
    y-axis "Anzahl" 0 --> 80
    bar [71, 54, 53, 52, 44, 37, 33, 15, 13]
```

| Rang | Schwäche (Bestandteil, Merkmal) | Häufigkeit | Wer löst es besser | Vorschlag für GainPlate |
| --- | --- | --- | --- | --- |
| 1 | **Werte ungenau**, vor allem Mischgerichte, Öl, Soße, Portionsgröße (Foto, −G) | 10 von 14 Videos; B 52 (12 %); NIH −345 kcal je Mahlzeit; 3 Fremdtests mit gewogenem Essen (Zoir, mP7j, YgYe) | MacroFactor: zerlegt in Zutaten und nimmt einen Satz dazu (HOXZ 01:47, ZzzU 00:23); SnapCalorie und Cronometer in Tests vorn (Zoir 10:29, 4wi7 01:32) | Fett-Frage und Satz zum Foto behalten, eine gezielte Rückfrage, Messung G-15 abschließen, Hinweis „eher zu wenig“. Wochen-Abgleich als Sicherheitsnetz erklären |
| 2 | **Abo-Ärger**: 3 Tage Probe, Abbuchung trotz Kündigung, keine Erstattung (Bezahlseite, −K) | B 71 (17 %); 4 Videos nennen nur 3 Tage | Yazio (Basis gratis), MacroFactor (7 Tage, werbefrei) | Haben wir besser (14 Tage, Erinnerung). Zusätzlich Testende-Datum im Profil sichtbar und Kündigen in einem Tipp |
| 3 | **Erst langer Fragebogen, dann nichts ohne Abo** (Einstieg, −K) | B 54 (13 %); 1 Video zeigt den Ablauf (JexN 07:59–08:40); N §2 | Yazio und MyFitnessPal (Grundnutzung gratis), MyNetDiary ohne Konto (Nwn 08:44) | Trifft uns teilweise (Foto nur mit Test). Vorschlag b1: ein echtes Probe-Foto vor dem Test |
| 4 | **Technische Fehler, Login, Daten weg beim neuen Handy** (Profil/Daten, −G) | B 53 (12 %) + 33 (8 %); 3 Videos (LYFd 01:25, JexN 07:43, mP7j 00:54) | Yazio ohne Konto; MacroFactor stabil (wenige Klagen) | Kein Konto ist unser Vorteil; Sicherung aktiv anbieten; Stabilität vor neuen Funktionen |
| 5 | **US-Liste, US-Einheiten, englische Reste** (Suche, −G; Sprache, −K) | B 44 (10 %) + 13 (3 %); 1 Video (VN6b 03:52); N §1, §4 | Yazio (deutsche Marken, Ajw 03:56) | Deutsche Grundwerte (D20) freigeben, Gramm überall, Sprachprüfung beibehalten |
| 6 | Ziel passt nicht zum Aufbau, Abnehm-Ton (Einstieg/Ziele, −G) | 4 Videos (mP7j 02:41, VN6b 03:34, JexN 05:08, YgYe 13:36); B 15 | MacroFactor (Bedarf aus Daten, Fehler für sehr Schlanke behoben, NIAi 02:15) | Haben wir; Wochen-Abgleich sichtbarer machen |
| 7 | Kundendienst antwortet nicht (−K) | B 37 (9 %) | – | Hilfe-Seiten in der App (vorhanden), Antwort-Mail-Weg prüfen |

```mermaid
xychart-beta
    title "Cal AI: Schwächen in Videos (von 14)"
    x-axis ["Ungenau", "Fett/Soße versteckt", "Kein Gratis/3 Tage", "Ziel/Abnehm-Ton", "Bedienfehler", "Strichcode EU"]
    y-axis "Videos" 0 --> 14
    bar [10, 6, 4, 4, 3, 1]
```

Zum Vergleich (kritische Bewertungen): MacroFactor klagt am meisten über die Lebensmittel-Liste (19 %), Yazio über
Werbung (14 %) und Angebots-Einblendungen (9 %), MyFitnessPal über Umbau nach Updates (27 %) und teure
Grundfunktionen (20 %). Schnitt der neuesten Bewertungen: MacroFactor 3,83, Cal AI 2,68, MyFitnessPal 2,56,
Yazio 2,39 Sterne (neueste zuerst, daher deutlich unter der Gesamtnote).

## 6. Gemeinsame Stärken und unsere Umsetzung

Regel: gleiche Wirkung, leicht andere Form, immer in **unserer** Linie (ruhig, ehrlich, fürs Mehr-Essen, alles auf dem iPhone).

| Gemeinsame Stärke | Wer (Belege) | Unsere Form |
| --- | --- | --- |
| Eintrag in wenigen Tipps (T, E) | Cal AI (JexN 10:16, ca. 4 Tipps), MacroFactor (1LdP 02:08, NIAi 01:38), MyFitnessPal (e9K9 10:20), Yazio (Wz6T 01:26) | „Fotografieren und weiter“: Auswertung läuft im Hintergrund, Ergebnis-Karte auf „Heute“; Ziel 3 Tipps bis gespeichert |
| Ergebnis mit Zutatenliste zum Korrigieren (E, G) | alle vier | Bestandteile mit Gramm **plus** eine Zunehm-Zeile darunter („+200 kcal: Öl, Käse, Nüsse“), statt Gesundheitswert |
| Aufgeräumte Startseite mit Ring und Nährwerten (D, O) | Cal AI, Yazio, MyFitnessPal (je 3–4 Videos) | Ring zeigt „noch offen“, Kalorien und Eiweiß vorn, Fett und Kohlenhydrate dahinter; keine Banner |
| Strichcode und Etikett (T) | alle vier | vorhanden; deutsche Grundwerte zuerst |
| Kopieren, „Wie gestern“ (T) | Cal AI, MacroFactor, MyFitnessPal | „Oft gegessen“ mit einem Tipp, vorhanden |
| Ruhige Gewichtskurve, kein Tadel (K, O) | MacroFactor 4 Videos, Cal AI | Trendlinie, nie Rot, auch im Wochen-Abgleich |
| Serie und Belohnung (S) | Cal AI, Yazio, MacroFactor | Serie mit Überbrückung, kleine Haptik; nie verkauft, abschaltbar, im Schutzfall aus |
| Hell und dunkel (D) | Cal AI hell, MacroFactor und Yazio dunkel | folgt dem iPhone, eigene Akzentfarbe |
| Analyse-Rückmeldung in Stufen (S) | Cal AI (Zoir 01:05), weitere Foto-Apps | vorhanden (`Sources/Z2AnalysisSteps.swift`), ohne künstliches Warten |

## 7. Liste: vervollständigen, dazunehmen, weglassen, anders machen

Aufwand: S = bis 1 Tag, M = 2–5 Tage, L = mehr als eine Woche (geschätzt, ohne Mac nur über CI prüfbar).

### a) Noch zu vervollständigen

| Nr. | Punkt | Aufwand | Begründung |
| --- | --- | --- | --- |
| a1 | Genauigkeit mit dem endgültigen Modell messen (G-15), Eiweiß getrennt, Ergebnis in die Hilfe | M | Schwäche Nr. 1 des Branchenführers; ohne Messung kein Vorsprung |
| a2 | Tempo am ältesten iPhone messen (Ziel ≤ 15 s bis zur Zahl) | S | Cal AI wird überall für Tempo gelobt (8 Videos) |
| a3 | Neue Oberfläche und Stufe 2 auch für den App Store prüfen (ab Werk nur TestFlight an, `Sources/NewSurface.swift:5`) | M | sonst sieht der Kunde die ältere Oberfläche |
| a4 | Eigenes Produkt zum Strichcode speichern (G-A8) | S | Strichcode-Klagen (Cal AI B 44, MacroFactor B 37) |
| a5 | Deutsche Grundwerte (D20, amtliche Liste) – wartet auf Niels | M | stärkster Unterschied zu Cal AIs US-Liste |
| a6 | Fehlende Fragebogen-Seiten im Kern (laut `docs/abgleich-z2.md`) nur übernehmen, wenn sie den Einstieg nicht verlängern | S | Cal AIs langer Fragebogen wird beklagt |

### b) Dazunehmen

| Nr. | Punkt | Aufwand | Begründung |
| --- | --- | --- | --- |
| b1 | **Ein echtes Probe-Foto vor dem Test** (nur 1, auf dem iPhone gezählt) – **Entscheidung Niels nötig** (heute: keine Gratis-Fotos, 30.11.) | S | Klage Nr. 3 (B 54); Kosten je Foto gering (`koordination/projektordner/gainplate/kosten-je-foto.md` auf cznay1) |
| b2 | Höchstens eine Rückfrage bei Verwechslung („Skyr oder Joghurt?“) | M | Yazio-Test: 809 statt 360 kcal wegen Skyr/Joghurt (u9Sq 02:58); Rückfragen senken Abweichung (r6SC, 6sDK 02:30) |
| b3 | Zähler bis zum ersten Wochen-Abgleich („in 9 Tagen, noch 2 Wiegungen“) | S | MacroFactor-Stärke (9 Videos), BULKR zeigt es so; 14-Tage-Test reicht dafür |
| b4 | Plausibilitäts-Frage bei auffälligem Gewicht | S | MacroFactor-Schwäche (z-Ex1 05:11) |
| b5 | Ruhige monatliche Erinnerung „Sicherung anlegen?“ (abschaltbar, nie im Schutzfall drängend) | S | Cal AI: Daten weg beim neuen Handy (B 33 + 53) |
| b6 | Satz in der Hilfe: „Fotos schätzen eher zu wenig – der Wochen-Abgleich gleicht das aus“ | S | NIH-Studie; keine Gesundheitsaussage, nur Rechenweg |

### c) Weglassen

| Nr. | Punkt | Aufwand | Begründung |
| --- | --- | --- | --- |
| c1 | **Tageswertung 1–10** (`Sources/NewDayScore.swift`, GP-0118) und Gesundheitswert je Mahlzeit (`Sources/Z2MealScore.swift`) – **Niels fragen** | S | widerspricht SOLL.md Zeile „kein Tagesscore (wertet Essen, passt nicht zu ‚ohne Druck‘)“; „kein Druck“ ist die meistgelobte MacroFactor-Eigenschaft; Cal AIs Wert wird in Bewertungen als willkürlich kritisiert |
| c2 | Verbrannte Kalorien aufs Ziel rechnen (bleibt aus) | – | verleitet zum Mehressen bzw. überschätzt (xbV1 04:15, e9K9 07:38) |
| c3 | Freunde, Gruppen, Empfehlungscodes | – | brauchen Konto und Server; widerspricht „nur lokal“ |
| c4 | Rabatt-Einblendungen, Angebot nach „Nein“, Wochenabo | – | Yazio B 69, Cal AI B 10; ehrliche Bezahlseite |
| c5 | Fasten, große Mikronährstoff-Listen | – | falsche Richtung bzw. Ballast für die Zielgruppe |
| c6 | Neue Funktionen auf „Heute“ ohne Niels' Urteil am iPhone | – | MyFitnessPal: Umbau nach Updates ist Klage Nr. 1 (B 187) |

### d) Anders machen

| Nr. | Punkt | Aufwand | Begründung |
| --- | --- | --- | --- |
| d1 | Bezahlseite erst nach einem echten Ergebnis (mit b1) statt direkt nach dem Plan (`Recipe.swift:21`, `.planThenMain`) | S (mit Kern-Einstieg) | Klage Nr. 3; „Wert zuerst“ |
| d2 | Bezahlseite nennt: 14 Tage reichen für den ersten Wochen-Abgleich; kein Konto, kein Tracking, keine Werbung (nach dem 11.12.) | S | Unterschied zu Cal AI (3 Tage) und MacroFactor (7 Tage, _AZO 07:04) |
| d3 | Testende-Datum im Profil sichtbar, Kündigen in einem Tipp | S | Abo-Ärger Nr. 2 (B 71) |
| d4 | Ergebnis: Gesundheitswert durch die Zunehm-Zeile „so wird mehr daraus“ ersetzen (mit c1) | S | eine Linie statt Flickenteppich |

Regeln eingehalten: alles bleibt auf dem iPhone (b1 zählt nur lokal), Schutzfall greift überall (b3, b5 im Schutzfall
ohne Zahlen und ohne Drängen), ehrliche Bezahlseite (c4, d2, d3), keine Gesundheitsversprechen (b6 ist nur
Rechenweg), Abnehmen bleibt aus (kein Punkt hier braucht es).

## 8. Soll-Konzept-Entwurf (Vorschlag, nicht in SOLL.md)

**Ein Satz:** GainPlate ist die ruhige Foto-App für Erwachsene, die mehr essen wollen: Foto, ehrliche Zahl mit
„ca.“, sofort sehen, was heute noch offen ist und womit man es am leichtesten füllt – ohne Konto, ohne Werbung,
ohne Druck.

**Kern (bleibt, wird nur besser, nicht größer):**
1. Foto → Zahl mit „ca.“ in ≤ 15 s, Fett-Frage, höchstens eine Rückfrage, Bestandteile mit Gramm (a1, a2, b2).
2. „Noch offen“ statt „übrig“, Ideen zum Auffüllen, Teller aufwerten (vorhanden).
3. Wochen-Abgleich mit sichtbarem Zähler und Bedarf als Spanne (b3).
4. Ohne Foto: Text, Sprache, Strichcode, Etikett, deutsche Grundwerte (a4, a5).

**Vertrauen (unser Unterschied zum Branchenführer):**
5. Gemessene Genauigkeit in der Hilfe, Satz „eher zu wenig“ (a1, b6).
6. Ein echtes Ergebnis vor dem Bezahlen, 14 Tage Test, Erinnerung, Kündigen in einem Tipp, keine Rabatt-Tricks (b1, d1–d3).
7. Kein Konto, Sicherung aktiv angeboten (b5).
8. Schutz überall; keine Note für Essen (c1, d4).

**Bewusst nicht:** Freunde und Gruppen, Fasten, Werbung, Tageswertung als Note, verbrannte Kalorien aufs Ziel,
Abnehmen (bis Niels und eine Fachperson zustimmen).

```mermaid
flowchart LR
    A[Fragebogen kurz, ab 18] --> B[Plan mit ca.]
    B --> C[Probe-Foto: echtes Ergebnis]
    C --> D[Bezahlseite: 14 Tage, kein Konto]
    D --> E[Heute: noch offen]
    E --> F[Foto / Text / Strichcode]
    F --> G[Ergebnis: ca., Fett-Frage, aufwerten]
    G --> E
    E --> H[Wochen-Abgleich mit Zähler]
    H --> E
```

## 9. Belege: ausgewertete Videos

Adresse jeweils `https://www.youtube.com/watch?v=<Kennung>`. Kürzel im Text = erste vier Zeichen der Kennung.
Alle Minuten stammen aus der Gemini-Auswertung (Bild und Ton); Unlesbares hat Gemini als „unlesbar“ markiert.

| Kennung | Thema | Länge | Art | Wichtigste Belege |
| --- | --- | --- | --- | --- |
| JexNeeekYr8 | Cal AI | 13:53 | Erfahrung | Fragebogen 01:12–06:18; Bezahlseite nach Konto 07:59–08:40; 3 Tage 08:41; Abnehm-Ton 05:08; 4 Tipps 10:16–10:45 |
| mP7jAL4cJtI | Cal AI | 06:05 | Test (Ernährungscoach) | Karotten 100 statt 231 kcal 04:10–04:18; Erhalt 2.574 statt ca. 3.300 kcal 02:41 |
| xbV1vDjS2Ws | Cal AI | 05:53 | Erfahrung, nicht gesponsert | Öl unsichtbar 01:36; Zutaten korrigierbar 02:23; verbrannte kcal verleiten 04:15 |
| VN6bEZHp2vU | Cal AI, MacroFactor | 05:24 | Test/Vergleich | Couscous als Hafer 00:46; nur 3 Tage 04:01; Strichcode EU 03:52; Eiweißziel 03:34; MacroFactor für Anpassung 04:34 |
| YgYeRZqiY5Y | Cal AI | 22:16 | gesponsert von Cal AI (13:15) | Keks 200 statt 820 kcal 07:04; Teller 600 statt 620 08:37; Pizza 285 statt 480 10:24 |
| ZoirXvRf9yc | 4 Foto-Apps | 14:56 | Vergleich mit gewogenem Essen | Cal AI 395 statt 125 kcal 01:24; Chili 250 statt 320 04:43; SnapCalorie am genauesten 10:29 |
| NTsskM-Jd2A, Smw49EoRPW0 | Cal AI vs. SnapCalorie | 00:53, 00:25 | Kurztests | gleiche Messung wie oben (00:29; 00:03) |
| LYFdYdouO9Y | Cal AI | 01:46 | Review | Abweichungen 01:03; Bedienfehler 01:25 |
| UE95xW4vLi4 | Cal AI | 01:17 | Review | Portion und Soße 00:35–00:48 |
| qaZhot5qzQQ | Cal AI | 01:34 | Übersicht | aufgeräumt 00:36; Premium 01:07 |
| pq4j0w4-hPs, DIy4EE8Qe5Q | Cal AI | 00:33, 01:00 | Kurz-Anleitung, Werbefolien | geringer Wert |
| 1LdpuG2M90w | MacroFactor | 08:22 | Langzeit-Erfahrung, Partnercode | kein Tadel 02:23–02:44; Etikett 03:05; Trend 05:15; zum Zunehmen genutzt 01:34 |
| 3bL1wuTS-KM | MacroFactor | 06:55 | Review | Gefahr der Fixierung 04:07; 89 $/Jahr 06:07 |
| 4JB2G43pUjo | MacroFactor | 12:05 | Review | Strichcode 01:04; geprüfte Liste 01:40; Oberfläche altbacken 06:22 |
| 98z6yKwSZNM | MacroFactor | 08:05 | Anleitung, nicht gesponsert | Kopieren 04:49; Preise 02:06–02:13 |
| FTtuedx-QFQ, ZzzUDdn7X-c | MacroFactor Foto | 01:00, 00:58 | gesponsert/Promo | Zerlegung inkl. Öl 00:43; Kiwi 47 statt 50, Pizza 389 statt 460 00:09–00:40 |
| HOXZakXtdG4 | MacroFactor | 06:12 | Review mit Code | Öl erkannt 01:47; keine Gratis-Stufe 04:37; EU-Marken 04:45 |
| I3hcypmnAYw | MacroFactor | 09:41 | Review mit Code | Verbrauch errechnet 04:38; werbefrei 06:21 |
| NIAioMBcIEI | MacroFactor | 03:11 | Review, Partner | vor dem Speichern änderbar 01:31; Fehler für Schlanke behoben 02:15 |
| _AZO5ikhoRY | MacroFactor | 09:32 | Review, nicht gesponsert | 7 Tage zu kurz 07:04; verzeiht Lücken 06:06; Fixierung 08:21 |
| qSayi6Dt3To | MacroFactor | 06:45 | Review | kein Druck 01:14; Untergrenze 03:31 |
| z-Ex1uSpXcc | MacroFactor | 10:53 | 2 Monate Test | Serie 05:05; Tippfehler 737 kg 05:11; kein Health-Import 09:46 |
| u9SqaTyF4So | Yazio Foto | 04:20 | Test, gesponsert | Nüsse 141 statt 138 kcal 02:07; Skyr-Schale 360 statt 809 kcal 02:35–03:28 |
| B2IlVOaym6I | Yazio | 04:18 | 7 Tage Test | Borschtsch ohne Fleisch 01:08; Diamanten 03:04 |
| AjwETEjei-I | Yazio | 07:22 | Test 2026 | Foto nur Pro 02:41; deutsche Einträge 03:56; Öl unbekannt 04:27 |
| 7Y92rTxvHcY | Yazio | 12:33 | Review | ohne Konto 02:08; Ziele nur in % 05:27; falscher Eintrag 10:53 |
| Wz6T5A-qzx0 | Yazio | 08:15 | Review | Pro-Banner 01:10; Rabatte 06:49 |
| eX2fUA7ckwk | Yazio | 13:42 | Erklärvideo | Bezahlseite vor Anmeldung 01:48; Eigenmarken 10:40 |
| gz92zS874So | Yazio | 24:12 | Erklärvideo, Affiliate | Einkaufsliste 12:40; Kündigen im App Store 22:44 |
| pnUP6caoslw | Yazio Pro | 05:43 | Bewertung | aufdringliche Abo-Werbung 01:10 |
| oy3G9MvsV8g | Yazio vs. MyFitnessPal | 01:25 | Vergleich | Foto/Sprache nur teuerster Tarif 00:28 |
| 6sDKtqPWr2M | ChatGPT vs. gewogen (Yazio) | (Gemini: 02:41, Minuten bis 12:05 – Länge unsicher) | Selbstversuch, gesponsert | KI schätzt Portionen zu klein 06:48, 10:33; Rückfragen 02:30 |
| MziVrfyEupA | MyFitnessPal Foto | 05:16 | Test mit gewogenem Essen | Kalorien über 50 % zu wenig 01:28; falsche Zutaten 02:25 |
| e9K9MmIjj4M | MyFitnessPal | 19:47 | Anleitung, nicht gesponsert | Bezahlseite nach Konto 01:25; Makro-Vorschläge schlecht 03:56; Werbung 10:52 |
| UUzgVB6u7bs | MyFitnessPal Tarife | 05:55 | Vergleich | Strichcode nur Premium 02:54 |
| SPq_fNlaMEY | MyFitnessPal Foto | 01:40 | Hersteller-Video | nur Premium 00:11 |
| 35Rmupu4NE0, NhRsXo_2B0k, ZxLjhKLC5Pw | MyFitnessPal Premium | 01:28, 01:25, 01:43 | Kurz-Reviews | Preis 19,99 $/Monat; Werbung gratis 00:27 |
| r6SCAaPAxm8 | KI-Chats vs. gewogen | 15:53 | Test | Satz zum Foto senkt Abweichung 05:53, 09:54; Tag −27 kcal 14:41 |
| LdIRxYSQNno | NIH-Studie erklärt | 11:58 | Fachvideo | −250 bis −345 kcal 03:15; Fett −30 g 00:39; „Illusion von Präzision“ 01:50 |
| _NwnG55LM0A | Bewertungs-Rangliste Juli 2026 | 09:00 | Auswertung (Anbieter einer Konkurrenz-App, vorsichtig) | Cal AI Monatsnote ca. 2 Sterne 05:21 |
| 4wi7YK9yLZA | 5 Foto-Scanner | 01:59 | Ranking, nicht bezahlt | MyFitnessPal letzter, Cronometer erster 00:48, 01:32 |
| vW3hSbNFLEU | „cal.ai“ Webseite | 02:12 | Übersicht | **nicht gezählt**: zeigt offenbar ein anderes Produkt |

Nicht abspielbar (12): 3mpXDcJuyjo, 5JdRQthSHys, 9AF9BnYfiAQ, KTYmWuczy4Q, iZcBCoy7upY, SEaj-5dFX1A, JfeWB2GPX8g,
LrHG9LSZepo, pWbZZ4zLl3o, 3uaUmfj-hCw, JaN1KV9dgvw, _wnFl4DyIoE.

### Grenzen dieser Auswertung

- Videos sind oft älter als die heutige App-Fassung; Gemini kann sich bei Minuten um einige Sekunden irren.
- Bewertungs-Themen sind mit Suchwörtern gezählt, nicht einzeln gelesen (Stichprobe von 45 Cal-AI-Kritiken
  von Hand geprüft: Themen passen). Mehrfachnennung möglich.
- Mehrere Web-Quellen stammen von Konkurrenz-Apps; Zahlen daraus sind nur Hinweis, nicht Beleg.
- GainPlate wurde nur am Code geprüft, nicht am iPhone.
