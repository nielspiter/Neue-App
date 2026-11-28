# Soll-Konzept: GainPlate

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: **57,9 von 100** (Grundniveau 70 nicht erreicht, 6 Sperrpunkte nicht voll erfüllt)

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · Messlatte 2.0 · Stand: Sammelzweig `fcac965` · Bildschirmfotos in `docs/screenshots`

Art der Prüfung: Kurzprüfung. Geprüft wurden alle Bildschirmfotos, die Texte, das Rezept und die gesendeten Angaben. Die
Stände der einzelnen Punkte stammen aus der Bewertung unten; „erfüllt“ blieb nur stehen, wo ein Foto oder ein Test es
zeigt. Nur Code zählt als „teilweise“, eine nachweislich falsche Aussage als „offen“. Nur diese Zahl zählt für die Übersicht.

**Geprüfte Punktzahl: 51,2 von 100** (bisher: 57,9) · Teil A 20,0 (21 von 42) · Teil B 10,0 (übernommen/angepasst) · Eigenes Soll 21,2 (17 von 32)

Nicht voll erfüllte Sperrpunkte: A1, A3, A4, A12, A19, A20, A21. Bezahlseite ist im Foto ohne Preis, deshalb sind A3 und A4 nicht belegbar.

**Die drei wichtigsten Mängel**
1. Ergebnis zeigt eine einzelne Zahl „649 kcal“ ohne Spanne (Foto). A7 offen. Das ist Beschwerde Nummer eins der Branche.
2. Versprechen: „Mit diesem Plan erreichst du 74,0 kg etwa am 6. Mai 2027“ und Bezahlseite „Erreiche 74,0 kg bis 6. Mai“ (A12, B1.4).
3. „Deine Daten bleiben auf deinem iPhone“ in der Begrüßung (Foto), A17 offen; Bezahlseite direkt nach dem Fragebogen, Wochenabo, 3 Tage Testphase.


Quelle der Marktdaten: `docs/branche/01-essen-ziele.md`, Abschnitt „GainPlate“ und „Gruppenübergreifende Lehren“.

Hinweis zum Ist-Stand: Bewertet wurden Code und die neun Bildschirmfotos `docs/screenshots/GainPlate-*.jpg`.
Die Fotos zeigen ein Beispiel-Ergebnis („Die echte Auswertung ist noch nicht eingerichtet“). Die echte KI-Qualität
(Teststufe 2) und der Rundgang-Roboter (Teststufe 1) sind für diese App noch nicht gelaufen. Für GainPlate gibt es
keine `APP.md`.

## Funktionsvergleich (Stand 2026-11-28)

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

## 1. Für wen und wofür (ein Satz)

Für Erwachsene, die zunehmen oder Muskeln aufbauen wollen und zu wenig essen: Essen fotografieren, sofort sehen,
wie viel Kalorien und Eiweiß heute noch fehlen und womit man die Lücke am leichtesten füllt.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Cal AI | Foto in wenigen Sekunden, aufgeräumte Oberfläche, Serien; 4,8 Sterne bei 377.000 Bewertungen (US) | Auf Abnehmen ausgerichtet; falsche Werte bei gemischten Gerichten; Bezahlschranke nach dem Fragebogen; Abo-Ärger; Datenleck. Geschriebene Bewertungen im Oktober nur 2,94 |
| MacroFactor (vorläufig, im Marktbericht nicht geprüft) | Gilt als Werkzeug für ernsthafte Sportler mit anpassendem Kalorienziel | Kein „Foto und fertig“; teuer, keine Gratis-Stufe (nicht belegt) |
| MyFitnessPal | Riesige Datenbank, einfaches Eintragen | Barcode-Scanner jetzt bezahlt, Werbung, Serien-Popups; geschriebene Bewertungen 3,04 |

