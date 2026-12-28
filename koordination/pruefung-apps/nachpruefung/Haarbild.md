# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext von App, Kern und Rezept gelesen. Vergleichsregel, gezeigte Stufen, Termine, Serien und Nachfrage-Text aus dem echten Quelltext unter Linux übersetzt und mit eigenen Zufallsreihen nachgerechnet. Kein iPhone, kein Mac, kein KI-Aufruf.

| Stand | Commit | Beleg |
|---|---|---|
| Vor dem Umbau („alt“) | `66c1a3a59` (30.11.) | Vergleichsstand |
| Funktionen berichtigt, 8 Sprachen | `32edeb6b3` (25.12.) | Commit-Text, `[skip ci]` |
| Letzter Stand mit grünen Tests laut Commit-Text | `ee606562d` (26.12.) | „63 Tests grün“, kein Lauf dazu bei GitHub |
| Heute | `a4577f34b60a96f170e47d3a9c09cd02f2082b10` | kein Lauf bei GitHub; alle Commits seit `ee606562d` ohne Angabe bestandener Tests; 66 Tests im Quelltext |

Pfade ohne Ordner liegen unter `Apps/Haarbild/Sources/` oder `Sources/Views/`. Eine Datei `koordination/pruefung-apps/Haarbild.md` mit älteren Funktionsaufgaben gibt es nicht; `design/Haarbild.md` (D1 bis D6) enthält nur Designaufgaben.

**Urteil: noch nicht bestanden.** Kein schwerer Mangel, keine Hauptfunktion verloren. Aber vier mittlere Mängel (N1 bis N4). Der wichtigste: Die App sagt zu leicht „lichter“ oder „dichter“, und seit dem Umbau leichter als vorher. Der heutige Stand hat keinen belegten Prüflauf.

## 1. Funktionen vorher und heute

| Funktion vor dem Umbau | Heute | Ergebnis, Beleg |
|---|---|---|
| Fotos von Ansatz, Oberkopf, Wirbel mit Vorlage und Regeln | da | bestanden, CaptureGuideSheet; fünf Regeln heute auf vier gekürzt |
| Hinweis „noch etwas früh“ unter zwei Wochen | da, zusätzlich im Ergebnis | bestanden, CaptureGuideSheet:31, HairResultView:241 |
| Freies Feld vor der Auswertung („Haar war nass“, „Sind das Schuppen?“) | weg; dafür nach dem Ergebnis „Nachfragen“ mit zwei Feldern | bewusst (Test `testCameraHasATemplateForEveryShotAndNoQuestionField`); klein, siehe K1 und K2 |
| Vergleich zweier Termine, Überblenden oder nebeneinander | da, mit verschiebbarer Naht statt Überblenden | bestanden, ComparePage, Naht; SOLL.md nennt noch „Überblenden“ |
| Veränderung nach dem Mittel aller Bereiche | jetzt nach dem stärksten einzelnen Bereich | echte örtliche Veränderung geht nicht mehr unter, dafür mehr Falschmeldungen, N1 |
| Kurve der Stufen | weg, dafür Fotobänder je Bereich | klein, ohne falsche Aussage |
| Fahrplan mit Halbjahres-Terminen | da, auf Heute und Verlauf | bestanden, HalfYear in Naht:604 |
| Behandlungen festhalten | da | bestanden, werden nicht an die KI gesendet |
| Älteres Foto übernehmen, Foto löschen, Check löschen, Korrektur | da | bestanden, Import sendet nichts |
| PDF für die Praxis | da | Funktion da, Fehler N3 |
| Pflege abhaken, Serie, Abzeichen, Erinnerungen, Takt 4/6/8 Wochen, Routine zurücksetzen | da | bestanden, CarePage, ProfileScreen, Reste K5 und K6 |
| Anzeige der erwarteten Skala im Profil (war nur Anzeige, nicht wählbar) | weg | klein, ohne Folgen |
| 3 Gratis-Checks, Verlauf, Vergleich und Bericht gratis | unverändert | bestanden |

**Tests:** 66 im Quelltext, `HaarbildTests` unverändert. `VerlaufTests` kam mit dem Umbau dazu. Entfallen sind drei Tests aus Zwischenständen (`testHaarfeldShowsMoreStrokesForDenserHair`, `testHaarfeldMarksOnlyTheChange`, `testDatesAreDoneOnlyWithARealCheck`): Die ersten beiden gehörten zu einer entfernten Zeichnung, den dritten decken heute `testHalfYearHasOneSlotPerDate` und `testMissedDatesAreNotOpenAnyMore` weitgehend ab. Keine Abschwächung der übrigen Tests gefunden.

## 2. Prüfpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| „dichter/lichter“ nur über der Unsicherheit und bei gleichen Bedingungen | **nicht bestanden** | N1, N2 |
| Stufen als Schätzung mit Spanne | teilweise | „ähnelt Stufe …“, Schätzung; Einzelwert möglich, K4 |
| Langsamer Rückgang wird richtig gezeigt | **nicht bestanden** | N3 |
| Alle Haartypen und Geschlechter | bestanden im Quelltext, Trefferquote ungemessen | Norwood, Ludwig oder „keine Skala“, Haartyp im Fragebogen |
| Warnzeichen führen zur Praxis, keine Diagnose | bestanden, Rest K2 | hair.ts:42 (rund, büschelweise, Rötung, Schuppen, Wunden, Pusteln, Narben, plötzlich); Pflichthinweis auf den Seiten nennt plötzlichen Ausfall, Rötung, Schmerzen |
| Minoxidil, Finasterid | bestanden | App, Datenschutzseite und Rezept nennen sie nirgends, das Rezept verbietet Mittel; darum nichts zu belegen |
| Keine Heilsversprechen | bestanden | Massage steht als „nicht belegt“ |
| Bau ohne KI-Adresse | bestanden | Beispiel-Ergebnis nur `#if DEBUG` (Recipe); im Release „noch nicht eingerichtet“, Versuch zählt nicht. Hinweis in `Config/Base.xcconfig` dazu ist veraltet |
| Eingetippter Text erreicht die KI | bestanden bis 280 Zeichen, sonst K1 | SheetParts:73, index.ts `correctionText`; `correction.test.ts` 4 von 4 grün |
| Zustimmung vor dem Senden, keine Behandlungen, keine früheren Werte | bestanden | DataSheetTests; Rest K7 |
| Vermittler speichert nichts, Anbieter `store: false` | bestanden im Quelltext | openai.ts |
| `PrivacyInfo.xcprivacy` | **nicht bestanden** | N4 |
| Erinnerungen, Uhrzeit, Mitternacht, Zeitumstellung | bestanden | nachgerechnet über den 28.03.2027: jeden Abend 21 Uhr; Rest K5, K6 |
| Ab 18 | teilweise | nur Geburtsjahr, K8 |
| Acht Sprachen | bestanden | `check_strings.py` ohne Fehler, auch Kameratext und Widget; keine Bauaufgabe |
| Rezept auf dem Sammelzweig | bestanden | `hair.ts` und `index.ts` dort gleich |

## 3. Mittlere Mängel

### N1, mittel: „lichter“ und „dichter“ ohne sicheren Grund (durch den Umbau verstärkt)
- **Häufigkeit:** betrifft jeden Check ab dem zweiten.
- **Ablauf A, Streuung:** Haar unverändert, drei Bereiche fotografiert. Die KI gibt ganze Zahlen von 1 bis 10. Ab zwei Punkten Unterschied in nur einem Bereich steht „etwas lichter“ in der Überschrift. Gerechnet mit 20.000 Reihen je Zeile, echter Quelltext:

| Angenommene Streuung je Foto (je Bereich / gemeinsames Licht) | Falsch je Vergleich, heute | Falsch je Vergleich, alte Regel (Mittel) | Mindestens einmal falsch in 6 Vergleichen, heute |
|---|---|---|---|
| 0,5 / 0 | 14,2 % | 0,1 % | 53 % |
| 0,5 / 0,5 | 33,7 % | 7,3 % | 88 % |
| 0,75 / 0,5 | 56,2 % | 11,9 % | 98 % |
| 0,5 / 0,5, nur Ansatz | 15,3 % | 15,3 % | 56 % |

  Die Streuung ist **angenommen**. Gemessen ist nur: dasselbe Foto dreimal ausgewertet ergab bis 19 % Abweichung, etwa eine Stufe (`docs/qualitaet/ki/hair.md`, 29.11.). Neue Fotos an anderen Tagen streuen eher mehr. Die alte Regel ist keine Lösung: Sie übersah echten Verlust in einem einzelnen Bereich.
