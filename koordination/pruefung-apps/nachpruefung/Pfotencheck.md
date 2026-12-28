# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Stand `6876676ae395d1ade700256d4b235c7c2bc8505c` (Zweig `claude/pruefung-pfotencheck`). Nur Funktion, keine Design-Noten. **Es gibt keinen Prüflauf zu diesem Zweig** (alle letzten Commits mit `[skip ci]`; „62 Tests grün“ steht nur in einer Commit-Nachricht, ein Lauf dazu ist nicht zu finden). Ältere Aufgaben zur Funktion gibt es nicht, nur `design/Pfotencheck.md`. Pfade ohne Ordner liegen unter `Apps/Pfotencheck/Sources/` oder `Sources/Views/`.

**Urteil: nicht bestanden.** Kein schwerer Mangel belegt, sieben mittlere (N1 bis N7). Der Kern hält: Ein angekreuztes Warnzeichen ergibt immer „sofort“, und die Regeln am Gerät machen nie harmloser. Lücken hat alles, was nicht angekreuzt wird: eingetippte Notfälle, unsichere Auswertung, Monatsblick, Gift-Suche.

**Wie geprüft:** Quelltext, Texte und Tests gelesen. Unter Linux die echten Dateien Triage, FoodSafety, Models, NextStep, Spots und die Planung der Erinnerungen übersetzt (Datenablage und Oberfläche entfernt). Die Fallliste (24 Beschwerden, 99 Futter- und Gift-Eingaben) wurde vor dem Rechnen geschrieben, aber nach dem Lesen des Codes. Oberfläche, PDF und Mitteilungen nur gelesen. **KI ungeprüft.**

## 1. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Angekreuztes Warnzeichen immer „sofort“ | **bestanden** | alle Zeichen × 6 Tierarten × 3 Alter × 5 KI-Antworten × 3 Fotoqualitäten: 0 Abweichungen. Notfall-Seite kommt vor Foto und Bezahlseite, das Foto ist dann frei |
| Regeln am Gerät senken nie | **bestanden** | alle Kombinationen gerechnet: 0 |
| Liste deckt die Notfälle | **weitgehend** | Atemnot, Vergiftung, Krampf, kein Urin, Kaninchen frisst nicht, Auge, Blutung, Hitze: ja. Aufgeblähter Bauch nur beim Hund (K1) |
| Notfall nur eingetippt | **nicht bestanden** | N2 |
| Unsicher heißt nie „harmlos“ | **nicht bestanden** | N3, N4. Unscharfes Foto („poor“) wird richtig mindestens „bald“ |
| Keine Diagnose, keine Dosis | **bestanden im Text** | Verbote in `pethealth.ts`, `petfood.ts`; „Möglichkeiten, keine Diagnose“. Kein Netz am Gerät, falls die KI sich nicht daran hält (K2) |
| Warnung vor Menschen-Medikamenten | **bestanden** | `toxin.painkiller.why`, `emergency.way.3`, 8 Sprachen. Handelsnamen fehlen (N6) |
| Gift-Liste je Tierart | **halb** | Schokolade, Lilien (Katze), Xylit, Trauben, Zwiebel vorhanden, Quellen genannt (ASPCA, AVMA; beide Seiten von hier aus nicht erreichbar, also nicht nachgelesen). 69 von 99 Eingaben wie erwartet (N6) |
| Notdienst- und Giftnummern je Land | **fehlt** | nur Suche in Apple Karten und eigene Praxis-Nummer. Nichts Falsches versprochen, siehe B1 |
| Bau ohne KI-Adresse | **nicht bestanden** | N1 |
| Eingetippter Text erreicht die KI | **bestanden**, Rest K3 | Notiz, Vorerkrankungen, Futter-Text stehen in der Anfrage (Rezepte ausgeführt) |
| Mehrere Tiere, Akte | **bestanden** | 3000 Zufallsabläufe mit zwei Tieren: kein Check verloren oder beim falschen Tier, „heute“ und „sofort“ bleiben der nächste Schritt, bis man beim Tierarzt war |
| Zeitzonen | **bestanden** | 20.000 Kontrolltermine in 5 Zonen: immer der richtige Kalendertag, 18 Uhr |
| Erinnerungen | **nicht bestanden** | N5 |
| Gewicht, Impfungen, Wurmkur, Termine | **halb** | Gewicht nur im Monatsblick und ohne Verlauf (N4); Vorsorge ist ein einziges Datum. Impfungen, Wurmkur und Termine gibt es nicht (B2) |
| Löschen | **bestanden**, Reste K4, K5 | Tier löschen nimmt alle Checks und Erinnerungen mit |
| PDF und Text für die Praxis | **bestanden im Code** | Antworten, Warnzeichen, Notiz, Gewicht, Monatsblick enthalten, 8 Sprachen ohne rohe Schlüssel |
| Verstorbenes Tier | **fehlt** | N7 |
| C617.1 und Geräte-Kennung | **nicht bestanden** | K6 |
| 8 Sprachen | **bestanden** | `check_strings.py`: „Übersetzungen OK“; 498 Texte je Sprache, gleiche Schlüssel; Kamera-Hinweis in allen 8 |

