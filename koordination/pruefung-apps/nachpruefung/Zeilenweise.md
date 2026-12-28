# Zeilenweise (ManuLinea) · Vorprüfung nur Teil B (Funktion) · 22.12.2026
Zweig claude/uebersetzer-leitbild, 7ef0d8740 (Code 6b8119f4a). **Der Endstand ist nie gebaut** (Lauf 51065252907, 3. Versuch, wartet noch). Simulator-Belege stammen aus Lauf 51004664740 auf dem Vorgänger 1a6becd66: 29 Tests grün, im Protokoll nachgesehen.
Zwischen beiden Ständen kamen keine Tests dazu. Darum hier kein „bestanden“, höchstens „teilweise“. Keine Design-Noten. Pfade ohne Vorsatz: Apps/Zeilenweise/Sources/.
**Urteil:** Die Grundwege sind echt gebaut. Das Ändern von Wörtern hat aber mehrere Wege zu still falschem Text, und zwei Datenschutz-Aussagen stimmen nicht. Vor der Freigabe P8 bis P14 beheben.

## Aufgaben
| ID | Ergebnis | Beleg und Lücke |
|---|---|---|
| P2 Lesart durchziehen | teilweise | Simulator (1a6becd66): testReadingNeverChangesPartOfALongerWord, testNthPlaceAndSeparateModernSpelling, testChosenNameAndDateReachTheEvent. Widerlegt bei gleichen Wörtern, nach Handänderung und beim Zurücknehmen (P8, P9), falscher Monat (P10) |
| P3 Lesestand | teilweise | testOpeningKeepsTheLineAndScrollingToLineFiveSavesIt, testReadingPositionOnSecondPage: gut für 2 Seiten mit kurzen Zeilen. Seite 3–4 und lange Zeilen nicht geprüft, dort vermutlich falsch (P11) |
| P4 Zeile ändern | teilweise | testHandEditShowsInFolderCopyAndPDF prüft Speichern, Kopie, PDF-Text. Langes Drücken und das Blatt selbst prüft kein Test. Eigene Übersetzung kann verloren gehen (P12) |
| P5 Bildstreifen verschieben | teilweise | testMovedStripIsSavedAndCutElsewhere prüft nur Zahlen; „CutElsewhere“ (wirklich anderer Ausschnitt) wird nicht geprüft. Kleiner Fehler N1 |
| P6 Zielsprache am Ergebnis | teilweise | testPageSwitchesFromEnglishToFrench (nachgestellter Dienst, 0 Fotos). Auswahl in der Ansicht ungeprüft. Wirkt erst, wenn `zeilenweise_uebersetzen` veröffentlicht ist; auf dem Sammelzweig fehlt es, bis dahin Fehlermeldung. KI ungeprüft |
| 300 Seiten/Monat | teilweise | testMonthlyPagesCountOnceAndStopAtTheLimit: Doppelte, Grenze, Monatswechsel. Verdrahtung mit der Kamera nur am Quelltext geprüft; Lücken P15 |

## Funde als neue Aufgaben (Inhaber: überall nein)
- **P8 (hoch) Gleiche Wörter: eine Wahl ändert das falsche oder beide.** PageLogic.swift:144 (Schlüssel = Zeile + Wort, ohne Nummer), Models.swift:124, ReadingView.swift:10, PageLogic.swift:34 und 198–203.
  a) „N. N. und N. Meyer“, 1. und 3. „N.“ unsicher: beim ersten „H.“ wählen → „H. N. und H. Meyer“. Das zweite ist nie einzeln wählbar.
  b) „der Sohn der Tür, der alten“, 3. „der“ unsicher; erstes Wort von Hand in „Ein“ ändern, dann „den“ wählen → „Ein Sohn **den** Tür, der alten“ (Nr. 3 fehlt, darum nimmt der Code die erste Stelle).
  c) „den Brief dem Vater“ von Hand geändert (z. B. Großschreibung), im Wort-Detail erst „den“, dann zurück auf „dem“ → „**dem** Brief **den** Vater“. a–c mit einem Nachbau der Regeln durchgerechnet.
  Abnahme: Schlüssel mit Nummer (alte Schlüssel weiter lesbar), Stelle nach Handänderung mitführen, nie auf die erste Stelle ausweichen; je ein Test für a–c.
- **P9 (mittel) Getroffene Wahl lässt sich nicht wieder öffnen oder zurücknehmen.** PageLogic.swift:187 nimmt entschiedene Wörter aus der Liste, nur diese öffnen das Wort-Detail (ReadingView.swift:655, 729–733); LineEditView.swift:104 zeigt „Erste Lesung wiederherstellen“ bei reiner Wortwahl nicht.
  Ablauf: Lesart antippen, zurück, dasselbe Wort antippen → die Zeile klappt nur auf. Zurück geht es nur durch Abtippen. Nennt die KI das gelesene Wort nicht unter `readings` (das Rezept verlangt es nicht), fehlt es auch im Wort-Detail (WordDetailView.swift:41–45).
  Abnahme: entschiedene Wörter bleiben erreichbar, das ursprüngliche Wort steht immer zur Wahl, „Wiederherstellen“ auch nach einer Wortwahl.
- **P10 (hoch, selten) Namenskorrektur verfälscht still das Datum.** PageLogic.swift:361–377: Monat wird am Wortanfang erkannt, auch bei Namen (Marie = März, Julie/Julius = Juli, Maier = Mai, Auguste = August).
  Ablauf: Geburt 1843-03-14 in derselben Zeile, „Marie“ → „Julie“ → Ereignis 1843-**07**-14 in Mappe und kopierter Liste, ohne „?“. Ebenso kann „14 Jahre“ → „19 Jahre“ den Tag ändern (Z. 358).
  Abnahme: nur ganze Monatsnamen und -kürzel; Wörter aus Personennamen nie; Test Marie → Julie lässt das Datum stehen.
- **P11 (mittel) Weiterlesen auf Seite 3–4 landet wahrscheinlich an falscher Stelle.** ReadingView.swift:219–225: Der Sprung erfolgt einmal nach 0,25 s, die Zeilen davor werden erst danach freigestellt. Platzhalter 44 pt (Parts.swift:104, 118), fertige lange Zeilen 88–132 pt (RulerLine.swift:41–61).
  Ablauf: 4 Seiten zu je 30 langen Zeilen, gemerkt Seite 4 Zeile 10 → Zeilen davor wachsen nach dem Sprung, sichtbar ist eine viel frühere Zeile; nach 20 pt Rollen wird diese als Lesestand gespeichert. Der Test merkt es nicht: Beispielzeilen passen bei 15 pt meist in eine Reihe (rund 262–314 von 327 pt; eine Zeile mit 71 Zeichen braucht rund 500). Im Simulator zu belegen.
  Abnahme: Test mit 4 Seiten und Zeilen über 70 Zeichen, gemerkte Zeile nach vollständigem Laden oben (±1).
