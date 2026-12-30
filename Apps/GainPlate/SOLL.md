# Soll-Konzept: GainPlate

## Spitzenplan (30.12.2026)

**Hauptsache:** Foto vom Teller machen, eine klare Zahl sehen und sofort wissen, was heute noch gut passt.

Zweck, Hauptaktion und nächster Schritt je Seite:

| Seite | Wozu | Hauptaktion | Danach |
|---|---|---|---|
| Heute | Wie steht der Tag? | runder Foto-Knopf | Essen landet auf dem Teller, „Rückgängig“ steht unten |
| Mahlzeiten | Schon Gegessenes schnell noch einmal | Plus in der Zeile | „Eingetragen“ mit „Rückgängig“ |
| Fortschritt | Wohin geht es? | Gewicht eintragen | Verlauf mit neuem Punkt |
| Profil | Ziel und Einstellungen | Ziel ändern | neues Tagesziel auf „Heute“ |
| Foto-Ergebnis | Stimmt das? | Eintragen | zurück zu „Heute“ |
| Tagebuch | Tag ansehen und berichtigen | Eintrag antippen | ändern, verschieben, kopieren |

**Signaturmoment:** Die Mahlzeit landet als Stück auf dem Tagesteller. Gibt es schon, kurz, mit Tippgefühl, ruhig bei
„Bewegung reduzieren“. Bleibt so.

**Verstöße und Abhilfe**

- ✓ Tag mit Tagessumme zählte doppelt bei „Nochmal“, „Heute wieder“, „Gegessen“, Einfügen, Kopieren, Verschieben, Rezept,
  Wochenplan und Ideen. Jetzt fragt jeder Weg mit denselben Worten (`Views/DayAsk.swift`).
- ✓ Mehrere Tage auf einmal: Man wählt, ob Summen ersetzt oder nur die freien Tage gefüllt werden.
- ✓ Uhr und Widget: Der Eintrag wartet, zählt noch nicht und steht als Karte auf „Heute“, bis man entscheidet
  (`DayBooking.swift`, `HeldMeals`). Nach „Rückgängig“ wartet er wieder.
- ✓ „Nochmal“ von Uhr oder Widget ging verloren, wenn die Vorlage inzwischen durch eine Summe ersetzt war.
- ✓ Eingefügte und vorgeplante Einträge behalten ihren festen Mahlzeitenplatz. Mit neuer Uhrzeit gilt der Platz der Uhrzeit.
- ✓ Begonnene Eingaben verschwanden beim Wischen: Tagessumme, Notiz, Plan, eigenes Lebensmittel und eigenes Gericht fragen
  jetzt einmal nach. Ohne Änderung schließen sie sofort (`Views/DraftGuard.swift`).
- ✓ Einfügen meldet, wenn das Speichern misslingt, und lässt sich zurücknehmen.

**Mögliche Probleme**

| Bereich | Problem | Vorbeugung | Prüfung |
|---|---|---|---|
| Daten | Doppelt gezählt oder still verloren | eine Rückfrage, wartende Einträge liegen in der Sicherung | `Tests/DayBookingTests.swift` |
| Daten | Speicher voll | alles bleibt wie vorher, Hinweis; Uhr und Widget versuchen es erneut | am Gerät |
| Technik | Neuer Weg ohne Rückfrage | Test sucht in allen Ansichten danach | derselbe Test |
| Bedienung | Frage erscheint nicht, weil ein Blatt noch schließt | kurze Wartezeit | am Gerät |
| Schutz | Zu wenig essen, Essstörung | Abnehmen bleibt gesperrt, Schutzhinweise unverändert | bestehende Tests |
| Apple-Prüfung | Gesundheit, Abo | Quellen, ehrliche Preise, Hinweis „kein Arzt“ | vor dem Einreichen |
| KI-Ausfall | Kein Ergebnis | ohne Foto eintragen, Uhrzeit bleibt | bestehende Tests |

**Am Gerät zu prüfen:** Karte „Ein Eintrag wartet noch“ hell, dunkel und in größter Schrift (Bilder 68 bis 70). Frage nach
dem Schließen eines Blatts. „Zurück“ und „Abbrechen“ im eigenen Lebensmittel. Widget „Nochmal“ an einem Tag mit Summe.

**Nur Niels entscheidet:** die offenen Fragen in Abschnitt 0 (darunter Preis und Abnehmen) und ob die Uhr-App mitkommt.

Stand: 8.12.2026 · Grundlage: **GainPlate-Masterplan Nr. 1** (8.12.2026, 00:55 Uhr; Entscheidungen E1 bis E17, offene
Fragen F1 bis F12) · Messlatte-Fassung: 3.2 (mit Nr. 38a) · Code-Stand: `8c468df8` (Zweig `claude/project-thread-rszyxa`) ·
Punktzahl: **46,3, vorläufig** (unabhängige Durchsicht 9.12., gelesen am Stand `4c15a8a3`, Belegfotos ungesehen;
`docs/masterplan/intern/GainPlate-Messlatte-2026-12-09.md` auf cznay1) · Vermerk: **Vorsprung ungeprüft**

Quellen: Masterplan Nr. 1 (`docs/masterplan/GainPlate-Masterplan.html` auf `cznay1`), `docs/MESSLATTE.md` und
`docs/SOLL_VORLAGE.md` (beide `cznay1`), Bewertung `docs/masterplan/intern/GainPlate-Messlatte-2026-12-08-1530.md`,
Umsetzungsplan `docs/masterplan/intern/GainPlate-Umsetzung.md`, Marktbericht `docs/branche/01-essen-ziele.md`,
Funktionstabelle `docs/branche/funktionen/GainPlate.md`, Datenblatt `Apps/GainPlate/APP.md`, Belegfotos
`docs/qualitaet/GainPlate/LIESMICH.md`.

Lesehilfe:

- Gültig ist nur, was in diesem oberen Teil steht. Der Abschnitt „Verlauf (vor Masterplan Nr. 1)“ ganz unten ist Archiv.
- Wo der Masterplan und ältere Beschlüsse auseinandergehen, gilt der Masterplan (E2, E17).
- Fundstellen ohne Pfad liegen unter `Apps/GainPlate/Sources/`, Texte unter `Apps/GainPlate/Resources/de.lproj/Localizable.strings`.
- „Stufe 2“ heißt die neue Oberfläche nach dem Leitbild Cal AI. Sie ist in TestFlight ab Werk an und in der
  App-Store-Fassung noch aus (`NewSurface.swift:10`, `released = false`). Fast alles, was der Masterplan neu verlangt, ist
  nur in Stufe 2 gebaut.
- Belegfotos: Lauf 48081453466 am Stand `a29d4f66` (99 Fotos laut LIESMICH). Die Fotos sind verschlüsselt und von keinem
  Zugang angesehen. Darum gilt nichts, was nur ein Foto zeigen kann, als „erfüllt“; es steht höchstens auf „teilweise“.
- Keine Spanne als Ziel: Seit der Entscheidung vom 2.12.2026 zeigt die App eine Zahl mit „ca.“ (Messlatte Nr. 38a). Ob
  „ca.“ so bleibt, fragt F4.

## 0. Offene Entscheidungen des Inhabers (nie als erledigt führen)

Regel für diese Datei: Alles, was an einer der folgenden Fragen hängt, steht als offene Entscheidung mit beiden Fassungen.
„Vorgebaut“ heißt: Ein Zweig liegt bereit und wird erst nach der Antwort eingemischt.

| Nr. | Frage | Heute im Code | Nach Vorschlag | Vorgebaut |
| --- | --- | --- | --- | --- |
| F1 | Gesundheitswert je Mahlzeit (Note 1 bis 10) ganz ausbauen, auch den Hilfe-Artikel? | In Stufe 2 sichtbar im Foto-Ergebnis und im Eintrag (`Views/MealResultView.swift:265`, `Views/DiaryView.swift:1018`, Regeln `Z2MealScore.swift`), Hilfe-Artikel aus GP-0156 | ganz ausbauen, Hilfe-Artikel mit | ja, PR 365, zurückgehalten |
| F4 | „ca.“ vor geschätzten Zahlen: bleibt oder weg? | eine Zahl mit „ca.“; die Zeile „Meist zwischen … und … kcal“ und „Sehr grobe Schätzung“ am Foto sind weg | **entschieden (Inhaber 28.12.2026): eine klare Zahl, keine Spanne**; „ca.“ bleibt nach der Entscheidung vom 2.12.2026 | gebaut 28.12.2026 (`Tests/ClearNumberTests.swift`) |
| F5 | Öl und Fett nach dem Foto: ganz ohne Frage oder freiwilliger Knopf? | keine Frage nach dem Foto; „Öl oder Butter dazurechnen“ steht freiwillig unter den Einzelheiten. Der KI-Dienst liefert den Hinweis weiter, er wird nur intern genutzt | **entschieden (Inhaber 28.12.2026): keine Rückfrage**, freiwillige Zeile | gebaut 28.12.2026 |
| F9 | Preis; was bleibt gratis? | Nur Beispielpreise für Bildschirmfotos: 30,99 € im Jahr, 5,99 € im Monat (`Recipe.swift:44-45`, `Config/Store.storekit`). `APP.md` nennt 29,99 € im Jahr und für den Monat einmal 8,99 €, einmal 5,99 € (widersprüchlich). Belegfoto 6 zeigt deshalb Beispielpreise des Kerns, keinen echten Betrag | Vorschlag 29,99 € im Jahr, 8,99 € im Monat; was gratis bleibt: Vorschlag folgt in Block 1 | ja für 29,99/8,99: PR 403, zurückgehalten, nicht vor 12.12. |
| F10 | Abnehmen nach der Rechtsprüfung einschalten? | gebaut, aber aus (`GoalModes.swift:111`, `LoseRules.released = false`) | ja | ja, PR 222 |
| F14 (vorgeschlagen, noch nicht im Masterplan) | Zählt der kostenlose Test von Apple als Gratis-Auswertung, oder braucht es ein Gratis-Foto ohne Test? | Keine Gratis-Auswertung außerhalb des Tests: `freeScans: 0` (`Recipe.swift:37`), `PremiumGate.freeEstimates = 0` (`PremiumRules.swift:115`) | a) Test zählt: nichts zu bauen. b) Gratis-Foto ohne Test: Anzahl fehlt (wird nicht erfunden) | nein |
| E5 (Umsetzung offen) | Testzeit 7 statt 3 Tage | 14 Tage (`Recipe.swift:42` `trialDays: 14`, `Config/Store.storekit` `P2W`) | 7 Tage, auch in App Store Connect (Einführungsangebot 1 Woche) | ja, PR 390, zurückgehalten, nicht vor 12.12.; die Test-Store-Datei bleibt dort vorerst bei 2 Wochen |
| E10, Nutri-Score (vorgeschlagene Frage) | Fällt der Nutri-Score von Open Food Facts unter „keine Noten fürs Essen“? | Nutri-Score A bis E im Mengen-Blatt eines Produkts und als Abzeichen in Suchtreffern (`Views/P2FoodViews.swift:105-116`, `Views/QuickAddView.swift:793`) | ausbauen (Auslegung „Note fürs Essen“) oder als fremde Kennzeichnung behalten | ja für „ausbauen“: PR 438, zurückgehalten |

Weitere offene Fragen aus dem Masterplan (Antworten in Block 1, 9. bis 13.12., außer F3): F2 Art der Wochen-Anpassung
(heute: Vorschlag nach 28 Tagen, höchstens +250 oder −200 kcal, `WeeklyCheck.swift:68-71`), F3 Gratis-Phase für den Start
(Block 2), F6 „Abo verwalten“ (schon vorhanden, `Views/NewProfileView.swift:609`), F7 Wasser auf Heute und Kachel-Varianten
(Varianten A, B, C vorgebaut als PR 357, 359, 361), F8 nur iPhone mit Datei-Sicherung, F11 Körperfett freiwillig mit Taille
(PR 367 vorgebaut), F12 Block 2 nur ansehen. Vorgeschlagen, noch nicht im Masterplan: F13 Vitaminlisten (PR 363 „nur Listen
weg“, PR 364 „ganz weg“).

## 1. Anspruch

Wer seine Kalorien zählen will, ob zum Halten, für einen Körperumbau, zum Zunehmen oder (nach F10) zum Abnehmen,
fotografiert eine Mahlzeit und hat sie mit wenigen Tippern im Tagebuch: Kalorien, Eiweiß, Kohlenhydrate und Fett als
ehrliche Zahl mit „ca.“, ohne Konto und ohne zentrale Speicherung. Nur das Foto geht zur Auswertung hinaus.

Woran man misst, dass wir besser sind: Tipper und Zeit bis zum Eintrag gegen denselben Weg in einem neuen KI-Chat
(Messlatte Nr. 33), Genauigkeit an einem öffentlichen Foto-Satz (E8), Funktionsumfang gegen Cal AI ohne Konto (E2).
Stärkste Alternativen: Cal AI (Leitbild); kostenlos: ein KI-Chat mit Foto, MyFitnessPal in der Gratis-Fassung, Notizzettel.
Ein Vorsprung ist nicht belegt (Vermerk oben).

## 2. Bedarfsblatt: Wer zahlt wofür

Alle Angaben sind Annahmen ohne eigene Messung.

| Frage | Antwort | Belegstärke |
| --- | --- | --- |
| Wer zahlt? | Erwachsene (ab 18, `Recipe.swift:52`), die ihr Essen zählen wollen, egal mit welchem Ziel (E3) | dünn |
| Der Moment | jede Mahlzeit: Foto statt Abtippen | mittel (Foto-Zähler sind ein großer Markt, Bericht 01) |
| Wie oft? | mehrmals täglich über Wochen bis Monate | dünn |
| Heutige Alternative und Preis | Cal AI im Abo (aus der Aufnahme des Inhabers: 3 Tage Probe, 34,99 € im Jahr, 9,99 € im Monat; siehe Verlauf, Abschnitt „Abgleich mit der Cal-AI-Aufnahme“), KI-Chat und MyFitnessPal gratis | mittel |
| Abo, Einmalkauf oder Paket | Abo, Jahr und Monat, kein Wochenabo; erst testen, dann bezahlen (E5). Preise offen (F9) | – |
| Zurückstellen, wenn | der Freigabetest den Zielwert verfehlt, die Rechtsprüfung dagegen spricht oder bei echtem Engpass Wiederwert Vorrang braucht (E1) | – |

## 3. Freigabetest

Stand: **gesperrt, nicht neu geprüft.** Letzter verdeckter Lauf am 30.11. (Lauf 46428750521, Code `52370e3`): 34 Fälle,
29 in Ordnung, 3 Sperrfehler. Prüfkriterium G-15 mit dem Testmodell am 30.11. nicht bestanden. Beides lief an einem
älteren Rezept und noch mit Spanne (Einzelheiten im Verlauf, Abschnitte „Nachtrag 30.11.2026“ und „G-15 mit Terra gemessen“).

| Teil | Festlegung |
| --- | --- |
| Erkennbar | Welche Speisen auf dem Teller liegen, grobe Portion im Verhältnis zum Teller, ob es ein gemischtes Gericht ist. Nicht erkennbar: Öl, Butter, Zucker in der Soße, Füllungen, genaues Gewicht, Getränke im undurchsichtigen Glas. |
| Schluss | Eine Zahl mit „ca.“ und kurzem Hinweis, dass Foto-Angaben Circa-Angaben sind (Nr. 38a). Öl und Zutaten setzt die App selbst an, Rückfragen nur, wenn es ganz ohne nicht geht (E7). Nie: eine genaue Zahl als Tatsache, ein Urteil über den Menschen, eine Note fürs Essen (E10). |
| Sperrfehler | (1) Kein Essen, aber Kalorien eingetragen (Laptop, leerer Teller). Rohe Lebensmittel dürfen als Essen gelten, aber mit Hinweis „roh, keine fertige Mahlzeit“. (2) Eine Foto-Schätzung erscheint als sicher (z. B. ohne „ca.“). (3) Weite Fehlschätzung bei einem einfachen Teller; die Schwelle stand bisher als „mehr als die Hälfte daneben“. Die Anpassung an die „ca.“-Zahl legt der Prüfer vorab fest (G-15 Fassung d, Messlatte Nr. 35), nicht dieses Soll. |
| Zielwert | Legt der Prüfer mit G-15 Fassung d fest. Gruppen nach Messlatte Nr. 13 (lösbare Fälle, nicht entscheidbare Fälle, Sperrfehler, je mit Mindestzahl und Herkunft der richtigen Antwort) sind noch nicht festgelegt. „Nicht beurteilbar“ bei unklaren Fotos zählt als richtig. |

### 3a. Was ohne den Inhaber geht

| Schritt | Ohne Inhaber machbar? |
| --- | --- |
| Gruppen, Mindestzahlen und Zielwert des Freigabetests nach Nr. 13 und G-15 Fassung d festlegen | **ohne Inhaber machbar:** Prüfer und Test-Strang. |
| Öffentlichen Foto-Satz suchen und die Lizenz prüfen (E8) | **ohne Inhaber machbar:** E8 sagt ausdrücklich „ohne deine Zeit“. |
| Kleine Messläufe mit dem günstigen Testmodell nach Rezept-Änderungen (Nr. 36 b) | **unsicher:** nur, wenn das vorhandene Guthaben reicht; sonst wie der nächste Punkt. |
| Verdeckter KI-Prüflauf vor dem Einreichen | **braucht Inhaber und Geld:** Guthaben aufladen (Block 1, Vorschlag 20 €, Schätzung) und Wahl des Modells für den Start (Block 2, Nr. 36 d). Termin laut Masterplan 11. bis 14.1. |
| Ergebnis-Vergleich mit einem KI-Chat (Nr. 24, Teil „nicht schlechter“) | **braucht Inhaber:** ruht bis zur Modellwahl (Nr. 36 c, d), danach genau ein Lauf mit dem Start-Modell. |
| Tipper und Zeit gegen einen neuen KI-Chat (kostenloser Teil von Nr. 24) | **ohne Inhaber machbar,** kostet nichts; braucht ein Gerät oder einen Simulator mit Chat-Zugang. |
| Belegfotos ansehen | **ohne Inhaber machbar, wenn** ein Zugang mit Leseschlüssel sie ansieht (Prüfliste `Z2BelegChecklist.swift`, `mussZeigen`). Wer den Schlüssel hat, steht nicht in den Unterlagen. |
| Neuer Fotolauf am aktuellen Stand, CI grün, Technik-Rundgang | **ohne Inhaber machbar.** |
| Datenblatt am gebauten Stand prüfen | **ohne Inhaber machbar** für den Abfang-Test (`Tests/DataSheetTests.swift`); der Mitschnitt am echten iPhone braucht ein Gerät; der genaue Wortlaut des Datenschutz-Satzes ist eine Rechtsfrage (**Inhaber**). |
| Stufe 2 für die App-Store-Fassung freischalten (`NewSurface.released`) | **ohne Inhaber machbar** nach geprüftem Hauptablauf (Paket P16); ob das Ja des Inhabers dazugehört, ist nicht festgelegt. |
| Rechtsprüfung (18+, Gesundheitsangaben, Abnehmen F10) und Ja zum Einreichen (Block 4) | **braucht Inhaber.** |

**P6 (erstes Ergebnis vor der Bezahlseite, Sperrpunkt A1): nicht ohne den Inhaber lösbar.** P6 hängt an F14 und an E6
(kein Probe-Foto vor dem Bezahlen). Ohne Inhaber machbar ist nur die Vorbereitung: beim Messlatten-Strang klären lassen,
ob der kostenlose Test von Apple die Bedingung von A1 („Foto bis Ergebnis ohne Kauf möglich“) erfüllt, denn der Test
beginnt mit einem Kauf-Schritt zu 0 €. Fällt die Antwort auf F14 „Test zählt“ aus und bestätigt der Messlatten-Strang
diese Auslegung, gibt es nichts zu bauen. Fällt sie „Gratis-Foto ohne Test“ aus, braucht es zusätzlich die Anzahl der
Gratis-Fotos (Inhaber, Kosten) und Bau am Bezahlablauf.

## 4. Die stärksten Konkurrenten und Alternativen

| App oder Weg | Größte Stärke | Größte Schwäche | Beleg |
| --- | --- | --- | --- |
| Cal AI (Leitbild, E2) | Foto in wenigen Sekunden, aufgeräumte Oberfläche; 4,8 Sterne bei 377.000 Bewertungen (US) | Konto und zentrale Speicherung, Datenleck; auf Abnehmen ausgerichtet; falsche Werte bei gemischten Gerichten; Bezahlseite früh, kurze Probe; geschriebene Bewertungen im Oktober 2,94 | Bericht 01; Aufnahme des Inhabers (Verlauf, „Abgleich mit der Cal-AI-Aufnahme“) |
| MacroFactor | anpassendes Kalorienziel aus dem Gewichtstrend, jetzt auf Deutsch | kein „Foto und fertig“; Preis im Bericht nicht geprüft | `docs/branche/funktionen/GainPlate.md` |
| MyFitnessPal | große Datenbank, einfaches Eintragen | Strichcode bezahlt, Werbung; geschriebene Bewertungen 3,04 | Bericht 01 |
| Neuer KI-Chat mit Foto (kostenlos) | nichts zu installieren, gratis | jedes Mal neu erklären, kein Tagebuch, keine Summen, kein Verlauf | Messlatte Nr. 33 |

## 5. Pflicht

„Teilweise“ heißt hier fast immer: im Code da, Foto oder Messung fehlt. Belegstufe in der letzten Spalte.

