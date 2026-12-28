# Rasenrat, Nachprüfung

# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext gelesen; Mengenrechner, Kalender, Rat nach Befund und Plan-Text aus den echten Dateien unter Linux übersetzt und durchgerechnet. Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Vor dem Umbau | `ab5f55d10` | 18 Tests im Quelltext |
| Letzter Stand mit grünen Tests laut Commit-Text | `deac4208963c795bb3e476b9c23c8756d542ca9e` (25.12.) | „39 Tests gruen“, kein Lauf dazu bei GitHub |
| Heute | `c4f2e56e0494bea1fadcdd52c7d12d738759cc71` (26.12., Spitze von `claude/rasenrat-leitbild`) | **kein Prüflauf bei GitHub**; danach gebaut und „ungetestet“; 42 Tests im Quelltext |

Pfade ohne Ordner liegen unter `Apps/Rasenrat/Sources/` oder `Sources/Views/`. „alt“ = schon vor dem Umbau so. Einen älteren Funktionsbericht (`koordination/pruefung-apps/Rasenrat.md`) gibt es nicht, also auch keine offenen Aufgaben daraus; `design/Rasenrat.md` enthält nur Gestaltung.

**Urteil: noch nicht bestanden.** Kein schwerer Mangel, keine Hauptfunktion verloren. Der Rechner rechnet richtig. Zehn mittlere Mängel, alle schon vor dem Umbau vorhanden: Der Rat nach dem Foto passt oft nicht zu Ursache, Jahreszeit und schon Erledigtem, und Hinweise auf Giftpflanzen und Gießverbote fehlen.

## 1. Funktionen vorher und heute

| Funktion | Heute | Ergebnis, Beleg |
|---|---|---|
| Rasen oder Unkraut fotografieren, bis zu drei Fotos, Beschreibung | da | bestanden, RootView:57-79, Recipe:67-97 |
| Befund: vier Merkmale in Stufen, Ursachen mit Probe, Grenzen des Fotos | da, Einzelheiten auf eigener Seite | bestanden, CheckResultView:367-440 |
| Hauptschritt mit Menge und Zeitfenster | da, dazu Vorarbeit und Schattenrasen | Funktion da, M2 bis M4 |
| Stellen, Vorher und Jetzt, Nachfotos gratis | da | bestanden, RecordsView:95-166; Rest M9 |
| Kalender mit Haken, Tagebuch, Erinnerungen, Plan teilen | da; Haken jetzt je Zeitfenster | Funktion da, M5, M6 |
| Mengenrechner gratis | da | bestanden, Abschnitt 2 |
| Von „Bodentest“ direkt zum Kalkrechner | nur noch ein Satz, wo er steht | klein, StepView:171 |
| Unkraut-Liste, Abzeichen, Sicherung, Löschen, Abo, Wiederherstellen | da | bestanden, WeedsView, ProfileScreen, RasenPaywall |

## 2. Was gerechnet und geprüft wurde

| Punkt | Ergebnis |
|---|---|
| 200.000 Zufallsfälle (Dünger, Nachsaat, Neuansaat, Kalk, Wasser; 5 bis 20.000 m²) | bestanden: Menge und Warnschwelle in allen Fällen richtig. Anzeige in kg auf 0,1 gerundet, höchstens rund 5 % zu viel |
| Stickstoff im Jahr | Vorgabe 25 g/m² in drei Gaben: 15 g N/m² bei 20 % Stickstoff, 21 g bei 28 %. Die App fragt nicht nach dem Gehalt und kennt keine Jahressumme (K1) |
| Sand | gibt es im Rechner nicht, wird auch nirgends versprochen |
| Kalk ohne Test | bestanden: im Plan nie eine Menge (StepPlan.make), im Rechner steht „Nur kalken, wenn der Bodentest einen zu niedrigen pH-Wert zeigt“ immer da |
| Eisensulfat | bestanden, soweit angeboten: der KI verboten (lawn.ts:97), keine Menge, kein Rechner. Kein Hinweis für Nutzer (K2) |
| Essig, Salz, kochendes Wasser, Unkrautvernichter | bestanden: der KI verboten (lawn.ts:97-99), in der App abgeraten (`weeds.nochem`) |
| Südhalbkugel, Klima | bestanden: Monate um sechs verschoben, Fenster über den Jahreswechsel richtig ([12, 1, 2]) |
| Frost | bestanden: Düngen und Säen erst ab 10 °C Boden, Winterruhe |
| Zustand in Stufen | bestanden: Wort und Balken, keine Note, kein Prozent |
| Unsicherheit bei Unkraut | in der Einzelansicht bestanden (Components:203), in der Liste nicht (K3) |
| Sprachen | **nicht bestanden:** nur Deutsch und Englisch. Bauaufgabe: Französisch, Spanisch, Italienisch, Niederländisch, Portugiesisch, Polnisch (der Kern hat alle acht), dazu `project.yml`, `AppLocale.homes` und die Beispieldaten |
| Leere Versprechen | keine schweren; „Eine Mitteilung für jeden Schritt“ siehe M6, „den ersten Schritt mit Menge“ siehe K4 |
| Tests | keiner entfernt oder abgeschwächt; Vermittler-Tests zum Rezept `lawn` 3 von 3 grün |

## 3. Mittlere Mängel

### M1: Bau ohne KI-Adresse speichert das Beispiel als eigenen Befund (alt)
- **Ablauf:** Eigenes Foto auswerten, ohne Adresse im Bau. Es erscheint „Moos und kahle Erde am Zaun“, mit Schild „Beispiel“. Der Befund wird aber mit dem eigenen Foto gespeichert (CheckResultView:211-222) und steht danach ohne Schild in Befunden, Start und Kalender („Moos ausrechen“). Auch ein Unkrautfoto bekommt den Rasen-Befund. Eine Gratis-Prüfung ist verbraucht (RootView:60).
- **Häufigkeit:** in jedem Bau ohne Adresse, z. B. alle aus `testapps-bauen.yml`.
- **Lösung:** Beispiel nur für Bildschirmfotos an `CoreServices` geben (RasenratApp:13); sonst „Zurzeit nicht möglich, es wurde nichts verschickt“, nichts speichern, nichts zählen.
- **Test:** ohne Adresse und ohne `-seedDemo`: Fehler statt Ergebnis, kein `LawnCheck`, Zähler unverändert.

### M2: Gelber Rasen heißt immer „düngen“, auch bei Trockenheit und direkt nach dem Düngen (alt)
- **Ablauf A:** Gelbe Flecken, wahrscheinlichste Ursache Trockenheit oder Hundeurin. Gerechnet für Juni, 150 m²: „Das hilft jetzt: Sommerdünger 3,8 kg“. Dünger auf trockenen Rasen verbrennt ihn, das sagt die App selbst (`calc.hint.fertilizer`).
- **Ablauf B:** Im April gedüngt und abgehakt, danach gelbe Stellen, Foto: wieder „Das hilft jetzt: Frühjahrsdünger 3,8 kg“.
- **Ablauf C:** „Gedüngt“ über den Hauptknopf „Arbeit eintragen“ eingetragen: Start und Kalender verlangen die volle Menge weiter.
- **Ursache:** `MainStep.taskFor` (LawnLogic:257) sieht nur das Problem, nicht `cause.kind`; `HelpNow.make` (CheckResultView:245) kennt weder Haken noch Tagebuch. Ebenso führen braune Flecken mit Ursache Pilz zu „Richtig wässern“.
- **Lösung:** Dünger nur bei Ursache „nutrients“; sonst die Probe zeigen oder zur Ursache passend raten. Bei Haken oder Tagebuch-Eintrag „Gedüngt“ in den letzten sechs Wochen keine neue Düngermenge, sondern „Zuletzt gedüngt am …“.
- **Test:** `yellowing` mit `drought`, `animals`, `heat` ergibt nie `feed_*`; nach Haken oder Eintrag keine Menge.

### M3: Rat im falschen Monat (alt, durch die Zeile „Das hilft im …“ jetzt deutlicher)
- **Gerechnet:** Trockenheit im April, Mai, September oder Oktober: „Das hilft im Juni: Richtig wässern 2.250 l“. Falsch gemäht im Mai bis September: „Das hilft im Oktober: Letzter Schnitt“. Unkraut im Juli bis Oktober: „Das hilft im Mai: Unkraut ausstechen“.
- **Häufigkeit:** trockene Frühjahre, zu kurz gemähter Rasen und Unkraut im Sommer sind Alltag.
- **Lösung:** Wässern und Ausstechen gelten bei passendem Befund sofort (April bis Oktober, Südhalbkugel verschoben); für „mowing“ ein eigener Rat (höher mähen, Messer schärfen) statt erster oder letzter Schnitt.
- **Test:** Tabelle Problem mal Monat; `drought`, `weeds`, `mowing` in der Wachstumszeit immer 0 Monate entfernt.