- **P12 (mittel) Verlust ohne Warnung.** a) „Neues Foto“ im frischen Ergebnis (ReadingView.swift:482 → RootView.swift:121) verwirft Lesung und Handänderungen sofort; „Schließen“ fragt dagegen nach. b) Eigene Übersetzung: eintippen, später in der Zeile eine Lesart ändern, „Neu übersetzen“ → überschrieben (PageLogic.swift:250–265). Der Kommentar „bleiben unangetastet“ stimmt nicht; `byHand` wird gesetzt, aber nie gelesen.
  Abnahme: gleiche Rückfrage wie beim Schließen; eigene Übersetzung bleibt oder es wird gefragt; je ein Test.
- **P13 (hoch, falsche Aussage) Datenschutztexte widersprechen sich, in allen 8 Sprachen.** `q.welcome.foot` und `scan.privacy` sagen, der Lesedienst speichere Fotos nach der Auswertung nicht. Zustimmungsseite (`consent.who.lead`) und Datenschutzseite sagen, er könne Anfragen kurz vorhalten. Auch STORE.md:43, 70 und 136.
  Dazu: `me.data.text` „nur Fotos und Text“ und Datenschutzseite „nur Zielsprache, App-Sprache, Hinweis“: Tatsächlich geht auch das **Land** mit (AnalysisClient.swift:138; Kennung ist genannt); in „Ich“ fehlt der eigene Hinweis. `PrivacyInfo.xcprivacy` nennt nur Fotos, nicht den gesendeten Text und die Kennung. Neben den Zählern überlebt auch die Kennung im Schlüsselbund das Löschen der App; das steht nirgends.
  Abnahme: überall „von uns nicht gespeichert, Dienst kann kurz vorhalten“, Land genannt oder nicht gesendet, Datenblatt ergänzt.
- **P14 (mittel) Sehr blasse oder fleckige Seite: Freistellen macht es schlechter statt aufs Foto auszuweichen.** Ink.swift:143–157. Nachgerechnet am Beispielbild mit künstlicher Störung (kein echtes Papier): Kontrast ab 14 % und Rauschen gut. Bei 7 % erscheint die Tinte deutlich blasser als gewollt (nur 15–19 % der Strichfläche kräftig), erst unter 6 % kommt das Foto. Harte Flecken (30 % dunkler) werden als dicke schwarze Ringe über Wörter gelegt, Hilfslinien auf dem Papier werden zu kräftigen Strichen; die 40-%-Grenze greift nicht.
  Abnahme: Test mit Kontrast 7 % und mit Fleck: lesbar oder Foto-Ausschnitt; Schalter „Originalausschnitt“ je Seite. Am echten Papier ungeprüft.
- **P15 (mittel) Monatszähler.** PageLogic.swift:409–452, RootView.swift:52 und 88. a) Wer im Abo noch gekaufte Paket-Seiten hat, ist nach 300 gesperrt und kann sie nicht nutzen, obwohl „Ich“ sie anzeigt; der Hinweis sagt dazu nichts. b) App löschen und neu laden oder iPhone-Datum einen Monat verstellen → wieder 0 (liegt in den App-Einstellungen, Gratis-Seiten dagegen im Schlüsselbund). Der Vermittler hat nur 30 Anfragen/Minute, keine Monatsgrenze.
  In Ordnung (Quelltext): Fehlschlag und „keine Handschrift“ zählen nicht, Neustart behält den Stand, Sperre auch bei „Neues Foto“, Bezahlseite sagt in allen 8 Sprachen „bis zu 300 Seiten im Monat“ passend zum Code.
  Abnahme: Paket-Seiten nach 300 nutzbar; Zähler im Schlüsselbund, Zurückstellen der Uhr setzt nicht auf 0.

## Kleinere Funde (niedrig)
- N1 PageLogic.swift:232–239: „Zeilen darunter mitverschieben“ um +0,10 und zurück um −0,10: Die unterste Zeile stößt unten an und steht danach rund 0,03 zu hoch.
- N2 ReadingView.swift:514–525: Während einer laufenden Übersetzung eine andere Sprache wählen → sie startet nicht, stattdessen „passt noch nicht zum Wortlaut“; Fehler der ersten Sprache steht unter der zweiten.
- N3 Zustimmung widerrufen, dann Sprache wählen → „Stimmen Sie zu, dann geht es weiter“, aber ohne Knopf. Gefragt wird nur auf dem Weg zur Kamera, und dort kommt ohne freie Seiten zuerst die Bezahlseite (ScanFlow.swift:372–376).
- N4 Rezept zeilenweise.ts setzt kein `detail: "high"`, die Rezepte letter, correction und resale schon. Die App schickt eigens schärfere Fotos (Recipe.swift:97). Wirkung nur mit echten Seiten messbar.
- N5 proxy/src/index.ts:189 kürzt jede Zeile ohne Hinweis auf 300 Zeichen; längere „Zeilen“ werden nur halb übersetzt und gelten als fertig.
- N6 Doppelte Zeilennummern der KI (z. B. Randnotiz) teilen sich alle Änderungen, da die Kennung nur Seite-Zeile ist (Models.swift:87); wird nicht abgefangen.

## Übersetzen in eine andere Sprache: Was verlässt das Gerät?
**Wann:** sofort beim Antippen einer Sprache, wenn dort noch keine Zeile übersetzt ist (ReadingView.swift:521); sonst erst bei „Neu übersetzen“. Wieder öffnen sendet nichts. Beispielseite: nichts. Gleiche Anfrage innerhalb von 14 Tagen: aus dem Zwischenspeicher, nichts.
**An unseren Vermittler (Cloudflare):** heutige Schreibweise aller offenen Zeilen samt Handänderungen, also auch Namen, Orte, Daten (je bis 60 Zeilen pro Anfrage); Ausgangs- und Zielsprache; festes Wort „lines“; Rezeptname; iPhone-Sprache; Land; zufällige Gerätekennung; App-Schlüssel; Name des zugestimmten Dienstes; technisch die IP-Adresse.
**Weiter an OpenAI:** Zeilen, Ausgangs- und Zielsprache, feste Anweisung, Speicherkennung aus Rezept + Sprache; `store: false`. Nicht: Fotos, Abschrift im Original, Titel, Personenliste, Land, Kennung.
**Zustimmung:** ja. Ohne sie bricht der Kern vor dem Versand ab (AnalysisClient.swift:129). Der Satz „geht nur der schon gelesene Text …“ steht auf der Zustimmungsseite in 8 Sprachen und auf der Datenschutzseite. Beim Antippen selbst kommt kein Hinweis mehr. Kein Test prüft „widerrufen → nichts gesendet“ in dieser App.