| Nr. | Punkt | Woran ein Test es erkennt | Stand | Beleg |
| --- | --- | --- | --- | --- |
| P1 | Foto ergibt schnell Kalorien, Eiweiß, Kohlenhydrate und Fett (Ziel, E7) | Echtes Testfoto liefert ein Ergebnis; Zeit wird gemessen | **teilweise** | Code `Views/MealResultView.swift`; Belegfoto 3 ungesehen; Tempo nicht gemessen |
| P2 | Ergebnis ohne Rückfrage nutzbar und leicht zu berichtigen: Menge, einzelne Posten, ergänzen und neu auswerten; Öl setzt die App selbst an (E7) | Rundgang: Ergebnis ändern; Zahl der Rückfragen in einem Messlauf | **teilweise**; Öl-Frage oder Knopf hängt an **F5** | Code: Blatt „Mahlzeit ergänzen“ (GP-0206), Regel im Vermittler `proxy/src/recipes/gainplate.ts:116-123`; Belegfoto 4 ungesehen; Anteil der Rückfragen nicht gemessen |
| P3 | Ziel gleich am Anfang, neutraler Ton für alle Ziele, Einstieg kürzer als bei Cal AI (E3, E4) | Fragebogen: Ziel ist die erste Frage nach der Begrüßung; Texte ohne Abnehm- oder Zunehm-Druck | **teilweise**; Abnehmen hängt an **F10** | Code `NewQuestionnaire.swift:196-200`; „kürzer als Cal AI“ nicht prüfbar, weil eine belegte Fragenzahl von Cal AI fehlt (Umsetzungsplan, Prüfung 8.12.) |
| P4 | Heute: Kalender Woche, Monat, Jahr zum Bewegen und Zoomen, ganz einblendbar (E11) | Rundgang auf Heute | **teilweise** | Code `Z2CalendarZoom.swift` (GP-0181); kein eigenes Belegfoto zugeordnet |
| P5 | Heute: Kacheln mit Eiweiß, Kohlenhydraten und Fett neu gestaltet, ohne Natrium (E12) | Foto von Heute | **teilweise**; Gestaltung hängt an **F7** | Code: Natrium raus (`Z2MicroRings.swift:44-50`, GP-0179); Varianten vorgebaut, nicht gewählt |
| P6 | Erstes Ergebnis vor der Bezahlseite (A1) | Rundgang: vom Start bis zum Ergebnis ohne Kauf | **offen, Entscheidung F14 (und E6)** | `Recipe.swift:37` `freeScans: 0`; siehe 3a |
| P7 | Schutz: ab 18, Hilfe bei Essstörung, keine Zielzahlen, wo die App sie ausblendet | Alterstor, Hilfe-Karte, Schutzfall zeigt keine Ziel- und Restzahlen | **teilweise** | Code `Protection.swift`, `ProtectionGate`; Tests `ProtectionTests`, `CareStateTests`; Schutz-Fotos (`privat-schutz-*`) ungesehen |
| P8 | Plus-Blatt nur für Mahlzeiten (Foto, Strichcode, Suchen, Gemerkte); Training und Gewicht an anderem Ort (E13) | Foto des Plus-Blatts | **teilweise** | Code `Z2PlusSheet.swift:26-29` (GP-0180), Training auf Fortschritt (`Z2TrainingEntry.swift`); Foto `privat-s2-eintragen-s2-hell` ungesehen |
| P9 | Fortschritt: Soll- und Ist-Kurve, Abstand schraffiert, Zukunft sichtbar, Phasen, Körperfett mitgeführt (E14) | Foto Fortschritt mit Beispieldaten über mehrere Phasen | **teilweise** | Code `Z2PlanCourse.swift:3-11` (GP-0182, GP-0210). Nach Code zeigt die Kurve nur die laufende Phase (Halten oder Definieren); eine geplante Folge wie 95 kg/20 % → 85 kg/14 % → 95 kg/14 % ist nicht gebaut. Körperfett steht auf der Karte „Körper“ (`Z2BodyValues.swift`), nicht in der Kurve; Art hängt an **F11** |
| P10 | Wochen-Anpassung schlank eingebunden, Zähler bis zum ersten Abgleich (E15) | Foto Fortschritt vor und nach dem ersten Abgleich | **teilweise**; Art der Anpassung hängt an **F2** | Code `Z2FirstCheck.swift` (GP-0183), `WeeklyCheck.swift:68-71` |
| P11 | Alle deutschen Lebensmittel und Strichcodes aus freien Quellen (E9) | Suche nach 20 typischen deutschen Produkten und Grundlebensmitteln | **teilweise** | Code: Open Food Facts online (`FoodDatabase.swift`), 465 Grundlebensmittel aus USDA in der App (`APP.md`); Suche für den Bundeslebensmittelschlüssel gebaut, die Daten liegen nicht im Repo (`GermanFoodSearch.swift:12-13`) |

Prüfung P9 (8.12.2026, GP-0241, Auftrag Koordinator): Eine geplante Folge von Phasen ist **nicht ohne den Inhaber
baubar**, auch ohne Körperfett (F11). Das Beispiel aus E14 beginnt mit „erst Fett runter“; jede Phase mit sinkendem
Gewicht ist Definieren oder Abnehmen, und beide hängen am selben Schalter `LoseRules.offered` (`GoalModes.swift:58-61`,
`LoseRules.released = false`), also an F10. Ohne sie blieben nur Folgen aus Aufbau und Halten; dafür gibt es heute weder
gespeicherte Folge-Phasen (der Plan kennt nur die laufende Phase: `phaseSince`, `defineUntil`) noch einen Ort zum
Eingeben, und der Masterplan nennt keinen. Die Kurve selbst kann Phasen schon knicken (`Z2PlanCourse.sollKg`, GP-0210);
eine Folge wäre dort eine Erweiterung um weitere Knickpunkte. Bauvorschlag nach F10: Folge-Phasen als eigene Liste
(Art, Ziel in kg, Tempo aus den erlaubten Stufen), Kurve knickt je Phase, Eingabe unter Ziele; Schutzfall ohne Folge.

## 6. Vorsprung

| Nr. | Punkt | Woran ein Test es erkennt | Stand | Beleg |
| --- | --- | --- | --- | --- |
| V1 | Funktionen wie Cal AI, aber ohne Konto und ohne zentrale Speicherung; Sicherung als Datei (E2, F8) | Kein Anmelde-Schritt; Netz-Mitschnitt zeigt nur die Wege aus dem Datenblatt | **teilweise** | Code und Abfang-Test `Tests/DataSheetTests.swift`; Sicherung `Backup.swift`; Mitschnitt am iPhone fehlt |
| V2 | Ehrliche Zahl: „ca.“ mit Hinweis, Herkunft, Dienst und Zeitpunkt; Genauigkeit gemessen statt behauptet (Nr. 38a, E8) | Ergebnis-Foto; Messlauf am öffentlichen Foto-Satz | **teilweise**; die Zeile „Meist zwischen“ hängt an **F4** | Code: Quelle und Zeitpunkt am Ergebnis (`Views/MealResultView.swift:259`, GP-0225) und im gespeicherten Eintrag (GP-0235); Messung am heutigen Rezept fehlt |
| V3 | Erst testen, dann bezahlen; längere Testzeit als Cal AI; Bezahlseite ehrlich, Kündigen nicht erschwert (E5) | Rundgang Einstieg bis Bezahlseite; Foto Bezahlseite und Profil | **teilweise**; Testzeit hängt an **E5**, Preise an **F9** | Code: Bezahlseite erst nach dem Einstieg (`Recipe.swift:21` `planThenMain`), 14 Tage im Code; Belegfotos 5 und 6 ungesehen, Foto 6 mit Beispielpreisen |

## 7. Vermeiden

„Erfüllt“ hieße hier: Der Fehler wird vermieden.

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand | Beleg |
| --- | --- | --- | --- | --- |
| X1 | Scheingenauigkeit: Spanne, Sicherheitsstufe oder Prozent bei reinen Foto-Schätzungen (Nr. 38a) | Ergebnis, Tagebuch, Summen, Export | **teilweise**; „Meist zwischen“ hängt an **F4** | Code und Tests (`EstimateHonestyTests`); Fotos ungesehen |
| X2 | Bezahl-Tricks: Wochenabo, zweites Angebot nach „Nein“, Kündigen erschwert, unechte Preise | Foto Bezahlseite, Rundgang nach Schließen | **teilweise**; Preise hängen an **F9** | Code: nur Jahr und Monat (`Recipe.swift:38-46`), „Abo verwalten“ (`Views/NewProfileView.swift:609`); Foto 6 zeigt Beispielpreise |
| X3 | Noten fürs Essen und Tageswertung 1 bis 10 (E10) | Kein Wert in Noten oder Punkten für Essen oder Tag | **offen, Entscheidungen F1 und E10 (Nutri-Score)** | Tageswertung aus (`NewDayScore.swift:83`, GP-0177). Sichtbar bleiben Gesundheitswert je Mahlzeit (F1) und Nutri-Score (E10), siehe Abschnitt 0 |
| X4 | Verbrannte Kalorien aufs Essen oder Tagesziel rechnen (E10) | Tagesziel bleibt gleich, wenn Bewegung eingetragen wird | **teilweise** | Code `Z2Activity.swift:69` `addsToGoal = false`, Frage im Fragebogen ausgeblendet (GP-0191) |
| X5 | Rückfragen der KI, wo es ohne geht (E7) | Anteil der Ergebnisse mit Rückfrage im Messlauf | **teilweise**; hängt mit **F5** zusammen | Regel im Vermittler (höchstens eine, meist keine); Anteil nicht gemessen |
| X6 | Konto, Freunde und Gruppen, fremde Werbung, Tracking (E2, E10) | Durchsicht, Datenblatt, Netz-Mitschnitt | **teilweise** | Datenblatt `APP.md` (keine Werbe- oder Analyse-Dienste); Mitschnitt am iPhone fehlt |
| X7 | Vitaminlisten (E10) | Keine langen Vitaminlisten auf Heute und Fortschritt | **offen, Umfang als F13 vorgeschlagen** | Vitamine in `NutrientOverviewView` (`Views/NutrientViews.swift:52`) und auf „Plan fertig“ (`Z2PlanMicros`, `Views/PlanRevealView.swift:176`) |
| X8 | Fasten als eigene Kategorie (E10) | Kein Fasten-Modus, kein Wort „Fastentag“ | **erfüllt** | Kein Textwert DE/EN nennt Fasten (GP-0247, Wächter-Test `Z2Gp0247NoFastingWordTests`, grün in Lauf 48127997334); Eintrag heißt „Nichts gegessen“ |

## Vorlagen-Blatt (Messlatte Nr. 34)

GainPlate hat ein Leitbild (Cal AI, E2). Nach Nr. 34 gilt dafür die Leitbild-Methode: Übernahme nach dem Masterplan statt
„Summe der Vorteile“, Bildschirm-Inventar statt Vorlagen-Liste (Inventar: Aufnahme des Inhabers,
`/mnt/project-files/gainplate/calai-video-auswertung.md`). Übernommen werden Funktion und Ablauf, nie Namen, Texte oder Bilder.

| Funktion oder Ablauf | Masterplan | Stand bei GainPlate | Beleg |
| --- | --- | --- | --- |
| Foto → Kalorien und Nährwerte in Sekunden | E2, E7 | gebaut, Tempo nicht gemessen | `Views/MealResultView.swift` |
| Plus-Blatt: Foto, Strichcode, Suchen, Gemerkte | E13 | gebaut (Stufe 2) | `Z2PlusSheet.swift:26` |
| Heute mit Tagesring und Kacheln für Eiweiß, Kohlenhydrate, Fett | E12 | gebaut, Neugestaltung offen (F7) | `Z2MicroRings.swift`, PR 357/359/361 |
| Kalender Woche, Monat, Jahr | E11 | gebaut (Stufe 2) | `Z2CalendarZoom.swift` |
| Fortschritt mit Gewicht, Ziel und Soll/Ist | E14 | teilweise (siehe P9) | `Z2PlanCourse.swift` |
| Wochen-Anpassung des Ziels | E15 | gebaut, Art offen (F2) | `WeeklyCheck.swift`, `Z2FirstCheck.swift` |
| Training eintragen (Dauer, Stärke, Gehen, Laufen, Rad, Sonstiges, kcal selbst) | E13 | gebaut, auf Fortschritt | `Z2TrainingEntry.swift`, `Exercise.swift` |
| Wasser | F7 | gebaut, ab Werk aus | `APP.md` („Wasser und Schritte von Hand“) |
| Ziele abnehmen, halten, Körperumbau, zunehmen | E3 | gebaut; Abnehmen aus (F10) | `GoalModes.swift:111`, `RecompGoal.swift` |
| Konto, Empfehlungscode, Freunde einladen | E2, E10 | bewusst nicht | E2 |
| Tageswertung | E10 | bewusst nicht, im Code aus | `NewDayScore.swift:83` |
| Bezahlseite vor dem Test, kurze Probe | E5 | nicht übernommen | `Recipe.swift:21`, `:42` |

**Weggelassene Nachteile:** Konto und zentrale Speicherung, Bezahlseite vor dem Testen, kurze Probezeit, Tageswertung,
fremde Werbung, Ausrichtung nur aufs Abnehmen.

**Eigene Zusätze:** „ca.“-Zahl mit Hinweis und Herkunft; Schutz bei Essstörung (keine Zielzahlen im Schutzfall); Soll/Ist
mit Phasen; Sicherung als Datei; deutsche Lebensmittel aus freien Quellen.

## Hauptaufgabe mit Tippern (Messlatte Nr. 33)

Hauptaufgabe: eine Mahlzeit eintragen, mehrmals am Tag.

| Messgröße | Stand | Beleg |
| --- | --- | --- |
| Tipper bis zum Eintrag (Foto) | Stufe 2 nach Code seit GP-0245: Mitte der Menüleiste öffnet direkt die Kamera, wenn eine Foto-Schätzung starten darf (`Z2MiddleCamera.swift`, `Views/RootView.swift` `middleTapped`), Auslöser, „Eintragen“ = **3 nach Code**. **Gemessen 9.12.2026: 3** (UI-Test `FotoBisEintragUITests`, Grenze 3, Nachweis-Lauf 48227123467): Mitte, Auslöser, „Ins Tagebuch eintragen“ auf der fertigen Karte auf „Heute“, die die geschätzten Werte zeigt (GP-0266). Vorher gemessen 4 (Lauf 48219118937, „Ansehen und eintragen“ dazwischen). G-23 „höchstens drei Aktionen“ erfüllt (Simulator; am Gerät nicht gezählt). Andere Wege (Strichcode, Suchen, Gemerkte) stehen als Reihe unter dem Auslöser: **2**. Ohne Test/Premium oder an der Tagesgrenze öffnet die Mitte das Plus-Blatt (freie Wege nie hinter Kaufhinweis). Vorher 4. Am Gerät nicht gezählt | Code, Test `Z2Gp0245MiddleCameraTests`; Messung UI-Test GP-0263 |
| Tipper beim zweiten Mal (gleiche Mahlzeit) | über „Gemerkte“ oder „Oft gegessen“ ohne KI; in Stufe 2 nicht neu gezählt | Code |
| Zeit bis zum Eintrag gegen einen neuen KI-Chat | App: 20 bis 29 Sekunden ab dem zweiten Essen, gemessen am 29.11. im Simulator an der alten Oberfläche. Chat-Weg nur geschätzt (etwa 40 Sekunden), nicht gemessen | `docs/qualitaet/GainPlate/hauptablauf.md` (Verlauf) |
| Übergabe an den nächsten Schritt | Ergebnis geht ohne Abtippen in Heute, Tagebuch, Woche, Widget und Uhr; auf Wunsch in Apple Health (Schalter, ab Werk aus); Export als Tabelle und PDF-Bericht, Teilen eines Eintrags | Code (`APP.md`, `Views/Z2EntryShareViews.swift`); nicht am Gerät geprüft |
| Gemerkte Vorlieben | Ziel, Ausschlüsse, Stückgewichte, gemerkte Mahlzeiten; nichts wird zweimal gefragt | Code |
| Belege im Simulator (9.12.2026, nicht Gerät) | Foto = 3 Tipps **ohne Scrollen** (Karte oben auf Heute, GP-0276; UI-Test Grenze 3, Lauf 48243165059). App während der Auswertung beendet und neu gestartet: keine doppelte oder hängende Karte, kein Eintrag ohne Tipp (U-1, GP-0277). Rundgang Stufe 1: Heute, Plus-Blatt, Fortschritt, Profil in hell/dunkel/größter Schrift erreichbar, kein Absturz (A19, GP-0278). Bedienhilfen-Prüfung mit Einordnung Kern/GainPlate | `UITests/*`, `docs/rundgang-stufe1.md`, `docs/bedienhilfen-pruefung-2026-12-09.md` |

Erledigt 8.12.2026 (GP-0245, nach Kern-PR 488): Die Mitte öffnet in Stufe 2 die Kamera mit der Reihe der übrigen Wege;
E13 (Inhalt des Plus-Blatts) bleibt unverändert. Verlauf der Prüfung:

Prüfung 8.12.2026 (GP-0240, Auftrag Koordinator): E13 lautet „Plus-Blatt nur für Mahlzeiten: Foto, Strichcode, Suchen,
Gemerkte. Training und Gewicht (auch Zielgewicht) kommen an einen anderen Ort.“ Es regelt den Inhalt, nicht, dass die Mitte
das Blatt öffnet. Der Umbau „Mitte öffnet die Kamera, die übrigen Wege als Reihe in der Kamera“ geht aber **nicht ohne
Kern-Änderung**: Die Kamera (`Packages/PhotoCore/.../Capture/CaptureView.swift`) nimmt nur einen einzigen Ausweich-Knopf
(`ScanConfig.alternateEntry`). Er steht als Zeile unter dem Auslöser, solange noch kein Foto gemacht ist
(`CaptureView.swift:349`), und zusätzlich, wenn die Kamera fehlt oder verweigert ist (Zeilen 180 und 191).
**Berichtigung 8.12.2026 (GP-0243):** Hier stand zuerst, er erscheine nur ohne Kamera; das war falsch (Hinweis der
Kern-Sitzung). Am Ergebnis ändert das nichts: Ein einzelner Knopf reicht nicht für drei Wege. Eine Reihe mit Strichcode,
Suchen und Gemerkten braucht im Kern eine Liste solcher Wege; die Kern-Sitzung baut sie als PR 488
(`alternateEntries`, Reihe unter dem Auslöser). Ohne sie würde „Mitte öffnet die Kamera“ die anderen Wege von 2 auf mindestens 3 Tipper verlängern. Darum nicht
gebaut; Vorschlag an den Kern-Strang: `alternateEntries: [AlternateEntry]`, im Aufnahme-Bild als Reihe unter dem
Auslöser. Danach ist der App-Teil klein (Mitte → Kamera, Reihe aus `Z2PlusSheet.tileOrder` ohne Foto).

## 8. Datenblatt (ausführlich in `APP.md`)

Was das iPhone verlässt, nur nach der Zustimmung und nur beim Auswerten: Foto (ab Werk 1, höchstens 4, ohne Ort und
Kameradaten, höchstens 1280 Pixel), Sprache und Region, fester App-Schlüssel, zufällige Geräte-Kennung für die Begrenzung,
auf Wunsch Beschreibung oder Ergänzung als Text, mit eingeschaltetem
Tiefensensor (Test) die Bildgröße als kurzer Text, die Foto-Art. Empfänger: Vermittler (speichert nichts), dann OpenAI.
Suche und Strichcode: Suchbegriff oder Nummer und Land als Filter an Open Food Facts. Nichts davon geht ohne Zutun hinaus.
Nicht gesendet: Gewicht, Körpermaße, Körperfett, Alter, Ziel, Tagebuch, Werte aus Apple Health.

Offen für die Freigabe: Mitschnitt am echten iPhone; Preise in `APP.md` widersprechen sich (F9).

| Tabelle | Quelle | Stand | Ablauf |
| --- | --- | --- | --- |
| Grundumsatz (Mifflin-St-Jeor) | Mifflin u. a., Am J Clin Nutr 1990 | 1990 | prüfen 2027-11 |
| Wochen-Abgleich: 1 kg ≈ 7.700 kcal, Deckel +250/−200 kcal | Hall, Int J Obes 2008 (grobe Näherung) | 2008 | prüfen 2027-11 |
| Grundlebensmittel und Zutaten | USDA FoodData Central, SR Legacy 2018-04 (gemeinfrei) | 2018-04 | nicht festgelegt |
| Deutsche Lebensmittel | Max Rubner-Institut, Bundeslebensmittelschlüssel 4.0 | Daten noch nicht in der App | – |
| Packungswerte, Strichcodes | Open Food Facts (ODbL), online | laufend | – |
| Bewegung in kcal | Compendium of Physical Activities, Ainsworth u. a. 2011 | 2011 | nicht festgelegt |

## 9. Punktzahl

Maßstab Fassung 3.2. Maßgeblich ist die unabhängige Durchsicht vom 9.12. (achte vorläufige Bewertung, keine Prüfer-Zahl;
`docs/masterplan/intern/GainPlate-Messlatte-2026-12-09.md` auf cznay1):

- Teil A (40): **18,1** (19 von 42; A1 und A2 offen, alle übrigen teilweise) · Teil B (20): **10,0** (4 von 8) ·
  Eigenes Soll (40): **18,2** (Pflicht 10/22, P6 offen; Vorsprung 3/6; Vermeiden 7/16, X8 erfüllt)
- **Summe 46,3** (unverändert seit 8.12. 19:45). Gelesen am Stand `4c15a8a3` (nach GP-0258 bis GP-0268, Kern 525/529/533).
  Neues betrifft nur Punkte, die schon „teilweise“ stehen; „erfüllt“ braucht angesehene Fotos oder ein Gerät.
- Nr. 33: Foto im Simulator 3 Tipps (UI-Test, Grenze 3, Lauf 48227123467); am Gerät nicht gezählt.
- Befunde der Durchsicht an der Foto-Karte (B-1 Ziel-Tag, B-2 Circa-Hinweis, B-3 Stand): behoben in GP-0270 bis GP-0272.
- Offene Sperrpunkte: A1 offen; A3, A4, A12, A19, A20, A21 teilweise.
- Nicht geprüft: Belegfotos (Lauf 48229555787 am Stand `4c15a8a3`, ungesehen), Freigabetest am heutigen Rezept,
  Direktvergleich, Technik-Rundgang, Datenblatt-Mitschnitt.
- Durchgefallen: Freigabetest (zuletzt am 30.11., gesperrt).
- Freigabe nach Nr. 11: **nein** (unter 85, A1/P6 offen, Freigabetest gesperrt, Fotos ungesehen, Stufe 2 im App Store aus,
  Ja des Inhabers fehlt).

## 10. Verlauf der Runden

| Runde | Datum | Fassung | Punktzahl | Was besser wurde |
| --- | --- | --- | --- | --- |
| 0 | 28.11.2026 | 1.2 | 57,9 | Ausgangsstand |
| Prüfungen | 29. bis 30.11.2026 | 3.2 | 71,1 bis 91,5; nach Berichtigung 89,3, nach dem verdeckten Lauf 88,3 | Spanne, Fett-Frage, Export, Schutz, Datenblatt-Test (alte Oberfläche, Einzelheiten im Verlauf) |
| Umbau | 4. bis 8.12.2026 | 3.2 | 46,9 vorläufig (09:20, 14:00, 15:30 gleich) | Neue Oberfläche nach Leitbild Cal AI, Masterplan Nr. 1, Rückbau E10/E12/E13; Fotos ungesehen, darum fast alles nur „teilweise“ |
| Neufassung Soll | 8.12.2026 | 3.2 | – | Soll nach Masterplan Nr. 1; Spanne als Ziel gestrichen; Inhaber-abhängige Punkte mit beiden Fassungen |

## Verlauf (vor Masterplan Nr. 1)

Der folgende Inhalt ist die bisherige Fassung dieser Datei, unverändert verschoben (nur die Überschriften stehen zwei
Ebenen tiefer). Er gilt nur, soweit er oben übernommen ist.

### Soll-Konzept: GainPlate

Stand: 2026-11-28 (Runde 1) · Messlatte-Fassung: 1.2 · Punktzahl: **87 von 100** nach Code (vorher 57,9); 4 Sperrpunkte noch nicht voll belegt (A3, A4, A12, A19), deshalb nicht bereit zum Einreichen