## 2. Mittlere Mängel

**N1 · Bau ohne KI-Adresse gibt ein Beispiel als eigenes Ergebnis aus.** Häufig: jeder Bau ohne Adresse, auch die Test-Apps (`testapps-bauen.yml` lässt sie leer). Für den Laden wird die Adresse eingesetzt, fehlt sie, gibt es nur eine Warnung.
- Ablauf: Auge fotografieren, Ergebnis „In den nächsten Tagen zum Tierarzt, Gerötete Haut zwischen den Ballen“. Der Satz „Beispiel-Ergebnis“ steht klein ganz unten (CheckResultView:331). Es wird in der Akte gesichert (:49, :357) und verbraucht eine Gratis-Prüfung (ScanFlow:678). Futter-Foto: immer „Haferkekse mit Rosinen“ (FoodCheckView:94).
- Lösung: Ohne Adresse nichts auswerten, „Zurzeit nicht möglich, es wurde nichts verschickt“, nichts sichern, nichts zählen, bei Futter den eingetippten Text stehen lassen. Beispiele nur für Bildschirmfotos.
- Test: leere Adresse, eigenes Foto: kein Eintrag, Zähler unverändert, kein Text aus `DemoCheck.json`.

**N2 · Eingetippter Notfall wird am Gerät nicht erkannt.** Gelegentlich: Jemand überliest die Liste, tippt „Nichts davon“ und schreibt es erst bei „Was ist dir aufgefallen?“.
- Ursache: Die Notiz geht nur an die KI, `Triage.floor` (:53) kennt sie nicht. Von den 21 eingetippten Notfällen der Liste kann deshalb keiner am Gerät anschlagen.
- Sicherer Fehlweg: „hat Rattengift gefressen“ schreiben und die Packung fotografieren. Ist kein Tier im Bild, verlangt die Anweisung selbst die Stufe „watch“ (`pethealth.ts:57`). Die App zeigt dann „Kein Tier erkannt. Neues Foto machen“ ohne Notfallknopf (CheckResultView:52).
- Lösung: Notiz vor dem Senden am Gerät prüfen (Wortliste je Zeichen in 8 Sprachen, dazu die Gift-Liste). Bei Treffer Notfall-Seite zeigen und Stufe „sofort“ setzen; im Zweifel nachfragen, Verneinungen beachten („kein Durchfall“). Anweisung: Notfall in der Notiz gilt auch ohne Tier im Bild. „Kein Tier erkannt“ immer mit Weg zum Notfall.
- Test: die 21 Notfälle ergeben „sofort“, die 3 harmlosen nicht; Antwort ohne Tier plus Gift-Notiz zeigt die Notfallknöpfe.

**N3 · Unsichere Auswertung bleibt „Weiter beobachten“.** Häufig: halb scharfe Fotos und Fell über der Stelle.
- Ablauf: Meldet die KI „watch“ mit Sicherheit „low“ oder Foto „limited“, steht grün „Weiter beobachten … kein Warnzeichen zu sehen“, daneben „schwer zu beurteilen“. `finalUrgency` (:67) hebt nur „poor“ an.
- Lösung: Bei „low“ mindestens „bald“ oder ehrlich „Nicht zu beurteilen, neues Foto oder Praxis fragen“. Bei „limited“ den Satz „kein Warnzeichen“ weglassen. Test: alle neun Paare aus Qualität und Sicherheit.