## Weitere Schwerpunkte
- Übersetzungsfehler: ganze Änderung 1a6becd66 → 6b8119f4a gelesen, keinen gefunden. Beweis nur der Mac-Lauf.
- Alte gespeicherte Daten: neue Felder haben Vorgaben, alte Wahl bleibt lesbar (testPagesFromOlderVersionsKeepTheirChoices). Eine wirklich alte Datenbank wird in keinem Test geöffnet.
- Löschen: Mappe, Fotos, Zwischenspeicher, Abzeichen, Zustimmung, PDF-Reste weg; Zähler bleiben und das steht in der Rückfrage. Nicht genannt: App-Sprache bleibt. Kein Test.
- Rezept abwärtsverträglich: nur Zusätze, alte Felder bleiben (proxy/test/zeilenweise.test.ts). Hier 92 von 98 Vermittler-Tests grün; die 6 übrigen gehören zu Wiederwert und scheitern nur an meiner Kopie ohne dessen Datei. In 51065252907 ist der Schritt „Übersetzungen und Proxy“ grün.
- Liste „Funde der Nachprüfer“ am Quelltext: keine nicht öffentlichen iOS-Felder, keine Erinnerungen, Beispielpreise nur im Test-Bau, Texte in 8 Sprachen vollständig (check_strings OK). Fragebogen-Antwort wirkt. Offen: Beispielpreis Paket 4,99 statt 9,99 € (Kern, nur Bilder), Anbieter-Name auf der Datenschutzseite (Inhaber).
- Am Gerät oder erst mit Bildern prüfbar: Kamera verweigert, kein Netz, große Schrift, dunkel, „Ich“ ganz unten, Bezahlseite, Lineal-Geste. KI-Erkennung ungeprüft (P1).

# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext gelesen; Textlogik, „Namen und Daten“, Datumsangaben und Wortsuche unter Linux nachgerechnet. Kein iPhone, kein Mac, keine echte KI-Antwort.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter grüner Prüflauf bei GitHub | `1a6becd66` (22.12.) | Lauf 51004664740, 29 Tests |
| Letzter Prüflauf überhaupt | `a231529bd` (22.12.) | Lauf 51120941200 **rot**: `testReadingPositionOnFourthPageWithLongLines` („Oben steht 2-18“) |
| Letzter Stand mit grünen Tests laut Commit-Text | `a6c4ed2b8` (26.12., 09:36 UTC) | „87 Tests grün“, kein Lauf dazu bei GitHub |
| Heute | `b3d287f64` (26.12., 17:36 UTC) | **kein Prüflauf**; zehn Commits später, rund 1900 neue Zeilen; 106 Tests im Quelltext |

Pfade ohne Ordner liegen unter `Apps/Zeilenweise/Sources/` oder `Sources/Views/`.

**Urteil: nicht bestanden.** Kein schwerer Mangel. Berichtigungen des Nutzers sind in gesicherten Seiten gut geschützt, P8 bis P15 sind am Quelltext behoben. Es bleiben neun mittlere Mängel; die wichtigsten: Unsicherheit verschwindet beim Teilen (Q1), ein unsicheres Datum steht ohne „?“ da (Q3), Spalten und quer aufgenommene Seiten passen nicht zum Text (Q5, Q6).

## 1. Alte Aufgaben

| ID | Ergebnis | Beleg |
|---|---|---|
| P1 Erkennung an echten Seiten | offen, wartet auf Inhaber | nie gemessen; die Kernleistung bleibt unbelegt |
| P2 Lesart durchziehen | am Quelltext bestanden | PageLogic:416-428, 507-553; nachgerechnet: „Hansen“ → „Jansen“ kommt in Zeile, Person und Ereignis an, Übersetzung gilt als alt. Rest: Q3, K1 |
| P3, P11 Lesestand, auch Seite 3–4 | am Quelltext behoben, letzter GitHub-Lauf dazu war rot | ReadingView:46-128; Test mit vier Seiten und langen Zeilen ist da |
| P4 Zeile von Hand ändern | bestanden | LineEditView:157-165; `testHandEditShowsInFolderCopyAndPDF` (App, Kopie, PDF) |
| P5 Streifen verschieben, N1 | bestanden | PageLogic:479-498; `testMovedStripShowsAnotherPartOfThePhoto`, `testMovingLinesDownAndBackRestoresEveryPlace` |
| P6 andere Zielsprache, neu übersetzen | **abgeschaltet**, wartet auf Inhaber | LineTranslator:10; bietet nur vorhandene Sprachen an, sendet nichts (`testNothingIsSentWhileTheSwitchIsOff`). Store-Text verspricht es nicht. Folge: K1 |
| P7 App-Eintrag bei Apple | offen, wartet auf Inhaber | in UEBERGABE.md weiter als offen geführt |
| P8 gleiche Wörter | bestanden | nachgerechnet: „N. N. und N. Meyer“ → „H. N. und N. Meyer“; drei Tests |
| P9 Wahl zurücknehmen | bestanden | PageLogic:407, 431; WordDetailView:57; `testDecidedWordStaysReachableAndCanBeUndone` |
| P10 Name ändert das Datum | bestanden | `DateWords`; `testChangedNameNeverMovesTheDate`, `testAgeNeverMovesTheDayButTheRealDayDoes` |
| P12 Verlust ohne Warnung | bestanden | RootView:211-246; eigene Übersetzung wird nie überschrieben (PageLogic `store`, nachgerechnet). Rest: Q9 |
| P13 Datenschutztexte | bestanden | App in 8 Sprachen, STORE.md und Datenschutzseite sagen dasselbe; Land, Hinweis und Kennung genannt. Datenblatt für Apple: nur C617.1 fehlt (Q8) |
| P14 blasse, fleckige Seite | am Quelltext bestanden | Ink:189-256, Foto als Ausweg, Schalter „Zeilen als Foto zeigen“; am echten Papier ungeprüft |
| P15 Monatszähler | bestanden | PageCount; drei Tests |
| N2, N3 | ruhen mit P6 | Code ist angepasst |
| N4 feinere Bilder für die KI | offen, wartet auf Inhaber (Kosten) | Rezept ohne `detail` |
| N5 lange Zeilen, N6 doppelte Zeilennummer | bestanden | LineTranslator `pieces`; Models:43-51, `testTwoLinesWithTheSameNumberStaySeparate` |