Die kleinen Zunehm-Apps (Vulk, The Weight Gain App, Bulk AI) treffen die Zielgruppe, sind aber im Marktbericht
nicht geprüft (nur als Suchtreffer gesehen). Größte Lücke laut Bericht: eine Foto-App, die vom ersten Bildschirm an
„mehr essen“ denkt.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Foto ergibt in wenigen Sekunden Kalorien und Eiweiß | Echtes Testfoto liefert ein echtes Ergebnis; Zeit wird gemessen | **teilweise.** Ablauf ist da (`Views/MealResultView.swift`), aber das Foto `GainPlate-4-ergebnis.jpg` zeigt nur ein Beispiel; Tempo nicht gemessen |
| P2 | Ergebnis mit einem Tipp korrigierbar: Portion, Öl oder Soße, einzelne Posten | Ergebnis-Seite hat Regler für Portion, eine Frage nach Fett und änderbare Posten | **teilweise.** Portion-Regler und Name änderbar; keine Fett-Frage, Posten nicht änderbar (`MealResultView.swift`) |
| P3 | Tagesziel als Überschuss, Wortwahl „noch offen“ statt „übrig“ | Startseite zeigt Ziel über dem Bedarf und spricht von „fehlt noch“ | **teilweise.** Ziel mit Überschuss (`Plan.swift`), Karte „Noch 1.340 kcal bis zum Ziel“; im Ring steht aber „kcal übrig“ (`GainPlate-3-start.jpg`), das ist Abnehm-Sprache |
| P4 | Verlauf, Gewichtskurve und Serie | Fotos Tagebuch und Fortschritt | **erfüllt.** `GainPlate-4-verlauf.jpg`, `GainPlate-5-fortschritt.jpg` |
| P5 | Ausweg ohne Foto: Barcode oder Texteingabe | Eintrag ohne Kamera möglich, auch für verpackte Produkte | **teilweise.** „Schnell eintragen“ mit vier Vorlagen und eigener Zahl (`Views/DiaryView.swift`); kein Barcode, keine Text-Auswertung |
| P6 | Erster Scan mit Ergebnis vor der Bezahlseite | Rundgang: vom Start bis zum Ergebnis erscheint keine Bezahlseite | **teilweise.** 3 Gratis-Fotos (`Recipe.swift`), aber die Bezahlseite kommt direkt nach dem Plan, vor dem ersten Foto (Einstieg „Plan, dann Bezahlseite“); sie lässt sich schließen |
| P7 | Schutz: ab 18, Hinweis bei niedrigem Gewicht oder Essstörung | Alterstor im Fragebogen, Hilfe-Karte, kein Zielgewicht über gesundem Bereich | **erfüllt.** `Recipe.swift` (18+, Frage zur Essstörung), `Plan.swift` (Deckel bei BMI 27, Hinweis unter BMI 17,5), `Views/PlanRevealView.swift` (Hilfe-Karte) |

## 4. Vorsprung (zwei bis vier Punkte, sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Vorschläge zum Auffüllen der Lücke mit Zahlen („leichte 500 kcal: Shake, Nüsse, Öl dazu“) | Startseite zeigt zur offenen Menge zwei bis drei passende Vorschläge mit Kalorien | **teilweise.** KI-Tipp je Mahlzeit und feste Vorlagen beim Schnell-Eintrag; die Startseite sagt nur „Fotografiere deine nächste Mahlzeit“ (`GainPlate-3-start.jpg`) |
| V2 | Ehrliche Spanne („650 bis 800 kcal“) und die Frage „War Öl oder Butter dabei?“ | Ergebnis-Foto zeigt Spanne und Fett-Frage | **offen.** Eine einzelne Zahl „649 kcal“ (`GainPlate-4-ergebnis.jpg`) |
| V3 | Gleiches Foto, gleiches Ergebnis; gleiche Mahlzeit wird wiedererkannt | Testfoto zweimal auswerten, Abweichung messen | **teilweise.** Gespeicherte Mahlzeiten bleiben unverändert; neue Auswertung desselben Fotos ist nicht abgesichert und nicht gemessen |
| V4 | „Daten nur auf dem iPhone“ klar gesagt und Preis vor dem Fragebogen-Ende sichtbar | Fragebogen-Foto zeigt beide Aussagen | **teilweise.** Datensatz steht auf der ersten Seite (`GainPlate-1-fragebogen.jpg`); ein Preis wird nirgends vor der Bezahlseite genannt |

## 5. Vermeiden (bekannte Fehler der Nische)