**N4 · Monatsblick sagt „Nichts Auffälliges“, obwohl etwas auffällt.** Alltag, jeden Monat.
- Gerechnet: Katze, 7 % leichter je Monat, von 5,00 auf 3,23 kg in sechs Monaten: jedes Mal „Nichts Auffälliges“. Verglichen wird nur mit dem letzten Wiegen, Schwelle 10 % (Models:234). Der Bildschirm verspricht das Gegenteil: „So fällt auf, was sich über Wochen langsam ändert.“
- Ebenso: „Appetit: Weniger“ oder „Ruhiger“ einmal angegeben ergibt „Nichts Auffälliges“ (ein Test schreibt das fest); „Trinkt weniger“ wird nie gemeldet.
- Lösung: Gewicht auch mit dem höchsten Wert der letzten 6 bis 12 Monate vergleichen, Schwelle fachlich klären (genannt werden 5 bis 10 %). Jede Abweichung benennen: „Frisst weniger als sonst. Hält es an oder frisst es gar nicht, ruf die Praxis an.“ Test: diese Reihe und die drei Einzelantworten.

**N5 · Eingeschaltete Erinnerungen kommen oft nie.** Alltag.
- Gerechnet mit beiden Schaltern an: Tier vor mehr als 7 Tagen angelegt und noch kein Monatsblick: keine Mitteilung. Letzter Blick 40 Tage her: keine. Vorsorge vor 15 Monaten (Antwort „Vor mehr als einem Jahr“): keine. Vorsorge unbekannt: keine. `plan` (:35) nimmt nur künftige Termine, Überfälliges fällt weg; wer eine Mitteilung übergeht, bekommt keine weitere. Der Fußtext verspricht „Mitteilungen, wenn etwas ansteht“.
- Lösung: Überfälliges auf den nächsten Tag legen und in Abständen wiederholen; bei unbekannter Vorsorge beim Einschalten nach dem Datum fragen. Test: diese vier Fälle ergeben je mindestens eine Mitteilung.