## 2. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Unsichere Wörter in Abschrift und heutiger Schreibweise | bestanden | gepunktet, mit Lesarten; Leiste „N Wörter prüfen“ |
| Dasselbe in Übersetzung, Kopie, PDF | nicht bestanden | Q1 |
| Nie glatt erfunden | halb | Anweisung an die KI ist streng; App lässt aber Angaben der KI fallen (Q2, Q3) |
| Unlesbare Seite heißt unlesbar | halb | Lücken werden gezählt und gezeigt, die Seite kostet aber (Q4) |
| Reihenfolge der Zeilen, mehrere Seiten | bestanden | Reihenfolge der KI bleibt; Seitenzahl in App und Kopie. PDF: K2 |
| Spalten, Rand, gedrehtes Foto | nicht bestanden | Q5, Q6 |
| Berichtigung bleibt nach Sichern und Neustart | bestanden | als eigener Datensatz neben der Lesung; nachgerechnet: vor und nach dem Sichern gleich |
| Alte Daten | bestanden mit Rest | 29.2.1712 und 31.12.1799 richtig, unmögliche Tage bleiben stehen. Rest: K3 |
| Löschen | bestanden mit Rest | Mappe, Fotos, Änderungen weg, `testDeletingEverythingLeavesNoPagesOrChoices`. Rest: K4 |
| Sicherung | kein eigener Export der Mappe | wird nirgends versprochen; es bleibt die normale iPhone-Sicherung |
| Lebende Personen | bestanden | Hinweis auf der Datenschutzseite; Anbieter-Angaben dort fehlen noch (Inhaber) |
| Bau ohne KI-Adresse | nicht bestanden | Q7 |
| 8 Sprachen | bestanden | `check_strings.py`: Übersetzungen OK |

**Verloren durch den Umbau:** das Lesbarkeits-Lineal (sicher, unsicher, unlesbar je Zeile), Folge ist Q2; das Leselineal (absichtlich entfernt). Sonst nichts.
**Tests:** 29 → 59 → 106. Entfernt nur `testRulerLeavesHalfTheLineAsHandwriting` (Lineal weg) und `testPhotoSwitchShowsTheOriginalCut` (ersetzt durch `testInkIsShownAndThePhotoStaysAvailable`). Nichts abgeschwächt gefunden.

## 3. Mittlere Mängel

### Q1, mittel: Beim Teilen sieht Unsicheres sicher aus
- **Häufigkeit:** bei jeder geteilten Seite mit offenen Wörtern.
- **Ablauf:** Taufeintrag mit unsicherem Tag und Nachnamen, „Kopieren“, „Teilen“ oder „Als PDF teilen“. Nachgerechnet: „den 14. März 1843 Johann Hansen“, ohne Zeichen. Der Fußsatz „Unsichere Stellen bitte im Original prüfen“ sagt nicht, welche.
- Dasselbe in der Übersetzung in der App: Der Text zeigt keine Markierung, nur die Handschrift darüber. Wer die App in einer anderen Sprache als der des Briefs nutzt, sieht die Übersetzung zuerst (Samples:78-83).
- **Ursache:** PageLogic `plainText` und `PDFExport` (ReadingView) fragen die offenen Wörter nicht ab; ReadingView:560.
- **Lösung:** Offene Wörter mit „[?]“ oder Unterstreichung ausgeben, bei Übersetzungen die Zeile kennzeichnen („unsicher: Hansen“).
- **Test:** Kopie und PDF-Text einer Seite mit offenem Wort enthalten das Zeichen; nach der Wahl nicht mehr.

### Q2, mittel: „Diese Zeile ist unsicher“ von der KI wird nirgends gezeigt
- **Ablauf:** Die KI meldet je Zeile sicher, unsicher oder unlesbar. Nennt sie dazu kein einzelnes Wort, steht die Zeile glatt da: nachgerechnet 0 Markierungen, 0 offene Wörter. Seit das Lineal weg ist, liest keine Stelle der App das Feld (`legibility` nur in Models:87-117). Wie oft die KI so antwortet, ist ungeprüft.
- **Lösung:** Zeilen mit „unsicher“ ohne offenes Wort und „unlesbar“ ohne Lücke unter dem Text kennzeichnen und in der Leiste mitzählen; nach Handänderung weg.
- **Test:** Zeile „unsure“ ohne Wörter ist gekennzeichnet und zählt.

### Q3, mittel: Unsicheres Datum steht ohne „?“ in „Namen und Daten“
- **Ablauf:** Tag „14“ ist in der Zeile als unsicher markiert, das Ereignis selbst meldet die KI als sicher. Nachgerechnet: „14. März 1843, Taufe“ ohne „?“, auch in „Liste kopieren“. Bei Personen prüft die App das selbst, bei Datum und Ort nicht (Facts:60-61 gegen :70-72).
- **Lösung:** Ereignis gilt als unsicher, solange in seiner Zeile ein offenes Wort in Datum, Ort, Person oder Zitat vorkommt.
- **Test:** genau dieser Taufeintrag: „?“ da; nach der Wahl weg.

### Q4, mittel: Ganz unlesbare Seite kostet eine von drei Gratis-Seiten
- **Ablauf:** Blasse oder unscharfe Seite, die KI liefert nur „[...]“. Nachgerechnet: gilt als brauchbar (Models:62), zählt und erscheint als Ergebnis.
- **Lösung:** Brauchbar nur, wenn mindestens ein lesbares Wort dasteht. Sonst eigener Hinweis „Seite nicht lesbar, sie zählt nicht“; „Keine Handschrift erkannt“ wäre falsch.
- **Test:** Lesung nur aus Lücken ist nicht brauchbar und zählt nicht.