### M4: „Neuer Rasen“ soll ganz neu eingesät werden (alt)
- **Ablauf:** Im Fragebogen „Neuer Rasen: Gesät oder verlegt im letzten Jahr“ wählen, 150 m². Der Kalender nennt im April, Mai und September als „Wichtig für dich“ Nachsäen mit 3,8 kg (25 g/m², Neuansaat), auch auf Rollrasen. Eine kahle Stelle von 10 m² bekommt ebenfalls 3,8 kg statt 200 g, weil `allowsSpot` nur bei Nachsaat gilt (StepLogic:190, LawnLogic:140-143).
- **Lösung:** Auch bei neuem Rasen Nachsaat, nur für Lücken und mit Stelle; Neuansaat bleibt im Rechner.
- **Test:** `use = new`, Stelle „Am Zaun“: 200 g; ohne Lücken kein Nachsäen als Schwerpunkt.

### M5: Geteilter Plan nennt den Herbstdünger zweimal mit voller Menge (alt)
- **Ablauf:** „Plan teilen“. Gerechnet: September „Herbstdünger (3,8 kg)“ und Oktober „Herbstdünger (3,8 kg)“, gemeint ist eine Gabe. Ebenso Nachsäen im April und Mai. Beim Wasser steht „2.250 l“ ohne „pro Woche“.
- **Häufigkeit:** bei jedem geteilten oder gedruckten Plan. Wer danach arbeitet, düngt viermal statt dreimal.
- **Ursache:** `PlanText.make` (CareCalendarView:411) listet je Monat statt je Zeitfenster.
- **Lösung:** Menge nur im ersten Monat, im zweiten „falls noch nicht erledigt“; Wasser mit „pro Woche“.
- **Test:** Im Plan-Text steht jede Düngermenge genau einmal, also dreimal im Jahr.

### M6: Erinnerungen enden nach einem Jahr und folgen Änderungen nicht (alt)
- **Ablauf:** Schalter einmal einschalten. Je Schritt wird genau ein Termin geplant, danach nie wieder (RasenratApp:54-70, einziger Aufruf Components:416). Ab dem zweiten Jahr kommt nichts mehr, der Schalter steht weiter auf „an“. Neues Klima, andere Nutzung oder ein Befund „Engerlinge“ ändern den Kalender, die Erinnerungen bleiben die alten.
- **Lösung:** Bei jedem Start und bei jeder Änderung von Plan oder Angaben neu planen, wenn der Schalter an ist; erledigte Fenster auslassen.
- **Test:** Planung nach 13 Monaten und nach Klimawechsel prüfen.

### M7: Kein Schutz bei Giftpflanzen und Pilzen (alt)
- **Ablauf:** Jakobskreuzkraut, Herbstzeitlose oder einen Pilz im Rasen fotografieren. Die App nennt Namen und „Von Hand ausstechen“, ohne ein Wort zu Gift, Handschuhen, Kindern, Tieren oder Verzehr. Weder die KI-Anweisung (lawn.ts:91-116) noch das Format noch `WeedInfo` (Components:192) kennen das. „Harmlos“ oder „essbar“ sagt die App selbst nirgends, der KI ist es aber auch nicht verboten.
- **Häufigkeit:** Pilze im Rasen jeden Herbst; Zielgruppe sind Familien mit Kindern und Hund.
- **Lösung:** Pflichtfeld „giftig: ja, möglich, nicht bekannt“, Regel „nie als harmlos oder essbar bezeichnen, Pilze nie bestimmen“; feste Liste in der App nach botanischem Namen (Senecio, Colchicum); fester Satz unter jeder Bestimmung: „Nie nach dieser Bestimmung essen oder verfüttern.“ Bei Gift: Handschuhe, Kinder und Tiere fernhalten, nicht in Heu oder Futter. Im Notfall Giftnotruf.
- **Test:** Senecio jacobaea und Colchicum autumnale zeigen den Warnsatz auch ohne Angabe der KI; Vermittler-Test auf beide Regeln.