- **Ablauf B, unsichere Bedingungen:** Ergebnis „nur teilweise vergleichbar“ und Sicherheit „niedrig“, Ansatz 7 → 5. Nachgerechnet: Der Titel lautet „Ansatz etwas lichter“, und der Check zählt voll. Der Satz „nur bedingt vergleichbar“ steht im Ergebnis erst weiter unten (HairResultView:296-308). Nach dem Sichern fehlt er auf Heute, im Verlauf, im Vergleich und in der Einzelansicht; nur PDF und Teilen-Text haben ihn.
- **Ablauf C, Haarschnitt:** Jemand geht wie üblich alle paar Wochen zum Schneiden, färbt oder rasiert. Kürzeres Haar zeigt mehr Kopfhaut, alle Bereiche fallen um 2 Punkte, Titel „Etwas lichter“. Länge, Schnitt und Farbe werden nirgends gefragt, stehen nicht in den Regeln vor der Kamera (CaptureGuideSheet:37) und nicht unter den Korrektur-Gründen. SOLL.md V1 verspricht „ähnliche Haarlänge“.
- **Ursache:** Models:140 sperrt nur `comparable == "no"`; HairPlan:268 `change` beachtet weder „teilweise“ noch die Sicherheit. Die KI sieht das alte Foto nicht (hair.ts:56) und kann Abstand, Scheitel und Länge darum nicht wirklich vergleichen.
- **Lösung:**
  1. Einzelner Ausreißer heißt „Vielleicht lichter, der nächste Check zeigt es“. Als Veränderung melden erst, wenn zwei Checks in Folge um mindestens 2 Punkte vom Mittel der ersten beiden abweichen. Nachgerechnet bei 0,5 / 0,5: im Halbjahr 7,5 % statt 88 % falsch, eine echte Abnahme um 3 Punkte ab dem vierten Check wird noch zu 95 % erkannt. Bei 0,75 / 0,5: 21 % und 91 %; die Schwelle erst nach einer Messung mit echten Doppelfotos festlegen.
  2. Bei „teilweise“ oder Sicherheit „niedrig“ kein Urteil in der Überschrift, und der Grund bleibt nach dem Sichern überall sichtbar.
  3. Vor dem Check kurz fragen: „Seit dem letzten Mal geschnitten, gefärbt oder rasiert?“ Bei Ja kein Urteil, der Check wird neuer Bezug. Dasselbe als Korrektur-Grund.
- **Test:** 7/7/7 → 5/7/7 mit „partly“ und mit „low“ ergibt kein „lichter“; ein Ausreißer mit Rückkehr ergibt nie „lichter“; Haarschnitt = Ja ergibt „nicht vergleichbar“; feste Zufallsreihe bleibt unter einer Grenze von 10 % im Halbjahr.

### N2, mittel: Das Startbild wird nie auf Vergleichbarkeit geprüft
- **Häufigkeit:** Jede Person hat ein Startbild; nass, gestylt oder im Gegenlicht kommt beim ersten Versuch leicht vor.
- **Ablauf:** Erstes Foto nach dem Duschen, Dichte 5/4/5. Vier Wochen später trocken, 7/7/7. Nachgerechnet: Das Startbild zählt, Titel „Etwas dichter“. Umgekehrt entsteht ein falsches „lichter“. Es bleibt über Monate der Bezugspunkt.
- **Ursache:** Ohne früheren Check antwortet die KI laut Vorgabe immer mit `comparable: "first"` (hair.ts:56). „nass“ und „Licht ungleich“ gehen dabei verloren.
- **Lösung:** Aufnahmebedingungen in einem eigenen Feld beurteilen lassen, auch beim ersten Foto. Sind sie schlecht, vor dem Sichern „Für dein Startbild lieber trocken und bei Tageslicht noch einmal“ anbieten, ohne einen Gratis-Check zu verbrauchen.
- **Test:** Rezept hat das Feld auch ohne `has_previous`; erstes Ergebnis mit „nass“ zählt nicht als Bezug; Testfoto „nasses Haar“ im Testsatz.

### N3, mittel: Langsamer Rückgang bleibt auf „dicht“ stehen
- **Häufigkeit:** Langsamer Verlust ist bei erblichem Haarausfall der übliche Verlauf, also der Hauptzweck der App.
- **Ablauf:** Ansatz 8, 7, 7, 6, 6, 5, 5 über sieben Checks. Nachgerechnet mit dem echten Quelltext: gezeigte Stufe siebenmal „dicht“, sechsmal „Kein Unterschied erkennbar“. Selbst 9 → 3 in Einerschritten bleibt „dicht“, obwohl der letzte Wert für sich „sehr licht“ heißt. Der Vergleich über den ganzen Zeitraum sagt dagegen „Ansatz etwas lichter“, und das Abzeichen „Gleich geblieben“ wird trotzdem vergeben.
- **Schaden:** „dicht“ steht auch im PDF für die Praxis (HairReport, `row`). Falsche Beruhigung und Widerspruch in derselben App.
- **Ursache:** `heldLevels` (HairPlan:315) vergleicht nur mit dem unmittelbar vorigen Check. Kleine Schritte summieren sich nie. `isSteady` (Achievements:9) nutzt diese Stufen.
- **Lösung:** Gegen den Check vergleichen, an dem die Stufe zuletzt gesetzt wurde. Heute zusätzlich den Vergleich mit dem Startbild zeigen. Abzeichen nur, wenn auch erster gegen letzten Check „kein Unterschied“ ergibt.
- **Test:** 8,7,7,6,6,5,5 wechselt die Stufe; kein Abzeichen bei 8 → 5; Stufe im PDF passt zum Vergleichstitel. Der vorhandene `testSlowLossShowsOverTheWholePeriod` prüft diese Lücke nicht.

### N4, mittel: Datenschutz-Angaben für Apple unvollständig
- **Häufigkeit:** jeder Bau.
- **Ablauf:** `Resources/PrivacyInfo.xcprivacy` nennt nur Fotos und UserDefaults CA92.1. Es fehlt **C617.1**: Der Kern liest das Änderungsdatum von Dateien (`ResultCache.swift:41`) und hat keine eigene Datei dafür. Es fehlt die **Geräte-Kennung**, die mit jeder Anfrage gesendet wird (`AnalysisClient.swift:136`). Auch Alter, Geschlecht, Haarsorge und der eingetippte Text (Gesundheit, sonstige Inhalte) stehen nicht darin.
- **Schaden:** Rückweisung beim Hochladen möglich, und die Angabe an die Kundschaft stimmt nicht.
- **Lösung:** C617.1, Geräte-Kennung, Gesundheit und sonstige Nutzerinhalte eintragen, Zweck App-Funktion, kein Tracking. Die Angaben im App Store angleichen.
- **Test:** liest die Datei und verlangt alle Einträge.

## 4. Kleine Mängel