### Q5, mittel: Kirchenbuch mit Spalten zeigt das falsche Wort
- **Häufigkeit:** Tabellen mit Spalten sind bei Kirchenbüchern und Doppelseiten üblich, und damit wirbt die App.
- **Ablauf:** Jede Zeile hat nur oben und unten, kein links und rechts; der Streifen läuft über die ganze Breite. Nachgerechnet mit zwei Spalten zu je drei Wörtern, gelesen nur die linke: Wort 2 wird in der rechten Spalte gefunden (550–764 statt 130–215). „Welches Wort ist das?“ zeigt dann ein fremdes Wort als Beleg, ebenso „Namen und Daten“.
- **Ursache:** Schema in `zeilenweise.ts` ohne waagerechte Lage, keine Anweisung zu Spalten und Randnotizen; Ink:348-365 verteilt die Wörter immer auf die ganze Breite.
- **Lösung:** `left` und `right` je Zeile liefern lassen, Reihenfolge der Spalten vorgeben, nur in diesem Bereich schneiden und suchen. Bis dahin bei schlecht passender Wortzahl kein Wort markieren, sondern die Zeile zeigen.
- **Test:** Bild mit zwei Spalten: Wort 2 der linken Zeile liegt links; ohne Lage keine Markierung.

### Q6, mittel: Quer gehaltenes iPhone ergibt ein liegendes Foto
- **Häufigkeit:** Postkarten, Urkunden und Doppelseiten sind quer; man dreht dafür das iPhone.
- **Ablauf:** Die Kamera folgt der Drehung nur auf dem iPad (Kern Camera:28-30, 237). Das Foto kommt um 90 Grad gedreht an. Waagerechte Streifen schneiden dann quer durch alle Zeilen, Streifen und Text gehören nicht zusammen. Es gibt keinen Dreh-Knopf, und die KI erfährt nichts. Bilder aus der Fotos-App mit Drehangabe sind in Ordnung (Models:365).
- **Lösung:** Drehung auch auf dem iPhone übernehmen oder vor dem Senden „Drehen“ anbieten. Kern-Änderung, betrifft alle Foto-Apps.
- **Test:** Aufnahme quer ergibt ein Bild, das breiter als hoch ist. Am Gerät prüfen.

### Q7, mittel: Ohne KI-Adresse erscheint ein Beispiel als Ergebnis des eigenen Fotos
- **Ablauf:** Bau ohne Adresse, eigene Seite fotografieren: Es öffnet sich „Fanny an Wilhelm“ mit dem Beispielbild, ohne das Wort „Beispiel“ auf der Leseseite, und lässt sich in die Mappe legen (RootView:231-235, ReadingView:485). Gratis-Seite wird keine verbraucht (RootView:49), verschickt wird nichts.
- **Lösung:** Außerhalb von Fotoläufen „Zurzeit nicht möglich, es wurde nichts verschickt“ zeigen.
- **Test:** ohne Adresse, eigenes Foto: Fehlerhinweis, kein Eintrag, Zähler unverändert.

