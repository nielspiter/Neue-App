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