- **K1 Langer Text wird still gekürzt.** Frage und Zusatz teilen sich 280 Zeichen (ScanFlow:257). Eine Frage mit 296 Zeichen verdrängt den Zusatz „Haare waren nass“ ganz (nachgerechnet), ohne Hinweis. Lösung: Zähler und Grenze je Feld. Test: beide Felder kommen an.
- **K2 Eingetippte Beschwerden.** hair.ts:42 verlangt den Praxis-Hinweis bei Sichtbarem oder „plötzlich“, nicht bei eingetipptem Schmerz, Brennen oder starkem Jucken. Die Gesundheitsseiten in Nordirland raten bei Jucken und Brennen ebenfalls zum Arztbesuch ([nidirect](https://www.nidirect.gov.uk/conditions/hair-loss)). Milderung: Der Pflichthinweis nennt Schmerzen. Auch ohne `see_doctor` sollte „Kopfhaut gereizt“ den Hinweis zeigen, und er sollte bei unbrauchbarem Foto nicht entfallen.
- **K3 Nachfrage ohne Netz.** Scheitert sie, ist das noch nicht gesicherte Ergebnis weg; der Check hat aber schon gezählt. Jede Nachfrage schätzt zudem die Dichte neu. Lösung: altes Ergebnis behalten, Dichte bei reinen Fragen nicht ändern.
- **K4 Stufe.** Einzelwert ohne Spanne ist möglich, die Beschreibung gilt nur der unteren Stufe (CheckDetailView:210), hohe Stufen sind aus nur einem Ansatzfoto möglich. Lösung: bei nur einem Foto immer mindestens zwei Stufen.
- **K5 Erinnerungen.** Pflege-Erinnerung reicht nur wenige Abende und verstummt, wenn die App nicht geöffnet wird. Die Check-Erinnerung kommt nur einmal.
- **K6 Termine.** Startbild erst 25 Tage nach dem Fragebogen landet auf Platz 2 statt auf Start. Wer jedes Mal 4 Tage zu spät ist, überspringt nach einem halben Jahr einen Platz (Plätze 1 bis 6, dann 8). Eine Reise in eine andere Zeitzone kann die Serie um einen Tag verschieben. „Plötzlich, in den letzten Wochen“ gilt auch nach Monaten noch als aktuell.
- **K7 Datenblatt.** Das Feld `services` aus der Zustimmung fehlt im Datenblatt, der Test prüft ohne diesen Dienst. Auf der Datenschutzseite sind Name und Anschrift offen, der englische Teil nennt die Geräte-Kennung nicht. Ein einzeln „endgültig gelöschter“ Check lässt die KI-Antwort im Zwischenspeicher liegen; „Alle Daten löschen“ räumt sie weg.
- **K8 Alter.** Geburtsjahr allein lässt 17-Jährige in dem Jahr zu, in dem sie 18 werden (Kern).
- **K9 Behandlung und Anfangsverlust.** Eintragbar ist eine Behandlung mit Beginn. Nach dem Beginn mit Minoxidil ist vorübergehend mehr Ausfall bekannt ([PubMed 40122142](https://pubmed.ncbi.nlm.nih.gov/40122142/)). Die App nennt „lichter“ ohne den Rat, vor einem Abbruch die Praxis zu fragen. Neutraler Satz ohne Mittelnamen genügt.
- **Bekannt, Entscheidung des Inhabers:** Die 7 Gratis-Tage enthalten meist keinen fälligen Check.

## 5. Nicht prüfbar

- Streuung und Trefferquote der echten KI, vor allem Doppelfotos, nasses und trockenes Haar, vor und nach dem Schneiden, Locken, graues und sehr dunkles Haar, dunkle Haut. Kein KI-Aufruf gemacht.
- Kamera, Mitteilungen, Widget und PDF auf dem iPhone; ob der heutige Stand übersetzt und alle 66 Tests bestehen (kein Lauf).
- **Wartet auf Fotos:** Lesbarkeit der Hinweise zu „teilweise vergleichbar“ und zur Praxis, lange Texte in allen acht Sprachen, große Schrift, Vergleichsnaht, Widget.

# 28.12., Funktion nach Lauf 1

Derselbe unabhängige Prüfer, nichts gebaut. Geprüft wurde `789b9c5b0f72b477f13ebc5857f3fcdc1a7f94d9` gegen `a4577f34b60a96f170e47d3a9c09cd02f2082b10`. Alle Änderungen gelesen, Rechenteile aus dem echten Quelltext unter Linux übersetzt, eigene Zufallsreihen gerechnet. Kein iPhone, kein KI-Aufruf.

**Prüfläufe: offen.** Bau und Tests 52216362567 wartet, Fotosatz 52216371813 läuft (beide auf dem Prüfzweig, `6ee2cd6b7`). Nicht abgewartet. Die Ansichten sind damit noch nirgends übersetzt.

**Urteil: noch nicht bestanden.** N1 bis N4 sind im Kern behoben. Es bleiben zwei mittlere Mängel in der App (N5, N6) und ein Test, der nach dem Quelltext scheitern muss (N7).

## 1. Alte Mängel

| Nr. | Ergebnis | Beleg |
|---|---|---|
| N1 Falschmeldungen | **behoben**, mit Einschränkung | eigene Reihen unten; ein Ausreißer meldet nichts, „teilweise“ und „niedrig“ bestätigen nichts, Grund steht auf Heute, im Verlauf, in Vergleich, Einzelansicht und PDF |
| N2 Startbild | **behoben** | Feld `capture` im Rezept auch beim ersten Foto; nasses Startbild wird nicht Bezug. Rest K10 |
| N3 langsamer Rückgang | **behoben** für den gemeldeten Fall | 8,7,7,6,6,5,5 ergibt am siebten Check „Ansatz etwas lichter“, Stufe dicht → licht, kein Abzeichen am Ende. 9 → 3 meldet ab dem fünften. Rest N6 |
| N4 Datenschutz-Datei | **behoben** | C617.1, Geräte-Kennung, Gesundheit, sonstige Inhalte stehen darin, ohne Verfolgen |
| K1 gekürzter Text | behoben | Grenze je Feld, beide Felder passen zusammen in 280 Zeichen |
| K2 Beschwerden | überwiegend behoben | Hinweis sofort beim Tippen; Lücken in K11 |
| K3 Nachfrage ohne Netz | im Quelltext behoben | „Voriges Ergebnis zeigen“; Knopf ohne Test |
| K4 Stufe | behoben | immer zwei Stufen, nur mit Ansatz höchstens Norwood 3 |
| K5 Erinnerungen | behoben | siehe unten |
| K6 Termine | behoben, Rest K12 | jedes Mal 4 Tage zu spät überspringt keinen Platz mehr |
| K7 Datenblatt | behoben bis auf Name und Anschrift (Inhaber) | `services` und Geräte-Kennung genannt, Löschen räumt den Zwischenspeicher am richtigen Ort |
| K8 Alter | behoben in der App | Nachfrage im Jahr des 18. Geburtstags |
| K9 Behandlung | behoben | „Beende es nicht wegen dieser Fotos. Frag vorher in der Praxis nach.“ |

## 2. Eigene Zufallsreihen zu N1

Sieben Checks im Abstand von vier Wochen, drei Bereiche, ganze Zahlen von 1 bis 10. Je Wert 6.000 Reihen, für 3 gegen 3 mit Vorstufe 3.000. „Falsch“ heißt: mindestens einmal „lichter“ oder „dichter“ bei unverändertem Haar. „Erkannt“ heißt: mindestens einmal „lichter“ im Halbjahr. Die Streuung ist angenommen (je Bereich / gemeinsames Licht).

**Heutige Regel der App**

| Streuung | Falsch | Ansatz fällt um 3 ab Check 4 | langsam 8 → 5, nur Ansatz | Ansatz fällt um 2 ab Check 4 |
|---|---|---|---|---|
| 0,4 / 0,3 | 0,1 % | 98 % | 54 % | 57 % |
| 0,6 / 0,4 | 1,6 % | 93 % | 56 % | 53 % |
| 0,75 / 0,5 | 8,3 % | 88 % | 58 % | 52 % |
| 0,9 / 0,6 | **20,9 %** | 86 % | 60 % | 55 % |
| 0,6 / 0,4, dazu 10 % Ausreißer um 3 Punkte | **20,0 %** | 86 % | 59 % | 55 % |
| dasselbe, dazu fehlende Bereiche und unsichere Fotos | 15,4 % | 77 % | 46 % | 45 % |

Die Zahlen des Bauers stimmen. „Unter 10 %“ gilt aber nur bis zur Streuung 0,75 / 0,5 und ohne Ausreißer. Das gehört in APP.md dazu.

**Vergleich der Regeln (falsch / minus 3 erkannt / langsam erkannt)**

| Regel | 0,6 / 0,4 | 0,75 / 0,5 | mit Ausreißern |
|---|---|---|---|
| Heute | 1,6 / 93 / 56 % | 8,3 / 88 / 58 % | 20 / 86 / 59 % |
| Erste zwei gegen letzte zwei, ab 2 Punkten | 16,6 / 99 / 87 % | 39,9 / 98 / 84 % | 49 / 95 / 82 % |
| Erste zwei gegen letzte zwei, ab 2,5 | 3,2 / 94 / 66 % | 12,6 / 92 / 66 % | 28 / 90 / 67 % |
| Erste zwei gegen letzte zwei, ab 3 | 0,3 / 81 / 41 % | 2,9 / 79 / 45 % | 13 / 78 / 48 % |
| **Ab Check 4 zwei gegen zwei ab 3, ab Check 6 drei gegen drei ab 2** | 1,6 / 98 / 64 % | 7,7 / 96 / 64 % | 20 / 93 / 64 % |

**Empfehlung:** Zwei gegen zwei allein ist hier nicht klar besser als heute: Es erkennt mehr, meldet aber auch mehr falsch. Besser ist die letzte Zeile: gleich wenige Falschmeldungen, dafür wird minus 3 zu 96 statt 88 % und minus 2 zu 67 statt 53 % erkannt (0,75 / 0,5). Über 13 Checks steigt der langsame Rückgang von 83 auf 90 %. Nachteil: Ein sehr großer Sprung kann frühestens am vierten statt am dritten Check gemeldet werden. Das ist eine Verbesserung, kein Mangel. Endgültig erst nach echten Doppelfotos festlegen.

## 3. Neue Mängel

### N5, mittel: „Vergleich beginnt neu“ kann einen echten Rückgang dauerhaft verbergen (durch Lauf 1 entstanden)
- **Häufigkeit:** Wer alle vier bis acht Wochen den Ansatz färbt oder sich regelmäßig den Kopf rasiert, beantwortet „Seit dem letzten Mal? Gefärbt / Rasiert“ jedes Mal ehrlich mit Ja. „Ab hier neu vergleichen“ ist dann voreingestellt.
- **Ablauf, nachgerechnet:** Ansatz fällt über sieben Checks von 9 auf 3, jedes Mal „Gefärbt“: siebenmal „Dein neues Startbild“, nie „lichter“. Auch bei jedem zweiten oder dritten Check kommt nie eine Meldung. Der Vergleich von erstem und letztem Foto gibt kein Urteil. Nur die Stufe wandert still von „dicht“ zu „sehr licht“. Schaltet man den Neustart ab, zählt der Check gar nicht.
- **Ursache:** HairTrend `states` leert bei jedem `startsNew` die ganze Reihe. Gefragt wird, ob etwas geschah, nicht ob das Haar anders aussieht als auf dem letzten Foto. Nur bei „Deutlich anders geschnitten“ ist das richtig gelöst.
- **Lösung:** Fragen nach dem Unterschied zum letzten Foto: „Andere Haarfarbe als auf dem letzten Foto“, „Viel kürzer oder länger als auf dem letzten Foto“. Wer immer gleich färbt oder rasiert, sagt dann Nein. Dazu ab dem zweiten Neustart in Folge offen sagen: „So kann Haarbild keine Veränderung erkennen“ und das erste Startbild mit seiner Stufe daneben zeigen, mit dem Satz, dass Schnitt oder Farbe den Unterschied mitverursachen können.
- **Test:** 9 → 3 mit Neustart bei jedem Check zeigt den Hinweis und das erste Startbild.

### N6, mittel: Die App sagt nicht, dass langsamer Rückgang oft erst spät auffällt
- **Häufigkeit:** Langsamer Verlust ist der Hauptgrund, die App zu nutzen.
- **Ablauf, nachgerechnet:** Ansatz fällt im Halbjahr von 8 auf 5 (0,6 / 0,4). Am vierten Check steht zu 69 % „Noch kein sicherer Unterschied“ und zu 29 % „Kein Unterschied erkennbar“. Am siebten sind es noch 42 % „Noch kein sicherer Unterschied“. „Lichter“ kommt meist erst am sechsten oder siebten Check. Das Abzeichen „Gleich geblieben“ war zwischendurch in 58 % der Reihen erreicht.
- **Falsche Aussage:** Darunter steht jedes Mal „Der nächste Check zeigt mehr.“ Oft stimmt das mehrmals hintereinander nicht. Auch bei unverändertem Haar steht dieser Satz bei 46 % der Checks. Kein Text in der App nennt die Grenze.
- **Lösung:** „Ein langsamer Rückgang zeigt sich oft erst nach einem halben Jahr oder später. Machst du dir Sorgen, warte nicht auf die App, sondern frag in einer Hautarztpraxis.“ Der Satz gehört unter „Noch kein sicherer Unterschied“ und unter „Kein Unterschied erkennbar“ in den ersten sechs Checks. Abzeichen frühestens nach sechs sicheren Checks.
- **Test:** beide Urteile tragen den Satz in allen acht Sprachen; kein Abzeichen vor dem sechsten Check.

### N7, mittel für den Prüflauf: `testHairCheckSendsOnlyTheDataSheetFields` muss scheitern
- **Ursache:** Der Test nutzt jetzt den zugestimmten Dienst (DataSheetTests:54), erteilt aber nirgends die Zustimmung. Der Kern bricht vorher ab (`AnalysisClient.swift:129`, `consentMissing`), `try?` verschluckt den Fehler, und es gibt keine abgefangene Anfrage: „keine Anfrage abgefangen“. Nur auf einem Simulator mit alter Zustimmung wäre er grün. Der Bauer schreibt selbst, dass dieser Test noch nicht lief.
- **Lösung:** in `setUp` `AIConsent.give(for: .openAI)`, in `tearDown` `withdraw()`. Dazu ein zweiter Test: ohne Zustimmung geht nichts hinaus.
- Die App selbst ist nicht betroffen.

### Kleine Mängel
- **K10 Dauerhaft unsichere Fotos.** Stuft die KI jemanden immer als „niedrige Sicherheit“ ein, gibt es nie ein Startbild. Es steht dann bei jedem Check „Noch kein sicherer Unterschied. Der nächste Check zeigt mehr.“ (nachgerechnet). Lösung: nach dem zweiten Mal sagen, dass ein Vergleich mit diesen Fotos nicht gelingt. Nebenbei: Ein zu unsicheres Startbild zeigt über „Ergebnis trotzdem ansehen“ das volle Ergebnis, ohne einen Gratis-Check zu verbrauchen, beliebig oft.
- **K11 Wörter für Beschwerden.** Nicht erkannt werden „kahler Fleck“, „kahle Flecken“, „rundes Loch im Haar“, „rote Stellen“, „Haarausfall auf einmal“, „es nässt“; ebenso rote Flecken auf Englisch, Spanisch, Italienisch, Portugiesisch, Niederländisch und Polnisch. „Es juckt nicht“ löst den Hinweis fälschlich aus (harmlos). Milderung: Der Text geht an die KI, und das Rezept verlangt den Praxis-Hinweis bei runden Stellen und plötzlichem Ausfall; der Pflichthinweis steht ohnehin da.
- **K12 Zwei Wochen auf die Stunde genau.** Letzter Check abends um 18 Uhr, nächster Termin genau 14 Tage später: Die Erinnerung kommt um 10 Uhr, also nach 13,67 Tagen. Der Check gilt dann noch als Gegenprobe und bestätigt nichts. Betrifft nur stark verspätete Checks. Lösung: Kalendertage zählen.
- **K13 Drei Gratis-Checks.** In dieser Zeit ist eine Meldung fast nie möglich (nur bei einem Sprung um 4 Punkte). SOLL.md:265 verspricht noch „nach drei Checks“ ein ehrlicheres Bild. Satz anpassen; Zahl der Gratis-Checks entscheidet der Inhaber.

## 4. Besondere Fragen

| Frage | Ergebnis |
|---|---|
| Zeigen Beispiele und Store-Bilder, was die App rechnet? | **Ja.** Beispielreihe 6 / 6 / 5,5 ergibt „Kein Unterschied erkennbar“, `z1-etwas-lichter` mit 9,5 / 5,5 / 5,5 ergibt „Ansatz etwas lichter“; beide durch die echte Rechnung geführt. Beispielbilder sind gekennzeichnet |
| Erinnerung bei täglichem Neustart | **Pünktlich und je einmal.** 50 Tage nachgestellt, täglich geöffnet um 8:03, 10:03 oder 23:03: Check-Erinnerung an Tag 28, 31, 35, 42, Pflege höchstens einmal am Abend, nichts doppelt |
| Heilversprechen | keine gefunden, auch nicht in den neuen Texten |
| Ärztlicher Rat bei plötzlichem Ausfall oder kahlen Stellen | da: Fragebogen, Rezept, Pflichthinweis, eingetippter Text; Lücken K11 |
| Acht Sprachen | `check_strings.py` in Ordnung; neue Texte in allen acht gelesen, keine Sinnfehler |
| Neue Ansichten auf Typfehler | gelesen, Aufrufe in den Kern verglichen (`ScanFallback`, `PendingScan.restored`, `resuming`): kein Fehler gefunden. Das ersetzt keinen Bau |

**Geänderte alte Tests:** `testChartNeverContradictsResult`, `testShownLevelFollowsTheSingleZone` und `testStoryNamesTheChangeAndTheCheckBefore` erwarten jetzt eine Bestätigung. Das ist richtig, nicht abgeschwächt. Kein Test entfernt, 24 neue. `DataSheetTests` siehe N7. Vermittler: `hair.test.ts` und `correction.test.ts` 7 von 7 grün.

**Nicht prüfbar:** Streuung der echten KI, Kamera, Mitteilungen und PDF am Gerät, Ergebnis beider Läufe. **Wartet auf Fotos:** Fragen vor der Kamera, Startbild wiederholen, Praxis-Hinweis, große Schrift, kleines iPhone. **Vor dem Hochladen:** Rezept `hair` Fassung 2 veröffentlichen.

# 28.12., Funktion nach Lauf 2

**Stand:** `77cb4448834de5865f5092ea3ca00a2ad47195c4` gegen `789b9c5b0f72b477f13ebc5857f3fcdc1a7f94d9`. Nur N5–N7, K10–K13, neue Vergleichsregel, geänderte Tests, neue Fehler.
**Urteil: nicht bestanden, aber nur wegen eines Mangels (N8, mittel), der sich mit einem Satz beheben lässt.** N5, N6, K10, K12, K13 behoben, K11 weitgehend. N7 am Quelltext behoben, Testlauf offen.

## Neuer Mangel, mittel
**N8. Wer einen bestätigten Rückgang hat, bekommt keinen Rat zur Praxis.** Der Satz „Machst du dir Sorgen, … frag in einer Hautarztpraxis“ steht nur bei „Noch kein sicherer Unterschied“, in den ersten Checks mit „Kein Unterschied“ und bei Unterbrechungen. Sobald die App sicher ist, verschwindet er.
Nachgerechnet mit dem echten Quelltext, Reihe 9, 9, 3, 3: Check 3 „Noch kein sicherer Unterschied“ mit Rat; Check 4 „Ansatz etwas lichter“, Stufe „sehr licht“, darunter kein Hinweis (bei laufender Behandlung nur „Beende es nicht“). Dasselbe bei 7, 7, 4, 4, 4. „Etwas lichter“ steht auch bei sechs Punkten Unterschied.
Ausnahme: Die KI setzt selbst einen Arzthinweis, oder der Nutzer hat plötzlichen Ausfall angegeben oder Beschwerden eingetippt. Darauf ist beim bloßen Vergleich kein Verlass.
Stellen: `HairMath.showsSlowNote` (HairTrend.swift), `StoryNotes.lines` (Shared.swift), `TimelineScreen.notes`, `ComparePage.showsSlowNote`. Fehlte schon vor Lauf 2, fällt jetzt aber auf, weil der unsichere Fall besser beraten wird als der sichere.
**Empfehlung:** bei `.thinner` ein eigener Satz in acht Sprachen: „Mehrere Checks zeigen weniger Haar. Lass die Ursache in einer Hautarztpraxis klären, bei plötzlichem oder starkem Ausfall bald.“ Ab drei Punkten Unterschied „deutlich lichter“ statt „etwas lichter“. Test: 9, 9, 3, 3 zeigt den Satz an Ergebnis, Heute, Vergleich und Einzelansicht.

## Regel selbst nachgerechnet
Echter Quelltext unter Linux, eigener Zufall, 6.000 Reihen je Wert, drei Bereiche, ganze Zahlen, ein Check alle vier Wochen. „Falsch“ heißt: unverändertes Haar, irgendwann in der Reihe eine Meldung.

| Streuung (Bereich / Licht) | Falsch | minus 3 ab Check 4 | langsam 8 → 5 | minus 2 ab Check 4 | zum Vergleich mein Vorschlag aus Lauf 1: falsch / langsam |
|---|---|---|---|---|---|
| 0,4 / 0,3 | 0,1 % | 99,7 % | 60 % | 69 % | 0,0 / 65 % |
| 0,6 / 0,4 | 1,5 % | 97 % | 55 % | 66 % | 1,5 / 62 % |
| 0,75 / 0,5 | 6,4 % | 94 % | 53 % | 61 % | 7,8 / 63 % |
| 0,9 / 0,6 | **13,8 %** | 89 % | 51 % | 60 % | 20,6 / 65 % |
| 0,6 / 0,4, 10 % Ausreißer (3 Punkte) | 9,5 % | 88 % | 50 % | 59 % | 20,4 / 63 % |
| dasselbe, 20 % Lücken, 15 % unsicher | 3,9 % | 65 % | 32 % | 37 % | 11,3 / 47 % |
| 0,6 / 0,4, 13 Checks | 4,6 % | 99,9 % | 88 % | 87 % | 5,7 / 90 % |

Die Zahlen des Bauers stimmen (bei Lücken habe ich mehr angenommen als er). Bei Ausreißern halbiert die Regel die Falschmeldungen gegenüber meinem Vorschlag und verliert dafür rund 13 Punkte beim langsamen Rückgang. Das ist ein vertretbarer Tausch.

**Noch nützlich (ABLAUF Nr. 27)? Ja, mit Grenzen.** Schneller deutlicher Rückgang nach dem zweiten Check wird fast immer gemeldet. Langsamer Rückgang im ersten Halbjahr nur in jedem zweiten Fall, nach einem Jahr zu 88 %. Bei unverändertem Haar steht unter 46 % der Checks „Noch kein sicherer Unterschied“, bei 0,75 / 0,5 unter 63 %. Der Nutzer bekommt immer Fotos nebeneinander, Stufen, Pflege und Bericht. Die Grenzen stehen an Ergebnis, Heute, Vergleich, Einzelansicht und Bezahlseite. Bei langsamem Rückgang ist am siebten Check nur noch in 2,4 % der Reihen „Kein Unterschied“ zu lesen. Alle Streuungen sind angenommen: Vor einer Messung mit Doppelfotos ist offen, welche Zeile gilt.

## Sprung gleich nach dem Startbild (7 → 4)
**Der ersetzte Test ist richtig, nicht abgeschwächt.** Ein einziges Startbild lässt sich von einem missglückten Foto nicht unterscheiden. Der neue Test `testAJumpRightAfterTheStartIsNeverHidden` hält das alte Beispiel fest, mit „nicht sicher“ und Hinweis. `testLevelAndVerdictNeverContradict` prüft weiter dasselbe, nur mit einer Reihe, die noch gemeldet wird.
**Der Preis ist aber hoch**, 3.000 Reihen je Wert, Streuung 0,6 / 0,4:

| Echter Sprung nach dem Startbild | als „lichter“ gemeldet, 7 Checks | 13 Checks | Abzeichen „Gleich geblieben“ irgendwann, 7 / 13 Checks |
|---|---|---|---|
| 8 → 5 | 5 % | 11 % | **10 % / 23 %** |
| 8 → 4 | 13 % | 23 % | 1 % / 4 % |
| 8 → 3 | 42 % | 58 % | 0 % / 0,3 % |

„Nicht sicher“ löst sich also auch nach einem Jahr meist nicht auf. Der Rat zur Praxis steht dabei: in 88 % der Reihen beim siebten Check (8 → 5), bei 8 → 4 und 8 → 3 überall, wo nicht „lichter“ gemeldet wird. **Rät die App bei plötzlichem starkem Ausfall zur Praxis?** Solange sie unsicher ist: ja, aber der Satz beginnt mit „Ein langsamer Rückgang“ und passt nicht zum Sprung. Sobald sie sicher ist: nein (N8).

## Kleine Mängel
- **K14.** Bei echtem 8 → 5 gleich nach dem Startbild gibt es in 10 % der Halbjahre das Abzeichen „Gleich geblieben“ (0,75 / 0,5: 12 %, in einem Jahr 28 %). Beispiel 8, 5, 5, 6, 5, 7, 6: ab Check 6 „Kein Unterschied“, „Auch seit deinem Startbild … kein sicherer Unterschied“ und Abzeichen. Ein einzelner höherer Wert löscht den Hinweis zum Startbild. Empfehlung: `isStartApart` am Mittel aller Checks nach dem Startbild messen (ab 1,5 Punkten) und das Abzeichen dann sperren.
- **K15.** `start.apart` nennt keinen nächsten Schritt außer den Fotos. Empfehlung: Rat zur Praxis dort ohne das Wort „langsam“, dazu ein Knopf „Ab dem zweiten Foto vergleichen“. Sonst bleibt die Reihe für immer offen.
- **K16.** Unverändertes Haar mit einem einzigen Neubeginn: In 28 % der Halbjahre (0,75 / 0,5: 38 %) erscheint irgendwann „Auf deinem ersten Startbild … Jetzt: …“, obwohl sich nichts verändert hat. Der Zusatz zu Schnitt und Farbe mildert das. Empfehlung: erst ab drei Punkten Unterschied, oder zwei gegen zwei Checks. Daneben kann „Auch seit deinem Startbild … kein sicherer Unterschied“ stehen, mit anderem Datum; „neues Startbild“ wäre klarer.
- **K17.** `reveal.price` sagt vor dem ersten Check „Die ersten 3 Checks sind gratis und vollständig“, ohne den vierten Check zu nennen.
- **K11, Rest.** Weiter nicht erkannt: „Meine Haare fallen seit zwei Wochen stark aus“, „starker Haarausfall nach Fieber“, „hair falling out fast“, „coçar muito“. Neu falsch erkannt: „Alle drei Fotos auf einmal gemacht“ gilt als plötzlicher Ausfall. Folge ist nur ein überflüssiger Hinweis.

## Je Punkt
- **N5 behoben.** 9 → 3 mit Neubeginn bei jedem Check: ab Check 3 „So ist kein Vergleich möglich“, erstes Startbild und Stufen daneben. Jeder zweite: ab Check 5. Jeder dritte: ab Check 7. Jeder vierte (12 Checks): kein „lichter“, aber ab Check 5 stehen immer die Stufen von damals und jetzt da.
- **N6 behoben.** Satz in acht Sprachen, „Der nächste Check zeigt mehr“ ist weg. Abzeichen bei langsamem 8 → 5 noch in 9 % statt 58 % der Reihen.
- **N7 am Quelltext behoben.** Zustimmung wird vor jedem Test gegeben und danach zurückgenommen, Gegentest ohne Zustimmung ist sinnvoll. Nicht gelaufen.
- **K10 behoben, ehrlich.** Auf derselben Seite wie der Knopf steht vorher: „Siehst du das Ergebnis trotzdem an, zählt es als einer.“ Zweites Antippen und Nachfragen kosten nichts. Der Satz steht klein und grau; besser in normaler Schrift direkt über dem Knopf.
- **K12 behoben.** Check um 18 Uhr, Erinnerung am 14. Tag um 10 Uhr zählt als neuer Termin.
- **K13 behoben.** Auf der Bezahlseite steht der Satz über den Abos (in größter Schrift gleich darunter), in Textfarbe, nicht im Kleingedruckten, in acht Sprachen. Dazu im ersten Ergebnis und im leeren Vergleich.
- **Geänderte Tests:** `testSteadyBadgeForCalmSeries` ist strenger. Kein Test abgeschwächt, keiner entfernt.
- **Beispiele** entsprechen der neuen Regel: normal „Kein Unterschied erkennbar“, „etwas lichter“ mit vier Checks „Ansatz etwas lichter“.
- **Typfehler:** beim Lesen keiner gefunden, Muster `a < b, c > (…)` kommt in den Swift-Dateien der App nicht vor. Die Logik übersetzt unter Linux, die Ansichten sind nicht übersetzt.
- `check_strings.py`: Übersetzungen OK. Vermittler: 8 von 8 der betroffenen Tests (Haar, Korrektur, Antwortsprachen).

## Empfehlung zur Zahl der Gratis-Checks
**Vier statt drei** (Entscheidung beim Inhaber). Der vierte Check ist der erste, der ein sicheres Urteil erlaubt. Mit drei zahlt man, bevor man das Versprochene einmal gesehen hat. Kosten: eine Auswertung mehr je Nutzer und ein vierwöchiger Aufschub des Kaufs. Mit vier Checks passt auch K17. Bleibt es bei drei, ist das durch den Satz auf der Bezahlseite ehrlich und kein Mangel.

## Verlorene Funktionen
Keine entfernt. Bewusst schwächer: Meldung frühestens ab Check 4 statt früher, Sprung nach dem Startbild meist ohne Urteil, „Gleich geblieben“ erst nach sechs Checks, unsicheres Ergebnis nicht mehr beliebig oft gratis.

## Nicht prüfbar
- Läufe 52221095467 (Bau und Tests) und 52221104145 (Fotos) auf `df02c62943cb90497429dfc2d5ce3a2c707345ca`: beide in der Warteschlange, Ergebnis offen. Nicht gewartet.
- Ansichten, Bezahlseite in kleiner und größter Schrift, die Verbindung von „Ergebnis trotzdem ansehen“ zum Zähler (nur gelesen), Streuung der echten KI, Sprachgefühl der sieben Übersetzungen.

# 28.12., Funktion nach Lauf 3

**Stand:** `5c66a9daa420749a8a8962b616cd8c191bf75ccc` gegen `77cb4448834de5865f5092ea3ca00a2ad47195c4`.
**Urteil: am Quelltext nicht bestanden, wegen eines neuen Mangels (N9, mittel) in der Worterkennung.** N8, K14, K15, K16, K17 sind behoben. K11 erkennt mehr, meldet aber jetzt auch Besserungen als starken Ausfall.

## Neuer Mangel, mittel
**N9. Wer eine Besserung eintippt, dem unterstellt die App starken Ausfall.** Die neue Regel sucht Haar, Ausfall und Stärke im selben Satzteil und achtet nicht auf „besser“, „nachgelassen“ oder „weniger“. Mit dem echten Quelltext gerechnet, alle als `sudden` erkannt:
- „Der Haarausfall ist viel besser geworden“, „Haarausfall hat stark nachgelassen“, „Nicht mehr so viel Haarausfall“
- „hair loss is a lot better“, „La caduta dei capelli è molto diminuita“
- „Nehme seit März ein Mittel gegen starken Haarausfall“, „Mein Vater hatte starken Haarausfall“, „My dad had severe hair loss“

Folge: Die App sagt „Du hast geschrieben: plötzlicher oder starker Ausfall. Das gehört in eine Hautarztpraxis“, speichert das am Check, zeigt es auf „Heute“ und schreibt es als „Selbst angegeben“ in den PDF-Bericht für die Praxis. Das ist eine falsche Aussage, und solche Sätze sind bei Nutzern mit Behandlung alltäglich. Die Regel ist neu in Lauf 3; die alte Wortliste enthält für diese Sätze kein passendes Wort.
**Empfehlung:** Die Regel für starken Ausfall nicht anwenden, wenn im selben Satzteil ein Wort für Besserung steht (besser, nachgelassen, weniger, zurückgegangen, gestoppt, „nicht mehr“; better, less, stopped; mieux, moins; mejor, menos; meglio, meno, diminuit; melhor, menos, diminui; beter, minder; lepiej, mniej), ebenso bei „gegen“ und bei Vater, Mutter, Bruder. Test mit den Sätzen oben.

## 1. Je Punkt
- **N8 behoben.** 9, 9, 3, 3 und 7, 7, 4, 4, 4: ab Check 4 „Ansatz deutlich lichter“ mit „Mehrere Checks zeigen weniger Haar. Lass die Ursache in einer Hautarztpraxis klären …“.

| Ort | „lichter“ möglich? | Rat zur Praxis |
|---|---|---|
| Ergebnis, Heute, Einzelansicht | ja | ja, `StoryNotes.lines` |
| Vergleich, zwei Checks im Großen | ja | ja, `StoryNotes.overview` und `pair` |
| Liste „Alle Checks“ | nur das Wort „lichter“ | nicht in der Zeile, aber in der Einzelansicht dahinter |
| Geteilter Text (`shareText`) | ja | **nein**, nur der allgemeine Satz „Bei plötzlichem Ausfall, Rötung oder Schmerzen bitte zur Hautarztpraxis“ (K19) |
| PDF-Bericht | ja | nur derselbe allgemeine Satz in der Fußzeile. Er ist für die Praxis gedacht, kein Mangel |
| Widget, Mitteilungen | nein, nur Termin und Pflege | nicht nötig |
| Geteiltes Bild | gibt es nicht | – |

- **K14 behoben**, mit Preis (Abschnitt 2). 8, 5, 5, 6, 5, 7, 6: ab Check 4 durchgehend „nicht sicher“, kein Abzeichen.
- **K15 behoben.** Der Weg „Stimmt etwas nicht?“ gibt es wirklich, ein Test belegt ihn.
- **K16 behoben.** Bei unverändertem Haar erscheint „damals/jetzt“ nach einem Neubeginn noch selten: 0,75 / 0,5 in 7 % statt 38 %, mit Ausreißern 11 % statt 34 %. Preis: Ein echter Rückgang um 3 Punkte über den Neubeginn hinweg wird zu rund 71 % genannt, um 4 Punkte zu 88 bis 95 %.
- **K17 behoben.** Der vierte Check steht auf der Planseite vor dem ersten Check.

## 2. „Nicht sicher“ selbst ganz gerechnet
Echter Quelltext, eigener Zufall, 3.000 Reihen je Wert, Checks 2 bis Ende, unverändertes Haar.

| Streuung | „nicht sicher“, 7 Checks: Lauf 2 → jetzt | 13 Checks jetzt | ab Check 4 nur noch „nicht sicher“, 7 / 13 Checks | Hinweis „Dein erstes Foto sieht anders aus“ je Halbjahr: Lauf 2 → jetzt |
|---|---|---|---|---|
| 0,4 / 0,3 | jetzt 21 % | 21 % | 4 / 2 % | jetzt 10 % |
| 0,6 / 0,4 | 46 → **51 %** | 52 % | 23 / 12 % | 7 → **34 %** |
| 0,75 / 0,5 | 63 → **69 %** | 67 % | 39 / 21 % | 14 → **52 %** |
| 0,6 / 0,4 mit 10 % Ausreißern | 57 → **63 %** | 60 % | 35 / 18 % | 15 → **50 %** |
| 0,9 / 0,6 | jetzt 78 % | 74 % | 51 / 28 % | jetzt 65 % |

Der Aufschlag ist also 5 bis 6 Punkte, die Schätzung des Bauers (4) lag etwas zu niedrig, und seine Grundzahl (40 %) auch.
Echte Veränderungen werden gleich gut erkannt wie in Lauf 2: minus 3 ab Check 4 zu 97 %, langsam 8 → 5 zu 57 %, in 13 Checks zu 86 % (0,6 / 0,4). Abzeichen beim Sprung 8 → 5 gleich nach dem Startbild: 2 % statt 10 % (13 Checks: 3 % statt 23 %). Zahlen des Bauers dazu bestätigt.

**Bleibt die App nützlich (Fund 27)? Ja, aber knapp.** Jeder zweite Check endet mit „nicht sicher“. Der Nutzer bekommt dabei weiter Fotos nebeneinander, Stufen, Pflege, einen Tipp zur Aufnahme und den Satz, dass das oft vorkommt. Bei 0,6 / 0,4 sehen 76 % im Halbjahr mindestens einmal ab Check 4 „Kein Unterschied“. Bei 0,75 / 0,5 sind es nur 57 %. Die Messung mit Doppelfotos der echten KI entscheidet, ob das reicht, und gehört vor die Einreichung.

## 3. K11: 60 eigene Notizen zu plötzlichem oder starkem Ausfall, 51 harmlose

| Sprache | Ausfall erkannt | harmlos richtig ohne Hinweis |
|---|---|---|
| de | 6 von 13 | 10 von 16 |
| en | 3 von 10 | 6 von 8 |
| fr | 4 von 6 | 5 von 5 |
| es | 3 von 6 | 4 von 4 |
| it | 4 von 6 | 3 von 4 |
| pt | 3 von 6 | 3 von 4 |
| nl | 5 von 6 | 4 von 5 |
| pl | 6 von 7 | 5 von 5 |
| **zusammen** | **34 von 60** | **40 von 51** |

Verfehlt zum Beispiel: „Die Haare fallen mir massenhaft aus“, „Haare gehen rapide aus“, „Haarausfall seit einer Woche, sehr stark!“ (das Komma trennt den Satz), „I'm losing a ton of hair“, „so much hair is falling out“, „hair is coming out in chunks“, „Perte de cheveux brutale“, „El pelo se me cae a puñados“, „Estou a perder muito cabelo“. **Klein (K20):** Die KI liest den Text ebenfalls und soll dann selbst einen Arzthinweis geben. Empfehlung: massenhaft, rapide, brutal, chunks, tons, „a ton“, so much, puñados, manciate, perder, perdi ergänzen und Komma nicht als Grenze werten.
Harmlos falsch, ohne N9: „Alle Checks auf einmal nachgeholt“, „O cabelo cai muito bem sobre a testa“, „Mijn haar valt erg mooi“.

## 4. Kleine Mängel
- **K18. Der Hinweis zum ersten Foto kommt zu oft.** Bei unverändertem Haar sehen ihn 34 bis 52 % im Halbjahr, zusammen mit „Fallen dir plötzlich oder stark Haare aus … Frag bald in einer Hautarztpraxis“ und dem Rat, das Startbild zu verwerfen. Selbst gerechnet mit Grenze 2 statt 1,5 Punkten (1.500 Reihen): Hinweis 13 % statt 33 % (0,75 / 0,5: 27 % statt 51 %), „nicht sicher“ 48 % statt 53 %, Abzeichen beim echten Sprung um 3 Punkte 5 % statt 1,5 %, dieser Sprung wird weiter zu 94 % genannt. **Empfehlung: Grenze 2 Punkte.**
- **K19.** Der geteilte Text nennt „deutlich lichter“ ohne den neuen Satz. Eine Zeile mit `StoryNotes.advice(story)` genügt.
- **K21.** „Etwas lichter“ kann neben Stufe „sehr licht“ stehen: 7, 4, 4, 4, 3, 2, 2 ergibt am Check 7 „Ansatz etwas lichter“, obwohl seit dem Startbild fünf Punkte fehlen. „Deutlich“ zusätzlich am Startbild messen.

## 5. Tests, Typfehler, verlorene Funktionen
- Kein alter Test geändert oder entfernt, nur `PraxisTests.swift` neu. Die Tests prüfen das Richtige; es fehlen Sätze zu Besserung (N9) und der geteilte Text (K19).
- `@MainActor`: steht an `PraxisTests` und allen anderen Klassen, die Ansichten oder die Datenbank anfassen.
- Muster `a < b, c > (…)`: nicht vorhanden. Gleich benannte Werte und Funktionen (`let story = try story(all)`, `if let advice = advice(story)`, `let isAboutPhotos = isAboutPhotos(words)`) habe ich unter Linux mit Swift 6.0.3 übersetzt: in Ordnung. Beim Lesen der geänderten Ansichten keinen Typfehler gefunden.
- `check_strings.py`: Übersetzungen OK. Vermittler: 8 von 8 der betroffenen Tests.
- **Verlorene Funktionen:** keine. Bewusst seltener: Unterschied über einen Neubeginn hinweg erst ab 3 Punkten.

## Nicht prüfbar
- Läufe 52266974216 (Bau und Tests) und 52266973221 (Fotos) auf `f2386eb00750c0110ded6feeaf4bf3314e7a2276`: beide in der Warteschlange, App-Bau noch nicht begonnen. Ergebnis offen.
- Die Ansichten sind weiter nirgends übersetzt. Platz des längeren Texts in größter Schrift, Streuung der echten KI, Sprachgefühl der neuen Texte.

# 28.12., Funktion nach Lauf 4

**Stand:** `7648d6d6e919eb47ead903e5d5218ac4f7b436f5` gegen `5c66a9daa420749a8a8962b616cd8c191bf75ccc`.
**Urteil: am Quelltext nicht bestanden, wegen eines Mangels (N10, mittel), mit einem Satz zu beheben.** N9, K18, K19, K21 sind behoben, K20 weitgehend. Der Schalter ist der richtige Weg, dabei ist aber ein Schutz verloren gegangen.

## Neuer Mangel, mittel
**N10. Wer plötzlichen Ausfall nur aufschreibt und den Schalter nicht antippt, bekommt von der App selbst keinen Rat zur Praxis mehr** (Fund 40).
Alt gegen neu, echter Quelltext, „Mir fallen plötzlich büschelweise Haare aus“:

| | Lauf 3 | Lauf 4, Schalter aus |
|---|---|---|
| Beim Tippen | sofort „Das gehört in eine Hautarztpraxis“ | „Geht es dir um Haarausfall? Wenn dieser Satz gerade auf dich zutrifft, schalte ihn ein.“ Kein Wort zur Praxis als Rat, nur „Freiwillig … im Bericht für die Praxis“ |
| Im Ergebnis | derselbe Hinweis, auch bei unbrauchbarem Foto | dieselbe Bitte, bei unbrauchbarem Foto gar nichts |
| Heute und Einzelansicht | Hinweis gespeichert | nichts, auch der Schalter ist dort nicht mehr zu finden |

Übrig bleibt nur die KI: Ihr Rezept verlangt bei plötzlichem Ausfall einen Arzthinweis, dann steht „Nach deiner Notiz empfiehlt die Auswertung einen Termin …“ da und bleibt gespeichert. Vergisst sie es oder scheitert die Auswertung, steht nirgends ein Rat. Bei Schmerzen, Narben, Wunden, Rötung und runden Stellen ist der Schutz dagegen erhalten: 11 von 11 eigenen Sätzen alt wie neu erkannt, als Frage mit Rat.
Der neue Test `testTextNeverBecomesAStatementAboutHairLoss` schreibt den Verlust sogar fest: Er verlangt auch für die 30 ernsten Sätze, dass kein Hinweis kommt.
**Empfehlung:** `loss.ask` um einen allgemeinen Satz ergänzen, der niemandem etwas unterstellt: „Plötzlicher oder starker Ausfall gehört bald in eine Hautarztpraxis, auch wenn auf dem Foto nichts zu sehen ist.“ Diese offene Frage zusammen mit dem Schalter auch bei unbrauchbarem Foto zeigen und am Check merken, damit sie auf „Heute“ und in der Einzelansicht steht, bis jemand antwortet. Nicht ins PDF, nicht in den geteilten Text. Test: ernster Satz, Schalter aus, KI ohne Arzthinweis → der Rat steht da.

## 1. Behauptet die App noch etwas aus Freitext?
**Selbst nicht mehr.** „Du hast angegeben“ und „Selbst angegeben“ (PDF) hängen nur am Schalter. Alle anderen Funde aus dem Text sind Fragen und werden weder geteilt noch gedruckt.
Rest: freie Sätze der KI (`answer`, `summary`, `pattern`) können eine Notiz aufgreifen; Antwort und Zusammenfassung stehen auch im geteilten Text. Klein, der Bauer nennt es für die Antwort. Ersetzt wird nur der Grund des Arzthinweises, das ist richtig.

Worterkennung mit meinen Sätzen aus Lauf 3 und 21 neuen („alt“: als Ausfall erkannt, „neu“: macht auf den Schalter aufmerksam):

| | alt | neu |
|---|---|---|
| plötzlicher oder starker Ausfall, 60 Sätze | 34 | **56** |
| 21 neue, schwierigere Sätze | 7 | 3 |
| harmlos, 51 Sätze | 11 falsche Behauptungen | 27 mal nur eine freiwillige Frage |

**Klein (K22):** Fünf Sätze erkannte die alte Fassung, die neue nicht: „Von heute auf morgen ist der Ansatz dünner“, „Overnight my hairline got thinner“, „Patches appeared all at once“ (fragt aber nach runden Stellen), „De um dia para o outro tenho menos cabelo“, „Z dnia na dzień mam mniej włosów“. Die alten Wörter „über Nacht“, „von heute auf morgen“, „overnight“, „de um dia para o outro“, „z dnia na dzien“, „raptown“ wieder aufnehmen, dazu „łysieję“, „careca“, „calvo“, „going bald“.

## 2. Alte Notizen
Gut gelöst. Gespeichertes bleibt unverändert. Aus „pain,sudden“ wird unter „Kurz nachgefragt“: „Trifft das gerade auf dich zu: Schmerzen, plötzlicher oder starker Ausfall? Dann lass es in einer Hautarztpraxis ansehen …“. Verständlich, nichts still umgedeutet, nicht mehr im PDF.
**Klein (K23):** Ein „Nein“ ist nicht vorgesehen. Wer verneinen will, muss den Schalter ein- und wieder ausschalten; die Frage nach Schmerzen lässt sich gar nicht schließen. Ein Knopf „Trifft nicht zu“ genügt.

## 3. Geänderte Tests
- `BestaetigungTests`: berechtigt. Schmerz, Narbe und runde Stellen werden weiter geprüft, für Ausfall prüft der Test nun den Schalter.
- `LangzeitTests`: berechtigt, ein Satz. Die Gegenprobe fehlt dort, steht aber in `PraxisTests`.
- Ersetzter Worttest: berechtigt, denn er verlangte genau die Behauptung aus N9. Die neuen Tests sind umfangreicher. Lücke wie bei N10 beschrieben.

## 4. K18, K19, K21 und Stichproben der Rechnung
- **K18 behoben.** Hinweis zum ersten Foto bei unverändertem Haar 14 % statt 34 % (0,6 / 0,4), 26 % statt 52 % (0,75 / 0,5), 30 % statt 50 % (mit Ausreißern). 8, 5, 5, 6, 5, 7, 6 bleibt durchgehend „nicht sicher“ ohne Abzeichen.
- **K19 behoben.** Der geteilte Text enthält denselben Rat, eine offene Frage nicht.
- **K21 behoben.** 7, 4, 4, 4, 3, 2, 2 ergibt „deutlich lichter“ neben „sehr licht“.
- **Rechnung bestätigt**, eigener Zufall, 2.000 Reihen, 7 Checks. Die letzte Zeile je Streuung hat der Bauer nicht gerechnet:

| Streuung | Aufnahme | „nicht sicher“ | falsch | minus 3 | minus 2 | langsam |
|---|---|---|---|---|---|---|
| 0,6 / 0,4 | ein Foto (jetzt) | 48 % | 2,0 % | 98 % | 67 % | 57 % |
| | zwei, gleiches Licht | 25 % | 0,1 % | 99 % | 66 % | 57 % |
| | zwei, anderes Licht | 18 % | 0,0 % | 100 % | 65 % | 58 % |
| | zwei, KI irrt halb gemeinsam | 36 % | 0,4 % | 99 % | 65 % | 56 % |
| 0,75 / 0,5 | ein Foto (jetzt) | 64 % | 5,8 % | 95 % | 62 % | 53 % |
| | zwei, gleiches Licht | 44 % | 1,0 % | 97 % | 63 % | 54 % |
| | zwei, anderes Licht | 36 % | 0,2 % | 98 % | 66 % | 55 % |
| | zwei, KI irrt halb gemeinsam | 55 % | 2,4 % | 96 % | 62 % | 54 % |
| 0,6 / 0,4 mit 10 % Ausreißern | ein Foto (jetzt) | 60 % | 9,1 % | 88 % | 58 % | 52 % |
| | zwei, gleiches Licht | 46 % | 3,1 % | 94 % | 59 % | 53 % |

Zwei Fotos je Check helfen also auch, wenn die KI sich halb gemeinsam irrt, dann aber nur etwa halb so viel. Die Entscheidung, erst zu messen und nichts zu bauen, ist richtig.

## 5. Neue Fehler, verlorene Funktionen, Typfehler
- **Verloren:** der eigene Rat der App bei aufgeschriebenem Ausfall (N10). Sonst nichts; „Selbst angegeben“ für Schmerzen und Narben im PDF fällt bewusst weg.
- Bei unbrauchbarem Foto und auf der Seite „lieber noch einmal“ erscheint der Schalter nicht (Teil von N10).
- Typfehler: beim Lesen keine gefunden, Muster `a < b, c > (…)` nicht vorhanden, `@MainActor` an allen betroffenen Testklassen. Zwei auffällige Stellen (`contains(where: text.contains)`, `init?` mit Weiterleitung) nachgestellt und unter Linux mit Swift 6.0.3 geprüft: in Ordnung. Die Logik übersetzt.
- `check_strings.py`: Übersetzungen OK. Der Vermittler ist unverändert.

## Nicht prüfbar
- Läufe 52276268213 (Bau und Tests) und 52276265998 (Fotos) auf `cb0a91511e6c6086d342ed7335bec02442d49df2`: in der Warteschlange, App-Bau nicht begonnen. Ergebnis offen.
- Die Ansichten sind weiter nirgends übersetzt. Ob die echte KI bei plötzlichem Ausfall immer einen Arzthinweis gibt, ihre Streuung, Sprachgefühl der neuen Texte.

# 28.12., Funktion nach Lauf 5

**Stand:** `075f9777babef6c1b47a07d875e88aea0abace3c` gegen `7648d6d6e919eb47ead903e5d5218ac4f7b436f5`.
**Urteil: am Quelltext bestanden.** N10, K22 und K23 sind behoben. Neu sind drei kleine Punkte (K24 bis K26), keiner hält auf. Bau und Tests auf dem Mac stehen noch aus.

## 1. N10: behoben
Echter Quelltext, Schalter aus, kein Arzthinweis der KI. Wird der Satz erkannt, steht überall: „Geht es dir um Haarausfall? Plötzlicher oder starker Ausfall gehört bald in eine Hautarztpraxis, auch wenn auf dem Foto nichts zu sehen ist.“

| Stelle | Rat da? | Wie geprüft |
|---|---|---|
| Beim Tippen, Ergebnis, unbrauchbares Foto, nach neuer Aufnahme | ja | Regel gerechnet, Ansicht gelesen |
| „lieber noch einmal“ | ja | gelesen, dieselbe Regel |
| Heute (neuester Check), Einzelansicht | ja, am Check gespeichert | Regel gerechnet, Ansicht gelesen |

- **Keine Behauptung:** In keinem Satz entstand eine Angabe. PDF und geteilter Text enthalten die Frage nicht.
- Rät die KI erst nach der Notiz, steht der feste Satz „Nach deiner Notiz empfiehlt die Auswertung …“ da, nicht der freie Grund der KI. Er bleibt auch nach „Trifft nicht zu“.
- Bei „Person wirkt minderjährig“ erscheint kein Rat, wie schon vorher.

**Nicht „jeder“, klein (K24):** Die Erkennung hängt an Wörtern. Von meinen 60 ernsten Sätzen erkennt sie wie in Lauf 4 56 (Lauf 3: 34), von den 21 schwierigen jetzt 13 (Lauf 4: 3, Lauf 3: 7). In einer dritten, absichtlich umschreibenden Liste fehlten 10 von 29. Es fehlen vor allem:
- „Beim Duschen ist der Abfluss voll mit Haaren“, „Der Kamm ist voller Haare“, „Mein Kissen ist morgens voll Haar“, „Ganze Strähnen in der Bürste“, „Handvoll Haare nach dem Kämmen“, „My brush is full of hair“, „Huge amounts of hair in the shower“
- „Ik ben enorm veel haar kwijt“, „Haare lichten sich rasend schnell“, „Ich bekomme eine Glatze“, „Alopecia“
- „von heute auf morgen“ auf Französisch, Spanisch, Italienisch, Niederländisch: „du jour au lendemain“, „de un día para otro“, „da un giorno all’altro“, „van de ene op de andere dag“

Klein, weil keiner dieser Sätze in Lauf 3 erkannt wurde, der Schalter beim Tippen immer sichtbar ist und die KI zusätzlich raten soll. Die Wendungen bei Gelegenheit aufnehmen.

## 2. Nervt die Frage, und bleibt sie weg?
- **40 eigene Alltagsnotizen in acht Sprachen** (gewaschen, Friseur, Licht, Mittel, Pflegefragen): nur **eine** löst die Frage aus, „Meine Haare fallen heute schön“. Das stört nicht.
- **51 absichtlich heikle harmlose Sätze** (Verneinung, Besserung, andere Personen): 29 lösen sie aus (Lauf 4: 27). Beispiele: „Kein plötzlicher Haarausfall“, „Mein Vater hatte starken Haarausfall“. Es bleibt eine Frage ohne Behauptung. Vertretbar.
- **„Trifft nicht zu“ hält:** Die Antwort steht am Check, eine Kopie nur aus den gespeicherten Feldern fragt nicht mehr. Auch eine harmlose weitere Notiz und eine neue Aufnahme holen die Frage nicht zurück.
- Dauerhaft gilt das **je Check**. Wer bei jedem Check wieder „Haarausfall“ schreibt, wird jedes Mal gefragt. Das ist richtig, denn plötzlicher Ausfall kann neu sein.
- **Klein (K25):** Ein Knopf schließt alle offenen Fragen zugleich. Bei „Haarausfall und Schmerzen“ lässt sich nicht nur eine verneinen.

## 3. Geänderter Test
`testOldNotesStayAsAQuestion`: **berechtigt, nicht abgeschwächt.** Früher löschte ein Versehen am Schalter die alte Frage und damit den Rat. Jetzt gilt: an = Angabe, wieder aus = Frage steht wieder da, „Trifft nicht zu“ = geschlossen. Nachgerechnet mit „pain,sudden“, „lossAsked“ und „pain,lossAsked“. Verwirrend ist das kaum, weil der Knopf direkt darunter steht.
**Klein (K26):** Die Regel gilt nicht, wenn nur der Schalter benutzt und nichts von Ausfall geschrieben wurde. Schaltet man ihn dann auf „Heute“ versehentlich aus, verschwinden Rat und Schalter sofort. Später ist er auch in der Einzelansicht nicht mehr da. Nur wer dort selbst ausschaltet, sieht ihn bis zum Schließen weiter. Abhilfe: beim Ausschalten `lossAsked` setzen.

## 4. K22, K23, neue Fehler, Typfehler
- **K22 behoben.** Alle in Lauf 4 verlorenen Wendungen werden wieder erkannt, dazu „łysieję“, „careca“, „going bald“. Alt gegen neu fehlt in meinen 132 Sätzen nur „Alle Checks auf einmal nachgeholt“, und das ist gewollt. Schmerz und Narben: 11 von 11 wie vorher.
- **K23 behoben**, siehe Punkt 2.
- **Verlorene Funktionen:** keine gefunden. Kern und Vermittler sind unverändert, `C617.1` ist vorhanden.
- **Typfehler:** beim Lesen keine gefunden, Muster `a < b, c > (…)` nicht vorhanden, `PraxisTests` trägt `@MainActor`. Die Logik samt `ScanMemory` übersetzt unter Linux (Swift 6.0.3, dafür ohne `@MainActor`). Die neuen Formen in den Ansichten (nachgestellter Block für `onDecline`, `let` im Aufbau, `if let latest, let hint`) habe ich ohne SwiftUI nachgestellt: in Ordnung.
- `check_strings.py`: Übersetzungen OK.

## Nicht prüfbar
- Läufe 52281955581 (Bau und Tests) und 52281955278 (Fotos) auf `44156de90e10cc2d5712aff3d910152ef8e98e15` sowie 52276268213 (Lauf 4) auf `cb0a91511e6c6086d342ed7335bec02442d49df2`: Vorstufen grün, App-Bau in der Warteschlange. Ergebnis offen. Der Prüfzweig weicht nur bei Abläufen und Skripten vom App-Stand ab.
- Die Ansichten sind weiter nirgends übersetzt. Die Tests habe ich gelesen, nicht ausgeführt; gerechnet habe ich mit eigenen Fällen.
- Verhalten der echten KI, Sprachgefühl der neuen Texte. Für die Frage bei unbrauchbarem Foto und auf „lieber noch einmal“ gibt es kein Fotomotiv.