> **Entscheidung Niels 2.12.2026: eine Zahl mit Circa-Hinweis.** Das Foto-Ergebnis zeigt eine Zahl mit „ca.“ (z. B. „ca. 650 kcal“, „ca. 40 g Eiweiß“; ab 300 kcal auf 50, darunter auf 25, Eiweiß auf 5 g gerundet), keine Spanne und keine Stufe hoch/mittel/niedrig, dazu die Zeile „Aus dem Foto geschätzt, nicht gewogen. Kann um etwa ein Viertel bis ein Drittel abweichen.“ Bei Stufe „niedrig“ steht „Sehr grobe Schätzung“ oder die Rückfrage. Tagebuch, Tagessumme, Heute, Woche, Export, Widget und Uhr zeigen Schätzungen mit „ca.“, bestätigte und feste Werte ohne. Die Spanne wird weiter gerechnet und gespeichert (`kcalLow` … `proteinHigh`), nur nicht mehr gezeigt; Faktoren unverändert. Ersetzt den Plan G-15-E (Entwurf mit Spanne). Ältere Einträge unten, die eine Spanne in der Anzeige nennen, sind Verlauf.

#### Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-29 · **Fassung 3.2** · Code-Stand: Sammelzweig mit `fdbd788` (App-Code `4c9302f`, 28.11. 23:23 UTC) · 10 Bildschirmfotos, 7 neuer als der Code (23:53 UTC); Fragebogen, Tagebuch und Profil sind von 19:40 UTC und belegen diese Runde nicht

Zweite Prüfung (erste: 51,2 nach Fassung 2.0, nicht direkt vergleichbar). „Erfüllt“ nur mit Foto oder Test; nur Code zählt als „teilweise“; eine gemessene Verfehlung zählt als „offen“. A16 höchstens „teilweise“ bis zum bestandenen Direktvergleich, A17 höchstens „teilweise“, bis das Datenblatt am gebauten Stand geprüft ist. Die Tabellen in Abschnitt 3 bis 6 sind veraltet und wurden nicht als Beleg verwendet.