„Erfüllt“ heißt hier: Der Fehler wird vermieden.

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Scheingenauigkeit (Nachkommastellen, aufs Kalorien genaue Zahl) | Keine Zahl wirkt genauer, als ein Foto sein kann | **teilweise.** Keine Nachkommastellen bei Kalorien, aber „649 kcal“ und im Plan „74,0 kg etwa am 6. Mai 2027“ (`GainPlate-2-plan.jpg`) |
| F2 | Wochenpreis groß, Jahresbetrag klein; zweites Angebot nach „Nein“ | Foto der Bezahlseite mit Preisen; Rundgang nach Schließen | **teilweise.** Im Code ist der echte Betrag fett und das Jahresabo vorausgewählt (`PaywallView.swift`); das Foto `GainPlate-7-bezahlseite.jpg` zeigt aber keine Preise, also nicht belegt |
| F3 | Fragebogen ohne Zwischenspeichern; Hängen nach dem Kauf | App mitten im Fragebogen beenden und neu öffnen; Kauf im Test | **teilweise.** Antworten werden erst am Ende gespeichert (Kern, `CoreServices.swift`); nach dem Kauf schließt die Bezahlseite von selbst (Code), nicht getestet |
| F4 | Abnehm-Wortwahl und Warnfarben bei „zu viel“ | Texte und Farben der Startseite | **teilweise.** Keine Warnfarben; „kcal übrig“ im Ring |
| F5 | Schutz vergessen (Alter, Essstörung) | Siehe P7 | **erfüllt.** |

## 6. Punktzahl

Rechenweg wie in `docs/MESSLATTE.md`: erfüllt 2, teilweise 1, offen oder nicht prüfbar 0; je Teil auf seine Höchstpunktzahl umgerechnet.

- Allgemeine Messlatte (Teil A, 40 Punkte): **22,9** (24 von 42 Rohpunkten)
- Nische (Teil B1, 20 Punkte): **12,5**
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **22,5** (18 von 32 Rohpunkten)
- **Summe: 57,9**
- Offene Pflichtpunkte (Sperrpunkte, nicht voll erfüllt): **A1, A3, A4, A12, A19 (teilweise), A21 (offen)**

### Teil A im Einzelnen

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

### Teil B1 im Einzelnen (je 5 Punkte)

| Punkt | Stand | Beleg |
| --- | --- | --- |
| 1 Nach verstecktem Fett fragen, Portion anpassbar | teilweise | Portion ja, Fett-Frage nein |
| 2 Gemischte Gerichte unsicherer kennzeichnen | teilweise | Allgemeine Sicherheitsstufe; keine Regel für gemischte Gerichte in der KI-Anweisung |
| 3 Schnelles Nachtragen ohne Foto | teilweise | Schnell-Eintrag ja; „gleiche Mahlzeit noch einmal“ fehlt |
| 4 Essstörungs-Hilfe, keine Abnehm-Versprechen, Ziel klar | erfüllt | `Recipe.swift`, `gainplate.ts` (keine Einschränkungs-Tipps) |

## Nächste Runde: die 5 wirksamsten Änderungen

**In der App**
1. Einstieg umstellen: erst Plan, dann direkt das erste Foto, Bezahlseite erst nach den Gratis-Fotos (löst A1 und P6).
2. Ergebnis als Spanne zeigen, danach fragen „War Öl, Butter oder Soße dabei?“ und einzelne Posten änderbar machen (A7, A11, A12, B1.1, V2).
3. Sprache und Startseite auf Zunehmen drehen: „noch offen“ statt „übrig“, dazu zwei bis drei Auffüll-Vorschläge mit Kalorien aus einer festen Liste auf dem Gerät; „gleiche Mahlzeit noch einmal“ im Tagebuch (P3, V1, B1.3). Die ungenutzte Appetit-Frage dafür verwenden oder streichen (A18).

**Wunsch an den Kern**
4. Zustimmungs-Seite vor dem ersten Foto mit Namen des KI-Dienstes (A21, Sperrpunkt für alle Apps).
5. Bezahlseite und Profil: Preis schon am Ende des Fragebogens, Abbuchungstag als Datum, Kauf-Knopf mit Preis, „So kündigst du“ im Profil auch ohne Abo; dazu Bildschirmfotos mit geladenen Test-Preisen, damit A3 und A4 belegbar werden.

## 7. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 (erste Messung) | 2026-11-28 | 57,9 | Ausgangsstand, noch nichts geändert |