**N6 · Gift-Suche kennt alltägliche Namen nicht.** Häufig. 29 von 85 giftigen Eingaben ohne Treffer, dann steht „Steht nicht auf der Gift-Liste. Das heißt nicht, dass es unbedenklich ist“. Mit „schon gefressen“ kommt „Frag vorsichtshalber die Praxis“ mit Anrufknöpfen statt „Ruf jetzt an“.
- Stoff steht auf der Liste, Name fehlt: Ibu 600, ASS 100, Nurofen, Voltaren, Advil, Tylenol, Efferalgan, Moment, Ben-u-ron, Apap, Rattenköder, Mäuseköder, rat bait, Kühlerflüssigkeit, Schoki, Nutella, Brownie, Studentenfutter, Snus.
- Stoff fehlt ganz: Permethrin und Hunde-Spot-on bei Katzen (lebensgefährlich, [PDSA](https://www.pdsa.org.uk/pet-help-and-advice/pet-health-hub/conditions/permethrin-toxicity-in-cats)), Cannabis, Teebaumöl, Maiglöckchen, Oleander, Eibe; „zuckerfreier Kaugummi“ sollte nach Xylit fragen lassen.
- Lösung: Namen je Sprache und Land ergänzen, Permethrin zuerst; Quelle je Stoff. Ohne Treffer und „schon gefressen“ bei Medikament, Köder oder Pflanze: „Ruf jetzt an“. Test: die Fallliste.

**N7 · Verstorbenes Tier.** Trifft jeden Halter irgendwann. Es gibt nur „Tier und Akte löschen“, damit gehen alle Fotos verloren. Sonst kommen weiter „Bello: Die Vorsorge ist fällig“ und die drei Fragen zum Appetit.
- Lösung: „Ist gestorben“ im Profil: Akte bleibt lesbar, keine Erinnerung, keine Vorschläge, nicht mehr vorausgewählt, umkehrbar. Test: Planung ohne dieses Tier, Checks noch da.

## 3. Kleine Mängel

| Nr. | Mangel | Lösung |
|---|---|---|
| K1 | „Dicker, harter Bauch“ fehlt bei Kaninchen, Kleintier und Katze; beim Kaninchen ist das ein Notfall ([PetMD](https://www.petmd.com/rabbit/conditions/digestive/bloat-in-rabbits)). Meist fängt „Frisst seit Stunden nichts“ es ab. Es fehlt auch Blut in Urin, Kot oder Erbrochenem | ergänzen; `testSpeciesSpecificRedFlags` schreibt „Katze ohne Bauch“ fest |
| K2 | Nennt die KI trotz Verbot ein Mittel oder eine Dosis, zeigt die App es ungefiltert (kein `finalize` in beiden Rezepten) | Mengenangaben wie „mg“ und bekannte Wirkstoffe im Dienst verwerfen |
| K3 | Notizen über 300 Zeichen kürzt der Dienst still (`index.ts`, `MAX_CONTEXT_VALUE`), das Ende fehlt | im Feld begrenzen und zeigen |
| K4 | Kontrollfoto gelöscht (z. B. verwackelt): Die frühere Empfehlung „bald zum Tierarzt“ bleibt erledigt (HistoryView:760; gerechnet) | beim Löschen den früheren Check wieder öffnen |
| K5 | Nach dem Löschen eines Tiers bleiben PDF im Zwischenordner und KI-Antwort bis 14 Tage auf dem iPhone. Datenschutzseite: „Das Löschen der App entfernt sie ebenfalls“; Einträge im Schlüsselbund bleiben laut Code auch nach Neuinstallation | beides löschen, Satz berichtigen |
| K6 | **Vor dem Hochladen Pflicht:** `PrivacyInfo.xcprivacy` ohne **C617.1** (ResultCache:40-41, 62-65) und ohne **Geräte-Kennung** (AnalysisClient:136). Das Datenblatt nennt die Kennung | beides eintragen, Test auf die Datei |
| K7 | „Gartenschlauch“ gilt als Lauch (Ausnahme prüft nur den Wortanfang, FoodSafety:79) | Ausnahme auch im Wortinnern |
| K8 | Profil öffnen und sichern rundet das Gewicht: 12,34 wird 12,3 kg | nur bei Änderung schreiben |

## 4. Bauaufgaben, keine Fehler

- **B1:** Tierärztlicher Notdienst und Giftnotruf je Land (mindestens DE, AT, CH, FR, ES, IT, PT, NL, PL, GB), jede Nummer mit amtlicher Quelle, Datum und Kostenhinweis; ohne Beleg keine Nummer. Heute braucht der Hauptknopf ohne hinterlegte Praxis ein Netz.
- **B2:** Impfungen, Wurmkur und Termine je Tier mit Datum und Erinnerung; Gewicht als Verlauf.
- **B3:** Warnzeichen und Gift-Liste tierärztlich durchsehen lassen (braucht Inhaber, steht schon in `APP.md`).

## 5. Verlorene Funktionen und Tests

- **Verlorene Funktionen:** keine gefunden.
- **Tests abgeschwächt? Nein.** 16 (28.11.) → 72 Tests. Zwei Namen entfallen: `testPlanSteps` (Schrittliste gibt es nicht mehr) und `testDemoFoodDecodes` (jetzt für alle Sprachen in `testDemoFilesDecodeInAllLanguages`).
- **Lücken:** kein Test für Bau ohne Adresse, eingetippte Notfälle, geringe Sicherheit, langsamen Gewichtsverlust, überfällige Erinnerungen. Für `pethealth` gibt es keinen Test im Vermittlungsdienst. Die Tests des Dienstes liefen hier nicht (Abhängigkeiten nicht installiert).

## 6. Nicht prüfbar

- **Mac:** ob App und 72 Tests am heutigen Stand laufen; PDF, Mitteilungen, Kauf.
- **Wartet auf Fotos:** Ergebnis, Notfall-Seite, Monatsblick und PDF in 8 Sprachen.
- **KI:** ob Notfall-Fotos und Notizen wirklich „sofort“ ergeben (Freigabetest in `SOLL.md`).
- **iPhone:** Anruf und Kartensuche in den Ländern, Erkennung der Körperpunkte.