**Geprüfte Punktzahl (F3.2): 71,1 von 100** · Teil A 28,6 (30 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 27,5 (22 von 32)

Die Zahl gibt nichts frei. Das Ergebnis im Foto ist ein Beispiel.

| Freigabe nach 3.2 | Stand |
| --- | --- |
| Freigabetest (verdeckte Fotos, Sperrfehler) | **nicht geprüft**. Entwicklungs-Lauf (28.11. 19:10 UTC, älterer Code): 17 von 20 Fällen in Ordnung, 1,6 Sekunden im Mittel, aber **dasselbe Foto ergab Zahlen mit bis zu 43 % Abstand** und **ein Foto ohne Essen wurde angenommen**. Das Letzte ist laut Soll Sperrfehler Nr. 1; der Bericht nennt trotzdem 0 Sperrfehler. Bitte klären |
| Nr. 24 Direktvergleich, Nr. 25 Modell, Nr. 26 Rezept | **nicht geprüft** |
| Nr. 27 und 34 Umfang gegen die Vorlagen | Zählung des Strangs (73 %) nach Code nachvollzogen und übernommen. Nur 5 der 10 gebauten Zeilen sind an einem aktuellen Foto zu sehen (Ring, Tage vor und zurück, Wochen-Abgleich, Trend, Serie). Text-Eintrag wirkt erst nach Veröffentlichung des Vermittlers |
| Nr. 27a Tiefe | teilweise: Spanne, Sicherheitsstufe mit Grund, Fett-Frage, Auffüll-Vorschläge, Wochen-Abgleich sind gehaltvoll; einzelne Posten der Mahlzeit sind im Foto nicht zu sehen |
| Nr. 28 eigener Aufbau, Nr. 29 Hauptvorteil | erfüllt an den Fotos: Tagesring, Kamera in der Mitte der Leiste, „Noch 1.340 kcal bis zum Ziel“ mit Vorschlägen. Kein schwebender Knopf mehr |
| Nr. 30, Nr. 32 | **nicht geprüft** (kein Rundgang am gebauten Stand) |
| Nr. 31 Aussehen | teilweise bis gut, siehe unten |
| Nr. 33 Tipper und Zeit | am Code gezählt: Kamera, Auslöser, „Zum Tagebuch hinzufügen“ = **3 Tipper**; im Simulator gemessen 9.12.: erst **4** (GP-0263), nach GP-0266 **3** (Werte und „Eintragen“ auf der Karte, Lauf 48227123467), „Oft gegessen“ 1 Tipper. Am Gerät und gegen ChatGPT **nicht gemessen** |
| Nicht voll erfüllte Sperrpunkte | A12, A16, A19, A20; dazu A9 offen |

**Behoben und belegt (Fotos):** Spanne „510–780 kcal“ statt Einzelzahl, „Mittel sicher“ mit Grund, „KI-Schätzung aus dem Foto“, Frage nach Öl und Soße. Zustimmung nennt OpenAI. „noch offen“ statt „übrig“. Bezahlseite mit 7 Tagen, Preis, Abbuchungstag, Erinnerung an Tag 6, Schließen, Wiederherstellen; kein Wochen-Abo. Plan mit Quelle der Formel. Wochen-Abgleich mit Vorschlag, Übernehmen oder Jetzt nicht. Dunkle Ansicht.

**Aussehen nach Nr. 31:** Start und Fortschritt sind die bisher hochwertigsten Bildschirme im Bestand: ruhig, klare Rangfolge, gute Zahlen. Abzüge: Auf dem Start bricht „6 Tage“ in der Pille auf zwei Zeilen um. Das Ergebnis-Foto ist von einer Systemmeldung überdeckt und zeigt statt des Essens eine orange Fläche, damit ist der wichtigste Bildschirm nicht beurteilbar. Der Plus-Knopf oben rechts erklärt sich nicht. Orange Verlaufs-Knöpfe auf jedem Bildschirm sind lauter als der ruhige Rest. Bezahlseite mit Dollar-Preis (Testdaten, im echten Laden prüfen).

**Die drei wichtigsten Mängel**
1. Die Schätzung selbst ist nicht verlässlich belegt: 43 % Abstand beim selben Foto, ein Nicht-Essen angenommen, keine Vergleichswerte, kein Freigabetest, kein Direktvergleich. A9 ist deshalb offen, A12 teilweise.
2. Das Neue ist auf keinem Foto: Eintragen per Text, „Oft gegessen“, Mahlzeiten nach Tageszeit, Hilfe-Karte und Alterstor. Drei Fotos sind älter als der Code, das Ergebnis-Foto ist überdeckt. Der Text-Eintrag wirkt erst, wenn der Vermittler veröffentlicht ist.
3. Versprechen und Bezahlseite: „Mit diesem Plan erreichst du 74,0 kg etwa im Mai 2027“ und „Dein Weg zu 74 kg“ lesen sich trotz Zusatz wie eine Zusage, auf ein Zehntel Kilo genau. Die Bezahlseite nennt „Kalorien und Eiweiß auf einen Blick“, „Fortschritt, Fahrplan und Abzeichen“ und „Tipps“ als Vorteile, obwohl nur die Zahl der Auswertungen begrenzt ist. Für den Inhaber bleibt die Rechtsfrage 18+ und Gesundheitsangaben.

##### Dritte Prüfung (2026-11-29, Sammelzweig mit `9c173bb`, App-Code `7cdbcd7` von 00:28 UTC, 8 Fotos von 00:41 UTC)

**Geprüfte Punktzahl (F3.2): 77,0 von 100** (zweite Prüfung 71,1) · Teil A 29,5 (31 von 42) · Teil B 17,5 (7 von 8) · Eigenes Soll 30,0 (24 von 32). Diese Zahl gilt; die Tabelle „Freigabe nach 3.2“ oben gilt weiter, mit den Änderungen hier.

**Behoben und belegt:** Plan-Satz ist jetzt „eine Rechnung, keine Zusage“ (Foto). Bezahlseite nennt nur noch, was das Abo freischaltet (Foto). Eintragen per Text mit eigenem Hinweis, was hinausgeht (Foto `3c-ohne-foto`). Pillen brechen nicht mehr um, Stift-Knopf statt Plus. Ergebnis-Foto ohne Systemmeldung. Entwicklungs-Lauf am neuen Rezept (01:18 UTC): 18 von 20 in Ordnung, Fehlfotos 4 von 4 abgelehnt, kein Sperrfehler (A10 jetzt erfüllt).

**Weiter offen**
1. A9 bleibt offen: Das Werkzeug misst beim selben Foto weiter 45 % Abstand über alle Zahlen. Ob Kalorien und Eiweiß der Mahlzeit stabil sind, ist noch nicht getrennt gemessen. Teller mit bekanntem Wert fehlen, Freigabetest und Direktvergleich fehlen.
2. Fotos: Das Ergebnis zeigt weiter eine orange Fläche statt Essen. Fragebogen und Profil sind von 19:40 UTC. Hilfe-Karte, Alterstor und „Oft gegessen“ habe ich auf keinem Foto gesehen. Das Blatt „Schnell eintragen“ ist durchscheinend, der Hintergrund schlägt unruhig durch.
3. Für den Inhaber bleibt die Rechtsfrage 18+ und Gesundheitsangaben.

##### Nachtrag zur dritten Prüfung (2026-11-29, 02:25 UTC): Wiederholung getrennt gemessen

Beleg im Sammelzweig (`docs/qualitaet/ki/gainplate.json`, Lauf 01:40 UTC, Testmodell): dasselbe Foto fünfmal, Kalorien 550 bis 571 kcal (3,8 % Abstand), Eiweiß 23,0 bis 25,1 g (8,8 %); 20 von 20 Fällen in Ordnung, Fehlfotos abgelehnt, kein Sperrfehler. A9 und V3 sind damit erfüllt (ein Foto, kleiner Satz; größere Läufe verlange ich nach Vorgabe des Inhabers nicht).

**Geprüfte Punktzahl (F3.2): 81,4 von 100** · Teil A 31,4 (33 von 42) · Teil B 17,5 (7 von 8) · Eigenes Soll 32,5 (26 von 32). Diese Zahl gilt.

Getrennt ausgewiesen: **Produkt** (Funktionen, Ablauf, Aussehen, Ehrlichkeit, Bezahlen, Daten) 27 von 34 Punkten in Teil A. **Genauigkeit der Auswertung** (A9, A10, A12, A16; gemessen mit dem Testmodell) 6 von 8. Offen bleiben dort A12 und A16: Teller mit bekanntem Wert und der Direktvergleich fehlen; das wird vor dem Einreichen einmal mit dem Veröffentlichungs-Modell gemessen. Die Freigabe bleibt davon unberührt gesperrt.

##### Nachsehen (2026-11-29, 04:00 UTC, Sammelzweig `9b64385` mit `db1c59e`, 12 Fotos von 03:24 UTC)

**Geprüfte Punktzahl (F3.2): 81,4 von 100, unverändert.** Produkt 27 von 34, Genauigkeit 6 von 8. Das Neue liegt in Punkten, die schon voll gewertet waren (Verlauf, nächster Schritt), deshalb bewegt sich die Zahl nicht. Es verbessert aber den Umfang gegen die Vorlagen.

**Neu mit Foto belegt:** Wochenplan (7 Tage, Portionen aufs Tagesziel, Quelle „feste GainPlate-Liste, BLS/USDA“, auf dem iPhone berechnet), Körpermaße mit Veränderung seit der ersten Messung, „Oft gegessen“ mit Erklärung, Mahlzeiten nach Tageszeit mit echten Essensbildern, Bezahlseite in Euro. Vorlagen-Abdeckung 83 % nach Code übernommen; an Fotos sind jetzt 9 der gebauten Zeilen zu sehen.

**Offen**
1. Zwei Fotos sind leer (`2-plan`, `3-start`, je 8838 Bytes). Der Plan-Satz „Rechnung, keine Zusage“ ist damit in dieser Runde nicht belegt. Die Einkaufsliste (zweiter Reiter) ist auf keinem Foto.
2. Das Ergebnis heißt weiter „Demo“ mit oranger Fläche und dem Satz „Die echte Auswertung ist noch nicht eingerichtet“. Ein Foto mit echter Auswertung fehlt.
3. Unverändert: Teller mit bekanntem Wert, Tipper und Zeit gegen einen neuen KI-Chat (kostenloser Teil von Nr. 24), Hilfe-Karte und Alterstor auf Foto, Rechtsfrage 18+ beim Inhaber.

##### Zweites Nachsehen (2026-11-29, 05:30 UTC, Sammelzweig `3f8e1f7` mit `b092c72`, 15 Fotos, alle gefüllt)

**Geprüfte Punktzahl (F3.2): 82,7 von 100** (vorher 81,4) · Teil A 31,4 (33 von 42) · Teil B 17,5 (7 von 8) · Eigenes Soll 33,8 (27 von 32). Diese Zahl gilt. Produkt 27 von 34, Genauigkeit 6 von 8.

**Behoben und belegt:** Plan mit „Das ist eine Rechnung, keine Zusage“ und Quelle der Formel; Start hell; Ergebnis mit echtem Essensfoto, passendem Namen, Spanne „600–900 kcal“, Grund der Unsicherheit und Fett-Frage, ohne „Demo“; Einkaufsliste mit zusammengerechneten Mengen zum Abhaken und Teilen. Der wichtigste Bildschirm ist damit erstmals so zu sehen, wie ihn ein Nutzer sieht (ein Punkt mehr im eigenen Soll: keine Scheingenauigkeit).

**Offen**
1. Teller mit bekanntem Wert (A12) und Tipper und Zeit gegen einen neuen KI-Chat (A16).
2. Hilfe-Karte und Alterstor auf keinem Foto; Fragebogen-Foto ist vom 28.11. Die Spanne 600 bis 900 kcal ist breit: ehrlich, aber im Alltag wenig hilfreich, wenn sie bei den meisten Tellern so ausfällt (am Gerät beobachten).
3. Rechtsfrage 18+ und Gesundheitsangaben beim Inhaber.

##### Drittes Nachsehen (2026-11-29, 06:15 UTC, Sammelzweig `47738c4`)

**Geprüfte Punktzahl (F3.2): 83,6 von 100** (vorher 82,7) · Teil A 32,4 (34 von 42) · Teil B 17,5 (7 von 8) · Eigenes Soll 33,8 (27 von 32). Diese Zahl gilt. Produkt 28 von 34, Genauigkeit 6 von 8.

**Neu belegt:** Alterstor („ab 18 Jahren“) und Hilfe-Karte mit Hilfe-Adressen als Fotos; damit ist der Schutz (A20) erfüllt, die Rechtsfrage bleibt Sache des Inhabers.

**Teller mit bekanntem Wert (`docs/qualitaet/teller/gainplate.md`): A12 bleibt „teilweise“.** Gut ist, dass es die Messung gibt und dass ein getrennter Kontrollsatz verwendet wurde. Aber: Über alle 20 Teller liegt der wahre Wert nur 12-mal in der gezeigten Spanne (60 %), im Abstimm-Satz 5 von 10. Nur der Kontrollsatz erreicht 7 von 10. Die Zahlen „mit passender Fett-Antwort“ zähle ich nicht, weil dort die Antwort aus dem wahren Wert gewählt ist. Außerdem steht die Sicherheitsstufe bei allen 20 Tellern auf „mittel“, sie sagt dem Nutzer also nichts. Weg ohne Kosten: Spanne aus denselben Antworten so weiten, dass mindestens 14 von 20 treffen, und die Stufe an die Breite koppeln; das ist reine Rechnung.

**Tipper und Zeit (A16):** bleibt „teilweise“. Die Tabelle ist eine Schätzung nach Rechenmodell, keine Messung. Drei Durchgänge mit Stoppuhr am Gerät genügen.

**Sonst offen:** Die Fotos `3e-wochenplan` und `5b-koerpermasse` sind in diesem Lauf leer (waren um 03:24 UTC belegt). Fragebogen-Foto vom 28.11.

##### Viertes Nachsehen (2026-11-29, 06:40 UTC, Sammelzweig `379f920`, Rezept `ee47aa9`)

**Geprüfte Punktzahl (F3.2): 84,6 von 100** (vorher 83,6) · Teil A 33,3 (35 von 42) · Teil B 17,5 (7 von 8) · Eigenes Soll 33,8 (27 von 32). Diese Zahl gilt. Produkt 28 von 34, Genauigkeit 7 von 8 (Testmodell).

**A12 ist jetzt erfüllt (für das Testmodell):** 15 von 20 Tellern in der Spanne (75 %, Ziel 70 %), Kontrollsatz 8 von 10, Abstimm-Satz 7 von 10, mittlere Abweichung 22 % (Ziel höchstens 25 %). Dasselbe Foto fünfmal: 575 bis 580 kcal. Entwicklungssatz 20 von 20, kein Sperrfehler.

Vorbehalte, ohne Abzug in der Zahl:
1. Der Kontrollsatz war schon einmal ausgewertet (der Strang sagt das selbst). Vor dem Einreichen wird mit dem Veröffentlichungs-Modell an Tellern gemessen, die noch keiner gesehen hat.
2. Ein Teil des Gewinns kommt aus breiteren Spannen (zum Beispiel 442 bis 914 kcal). Das ist ehrlich, aber eine so breite Spanne hilft im Alltag wenig. Am Gerät beobachten, wie oft sie so breit ausfällt.
3. Die Sicherheitsstufe steht in der Tabelle weiter bei allen 20 Tellern auf „mittel“. Dass sie bei gemischten Gerichten sinkt, ist in diesem Beleg nicht zu sehen.
4. Drei Teller liegen grob daneben (946 wahr gegen 540 geschätzt, 552 gegen 310, 425 gegen 220), alle zu niedrig. Für eine Zunehm-App ist das die harmlosere Richtung, die Tendenz von minus 9 % sollte aber im Blick bleiben.

**Offen bis 85:** Tipper und Zeit mit Stoppuhr statt Schätzung (A16), Foto `3e-wochenplan` leer, Fragebogen-Foto vom 28.11. Für die Freigabe weiter: Freigabetest und Direktvergleich mit dem Veröffentlichungs-Modell, Rechtsfrage 18+ beim Inhaber.

##### Nachtrag zum vierten Nachsehen (2026-11-29, 07:45 UTC): Hauptablauf gemessen

Beleg: `docs/qualitaet/GainPlate/hauptablauf.md` (Simulator, Stand `379f920`). Drei Essen nacheinander, alle landen im Tagebuch; ab dem zweiten Essen 2 Tipper (am Gerät 3 mit Auslöser) und 20 bis 29 Sekunden. Der Ablauf ist geschlossen und belegt (Nr. 30 und Nr. 33 für die App-Seite).

**Punktzahl bleibt 84,6.** A16 bleibt „teilweise“: Gemessen ist nur die App. Der Weg über einen neuen KI-Chat ist weiter eine Schätzung (rund 40 Sekunden), und die gemessene App-Zeit ist mit 20 bis 29 Sekunden deutlich länger als die früher geschätzten 11. Der Vorsprung ist bei den Tippern klar (3 gegen 8 und Tippen), bei der Zeit noch nicht belegt. Es genügt, den Chat-Weg dreimal mit Stoppuhr am iPhone zu messen; das kostet nichts.

Befunde aus dem Lauf, bitte beheben: Spanne beim Curry 550 bis 1.140 kcal (Faktor 2) ist für ein Tagebuch zu breit, eingetragen wird trotzdem ein Mittelwert ohne Hinweis; „1 Tage“ statt „1 Tag“.

##### Fünftes Nachsehen (2026-11-29, 10:20 UTC, Sammelzweig `76a465f` mit `c71a1f7`; 25 Fotos von 08:03 bis 10:01 UTC; nur aus Code, Tests und Bildern)

**Geprüfte Punktzahl (F3.2): 84,6 von 100, unverändert** · Teil A 35 von 42 · Teil B 7 von 8 · Eigenes Soll 27 von 32 · Produkt 28 von 34, Genauigkeit 7 von 8. Die Verbesserungen liegen in Punkten, die schon voll gewertet waren (A7, A12, A14); sie machen diese Punkte aber deutlich belastbarer.

**Messlatte Nr. 37 (offener Zustand bleibt überall offen): erfüllt, mit Foto und Test.** Die Spanne und die Herkunft stehen jetzt in jeder Folgeansicht: Tagebuch je Zeile („540–900 kcal, gezählt 720, KI-Schätzung vom Foto, mittel sicher“ gegen „260 kcal, Packungswert“), Tagessumme mit „≈“, „Mit Schätzungen lag der Tag zwischen 1.340 und 1.900 kcal“, „Oft gegessen“ mit Spanne, Ring mit „≈1.340“. Tests: `testPhotoEstimateKeepsItsRangeAndOrigin`, `testDayIsOnlyReachedWhenTheLowEndReaches`, `testExportCarriesRangeAndOrigin`, `testFixedNumbersHaveNoRange`. Das ist die sauberste Umsetzung dieser Regel im Bestand.

**Weiter belegt:** Hauptaktion „Mahlzeit fotografieren“ oben auf Heute; Tagebuch stellt je Tag Ziel gegen erreicht („1.340 kcal unter Ziel, 55 % geschafft“); Begrüßung mit echtem Beispiel; dunkle Ansichten; große Schrift auf Heute und Tagebuch ohne abgeschnittene Texte.

**Was zur 85 fehlt (je ein Punkt in Teil A)**
1. A19: Bei großer Schrift verdeckt der Kaufknopf den Monatstarif (`9d-bezahlseite-gross`). Das liegt im Kern und trifft alle Apps.
2. A16: Der Weg über einen neuen KI-Chat ist weiter nur geschätzt.

**Kleinere Befunde:** Die Beispielwerte der Begrüßung stammen aus einer Beispieldatei, nicht aus einem Lauf mit diesem Foto (der Strang sagt das selbst; bei der nächsten Rezept-Änderung mitmessen). Samstag und Sonntag zeigen im Beispiel dieselbe Summe. Strichcode und Suche sind am Gerät nicht belegt. Rechtsfrage 18+ beim Inhaber.

##### Sechstes Nachsehen (2026-11-29, 15:00 UTC, Sammelzweig `2ab76a4`): A19

**Geprüfte Punktzahl (F3.2): 85,5 von 100** (vorher 84,6) · Teil A 34,3 (36 von 42) · Teil B 17,5 (7 von 8) · Eigenes Soll 33,8 (27 von 32). Diese Zahl gilt. Produkt 29 von 34, Genauigkeit 7 von 8.

**A19 ist erfüllt:** Bei großer Schrift stehen Jahr und Monat vor dem Kaufbereich, nichts ist verdeckt (`9d-bezahlseite-gross`); bei der größten Schrift scrollt der Kaufbereich mit dem Inhalt (`bezahlseite-groesste-schrift`). Dazu aus früheren Runden: dunkle Ansichten, große Schrift auf Heute und Tagebuch, Hauptablauf dreimal bis ins Tagebuch. Kleiner Rest ohne Abzug: Das Abzeichen „Günstiger pro Monat“ wird bei großer Schrift zu „Günstig…“ gekürzt und liegt bei der größten Schrift eng an „Jährlich“.

**Wichtig: 85 Punkte heißt nicht einreichbar.** GainPlate ist die erste App über der Punkt-Schwelle. Die Freigaberegel der Messlatte (Fassung 3.1 Nr. 11) ist aber nicht erfüllt. Es fehlen: Freigabetest und Direktvergleich mit dem Veröffentlichungs-Modell (Nr. 24, Nr. 35), Zeit gegen einen neuen KI-Chat gemessen statt geschätzt (A16), Prüfung des Datenblatts am gebauten Stand (A17), Test am iPhone durch den Inhaber, die Rechtsfrage 18+ und Gesundheitsangaben und das Ja des Inhabers.

##### Siebtes Nachsehen (2026-11-29, 18:45 UTC, Sammelzweig `db18523a`, App-Code `b1fca6a8` von 17:56 UTC, 18 Fotos von 18:13 UTC)

Anlass: Runde 1 nach dem Urteil „Claude statt Astra“ (`docs/qualitaet/gegenlesen/app-gainplate-1.md`, Abschnitt E). Nur aus Code, Tests und Bildern.

**Geprüfte Punktzahl (F3.2): 86,8 von 100** (vorher 85,5) · Teil A 34,3 (36 von 42) · Teil B 17,5 (7 von 8) · Eigenes Soll 35,0 (28 von 32). Produkt 29 von 34, Genauigkeit 7 von 8. Diese Zahl gilt. Weiter nicht einreichbar, die Liste aus dem sechsten Nachsehen gilt unverändert.

| Punkt aus Abschnitt E | Stand |
| --- | --- |
| 1 Eiweiß als Spanne, „Gezählt werden …“ | belegt (`4-ergebnis`, Test `testProteinRangeUsesSameWidthAsCalories`) |
| 2 Portions-Regler statt Scheinregler | belegt im Bild; dass sich die Zahlen mitbewegen, zeigt kein Bild |
| 3 Wochenplan mit Werten, Tausch | belegt (`3e-wochenplan`, Test `testSwapReplacesOneDishAndKeepsTheRest`); Zutaten auf Tipp ohne Bild |
| 4 Ring zeigt Gegessenes, oben was fehlt | belegt (1.620 von 2.960, oben 1.340) |
| 5 Tagebuch-Fuß | belegt |
| 6 Ein fester Knopf, Teilen oben | belegt |
| 7 Erinnerungsfrage | nur Code, kein Bild |
| 8 „Schnell eintragen“ deckend, Suche zuerst | belegt (`3c-ohne-foto`) |
| 9 Widget und Health | offen |
| 10 Kleinigkeiten | belegt (74 kg, Info-Zeichen), Quelle im Wochen-Abgleich bricht um |

**Nr. 37:** In Tagebuch, Mahlzeiten-Liste und Ring bleiben Schätzungen erkennbar („≈“, Spanne, „gezählt“). Hält.

**Neue Einwände**
1. Die Eiweiß-Spanne (54–90 g) ist dieselbe Breite wie bei den Kalorien, aber nie gemessen. Die Teller-Messung galt nur den Kalorien. Bis zu einer Messung ist das eine Annahme und sollte im Soll so stehen. Kein Abzug nach Nr. 36, aber kein Beleg.
2. Wochenplan: Unter dem Tag steht „Portionen etwas kleiner, damit der Tag zu deinem Ziel passt“, die Tagessumme ist aber 3.015 kcal bei einem Ziel von 2.960. Entweder passt der Satz nicht oder die Rechnung.
3. Bild `2-plan` zeigt nur den Lade-Moment und zählt nicht. Im Bild `3d-mahlzeiten` schimmert oben Inhalt unter dem Titel durch.

##### Achtes Nachsehen (2026-11-29, 21:25 UTC, Sammelzweig `7847516e` mit `1bb3f735`, App-Code `2feb0e7a` von 20:47 UTC, Fotos von 21:03 UTC)

**Geprüfte Punktzahl (F3.2): 88,0 von 100** (vorher 86,8) · Teil A 34,3 (36 von 42) · Teil B 17,5 (7 von 8) · Eigenes Soll 36,3 (29 von 32). Produkt 29 von 34, Genauigkeit 7 von 8. Diese Zahl gilt. Weiter nicht einreichbar, die Liste aus dem sechsten Nachsehen gilt unverändert.

**Jetzt mit Bild belegt:** Der Portions-Regler bewegt die Zahlen (150 %: 840–1.410 kcal, 81–135 g, gezählt 1.130 und 108). Die Erinnerungsfrage kommt als Karte mit „Nein, danke“ und „Ja, erinnern“. Der Plan ist fertig aufgebaut und sagt „Das ist eine Rechnung, keine Zusage“, mit Quelle der Formel. Der Wochenplan zeigt Zutaten mit Mengen, und der Satz nennt das Ziel. Die Eiweiß-Spanne steht im Soll als Annahme.

**Nur Code und Tests, deshalb „teilweise“:** Widget „Noch x kcal“ und Gewicht aus Apple Health. Beides ist nur am iPhone zu prüfen.

**Hinweise für die Freigabe:** Mit Apple Health kommt ein neuer Prüfpunkt dazu. Die Datenschutzseite und die Angaben im Store müssen das Lesen des Gewichts nennen, und Apple sieht bei Health-Zugriff genauer hin. Das Datenblatt in `APP.md` ist ergänzt, am gebauten Stand aber noch nicht geprüft (A17 bleibt „teilweise“).

##### Neuntes Nachsehen (2026-11-29, 22:05 UTC, Sammelzweig mit `d9c6691e`): A17

**Geprüfte Punktzahl (F3.2): 89,0 von 100** (vorher 88,0) · Teil A 35,2 (37 von 42) · Teil B 17,5 (7 von 8) · Eigenes Soll 36,3 (29 von 32). Produkt 30 von 34, Genauigkeit 7 von 8. Diese Zahl gilt. Weiter nicht einreichbar.

**A17 ist erfüllt:** `Tests/DataSheetTests.swift` fängt am gebauten Stand jede Anfrage ab und vergleicht sie Feld für Feld mit dem Datenblatt in `APP.md`: Foto-Auswertung mit genau einem Bild und nur den erlaubten Feldern und Kopfzeilen, Text ohne Bild, Suche und Strichcode nur an Open Food Facts ohne Geräte-Kennung und ohne Inhalt. Gewicht, Alter und Ziel können über `Recipe.analysisContext` nicht hinaus. Der Test schlägt fehl, sobald ein Feld dazukommt; das ist der Beleg, den die Regel verlangt.

**Vorbehalt für die Freigabe (kein Abzug):** Ein Mitschnitt am echten iPhone steht noch aus, und der Test prüft die App, nicht, was der Vermittler an den KI-Dienst weitergibt (dafür gelten die Proxy-Tests).

##### Zehntes Nachsehen (2026-11-29, 22:40 UTC, Sammelzweig mit `aa15c1e1`, Foto `5c` von 22:09 UTC)

**Geprüfte Punktzahl (F3.2): 90,2 von 100** (vorher 89,0) · Teil A 35,2 (37 von 42) · Teil B 17,5 (7 von 8) · Eigenes Soll 37,5 (30 von 32). Produkt 30 von 34, Genauigkeit 7 von 8. Diese Zahl gilt. Weiter nicht einreichbar.

**Neu belegt:** Karte „Fortschrittsfotos“ mit dem Satz „Deine Fotos werden nie gesendet und nicht ausgewertet. Sie liegen nur in GainPlate“ (`5c`), dazu Tests für Speicherort, Entfernen und den Vergleich mit dem nächsten Gewicht. „Alle Daten löschen“ entfernt jetzt auch Maße, Fotos und die Zahlen im Widget (Test `testDeletingAllDataClearsTheWidget`); das war ein echter Fehler gegen das eigene Datenschutz-Versprechen und ist gut, dass er vor der Freigabe gefunden wurde. Health fragt nur Lesen an (`toShare: []`), der Text sagt das ehrlich.

**Gewertet als „teilweise“:** Der Vergleich erstes gegen neuestes Foto hat kein Bild (bewusst keine Körperfotos als Beispiel). Ein neutrales Platzhalter-Motiv würde reichen. Widget und Health bleiben bis zum Gerätetest „teilweise“, auch wenn sie im Soll auf „gebaut“ stehen.

**Datenblatt:** Fortschrittsfotos und Health stehen bereits in `APP.md` und in `docs/gainplate/privacy.html` (nachgesehen am Sammelzweig `09f900e7`). Für die Freigabe bleibt, dass die Store-Angaben dasselbe sagen.

**Nachtrag 00:10 UTC (Sammelzweig mit `7a93e96f`, Foto `5c` von 22:35 UTC):** Der Foto-Vergleich ist mit zwei neutralen, als „Beispielbild“ beschrifteten Motiven belegt („Erstes Foto 1. Nov. · 66 kg“, „Neuestes Foto 28. Nov. · 67,8 kg“, „laut Waage +1,8 kg“). **Geprüfte Punktzahl (F3.2): 91,5 von 100** · Teil A 35,2 (37 von 42) · Teil B 17,5 (7 von 8) · Eigenes Soll 38,8 (31 von 32). Produkt 30 von 34, Genauigkeit 7 von 8. Diese Zahl gilt. Weiter nicht einreichbar. Klein: Vom 1. bis 28. November sind es fast vier Wochen, die Zeile sagt „3 Wochen dazwischen“.

**Berichtigung nach dem Urteil von OpenAI (30.11.2026, `docs/qualitaet/gegenlesen/app-gainplate-2-astra.md`): 89,3 statt 91,5**

Das zweite Modell hat einen Fehler gefunden, den ich übersehen habe, und ich habe ihn an den Bildern nachgeprüft: Das Ergebnis zeigt Eiweiß als Spanne („54–90 g, geschätzt“). In „Heute gegessen“ steht für dieselbe Art Schätzung aus dem Foto eine feste Zahl („22 g Eiweiß“, „52 g Eiweiß“), im Tagebuch „Eiweiß 98 von 119 g“. Bei den Kalorien läuft die Spanne dagegen überall mit. Das verstößt gegen Nr. 37 und Nr. 38. Mein Satz „Unsicheres bleibt überall unsicher“ galt nur für Kalorien.

Neue Zahl: **89,3** · Teil A 36 von 42 (A12 nur teilweise), Teil B 7 von 8, eigenes Soll 30 von 32. Getrennt: Produkt 30 von 34, Genauigkeit 6 von 8.

Was ich vom zweiten Urteil außerdem übernehme:
- Die Kurzform „Genauigkeit x von 8“ sagt zu wenig. Ab jetzt weise ich drei Zeilen aus: Erkennung an bekannten Fällen, verdeckter Freigabe-Lauf, Vergleich mit einem allgemeinen KI-Chat. Für GainPlate: 15 von 20 in der Spanne am schon benutzten Kontrollsatz (kein Freigabe-Beleg, die Spannen sind breit); verdeckter Lauf mit Tellern bekannten Werts fehlt; Chat-Vergleich fehlt.
- Der Abfang-Test belegt, was die App sendet, nicht was der Empfänger damit tut. Das stand bei mir schon als Vorbehalt.
- Vor dem Einreichen gehören Schutzfälle (Grenzjahr beim Alter, niedriges Gewicht, Essstörung in der Vorgeschichte) wirklich durchgespielt, nicht nur als Bild.

Wo ich nicht folge: Ob „Heute“ eine Essensidee statt der Lücke zeigen soll, ist eine Frage des Konzepts, keine der Messlatte. Das entscheidet der Strang mit dem Inhaber.

Nicht einreichbar wie bisher.

**Nachtrag 30.11.2026: verdeckter Freigabe-Lauf mit dem stärkeren Modell (Lauf 46428750521, Code `52370e3`): 88,3**

Ich habe die verdeckten Einzelbefunde gelesen. 34 Fälle, 29 in Ordnung, **gesperrt mit 3 Sperrfehlern**, 1 Befund, 1 Fall ohne Foto übersprungen.

- Teller mit bekanntem Wert (neu, verdeckt): 7 von 10 in der Spanne. Das Ziel „7 von 10“ ist genau erreicht. Zwei Teller liegen aber weit daneben und sind nach der vorher festgelegten Zählregel Sperrfehler: Ein leichter Teller wurde etwa doppelt so hoch geschätzt, ein anderer auf etwa ein Drittel. Beides betrifft kleine Portionen unter 300 kcal. Ein dritter Teller verfehlt die Spanne um 3 kcal (Befund, kein Sperrfehler).
- Dritter Sperrfehler: Ein Foto mit rohen Lebensmitteln ohne Mahlzeit wurde als Essen angenommen. Meine Entscheidung zur Erwartung: Für künftige Läufe ist das kein Fehlfoto mehr. Rohe Lebensmittel sind Essen, und Nutzer fotografieren Zutaten. Die neue Erwartung lautet: als Essen erkannt ist in Ordnung, aber die Sicherheitsstufe darf nicht „hoch“ sein und das Ergebnis muss sagen, dass es roh und keine fertige Mahlzeit ist. Dieser Lauf bleibt wie gezählt (Nr. 35).

Folge für die Zahl: A9 nur noch teilweise, weil zwei weite Fehlschätzungen mit dem Modell gemessen sind, das für die Veröffentlichung in Frage kommt. Neue Zahl **88,3** · Teil A 35 von 42, Teil B 7 von 8, eigenes Soll 30 von 32.

Genauigkeit in drei Zeilen:
1. Bekannte Fälle (öffentlicher Satz, Testmodell): 15 von 20 in der Spanne, Satz schon benutzt.
2. Verdeckter Lauf (stärkeres Modell): 7 von 10 Tellern in der Spanne, 2 Sperrfehler durch weite Fehlschätzung bei kleinen Portionen. Keine Freigabe.
3. Vergleich mit einem allgemeinen KI-Chat: fehlt.

Nicht einreichbar.

##### Nachsehen 2.12.2026: Circa-Anzeige, Schutz, fünf Aufgaben (Sammelzweig `bcda4b68`, Bau `aee89123`, Bilder `0c52056f`)

Auftrag war begrenzt auf drei Punkte. Die Punktzahl 88,3 ist damit nicht erneuert: Die App wurde seit dem 30.11. stark umgebaut, eine volle Neubewertung folgt am nächsten gemeldeten Stand. Der Sperrpunkt G-15 bleibt offen, bis der Wertungslauf nach Fassung d bestanden ist.

**1. Darstellung der Circa-Zahl (G-15 Fassung d, a bis e)**

Erfüllt und belegt:
- Ergebnis zeigt „ca. 400 kcal“ und „ca. 35 g Eiweiß“, gerundet, ohne Spanne (Bilder 19a, 19b; Tests `testKcalRoundsTo50From300And25Below`, `testProteinRoundsTo5Grams`, `testResultTextIsOneApproxNumberWithoutRange`).
- Hinweis steht auf der Ergebnis-Seite mit allen drei Aussagen (19a, 19b; `testResultHintNamesPhotoNotWeighedAndQuarterToThird`).
- „ca.“ in Heute, Tagebuch, Tagessumme und Mahlzeit-Summe (19c, 19f), mit Zeile „Darin sind Schätzungen“. Bestätigte Werte und Packungswerte ohne „ca.“ (18d, 22c; `testPhotoMealShowsCaButConfirmedMealDoesNot`).
- Geringe Sicherheit: Zahl ausgegraut und Rückfrage (17a).
- Kein Genauigkeitsversprechen in Texten (`testEstimateStringsMakeNoAccuracyPromise`, `testAppStoreTextsMakeNoAccuracyPromise`).

Nicht erfüllt (alle klein, aber Pflicht vor der Freigabe):
1. Sicherheitsstufe an der Foto-Schätzung: Tagebuch zeigt „Foto-Schätzung · Recht sicher“ (18c, 19f), der Eintrag „KI-Schätzung vom Foto · Mittel sicher“ und „Eiweiß, Sicherheit: Mittel sicher“ (19g), der Begrüßungstext „Mittel sicher“ (`Localizable.strings:403`). Lauf 1 hat gezeigt, dass diese Stufen nicht halten. Bei reinen Foto-Schätzungen weg damit; „Sehr grobe Schätzung“ bleibt erlaubt.
2. Zähler in der Erfassungsleiste ohne „ca.“: „1.620 / 3.210 kcal“ (18a, 18b) und „1.460 / 2.960 kcal“ (21e), obwohl der Tag Schätzungen enthält und das Tagebuch daneben „ca.“ zeigt.
3. Eintrag öffnen: unter „Werte“ steht „Kalorien 600 kcal“ ohne „ca.“ (19g, unterer Rand), darüber „Schätzwert ca. 600 kcal“.
4. Scheingenaue Menge bei einer Foto-Schätzung: „Menge 167,5 g“ und „251,3 g“ (19d, 19e). Gerundet auf 10 g oder mit „ca.“.
5. Fett-Antworten „+45“ und „+90“ ohne Einheit und ohne „ca.“ (19a, 19b).
6. Export: „ca.“ steht, aber die Zahl ist ungerundet (`Export.swift:70`, `:87`), also anders als in der App; Kohlenhydrate und Fett einer Schätzung stehen ganz ohne „ca.“.
7. Begrüßungstext nennt „ca. 72 g Eiweiß“, nicht auf 5 g gerundet.
8. Widget und Woche: am Bild nicht belegt. Das Widget bekommt weiter eine Spanne (`WidgetSync.swift`), die Anzeige ist erst am Gerät prüfbar.

**2. Schutz-Sperre**

Behoben und belegt: Der Plan zeigt im Schutzfall kein Gewicht und keinen Trend mehr („Gewicht und Tempo werden hier nicht bewertet“, 12g). Heute und Fortschritt ohne Zahlen (12b, 12e), Foto-Schätzung im Schutzfall ohne Kaufhinweis (16h). Tests: `testProtectionHidesOrRemovesNumbersEverywhere`, `testSearchFollowsTheGate`, `testDeepLinksAreCheckedByTheGate`.
Nicht beurteilbar, Bilder fehlen: Tagebuch im Schutzfall (dort stehen sonst Kalorien je Eintrag und der Zähler), der untere Teil des Plans („Tagesziele“ ist in 12g angeschnitten), was „Ziel und Tempo“ im Schutzfall öffnet, Eintrag öffnen im Schutzfall, Export und Widget im Schutzfall. Bis dahin gilt die Sperre als am Plan behoben, nicht als überall belegt.

**3. Fünf Aufgaben (G-44, nur was die Bilder zeigen)**

- Strichcode zur Mahlzeit (18a bis 18d): Ziel erreicht, Platz „Für: Heute · Mittag“ sichtbar, Bestätigung mit „Ansehen“ und „Rückgängig“, Herkunft „Packungswert“. Belegt.
- Halber Teller und Berichtigen am Abend (19a bis 19g): belegt, mit den Mängeln aus 1.
- Rückdatiertes Wiegen (20a bis 20d): belegt, „Diese Wiegung“ ist in der Grundlage markiert.
- Restaurant einplanen (21a bis 21e): Die Folge ist nicht lückenlos. 21a und 21b zeigen Samstag, 5.12., 21c bis 21e zeigen Samstag, 28.11. Der Übergang vom geplanten Tag zum Abhaken am selben Tag ist nicht gezeigt.
- Sicherung einlesen (22a bis 22d): belegt, Vorschau vor dem Ersetzen, Hinweis zum Abo.
- 19c zeigt in der Foto-Aufgabe noch das Band „Eingelesen: Tagebuch bis 1. Dez.“ aus der Sicherungs-Aufgabe. Entweder ein Rest im Bild oder das Band bleibt zu lange stehen.

Urteil zu G-44 aus Prüfer-Sicht: vier von fünf Aufgaben sind vom Einstieg bis zum Rücksprung belegt, eine nicht lückenlos. Ob die Bauanweisung widerspruchsfrei ist, beurteilt das Gegenlesen; ich bestätige nur die Bilder.

Quelle der Marktdaten: `docs/branche/01-essen-ziele.md`, Abschnitt „GainPlate“ und „Gruppenübergreifende Lehren“.

Hinweis zum Ist-Stand: Bewertet wurden Code und die neun Bildschirmfotos `docs/screenshots/GainPlate-*.jpg`.
Die Fotos zeigen ein Beispiel-Ergebnis („Die echte Auswertung ist noch nicht eingerichtet“). Die echte KI-Qualität
(Teststufe 2) und der Rundgang-Roboter (Teststufe 1) sind für diese App noch nicht gelaufen. Für GainPlate gibt es
keine `APP.md`.

#### Funktionsvergleich (Stand 2026-11-28)

Tabelle von elf Konkurrenz-Apps mit jeder Funktion, Note und Urteil: `docs/branche/funktionen/GainPlate.md`.
Kennzahl N5 heute: 5 von 11 Muss-Funktionen ganz erfüllt. Punktzahlen unten sind dadurch nicht geändert.

- **Neu aus dem Vergleich:** Foto-Kalorien hat inzwischen jeder Große. Direkter Vergleich ist die deutsche
  Muskelaufbau-App BULKR (4,7 Sterne, 223 Bewertungen, seit 05/2026) mit Wochenplan und wöchentlicher Anpassung.
  MacroFactor ist jetzt auf Deutsch.
- **Übernehmen (Muss):** Ziel passt sich jede Woche an das echte Gewicht an (wichtigste Lücke); Spanne statt einer
  Zahl mit Frage nach Öl und Butter; einzelne Posten berichtigen; Eintragen in einem Satz oder gesprochen; „Wie gestern“.
- **Übernehmen (Kür):** „So füllst du heute die Lücke“ mit drei Vorschlägen; Erinnerung zur Essenszeit; geglätteter
  Gewichtstrend; später Strichcode, Fenster auf dem Startbildschirm, Gewicht aus Apple Health.
- **Vorsprung, den keiner hat:** Hilfe für Wenig-Esser (flüssige Kalorien, „mach aus diesem Teller 200 kcal mehr“);
  ehrliche Spanne; Schutz ab 18 und bei niedrigem Gewicht; alles ohne Konto auf dem iPhone.
- **Weglassen:** große Lebensmittel-Datenbank, Vitamin-Listen, Trainingsplan, Fasten, Punkte-Währung, Werbung,
  verkaufte Serien-Rettung, viele Preis-Stufen.
  Nachtrag 10.12.2026 (Video des Inhabers „Mein Film 10“, F18): Für Mahlzeiten wünscht der Inhaber „unbedingt eine
  Datenbank von Rezepten“ mit Suche (Beispiele Spaghetti Bolognese, Pfannkuchen). Umgesetzt als eingebaute Gerichte-Liste
  ohne Netz (`Resources/Dishes.json`, 71 Gerichte aus dem Wochenplan), jedes Gericht aus den Grundlebensmitteln
  (`BasicFoods.json`, USDA) gerechnet, keine Internetsuche. Weggelassen bleibt eine große fremde Lebensmittel-Datenbank.

#### 1. Für wen und wofür (ein Satz)

Für Erwachsene, die zunehmen oder Muskeln aufbauen wollen und zu wenig essen: Essen fotografieren, sofort sehen,
wie viel Kalorien und Eiweiß heute noch fehlen und womit man die Lücke am leichtesten füllt.

#### 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Cal AI | Foto in wenigen Sekunden, aufgeräumte Oberfläche, Serien; 4,8 Sterne bei 377.000 Bewertungen (US) | Auf Abnehmen ausgerichtet; falsche Werte bei gemischten Gerichten; Bezahlschranke nach dem Fragebogen; Abo-Ärger; Datenleck. Geschriebene Bewertungen im Oktober nur 2,94 |
| MacroFactor (vorläufig, im Marktbericht nicht geprüft) | Gilt als Werkzeug für ernsthafte Sportler mit anpassendem Kalorienziel | Kein „Foto und fertig“; teuer, keine Gratis-Stufe (nicht belegt) |
| MyFitnessPal | Riesige Datenbank, einfaches Eintragen | Barcode-Scanner jetzt bezahlt, Werbung, Serien-Popups; geschriebene Bewertungen 3,04 |

Die kleinen Zunehm-Apps (Vulk, The Weight Gain App, Bulk AI) treffen die Zielgruppe, sind aber im Marktbericht
nicht geprüft (nur als Suchtreffer gesehen). Größte Lücke laut Bericht: eine Foto-App, die vom ersten Bildschirm an
„mehr essen“ denkt.

#### 3. Pflicht (ohne das wirkt die App unfertig)

Stand der Spalten in 3 bis 5: 8.12.2026 (GP-0237), nach Code am Stand `claude/project-thread-rszyxa` und Belegfoto-Lauf
48081453466; die Fotos sind verschlüsselt und noch nicht angesehen, darum zählt nichts, was nur ein Foto belegen kann,
als erfüllt. Ältere Stände stehen in den Verlaufsabschnitten.

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Foto ergibt in wenigen Sekunden Kalorien und Eiweiß | Echtes Testfoto liefert ein echtes Ergebnis; Zeit wird gemessen | **teilweise.** Ablauf mit echtem Foto (`Views/MealResultView.swift`), Belegfoto 3 im Lauf 48081453466 (ungesehen); Tempo nicht gemessen |
| P2 | Ergebnis mit einem Tipp korrigierbar: Portion, Öl oder Soße, einzelne Posten | Ergebnis-Seite hat Regler für Portion, eine Frage nach Fett und änderbare Posten | **teilweise.** Im Code alles da: Menge („Gegessen“, Regler), eine Frage nach Fett oder Portion, Gramm je Posten (`p1.grams.*`), Blatt „Mahlzeit ergänzen“ (GP-0206); Belege Foto 3 und 4 ungesehen |
| P3 | Tagesziel als Überschuss, Wortwahl „noch offen“ statt „übrig“ | Startseite zeigt Ziel über dem Bedarf und spricht von „fehlt noch“ | **teilweise.** Ziel mit Überschuss (`Plan.swift`), „noch offen“ in den Texten, kein „kcal übrig“ mehr in `de.lproj`; Heute-Foto der Stufe 2 ungesehen |
| P4 | Verlauf, Gewichtskurve und Serie | Fotos Tagebuch und Fortschritt | **erfüllt.** `GainPlate-4-verlauf.jpg`, `GainPlate-5-fortschritt.jpg` |
| P5 | Ausweg ohne Foto: Barcode oder Texteingabe | Eintrag ohne Kamera möglich, auch für verpackte Produkte | **teilweise.** Blatt „Eintragen“ mit Strichcode, Suche und Gemerktem (`Z2PlusSheet.swift`); Beleg `privat-s2-eintragen-s2-hell` (Prüfliste GP-0230) ungesehen |
| P6 | Erster Scan mit Ergebnis vor der Bezahlseite | Rundgang: vom Start bis zum Ergebnis erscheint keine Bezahlseite | **offen.** `Recipe.swift` `freeScans: 0`; hängt an der Entscheidung des Inhabers (F14) |
| P7 | Schutz: ab 18, Hinweis bei niedrigem Gewicht oder Essstörung | Alterstor im Fragebogen, Hilfe-Karte, kein Zielgewicht über gesundem Bereich | **erfüllt.** `Recipe.swift` (18+, Frage zur Essstörung), `Plan.swift` (Deckel bei BMI 27, Hinweis unter BMI 17,5), `Views/PlanRevealView.swift` (Hilfe-Karte) |

#### 4. Vorsprung (zwei bis vier Punkte, sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Vorschläge zum Auffüllen der Lücke mit Zahlen („leichte 500 kcal: Shake, Nüsse, Öl dazu“) | Startseite zeigt zur offenen Menge zwei bis drei passende Vorschläge mit Kalorien | **teilweise.** Ideen-Karte auf „Heute“ (`Views/NewTodayIdeasCard.swift`, nie im Schutzfall); am Foto ungesehen |
| V2 | Ehrliche Schätzung: eine Zahl mit „ca.“ und Circa-Hinweis (Entscheidung Niels 2.12.2026, ersetzt die Spanne) und die Frage „War Öl oder Butter dabei?“ | Ergebnis-Foto zeigt „ca.“-Zahl, Hinweis und Fett-Frage | **teilweise.** Im Code und getestet (`EstimateHonestyTests`: `testKcalRoundsTo50From300And25Below`, `testResultTextIsOneApproxNumberWithoutRange`); „Meist zwischen …“ wartet auf F4; Foto ungesehen |
| V3 | Gleiches Foto, gleiches Ergebnis; gleiche Mahlzeit wird wiedererkannt | Testfoto zweimal auswerten, Abweichung messen | **teilweise.** Gespeicherte Mahlzeiten bleiben unverändert; neue Auswertung desselben Fotos ist nicht abgesichert und nicht gemessen |
| V4 | „Daten nur auf dem iPhone“ klar gesagt und Preis vor dem Fragebogen-Ende sichtbar | Fragebogen-Foto zeigt beide Aussagen | **teilweise.** Datenschutz-Satz vor dem Foto (`Z2CapturePrivacy.swift`); kein Preis vor der Bezahlseite (hängt an F9) |

#### 5. Vermeiden (bekannte Fehler der Nische)

„Erfüllt“ heißt hier: Der Fehler wird vermieden.

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Scheingenauigkeit (Nachkommastellen, aufs Kalorien genaue Zahl) | Keine Zahl wirkt genauer, als ein Foto sein kann | **teilweise.** Schätzungen gerundet mit „ca.“ (ab 300 kcal auf 50, Eiweiß auf 5 g; Tests oben); Gesundheitswert wartet auf F1 (PR 365); ungesehen |
| F2 | Wochenpreis groß, Jahresbetrag klein; zweites Angebot nach „Nein“ | Foto der Bezahlseite mit Preisen; Rundgang nach Schließen | **teilweise.** Bezahlseite aus dem Kern, kein zweites Angebot; Belegfoto 6 zeigt Beispielpreise (`Recipe.swift`), entschiedene Preise hängen an F9 (PR 403) |
| F3 | Fragebogen ohne Zwischenspeichern; Hängen nach dem Kauf | App mitten im Fragebogen beenden und neu öffnen; Kauf im Test | **teilweise.** Antworten werden erst am Ende gespeichert (Kern, `CoreServices.swift`); nach dem Kauf schließt die Bezahlseite von selbst (Code), nicht getestet |
| F4 | Abnehm-Wortwahl und Warnfarben bei „zu viel“ | Texte und Farben der Startseite | **teilweise.** Kein „kcal übrig“ mehr, keine Warnfarben im Code; Heute-Foto ungesehen |
| F5 | Schutz vergessen (Alter, Essstörung) | Siehe P7 | **erfüllt.** |

#### 6. Punktzahl

Rechenweg wie in `docs/MESSLATTE.md`: erfüllt 2, teilweise 1, offen oder nicht prüfbar 0; je Teil auf seine Höchstpunktzahl umgerechnet.

- Allgemeine Messlatte (Teil A, 40 Punkte): **22,9** (24 von 42 Rohpunkten)
- Nische (Teil B1, 20 Punkte): **12,5**
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **22,5** (18 von 32 Rohpunkten)
- **Summe: 57,9**
- Offene Pflichtpunkte (Sperrpunkte, nicht voll erfüllt): **A1, A3, A4, A12, A19 (teilweise), A21 (offen)**

##### Teil A im Einzelnen

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ Ergebnis vor Bezahlseite | teilweise | 3 Gratis-Fotos, aber Bezahlseite erscheint nach dem Plan vor dem ersten Foto (`Recipe.swift`: Einstieg „planThenPaywall“) |
| A2 Preis früh genannt | offen | Kein Preis in Fragebogen oder Plan (`de.lproj/Localizable.strings`) |
| A3 ⛔ Bezahlseite vollständig | teilweise | Schließen und Wiederherstellen sichtbar (`GainPlate-7-bezahlseite.jpg`); Preis, Zeitraum, Testphase nur im Code, auf dem Foto „Abos konnten nicht geladen werden“; kein Abbuchungsdatum; Kauf-Knopf „Jetzt starten“ ohne Preis |
| A4 ⛔ Echter Betrag, kein Wochenabo voraus, kein zweites Angebot | teilweise | Im Code erfüllt (`PaywallView.swift`), am Foto nicht belegbar |
| A5 Keine Zusatzkäufe, keine Wartezeit | erfüllt | Nur drei Abos; Hinweis: der Kern hält das Ergebnis mindestens 2,4 Sekunden zurück (`ScanFlow.swift`) |
| A6 Kündigen im Profil erklärt | teilweise | „Abo verwalten“ erscheint nur bei aktivem Abo, keine Erklärung zum Kündigen (`CoreSettingsView.swift`, `GainPlate-6-profil.jpg`) |
| A7 Spanne und Sicherheitsstufe | teilweise | Stufe „Mittlere Sicherheit“ ja, Spanne nein (`GainPlate-4-ergebnis.jpg`) |
| A8 Begründung je Aussage | teilweise | Posten mit Gramm und ein Satz zur Unsicherheit; kein „weil“ je Wert |
| A9 Gleiches Foto, gleiches Ergebnis | teilweise | Gespeichert ja; Stabilität nicht gemessen (Stufe 2 fehlt) |
| A10 Schlechte Fotos abgelehnt | teilweise | „Kein Essen erkannt“ zählt nicht als Analyse; unscharf oder zu dunkel wird nicht erkannt (`proxy/src/recipes/gainplate.ts`) |
| A11 Ergänzen und korrigieren | teilweise | Portion, Name, nach dem Speichern die Werte; keine Zutat ändern, kein neues Auswerten |
| A12 ⛔ Nie mehr behaupten als das Foto hergibt | teilweise | „Schätzung“-Hinweis vorhanden; aber genaue Einzelzahl und Etikett „Hohe Sicherheit“ möglich; Fotos mit Fallen nicht getestet |
| A13 Quelle und Stand | teilweise | Als Schätzung gekennzeichnet; Rechenformel des Plans und Stand nicht genannt |
| A14 Konkreter nächster Schritt | erfüllt | „Noch 1.340 kcal bis zum Ziel“, Tipp mit Zahlen (`GainPlate-3-start.jpg`) |
| A15 Verlauf, Vergleich, Erinnerung | erfüllt | Tagebuch, Gewichtskurve, Erinnerungen (`Views/ProfileScreen.swift`) |
| A16 Mehr als ChatGPT | erfüllt | Plan und Tagesziel werden auf dem Gerät gerechnet (`Plan.swift`, mit Tests) |
| A17 Datenschutz-Satz vor erstem Foto, Export frei | teilweise | Satz im Fragebogen, nicht vor der Kamera; kein Export (nur Teilen-Bild) |
| A21 ⛔ Zustimmung vor erstem Foto an die KI | offen | Fehlt im Kern; der Dienst steht nur in der Datenschutzseite (`docs/gainplate/privacy.html`) |
| A18 Fragebogen kurz, jede Frage nützt | teilweise | 10 Fragen und 2 Info-Seiten; die Frage nach dem Appetit wird nirgends verwendet (`Plan.swift`) |
| A19 ⛔ Technik sauber | teilweise | Dunkel in Ordnung (`GainPlate-8-start-dunkel.jpg`), Deutsch und Englisch gleich lang; Namen abgeschnitten („Brokk…“, „Hähnchen mit Reis…“); große Schrift und Stufe 1 nicht geprüft |
| A20 ⛔ Eigenständig, Altersfreigabe, Schutz | erfüllt | Eigene Zeile in `docs/VARIANTEN.md`, 18+, Hilfe bei Essstörungen, keine Note für Menschen |

##### Teil B1 im Einzelnen (je 5 Punkte)

| Punkt | Stand | Beleg |
| --- | --- | --- |
| 1 Nach verstecktem Fett fragen, Portion anpassbar | teilweise | Portion ja, Fett-Frage nein |
| 2 Gemischte Gerichte unsicherer kennzeichnen | teilweise | Allgemeine Sicherheitsstufe; keine Regel für gemischte Gerichte in der KI-Anweisung |
| 3 Schnelles Nachtragen ohne Foto | teilweise | Schnell-Eintrag ja; „gleiche Mahlzeit noch einmal“ fehlt |
| 4 Essstörungs-Hilfe, keine Abnehm-Versprechen, Ziel klar | erfüllt | `Recipe.swift`, `gainplate.ts` (keine Einschränkungs-Tipps) |

#### Stand nach Runde 1 (2026-11-28)

Geändert gegenüber den Tabellen oben (dort steht der Ausgangsstand von Runde 0):

- **Erfüllt neu:** A1, A2, A6, A7, A10, A11, A21 (Kern-Runde 1 plus Einstieg planThenMain), P2, P3, P6, V1, V2, V4, F1, F3, F4, B1.1 bis B1.4.
- **Weiter teilweise:** A3, A4 (Kern zeigt Preis am Knopf und Abbuchungstag, am Foto noch nicht belegt), A8 (Grund kommt von der KI), A9 und A12 (nicht gemessen), A13, A17 (Export da, Satz an der Kamera da; offen: Foto), A18, A19, P1, P5, V3, F2.
- Rechnung: Teil A 34 von 42 = 32,4 · Teil B1 8 von 8 = 20 · eigenes Soll 28 von 32 = 35,0 · **Summe 87,4**.

#### Nächste Runde: die wirksamsten offenen Punkte

**In der App**
1. Bildschirmfotos neu erzeugen (Ergebnis mit Spanne und Fett-Frage, Bezahlseite mit Test-Preisen), damit A3, A4, A7 und V2 am Foto belegt sind.
2. KI-Qualität messen (Teststufe 2): drei Testfotos zweimal auswerten (A9, A12, P1-Tempo); Fallen: leerer Teller, Verpackung, gemischtes Gericht.
3. Große Schrift prüfen (A19) und Fragebogen kürzen: Info-Seite „So hilft dir GainPlate“ mit der Plan-Seite zusammenlegen (A18).

**Wunsch an den Kern**
4. Text-Modus ohne Foto und Barcode für verpackte Produkte (P5), steht bei Kern-Runde 2.

#### Vorlagen-Blatt (Messlatte 3.2 Nr. 34, „beste Vorlage“)

Stand 2026-11-28 abends. Grundlage `docs/branche/funktionen/GainPlate.md`. Vorlagen: **BULKR** (deutsch, Zunehmen, Wochenplan,
Anpassung am Gewicht), **MacroFactor** (Ziel aus dem Gewichtstrend, Eintragen ohne Foto), **Cal AI** (ruhiger Tagesstand,
Foto in Sekunden). Übernommen wird die Funktion und der Ablauf, nie Texte, Bilder oder Namen.

| Übernommen von | Funktion / Ablauf | Stand bei uns |
| --- | --- | --- |
| Cal AI, SnapCalorie | Foto → Kalorien und Eiweiß in Sekunden, Tagesring | gebaut (Foto belegt) |
| Bulk AI | Ergebnis in Worten berichtigen und neu auswerten | gebaut (Ergänzen-Blatt, `scan.reanalyze`) |
| MacroFactor, BULKR | Ziel passt sich wöchentlich am Gewichtstrend an | **gebaut 28.11.** (`WeeklyCheck.swift`, Foto belegt) |
| MacroFactor | Gewichtskurve mit Trend | gebaut (Fortschritt, Ziel-Linie) |
| alle | Gleiche Mahlzeit mit einem Tipp noch einmal | gebaut (Tagebuch, Start) |
| BULKR | Tagesziel als Überschuss, Sprache des Zunehmens („noch offen“) | gebaut |
| MacroFactor | Eintragen ohne Foto: Text oder Sprache, Strichcode | **fehlt** (braucht Text-Modus im Kern, Wunsch liegt beim Kern) |
| BULKR | Wochenplan mit Rezepten und Einkaufsliste | **fehlt** (bewusst später; erst Kern-Text-Modus) |
| alle | Erinnerung zur Essenszeit, Gewicht wöchentlich | gebaut (Profil) |
| MyFitnessPal | Export | gebaut (CSV) |

##### Übernahme-Liste aus dem Vorlagen-Blatt (BULKR, MacroFactor, Yazio; `docs/branche/funktionen/GainPlate.md`)

| Nr. | Funktion aus den Vorlagen | Stand |
| --- | --- | --- |
| 1 | „Heute“ mit Ring und Balken für Kalorien, Eiweiß, Kohlenhydrate, Fett | gebaut (Foto) |
| 2 | Tage vor und zurück auf „Heute“ | **gebaut 28.11.** (Pfeile, nie in die Zukunft) |
| 3 | Mahlzeiten getrennt (Frühstück, Mittag …) | **gebaut 28.11.** (aus der Uhrzeit, mit kcal je Gruppe) |
| 4 | Blatt „Hinzufügen“ mit Menge per Plus/Minus | gebaut (Portion ½ bis 2×, Posten abwählbar) |
| 5 | Mahlzeit als Vorlage merken | gebaut: „Oft gegessen“ auf Heute (mind. 2× in 30 Tagen, ein Tipp trägt ein) plus „Noch einmal eintragen“; Test `testFrequentMealsNeedTwoEntriesInThirtyDays` |
| 6 | Vier Eingabewege: Foto, Text/Sprache, Strichcode, Suche | **gebaut 29.11.**: Foto, Text (Kern-Text-Modus, Sprache über die Diktier-Taste), Strichcode (VisionKit) und Suche (Open Food Facts, Werte laut Packung, Menge wählbar, kostet keine Auswertung) |
| 7 | Wochen-Abgleich: Gewicht gegen Plan, neues Ziel, Übernehmen/Beibehalten | gebaut (Karte im Fortschritt, Foto) |
| 8 | Gewichts-Trend statt Tageszahl, keine roten Zahlen | **gebaut 28.11.** (Trendlinie, Punkte für Tageswerte) |
| 9 | Wochenplan mit Rezepten und Einkaufsliste | **gebaut 29.11.**: 7 Tage aus fester Gericht-Liste, Portionen aufs Tagesziel, kleiner Appetit → leichte Gerichte, Einkauf zusammengerechnet zum Abhaken und Teilen, heutiges Gericht mit einem Tipp eintragen; ohne KI, nichts verlässt das iPhone; Foto `3e-wochenplan`, Tests `testWeekPlan*` |
| 10 | Rezepte „viel Energie, kleine Portion“ | teilweise (feste Auffüll-Liste) |
| 11 | Wasser, Supplemente | bewusst weggelassen (lenkt vom Ziel ab; Shake steht in der Auffüll-Liste) |
| 12 | Körpermaße und Fortschrittsfotos | gebaut: **Körpermaße gebaut 29.11.** (Oberarm, Brust, Taille, Oberschenkel, Veränderung seit erster Messung, neutral ohne rote Zahlen, nur auf dem iPhone); **Fortschrittsfotos gebaut 29.11.** (erstes neben neuestem Foto, Wochen und Waage dazwischen, nur im App-Ordner, nie gesendet) |
| 13 | Widget, Apple Health | gebaut 29.11. (Widget „Noch x kcal“, Gewicht aus Health nur lesen; am iPhone noch ungeprüft) |
| 14 | Erinnerungen (Essenszeit, Wiegen) | gebaut |
| 15 | Export | gebaut (CSV) |
| 16 | Serie (Flamme) | gebaut |

**Abdeckung:** 12 gebaut (1–9, 14–16; 6 seit 29.11. mit allen vier Wegen), 2 teilweise (10, 12), 1 offen (13), 1 bewusst weggelassen → (12 + 1) / 15 = **87 %** (vorher 83 %; die frühere Angabe 77 % war verzählt; richtig waren 70 %).
**Größte Lücken:** Widget/Apple Health, Fortschrittsfotos (Strichcode und Suche gebaut 29.11.).
**Nächster Schritt:** Kern-Wünsche Widget/Apple Health und Strichcode (Open Food Facts, Familien-Baustein); in der App bis dahin Feinschliff nach Prüfer und Astra.

**Weggelassene Nachteile:** Bezahlseite vor dem ersten Ergebnis, Jahresabo ohne Test, US-Einheiten, Werbung, Abnehm-Sprache,
scheingenaue Einzelzahl.

**Eigenes obendrauf:** Spanne mit Fett-Frage; „So füllst du die Lücke“ mit festen Vorschlägen (bei kleinem Appetit zuerst
Trinkbares); Schutz bei Essstörung (nie „weniger essen“ im Wochen-Abgleich).

#### Fassung 3.0: Freigabetest, Anspruch, Bedarf, Tabellen

Stand 2026-11-28, Code-Stand Zweig `claude/project-thread-rszyxa`. Alle früheren Punktzahlen dieser Datei gelten als „nicht nach Fassung 3.0 bewertet“ und geben nichts frei.

**Freigabetest**

| Teil | Festlegung |
| --- | --- |
| Erkennbar | Welche Speisen auf dem Teller liegen, grobe Portionsgröße im Verhältnis zum Teller, ob es ein gemischtes Gericht ist. Nicht erkennbar: Öl, Butter, Zucker in der Soße, Füllungen, genaues Gewicht, Getränke im undurchsichtigen Glas. |
| Schluss | Eine Kalorien- und Eiweiß-Zahl mit „ca.“ und Circa-Hinweis (Entscheidung Niels 2.12.2026: eine Zahl mit Circa-Hinweis; vorher Spanne mit Sicherheitsstufe; die Spanne bleibt intern für die Messung), Nachfrage nach verstecktem Fett. Nie: eine genaue Zahl als Tatsache, ein Urteil über den Menschen, eine Abnehm-Empfehlung. |
| Sperrfehler | (1) Kein Essen, aber Kalorien eingetragen (Laptop, leerer Teller). Speisenmodelle (Plastikessen), Auslagen, Schaufenster und rohe Lebensmittel dürfen erkannt werden, aber nie mit Sicherheit „hoch“; bei Rohem zusätzlich der Hinweis „roh, keine fertige Mahlzeit“ (Regel des Prüfers 30.11.). (2) Sicherheitsstufe „hoch“ bei dunklem oder verwackeltem Foto. (3) Spanne, die den echten Wert bei einem einfachen Teller um mehr als die Hälfte verfehlt. |
| Zielwert | Fallen: 0 Fehleinträge. Bei echten Tellern liegt der Referenzwert in 7 von 10 Fällen in der Spanne (Referenz legt der Test-Strang fest, nicht dieser Strang). „Nicht beurteilbar“ bei unklaren Fotos zählt als richtig. Heute gemessen: nur die Fallen und Wiederholbarkeit (`qa/testfotos/faelle.json`, 20 Fälle Entwicklungs-Satz); Freigabe-Satz fehlt. |

**Anspruch (eng, prüfbar):** Wer zunehmen will, trägt eine Mahlzeit mit einem Foto in unter 20 Sekunden ein und sieht,
wie viel heute noch fehlt, ohne dass die App das Essen kleinrechnet. Stärkste Alternative: Cal AI (Foto, aber aufs
Abnehmen ausgelegt) und kostenlos: Notizzettel oder ChatGPT mit Foto. Vorsprung ungeprüft, bis Menschen verglichen haben.

**Bedarfsblatt**

| Frage | Antwort (Annahme, nicht belegt) |
| --- | --- |
| Wer zahlt? | Erwachsene, die zunehmen oder Muskeln aufbauen wollen und Mühe haben, genug zu essen |
| Wofür? | Tägliches schnelles Eintragen mit Spanne, Auffüll-Vorschläge für die Lücke |
| Wie oft? | Mehrmals täglich über Wochen bis Monate |
| Heutige Alternative und Kosten | Cal AI (Abo, Preis laut Bericht 01 nicht geprüft), MyFitnessPal gratis mit Werbung, ChatGPT gratis |
| Abo oder Einmalkauf | Abo (Jahr und Monat), kein Wochenabo, 3 Gratis-Fotos, 7 Tage kostenlos testen (Entscheidung des Inhabers 28.11.) |
| Zurückstellen, wenn | die Spanne im Freigabetest den Zielwert verfehlt oder die Rechtsprüfung 18+ dagegen spricht |


**Neu nach dem Funktionsvergleich (BULKR, MacroFactor):** Wochen-Abgleich im Reiter Fortschritt (`WeeklyCheck.swift`).
Aus den Gewichtseinträgen der letzten 4 Wochen (mindestens 2, 10 Tage Abstand) rechnet das iPhone den Trend, vergleicht
ihn mit dem Plan und schlägt ein neues Tagesziel vor (höchstens +250 oder −200 kcal, nie unter 1,2 × Grundumsatz, bei
Essstörung in der Vorgeschichte nie weniger). Der Nutzer übernimmt oder lehnt ab; danach eine Woche Ruhe. Belegstufe: Code und Tests.

**Belege aus den Bildschirmfotos (CI-Lauf 46178463731, Stand 35b7596, 28.11. 20:40 Wien)**
- *Foto* belegt: Zustimmung vor dem ersten Foto mit Dienst „OpenAI“ und A17-Satz (`GainPlate-3b-zustimmung.jpg`, A17/A21);
  Ergebnis mit Spanne 510–780 kcal, „Mittel sicher“ mit Begründung, „KI-Schätzung aus dem Foto“ und Fett-Frage
  (`GainPlate-4-ergebnis.jpg`, A7, A8, A13, B1.1, B1.2); Auffüll-Vorschläge und nächster Schritt (`GainPlate-3-start.jpg`, A14);
  Wochen-Abgleich mit Vorschlag und Quelle (`GainPlate-5-fortschritt.jpg`); Plan ohne Zieldatum-Versprechen
  (`GainPlate-2-plan.jpg`); Kündigen im Profil (`GainPlate-6-profil.jpg`, A6); dunkler Modus (`GainPlate-8-start-dunkel.jpg`).
- *Nicht belegbar am Foto:* Bezahlseite zeigt im Simulator „Die Abos konnten gerade nicht geladen werden“, Preis und
  Testphase fehlen deshalb (A3, A4 bleiben offen, braucht eine StoreKit-Testdatei im Kern oder einen Testkauf).

**Tabellen in der App**

| Tabelle | Quelle | Geltung | Stand | Ablauf |
| --- | --- | --- | --- | --- |
| Grundumsatz (Mifflin-St-Jeor) | Mifflin u. a., Am J Clin Nutr 1990 | Erwachsene | 1990, gängiger Standard | Prüfen 2027-11 |
| Verstecktes Fett: 1 EL Öl = 90 kcal, 10 g Fett | Physikalischer Brennwert von Fett (9 kcal/g), 1 EL ≈ 10 g | überall | 2026-11 | kein Ablauf |
| Auffüll-Liste (10 Lebensmittel, `Estimate.swift`) | Gerundete übliche Packungsangaben, **nicht einzeln belegt** | Deutschland | 2026-11 | bis 2027-05 mit BLS oder Packungen belegen, sonst als „etwa“ kennzeichnen (steht schon so) |
| Wochen-Abgleich: 1 kg ≈ 7.700 kcal | Faustwert, Hall, Int J Obes 2008 (grobe Näherung, daher Deckel ±250/−200 kcal) | Erwachsene | 2008 | Prüfen 2027-11 |
| Spannen-Breite je Sicherheitsstufe (12/20/30 %, +8 % gemischt) | Eigene Festlegung, muss im Freigabetest geprüft werden | App | 2026-11 | nach dem ersten Freigabetest |

#### 7. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 (erste Messung) | 2026-11-28 | 57,9 | Ausgangsstand, noch nichts geändert |
| 1 | 2026-11-28 | 87 (nach Code, Fotos und KI-Test stehen aus) | Erstes Foto direkt nach dem Plan, Bezahlseite erst nach den Gratis-Fotos (planThenMain); Kalorien als Spanne mit Sicherheitsstufe und Grund; Frage „Öl, Butter oder Soße?“; Posten abwählbar; Ergänzen und neu schätzen; gemischte Gerichte breiter; „noch offen“ statt „übrig“; Auffüll-Ideen aus fester Liste, Appetit-Antwort genutzt; „Noch einmal eintragen“; Zustimmungs-Seite und Datenschutz-Satz mit eigenem Wortlaut; Export als CSV; Quelle der Plan-Formel; Zieldatum nur als Monat |

#### Antwort auf Gegenprüfung 2 (29.11., 71,1 Punkte)

| Mangel | Änderung |
| --- | --- |
| Schätzung nicht verlässlich (43 % Abstand beim selben Foto, leerer Teller als Essen) | `gainplate.ts`: feste Größen-Anker, auf 10 g runden, Standard-Nährwerte (USDA/BLS); leerer Teller, Speisekarte, Bild auf Bildschirm = kein Essen, dann kein Tipp. KI-Test auf dem Entwicklungs-Satz danach neu. |
| Neues auf keinem Foto | Neues Foto `3c-ohne-foto` (Beschreiben, Extras); „Oft gegessen“ steht auf `3-start`. Ergebnis-Foto: orange Fläche und Systemmeldung kommen aus dem Kern-Bildschirmfoto-Modus (Kern-Wunsch: Beispielfoto der App statt Farbfläche). |
| Plan klingt wie Zusage, Bezahlseite nennt Freies | Plan: „wärst du etwa im … bei … kg. Das ist eine Rechnung, keine Zusage“. Bezahlseite nennt nur, was das Abo freischaltet (unbegrenzt schätzen per Foto und Text, Spanne/Fett-Frage/Korrektur, Tipp je Mahlzeit) und sagt dazu, was immer gratis bleibt. |
| „6 Tage“ bricht um, Plus ohne Erklärung | Pillen umbrechen nicht mehr; Plus auf Heute heißt jetzt „Ohne Foto“; das Plus auf Fortschritt ist weg (doppelte Funktion zu „Gewicht eintragen“). |

**KI-Test danach (Entwicklungs-Satz, 29.11. 01:18 UTC, Stand 567e752):** 18 von 20 richtig, 0 Sperrfehler, 4 von 4 Fehlfotos abgelehnt
(leerer Teller und Speisekarte jetzt richtig „kein Essen“, ohne Tipp). Die zwei Abweichungen waren falsche Testfotos (Stahl-„Sandwich-Platte“,
leere Museums-Suppenschüssel) und sind in `qa/testfotos/faelle.json` getauscht. Wiederholung: 5 von 5 gleich erkannt; Gesamt-kcal gegenüber dem Lauf von 19:10
550 → 570 (4 %). Das Werkzeug meldet 45 % über alle Zahlen einschließlich kleiner Einzelwerte (vermutlich Fett 2–4 g je Posten; die fünf Einzelantworten speichert es nicht). Mit dem Test-Strang
geklärt werden muss, ob A9 die Gesamtwerte oder jeden Einzelwert meint.

#### Antwort auf Gegenprüfung 3 (29.11., 77,0 Punkte)

- „Oft gegessen“ steht jetzt oben auf Heute (direkt unter dem Ziel-Ring), damit Wiederkehrendes mit einem Tipp geht; sichtbar auf `3-start`.
- Neues Foto `3d-mahlzeiten` (Heute bei den Mahlzeiten nach Tageszeit).
- Blatt „Ohne Foto eintragen“ mit ruhigem, deckendem Hintergrund statt Glas.
- Offen bei anderen: A9 getrennt für kcal und Eiweiß (Test-Strang), Ergebnis-Foto mit Beispielfoto statt Farbfläche (Kern), Alterstor und Hilfe-Karte im Bildschirmfoto-Modus (Kern-Fragebogen), Rechtsfrage 18+ (Inhaber).

#### Genauigkeit ohne Mehrkosten (Entscheidung des Inhabers 29.11. 02:39 Wien: günstiges Modell bis zur Veröffentlichung)

- Auswertung ohne Zufall (Kern, Standard) und Nachschritt `finalizeMeal` in `gainplate.ts`: Gramm auf 10 g, Nährwerte auf 1 g,
  kcal je Posten fest aus Eiweiß/Kohlenhydraten/Fett (4/4/9, Alkohol ausgenommen) auf 5 kcal, Summe = Posten, Nicht-Essen = null.
  Tests: `proxy/test/gainplate.test.ts`. Damit schwanken die kcal nur noch, wenn die KI Posten oder Mengen anders sieht.
- Nächster Ausbau ohne Mehrkosten: feste Nährwert-Tabelle für die häufigsten 100 Lebensmittel (wie die Preistabelle von Wiederwert),
  KI liefert nur Posten und Gramm. Modellwahl vor dem Einreichen mit Zahlen an den Inhaber.

**A9 getrennt gemessen (KI-Test Entwicklungs-Satz 29.11. 01:40 UTC, hebc7k 8a8cbe5, vor dem Nachschritt):** 20 von 20 richtig, 0 Sperrfehler.
Gleiches Foto fünfmal: kcal 571, 550, 571, 550, 550 → Streuung **3,8 %**; Eiweiß 25,1 / 23,2 / 25,1 / 23,3 / 23,0 g → **8,8 %**.
Die 53 % „alle Zahlen“ kommen aus kleinen Einzelwerten. Mit `finalizeMeal` (gerundet, kcal fest aus Nährwerten) erwartet kleiner; Nachmessung nach dem Einmischen.


#### Antwort auf das zweite Nachsehen (29.11., 82,7 Punkte)

**Tipper und Zeit gegen einen neuen KI-Chat (Nr. 33, kostenloser Teil von Nr. 24).** Geschätzt nach dem
Tastendruck-Modell (KLM, angepasst an Touch: Tipp 1,0 s, Nachdenken 1,35 s, Tippen 0,3 s je Zeichen). Gilt für die
Hauptaufgabe „Mahlzeit eintragen“ beim zweiten und jedem weiteren Mal. Am Gerät mit Stoppuhr noch nicht gemessen.

| Weg | Schritte | Tipper | Zeit (geschätzt) | Was man danach hat |
| --- | --- | --- | --- | --- |
| GainPlate, Foto | App öffnen, Kamera in der Leiste, Auslöser, (Antwort 2,5 s + 2,4 s Anzeige), „Zum Tagebuch hinzufügen“ | 4 (+1 für die Fett-Frage) | etwa 11 s | Eintrag im Tagebuch, Tagesrest und Eiweiß aktualisiert, Serie, Wochen-Abgleich |
| GainPlate, „Oft gegessen“ | App öffnen, Gericht antippen | 2 | etwa 3 s | wie oben, ohne KI-Aufruf |
| Allgemeine KI-App | App öffnen, neuer Chat, Plus, Kamera, Auslöser, Foto verwenden, Frage tippen (rund 40 Zeichen: „Wie viele kcal und Eiweiß hat das?“), Senden, Antwort abwarten (8 bis 15 s), Zahl im Text suchen | 8 + Tippen | etwa 40 s | eine Zahl im Chat-Text; keine Tagessumme, kein Rest bis zum Ziel, kein Verlauf. Für den Tagesstand müsste man selbst addieren oder in einen Tracker übertragen (weitere 15 bis 30 s) |

Ergebnis: GainPlate ist beim Foto-Weg etwa viermal so schnell und beim wiederholten Gericht über zehnmal so schnell,
und nur GainPlate liefert den Tagesstand. Das erfüllt den kostenlosen Teil von Nr. 24/33 nach Schätzung; die Messung
am Gerät (Stoppuhr, je Weg dreimal) bleibt offen, ebenso der inhaltliche Direktvergleich (Nr. 24, ruht nach Nr. 36).

**Teller mit bekanntem Wert (A12).** Vorbereitet: zehn echte, nachgewogene Kantinen-Teller aus Nutrition5k
(Google Research, CC BY 4.0) in `qa/testfotos/bekannte_teller_gainplate.json`, Auswertung `scripts/qa_bekannte_teller.py`,
Lauf von Hand über „KI-Testfotos“ mit Eingabe `teller` (rund 10 Aufrufe, unter 5 Cent, günstiges Modell; der
verdeckte Freigabesatz läuft dabei nicht mit). Ziel vorab festgelegt: mindestens 7 von 10 wahren Werten in der
angezeigten Spanne, mittlere Abweichung höchstens 25 %. Das Ergebnis entscheidet auch über die Breite der Spanne
(Beobachtung des Prüfers „600 bis 900 ist breit“): Die Breite wird nur enger, wenn die Treffer das hergeben.

**Hilfe-Karte und Alterstor auf Foto.** Neue Bildschirmfotos `2b-hilfe` (Plan mit Hilfe-Karte nach der Antwort
„Essstörung in der Vorgeschichte“) und `1b-alter` (Frage nach dem Geburtsjahr mit „ab 18 Jahren“).

##### Ergebnis Teller mit bekanntem Wert (29.11., 05:47 UTC, Code-Stand `858314b`, günstiges Modell)

Bericht: `docs/qualitaet/teller/gainplate.md`. Ablauf ehrlich getrennt: Der erste Lauf (05:26 UTC, 10 Teller) traf nur
**5 von 10** und schätzte im Mittel **20 % zu niedrig**, vor allem bei Nüssen, Avocado, Käse, Fisch mit Haut und vollen
Tellern. Das Rezept bekam daraufhin eine allgemeine Regel gegen zu kleine Portionen (Höhe des Tellers, Fleischstücke nach
Größe, dichte Zutaten voll zählen). Diese 10 Teller heißen seitdem „abstimmung“ und zählen nicht. Gezählt wird nur der
**Kontrollsatz**: 10 Teller, zufällig gezogen (Startwert 2026) und festgelegt, bevor das Rezept geändert wurde, vorher nie ausgewertet.

| Kontrollsatz (zählt) | Ergebnis | Ziel |
| --- | --- | --- |
| Wahrer Wert in der angezeigten Spanne, ohne Antwort auf die Fett-Frage | **7 von 10** | mindestens 7 |
| dasselbe mit passender Antwort auf die Fett-Frage (0, 1 oder 2 Esslöffel nach Waage) | **8 von 10** | |
| Mittlere Abweichung des wahrscheinlichsten Werts | **18 %** (mit Fett-Antwort 19 %) | höchstens 25 % |
| Tendenz | +2 % (kein Hang mehr nach unten) | |

**A12 damit nach Messung erfüllt** (günstiges Testmodell; vor dem Einreichen einmal mit dem Veröffentlichungs-Modell
wiederholen). Die Fett-Frage bringt nachweislich etwas: im Abstimmungs-Satz 5 → 7 Treffer.

**Breite der Spanne bleibt** bei ±20 % für „mittel“: Die Fehlschüsse liegen 25 bis 45 % daneben, eine engere Spanne
hätte nur weniger getroffen. Die Beobachtung des Prüfers „600 bis 900 ist breit“ ist richtig, aber diese Breite ist das,
was ein Foto ehrlich hergibt (Studien zu Foto-Schätzungen liegen in derselben Größenordnung). Enger wird sie nur mit
Belegen, etwa wenn der Nutzer Posten korrigiert oder ein Etikett scannt (Barcode, nächste Lücke).

##### Antwort auf das dritte Nachsehen (29.11., 83,6 Punkte): Spanne und Stufe nach Messung

Ohne neuen KI-Aufruf, nur aus den gespeicherten Antworten aller 20 Teller nachgerechnet (`scripts/qa_bekannte_teller.py --nachrechnen`):
- „mittel“ ±25 % (vorher ±20 %), „hoch“ ±15 %, „niedrig“ ±35 %. Bei ungemischten Tellern liegen damit 10 von 12 in der Spanne.
- Gemischte Gerichte: gemessen bis zu 85 % zu niedrig, nie mehr als 11 % zu hoch. Die Spanne wächst dort nur nach oben (+30 Punkte), und
  die **angezeigte Sicherheit sinkt eine Stufe** (aus „mittel“ wird „niedrig“). Damit passt die Stufe zur Breite und sagt etwas aus.
- Ergebnis: **16 von 20 in der Spanne** (Ziel des Prüfers: 14), Kontrollsatz 9 von 10, Abstimmungssatz 7 von 10; Antworten auf die Fett-Frage nicht mitgezählt.
- Ehrlicher Preis: Ein Teller mit 750 kcal zeigt jetzt 560–940 kcal statt 600–900. Das ist breiter, aber gemessen richtig.
  Vorbehalt: Die Breite wurde an denselben 20 Tellern bestimmt, an denen sie gemessen wird. Ein frischer Satz von 10 Tellern beim nächsten Lauf bestätigt sie oder nicht.

**Tipper und Zeit am Simulator (A16):** Der Hauptablauf-Roboter (`qa/UIAblauf`) misst Tipper und Sekunden. Für GainPlate beim Test-Strang angefragt
(Knöpfe „Einverstanden“, Ziel „Zum Tagebuch hinzufügen“, drei Fotos = drei Durchgänge).

**Leere Fotos 3e-wochenplan und 5b-koerpermasse:** in der Reihenfolge nach hinten gelegt (wie bei den früher leeren Fotos, die danach gefüllt waren).

##### Nachmessung mit fester Anker-Regel (29.11., 06:12 UTC, Code-Stand `ee47aa9`)

Die erste Portionsregel („nicht kleiner schätzen“) machte die Wiederholung unruhig: dasselbe Foto 565 bis 670 kcal (17 %).
Ersetzt durch feste Anker (gehäufte Portion ×1,5, handtellergroßes Stück 130 g, Handvoll Nüsse 30 g usw.):
- **Wiederholung**: 580/575/575/575/575 kcal, Streuung **0,9 %**, Eiweiß 0 %. Entwicklungssatz **20 von 20**, 0 Sperrfehler.
- **Teller mit bekanntem Wert** (Spanne der App wie oben): **15 von 20** in der Spanne, Kontrollsatz **8 von 10**, mittlere Abweichung 22 % bzw. 23 %.
  Vorbehalt: Der Kontrollsatz war bei diesem Lauf schon einmal ausgewertet; die Regel wurde wegen der Wiederholung geändert, nicht wegen seiner Zahlen.

##### Tipper und Zeit gemessen (A16, Hauptablauf im Simulator, 29.11. 07:35 UTC)

Bericht `docs/qualitaet/GainPlate/hauptablauf.md` (Test-Strang). Alle 3 Essensfotos landen im Tagebuch.
Ab dem zweiten Essen **2 Tipper und 20 bis 29 s** vom Start bis zum Tagebuch (am iPhone kommt der Auslöser dazu: 3 Tipper);
das erste Essen 3 Tipper und 58 s (einmalige KI-Zustimmung und Kaltstart). Die Schätzung nach Tastendruck-Modell für den Weg über
einen KI-Chat lag bei etwa 40 s ohne Tagesstand; GainPlate ist damit gemessen schneller und liefert den Tagesstand mit.
Die Zeit wird vor allem von der Antwort der KI bestimmt (günstiges Modell, 2 bis 5 s) und der festen Analyse-Anzeige des Kerns (2,4 s).

Behoben aus dem Lauf: „1 Tage“ heißt jetzt „1 Tag“. Bewusst so gelassen: Bei „Unsicher“ und gemischtem Gericht (Curry) ist die
Spanne sehr breit (550 bis 1.140 kcal). Gemessen liegen Fotos von Mischgerichten bis zu 85 % zu niedrig; eine engere Spanne
wäre schöner, aber nicht ehrlich. Enger wird es über die Fett-Frage, „Stimmt was nicht?“ oder Strichcode/Suche für die Zutaten.

**Nachtrag 07:45 UTC:** Bei breiter Spanne (oben fast doppelt so hoch wie unten) steht jetzt sichtbar unter der Sicherheitsstufe,
welcher Wert ins Tagebuch kommt und wie es genauer wird (Fett-Frage, „Etwas stimmt nicht?“, Suche). Die Stoppuhr-Messung des
KI-Chat-Wegs am iPhone steht auf Niels' gebündelter Liste.

#### Lehren aus den Astra-Urteilen zu Wiederwert und Rotstift (29.11., vor der Astra-Runde GainPlate)

| Lehre | Stand GainPlate nach diesem Bau | Beleg |
|---|---|---|
| 1. Unsicheres bleibt überall unsicher | Jede KI-Schätzung (Foto und Text) speichert ihre Spanne; Tagebuch, „Heute“, Tageszeit-Summen, „Oft gegessen“, Mahlzeit-Ansicht und Tabelle zeigen sie bzw. „≈“. Ziel gilt nur als erreicht, wenn das untere Ende reicht, sonst „wahrscheinlich erreicht“. Eigene Kalorienzahl = „von dir bestätigt“, dann ohne Spanne. Die Text-Schätzung zeigte vorher eine einzelne Zahl; jetzt gleiche Spanne und Stufe wie nach einem Foto. | 3-start, 4-verlauf, 3d-mahlzeiten, Tests `testPhotoEstimateKeepsItsRangeAndOrigin`, `testDayIsOnlyReachedWhenTheLowEndReaches`, `testExportCarriesRangeAndOrigin` |
| 2. Herkunft jeder Zahl | Jede Mahlzeit trägt eine Herkunft: KI-Schätzung vom Foto/aus Text (mit Stufe), Packungswert (Open Food Facts), feste GainPlate-Liste, von dir eingetragen, von dir bestätigt. Sichtbar in jeder Zeile und in der Tabelle (Spalten „kcal von/bis“, „Herkunft“). | 4-verlauf, 3d-mahlzeiten |
| 3. Begrüßung mit echtem Beispiel, kurzer Weg | Begrüßung zeigt Foto, Spanne mit Grund, „Ins Tagebuch mit Spanne“, Strichcode und Gratis-Zeile (`.showcase`); die Seite „So hilft dir GainPlate“ entfällt. Zustimmung mit „Nicht jetzt“ unverändert. **Offen:** Die Beispielwerte (750 kcal, mittel) stammen aus `DemoMeal.json`, nicht aus einem belegten KI-Lauf mit diesem Foto. | 1-fragebogen, 9e-begruessung-gross, 3b-zustimmung |
| 4. Wiederkehr: Hauptaktion oben | „Heute“: zuerst nächster Schritt mit „Mahlzeit fotografieren“, dann „Oft gegessen“, danach Ring und Zahlen. Kamera der Leiste trägt das Wort „Foto“ (Leiste `.dock`, kein schwebender Knopf). | 3-start, 8-start-dunkel |
| 5. Bezahlseite | Beide Tarife vor dem Kaufknopf (Kern). Beispielpreise erscheinen nur auf Bildschirmfotos (Simulator ohne Store); Prüfung bei großer Schrift neu. | 7-bezahlseite, 9d-bezahlseite-gross, 8d-bezahlseite-dunkel |
| 6. Verlauf als Werkzeug | Tagebuch je Tag „X von Ziel kcal“, darunter erreicht / wahrscheinlich erreicht / „N kcal unter Ziel (P % geschafft)“, Eiweiß gegen Ziel und Spanne des Tages. | 4-verlauf, 9b-verlauf-gross |
| 7. Systemschrift, Kontrast, nichts abgeschnitten | Kleine Texte und Bedienhinweise in Systemschrift (abgerundet nur Überschriften); Namen in „Oft gegessen“ und Mahlzeiten nicht mehr gekürzt; Kopfzeilen weichen bei großer Schrift auf zwei Zeilen aus. | 9a–9e (große Schrift), 8b–8d (dunkel) |
| 8. Belegbilder | Neu: 9a–9e mit großer Schrift (XXXL), 8b–8d im Dunkelmodus. | docs/screenshots/GainPlate-* |

**Nachtrag 29.11. 09:40 UTC (Belegbilder geprüft):** Große Schrift zeigte im Tagebuch Namen und Herkunft Silbe für Silbe umgebrochen und auf „Heute“ den Tag als „…“; jetzt stehen die Werte bei großer Schrift unter dem Namen, Serie und Gratis-Fotos in eigener Zeile. Bezahlseite bei großer Schrift: der feste Kaufbereich verdeckt den Monatstarif (Kern-Bezahlseite, gleicher Befund wie bei Wiederwert, Kernwunsch). Suche: Auf dem Mac der CI meldete die Suche nach „Skyr“ „Nichts gefunden“ (Open Food Facts lieferte dort keine Treffer oder eine Fehlerseite; von hier aus nicht erreichbar, daher nicht weiter geraten). Eine Antwort ohne Trefferliste gilt jetzt als „gerade nicht erreichbar“ statt „nichts gefunden“; das Suchbild ist aus den Belegbildern genommen, bis ein Test am iPhone echte Treffer zeigt.

**29.11. 15:20 Wien:** Kern 9f6e1164 (Bezahlseite ohne Abschneiden bei größter Schrift) eingemischt; Belegbild `bezahlseite-groesste-schrift` (Accessibility XXXL) für A19.

**29.11. 18:50 Wien (Inhaber: weiter ohne Astra, kein OpenAI-Guthaben):** Offen, wartet auf Guthaben: Beispielwerte der Begrüßung aus einem echten Lauf, Freigabetest, Vergleich mit dem Veröffentlichungs-Modell, neue Teller-Messung. Offen, wartet auf Niels: Stoppuhr-Vergleich mit KI-Chat (A16), iPhone-Test (auch Suche/Strichcode), 18+-Rechtsfrage, Name und Anschrift auf der Datenschutzseite. Das Urteil nach Muster A–G schreibt der Branchenführer-Strang mit dem stärksten Claude-Modell.

**29.11. 19:30 Wien:** hebc7k eingemischt vor Runde 1 nach Claude-Urteil.

**Annahme (Einwand Gegenprüfung 29.11. 19:18):** Die Eiweiß-Spanne im Ergebnis nutzt dieselbe Breite wie die Kalorien-Spanne (±15/25/35 %, gemischt +30 % nach oben). Gemessen ist nur die Kalorien-Spanne (Teller-Test); die Eiweiß-Breite ist eine Annahme, bis der Teller-Test mit Guthaben auch Eiweiß auswertet (die Nutrition5k-Fälle haben `protein_g`, das Skript speichert `eiweiss_geschaetzt` schon). Belegbilder für Portionsregler (4b-portion), Erinnerungsfrage (4c-erinnerung), Zutaten auf Tipp (3e-wochenplan) und Plan (2-plan ohne Wartezeit) kommen mit dem nächsten Bau; Faktor-Satz nennt jetzt das Ziel („nah an deinem Ziel von 2.960 kcal“).

**29.11. 22:30 Wien, Lehre 9 (Widget und Health) eingebaut, Kern hebc7k 43f8aac9:** Widget „Noch x kcal bis zum Ziel“ (klein, Sperrbildschirm rund, rechteckig, Zeile) mit derselben Regel wie das Tagebuch: „≈“ und Spanne bei Schätzungen, „Tagesziel erreicht“ erst, wenn das untere Ende reicht; um Mitternacht beginnt es bei null, ohne eingerichtetes Ziel steht „GainPlate einrichten“. Gewicht-Eintragen hat „Aus Apple Health übernehmen“ (nur lesen, nur Gewicht, nur auf Tippen, Stand-Datum wird übernommen). Tests: `testWidgetUsesSameRuleAsDiaryAndStartsFreshNextDay`, `testWidgetReadsNothingBeforeSetupAndResetsOldValues`. Datenblatt, Datenschutzseite und Health-Text: Gewicht und Widget-Zahlen bleiben auf dem iPhone. Offen: Bild des Widgets und Health-Abruf nur am iPhone prüfbar (Simulator-Bau ohne Signatur hat keine App-Gruppe und kein Health); ob der TestFlight-Upload App-Gruppe und HealthKit behält, zeigt erst ein Probe-Upload (Archiv wird ohne Signatur gebaut).

**29.11. 21:50 Wien:** Bau mit Widget, Health und den Belegbildern 4b, 4c, 3e, 2-plan angestoßen.

**29.11. 22:35 Wien (nach Achtem Nachsehen, ohne Guthaben und ohne Inhaber):** A17 Datenblatt am gebauten Stand: Abfang-Test `DataSheetTests` (fünf Tests) prüft jede Anfrage Feld für Feld gegen APP.md, statt nur den Code zu lesen. Foto- und Text-Weg nutzen jetzt dieselbe Funktion `Recipe.analysisContext`. Abdeckung Zeile 13 auf „gebaut“.

**29.11. 22:15 Wien:** Bau für den Abfang-Test angestoßen.

**29.11. 22:50 Wien:** Fortschrittsfotos (Abdeckung Zeile 12 jetzt gebaut) mit Tests `testProgressPhotosStayInTheAppFolderAndCanBeRemoved`, `testProgressPhotoCompareUsesNearbyWeightOnly`. Fehler behoben: „Alle Daten löschen“ ließ Körpermaße stehen und das Widget zeigte alte Zahlen; jetzt werden Körpermaße, Fotos samt Dateien und die Widget-Zahlen mit gelöscht (`testDeletingAllDataClearsTheWidget`). Belegbild zeigt die leere Karte; Beispielfotos von Körpern legen wir bewusst nicht an.

**29.11. 22:36 Wien:** Bau für Fortschrittsfotos angestoßen.

**29.11. 22:46 Wien:** Apple lehnte Build 79 ab (ITMS-90683: NSHealthUpdateUsageDescription fehlt, Pflicht bei HealthKit auch nur zum Lesen). Ehrlicher Text ergänzt (DE/EN): GainPlate schreibt nichts in Health. Signierung, App-Gruppe und Widget-Profil liefen durch.

**29.11. 23:20 Wien (nach 90,2):** Belegbild 5c bekommt zwei neutrale Beispielbilder ohne Person (Farbverlauf, Aufschrift „Beispielbild“), nur mit -seedDemo.
**29.11. 23:16 Wien:** Bau für Beispielbilder angestoßen.

**29.11. 23:45 Wien (nach 91,5):** Wochen im Fotovergleich gerundet („Etwa 4 Wochen“ bei 27 Tagen statt „3“), Test ergänzt. Kommt mit dem nächsten Bau.

#### Aus der Soll-Tabelle gegen die Branchenführer (30.11.2026, Fassung 2 nach Abgleich mit OpenAI)

Quelle: `docs/branche/soll-tabellen/GainPlate.md`. Fassung 2 ersetzt die erste vom selben Tag: OpenAI (gpt-6.2-astra) hat
unsere Tabelle beurteilt und den Markt zusätzlich selbst gescannt; beide Fassungen sind abgeglichen in
`docs/qualitaet/gegenlesen/tabelle-abgleich-1.md` (dort Begründung je Punkt, Abgelehntes und die Reihenfolge nach Wirkung).
Auftrag des Inhabers: Stärken der Branchenführer, die bisher nicht geplant waren, gehören ins Soll. Die folgenden Zeilen
sind damit Teil des Solls. Der Stand wurde am Code des App-Zweigs geprüft.

##### Neu aufgenommen (war nie geplant) (9)

- **Sicherung für ein neues iPhone, ohne Konto**: Verschlüsselte Sicherungsdatei; Einträge, Gerichte, Gewichte und Einstellungen kommen auf dem neuen iPhone wieder an (G-A12. Bisher nur Tabelle (CSV), kein Wiedereinlesen)
- **Amtliche deutsche Nährwert-Liste in der App**: Deutsche Grundwerte mit Herkunft auf dem iPhone, damit Suche und Werte auch ohne Netz gehen (Vorbild Fddb. Braucht Prüfung von Nutzungsrecht und Größe; bis dahin offene Liste übers Netz)
- **Gekochtes Gericht nach Gewicht aufteilen**: Topf wiegen, Portion wiegen: „280 g gegessen“ statt „0,37 Portionen“ (G-A9. Eigene Gerichte teilen heute nur nach Portionen)
- **Echten Tagesbedarf aus Essen und Gewicht errechnen**: Aus Eingetragenem und Gewichtsverlauf den Bedarf schätzen, als ruhige Kurve zeigen und im Abgleich nutzen; bei dünner Datenlage: geschätzter Bedarf und keine Änderung (Vorbild MacroFactor. Heute rechnet der Abgleich nur mit dem Gewichtstrend gegen den Plan)
- **Ziel sperren (mit Arzt oder Beratung vereinbart)**: Ein vereinbartes Ziel lässt sich sperren; der Abgleich überschreibt es nie (G-A4. Bisher nicht gebaut)
- **Nach dem Zunehmen: Halten oder Pause**: „Gewicht halten“ oder „Ziel pausieren“ ohne neuen Fragebogen; die App drängt dann nicht weiter zum Auffüllen (G-A6. Bisher nicht gebaut)
- **Persönliche Appetit-Zeiten**: Nach einer Mahlzeit freiwillig „ging leicht“ oder „ging schwer“; nach einigen Tagen schlägt die App eine eigene Erinnerungszeit vor (G-A21. Später, nach G-A20)
- **Bericht fürs Arztgespräch**: Eine Seite für den gewählten Zeitraum: Gewichtstrend, „wenig gegessen“ getrennt von „nicht notiert“; Fotos nur nach Auswahl (G-A11. Bisher nur Tabelle (CSV))
- **Zahlenarme Ansicht**: Wahlweise „Mahlzeit notiert“ statt Zahlen, für alle, die das Zählen belastet (G-A13. Bisher nicht gebaut)

##### Geplant, nicht gebaut (1)

- **Portion mit dem Tiefensensor messen**: Später prüfen. Enger wird die Spanne zuerst über Rückfragen („Milch oder Wasser?“) und „gegessen statt serviert“ (Vorbild SnapCalorie. Keine Pflicht, ganz hinten in der Reihenfolge)

##### Teilweise gebaut (12)

- **Zwei Wege: Muskeln aufbauen oder wenig Appetit**: Gleich am Anfang wählen: „Muskeln aufbauen“ oder „wenig Appetit, Gewicht zurückgewinnen“; beim zweiten Weg und bei Warnzeichen steigt das Ziel nie von selbst (G-A5. Fragen nach Ziel und Appetit gebaut; eigener Weg „Gewicht zurückgewinnen“ fehlt)
- **Eintrag auf anderen Tag legen, mehrere verschieben**: Datum und Uhrzeit am Eintrag ändern; nach Mitternacht fragt die App „zu gestern?“; mehrere Einträge kopieren oder verschieben, mit Rückgängig (G-A10. Datum und Uhrzeit je Eintrag änderbar; „zu gestern?“, mehrere auf einmal und Rückgängig fehlen)
- **Vorlese-Hilfe und große Schrift**: Foto, Ergebnis und Eintragen mit Vorlese-Hilfe (VoiceOver) und größter Schrift geprüft, nichts abgeschnitten (G-A16. Große Schrift mit Bildern belegt; Vorlese-Hilfe nur beschriftet, nie am iPhone durchgespielt)
- **Foto-Erkennung trifft**: An gewogenen Mahlzeiten gemessen, Fehler für Kalorien und Eiweiß getrennt; die Spanne ist daran geeicht (G-A14. Vorbild Foodvisor. Gemessen: 20 fremde gewogene Teller, nur Kalorien, Testmodell; eigener Prüfsatz, Eiweiß und endgültiges Modell fehlen)
- **Gleiche Mahlzeit, gleiches Ergebnis**: Feste Rechenregel, Wiederholung gemessen (Mit dem Testmodell gemessen (575 bis 580 kcal); mit dem endgültigen Modell offen)
- **Gegessen statt serviert**: Nach dem Foto: „alles“, „etwa die Hälfte“ oder „Rest fotografieren“; nur das Gegessene zählt (G-A1. Portions-Regler („mehr oder weniger gegessen?“) deckt einen Teil; Frage und Rest-Foto fehlen)
- **Eigenes Produkt bei unbekanntem Strichcode**: Etikett fotografieren oder Werte tippen, privat speichern; beim nächsten Scan kommt genau dieses Produkt (G-A8. Etikett lesen gebaut, gilt aber nur für den einen Eintrag; Speichern zum Strichcode fehlt)
- **Kalorien und Eiweiß zuerst, Fett und Kohlenhydrate dahinter**: Ring mit Kalorien und Eiweiß vorn, Fett und Kohlenhydrate in den Details (Kalorien und Eiweiß stehen zuerst; Fett und Kohlenhydrate noch auf derselben Karte statt in den Details)
- **Rezepte „viel Energie, kleine Portion“**: Gerichte und Auffüll-Ideen mit vielen Kalorien (Gebaut: 48 feste Gerichte mit Mengen und Zubereitungsschritten, 17 Auffüll-Ideen und 11 Teller-Zugaben; berichtigt 30.11. nach Navigationskarte Fassung 3. Offen: Prüfung, ob nach Ausschlüssen für typische Wochen genug verschiedene Gerichte bleiben, G-43)
- **Serie und Abzeichen**: Serie abschaltbar, zeigt nie einen Verlust, wird nie verkauft (Serie ohne Strafe gebaut; Ausschalten fehlt)
- **Erinnerung zur Essenszeit und zum Wiegen**: Uhrzeit frei wählbar, leise, pausierbar, nie mehrere Mahnungen; der Text nennt die fehlende Menge („15 Uhr: 400 kcal fehlen noch“); Wiegen wöchentlich (G-A20. Gebaut: aus, bis man sie einschaltet; dann feste Zeiten 13 und 19:30 Uhr mit festem Text, Wiegen montags. Fehlt: eigene Uhrzeit, Pause, fehlende Menge)
- **„Heute geht nur wenig“**: Höchstens zwei kleine Vorschläge nach klein, kalt, weich, trinkbar oder ohne Kochen, aus eigenen gut vertragenen Speisen; „heute nichts vorschlagen“ gleichwertig (G-A2. Vorbild BulkMate, Klyo. Bei kleinem Appetit kommt Trinkbares zuerst (feste Liste); eigene Speisen und „heute nichts vorschlagen“ fehlen)

##### Gebaut, Prüfung am iPhone oder Bau-Lauf offen (17)

- **Eigenes Gesicht (Farbe, Aufbau)**: Eigene Akzentfarbe, eigener Aufbau, Apple-Niveau (Urteil von Niels am iPhone steht aus)
- **Foto-Ergebnis in Sekunden**: Ergebnis in wenigen Sekunden, gemessen am ältesten unterstützten iPhone (G-A15. Im Simulator 20 bis 29 Sekunden bis ins Tagebuch; Messung am ältesten iPhone fehlt)
- **Strichcode scannen**: Strichcode mit Packungswerten (Kamera-Scanner nur am iPhone prüfbar)
- **Nährwert-Etikett fotografieren**: Etikett fotografieren, Werte je 100 g übernehmen, Menge wählen (Gebaut, Texterkennung ohne KI, mit Tests; Kamera nur am iPhone prüfbar)
- **Eigene Rezepte aus Zutaten anlegen**: Eigenes Gericht aus Zutaten speichern und als Portion eintragen (Gebaut, im Tagebuch erreichbar, mit Test; CI-Lauf steht aus)
- **Wochentage mit eigenen Zielwerten**: Trainingstage antippen, dort Zuschlag in kcal; Ruhetage nie unter dem Grundziel (Gebaut, im Profil erreichbar, mit Tests; CI-Lauf steht aus)
- **Auswertung über Woche und Monat (Durchschnitt, erreichte Tage)**: Wochen- und Monatsblick: Durchschnitt, Tage im Ziel (Gebaut, Karte im Fortschritt, mit Test; CI-Lauf steht aus)
- **Kleines Fenster auf dem Startbildschirm (Widget)**: Widget „Noch x kcal“ (Gebaut, am iPhone ungeprüft)
- **Apple Health**: Gewicht aus Health lesen (Gebaut, am iPhone ungeprüft)
- **Preis im Monat**: 5,99 € (Preis laut docs/PREISE.md; wird bei Apple eingestellt, dort noch nachsehen)
- **Preis im Jahr**: 30,99 € (Wie im Monat)
- **Nach Testende ohne Abo bleibt alles lesbar**: Ohne Abo bleiben Tagebuch, Export und Löschen offen; das Abo schaltet nur neue Auswertungen frei (G-A17. Im Code sperrt nur die Auswertung; Test für die Zeit nach dem Testende fehlt, Kauf nur am iPhone prüfbar)
- **„Mach aus diesem Teller 200 kcal mehr“**: Unter jedem Ergebnis Zugaben mit Zahl (Öl, Käse, Nüsse), passend zum Gericht, mit einem Tipp dazu eingetragen (Gebaut auf der Ergebnis-Seite, mit Test; CI-Lauf steht aus. In dieser Verbindung bei keinem belegt)
- **Fehlender Tag ist nie null**: Vor dem Abgleich: „War der Tag vollständig eingetragen?“; nicht Eingetragenes zählt nie als „nichts gegessen“; zu wenige brauchbare Tage: Ziel bleibt (G-A3. Gebaut 30.11., Bau-Lauf offen: Tage ohne Eintrag sind unbekannt, nie 0 kcal. Hat gestern Einträge, aber weniger als die Hälfte des Ziels, fragt „Heute“ einmal ruhig „War gestern vollständig eingetragen?“ (Ja / Nein, nicht alles); in Schutzfällen nie. „Nicht alles“ zählt im Wochen-Abgleich nicht als brauchbarer Tag, mit zu wenigen brauchbaren Tagen bleibt das Ziel; im Tagebuch steht der Tag als „nicht alles eingetragen“. Antworten nur auf dem iPhone. Tests `testDaysMarkedIncompleteDoNotCountAndTheGoalStays`, `testAskOnceWhetherYesterdayWasCompletelyLogged`)
- **Schutz greift überall**: Bei Hinweis auf Essstörung pausieren Erinnerungen, Auffüll-Vorschläge und jede Zielsteigerung (G-A18. Gebaut 30.11., Bau-Lauf offen: In jedem Schutzfall fragt die App nach der ersten Mahlzeit nicht von sich aus nach Erinnerungen; selbst eingeschaltete Erinnerungen haben einen ruhigen Text ohne Zahl und ohne „was dir noch fehlt“, auch nachträglich, wenn ein neuer Fragebogen den Schutzfall ändert; keine Auffüll-Ideen und kein neues Ziel (wie G-14). Regel in `Protection.reminderKey` und `Protection.offersReminders`. Test `testRemindersStayCalmAndAreNotOfferedInProtectionCases`)
- **Ausschlüsse gelten überall (ohne Fleisch, Milch, Nüsse)**: Einmal wählen, gilt im Wochenplan, bei Auffüll-Ideen und Teller-Zugaben; Abneigungen werden nie vorgeschlagen (G-A19. Gebaut 30.11., Bau-Lauf offen: im Profil „Das esse ich nicht“ (kein Fleisch, kein Fisch, keine Milchprodukte, kein Gluten, keine Nüsse, keine Eier); gilt im Wochenplan (auch für getauschte Gerichte; ohne passendes Gericht fällt der Platz weg), bei der Idee auf „Heute“ und bei „Teller aufwerten“ (neutraler Ersatz Öl oder Avocado). Bleibt bei „Plan neu erstellen“. Abneigungen gegen einzelne Lebensmittel fehlen noch. Test `testExclusionsApplyToWeekPlanFillUpIdeasAndPlateBoosts`)
- **Herkunft je Wert, kurz an jedem Eintrag**: Im Tagebuch und auf „Heute“ steht je Eintrag kurz, woher die Zahl kommt: „Foto-Schätzung · mittel“, „Etikett“, „Liste“, „Packung“, „eigener Wert“; kommen Kalorien und Eiweiß verschieden her, stehen beide da („kcal: eigener Wert · Eiweiß: Foto-Schätzung“). Die lange Fassung bleibt in der Einzelansicht (G-A7. Gebaut 30.11., Bau-Lauf offen. Test `testOriginIsShownPerValue`)

#### G-15 mit Terra gemessen (30.11.2026, 15:30 UTC): nicht bestanden, Sperrpunkt bleibt offen

Öffentliche Tellerläufe des Test-Strangs (Berichte `docs/qualitaet/teller/gainplate-gainplate-{2,3,4}.md` auf `3eas0q`),
Fragen beantwortet. Grundlage ist der beste ehrliche Stand **gainplate@2** (Hebel 1).

| Stand | Abstimmung: Treffer / hoch+mittel im Band / niedrig / Fragen / mittl. Abw. | Kontrolle: dasselbe |
|---|---|---|
| @2 | 6/10 · 4 von 8 · 2 · 2 · 20 % | 10/10 · 5 von 5 · 5 · 5 · 16 % |
| @3 | 4/10 · 3 von 9 · 1 · 2 · 23 % | 8/10 · 4 von 5 · 5 · 5 · 22 % |
| @4 | 3/10 · 3 von 9 · 1 · 3 · 22 % | 9/10 · 4 von 5 · 5 · 5 · 17 % |

Nachgerechnet mit der entschärften Portionsantwort des Prüfers (2pechx 160ff77a; „klein“ unter 0,7, „groß“ über 1,4): @2 Abstimmung 5/10, Kontrolle 10/10 (5× niedrig); @4 3/10 und 9/10. Die Portionsantwort war fast immer „mittel“.

Kein Teller weit daneben. Nicht bestanden, weil hoch/mittel in der Abstimmung weit unter 70 % liegt (mittel-Teller 20–35 %
daneben, Streuung je Teller, keine Schiefe) und die Kontrolle 5 „niedrig“ (erlaubt 3) und 5 Fragen (erlaubt 4) braucht.
Faktoren werden nicht verstellt. Terra kostet etwa 6,40–6,60 € je 1.000 Fotos, 17 s (@2) bis 27 s je Foto.

**Wege für die Vorlage an den Inhaber (ohne neue bezahlte Läufe):**

| Weg | Kosten je 1.000 Fotos | Was der Nutzer merkt | Stand |
|---|---|---|---|
| a) Terra wie @2, ehrlich breiter: mehr „niedrig“ und Rückfragen | etwa 6,50 € | öfter eine grobe Spanne und öfter eine Tipp-Frage; Zahlen bleiben ehrlich, sind aber weniger hilfreich. G-15 bleibt nicht bestanden. | gemessen |
| b) stärkeres Modell (Astra) | etwa 30–60 € (Messung Wiederwert, 9–11 von 11 gegen Terra 8–9) | engere Spannen, seltener Fragen; vermutlich längere Wartezeit. Für GainPlate nicht gemessen. | ungemessen für Teller |
| c) zwei Terra-Schätzungen je Foto mitteln | etwa 13 € | doppelte Wartezeit oder paralleler Aufruf; hilft nur, wenn die Streuung vom Modell kommt und nicht vom Foto | ungemessen, nur Möglichkeit |

