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