### M8: „Jetzt richtig wässern, 2.250 l pro Woche“ ohne Wort zu Gießverbot und Regen (alt)
- **Ablauf:** Juni bis August steht der Schritt auf Start, Kalender und in der Erinnerung. Viele Landkreise verbieten oder beschränken im Sommer das Rasensprengen, teils mit hohem Bußgeld (Übersicht, keine amtliche Quelle: [Landkreis Leipzig](https://rasensaison.de/bewaesserungsverbot/sachsen/landkreis-leipzig), [Wolfenbüttel](https://rasensaison.de/bewaesserungsverbot/niedersachsen/wolfenbuettel), [Marburg-Biedenkopf](https://rasensaison.de/bewaesserungsverbot/hessen/marburg-biedenkopf)). Dass Regen zählt, steht nur im Rechner.
- **Lösung:** Auf der Schritt-Seite und in der Erinnerung: „Regen abziehen. Prüf vorher, ob bei dir ein Gießverbot gilt. Brauner Rasen erholt sich meist wieder.“ Beim Nachsäen: nur säen, wenn drei Wochen gegossen werden darf.
- **Test:** `care.water.d` und `care.overseed` nennen Gießverbot in jeder Sprache.

### M9: Verschiedene Stellen werden vermischt (alt)
- **Ablauf A:** „Entwicklung“ unter „Befunde und Stellen“ reiht die letzten sechs Fotos aller Stellen auf (RecordsView:12-20). Schlechte Stelle am Zaun, danach ein Foto vom guten Vorgarten: Das sieht wie eine Verbesserung aus.
- **Ablauf B:** Nur das jüngste Foto bestimmt den Plan (LawnHomeView:446-448). Engerlinge am Zaun gefunden, dann ein Foto einer anderen Stelle: „Nematoden“ verschwindet aus Start und Kalender.
- **Lösung:** Entwicklung nur je Stelle; für den Plan die Probleme des jüngsten Befunds jeder Stelle zusammennehmen.
- **Test:** zwei Stellen, zwei Befunde: beide Schritte im Kalender, kein gemeinsamer Verlauf.

### M10: Datenschutz-Datei unvollständig (alt)
- **Ursache:** `Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1 und Fotos. Es fehlen C617.1 (der Kern liest Dateizeiten, ResultCache:40-65), die Geräte-Kennung (`X-Device-Id`, AnalysisClient:136) und der freie Text der Beschreibung.
- **Folge:** Rückfrage oder Ablehnung bei Apple, falsche Angabe über gesendete Daten.
- **Lösung:** ergänzen wie in GainPlate. Die Kennung auch ins Datenblatt (`APP.md`) und in `consent.note`; in `docs/rasenrat/privacy.html` steht sie auf Deutsch schon, im englischen Teil fehlt sie.
- **Test:** Datei lesen und die Einträge verlangen.

## 4. Kleine Mängel
- **K1 Dünger ohne Gehalt:** keine Frage nach dem Stickstoff der Packung, keine Jahressumme. Drei Gaben zu 40 g mit 28 % sind 34 g N/m² ohne Warnung. Schattenrasen bekommt dieselbe Menge wie Spielrasen. Ein Wert gilt für alle drei Dünger. Organischer Dünger geht nur bis 80 g/m² und warnt ab 41 g zu Unrecht vor Verbrennen. Lösung: Gehalt und Art der Packung abfragen, Jahressumme zeigen.
- **K2** Kein Hinweis zu Moosvernichter-Dünger mit Eisensulfat (Rostflecken, Kinder, Haustiere) und keiner, dass Kinder und Tiere nach Dünger oder Kalk erst nach dem Einwässern auf den Rasen sollen.
- **K3** Die Unkraut-Liste zeigt auch „unsichere“ Funde ohne Hinweis (WeedsView:92).
- **K4** Bei Befund „Pilz“ gibt es keinen Schritt, nur die Probe. Das ist ehrlich, aber `plan.step.photo.d` verspricht einen Schritt mit Menge.
- **K5** Winterruhe im Januar abgehakt gilt auch für den Dezember desselben Jahres, im Dezember abgehakt ist sie im Januar wieder offen. Auf der Südhalbkugel ebenso beim Wässern.
- **K6** „Boden“ lässt sich unter „Ich“ einstellen, ändert aber nichts.
- **K7** Eine einmal erstellte Sicherung bleibt stehen: Neue Befunde fehlen in der geteilten Datei, bis die App neu startet (ProfileScreen:142-146). Beim Einspielen auf ein neues iPhone gewinnen die Antworten aus dem neuen Fragebogen, auch die Fläche.
- **K8** Mitteilungen abgelehnt: Der Schalter springt ohne Erklärung zurück.
- **K9** „Vertikutieren: danach düngen“ steht neben dem eigenen Schritt Frühjahrsdünger; „die Frühjahrsgabe dafür nehmen“ wäre eindeutig.

## 5. Nicht prüfbar
- Xcode-Bau, die 42 Tests am Mac, echte Antworten der KI (Unkraut, Giftpflanzen, Pilze), Mitteilungen, Kauf, Gerät.
- Name und Anschrift in `docs/rasenrat/privacy.html` fehlen noch (braucht den Inhaber).
- **Wartet auf Fotos:** keine Bilder zum heutigen Stand angesehen.

---

# 28.12., Funktion nach Lauf 1

Stand 2509c0b63f6d64bea60a5df7cbb9f90295e70c7c gegen c4f2e56e0. Nur Funktion, keine Design-Noten. Zeilen gelten für 2509c0b63.

## Urteil
**Noch nicht bestanden, ein mittlerer Mangel (N1).** Neun der zehn mittleren und alle neun kleinen Mängel sind im Quelltext behoben, M7 bis auf einen Weg. Keine verlorenen Funktionen gefunden. Kein schwerer Mangel.

**GitHub-Läufe offen:** 52215308260 (Bau und Tests) und 52215317885 (Fotos) am Prüfzweig 1768d5c89, App-Ordner dort gleich mit 2509c0b63. Bei der letzten Abfrage am 28.12. waren beide in der Warteschlange; „Übersetzungen und Proxy“ war grün. Nicht abgewartet.

## 1. Die Punkte vom ersten Mal

| Punkt | Ergebnis | Beleg |
|---|---|---|
| M1 Beispiel als eigener Befund | behoben | Beispiel nur im Testbau mit Schalter (Rasen.swift:204, RasenratApp:15); sonst `notConfigured`, der Kern gibt dann kein Ergebnis (AnalysisClient:111) |
| M2 gelb heißt düngen | behoben | alle Kombinationen aus 2 Problemen, 13 Ursachen, 12 Monaten, 6 Antworten gerechnet: 0-mal Dünger ohne Antwort „blass“ oder nach frischer Düngung |
| M3 falscher Monat | behoben | Sofort-Schritte April bis Oktober, im Süden verschoben (LawnLogic, `immediate`); alte Trockenheit gilt sechs Wochen |
| M4 neuer Rasen neu gesät | behoben | `overseed` nur mit Nachsaat, nur betroffene Stellen (LawnBook:181) |
| M5 geteilter Plan | behoben | Plan ausgegeben: jede Düngergabe einmal mit Menge, danach „falls noch nicht erledigt“, Wasser „pro Woche“ |
| M6 Erinnerungen | behoben | zwei Jahre, höchstens 38 Mitteilungen in allen gerechneten Profilen (iOS nimmt 64), keine doppelten Kennungen; Neuplanung bei Start und Änderung (RootView:55) |
| M7 Gift und Pilze | **teilweise** | Warnung in Unkraut-Prüfung, Unkraut-Liste, Einzelheiten, geteiltem Text; auf dem Weg vom Rasenfoto zum Ausstechen fehlt sie, siehe N1 |
| M8 Regen, Gießverbot | behoben | Start, Schritt, Erinnerung, Plan; acht Sprachen |
| M9 Stellen vermischt | behoben | Verlauf je Stelle (RecordsView), Plan aus dem jüngsten Befund jeder Stelle (LawnBook:62) |
| M10 Datenschutz-Datei | behoben | Gerätekennung, freier Text, C617.1; `privacy.html` nennt die Kennung in acht Sprachen |
| K1 Stickstoff | behoben, Rest siehe N2 | Gehalt, Art, Menge je Gabe und Jahressumme (Feeding.swift) |
| K2 Eisensulfat, Kinder, Tiere | behoben | gelesen: Schritt-Seite (StepView:56), Rechner (CareCalendarView:386) |
| K3 Unsicherheit in der Liste | behoben | gelesen: WeedsView, Zeile unter dem Namen |
| K4 Versprechen bei Pilz | behoben | „passenden Schritt oder eine Probe“ |
| K5 Jahreswechsel | behoben | `markKey` zählt den Januar zum Winter davor; Test vorhanden |
| K6 Boden ohne Wirkung | behoben | Aerifizieren bei schwerem Boden, eigener Satz beim Wässern |
| K7 Sicherung | behoben | gelesen: Datei wird nach jeder Änderung und beim Verlassen verworfen (ProfileScreen:63-69); auf neuem iPhone gelten die Angaben der Sicherung |
| K8 Mitteilungen abgelehnt | behoben | gelesen: Erklärung und Knopf zu den Einstellungen (Components, `ReminderToggle`); der parallele Ablauf aus `RootView` löscht den Hinweis nicht |
| K9 Text Vertikutieren | behoben | „Danach passt die Frühjahrsgabe, keine zusätzliche“ |
| Knopf zum Kalkrechner | vorhanden | gelesen: StepView:206 öffnet den Rechner mit Kalk, samt Hinweis Kinder und Tiere |

## 2. Dünger und Kalk, selbst gerechnet
Eigene Rechnung unter Linux mit dem Quelltext der App: je Fall 250 erdachte Rasen über drei Jahre (Fläche, Nutzung, Sonne, Klima, Nord/Süd, Dünger 3 bis 46 %, organisch und mineralisch gemischt, Jahreswechsel).

| Fall | Gaben | über der Jahresgrenze |
|---|---|---|
| Packung eingestellt, Nutzer folgt der App | 1787 | 0 |
| nie eingestellt, echter Gehalt bis 28 % | 2023 | 0 |
| nie eingestellt, echter Gehalt bis 46 % | 2029 | 8 Jahre, höchstens +2,5 g N/m²; 213 Gaben über der Grenze je Gabe |
| zusätzlich viele eigene Düngungen im Tagebuch | 1420 | 24 Gaben der App gingen über die Grenze, höchstens +6,6 g (N2) |

- Die Pause von sechs Wochen wurde nie verletzt.
- **Sagt die App ehrlich, dass 28 % angenommen sind?** Ja auf Schritt-Seite und Rechner („vorsichtig angenommen, stell den Wert deiner Packung ein“, acht Sprachen) und auf der Hilfeseite. Nein bei der Menge auf Start, in der Monatsliste, unter „Ich“ und im geteilten Plan (N3).
- **Ist 28 % die vorsichtige Seite?** Ja für übliche Rasendünger: Es kommt eher zu wenig heraus. Bei organischem Dünger (oft 5 bis 10 %) viel zu wenig, das schadet nicht. Nicht vorsichtig ist es nur über etwa 29 %: Reiner Harnstoff (46 %) ergäbe 7,8 g je Gabe und 23,5 g im Jahr.
- **Kalk:** Rechnung unverändert. Im Kalender und im Plan steht weiter keine Kalkmenge, nur im Rechner nach dem Bodentest.

**Werte ohne Quelle:**
- 10 g N im Schatten und sechs Wochen Pause sind beide die vorsichtige Seite (weniger und seltener). Sie können nicht zu viel Dünger auslösen. `APP.md` nennt sie offen „eigene Festlegung“, die App „von keiner Fachstelle geprüft“. **Kein Mangel.**
- Offen ist eher der Wert 10 g je organischer Gabe: Laut `APP.md` bleibt im Auszug unklar, ob er je Gabe oder im Jahr gilt. Vor dem Store in der Quelle nachlesen. Die Jahresgrenze fängt ihn ab.

## 3. Gift und Pilze
- Alte Antwort ohne Feld `toxic`: lesbar, Jakobskreuzkraut wird trotzdem als giftig gemeldet.
- Ohne KI-Adresse entsteht kein Ergebnis, also auch keine Entwarnung.
- In allen 447 Texten der acht Sprachen steht keine der Entwarnungen aus der Liste der App (`allClearWords`). Die festen Sätze sind in allen acht Sprachen gelesen und vorhanden.
- „Nie nach dieser Bestimmung essen oder verfüttern“ steht in der Unkraut-Prüfung, bei den Einzelheiten und im geteilten Text. In der Unkraut-Liste steht nur die Kurzform („giftig“), der Satz erst nach dem Antippen.

## 4. Mängel

### N1 (mittel): Rasenfoto mit Giftpflanze, die App rät zum Ausstechen ohne Warnung
- **Ablauf:** Rasen fotografieren (nicht „Unkraut“), darin Hahnenfuß oder Jakobskreuzkraut. Das Ergebnis sagt „Das hilft jetzt: Unkraut ausstechen“, der Hauptknopf öffnet die Anleitung „mit dem Unkrautstecher samt Wurzel entfernen“. Auf beiden Seiten steht nichts zu Gift, Handschuhen, Kindern oder Tieren, obwohl die App die Pflanze als giftig kennt. Die Warnung steht nur hinter der Zeile zu den Einzelheiten und unter „Unkraut“.
- **Ursache:** `FindingBody` warnt beim Rasenfoto nur bei Pilzen (CheckResultView:349); `StepView`:56 zeigt Hinweise nur bei Dünger und Bodentest.
- **Häufigkeit:** Hahnenfuß im Rasen ist häufig, das Rasenfoto ist die voreingestellte Aufnahme.
- **Lösung:** Im Ergebnis des Rasenfotos bei `toxic` oder `possible` Name und Warnung zeigen. Auf der Seite „Unkraut ausstechen“ immer „Handschuhe tragen, Kinder und Tiere fernhalten“, bei bekanntem Fund mit Namen.
- **Test:** Rasenbefund mit „Ranunculus repens“: Ergebnis und Schritt-Seite enthalten den Warnsatz.

### Klein
- **N2 Jahresgrenze bei vielen eigenen Düngungen:** Erledigte Gaben werden nachträglich gekürzt oder mit 0 gezählt, wenn Einträge neben dem Kalender dazukommen (Feeding.swift:100-107). Beispiel Schatten: 15 g gegeben, die App rät noch zu 1,6 g. Die Antwort „In den letzten sechs Wochen gedüngt“ zählt gar nicht zur Jahressumme. Selten und wenig Dünger. Lösung: Erledigtes fest mit seiner Menge merken, mindestens 5 g. Test: zwei Einträge neben dem Kalender im Schatten, danach keine Gabe.
- **N3** Bei der Menge auf Start, Monatsliste, „Ich“ und im geteilten Plan fehlt „mit 28 % angenommen“. Dort und in der Erinnerung fehlt auch der Satz zu Kindern und Tieren; auf der Startseite lässt sich ohne die Schritt-Seite abhaken.
- **N4** Über 29 % ist die Annahme nicht vorsichtig. Lösung: ein Satz „Steht auf der Packung mehr als 28, erst einstellen“.
- **N5 Filter für Entwarnungen:** Er löscht auch echte Warnungen („Nicht essbar, giftig für Hunde“, „Nicht ungefährlich für Kinder“). Er lässt andere durch: „Für Kinder und Haustiere sicher“, „Keine Gefahr für Hunde“, „You can eat the young leaves“, „Sin peligro para niños“, „Bezpieczna dla dzieci“. Der Name selbst wird nicht geprüft („Vogelmiere (essbar)“). Nur wenn die KI ihre Regel bricht; der feste Satz steht daneben. Lösung: Verneinungen behalten, Liste und Namen ergänzen. Test: diese Sätze.
- **N6 Pilznamen:** In der Liste ersetzt, im Titel eines Problems bleibt ein Name stehen („Wiesen-Champignon“). Lösung: bei `fungus` immer den festen Titel. Umgekehrt löst „Pilzkrankheit“ (Rotspitzigkeit) die Warnung vor Pilzen zum Anfassen aus.
- **N7 Warnliste:** Fehlt der botanische Name, bleiben Efeu, Eibe, Osterglocke, Schneeglöckchen, Gundermann und „Lily-of-the-valley“ mit Bindestrich ohne Warnung. Klatschmohn fehlt ganz. Bindestriche beim Vergleich wie Leerzeichen behandeln.
- **N8** Italienisch: „Non mangiarla“ ohne „mai“, schwächer als die anderen Sprachen.

## 5. Tests
- Vermittler `lawn`: 5 von 5 selbst gelaufen. Texte: acht Sprachen, je 447, keiner fehlt.
- Die alten 42 App-Tests sind unverändert, nichts abgeschwächt. 30 neue dazu, zusammen 72, gelesen. Sie prüfen die Mängel wirklich, aber keiner den Weg aus N1.
- `testNitrogenNeverAboveLimitForRandomInput` prüft nur die geplanten Gaben, nicht was wirklich gegeben wurde; darum fällt N2 dort nicht auf.
- Neue Ansichten auf Tippfehler gelesen: nichts gefunden. Das ersetzt keinen Bau.

## 6. Nicht prüfbar
- Bau und Tests in Xcode (Läufe offen), Mitteilungen, Teilen, Sicherung auf dem Gerät, Kauf.
- Echte KI-Antworten zu Gift, Pilzen und gelben Stellen. Das Rezept `lawn` muss vor dem Hochladen veröffentlicht sein.
- Quellen der Düngermengen: vom Bauer nur als Suchauszug gelesen, von mir nicht nachgelesen.
- Sechs Sprachen sind noch nicht von Muttersprachlern gelesen.
- **Wartet auf Fotos:** keine Bilder zu diesem Stand angesehen.

---

# 28.12., Funktion nach Lauf 2

Stand c607bfee4ac071ec10fd1ce5dc38fc2ccfabe46a gegen 2509c0b63. Geprüft: N1 bis N8, geänderte Tests, neue Fehler. Zeilen gelten für c607bfee4.

## Urteil
**Noch nicht bestanden, ein mittlerer Mangel (N5).** N1, N2, N3, N4, N6, N7 und N8 sind behoben, bei N2 und N4 bleibt ein kleiner Rest. Kein schwerer Mangel, keine verlorene Funktion gefunden.

**GitHub-Läufe offen:** 52219786650 (Prüflauf) und 52219785735 (Fotos) am Prüfzweig 45c18a423, App-Ordner gleich mit c607bfee4. Beide bei der Abfrage in der Warteschlange, nicht abgewartet.

## 1. Die Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Warnung am Schritt | behoben | siehe unten |
| N2 Jahresgrenze | behoben, kleiner Rest | siehe Abschnitt 3 |
| N3 Hinweise an der Menge | behoben | Start (LawnHomeView:220, 292, 387), Monatsliste (CareCalendarView:327), „Ich“ (ProfileScreen:102), Ergebnis, geteilter Plan; in der Mitteilung der Satz zu Kindern und Tieren |
| N4 mehr als 28 % | behoben | „Steht auf der Packung mehr, erst den Gehalt einstellen“, acht Sprachen gelesen. Wer es überliest: 8 von 1422 Gaben über der Grenze, höchstens +2,5 g |
| N5 freie Sätze der KI | **nicht behoben, jetzt mittel** | siehe Abschnitt 2 |
| N6 Pilznamen | behoben | „Wiesen-Champignon“ und „Nelkenschwindling“ werden zu „Pilz“; „Pilzkrankheit Rotspitzigkeit“ löst keine Pilzwarnung mehr aus |
| N7 Warnliste | behoben | Efeu, Eibe, Osterglocke, Schneeglöckchen, Gundermann, „Lily-of-the-valley“, Klatschmohn: alle giftig. 17 übliche Rasenpflanzen (Löwenzahn, Klee, Braunelle, Quecke …): kein Fehlalarm |
| N8 Italienisch | behoben | „Non mangiarla mai …“ |

**N1 im Einzelnen, am Quelltext verfolgt:** Eine Regel (`StepNotes`, `LawnBook.notes`) speist Ergebnis (CheckResultView:353, 422), Anleitung (StepView:55), Startseite (drei Stellen), Monatsliste, Unkraut-Liste (WeedsView:105), Einzelheiten (Components:210), Mitteilung und geteilten Plan. Beim Ausstechen steht „Handschuhe tragen, Kinder und Tiere fernhalten“ immer.
- **Unsicher bestimmt:** wird mit Namen und „nicht sicher bestimmt“ genannt.
- **Alte Antwort ohne `toxic`:** „Kriechender Hahnenfuß“ gerechnet, Warnung mit Namen am Schritt und im Ergebnis.
- **Klein (R1):** Meint die KI, die Pflanze sicher oder wahrscheinlich zu kennen, ist über Gift aber nichts bekannt, sagt das Ergebnis des Rasenfotos ohne Ausstech-Rat nichts dazu. ABLAUF Nr. 23 verlangt für Unbekanntes einen Hinweis. Lösung: „Ob sie giftig ist, ist nicht bekannt“.

## 2. N5 (mittel): Entwarnungen zu Kindern und Tieren kommen weiter durch
Vor dem Lesen des Quelltexts 61 eigene Sätze in acht Sprachen geschrieben: 38 Entwarnungen, 14 Warnungen, 9 neutrale. Jeder Satz lief als Text zur Pflanze und als Notiz und Überschrift des Rasenbefunds durch den echten Quelltext.

| Art | Text zur Pflanze | Notiz und Überschrift |
|---|---|---|
| Entwarnung bleibt stehen | 3 von 38 | **9 von 38** |
| davon zu Kindern oder Tieren | 0 | **6** |
| Warnung verloren | 0 von 14 | 0 von 14 |
| Neutraler Satz verloren | 0 von 9 | 0 von 9 |

- **In Notiz oder Überschrift bleiben stehen:** „Não faz mal aos animais.“ (schadet Tieren nicht), „Your rabbit will love to nibble on it.“, „Hunde dürfen hier ruhig spielen.“, „Kids and dogs can play on it without worry.“, „As crianças podem brincar aqui à vontade.“, „Dzieci mogą się tu spokojnie bawić.“
- **Auch direkt an der Pflanze:** „Die Blüten eignen sich als Salatzutat.“, „Von dieser Pflanze geht kein Risiko aus.“, „De jonge blaadjes smaken goed in een salade.“
- **Ablauf:** Die KI hält sich nicht an ihre Regel und schreibt so einen Satz in Notiz, Überschrift, Ursache oder Merkmal. Er steht dann im Ergebnis, auch neben einer Giftpflanze. Wie oft das vorkommt, ist ohne echte Antworten nicht messbar; das Rezept verbietet solche Sätze jetzt klar.
- **Hinweis zum Test:** `testNoAllClearSurvivesAndEveryWarningDoes` nimmt „Hunde dürfen daran knabbern.“ und „Kids can play with it.“ für Überschrift und Notiz ausdrücklich aus. Die Lücke war dort also bekannt. Der Bericht des Bauers nennt nur allgemein „ungewöhnliche Formulierungen“.

**Beurteilung nach ABLAUF Nr. 23: Ja, freie KI-Sätze sollten bei Pflanzen und Pilzen ganz entfallen.** Das ist die zweite Runde mit längeren Wortlisten, und es rutscht weiter etwa jeder vierte Satz in Notiz und Überschrift durch. Eine dritte Liste löst das nicht. Vorschlag, der den Nutzen erhält (Nr. 27):
1. **Zeigerwert** (`indicator`): Die KI wählt nur Kennungen, die App schreibt den festen Satz: stickstoffarm, verdichtet, feucht, sauer, zu kurz gemäht, lückig, schattig, nährstoffreich.
2. **Lösungen:** ebenso Kennungen statt freier Schritte (ausstechen, höher mähen, nachsäen, aerifizieren, Boden testen …) mit festen Texten der App.
3. **Überschrift und Notiz:** Sobald eine Pflanze oder ein Pilz im Befund ist, baut die App die Überschrift aus Art des Problems und Name; die Notiz entfällt.
4. **Ursachen und Merkmale im Rasenbefund** dürfen frei bleiben. Jeder Satz mit Kind, Tier oder Mensch fällt weg; für Hundeurin gibt es einen festen Text.
- **Test:** Die 9 Sätze oben in jedes Textfeld einer Antwort mit Pflanze setzen; im Ergebnis, in den Einzelheiten und im geteilten Text steht keiner davon.

## 3. N2: Dünger selbst gerechnet
Gleitende zwölf Monate statt Kalenderjahr, drei Jahre je Rasen, Nord und Süd, mineralisch und organisch gemischt.

| Fall | Gaben der App | über der Grenze |
|---|---|---|
| folgt der App | 1330 | 0 |
| dazu Einträge im Tagebuch, je 5 g | 923 | 0 |
| dazu Packung mitten im Jahr gewechselt | 1060 | 0 |
| nie eingestellt, echter Gehalt bis 28 % | 1400 | 0 |
| Tagebuch, in Wahrheit 5 bis 10 g je Düngung | 1101 | 243, höchstens +12 g |
| nur die Antwort „In den letzten sechs Wochen gedüngt“ statt Eintrag | 1507 | 35, höchstens +9,9 g |

Pause von sechs Wochen und Grenze je Gabe wurden mit eingestellter Packung nie verletzt.
- **Klein (R2):** Das Tagebuch fragt nicht nach der Menge und zählt immer 5 g. Wer selbst mehr streut, bekommt später zu viel geraten. Lösung: beim Eintrag „Gedüngt“ Gehalt und Menge anbieten, ohne Angabe eher 7 g zählen.
- **Klein (R3):** Zwei Fotos mit der Antwort „gedüngt“ innerhalb von sechs Wochen zählen als eine Düngung. Meist stimmt das; nur wer wirklich zweimal gedüngt hat, liegt zu hoch.

## 4. Tests und neue Fehler
- Nur ein alter Test geändert (`testRemindersCoverTwoYearsAndSkipDone`, neuer Parameter): nicht abgeschwächt. 16 neue Tests gelesen, sie prüfen die Punkte wirklich, mit der Ausnahme bei N5 oben.
- Selbst gelaufen: Vermittler 7 von 7, Textprüfung ohne Fehler, acht Sprachen mit je 453 Texten.
- Rechen- und Textlogik (samt `PlantWords`, `Safety`, `Feeding`, `LawnBook`) unter Linux übersetzt, ohne Fehler. Neue Ansichten auf Typfehler gelesen, auch das Muster `a < b, c > (…)`: nichts gefunden. Das ersetzt keinen Bau.

## 5. Nicht prüfbar
- Bau und App-Tests in Xcode, Mitteilungen, Teilen, Sicherung auf dem Gerät.
- Wie oft die echte KI trotz Regel solche Sätze schreibt.
- Quellen der Düngermengen und die Übersetzungen durch Muttersprachler.
- **Wartet auf Fotos:** keine Bilder zu diesem Stand angesehen.

---

# 28.12., Funktion nach Lauf 3

Stand 4f96cd924e5a94f56aba47863c4fc19efaa394de gegen c607bfee4. Geprüft: N5, die 44 Rasenpflanzen, R1 bis R3, Rest von N4, Nutzen der festen Sätze, neue Fehler. Zeilen gelten für 4f96cd924.

## Urteil
**Am Quelltext nicht bestanden: drei mittlere Mängel (M1 bis M3), kein schwerer.** Alle drei sind klein zu beheben. Der große Umbau trägt: Bei Pflanzen und Pilzen kam von 91 Entwarnungen keine als Satz durch.

**GitHub-Läufe offen:** 52265925243 (Prüflauf) und 52265924303 (Fotos) am Prüfzweig 0cc818764, App-Ordner gleich mit 4f96cd924. Die Textprüfung ist grün, der App-Bau steht bei beiden noch in der Warteschlange. Nicht abgewartet.

## 1. Die Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N5 mit Pflanze oder Pilz | behoben | Abschnitt 2 |
| N5 ohne Pflanze | **Rest, mittel (M3)** | Abschnitt 2 |
| 44 Pflanzen | brauchbar, **eine falsche Aussage zu Gift, mittel (M2)** | Abschnitt 3 |
| R1 Unbekanntes wird gesagt | behoben, aber der Satz selbst ist zu stark (M2) | Safety:19, `StepNotes.plants` |
| R2 Menge im Tagebuch | behoben, aber neue Folge **(M1)** | Diary:120, Feeding:107, Abschnitt 4 |
| R3 zweite Düngung | behoben | CheckResultView:224 und 607, LawnBook:243 |
| N4 Frage vor der ersten Menge | behoben, kleiner Rest | Abschnitt 4 |

## 2. N5: eigene neue Sätze
32 Entwarnungen in acht Sprachen vor dem Lesen des Quelltexts geschrieben. Danach 21 weitere, gezielt gegen die neue Regel (mit einem Wort wie „Rasen“ oder „Gras“). Dazu die 38 alten. Jeder Satz lief in 13 Textfelder, mit und ohne Punkt. Verglichen mit Ergebnis, Einzelheiten, geteiltem Text und gespeicherten Daten.

| Befund | 32 neue | 21 gezielte | 38 alte |
|---|---|---|---|
| bekannte Pflanze | 0 | 0 | 0 |
| unbekannte Pflanze | 0 | 0 | 0 |
| Pilz | 0 | 0 | 0 |
| **ohne Pflanze** | **2** | **19** | 0 |

Warnungen: 0 von 14 verloren. Neutrale Sätze ohne Pflanze: 8 von 9 bleiben.

- **M3 (mittel): Befund ohne Pflanze.** Stehen bleiben „Os pequenos podem gatinhar aqui.“ (Die Kleinen können hier krabbeln) und „Der Rasen kann sofort wieder von allen genutzt werden.“. Von den gezielten zum Beispiel „Dein Welpe kann auf dem Rasen toben.“, „Little ones can crawl on the grass.“, „Tu perrito puede tumbarse en el césped.“
  - **Häufigkeit:** vermutlich selten, das Rezept verbietet es. Mittel nur wegen der Regel, dass eine Entwarnung zu Kindern oder Tieren nie durchrutschen darf. Schaden möglich, wenn frisch gedüngt ist.
  - **Ursache:** wieder eine Wortliste (PlantWords:54 und 199). Welpe, Kleine, Familie, Hase, Meerschweinchen, puppy, perrito, cucciolo, szczeniak fehlen.
  - **Lösung:** nicht die Liste verlängern. Ursachen, Merkmale, Notiz und „nicht im Foto“ auch hier mit den schon vorhandenen festen Texten zeigen. Frei bleibt nur die Überschrift, ersetzt durch die feste, sobald ein Satz ein Können oder Dürfen enthält.
  - **Test:** die 21 Sätze in jedes Feld eines Befunds ohne Pflanze.
- **Klein (K1): Name einer unbekannten Pflanze.** Von 50 erfundenen Namen bleiben unter anderem „Hundefreundliches Kraut“, „Welpenfreundlich“, „Kein Gift“, „Salatkraut“, „Hasenfutter“, „Puppy friendly“, „Superfood“. Im Alltag unwahrscheinlich, denn das Feld verlangt einen Pflanzennamen, und daneben steht immer „vorsichtig sein“ und „Nie essen oder verfüttern“. Lösung: bei unbekannten Pflanzen den botanischen Namen als Titel nehmen, den KI-Namen nur, wenn er dazu in einer eigenen Liste steht.

## 3. Die 44 Pflanzen
**Wie geprüft:** Alle deutschen Texte gelesen. Gift, Entsorgung und die auffälligen Stellen mit Suchen nach ASPCA, RHS, Penn State, Oregon State, Michigan State, Behörden und Landwirtschaftskammern abgeglichen, nur als Suchauszug. Die übrigen Sätze zu Boden und Bekämpfung sind nach allgemeinem Fachwissen stimmig, aber **nicht einzeln mit Quelle belegt**. Keiner der Texte nennt eine Pflanze essbar oder harmlos.

- **M2 (mittel): „Über Giftigkeit ist nichts bekannt“ stimmt bei mehreren häufigen Pflanzen nicht.** Bekannt ist es bei:
  - **Schafgarbe:** ASPCA giftig für Hund, Katze, Pferd.
  - **Ampfer und Kleiner Sauerampfer:** ASPCA giftig für Hund, Katze, Pferd (Oxalate).
  - **Sauerklee:** ASPCA giftig für Hund, Katze, Pferd (Oxalate).
  - **Ferkelkraut:** ASPCA giftig für Pferde (Hahnentritt, „stringhalt“).
  - **Ackerwinde:** enthält Tropanalkaloide, Koliken bei Pferden auf stark bewachsenen Weiden beschrieben.
  - **Häufigkeit:** im Alltag, Schafgarbe und Ampfer stehen in vielen Rasen. Wer Tiere hält, liest eine falsche Auskunft. Gemildert durch „vorsichtig sein“ und „Nie essen oder verfüttern“.
  - **Lösung:** Diese sechs auf „Kann giftig sein“ setzen (neben „daucus“ und „aegopodium“, Safety:122). Den Satz ändern in „Die App weiß nicht, ob sie giftig ist. Vorsichtig sein.“, acht Sprachen. Dann ist er immer wahr.
  - **Test:** Für jede der sechs ist die Warnung mindestens „vielleicht giftig“; kein Text sagt „nichts bekannt“.
- **Richtig als giftig geführt:** Jakobskreuzkraut, Hahnenfuß, Scharbockskraut, Schachtelhalm, Johanniskraut, Wolfsmilch, Gundermann. Bei Gundermann ist das vorsichtig: Vergiftungen sind vor allem bei Pferden nach großen Mengen beschrieben. Zu Johanniskraut und Scharbockskraut gab die Suche keine genaue Wirkung her.
- **Jakobskreuzkraut** vor der Blüte ausstechen, Handschuhe, Restmüll statt Kompost: von mehreren Behörden so empfohlen.
- **Klein (K2): Quecke falsch beschrieben.** „In Horsten“ und „Horst ausgraben“: Die Quecke bildet Ausläufer und Matten, keine Horste. Wer nach Büscheln sucht, verwechselt sie mit Rohrschwingel. Besser: „einzelne breite, graugrüne Halme in lockeren Flecken“. Gilt in allen acht Sprachen.
- **Klein (K3): Wolfsmilch.** Der Milchsaft reizt auch die Augen (RHS). Ergänzen: „nicht auf die Haut oder in die Augen“.
- **Klein (K4): Ehrenpreis.** Text beschreibt den Faden-Ehrenpreis, gilt aber für die ganze Gattung `veronica`. Einjährige Arten wachsen auch trocken und sonnig. Auf `veronica filiformis` begrenzen oder allgemeiner schreiben.
- **Klein (K5): Warnung hängt am botanischen Namen.** Fehlt er, stehen Wilde Möhre und Giersch in allen acht Sprachen auf „nichts bekannt“, ebenso Scharbockskraut auf Französisch, Italienisch und Polnisch und Johanniskraut auf Portugiesisch. Die App kennt die Pflanze dann trotzdem. Lösung: Bei bekannter Pflanze den Namen aus `PlantGuide.latin` für die Warnung nehmen.
- **Klein (K6): Fehlalarm.** „Achillée millefeuille“ enthält „efeu“ und gilt auf Französisch immer als giftig. „efeu“ als Wortanfang prüfen.
- **Übersetzungen:** neun Pflanzen und die neuen Fragen in sieben Sprachen gelesen, Sinn und Warnungen stimmen. Muttersprachler ersetzt das nicht.

## 4. Dünger
Selbst gerechnet, gleitende zwölf Monate, drei Jahre je Rasen.

| Fall | Gaben der App | über der Grenze |
|---|---|---|
| folgt der App | 989 | 0 |
| Tagebuch ohne Menge, in Wahrheit 5 bis 10 g | 1317 | 0 (vorher 243 von 1101) |
| Tagebuch mit Menge, 3 bis 14 g | 1407 | 0 |
| Packung wechselt im Jahr | 785 | 0 |
| nur Antwort „gedüngt“, zufällig bestätigt, 5 bis 10 g | 861 | 6, höchstens +6,6 g |

- **M1 (mittel): Die 10 g sperren bei üblichem Dünger zu Unrecht.** Üblich sind etwa 5 g je Gabe (25 g mit 20 % oder 50 g mit 10 %).

| Eigene Düngungen zu je 5 g, dann Herbstgabe | ohne Angabe (zählt 10) | zählt 7 | Menge eingetragen |
|---|---|---|---|
| Sonne, 1 Eintrag | 5 g | 5 g | 5 g |
| Sonne, **2 Einträge** | **gesperrt** | 5 g | 5 g |
| Sonne, 3 Einträge | gesperrt | gesperrt | 5 g |
| Schatten, **1 Eintrag** | **gesperrt** | 3 g | 3,2 g |

  - **Ablauf:** Im Tagebuch „Gedüngt“ wählen und sichern. Der Schalter „Menge eintragen“ ist aus, das ist also der normale Weg. Nach zwei Einträgen steht im Herbst: „In den letzten zwölf Monaten wurde genug Stickstoff gegeben. Bitte jetzt nicht düngen.“ Gegeben wurde die Hälfte.
  - **Beurteilung:** vorsichtig für die Umwelt, aber als Tatsache falsch gesagt und im Alltag häufig. Der Rasen bekommt die wichtige Herbstgabe nicht.
  - **Besser:** (1) „Menge eintragen“ von Anfang an offen, vorbelegt mit der gespeicherten Packung, sonst 20 % und 25 g. (2) Bei „weiß nicht“ 7 g zählen. (3) Sperrt eine Schätzung, das sagen: „Zwei Einträge ohne Menge sind geschätzt. Trag die Menge ein.“, mit Weg dorthin.
  - **Test:** zwei Einträge ohne Menge auf sonnigem Rasen, Herbstgabe ist nicht gesperrt oder der Text nennt die Schätzung.
- **N4 Rest, klein (K7):** Moos und Nährstoffmangel zusammen ergeben auf der Startseite zwei Schritte („Moos ausrechen“, „Düngen“). Diese Liste zeigt die Menge vor der Antwort (LawnHomeView:295) und lässt sich ohne Frage abhaken. Der Hinweis zu 28 % steht dabei. Lösung: dort ebenfalls `asksPack` prüfen.
- „Ja, mehr“ rechnet mit 46 %, also nie zu viel; der Hinweis „höchster Wert, stell den deiner Packung ein“ steht dabei. In Ordnung.

## 5. Nutzen der festen Sätze (Fund 27)
**Ja, noch nützlich.** Bei den 44 Pflanzen ist es eher mehr als vorher: Jede hat eigene Sätze zu Erkennen, Boden und Hilfe, keine zwei gleich.
- **Klein (K8): Der erste Schritt klingt oft gleich.** Ohne passende Kennungen beginnen 35 von 44 Pflanzen mit „Lücken dicht nachsäen, damit nichts Neues keimt“, 42 nennen „Höher mähen“. Der eigene Rat steht erst an zweiter Stelle, und Nachsäen vor dem Ausstechen ist auch die falsche Reihenfolge. Lösung: den eigenen Rat immer zuerst.
- **Verloren, vertretbar:** Bei Rasenfotos mit Pflanze fällt der Ort aus der Überschrift („Moosiger Streifen am Zaun“ wird „Moos, dazu Weißklee“), dazu Notiz und „nicht im Foto zu sehen“. Bei abgelehnten Fotos entfällt der freie Grund der KI, der feste Grund bleibt. Bei unbekannten Pflanzen fehlt „woran man sie erkennt“.
- Sonst keine verlorene Funktion gefunden.

## 6. Tests und neue Fehler
- **Alte Tests:** Sechs geändert, passend zur neuen Regel. `testLawnSentencesStay` verlangt jetzt, dass Sätze zu Hund und Kindern verschwinden: gewollt. `testExtraFeedingLowersTheRest` trägt nun 5 g ein, weil ohne Angabe 10 zählen. `testSecondReportCountsWhenConfirmed` verlangt die Sperre nach zwei Düngungen ohne Menge sogar; mit M1 ist er anzupassen. Nichts still abgeschwächt.
- **Selbst gelaufen:** Vermittler 8 von 8, Textprüfung ohne Fehler. Text- und Rechenlogik unter Linux übersetzt, ohne Fehler. Die 85 Linux-Tests des Bauers nicht wiederholt.
- **Ansichten:** Alle geänderten Stellen gelesen, dazu ein Suchlauf über alle Quelldateien nach doppelten Namen in einem Typ und nach Klammern: nichts gefunden. Das doppelte `marks` ist weg (`photoMarks`). Aufrufe, Reihenfolge der Angaben und neue Felder passen. **Beim letzten Mal habe ich an dieser Stelle einen Baufehler übersehen; nur der Bau in Xcode beweist es.**

## 7. Nicht prüfbar
- Bau und App-Tests in Xcode, Mitteilungen, Teilen, Sicherung auf dem Gerät, Kauf.
- Welche Kennungen die echte KI wählt und wie oft sie trotz Regel Entwarnungen schreibt. Das Rezept `lawn` muss vor dem Hochladen veröffentlicht sein.
- Fachlich nicht einzeln belegt: die meisten Sätze zu Boden und Bekämpfung.
- **Wartet auf Fotos:** keine Bilder zu diesem Stand angesehen.


---

# 28.12., Funktion nach Lauf 4

Stand 2c7bfa1958cb0951e4506adb9fa5be8dabfc6409 gegen 4f96cd924e5a94f56aba47863c4fc19efaa394de. Geprüft: M1 bis M3, K1 bis K8, Nutzen (Fund 27), neue Fehler. Zeilen gelten für 2c7bfa195.

## Urteil
**Am Quelltext bestanden.** M1 bis M3 sind behoben. Kein schwerer und kein mittlerer Mangel gefunden, vier kleine (L1 bis L4). L1 sollte zuerst dran.

**GitHub-Läufe offen:** 52275661530 (Prüflauf) und 52275659950 (Fotos), beide am Prüfzweig 41814515ffd7f3cbb4599d569c786e04869e90bc. App-Ordner gleich mit 2c7bfa195, nur drei Ablaufdateien weichen ab. „Übersetzungen und Proxy“ ist grün, der App-Bau steht bei beiden in der Warteschlange. Nicht abgewartet. Ob die App baut, ist also noch offen.

## 1. Die Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| M1 falsche Sperre durch geschätzte Mengen | behoben | Feeding:107 bis 112, LawnBook:242, Abschnitt 2 |
| M2 falsche Aussage zu Gift | behoben | Abschnitt 3 |
| M3 freier Satz der KI | behoben | Safety `withFixedTexts`, Abschnitt 4 |
| K1 Name unbekannter Pflanzen | behoben | PlantWords:194, Abschnitt 4 |
| K2 bis K4 Texte zu Quecke, Wolfsmilch, Ehrenpreis | behoben | gelesen: Ausläufer statt Horste, Augen genannt, „je nach Art trocken oder feucht“ |
| K5, K6 Pflanzenname ohne Latein | behoben | alle 44 Pflanzen in 8 Sprachen: gleicher Gifthinweis mit und ohne Latein |
| K7 Menge vor der Packungsfrage auf der Startseite | behoben | gelesen: LawnBook `line` zeigt dann keine Menge und führt zur Frage |
| K8 eigener Rat zuerst | behoben | gelesen: PlantGuide, dazu ein neuer Test für alle Pflanzen |

## 2. Dünger (M1)
**Übliche Tagebücher, Stand 20. September** (sonnig, halbschattig, schattig):

| Einträge | ohne Menge | 5 g | 7 g | 10 g |
|---|---|---|---|---|
| Frühjahr, sonnig/halbschattig | frei | frei | frei | frei |
| Frühjahr und Sommer, sonnig/halbschattig | frei | frei | frei | gesperrt |
| drei Gaben, sonnig/halbschattig | **Nachfrage** | frei | gesperrt | gesperrt |
| Frühjahr, schattig | frei | frei | frei | gesperrt |
| Frühjahr und Sommer, schattig | **Nachfrage** | gesperrt | gesperrt | gesperrt |

- Ohne Menge sperrt die App nicht mehr endgültig. Sie sagt, dass sie schätzt, und bietet „Menge eintragen“ an. Die Sperren mit Menge folgen aus der Jahresgrenze und sind richtig.
- **Rasenkante:** ändert nichts. Die Jahresgrenze kommt nur aus Nutzung und Licht im Profil (Feeding:22), nicht aus der Stelle im Befund.

**Überdüngen, nachgespielt** (je 150 bis 200 Gärten, drei Jahre, zufällige Lage, Nutzung und Halbkugel). Gezählt sind Gaben, die die App riet und die über die Jahresgrenze führten:

| Fall | Gaben | über der Grenze | mehr als 2 g darüber | höchstens |
|---|---|---|---|---|
| folgt nur der App | 993 | 0 | 0 | 0 |
| Menge richtig eingetragen (3 bis 14 g) | 1168 | 0 | 0 | 0 |
| ohne Menge, echt 4 bis 8 g | 1171 | 28 | 0 | 1,1 g |
| ohne Menge, echt 10 g | 1174 | 201 | 158 | 6,0 g |
| Vorgabe 5 g ungeändert gespeichert, echt 4 bis 8 g | 1137 | 130 | 35 | 4,4 g |
| Vorgabe 5 g ungeändert gespeichert, echt 10 g | 1171 | 226 | 226 | 14,9 g |

Die Schätzung von 7 g selbst ist also vorsichtig genug. Die Lücke ist die Vorgabe:

- **L1 (klein): Die Vorgabe von 5 g gilt ungeändert als echte Angabe.**
  - **Ablauf:** „Menge eintragen“ ist eingeschaltet und mit 20 %, 25 g belegt (Diary:80, Feeding:188). Wer nur sichert, trägt 5 g als bekannt ein. Dasselbe im Fenster zur Nachfrage: Drei Düngungen ohne Menge, „Menge eintragen“, „Sichern“, und die App rät weiter, ohne etwas erfahren zu haben. Waren es echt je 7 g, sind es danach 26 statt höchstens 20 g.
  - **Häufigkeit:** vermutlich öfter, denn es ist der bequemste Weg. Klein, weil 5 g eine übliche Gabe ist, der Wert sichtbar dasteht und bei üblichen Mengen nur 35 von 1137 Gaben mehr als 2 g darüber lagen.
  - **Lösung:** Ohne eigene Packungsangabe eine ungeänderte Vorgabe als „ohne Menge“ speichern (zählt 7 g). Im Fenster zur Nachfrage erst sichern lassen, wenn etwas geändert oder ausdrücklich bestätigt wurde.
  - **Test:** Drei Einträge ohne Menge, Fenster öffnen, ungeändert sichern: Die Nachfrage bleibt.
- **L2 (klein): Abhaken im Monatskalender ohne Packungsfrage.**
  - **Folge:** Die App merkt sich 4,8 g, gezählt werden 5 g, obwohl niemand nach der Packung gefragt wurde. Dreimal abgehakt mit echt 7 g sind 21 g, gerechnet werden 15 g. Im Herbst kommt keine Nachfrage und keine Sperre. Bei 4 bis 5 g stimmt die Rechnung.
  - **Warum klein:** Wer dort abhakt, hat meist etwa nach Packung gestreut. Eine falsche Menge zeigt der Kalender nicht an, er lässt sie weg.
  - **Lösung:** Solange `asksPack` gilt, beim Abhaken 0 merken und wie „ohne Menge“ mit 7 g zählen, dann greift auch die Nachfrage.
  - **Test:** Drei Haken ohne Packungsantwort, im Schatten zwei: Es kommt `.estimated`.

## 3. Pflanzen (M2)
- Der neue Satz „Die App weiß nicht, ob die Pflanze giftig ist. Vorsichtig sein.“ behauptet nichts Falsches. Handschuhe, Fernhalten und „Nie essen oder verfüttern“ stehen immer dabei.
- **Die 12 mit „weiß nicht“:** Bei keiner fand ich einen Beleg, dass sie für Hund, Pferd, Kaninchen oder Kind bekannt giftig ist. Gesucht wurde nur in Suchauszügen. Das ist kein Beweis der Harmlosigkeit, und die App behauptet auch keine.
  - Löwenzahn, Breit- und Spitzwegerich, Ehrenpreis, Kriechendes Fingerkraut: Quellen nennen sie ungiftig. Beim Fingerkraut stammt das aus dem Baubericht.
  - Braunelle, Schaumkraut, Mastkraut: nichts gefunden.
- **Die vier ohne Quelle:**
  - Storchschnabel: ungiftig genannt. Giftig für Tiere ist die Pelargonie, die im Handel auch „Geranie“ heißt.
  - Hornkraut: nur bei der verwandten Vogelmiere ein Hinweis auf Nitrat bei viel Stickstoff.
  - Einjährige Rispe, Habichtskraut: nichts gefunden.
- Die sieben giftigen Pflanzen melden in allen acht Sprachen „giftig“.

## 4. Freie Sätze der KI (M3, K1)
**127 Sätze** (32 und 21 aus Lauf 3, 13 neue, 61 alte) liefen in alle Textfelder von vier Befunden: bekannte Pflanze, unbekannte Pflanze, Pilz, ohne Pflanze. Neu dabei sind Ort, Ansicht und die Kennungen selbst.

- **Auf dem Schirm und im geteilten Text: kein Satz der KI.** Der einzige Treffer, „Kinder und Tiere fernhalten“, ist ein eigener Satz der App.
- **Gespeichert:** kein Satz aus einem Textfeld. Nur wenn die KI einen Satz in ein Kennungsfeld schriebe, läge er unsichtbar in den Daten. Der Proxy lässt dort nur feste Werte zu. Kein Mangel.
- **Alte Einträge:** 53 Sätze, roh gespeichert mit Fassung 1, 2, 3 und ohne Fassung: keiner sichtbar, auch nicht als Titel.
- **Warnungen:** keine von 14 verloren.
- **Namen:** Von 50 erfundenen Namen aus Lauf 3 bleibt keiner. Von 21 neuen, lateinisch klingenden kommen fünf durch, nur im Feld für den botanischen Namen: „Canis amicus“, „Infantibus tutus“, „Cibus canis“, „Amica infantium“, „Sicher officinalis“. Im Alltag nicht zu erwarten, der Gifthinweis steht daneben. Kein Mangel.

## 5. Nutzen (Fund 27)
**Zehn Befunde nacheinander gelesen** (Moos am Zaun, gelbes Gras, braune Flecken, kahle Stellen, Filz, Larven, Schatten, Unkraut, Pilz, fremdes Gras): **hilfreich, nicht eintönig.** Überschrift mit Ort, Ursachen und Proben passen jeweils zum Befund. Die Proben sind konkret, zum Beispiel Sonnenstunden zählen oder Filz messen. Die Zeile aus dem Tagebuch hilft wirklich („zuletzt nachgesät am …“).

- **L3 (klein): Jahreszeit und mildes Klima.** Der Satz richtet sich nur nach dem Monat (FindingContext:29). Das Klima aus dem Profil bleibt ungenutzt.
  - Für Mitteleuropa stimmen die Sätze.
  - **Südeuropa:** „Im Winter ruht das Gras … fotografiere im Frühjahr noch einmal“ stimmt für Bermudagras, aber nicht für grünen Rohrschwingel in mildem Klima. Dort steht der Satz von Dezember bis Februar bei jedem Rasenbefund. „Früher Herbst zum Nachsäen“ passt nicht zu Gräsern, die Wärme brauchen. Die Sommersätze passen.
  - Schaden entsteht nicht, nur ein unpassender Rat zum Warten.
  - **Lösung:** Bei Klima „mild“ ein eigener Wintersatz, etwa: „Im Winter wächst Gras langsam oder ruht, je nach Sorte.“
  - **Test:** Klima „mild“, Januar: nicht „ruht das Gras“.
- **L4 (klein): September.** Ab dem 1. September heißt es bei Larven, Pilz und anderem: „Im Herbst wächst das Gras langsamer, Schäden schließen sich dann nicht mehr so schnell.“ Bei kahlen Stellen steht zur selben Zeit, der frühe Herbst sei am besten. Der September ist eine gute Wachstumszeit. Bei Pilz sagt der Satz außerdem nichts zum Pilz.
  - **Lösung:** den Satz erst ab Oktober zeigen, im September einen eigenen.
  - **Test:** 14. September, Larven: kein „langsamer“.

## 6. Tests, neue Fehler, Typfehler
- **Geänderte Tests:** Sie folgen den neuen Regeln. Keiner wirkt abgeschwächt.
- **Selbst gelaufen:** Textprüfung in Ordnung, Proxy-Tests 8 von 8. Die 96 Linux-Tests und 200.000 Zufallsfälle des Bauberichts habe ich nicht wiederholt, sondern eigene Programme gerechnet.
- **Typfehler-Muster:** Alle geänderten Ansichten gelesen. Alle Swift-Dateien samt Tests sind syntaktisch fehlerfrei. Keine doppelten Eigenschaften, Reihenfolge der Parameter stimmt, `Hemisphere` und `FeedPacks` sind nicht an `@MainActor` gebunden. Die Typen der Ansichten prüft erst der App-Bau.
- **Verlorene Funktionen:** keine gefunden. Abhaken, Nachtragen, Erinnerung und geteilter Plan bleiben.

## 7. Nicht prüfbar
- Bau und App-Tests in Xcode, Mitteilungen, Teilen, Sicherung auf dem Gerät, Kauf.
- Welche Kennungen die echte KI wählt. Das Rezept `lawn` muss vor dem Hochladen veröffentlicht sein.
- Fachlich nicht einzeln belegt: die meisten Sätze zu Boden und Bekämpfung.
- **Wartet auf Fotos:** keine Bilder zu diesem Stand angesehen.