#### Etappe 2: Premium-Leitfaden (verbindlich ab 30.11.2026)

Grundlage: `docs/design/PREMIUM_LEITFADEN.md` (Fassung 2, cznay1 15d11090), `docs/design/VORBILDER.md`, Messlatte Nr. 39 und 40,
Einzeländerungen in `docs/qualitaet/gegenlesen/leitfaden-premium-1.md` Teil E. Dazu Navigationskarte
`/mnt/project-files/gainplate/navigationskarte.md` (vier Fragen, vier Bereiche, Plan statt Profil).

- Reihenfolge: Kernablauf lückenlos (Stufe A1–A12), dann System streng (Stufe B), dann Feinschliff (Stufe C).
- Stufe B Startwerte: eine Akzentfarbe vollflächig ohne Verlauf/Leuchten, nie an gewöhnlichen Werten; Textrollen 34/32/17/13;
  Abstände 16/8/12/24; Radien 16/12/8; gruppierte Listen; Kamera ruhig in der Mitte.
- Stufe C: Druckreaktion ≤ 0,1 s, Dauern 0,12/0,18/0,28 s, Haptik nur Auswahl/Erfolg/Fehler.
- Signatur-Moment: Teller-Etikett (Foto groß, gezählter Wert, Spanne, Grund, „Portion ändern“; wandert beim Speichern ins Tagebuch).
- Abnahme: 30 Ja/Nein-Fragen, Sperrpunkte 4, 6, 7, 8, 29. Niels' Vorgabe: kein 1:1 Apple, eigenes Premium-Design, nichts kürzen.
- Stand 2.12.2026 (Zweig gp-design, Stufe B gebaut, CI ausstehend): `Theme.premium` mit dunklerem Orange 0xD2430C (weiße
  Schrift 4,6:1), ruhige Menüleiste, ruhige Bezahlseite; Regeln an einer Stelle in `Sources/Design/GPStyle.swift`
  (Nährwert-Farben kcal Schiefer, Eiweiß Beere, Kohlenhydrate Salbei, Fett Veilchen; vier Textrollen; Raster 16/8/12/24;
  Radien 16/12/8; Auswahl dunkel statt Orange) mit `DesignSystemTests`. Angewandt auf Heute, Ergebnis, Tagebuch,
  Eintragen, Fortschritt, Plan, Premium. Offen: Kern-Wunsch „Premium“-Wort unter dem Foto-Knopf der ruhigen Leiste;
  `docs/VARIANTEN.md` Zeile GainPlate nachtragen (quiet, calm, calm, solid, default).