### Q8, mittel, vor dem Hochladen: Grund C617.1 fehlt
- **Ort:** `Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1. Der Kern liest Dateizeiten (`AI/ResultCache.swift`:40, 62-65).
- **Lösung:** Dateizeiten mit C617.1 eintragen. **Test:** `testPrivacyManifestNamesEverythingSent` um beide Gründe erweitern.

### Q9, mittel: Frische Lesung geht verloren, wenn iOS die App im Hintergrund beendet
- **Ablauf:** Seite gelesen, Wörter berichtigt, noch nicht „In die Mappe“ getippt, dann länger in einer anderen App nachgeschlagen. Beendet iOS die App, sind Lesung, Berichtigungen und das Kamerafoto weg; die Seite ist verbraucht. Gesichert wird im Hintergrund nur eine Seite aus der Mappe (ReadingView:266). Wie oft iOS das tut, ist hier nicht messbar.
- **Lösung:** beim Wechsel in den Hintergrund als Entwurf sichern und beim nächsten Start anbieten.
- **Test:** Entwurf mit Änderungen schreiben, neu laden: gleicher Text, gleiche Wahl.

## 4. Kleine Mängel

| ID | Mangel | Lösung |
|---|---|---|
| K1 | Nach jeder Berichtigung steht an der Übersetzung dauerhaft „mit alter Lesart“, auch in Kopie und PDF. Neu übersetzen ist aus. Stimmt die Übersetzung noch, lässt sich das nicht bestätigen: Sichern ohne Textänderung hilft nicht (nachgerechnet) | in „Zeile ändern“ ein Tipp „Übersetzung passt“ |
| K2 | PDF mehrerer Seiten: Zeile 1 kommt mehrfach vor, ohne Seitenzahl; die Kopie schreibt „2/1“ | Seitenzahl wie in der App |
| K3 | „1843-03“ und der 29.2.1700 (im alten Kalender gültig) erscheinen in Rohform. Die Anweisung sagt nichts zu „7ber“ = September, Festtagen, Revolutionskalender und altem Kalender | „März 1843“ schreiben; in der Anweisung: Umgerechnetes als unsicher melden |
| K4 | „Seite löschen“ sagt „Seite und Fotos löschen“. Die gelesene Antwort (Text ohne Foto) bleibt im Zwischenspeicher, bis 80 neuere da sind oder alles gelöscht wird; nach 14 Tagen wird sie nur nicht mehr benutzt (ResultCache:38-70) | Eintrag mitlöschen, abgelaufene Dateien entfernen (Kern) |
| K5 | „? = Datum nur erschlossen“ steht auch bei unsicheren Namen; ein vom Nutzer entschiedener Name behält das „?“ | „? = unsicher, bitte im Original prüfen“; nach der Wahl entfernen |
| K6 | Scheitert das Sichern (Speicher voll), geschieht beim Tippen auf „In die Mappe“ nichts (ReadingView `save`, RootView:253) | Hinweis zeigen |
| K7 | Datenschutzseite nennt einen Menüpunkt „Abo, Rechtliches, Daten löschen“, den es nicht mehr gibt | „Ich“ → „Alle Daten löschen“ |

## 5. Vor der Freigabe

- **Rezept:** Auf dem Sammelzweig (`870de4ef4`) liegt noch die alte Fassung ohne genaue Wortstelle und ohne Zeile je Ereignis. Wird sie benutzt, sind gleiche Wörter einer Zeile nicht einzeln wählbar und Ereignisse schlechter zuzuordnen; die App fällt sauber auf „Zeile ändern“ zurück. Fassung 2 vor dem Hochladen veröffentlichen, am besten gleich mit Q5 und K3.
- **Voller GitHub-Testlauf** auf dem Endstand, der letzte war rot.
- **Store-Text:** verspricht nichts Abgeschaltetes. „Unsichere Wörter sind gepunktet unterstrichen“ stimmt in der Übersetzung nicht (Q1). „Liest Kurrent, Sütterlin, Kirchenbuch-Latein“ ist bis P1 unbelegt.

**Wichtigste fehlende Tests:** (1) Kopie und PDF zeigen offene Wörter, (2) unsicheres Datum trägt „?“, (3) nur Lücken kostet nichts, (4) zwei Spalten, (5) liegendes Foto, (6) ohne KI-Adresse kein Beispiel, (7) Zeile „unsicher“ ohne Wort, (8) PDF mit zwei Seiten, (9) Entwurf übersteht das Beenden.

**Nicht prüfbar:** Lesegüte und Zeilenlage an echten Seiten (P1), Kamera quer am Gerät, Vorlesen, Verhalten bei wenig Speicher, Bezahlen. Tests des Vermittlers liefen hier nicht (Pakete fehlen im Arbeitsbaum). **Wartet auf Fotos:** Leseseite, Wort-Detail, „Zeile ändern“, „Namen und Daten“, Mappe, größte Schrift, dunkel.

---

# 28.12., Funktion nach Lauf 1

**Stand:** `5aff1c7a9c9057156aad761c9c342cf6050ccccf` gegen `b3d287f64fcf6d6b25b9b5e122901c2596be721a`. Geprüft: ganzer Unterschied an App, Kern, Rezept und Tests gelesen, Rechenteil unter Linux nachgerechnet, Übersetzungen (8 Sprachen: OK). Der Bericht des Bauers galt als Behauptung.

**Urteil: NICHT bestanden, knapp.** Q1–Q4 und Q7–Q9 sind behoben. Q5 ist behoben, bringt aber einen neuen Fehler mit (N1, mittel). Q6 ist für die Rückkamera richtig gedacht, aber so nicht reif für alle Apps (N2, mittel, betrifft Selfie-Apps). Keine Funktion verloren, kein Test abgeschwächt.

## 1. Die alten Punkte

| ID | Ergebnis | Beleg |
|---|---|---|
| Q1 | **behoben** | Kopie, Teilen und PDF benutzen dieselbe Funktion (`Doubt.swift` `written`, `writtenTranslation`; PageLogic `plainText`; ReadingView `PDFExport`). Nachgerechnet: „den 14 [?]. März 1843 Johann Hansen [?]“ in allen drei Fassungen, Titel, Liste, dazu die Erklärung. In der App: Wort gepunktet, in der Übersetzung unter dem Satz |
| Q1 nach Handänderung | **behoben** | Nachgerechnet: „, Bauer“ ergänzt: 14 und Hansen behalten ihr Zeichen. Hansen durch Jansen ersetzt: Zeichen weg, die 14 behält es. Nur Übersetzung geändert: Hinweis der Zeile bleibt |
| Q2 | **behoben** | Zeile „unsicher“ ohne Wort: Hinweis in der Zeile, zählt unten, steht in jeder Ausfuhr; nach eigener Berichtigung des Textes weg |
| Q3, K5 | **behoben** | „14. März 1843 [?]“, bis Tag, Monat, Jahr und Name entschieden sind. Rest siehe R1 |
| Q4 | **behoben** | Nur Lücken: nicht brauchbar, eigener Hinweis, zählt nicht (Models `isUsable`, Recipe `counts`, `rejection`) |
| Q5 | **behoben, mit neuem Fehler N1** | Rezept liefert linken und rechten Rand; Nachbarspalte wird ausgeblendet; passt die Aufteilung nicht, wird nichts markiert |
| Q6 | **Rückkamera behoben (nur gelesen)** | siehe N2 und Abschnitt 3 |
| Q7 | **behoben** | Beispiel nur in Fotoläufen (ZeilenweiseApp `demoResult`), sonst „Zurzeit nicht möglich. Es wurde nichts verschickt.“ |
| Q8 | **behoben** | C617.1 eingetragen, Test vergleicht beide Gründe genau |
| Q9 | **behoben** | siehe Abschnitt 4 |
| K1 | behoben | „Übersetzung passt“ gilt mit „Sichern“; eine neue Änderung fragt neu |
| K2 | behoben | „2/1“ in Kopie und PDF aus derselben Funktion |
| K3 | behoben | „März 1843“, „29. Februar 1700“; der 30.2. und der 29.2.1843 bleiben roh. Rezept regelt 7ber, Festtage, alten Kalender |
| K4 | behoben | Antwort der Seite und abgelaufene Einträge werden mitgelöscht |
| K6 | behoben | Hinweis, kein halber Eintrag, Entwurf bleibt |
| K7 | behoben | Menüpunkt stimmt, Entwurf ist genannt |

## 2. Neue Fehler

### N1, mittel: Der Streifen kann die letzten Buchstaben einer Zeile abschneiden
- **Ablauf:** Die App glaubt dem linken und rechten Rand der KI mit nur 1 % Spielraum (Models `span`) und wendet ihn auf **jede** Zeile an, auch im gewöhnlichen Brief ohne Spalten. Alles außerhalb wird aus der Zeile gelöscht (LineCut `limit`), und der gezeigte Teil des Streifens endet dort (`row`, `inkEnd`).
- **Nachgerechnet:** Rand 4 % zu knapp: vom letzten Wort bleiben 49 von 91 Bildpunkten Breite. 12 % zu knapp: gar kein Wort mehr gefunden. Vorher stand die Zeile immer ganz da.
- **Häufigkeit:** Ortsangaben der KI sind Schätzungen; Abweichungen von mehr als 1 % sind zu erwarten. An echten Seiten nicht gemessen (P1).
- **Schaden:** Der Beleg aus dem Original ist unvollständig, das letzte oder erste Wort lässt sich nicht nachprüfen. Das ist der Kern der App.
- **Lösung:** Rand nur anwenden, wenn auf gleicher Höhe eine andere Zeile derselben Seite daneben steht. Dann an der Lücke zwischen den Spalten trennen, nicht am genannten Wert. Sonst ganze Breite.
- **Test:** Einspaltige Zeile mit Rand 4 % zu knapp: ganze Tinte und alle Wörter bleiben. Die Beispiele tragen alle 0 bis 1 oder genaue Werte und decken das nicht auf.

### N2, mittel, nur Selfie-Apps: Hochkant-Selfie kann auf iPhone 17 liegend ankommen
- **Ablauf:** `CaptureRotation.angle` nimmt fest an: 0 und 180 Grad heißt quer. Laut Entwicklerforum meldet die Frontkamera des iPhone 17 Pro schon im Hochformat 0 Grad. Der Kern hält das für quer und stellt von „wie bisher“ auf 0 um. Apple dreht die Fotos dieser Kamera ab Werk schon auf die alte Lage; dann ist 0 falsch. Ein fremdes Projekt hat genau deshalb den Winkel dieses Bausteins wieder ausgebaut.
- **Quellen:** [Apple-Forum 813548](https://developer.apple.com/forums/thread/813548), [verified, Änderung 15](https://github.com/mattrickslauer/verified/pull/15), [Apple zum Ausgleich](https://developer.apple.com/documentation/avfoundation/avcapturephotooutput/iscamerasensororientationcompensationenabled). Forum nur als Suchauszug gelesen. Ob es bei uns eintritt, zeigt nur ein Gerät.
- **Zeilenweise selbst** startet mit der Rückkamera und ist kaum betroffen; Apps mit Selfie im Hochformat wären es bei jedem Foto.
- **Lösung:** Frontkamera auf dem iPhone ausnehmen (Winkel wie bisher). Test: Frontkamera, Winkel 0, bleibt beim üblichen Winkel.

### Klein
- **R1 (Rest zu Q3), klein bestätigt:** Von Hand geänderter Name behält das „?“ in „Namen und Daten“ (nachgerechnet: „Johann Jansen [?]“). Zu vorsichtig, keine falsche Aussage. Lösung: Handänderung am Namen wie eine Wahl werten.
- **R2:** Startseite und Vorschau der Mappe zeigen offene Wörter ohne Zeichen. Keine Ausfuhr, ein Tipp führt zur gekennzeichneten Seite.
- **R3:** Reicht der Speicher schon für den Entwurf nicht, geschieht das still. Fehlt nur ein Foto, kommt die Seite aus dem Entwurf ohne dieses Foto in die Mappe, ohne Hinweis.
- **R4:** Wird das nachträgliche Übersetzen je eingeschaltet, löscht K4 diese Antworten nicht mit. Heute aus.

## 3. Kern-Änderung `d2bebb49e`: für alle Apps?

| Fall | Ergebnis (gelesen, nicht am Gerät) |
|---|---|
| Vorschau | unverändert; auf dem iPhone wird sie nicht gedreht |
| Hochformat, Rückkamera | unverändert, Winkel wie bisher, auch nach einem Querfoto |
| iPad | Winkel wie vorher |
| Entfernungsmessung | bleibt im Hochformat, also bei Querhaltung weiter liegend |
| Rahmen und Zuschnitt | der Kern schneidet nach der Aufnahme nichts am Rahmen zu; ein Querfoto bricht dort nichts. Einen eigenen Dokumentenscan hat der Kern nicht |
| Frontkamera | **Risiko, N2** |
| Gerät flach über dem Tisch | **Risiko:** Flach ist die Lage nicht messbar, es gilt die zuletzt erkannte. War das iPhone kurz vorher quer, wird ein hochkant gemeintes Foto gedreht. Bisher war es dort immer hochkant. Betrifft alle Apps, die Papier von oben fotografieren |

**Empfehlung: noch nicht in alle Apps übernehmen.** Erst Frontkamera ausnehmen, dann Gerätetest, dann ja. Die Alternative ist ein Knopf „Drehen“ nach der Aufnahme: Er hilft auch im flachen Fall und bei falsch gedrehten Bildern aus der Fotos-App.
**Gerätetest:** (1) hochkant, links quer, rechts quer; (2) flach über dem Tisch, direkt nach dem Öffnen und nach vorherigem Querhalten; (3) Selfie hochkant auf iPhone 16 und 17; (4) iPad quer.

## 4. Entwurf (Q9)

- **Zwei Entwürfe:** gibt es nicht. Eine neue Lesung ersetzt den alten. Beim Start muss man aber erst „Weiterlesen“ oder „Verwerfen“ wählen, er geht also nicht unbemerkt verloren.
- **Alle Daten löschen:** löscht Entwurf samt Fotos (MeView `deleteAll`, Test vorhanden).
- **Voller Speicher:** Ablegen in der Mappe meldet den Fehler, die Lesung bleibt offen. Der Entwurf selbst scheitert still (R3).
- Beendet iOS die App, während noch Fotos geschrieben werden, fehlen einzelne Fotos; Text und Änderungen stehen sofort. Zählt beim Weiterlesen nicht erneut.

## 5. Tests und Lauf

- **Geänderte alte Tests:** „unlesbar“ heißt jetzt „unleserlich“ (Wortwahl, richtig), zwei Tests wurden strenger. Nichts abgeschwächt oder entfernt.
- **Ansichten gelesen:** keine Typ- oder Übersetzungsfehler gefunden; das ersetzt keinen Bau.
- **Lauf 52209031230** (`a15d24488`, App-Code gleich `5aff1c7a9`): Übersetzungen und Vermittler grün. Kern-Tests und App-Bau standen bei Abgabe noch in der Warteschlange, also **nicht belegt**.
- **Fehlende Tests:** N1, N2, Entwurf ohne Foto.
- **Vor dem Hochladen:** Rezept Fassung 3 übernehmen und veröffentlichen, `zeilenweise_uebersetzen` nicht.

**Nicht prüfbar:** Güte der KI-Ränder und Lesung an echten Seiten, Kamera am Gerät, Entwurf nach echtem Beenden, fertiges PDF. **Wartet auf Fotos:** Leseseite mit Zeilenhinweis, „Zeile ändern“ mit „Übersetzung passt“, Entwurf-Hinweis, untere Leiste mit drei Hinweisen in größter Schrift.

---

# 28.12., Funktion nach Runde 2

**Stand:** `5451030c8ad82d4776de2c9816c5aa53e7e784b5` gegen `5aff1c7a9c9057156aad761c9c342cf6050ccccf`. Unterschied ganz gelesen, Spalten-Rechnung unter Linux mit eigenen Fällen nachgerechnet, 8 Sprachen OK.

**Urteil: Funktion BESTANDEN**, vorbehaltlich Bau und Tests auf dem Mac sowie Gerätetest der Kamera. N1 und N2 sind behoben, kein schwerer oder mittlerer Mangel offen. Vier kleine Punkte bleiben, N3 sollte vor dem Einreichen mit hinein.

## 1. Die offenen Punkte

| ID | Ergebnis | Beleg |
|---|---|---|
| N1 | **behoben** | Ohne Nachbarspalte bleibt die ganze Breite. Nachgerechnet: Rand 4 % zu knapp, alle 5 Wörter zu 100 % da. Zwei Spalten, Rand 8 % zu knapp: eigene 100 %, fremde 0 %. Ausnahme siehe N3 |
| N2 | **behoben (gelesen)** | Auf dem iPhone bleibt die Frontkamera immer beim üblichen Winkel (Camera `angle`, `isFront`), Test vorhanden. iPad wie vorher |
| R1 | behoben | Geänderter Name verliert das „?“; ein noch offenes Wort im Namen hält es weiter |
| R2 | behoben | Start und Mappe benutzen dieselben Zeichen (`preview`), auch im Titel |
| R3 | behoben | Hinweis sofort, fehlende Fotos werden beim Weiterlesen genannt |
| R4 | behoben | Löschen nimmt auch zwischengespeicherte Übersetzungen, Ausschnitte und Ausfuhren mit |

## 2. Knopf „Foto drehen“

- **Dreht nur das richtige Foto:** ja, immer das zuletzt aufgenommene, das groß daneben steht. Die anderen bleiben unberührt.
- **Streifen und Text passen danach:** ja, nach dem Quelltext. Gedreht wird die Lage-Angabe. Vor dem Senden, beim Ausschneiden und beim Ablegen zeichnet die App das Bild aufrecht (`ImagePrep.resized`, `LineGeometry.upright`). KI, Streifen, Mappe und Entwurf bekommen also dasselbe Bild.
- **Vierte Seite erst nach Tipp:** richtig so, sonst ließe sie sich nicht drehen. Der Text dazu passt aber nicht, siehe R5.

## 3. Neue Punkte, alle klein

- **N3, klein, aber Kern der App:** Das erste oder letzte Wort kann im Streifen fehlen, wenn die Trennung eine Wortlücke für die Spaltenlücke hält (Columns `cut`). Die Aussage „nie ein Strich“ gilt also nicht immer.
  - Fall A, Briefschluss: Gruß links, Name rechts etwas tiefer, die Höhen überschneiden sich um mehr als 20 %. Steht der Name selbst nicht im Streifen, wird die letzte Wortlücke zur „Spalte“. Nachgerechnet: letztes Wort 0 %, Ergebnis gilt trotzdem als sicher. Umgekehrt fehlt beim Namen das erste Wort.
  - Fall B, Register: Betrag weit rechts in der eigenen Zelle, schmale Lücke zur nächsten Spalte. Nachgerechnet: Betrag weg.
  - Häufigkeit nicht gemessen; in den mitgelieferten Beispielen kommt es nicht vor. Der Text bleibt richtig, das ganze Foto ist erreichbar. Zeigen echte Seiten es öfter, ist es mittel.
  - **Lösung:** Nur trennen, wenn jenseits der Lücke auch Tinte am Platz der Nachbarspalte steht und keine Tinte weit innerhalb des eigenen Bereichs verloren geht. Sonst ganz lassen und als unsicher werten.
  - **Test:** Wörter bei 5–18, 20–32 und 34–40 %, Nachbar genannt ab 69 %, dort keine Tinte: alle drei Wörter bleiben.
- **R5:** Nach der vierten Seite steht oben wieder „Seite fotografieren“ mit den Foto-Tipps, während der Auslöser grau ist (CaptureView `currentExtra ?? title`). Der Knopf „Auswerten“ ist da, der Weg also klar genug. Besser: „Alle 4 Seiten sind da“.
- **R6:** Nur das letzte Foto lässt sich drehen. Wer Seite 1 erst nach Seite 2 als liegend erkennt, muss Seite 1 entfernen und neu aufnehmen; sie steht dann hinten, und die Seitenfolge stimmt nicht. Besser: Tipp auf ein kleines Bild wählt es zum Drehen aus.
- **R7:** Vier kleine Bilder und „Auswerten“ in einer Reihe gab es bisher nie. Gerechnet etwa 380 Punkte breit, das iPhone SE hat 375. Auf Fotos und in größter Schrift ansehen.

## 4. Kern `d2bebb49e` + `fd3e1f734`: für alle Apps?

**Ändert sich sonst nichts?** Nach dem Quelltext ja, mit einer Einschränkung:
- Der Knopf ist in der Voreinstellung aus. Ohne ihn endet die Aufnahme wie bisher, die neue Sperre des Auslösers greift nie. Der neue Einstellwert steht am Ende und hat eine Vorgabe, andere Apps müssen nichts ändern.
- Vorschau, Hochformat, Frontkamera, iPad und Entfernungsmessung verhalten sich wie vorher.
- **Einschränkung, flach über dem Tisch:** Auch dort gilt „Drehung der Rückkamera“, aber manchmal ungewollt: Das iPhone nimmt die zuletzt erkannte Lage. Ein hochkant gemeintes Foto kann liegend ankommen, was bisher nicht vorkam.

**Empfehlung: JA, beide Änderungen zusammen in alle Apps übernehmen, sobald der Gerätetest bestanden ist.** Nie `d2bebb49e` allein. Apps, die Papier oder Etiketten von oben fotografieren, sollten „Foto drehen“ einschalten; das wirkt nur, wenn die App nicht gleich nach dem ersten Foto auswertet.
**Gerätetest:** (1) Rückkamera hochkant, links quer, rechts quer, danach wieder hochkant; (2) flach über dem Tisch, gleich nach dem Öffnen und direkt nach Querhalten, je fünfmal; (3) Selfie hochkant auf iPhone 16 und 17; (4) iPad quer. Kommt bei (2) ein hochkant gehaltenes Foto öfter liegend an, erst nachbessern.

## 5. Tests und Lauf

- Alte Tests an die neue Trennung angepasst, keine Aussage abgeschwächt. Neu und sinnvoll: 121 ungenaue Ränder, Tabellenlinie, Frontkamera, Vierteldrehung aus allen acht Lagen, Entwurf ohne Platz. Es fehlt der Fall aus N3.
- **Verlorene Funktionen:** keine.
- **Lauf 52210943241** (`a76af6712`): Übersetzungen und Vermittler grün, Kern-Tests und App-Bau noch in der Warteschlange. Der Lauf 52209031230 davor wurde abgebrochen. **Oberfläche, Kamera und Entwurf sind damit noch nie übersetzt worden.** Beim Lesen keine Typfehler gefunden.

**Nicht prüfbar:** Kamera und Knopf am Gerät, Ränder der KI an echten Seiten, fertiges PDF. **Wartet auf Fotos:** Start und Mappe mit „[?]“; der Knopf erscheint im Fotosatz voraussichtlich nicht.