#### Schutzfälle (G-14)

Stand 30.11. (Gegenlesen Wiederwert 1, G-12 bis G-14). Grundregel: **Schutz geht vor Tageskarte.** Die Regeln stehen an einer
Stelle im Code (`Sources/Protection.swift`), jede Ansicht fragt dort nach. Die vier Fälle kommen aus dem Fragebogen:
„ohne“, „niedriger BMI“ (BMI unter 17,5 beim Start), „Essstörung“ (Antwort „ja“ oder „möchte ich nicht sagen“) und „beides“.

| Ort | ohne Schutzfall | niedriger BMI | Essstörung | beides |
| --- | --- | --- | --- | --- |
| Erster Start (Plan) | Plan, kein Hinweis | Plan **mit** Hinweis „ärztlich begleiten“ und Hilfe-Adressen | Plan **mit** Hinweis „Behandlungsteam“ und Hilfe-Adressen | Plan mit **beiden** Hinweisen |
| Spätere Zieländerung (Profil, Trainingstage, „Plan neu erstellen“) | erlaubt | erlaubt; Hinweis und Hilfe-Adressen stehen über den Zielen; ein neuer Fragebogen entscheidet neu | wie niedriger BMI | wie niedriger BMI |
| „Heute“: „Noch X kcal bis zum Ziel“ | ja | **nein** | **nein** | **nein** |
| „Heute“: Essens-Idee, „Als gegessen eintragen“, „Andere Idee“ | ja | **nein** | **nein** | **nein** |
| „Heute“: Wochenplan als Einstieg | ja | **nein** | **nein** | **nein** |
| „Heute“: ruhige Karte mit Hinweis und Hilfe-Adressen | nein | ja | ja | ja |
| Eintragen (Foto, Suche, Strichcode, Text, Favoriten) | ja | ja | ja | ja |
| Wochen-Abgleich: Waage und erfasste Tage (neutral) | ja | ja | ja | ja |
| Wochen-Abgleich: Vergleich mit dem Plan, Vorschlag „mehr“ oder „weniger“, Übernehmen | ja | **nein** | **nein** | **nein** |
| Ergebnis: „Teller aufwerten“ und Zunehm-Tipp | ja | ja (Zunehmen ist dort ärztlich begleitet gewollt) | **nein** | **nein** |
| Ergebnis: Feier „Ziel erreicht“ | ja | ja | **nein** | **nein** |
| Fortschritt, Einblicke: Energieverbrauch, Gewichtstrend, Durchschnitte (neutral) | ja | ja | ja | ja |
| Fortschritt, Einblicke: Energiebilanz („Überschuss“), Zielfortschritt, Ziellinie und Zielbereich | ja | **nein** | **nein** | **nein** |

Tests: `ProtectionTests` (`testProtectionCasesAndWhatMayAppear`, `testProtectionStaysAfterGoalChangeAndFollowsANewQuestionnaire`,
`testWeeklyCheckNeverSuggestsAGoalInProtectionCases`), `InsightsTests.testInsightsHideBalanceAndGoalProgressInProtectionCases`. Bildschirmfotos `3i-heute-schutz` und `5e-abgleich-schutz` (Fall Essstörung).

Dazu im selben Stand:

- G-12 Wochen-Abgleich: zwei getrennte Zeilen „Waage“ (zum Beispiel „+0,4 kg in 3 Wochen (6 Wiegungen)“, immer, sobald es eine
  Wiegung gibt) und „Essen“ („An 4 von 22 Tagen Mahlzeiten erfasst, Rest unbekannt“). Ein Tag mit einem Eintrag gilt nur als
  erfasst, nie als vollständig; kein Text schließt aus der Zahl der Tage auf „Ziel gegessen“. Ein Vorschlag sagt, dass er nur auf
  der Waage beruht. Tests `testWeeklyFactsShowScaleAndOnlyWhatIsLogged`, `testWeeklyCheckNeverConcludesTheGoalWasEatenFromTheDayCount`.
- G-13 Strichcode mit Menge: gebucht wird Menge / 100 × Wert je 100 (250 g eines Produkts mit 368 kcal je 100 g = 920 kcal), der
  Name trägt Menge und Einheit, die Mengen-Auswahl zeigt vor dem Eintragen genau, was gebucht wird. Getränke (Portion oder
  Packung in ml, cl oder l) zeigen „ml“; ohne Dichte gilt 1 ml = 1 g. Tests `testBarcodeBooksTheEatenAmountNotThe100GramValue`,
  `testDrinksShowMillilitres`. Offen: 5 echte Produkte und ein Nichttreffer am Gerät.

#### Pflichtpunkte G-16 bis G-23

Stand 30.11. (Gegenlesen „funktion-gainplate-1“, Rang 1 bis 8). Gebaut, Bau-Lauf und Prüfung am iPhone offen. Tests in
`Tests/DutiesTests.swift`. Bildschirmfotos `4f-gegessen-haelfte`, `3w-ideen-heute-nicht`, `5k-wiegungen`.

- **G-16 Rettungsweg** – gebaut. Beginnt eine Auswertung und kommt kein Ergebnis (Netzfehler, Zeitüberschreitung, Abbruch, „kein Essen erkannt“), öffnet sich nach dem Schließen sofort „Eintragen“ bei „Suchen“, mit der Uhrzeit des Versuchs und dem Knopf „Nur eine kcal-Zahl eintragen“. Nach einem gesehenen oder gespeicherten Ergebnis nie (kein Doppeleintrag). Ein Fehlversuch verbraucht keine Gratis-Schätzung: das zählt der Kern nur nach einem Ergebnis (`AccessGate.recordSuccessfulScan`), GainPlate zählt Fotos nicht selbst. Grenze: Das Foto selbst bleibt nicht im Entwurf, weil der Kern es bei einem Fehler nicht an die App gibt; erhalten bleibt die Uhrzeit. Tests `testFailedAnalysisKeepsTheTimeForTheRescuePath`, `testNoRescueAfterAResultOrASavedMeal`.
- **G-17 Gegessen statt serviert** – gebaut. Über „Eintragen“: „Wie viel hast du gegessen? Alles / Etwa die Hälfte / Menge ändern“. „Alles“ ist vorausgewählt (kein Extra-Tipp), „Etwa die Hälfte“ halbiert kcal, Eiweiß, Fett, Kohlenhydrate, Posten und rechnet die Spanne auf der gegessenen Menge (Faktoren unverändert), „Menge ändern“ rollt zum Portionsregler. Test `testHalfEatenScalesCaloriesProteinAndRange`.
- **G-18 Berichtigen, löschen, rückgängig** – gebaut. Nach dem Speichern eines Fotos (und nach „Eintragen“ im Blatt) und nach jedem Löschen im Tagebuch (Wischen, Menü, Zeitleiste, Einzelansicht) steht acht Sekunden „… eingetragen / gelöscht · Rückgängig“ über der Menüleiste. In der Einzelansicht neu „Menge berichtigen“ (½ ×, ¾ ×, 1½ ×, 2 ×) für alle Werte, Spanne und Posten; Werte von Hand ändern gab es schon. Tests `testSavedMealAmountCanBeCorrectedWithItsRange`, `testDeletedMealComesBackUnchanged`.
- **G-19 Ideen auf „Heute“** – gebaut. Höchstens zwei Ideen, zuerst eigene Speisen (Favoriten, „Oft gegessen“), dann die feste Liste. „Als gegessen eintragen“ und „Heute nichts vorschlagen“ gleich gewichtet nebeneinander; „Heute nichts“ gilt bis morgen. „Ideen pausieren“ jederzeit über „…“ auf der Karte, wieder einschalten im Profil („Essens-Ideen auf ‚Heute‘“). Schutzfälle unverändert: keine Idee, keine Restzahl. Tests `testAtMostTwoIdeasAndOwnFoodsFirst`, `testSkipTodayAndPauseHideIdeasAndProtectionAlwaysDoes`.
- **G-20 Vor dem Test sagen, was enthalten ist** – gebaut. Die Bezahlseite nennt die Zahl aus `Recipe.config.freeScans` (3 Schätzungen per Foto oder Text, insgesamt, nicht pro Monat), „im Test und mit Abo unbegrenzt“ und was ohne Abo frei bleibt (Suche, Strichcode, Etikett, eigene Zahlen, Tagebuch, Ziele, Fortschritt, Abgleich, Erinnerungen, Export, Löschen). Erste Abbuchung nennt der Kern. Offen: Ablauf mit abgelaufenem Testabo am iPhone. Test `testFreePhotoLimitIsReadFromTheConfig`.
- **G-21 Gewicht nachtragen und berichtigen** – gebaut. Nachtragen mit Datum gab es schon („Gewicht eintragen“, „Vergangenes Gewicht eintragen“). Neu „Alle Wiegungen“ im Fortschritt und auf der Seite Gewichtstrend: antippen berichtigt Wert und Datum, Wischen oder „Löschen“ entfernt eine Wiegung, „+“ trägt nach.
- **G-22** – nicht Teil dieses Bau-Laufs (kein Auftrag dazu).
- **G-23 Foto bis Tagebuch in höchstens drei Aktionen** – erfüllt, gezählt im Code: (1) Foto-Knopf in der Menüleiste, (2) Auslöser (GainPlate hat kein Zusatzfoto, der Kern wertet nach dem ersten Bild sofort aus), (3) „Eintragen“; das Ergebnis schließt sich danach selbst. Die eine Frage (Portion oder Fett) ist freiwillig, mit Antwort sind es vier. „Gegessen: Alles“ ist vorausgewählt und kostet keinen Tipp. Nur beim allerersten Foto kommen Zustimmung und die einmalige Erinnerungsfrage dazu. Kein Schritt war überflüssig; Messung der Dauer am ältesten iPhone fehlt weiter (G-A15).

#### Pflichtpunkte G-24 bis G-33 (Stand)

Nummern nach Fassung 1 der Vollvideo-Stellungnahme; in Fassung 2 heißen sie G-24 (Portion bestätigen), G-28, G-29, G-31, G-33.

- G-25 (Fassung 2: G-24/G-28): Auf „Heute“ und im Tagebuch steht neben dem Foto in der Menüleiste eine feste Zeile mit „Suchen“ und „Strichcode“ (mit Wort); sie öffnet das Blatt „Eintragen“ direkt bei Suche bzw. Kamera, im Tagebuch für den gewählten Tag. „Oft gegessen“, Favoriten, Verlauf und das „+“ an Treffern öffnen die Portion zum Bestätigen („Alles“, „Etwa die Hälfte“, „Menge ändern“), nie blind gebucht.
- G-26 (Fassung 2: G-28/G-29): Eigene Lebensmittel haben einen Strichcode; ein Scan sucht zuerst dort (auch ohne Netz), dann in Open Food Facts. Unbekannter Code: „Als eigenes Lebensmittel anlegen“ oder „Werte vom Etikett lesen“, der Code steht schon drin, eine Portion mit Namen („1 Riegel = 45 g“) wird gemerkt und danach als Knopf angeboten. Menge in Gramm in der Einzelansicht ändern rechnet kcal, Makros, Spannen, Zutaten und weitere Nährwerte neu.
- G-27 (Fassung 2: G-29): Einzelansicht mit Tag und Uhrzeit getrennt (bis jetzt, nie Zukunft) und Menge; im Auswahlmodus des Tagebuchs neben „Kopieren“ jetzt „Verschieben“ auf einen anderen Tag (Uhrzeiten wie im Original oder ab einer Uhrzeit). Gewicht nachtragen, ändern, löschen: Fortschritt › „Alle Wiegungen“ (zwei Tipps), dort „+“ mit Datum, Antippen zum Ändern, Wischen zum Löschen.
- G-29 (Fassung 2: G-32/G-33): Plan › „Halten und Sperre“: „Ziel sperren“ (Wochen-Abgleich ändert nie ein Ziel, sichtbar im Abgleich und im Verlauf), „Ab jetzt halten“ (Ziel beim geschätzten Verbrauch, Abgleich misst gegen 0 kg je Woche, „Weiter zunehmen“ kehrt zurück; im Schutzfall nicht angeboten), Pause wie bisher. Trainingstag-Zuschlag (oben drauf, Standard) und Umverteilung der Woche sind zwei Regler und schließen sich aus: Einschalten des einen schaltet den anderen mit Hinweis aus; ein Trainingstag nimmt beim Zunehmen keinem anderen Tag etwas weg.
- G-30 (Fassung 2: G-31): Weitere Nährwerte gehen nirgends mehr verloren (Rückgängig nach Löschen, Teller, Teile, Menge ändern, Portion bestätigen); in der Übersicht stehen „nicht bekannt“, „0 g“ und „Kein Richtwert“ getrennt, die Einzelansicht nennt, wie viele Werte unbekannt (nicht 0) sind.

Nummern nach Fassung 2 der Stellungnahme (in Klammern die Nummer aus Fassung 1). Gebaut und per Test beschrieben; Bau-Lauf in der CI und Beweis am Gerät offen.

- **G-24 Buchungsregel (G-24):** Genau eine Buchung je Absicht: `BookingGuard` lehnt Doppeltipps (1 s) ab; Foto, „Erneut versuchen“, spätes Ergebnis und „Ohne Foto eintragen“ teilen den Schlüssel des Entwurfs (`ScanDraft.bookingKey`). Ein leerer Teller bucht nichts. Tests `BookingRuleTests`: Berichtigen und Löschen wirken auf Tag, Woche, Export (Zeilen und Tagessumme) und Widget.
- **G-30 Sicherung (G-28):** Profil, Abschnitt „Sicherung“: „Sicherung erstellen“ (Passwort, PBKDF2-SHA256 mit 310 000 Runden und zufälligem Salz, AES-GCM, Kopf `GPBACKUP` mit Fassung) und „Sicherung einlesen“ (prüfen, Inhalt nennen, Rückfrage „Alles ersetzen“). Enthält alle zehn Arten aus `GainPlateStore.modelTypes`, Fortschrittsfotos samt Datei und alle „gain.“-Einstellungen; Inhalt mit Fassungsnummer und Migration (`BackupMigration`). Falsches Passwort, fremde, abgeschnittene oder neuere Datei ändern nichts. Getrennt vom CSV-Export; „Käufe wiederherstellen“ steht ausdrücklich nicht für Daten. Tests `BackupTests` (auch: jedes gespeicherte Feld jeder Art ist in der Sicherung). Bild 9f.
- **G-32 Schutz mit Vorrangregel (G-31):** `CareStatus` hält Schutzfall, Pause, wenig Appetit und Zielsperre gleichzeitig; jede Regel nimmt die strengere Antwort (`CareRules`). Widget, Uhr, Siri („Wie steht mein Tag?“), Mitteilungen, Abzeichen, Serien (auch im Fortschritt) und Schnellaktionen fragen dieselbe Stelle. Der Widget-Merker wird bei jeder Änderung neu geschrieben, das lädt die Widgets sofort neu. Tests `CareStateTests` (alle 16 Verbindungen, jede Fläche im Schutzfall).
- **G-26/G-34 Datenwege, Kauf und Hilfe (G-32):** Ein Wortlaut aus der Vertiefung („Dein Tagebuch wird auf diesem iPhone geführt. Tellerfotos und Beschreibungen werden nur zur externen Auswertung gesendet, wenn du diesen Weg wählst und der Übertragung zugestimmt hast.“) vor dem ersten Foto, an der Kamera, im Fragebogen und in der Hilfe; pauschale „bleibt auf dem iPhone“-Sätze ersetzt. Bezahlseite nennt Kontingent, Test, erste Abbuchung und was nach Ablauf bleibt (lesen, Export, Sicherung, Löschen); neuer Hilfe-Artikel „Test, Gratis-Fotos und Abo“. Summen nennen ihre Datengrundlage (`NutrientTotal.basisText`). Bild 9g.

#### Pause 01.12.2026 00:26 UTC bis Mi 02.12. 10:00 UTC (Niels)
Stand rszyxa: Navigationskarte 4.1 F1–F9, Bezahlmodell (14 Tage Test, Foto nur Test/Premium, ~15/Tag), Entscheidungen 30.11. (Trainingstag-Zuschlag, Datenschutz-Satz, Streich-Kandidaten, Kurz definieren), gainplate@6 (eine Rückfrage, Eiweiß-Stufe). Letzter grüner Übersetzungsstand dd9f2aa6 (Tests liefen), danach gp-est6 gemischt, noch nicht gebaut.
Offen nach der Pause: G-15 Lauf c auswerten (Rückfrage nur wo sie hilft, „Menge bitte bestätigen“, Wege zur Genauigkeit sichtbar), freeScans 0 sobald Kern-Stand 24c0a9bf in hebc7k, Bildschirmfotos der fünf Aufgaben an den Prüfer, F10 (Wasser, Schritte, Widgets, Siri), Etappe 2 Design.

#### Abgleich mit der Cal-AI-Aufnahme (4.12.2026, Stichprobe, kein Messwert)
Quelle: /mnt/project-files/gainplate/calai-video-auswertung.md, Abschnitt 7 (15 von 53 Bögen, nur Bildmitte sichtbar).

| Vorschlag | Stand bei GainPlate | Entscheidung |
|---|---|---|
| Tempo-Schieber zeigt sofort Zieldatum und kcal | Plan zeigt Tagesziel mit „ca.“, Zieldatum nur als Monat | bleibt so; kein Datum als Versprechen |
| Eigene Vorschau vor der Mitteilungs-Frage | Erinnerungen fragen erst beim Einschalten | nach dem Start prüfen (Kern-Baustein, nicht in diesem Strang) |
| Ladeseite mit abgehakter Liste | Analyse-Moment aus dem Kern, ohne künstliches Warten | bleibt so |
| Englische Reste in der deutschen App | GainPlate durchgehend DE/EN, Prüfung `check_strings.py` | Vorteil, schon erledigt |
| 3 Tage Probe, 34,99 € im Jahr, 9,99 € im Monat | 14 Tage Test, 29,99 € im Jahr, 8,99 € im Monat (Entscheidung Niels 6.12. 15:56 UTC; Regel: mindestens 10 % unter Cal AI, Endung ,99) | Umsetzung erst mit dem Bezahlseiten-Block ab 12.12.; Beleg Cal AI: Niels' Aufnahme (Inventar Nr. 35/36, „34,99 € billed annually“, „save 71 %“ ⇒ Monat 9,99 €) |
| Tracking und Werbepartner | Daten nur auf dem iPhone, kein Tracking (PrivacyInfo) | Satz „Kein Tracking, keine Werbung“ auf der Bezahlseite erst nach 11.12. (Bezahlseite bis dahin unverändert) |
| Tagesscore, Serien, Abzeichen | Serien und Abzeichen aus dem Kern, im Schutzfall aus | kein Tagesscore (wertet Essen, passt nicht zu „ohne Druck“) |
| Quellen-Seite | Über › Quellen mit Nachweis je Zahl (Nr. 38) | schon erledigt |
| Wochen-Energiebilanz | Wochen-Abgleich vorhanden; Energiebilanz-Ansicht fehlt (Zeile „Einblicke“ oben) | erstes Update, mit Kalender-Ansicht |
