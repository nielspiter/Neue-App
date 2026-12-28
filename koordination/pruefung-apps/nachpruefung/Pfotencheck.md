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

# 28.12., Funktion nach Lauf 1

**Stand:** `de3a4dfb9f603f588c551520e32c3c7f65b25ba1` gegen `6876676ae395d1ade700256d4b235c7c2bc8505c`. Prüfer hat nichts gebaut.
**Urteil: noch nicht bestanden.** Kein schwerer Mangel, 4 mittlere, 7 kleine. Keine Funktion verloren.

## Wie geprüft
- Eigene Liste mit 200 Eingaben, geschrieben vor dem Lesen von Wortliste und Bauer-Bericht (67 Notfälle, 33 Gifte, 60 harmlose Notizen, 40 harmlose Lebensmittel; Schwerpunkt Deutsch). Danach, mit Kenntnis der Regeln, eine zweite Liste mit Fallen (25 Notfälle mit Verneinung im selben Satz, 31 harmlose, 60 Lebensmittel).
- Regeln unter Linux übersetzt und gerechnet; Tests des Vermittlungsdienstes 165 von 165; `check_strings.py` „Übersetzungen OK“, 586 Texte je Sprache.
- Neue Ansichten nur gelesen: kein Typfehler gefunden. **Übersetzen kann sie nur der Mac.**

## Ergebnis der eigenen Listen
| Liste | Ergebnis |
|---|---|
| 67 Notfall-Notizen | 50 Alarm, 5 Nachfrage, **12 nichts** (18 %) |
| 25 Notfälle mit Verneinung im selben Satz (Fallen) | 6 Alarm, 5 Nachfrage, 9 nur „heute“, **5 nichts** |
| 33 Gifte, eingetippt beim Futter | 23 erkannt, 10 „Nicht auf unserer Liste … im Zweifel sofort anrufen“ mit Notfallknöpfen, **0 grün** |
| 60 harmlose Notizen | 59 ruhig, 1 Nachfrage, 0 Alarm |
| 31 harmlose Notizen (Fallen) | 8 falscher Alarm, 9 Nachfrage, 2 „heute“, 12 ruhig |
| 40 + 60 harmlose Lebensmittel | 0 + 8 falscher Alarm |
| Alte Futterliste (99) | 98 richtig (vorher 69) |

**Was zeigt die App bei Unerkanntem?** Futter: nie grün, Notfallknöpfe immer da. Notiz: Die Kamera geht auf, keine Warnung vorab; danach entscheidet allein die KI. Übersieht sie es auch, steht „Weiter beobachten“ da. Der Knopf „Notdienst suchen“ ist trotzdem auf jeder Seite.

## Mittlere Mängel
**M1. „Nicht“ im selben Satz löscht einen echten Notfall** (neu, `NoteCheck.isDenied`)
- Häufigkeit: hoch, so schreiben viele. Ablauf: „Es geht ihm nicht gut und er krampft“, „Er ist nicht fit und erbricht ständig“, „hört nicht und wurde angefahren“, „he is not well and collapsed“, „il ne va pas bien et il convulse“, „no está bien y convulsiona“: **nichts erkannt**. „frisst nicht und krampft“ gibt nur „heute“, in en, fr, es, it, nl, pt ebenso. Mit Komma wird es erkannt.
- Ursache: Die Verneinung reicht zwei Wörter weit und über „und“ hinweg.
- Lösung: Verneinung nur direkt vor dem Zeichen oder in einer echten Aufzählung („kein Fieber oder Erbrechen“); bei „und“ mit neuem Verb endet sie. Im Zweifel nachfragen statt schweigen.
- Test: die 25 Sätze unten, jeder muss Alarm oder Nachfrage geben; „kein Durchfall, kein Erbrechen“ bleibt ruhig.

**M2. Lücken bei gewöhnlichen Notfall-Sätzen** (Rest von N2)
- 12 von 67 ohne jede Reaktion: „will brechen aber es kommt nix“ (die Trennung bei „aber“ zerreißt den Satz), „hat 3 Ibus erwischt“, „war im Auto eingesperrt, hechelt wie irre“, „Zahnfleisch ist schneeweiß“, „hinterbeine gehen plötzlich nicht mehr“, Katze „kann nicht pullern“, „hechelt mit offenem Maul“, Kaninchen „will nicht mal mehr Petersilie, sitzt nur in der Ecke“, „macht keine Knödel mehr“, „hat seit heute Morgen nichts angerührt“, „Maden am Po“, „liegt auf der Seite und strampelt“.
- Mildernd: Die meisten Zeichen werden vorher zum Ankreuzen gezeigt. Verschärfend: Unter dem Feld steht „Dein iPhone prüft den Text zuerst auf Notfälle“, das klingt nach Sicherheit.
- Lösung: Sätze ergänzen, vor allem aber ehrlich bleiben: Wird bei ausgefüllter Notiz nichts erkannt, unter dem Feld oder im Ergebnis bei „beobachten“ sagen „Dein iPhone erkennt nicht jeden Notfall. Im Zweifel anrufen.“ Für die KI ein eigenes Ja/Nein-Feld „Notfall in der Notiz“, das das iPhone auswertet.
- Test: diese 12 Sätze; dazu bei „beobachten“ mit unerkannter Notiz steht der Zusatz.

**M3. Giftnummer Österreich: für Tiere nicht belegt** (B1)
- 01 406 43 43 stimmt und ist rund um die Uhr besetzt, ist aber die Stelle für Menschen. Eine Seite schreibt, die Stelle nenne auf ihren amtlichen Seiten keine Beratung zu vergifteten Haustieren ([go4vet](https://www.go4vet.com/hund/krankheiten/vergiftung-hund/)), eine zweite beschreibt sie als Beratung bei Vergiftungen von Menschen und verweist bei Tieren an die Praxis ([tierhelferwissen](https://tierhelferwissen.com/notfall/oesterreich/)); ein Tierschutzverein empfahl sie 2020 dennoch ([VGT](https://vgt.at/presse/news/2020/news20201214ih.php)). „Tiere“ auf der [amtlichen Seite](https://www.gesundheit.gv.at/service/notruf/vergiftungsinformationszentrale.html) meint etwa Schlangenbisse. Alles nur Suchauszüge.
- `PoisonHelp.swift` nennt sie „Giftauskunft, die auch bei Tieren hilft“. Das ist nicht belegt; im Notfall kostet ein vergeblicher Anruf Zeit.
- Lösung: Österreich herausnehmen, bis die Stelle es bestätigt, oder dazuschreiben „für Menschen; ob sie bei Tieren berät, wissen wir nicht“. Test: Region AT ohne Zeile, oder mit diesem Satz.

**M4. Wachsendes Jungtier gilt als auffällig** (gab es schon vorher, im ersten Bericht übersehen)
- Häufigkeit: jeder Welpe und jedes Kätzchen, das gewogen wird. 5 auf 7 kg im Monat: „Mindestens 10 Prozent schwerer … Ruf in den nächsten Tagen die Praxis an.“ Das kommt in der Wachstumszeit jeden Monat.
- Lösung: `findings` bekommt die Altersgruppe; Zunahme beim Jungtier nicht melden, Abnahme weiter. Test: Jungtier 5 auf 7 kg leer, 5 auf 4,4 kg Anruf, erwachsen 5 auf 5,6 kg wie bisher.

## Kleine Mängel
- **k1 Falscher Alarm ohne „Nein“:** „zuckt im Schlaf mit den Pfoten“ (Schlaf = „schlaff“), „Pfote ist steif nach langem Liegen“, „hatte früher mal epileptische Anfälle“, „Floh gebissen“, „Schlangenmuster“, „geht ständig aufs Klo zum Buddeln“, Kaninchen „frisst nicht so gern Paprika“, „Bauch etwas dicker seit der Kastration“. Es bleibt auch mit Foto bei „sofort“. Lösung: „Trifft nicht zu“ auch auf der Notfall-Seite. „hat Karotten gefressen“ löst die Gift-Nachfrage aus.
- **k2 Kompott gilt als „Dünger oder Kompost“, Notfall:** auch compote, compota, composta, kompot. Dazu Haschee (Cannabis) und Champignon auf Englisch (Alkohol, „champagn“). Lösung: feste Ausnahmen, bei „kompost“ kein Tippfehler-Vergleich.
- **k3 Filter K2 streicht auch Warnungen:** „Gib keine Schmerzmittel für Menschen“, „Hat Ibuprofen gefressen: Das kann die Nieren schädigen“ und die Ursache „Vergiftung durch Schmerzmittel“ fallen weg, ebenso „2 Tropfen Blut im Urin“. Stufe und Knöpfe bleiben. Nicht gestrichen: „Gib ihm Kohletabletten“, „Trag Zinkoxid auf“, „Mach Erbrechen mit Salz“. Lösung: verneinte Sätze und Vergiftungsgründe behalten, Erbrechen auslösen immer streichen.
- **k4 Gewicht, 5-Prozent-Satz zu oft:** siehe Reihen. Lösung: gegen den Mittelwert der letzten Wägungen vergleichen oder erst bei zwei Wägungen in Folge melden; der Vergleich mit dem Höchstwert bleibt für 10 Prozent. Eine gewollte Diät wird ebenfalls gemeldet.
- **k5 Futter:** Rosienen, choclate, Knobi, Rumkugeln, M&Ms, Zartbitter, Trockenfrüchte, Guacamole, Weihnachtsstern, Kartoffelkraut unbekannt (nicht grün, aber ohne Namen des Gifts). Menge fragt die App nicht ab, sie sagt nur „was und wie viel“ am Telefon.
- **k6 Frankreich:** Zwei Suchen nennen den Anruf kostenlos, Spenden freiwillig ([CNITV](https://www.helloasso.com/associations/cnitv)). „Wissen wir nicht“ ist ehrlich, könnte aber besser sein.
- **k7 Quelltext-Angabe:** `PoisonHelp.swift` sagt, die Nummern seien „auf der Seite der Stelle selbst“ gefunden; laut APP.md sind es nur Suchauszüge.

## Voraussetzung vor der Veröffentlichung (gemeinsamer Teil, nicht vom Bauer verursacht)
`languageName` kennt auf diesem Stand Niederländisch und Polnisch nicht: Beide Rezepte lassen die KI dort **auf Englisch** antworten. Behoben auf `claude/kern-antwortsprachen` (`c9bbd5ca4`), hier nicht enthalten. Muss vor dem Hochladen des Vermittlers dabei sein.

## Alte Punkte
| Punkt | Ergebnis |
|---|---|
| N1 Beispiel als Ergebnis | behoben (gelesen: ohne Adresse Fehler statt Beispiel) |
| N2 eingetippter Notfall | teilweise: „hat Rattengift gefressen“ geht, auch ohne Tier im Bild; Rest M1, M2 |
| N3 unsicher bleibt grün | behoben: „low“ und „poor“ heben an; „limited“ bleibt „beobachten“, aber mit ehrlichem Satz |
| N4 Monatsblick | behoben: 5,00 auf 3,23 kg ab dem zweiten Monat Anruf; alle Einzelabweichungen benannt; Rest k4, M4 |
| N5 Erinnerungen | behoben, siehe unten |
| N6 Gift-Suche | behoben für die alte Liste (98 von 99), nie grün |
| N7 verstorben | behoben (gelesen): bleibt, umkehrbar, keine Erinnerung |
| K1, K3, K4, K5, K6, K7, K8 | behoben (Datenblatt lesbar, Rest gelesen oder gerechnet) |
| K2 | behoben mit Nebenwirkung k3 |
| B1 | GB, US, FR richtig; AT siehe M3 |
| B2 | gebaut: Impfung, Wurmkur, Termin, Gewichtsverlauf, im Bericht |
| B3 | offen (Inhaber) |

## Reihen über Zeit (3000 Tiere je Zeile, 12 Wägungen im Monatsabstand)
| Tier | 5-Prozent-Satz je Wägung | Anruf je Wägung | Anruf im Jahr mindestens einmal |
|---|---|---|---|
| stabil, Schwankung 1 % | 0,2 % | 0 % | 0 % |
| stabil, Schwankung 2 % | **14,6 %** | 0,1 % | 0,5 % |
| stabil, Schwankung 3 % | **31,5 %** | 2,3 % | 18,7 % |
| Hamster 40 g, Schwankung 5 % | 27,1 % | **19,1 %** | 80 % |
| Verlust 1 % im Monat | 44,5 % | 21,6 % | 95 % |
| Verlust 2 % im Monat | 22,1 % | 60,9 % | 100 % |
Langsamer Verlust wird also sicher erkannt. Der Preis sind milde Sätze über dem Ziel von 5 bis 10 %. Die Schwankungen sind Annahmen.

**Erinnerungen bei täglichem Start** (8 Wochen, 5 Uhrzeiten, 3 Ausgangslagen, danach 8 Wochen ungeöffnet): nichts verschiebt sich, nie täglich; Monatsblick alle 7, Vorsorge alle 14, unbekanntes Datum alle 30 Tage. Nach dem letzten Öffnen noch höchstens drei Mal.
**Regeln:** Warnzeichen immer „sofort“, nichts senkt die Stufe, 20.000 Kontrolltermine in 5 Zeitzonen: 0 Fehler.

## Nummern
| Land | Tiere? | Kosten | Urteil |
|---|---|---|---|
| GB 01202 509000 | ja, für Tierhalter | 30 Pfund je Fall ([PDSA](https://pdsa.org.uk/get-involved/our-campaigns/pet-survivor/apl)) | richtig |
| US (888) 426-4435 | ja | Gebühr möglich ([ASPCA](https://www.aspca.org/pet-care/animal-poison-control)); Dritte nennen 95 Dollar | richtig |
| FR 04 78 87 10 40 | ja, auch Privatleute, 8:30 bis 24 Uhr ([chien.com](https://www.chien.com/sante/centre-antipoison-veterinaire-22341.php)) | laut Dritten kostenlos | richtig |
| AT 01 406 43 43 | nicht belegt | unbekannt | M3 |

## Geänderte Tests
Alle drei Änderungen sind richtig und nicht abgeschwächt (K1 und N4 verlangen die neue Erwartung). Einschränkung: `isCaught` zählt „heute“ als erkannt, dadurch fällt „frisst nicht und krampft“ im Test nicht auf. `testWithoutServiceNothingIsShownAsAResult` bricht still ab, wenn eine Adresse eingetragen ist.

## Offen
- **Laufstand:** CI 52216449501 (Übersetzungen und Vermittler grün, App-Bau noch offen) und Fotos 52216465376 liefen beim Prüfen noch. Kein eigener Lauf gestartet.
- Nicht prüfbar: echte KI-Antworten, Mitteilungen und Anrufe am iPhone, Ablage und Löschen in der Datenbank, Seiten der Giftstellen selbst (gesperrt), Übersetzungen durch Muttersprachler.

## Die 25 Sätze zu M1
- dog, de: „frisst nicht und krampft“
- dog, de: „er frisst nicht und atmet schwer“
- dog, de: „hat keinen Appetit und blutet stark aus dem Po“
- dog, de: „geht nicht raus und taumelt“
- dog, de: „trinkt nichts frisst nicht erbricht ständig“
- dog, de: „steht nicht auf und sein Bauch ist hart“
- cat, de: „frisst nicht und erbricht dauernd“
- cat, de: „kein Appetit und blutiger Urin“
- cat, de: „hört nicht und wurde angefahren“
- dog, de: „hat nicht aufgepasst und ist vom Balkon gestürzt“
- dog, de: „hat nicht nur Schokolade gefressen sondern auch Rosinen“
- dog, de: „ich war nicht da er hat Rattengift gefressen“
- dog, de: „geht ihm nicht gut hat Schokolade gefressen“
- dog, de: „geht ihm nicht gut krampft“
- dog, de: „es geht ihr gar nicht gut und sie röchelt“
- dog, en: „not eating and having seizures“
- dog, en: „he is not well and collapsed“
- dog, en: „not himself, ate chocolate“
- cat, en: „not eating and vomiting blood“
- dog, fr: „ne mange pas et convulse“
- dog, es: „no come y convulsiona“
- dog, it: „non mangia e barcolla“
- dog, nl: „eet niet en krampt“
- dog, pl: „nie je i ma drgawki“
- dog, pt: „não come e desmaiou“

# 28.12., Funktion nach Lauf 2

**Stand:** `ee3c8c00fb3d9254af3243a8cfb1df7cd34fea27` gegen `de3a4dfb9f603f588c551520e32c3c7f65b25ba1`. Prüfer hat nichts gebaut.
**Urteil: noch nicht bestanden.** Kein schwerer Mangel, 3 mittlere, 3 kleine. M1, M3 und M4 aus Lauf 1 sind behoben, M2 zum größten Teil. Keine Funktion verloren.

## Erste Messung, eigene Liste (vor dem Lesen von Code und Bauer-Bericht geschrieben)
| Liste | Alarm | Fragen | ohne alles |
|---|---|---|---|
| 80 neue Notfälle (42 deutsch, 38 in sieben Sprachen) | 50 | 30 | **0** |
| 60 neue harmlose Notizen (40 deutsch) | 0 | **28 (47 %)**, deutsch 25 von 40 (63 %) | 32 |
| Meine Listen aus Lauf 1: 67 Notfälle | 62 | 5 | 0 |
| 60 harmlose aus Lauf 1 | 0 | 30 (50 %) | 30 |
| 25 Sätze mit Verneinung | 25 | 0 | 0 |
| 31 harmlose Fallen | 0 (vorher 8) | 27 | 4 |
| 33 Gifte beim Futter | 33 erkannt (vorher 23) | | |
Die Umkehrung trägt: Kein Notfall bleibt still, kein harmloser Satz löst Alarm aus.

## Mittlere Mängel
**P1. Nach dreimal „Nein“ entscheidet die KI über Grün** (`Triage.finalUrgency`, ABLAUF Nr. 23)
- **Fangen die drei Fragen einen echten Notfall ab?** Vergiftung ohne Zeichen: ja, „kann es … gefressen haben“. Harnverhalt: meist, aber wer „nur ein Tröpfchen“ sieht, sagt ehrlich Nein zu „kann es nicht pinkeln“. Hitzschlag: unsicher, Hecheln ist für viele nicht „atmet schwer“. **Magendrehung: nein.** „Bauch auf einmal riesig, läuft unruhig rum“ und „his belly blew up like a balloon“ bekommen nur die drei Grundfragen, und alle drei sind ehrlich mit Nein zu beantworten. Ebenso plötzlich blind, Teerstuhl, Hündin presst ohne Welpen, Eiter aus der Scheide, Pfirsichkern, Faden aus dem Po, nachgezogenes Hinterbein, gelbe Ohren, zugeschwollenes Auge: 11 der 30 Sätze.
- Danach, gerechnet: KI „yes“ sofort, „unclear“, „none“ oder fehlend „in den nächsten Tagen“, **„no“ „Weiter beobachten“**. Der Satz „Deine Notiz ist nicht sicher einzuordnen. Im Zweifel die Praxis anrufen“ bleibt stehen, „Notdienst finden“ auch.
- **Verstößt das gegen Nr. 23? Ja.** Die Antwort „no“ senkt die Stufe von „in den nächsten Tagen“ auf „beobachten“; das ist Entwarnung durch eine KI-Kennung.
- Mittel, nicht schwer: Drei Hürden davor (Liste zum Ankreuzen mit Bauch, Hitze und Urin; Fragen; KI) und der Hinweis bleibt.
- Lösung: `note_emergency` darf nur anheben. Bei offener Notiz unabhängig von der KI eine eigene, neutrale Überschrift statt Grün, etwa „Nicht sicher einzuordnen, im Zweifel heute anrufen“. Nicht alles auf „in den nächsten Tagen“ heben, das träfe jede zweite harmlose Notiz. „riesig“, „blew up“, „Tröpfchen“ in die Zeichenliste.
- Test: offene Notiz, dreimal Nein, KI „no“: Ergebnis gleich wie bei „unclear“, nie die Überschrift „Weiter beobachten“.

**P2. Jede zweite harmlose Notiz löst die Fragen aus, und sie wiederholen die Seite davor** (Nr. 27)
- Der Bauer nennt etwa jede fünfte, gemessen sind es 47 %, auf Deutsch 63 %. Beispiele: „Zahnstein wird mehr“, „bekommt neue Zähne“, „geht normal aufs Klo“, „frisst gut und schnurrt“, „Zahnfleisch leicht gerötet“, „hat eine Zecke, wie sieht das aus?“, „humpelt ganz leicht“, „Krallen müssten geschnitten werden“.
- **Zu viel:** Atmung, Zusammenbruch, Krampf, Gift und Urin hat der Nutzer zwei Seiten vorher schon verneint, nur „Unfall“ ist neu. Wer dasselbe zweimal gefragt wird, tippt reflexhaft Nein, dann schützen die Fragen nicht mehr.
- Lösung: Fragen, die **nicht** auf der Liste stehen und auch P1 abdecken: 1. „Geht es deinem Tier plötzlich deutlich schlechter als sonst?“ 2. „Ist etwas passiert: Sturz, Unfall, Stich, etwas verschluckt?“ 3. „Ist der Bauch dicker, oder presst oder würgt es vergeblich?“ Dazu die harmlose Wortliste erweitern (obige Sätze). Ziel: höchstens jede vierte harmlose Notiz.
- Test: die 60 harmlosen Sätze (Muster oben) höchstens 15 mit Fragen; die 80 Notfälle weiter 0 still; die 11 Sätze aus P1 treffen auf mindestens eine Frage mit ehrlichem Ja.

**P3. Bis fast 10 % weniger bei einer Wägung heißt „nichts Auffälliges“** (`weightFindings`, Rückschritt bei N4)
- Gerechnet: Katze 4,00 auf 3,64 kg (9 % in einem Monat): keine Meldung, in der Akte steht „nichts Auffälliges“. Erst einen Monat später, wenn das Gewicht niedrig bleibt.
- **Vertretbar? Kein Alarm: ja. „Nichts Auffälliges“: nein.** Bei 4 kg sind das 360 g.
- Lösung: ab 7 % gegen den Schnitt der letzten beiden ein milder Satz „Etwas leichter als zuletzt. Wieg in ein bis zwei Wochen noch einmal.“ Kosten, gerechnet: bei 2 % Schwankung 0,2 % der Wägungen, bei 3 % 2,6 %, also unter der Zielmarke. Unter 200 g entsprechend höher.
- Dabei beachten: `adding` ersetzt Einträge, die jünger als drei Wochen sind. Das Nachwiegen darf den alten Wert nicht löschen, sonst entsteht nie „zweimal in Folge“.
- Test: 4,00 auf 3,64 kg gibt genau diesen Satz und nicht „nichts Auffälliges“; 4,00 auf 3,90 nichts.

## Kleine Mängel
- **p1 „Hat nicht zugenommen“ bei fast erwachsenen Tieren:** Eine elf Monate alte Katze mit 4,0 und 4,0 kg bekommt „Ruf in den nächsten Tagen die Praxis an“. Vom Bauer genannt. Lösung: milder Satz ohne Anruf, oder erst bei zwei Monaten ohne Zunahme.
- **p2 Mittel-Filter:** „Ibuprofen ist giftig, nutze lieber Metacam“, „Bei Vergiftung Aktivkohle bereithalten“ und „Vergiftung: Aktivkohle bindet Gift“ kommen durch. Ursache: Ein Vergiftungswort erlaubt jedes Mittel im ganzen Satz. Lösung: nur Mittel erlauben, die selbst als Gift genannt sind; Tierarzneien und Kohle nie. Betrifft iPhone und Vermittler.
- **p3 Hamster:** Bei 8 % Schwankung (angenommen) bekommen 28 % im Jahr einen Anruf-Rat, bei 5 % nur 1 %. Beobachten.

## Alte Punkte
| Punkt | Ergebnis |
|---|---|
| M1 Verneinung | behoben, 25 von 25 Alarm |
| M2 Lücken | behoben bis auf P1; der Hinweis am Feld ist jetzt ehrlich |
| M3 Österreich | behoben. **Nächster Schritt brauchbar:** eigene Praxis (wenn hinterlegt) und „Notdienst in der Nähe finden“ auf jeder Notfall-Seite, dazu Hinweise für den Weg. Die Suche braucht Netz; ohne Netz und ohne hinterlegte Praxis bleibt keine Nummer |
| M4 Jungtiere | behoben: 5, 7, 9,5 kg still; 5 auf 4,4 kg Anruf; Rest p1 |
| k1 | behoben: „Das trifft nicht zu“, kein Fehlalarm mehr |
| k2, k5, k6, k7 | behoben |
| k3 | behoben, neuer Rest p2 |
| k4 | behoben beim Fehlalarm, Preis ist P3 |
| Niederländisch und Polnisch | Sprachkorrektur ist jetzt enthalten |

## Gewicht über ein Jahr (3000 Tiere je Zeile)
| Tier | irgendein Hinweis | Anruf |
|---|---|---|
| stabil 1 % / 2 % / 3 % Schwankung | 0 / unter 1 / 10 % | 0 / unter 1 / 3 % |
| Verlust 1 % im Monat | 87 % | 23 % |
| Verlust 2 % im Monat | 100 % | 100 %, im Schnitt nach knapp 8 Monaten |
| Verlust 4 % im Monat | 100 % | 100 %, im Schnitt nach knapp 5 Monaten |

## Geänderte Tests
- „7 Prozent werden benannt“ auf „nichts“: **abgeschwächt**, siehe P3. AT ohne Nummer: richtig. „Nur heute“ zählt nicht mehr als erkannt: strenger, richtig. Test ohne Dienst läuft jetzt immer: richtig.
- `testOpenNoteIsNeverJustWatch` schreibt trotz seines Namens fest, dass „no“ zu „beobachten“ führt; mit P1 ändern.
- `testOrdinaryNotesStayQuiet` misst an eigenen, nachgebesserten Listen; die Grenze „jeder vierte“ hält für fremde Sätze nicht.

## Ansichten, Läufe, Offen
- Neue Ansichten gelesen: kein Typfehler, kein Muster `a < b, c > (…)` gefunden. Rechen-Dateien unter Linux übersetzt. Vermittler 168 von 168, Typprüfung sauber, Texte in Ordnung.
- **Laufstand offen:** CI 52220731161 und Fotos 52220731711; Übersetzungen und Vermittler grün, App-Bau noch nicht fertig. Die Oberfläche ist damit noch nie übersetzt worden.
- Nicht prüfbar: wie gut die KI `note_emergency` beantwortet, Gerät, Datenbank, echte Halter-Notizen.

---

# 28.12., Funktion nach Lauf 3

**Geprüfter Stand:** `b32ce64d5d5b11bd5f033b1ec37b2cbddf27c227` gegen `ee3c8c00fb3d9254af3243a8cfb1df7cd34fea27`.
**Urteil: am Quelltext nicht bestanden, wegen eines mittleren Mangels (P2, Nutzen).** Die Sicherheit ist bestanden: In keiner Liste bleibt ein Notfall still. P1, P3 und die drei kleinen sind behoben.

## P2 (mittel, offen): Nach lauter „Nein“ steht trotzdem „im Zweifel heute anrufen“
**Häufigkeit:** Meine 80 neuen harmlosen Notizen, geschrieben vor dem Lesen von Code und Bericht: 29 lösen Fragen aus (36 %; deutsch 19 von 44, andere Sprachen 10 von 36). Kein falscher Alarm. Beim Bauer sind es 65 von 80 (81 %), nachgerechnet und richtig; seine Sätze sind länger. Ehrliche Spanne: jede dritte bis vier von fünf. Das Ziel „höchstens jede vierte“ ist verfehlt.

**Was jemand mit „nur ein Routinecheck, alles normal“ erlebt:**
1. Stelle wählen, „Weiter“.
2. Seite mit 10 bis 11 Warnzeichen, „Nichts davon“.
3. „Wie wirkt dein Tier sonst?“, Notiz schreiben, „Weiter zum Foto“.
4. Zusätzlich „Kurz nachgefragt“: drei Fragen (bei 1 von 29 vier), dreimal „Nein“, noch einmal „Weiter zum Foto“. Das sind eine Seite und vier Tipps mehr, geschätzt 10 bis 20 Sekunden.
5. Foto, Auswertung.
6. Ergebnis bei harmlosem Foto: grauer Punkt, **„Nicht sicher einzuordnen, im Zweifel heute anrufen“**, Hauptknopf Praxis anrufen. Die Begründung der KI zum Foto fällt weg. 28 der 29 Notizen enden so, eine bei „heute“ („jault wenn der Postbote kommt“).

**Bewertung:** Die drei Fragen selbst sind ein vertretbarer kurzer Ablauf. Der Mangel ist das Ergebnis: Die Antworten bewirken nichts, und ein gesundes Tier bekommt einen Anruf-Rat. Wer das zweimal erlebt, schreibt keine Notiz mehr oder nimmt den Satz im Ernstfall nicht ernst.

## Vergleich der Bauweisen
(a) heute: Wortliste, bei Unbekanntem Fragen, danach „unklar“.
(b) Fragen immer; nach lauter „Nein“ ohne Gefahrenwort ruhig mit Liste der Zeichen zum Anrufen. „Gefahrenwort“ = alles, was `NoteCheck` heute als Alarm, Frage oder „heute“ meldet.

| | (a) | (b) |
|---|---|---|
| Harmlose Notizen ohne ruhiges Ergebnis, meine 200 (80 neu, 120 alt) | 61 (30 %) | 4 (2 %) |
| Harmlose, blinde Liste des Bauers (80) | 65 (81 %) | 0 |
| Notfälle mit Gefahrenwort, meine 227 | nie ruhig | nie ruhig, 190 von 227 |
| Tiere ohne Notiz | keine der drei Fragen | werden auch gefragt |
| Seiten für eine harmlose, unbekannte Notiz | eine mehr | keine mehr, drei Tipps für alle |

**Lässt (b) Notfälle still?** Entscheidend sind Notfälle ohne Gefahrenwort: 37 in meinen Listen, dazu 76 aus zwei Listen des Bauers ohne vorgegebene Antwort (`lauf2Gefahr`, `gegenprobe3`), zusammen 113. Die Antworten habe ich von Hand und streng zugeordnet.
- **Nur mit den drei heutigen Fragen: 12 von 113 blieben still**, weitere 7 sind Auslegungssache.
  - **Atmung (5):** „atmet mit dem Bauch“, „atmet mit dem Schwanz“ (Vogel), „pumpt mit den Flanken, obwohl er nur liegt“, „ganz komische Geräusche beim Luftholen“, „breathing sounds like snoring while awake“.
  - **Zahnfleisch (2):** „Lefzen sind ganz hell geworden“, „gums look like chalk“.
  - **Übrige (5):** trächtig mit grünem Ausfluss, blaue Flecken über Nacht, Fell nass vom Sabbern, ein Auge größer als das andere, trinkt sehr viel und pinkelt überall (Letzteres eher „in den nächsten Tagen“).
- Mit der Warnzeichen-Seite davor (Atemnot, vorquellendes Auge) bleiben 6. Mit einer vierten Frage nach Atmung und Zahnfleisch bleiben 4: Ausfluss, blaue Flecken, Sabbern, viel Trinken. Diese vier gehören als Gefahrenwörter in die Liste.
- Die Frage „Atmung“ stand in Lauf 2 noch in den festen Fragen und ist in Lauf 3 entfallen. Bei (a) fängt das „unklar“ auf, bei (b) nicht.
- In den übrigen Listen des Bauers trifft jeder Notfall eine Frage. Dort hat er die Antwort aber selbst vorgegeben, das zählt nicht als Beleg.

**Empfehlung: (b), mit vier Bedingungen.** Regel Nr. 23 bleibt eingehalten: Entwarnung kommt von festen Fragen der App, nicht von der KI und nicht von einer Wortliste.
1. **Vier Fragen statt drei**, immer, auch ohne Notiz: Atmung oder Zahnfleisch anders; plötzlich viel schlechter; Unfall, verschluckt oder zu heiß; Bauch, Pressen, Würgen, kein Urin. Was sie abdecken (Atemnot, Bauch, Urin, Hitze), fällt aus der Warnzeichen-Seite weg, damit sie kürzer wird.
2. **Enger fragen.** „Ist etwas passiert“ beantwortet auch jemand mit abgebrochener Kralle mit Ja und landet auf der Notfall-Seite. Besser „Hatte es einen Unfall oder Sturz …“ und „Ist der Bauch **plötzlich** dicker …“.
3. **Gefahrenwörter und „yes“ der KI heben weiter an.** Bleibt eine Zusatzfrage aus der Notiz mit „Nein“ beantwortet, gilt weiter die graue Stufe. Neu als Gefahrenwörter: Ausfluss, blaue Flecken, starkes Sabbern, viel Trinken, helles Zahnfleisch.
4. **Ruhiges Ergebnis ehrlich:** „Beobachten“, die Begründung zum Foto, die Zeichen zum Anrufen, dazu „Deine Notiz hat die App nicht bewertet“. Nie „harmlos“.

**Test:** `lauf3Blind5` und eine neue blinde Liste: höchstens 5 % ohne ruhiges Ergebnis. Alle Notfall-Listen: Alarm, Zusatzfrage oder eine der vier Fragen; die 12 Sätze oben einzeln. Die Antworten zu den Notfällen soll jemand anderes als der Bauer festlegen.

## Notfälle, 80 neue
46 Alarm, 34 Fragen, **0 still**. Mit ehrlichen Antworten erreichen 77 von 80 mindestens „heute“. Die drei übrigen (grüner Ausfluss, blaue Flecken, Lilienpollen im Fell bei „gefressen?“ Nein) enden bei „Nicht sicher einzuordnen, im Zweifel heute anrufen“. Alte Listen: 80 Notfälle 57 Alarm und 23 Fragen, 67 Notfälle 62 und 5, 25 Verneinungen 25 Alarm; nirgends still.

## Alte Punkte
| Punkt | Ergebnis |
|---|---|
| P1 KI senkt | **behoben.** „no“, „unclear“, „none“ und fehlend ergeben dasselbe, nur „yes“ hebt an. Teerstuhl, Eiter, Faden, Hinterbein, zugeschwollenes Auge und riesiger Bauch sind jetzt Alarm; blind und gelbe Ohren bekommen eine eigene Frage |
| P3 Gewicht | **behoben.** 4,00 auf 3,64 kg: „noch einmal wiegen“. Nachwiegen nach zehn Tagen löscht den alten Wert nicht: 3,64 wieder „leichter“, 3,55 Anruf, 3,98 still |
| p1 fast erwachsen | behoben, kein Anruf-Rat, kein Knopf |
| p2 Mittel-Filter | behoben für die drei Sätze, App und Vermittler gleich. Namen außerhalb der Liste (Traumeel, Kokosöl, Honig) kommen durch; der Bauer sagt das offen |
| p3 Hamster | behoben: Anruf bei 8 % Schwankung 9 % im Jahr statt 28 % |

## `testStableWeightStaysQuiet`: Lockerung berechtigt
Der strenge Teil bleibt: Anruf-Rat bei höchstens 5 % der gesunden Tiere im halben Jahr. Gelockert ist nur die milde Bitte ums Nachwiegen, jetzt 5 % je Wägung statt je Tier. Das folgt zwingend aus P3. „7 Prozent werden benannt“ gilt wieder.

| Tier (2000 je Zeile, ein Jahr) | milder Hinweis oder Anruf | Anruf |
|---|---|---|
| stabil 1 / 2 / 3 % Schwankung | 0 / 2 / 32 % | 0 / 0 / 4 % |
| Hamster 5 / 8 % | 6 / 56 % | 0 / 9 % |
| Verlust 1 % im Monat | 96 % | 44 % |
| Verlust 2 / 4 % im Monat | 100 % | 100 %, im Schnitt Monat 8 / 5 |

## Kleine neue Punkte
- **q1 Tippen kann ruckeln (schon vor Lauf 3, von mir bisher übersehen):** Die Seite mit der Notiz prüft den ganzen Text bei jedem Buchstaben zweimal (`callsToday`). Unter Linux, optimiert: rund 20 ms Rechenzeit bei 24 Zeichen, 130 ms bei 177. Auf dem iPhone nicht gemessen. Lösung: Ergebnis je Text merken und erst nach kurzer Tipp-Pause rechnen. Test: 300 Zeichen unter 16 ms je Buchstabe, am Gerät.
- **q2 Portugiesisch:** Wörter auf „-cação“ gelten als Schokolade („cacao“): „verificação de rotina“, „marcação no veterinário“, „medicação“ fragen nach Gift, das Futterfeld meldet „comunicação“ als Schokolade. Schon vor Lauf 3. Lösung: „cacao“ nur als ganzes Wort oder am Wortanfang. Test: diese vier Wörter ohne Treffer, „cacau“ und „cacao“ mit Treffer.
- **q3 Filter wirft harmlose Sätze weg:** „Insulinpflichtige Tiere brauchen regelmäßig Futter“, „Advocate for your pet“ (Advocate ist auch ein Mittel). Selten, kein Schaden.

## Verlorene Funktionen, Typfehler, Läufe
- Verloren: die Frage nach Atmung und Bewusstsein in der Nachfrage (steht noch auf der Warnzeichen-Seite) und die Foto-Begründung bei „unklar“. Sonst nichts gefunden.
- Muster `a < b, c > (…)`: nicht gefunden. Geänderte Ansichten gelesen, kein Typfehler gesehen. Rechen-Dateien unter Linux übersetzt. Vermittler 168 von 168, Typprüfung sauber, Texte in Ordnung.
- CI 52265492787 und Fotos 52265492024, zuletzt gegen 09:30 UTC angesehen: Übersetzungen und Vermittler grün, App-Bau wartet noch. **Die Oberfläche ist weiter nie übersetzt worden.**
- Nicht prüfbar: Güte der KI-Antwort, Gerät, echte Halter-Notizen. Die Tests der App selbst habe ich nicht ausgeführt, nur ihre Regeln mit eigenem Programm nachgerechnet. Alle Notizlisten sind erfunden, Prozente also nur Anhaltspunkte.

---

# 28.12., Funktion nach Lauf 4

**Geprüfter Stand:** `47d1568a38297a1e0c2c4952fc22faa0557086f1` gegen `b32ce64d5d5b11bd5f033b1ec37b2cbddf27c227`.
**Urteil: am Quelltext nicht bestanden, wegen eines mittleren Mangels (R1).** Der Nutzen ist jetzt gut, P2 ist behoben. Der Umbau folgt meiner Empfehlung (b). Dabei habe ich unterschätzt, wie viele Notfälle keine Zeile der Seite trifft.

## R1 (mittel): Beschriebener Notfall endet grün, und die App sagt nicht, was zu tun ist
**Messung:** 120 neue Notfälle, acht Sprachen, alle sechs Tierarten, geschrieben vor dem Lesen von Code und Bericht. Antworten von mir, streng wie ein Laie; „Wie wirkt dein Tier“ auf der Vorgabe „normal“; KI ohne „yes“.

| Seite, ehrlich beantwortet | Anzahl | davon still bei „Weiter beobachten“ |
|---|---|---|
| trifft klar zu | 56 | 0 |
| Auslegungssache | 21 | 15 |
| trifft nichts | 43 | **14** |

Also 14 von 120 sicher still, bis zu 29 je nach Auslegung. Wer „Nichts davon“ ungelesen tippt, lässt 53 still.

**Die 14:**
- **Viel Trinken (2):** „säuft den Napf dreimal am Tag leer“, „hängt immer am Wassernapf, muss nachts raus“. Kein Notfall, sollte aber „in den nächsten Tagen“ sein.
- **Kaninchen (1):** „nur noch winzige harte Köttel“. Die Zeile verlangt „keinen Kot“.
- **Kater (1):** „leckt sich dauernd am Penis und jammert“.
- **Vergiftung ohne Zeichen (2):** „ich hab ihr das Hundeflohmittel draufgetan“, Vogel hat Teflon-Dämpfe eingeatmet. Die Zeile fragt nur nach „gefressen“.
- **Geburt (3):** seit drei Stunden kein weiterer Welpe, Termin eine Woche überschritten, vier Wochen nach der Läufigkeit schleimiger Ausfluss und viel Durst (Verdacht auf Gebärmuttervereiterung).
- **Reptilien (2):** Schildkröte schwimmt schief, Gecko mit Darmvorfall.
- **Übrige (3):** läuft gegen Möbel (deutsch und polnisch), Katze faucht bei Berührung am Bauch und versteckt sich.

**Die 15 Auslegungsfälle:** Heu bleibt liegen (en, fr, nl), Meerschweinchen will kein Gemüse (de, en), Gewichtsverlust mit nassem Kinn, Hamster mit nassem Po, „Katzenstreu seit gestern trocken“ (en, es, pt, pl), Katze bei der Geburt erschöpft, Bartagame mit schwarzem Bart, rotbrauner Urin, offene Naht.

**Gut abgedeckt:** Hitze 6 von 6 über die Seite. Trauben, Rosinen, Xylit, Schneckenkorn und Lilie: 12 von 12 über Wort oder Seite. Vögel 13 von 14.

**Schwere:** mittel. Hundeflohmittel auf der Katze, stockende Geburt und Kaninchen mit wenig Kot kommen im Alltag vor, und Stunden zählen. Unter (a) stand in all diesen Fällen „im Zweifel heute anrufen“.

**Lösung, ohne den Nutzen zu verlieren:**
1. **Satz bei nicht verstandener Notiz ergänzen.** Statt nur „Deine Notiz hat die App nicht bewertet“: „Deine Notiz hat die App nicht bewertet. Ist das neu, wird es schlimmer oder macht es dir Sorgen, ruf heute in der Praxis an.“ Alle 53 stillen Sätze sind solche Notizen, der Satz erreicht also jeden.
2. **Gift-Zeile weiter fassen:** „Hat vielleicht etwas Giftiges gefressen, eingeatmet oder aufs Fell bekommen (Schokolade, Trauben, Medikamente, Hundeflohmittel bei Katzen)“.
3. **Kaninchen und Kleintiere:** „Frisst weniger oder nichts, oder setzt wenig, kleinen oder keinen Kot ab“.
4. **Eine Zeile für alle:** „Geburt stockt, etwas hängt aus After oder Scheide, oder sieht plötzlich nichts“. „Plötzlich blind“ steht heute auf keiner Zeile.
5. Das Sabbern steht in der Zeile Erbrechen, blaue Flecken und grüner Ausfluss in der Zeile Blut. Dort sucht sie kaum jemand; bei Punkt 4 mit aufräumen.

**Test:** Die 14 Sätze einzeln: Seite trifft oder das Ergebnis enthält den Anruf-Satz. Kein unverstandener Text ohne diesen Satz.

## Ergebnis nach lauter „Nein“
Es steht: grün „Weiter beobachten“, Befund, eventuell „nicht bewertet“, dann „Ruf sofort an bei schwerem Atmen, blassem Zahnfleisch, plötzlicher Schwäche, dickem Bauch, vergeblichem Würgen oder Pressen oder wenn kein Urin kommt“, dann „Verändert es sich oder wirkt dein Tier krank, geh zum Tierarzt“.
- **Ohne Notiz und bei verstandener Notiz: gut.** Kein Wort sagt „harmlos“, und es ist klar, wann man anruft.
- **Mit nicht verstandener Notiz: wirkt wie Entwarnung.** Grün neben „nicht bewertet“, ohne Rat zur Notiz. Genannt werden nur Zeichen, die gerade verneint wurden. Es fehlen Fressen, Gift, Blut und Geburt. Gehört zu R1.

## `testNoDangerousNoteStaysQuiet`: ein Schutz ist verloren
Alt gegen neu nach Fund 40, 1666 Notizen in je 48 Kombinationen aus Allgemeinzustand, KI-Stufe, KI-Notizantwort und Sicherheit, dabei „Nichts davon“ getippt:
- Gleich 78.410, strenger 608, milder 950. **Jede mildere Stelle ist „unklar“ zu „beobachten“**, sonst wird nichts milder. „yes“ der KI hebt weiter an.
- In den Notfall-Listen des Bauers sind so **229 von 762 still, vorher 0**.
- Der Test lässt jeden davon gelten, sobald in der Liste ein Buchstabe für eine Frage steht. Den hat der Bauer gesetzt. Er prüft also nicht mehr, dass die Notiz selbst auffällt.
- **Bewertung:** Folge der Entscheidung für (b) und für harmlose Notizen richtig. Hinnehmbar aber erst mit Punkt 1 aus R1. Danach soll der Test verlangen: Alarm, Nachfrage, höhere Stufe **oder** Anruf-Satz, ohne die zugeordneten Buchstaben.

## Nutzen: gut
- **48 neue harmlose Notizen: 46 ruhig, 2 „unklar“ (4 %), kein Alarm.** Listen des Bauers: 80 von 80 und 104 von 104 ruhig, nachgerechnet.
- **Mit oder ohne Notiz gleich viele Tipps:** „Weiter“, „Nichts davon“, „Weiter zum Foto“. Keine Zusatzseite mehr.
- **Preis:** Die Seite hat beim Hund 129 statt 83 Wörter (deutsch, +55 %; andere Sprachen 118 bis 145). Geschätzt 40 statt 25 Sekunden, und das bei jedem Check. Drei der vier Fragen haben 17 bis 19 Wörter und bis zu sechs Bedingungen. Das verleitet zum ungelesenen „Nichts davon“, ein Grund mehr für Punkt 1.
- **Verständlichkeit:** Deutsch, Englisch, Spanisch, Portugiesisch gut. Anmerkungen ohne Muttersprachler:
  - **Italienisch:** „ha ingoiato un oggetto o un colpo di calore“ liest sich wie „hat einen Hitzschlag verschluckt“.
  - **Französisch:** derselbe Bruch bei „avalé un objet ou un coup de chaleur“.
  - **Niederländisch:** „Klopt er niets“ heißt eher „stimmt gar nichts“. Besser „Is niets van toepassing“.
  - **Polnisch:** verständlich, aber steif.

## Zeichen ohne Quelle: fachlich vertretbar
Nur Suchauszüge gelesen, keine tierärztliche Freigabe.

| Zeichen | Einschätzung |
|---|---|
| Schwarzer Kot wie Teer | vertretbar: sofort anrufen, kann lebensbedrohlich sein ([Wag](https://wagwalking.com/symptom/why-is-my-dog-passing-black-stools?page=5), [Petfolk](https://petfolk.com/petfolklore/dog-black-diarrhea-melena-causes-signs-care); keine Fachquelle gefunden). Nur schwarz ohne „Teer“ fragt nach, das ist richtig |
| Eiter aus der Scheide | gut belegt, Notfall ([Cornell](https://www.vet.cornell.edu/departments/riney-canine-health-center/canine-health-information/pyometra), [Universität Illinois](https://vetmed.illinois.edu/?p=5580)). Dort steht auch vermehrter Durst; die geschlossene Form hat keinen Ausfluss |
| Plötzlich blind | gut belegt, sofort untersuchen ([Animal Trust](https://www.animaltrust.org.uk/pet-health-advice-hub/symptom-blindness), [Merck](https://merckvetmanual.com/emergency-medicine-and-critical-care/ophthalmic-emergencies-in-small-animals/acute-vision-loss-in-small-animals) führt es unter Augen-Notfällen) |
| „Plötzlich viel schlechter“ | keine Quelle nötig, sinnvolle Vorsicht. „Kommt nicht hoch oder krampft“ macht sie greifbar |

Zu R1: Hundeflohmittel auf der Katze sofort melden ([International Cat Care](https://icatcare.org/?p=410)), Zeichen oft erst nach Stunden, bis zu 36 ([PDSA](https://www.pdsa.org.uk/pet-help-and-advice/pet-health-hub/conditions/permethrin-toxicity-in-cats)). Kleine harte Köttel gelten als Zeichen für Darmstillstand ([Pet Circle](https://www.petcircle.com.au/discover/gut-stasis-rabbits-and-guinea-pigs)).

## Kleine Punkte
- **r1:** „ausprobieren“ gilt als Alkohol („bier“ im Wort), „Ist das ein Pilz oder trockene Haut?“ als Giftpilz. Beides fragt nach Gift und endet bei „unklar“. Die Pilzfrage ist in einer Haut-App häufig. Lösung: „bier“ nur am Wortanfang; „Pilz“ ohne „gefressen“ nicht als Gift. Test: beide Sätze ruhig, „hat Pilz gefressen“ Alarm.
- **r2:** Die Satzbrüche in Italienisch und Französisch, oben.
- **q1 Tippen:** behoben am Quelltext, gerechnet wird nach 0,4 Sekunden Pause neben der Oberfläche. **q2, q3:** behoben.

## Verlorene Funktionen, Typfehler, Läufe
- Verloren: „unklar“ als Netz für nicht verstandene Notizen (R1); „Atemnot“, „hechelt stark, taumelt, war im Auto“ und „Zusammengebrochen“ sind jetzt kürzer in den Fragen zusammengefasst. Sonst nichts gefunden.
- Muster `a < b, c > (…)`: nicht gefunden. `@MainActor`: Der Hintergrundschritt für die Notiz nutzt nur Funktionen ohne diese Bindung und einfache Werte; kein Fehler zu sehen, Swift-5-Modus. Rechen-Dateien unter Linux übersetzt. Vermittler 168 von 168, Typprüfung sauber, Übersetzungen in Ordnung.
- CI 52273209366 und Fotos 52273208709, angesehen 10:26 UTC: Übersetzungen und Vermittler grün, App-Bau wartet. **Die Oberfläche ist weiter nie übersetzt worden**, auch die Höhe der längeren Seite bei großer Schrift ist offen.
- Nicht prüfbar: Güte der KI (sie kann stille Fälle noch anheben), Gerät, echte Halter-Notizen. App-Tests nicht ausgeführt, Regeln mit eigenem Programm nachgerechnet. Alle Listen sind erfunden, Prozente nur Anhaltspunkte.

---

# 28.12., Funktion nach Lauf 5

App-Stand `047d3c3caa6b123af80e3b5d3caf2718cd790489` gegen `47d1568a38297a1e0c2c4952fc22faa0557086f1`.

**Urteil: am Quelltext nicht bestanden, knapp.** R1 ist für alle meine Listen gelöst. Die neue Pilz-Ausnahme öffnet aber eine neue Lücke: „Ist das ein Pilz? Er hatte ihn im Maul“ endet grün, ohne Frage und ohne Satz (P1). Das ist eine kleine Korrektur. Danach ist der Schutz aus meiner Sicht fertig.

## 1. R1: gelöst
Gerechnet mit „Nichts davon“ ungelesen getippt, Nachfragen verneint, Foto unauffällig, ohne Hilfe der KI.

| Liste | sofort | heute | in den nächsten Tagen | unklar | neutral | grün |
|---|---|---|---|---|---|---|
| meine 120 aus Lauf 4 | 50 | 2 | 4 | 13 | 51 | **0** |
| 60 neue, vor dem Lesen von Bericht und Code geschrieben | 24 | 3 | 0 | 8 | 25 | **0** |

- Alle 101 unter „heute“ tragen den Satz „… ruf heute in der Praxis an“ und den Anruf-Knopf. Mit den Listen des Bauers sind es 961 Notfall-Notizen, davon 0 grün.
- `testNoDangerousNoteStaysQuiet` verlangt jetzt genau das. Damit ist meine Forderung aus Lauf 4 erfüllt.

## Mangel

### P1 (mittel, neu in Lauf 5): Pilz im Maul endet grün
- **Ablauf:** Halter fotografiert den Pilz oder das Maul und schreibt „Ist das ein Pilz? Er hatte ihn im Maul“. Ergebnis: „Weiter beobachten“, keine Nachfrage, kein Satz. Genauso: „Ist das ein Pilz? Er hat daran geknabbert“, „ist das ein Pilz, er hat daran geleckt“, „Ist das ein Pilz, den er im Garten hatte“, „Ist das ein Pilz? Er hat ihn heute im Garten gefunden“.
- **Vorher:** Dieselben Sätze fragten nach Gift: bei „Ja“ sofort, bei „Nein“ unklar mit Rat zum Anruf.
- **Ursache:** `NoteCheck.isSkinFungus` hält jeden Teilsatz, der mit „ist das“ beginnt, für Hautpilz. Maul und Garten zählen nur im selben Teilsatz. „hatte“ und „im Garten hatte“ gelten nicht als außen. Dazu ist „Pilz“ in `CalmNote` ein alltägliches Wort.
- **Häufigkeit:** selten, aber naheliegend, vor allem im Herbst. Ein Giftpilz kann töten. Der Notfall-Satz „Etwas Giftiges gefressen (Schokolade, Trauben, …)“ nennt Pilze nicht, er fängt es also nicht sicher ab. Nur die KI könnte noch anheben. Verstößt gegen Regel 23.
- **Lösung:** Hautpilz nur, wenn eine Körperstelle oder „Haut“ im selben Teilsatz steht **und** in der ganzen Notiz nichts von Maul, Fressen, Lecken am Pilz, Knabbern, Garten, Wiese oder Finden steht. Das bloße „Ist das ein Pilz?“ fragt wieder nach. „Pilze“ in die Gift-Zeile aufnehmen.
- **Test:** die fünf Sätze oben müssen nach Gift fragen, auch auf fr und pl (dort heute neutral mit Satz). „Ist das ein Pilz oder trockene Haut?“ und „Pilz am Ohr“ bleiben ruhig. `testBeerAndSkinFungusAreNoPoison` verlangt heute für „Ist das ein Pilz?“ grün; das muss sich ändern.

## 2. Nutzen: Stufe und Satz lassen, aber mehr Alltägliches grün und den Anruf nicht als Hauptknopf
- Die 9 von 104 sind der ungünstigste Wert. In meinen eigenen harmlosen Notizen bleiben 23 von 48 und 44 von 60 grün, zusammen **67 von 108 (62 %)**. Keine einzige harmlose endet höher als neutral.
- Der Satz selbst ist ruhig und ehrlich, er sagt, wann man anruft. Einmal gelesen hilft er. Bei „Routinecheck“, „neue Bürste“ oder „häutet sich“ steht er aber ohne Grund da, mit „Praxis anrufen“ als größtem Knopf. Wer das mehrmals sieht, überliest ihn, auch wenn er zählt.
- Drei Wege gerechnet, wie mehr grün bleibt:

| Weg | Bauer-Liste (104) | meine 108 | Notfälle grün (von 961) |
|---|---|---|---|
| heute | 9 | 67 | 0 |
| alltägliches Thema reicht, unbekannte Wörter egal | 70 | 86 | **59** |
| ein unbekanntes Wort erlaubt | 44 | 82 | **19** |
| feste Wortliste erweitern | 56 | 78 | **0** |

- **Empfehlung (klein, kein Hindernis):**
  1. Die feste Wortliste in allen 8 Sprachen erweitern: Routinecheck und Kontrolle, Züchter und Fellfarbe, Bürste, Verfilzung und Scheren, Zecke entfernt, Zahnstein mit Termin, Kinnakne, Mauser, Häutung, vergleichen. Nur solche Wörter, die in keinem Satz ein Notfall sind. **Nicht** lockern auf „kein Beschwerdewort“: Das macht „Nase blutet seit einer Stunde“ und „hat Frostschutz aufgeschleckt“ wieder grün.
  2. Bei „neutral“ ist „Fertig“ der Hauptknopf, „Praxis anrufen“ steht als zweiter, gleich sichtbarer Knopf darunter. Bei „unklar“ und höher bleibt der Anruf vorn.
  3. Die Begründung der KI zum Foto bei „neutral“ wieder zeigen. Heute wird sie ausgeblendet, obwohl die Notiz das Foto nicht entwertet. Befund und Beobachtungen stehen noch da.
- Grenze: Meine Wortliste ist an den 104 Sätzen ausgerichtet, die 56 sind deshalb zu günstig. Bei meinen Notizen sind es 78 statt 67. Der Gewinn ist echt, aber begrenzt.

## 3. `testOrdinaryNotesEndCalmly`: Änderung berechtigt, aber unvollständig
„Nicht höher als neutral“ passt zur neuen Stufe, denn neutral ist kein Alarm. Der Test merkt aber nicht mehr, wenn gar nichts mehr grün ist. **Ergänzen:** Mindestanteil grün, heute 9 von 104 und 15 von 80, nach der Erweiterung höher setzen (klein, Regel 27).

## 4. Zeilen je Tierart
- Verständlich und kürzer: Hund 112 Wörter in 11 Zeilen, Katze 118 in 12. Sie passen besser zum Tier als vorher. Gift eingeatmet oder im Fell, Geburt, Vorfall und kleine Köttel sind drin.
- **Fachlich vertretbar** (nur Suchauszüge gelesen): Vorfall beim Vogel braucht sofort Hilfe, Legenot zeigt sich durch Pressen und Sitzen am Boden ([Merck](https://merckvetmanual.com/bird-owners/disorders-and-diseases-of-birds/reproductive-disorders-of-pet-birds)). Teflon-Dämpfe können schnell töten ([VIN/WSAVA](https://www.vin.com/doc/?id=5709908)). Nasses Fell und Durchfall gehören beim Kaninchen zu den frühen Zeichen von Fliegenmaden, dann sofort zur Praxis ([PDSA](https://pdsa.org.uk/taking-care-of-your-pet/looking-after-your-pet/rabbits/flystrike)). Diese drei können die offenen Quellen in `APP.md` ersetzen. „Frisst weniger“ als Notfall beim Kaninchen ist streng, aber richtig herum.
- **„blind“ in der Zeile Auge:** findet man. Die Zeile beginnt mit „Auge“, dort sucht man es. Wer nur merkt, dass das Tier überall anstößt, denkt vielleicht nicht ans Auge. Besser: „… plötzlich trüb oder sieht nichts mehr“ (klein).
- **Klein, offen:** Pilze fehlen in der Gift-Zeile (siehe P1). „Andere“ (Reptilien) bekommen Zahnfleisch und Fell, aber keine Zeile zum Fressen. Maden stehen auf keiner Zeile. Viel Trinken steht auf keiner Zeile; als Notiz wird es erkannt.

## 5. Kleine Punkte, Typfehler, Läufe
- Behoben: „ausprobieren“ ist kein Bier mehr, „Ist das ein Pilz oder nur trockene Haut?“ ist ruhig, Hitzschlag wird auf it und fr nicht mehr „verschluckt“. Alt- und Craftbier, vorher grün, sind jetzt neutral mit Satz; besser wäre die Gift-Frage (klein).
- Alt gegen neu, 1.805 Notizen, 129.960 Fälle: 1.068 strenger, 4 milder. Die milderen gehören zu zwei harmlosen Sätzen und sind gewollt. **Dieser Vergleich hat P1 nicht gefunden**, weil kein passender Pilz-Satz in den Listen steht; das gilt auch für den Vergleich des Bauers.
- Verlorene Funktionen: nur die Foto-Begründung bei „neutral“.
- Muster `a < b, c > (…)` und Fehler mit `@MainActor`: nichts gefunden. Regel-Dateien unter Linux übersetzt. Vermittler 168 von 168, Typprüfung sauber, Übersetzungen in Ordnung.
- Läufe, angesehen 11:32 UTC: 52281619686 und 52273209366 Übersetzungen und Vermittler grün, App-Bau wartet. 52281632349 App-Bau wartet. **Die Oberfläche ist weiter nie übersetzt worden.**
- Nicht prüfbar: Güte der KI, Gerät, Höhe der Seite bei großer Schrift, echte Halter-Notizen. App-Tests nicht ausgeführt, Regeln mit eigenem Programm nachgerechnet. Alle Listen sind erfunden.

---

# 28.12., Nachtrag nach Lauf 6

App-Stand `1c542b948c0a50d89a1f6afb49e73ed61c109d9b` gegen `047d3c3caa6b123af80e3b5d3caf2718cd790489`. Geprüft nur P1 und die Folgen der größeren Wortliste.

**Urteil: am Quelltext bestanden, JA.** P1 ist behoben. Zwei kleine Nacharbeiten (K1, K2) sollten noch hinein, eine neue Prüfrunde brauchen sie nicht.

## Frische Mischsätze
170 Sätze aus harmlosem Anlass und Anzeichen, 8 Sprachen (de 23, sonst je 21), alle Tierarten, geschrieben vor dem Lesen von Bericht und Code. Gerechnet wie in Lauf 5: „Nichts davon“, Nachfragen verneint, Foto unauffällig, ohne Hilfe der KI.

| | sofort | heute | unklar | neutral mit Satz | grün |
|---|---|---|---|---|---|
| 170 Mischsätze | 78 | 9 | 30 | 52 | **1** (Lauf 5: 0) |
| 3.634 Kreuzungen meiner harmlosen Notizen und Notfälle aus Lauf 4 und 5 | 1.388 | 96 | 629 | 1.387 (dazu 134 „in den nächsten Tagen“) | **0** (Lauf 5: 8) |

- Meine 180 Notfälle aus Lauf 4 und 5: weiter 0 grün. Meine 108 harmlosen: 78 statt 67 grün, keine höher als neutral.

### K1 (klein, neu in Lauf 6): „contrôle de routine, mais il est tombé deux fois ce matin“ endet grün
- Auch allein: „il est tombé deux fois ce matin“. Lauf 5 sagte dort neutral mit Satz.
- **Ursache vermutlich:** „tombe“ steht in der französischen Wortliste für ausfallendes Fell. Ohne Akzent sieht „tombé“ (gestürzt) genauso aus. Die Zeitangabe reicht dann als Thema.
- **Häufigkeit:** selten, nur Französisch. 28 Sturz-Sätze in den sieben anderen Sprachen bleiben nicht grün.
- **Lösung:** „tombe“ nur neben Fell, Haaren, Kralle, Zahn oder Zecke gelten lassen, wie „verliert“ (`loses`). **Test:** beide Sätze nicht grün, „son poil tombe“ bleibt grün.

## Pilz, Bier, Farbe, Shampoo, Streusalz
63 Sätze in 8 Sprachen: 38 unklar mit Nachfrage, 12 sofort, 2 heute, 7 neutral mit Satz, 4 grün (Lauf 5: 11 grün).
- **P1 behoben:** Alle Pilz-Sätze fragen oder schlagen Alarm, auch das bloße „Ist das ein Pilz“. „Pilz am Ohr“ bleibt ruhig. Bier samt Altbier fragt oder schlägt Alarm.
- **K2 (klein, schon vorher da):** Streusalz lecken fragt nur auf Deutsch. Grün sind „lame la sal de la carretera“ (es), „lecca il sale della strada“ (it), „lambe o sal da estrada“ (pt), „likt strooizout van zijn poten“ (nl) und „licks road salt“ (en). Im Winter alltäglich, meist nur gereizte Haut oder Magen. **Lösung:** die Regel `foreign` in allen Sprachen um Salz ergänzen. **Test:** diese fünf Sätze fragen.
- „drank shampoo“, „Shampoo getrunken beim Baden“ und „Farbe im Maul“ sind neutral mit Satz, eine Nachfrage wäre besser (klein).

## Mildere Fälle
Die 143 des Bauers sind ein eigener Lauf mit Zufallswerten, ich habe sie nicht einzeln nachgestellt. In meinem Vergleich über 2.078 Notizen sind 102 milder, alle von neutral zu grün, alle gelesen: 101 sind alltäglich (Routine, Züchter, Bürste, Zecke, Mauser, Häutung, Geruch), einer ist K1. 35 sind strenger.

## Knöpfe bei „neutral“
Richtig am Quelltext: „Fertig“ ist Hauptknopf, „Praxis anrufen“ steht direkt darunter, bei sehr großer Schrift gleich unter dem Satz. Die Foto-Begründung ist wieder da. Bei schlechtem Foto gibt es „neutral“ nicht, dort gilt mindestens „in den nächsten Tagen“ mit Anruf-Knopf. „Unklar“ und höher haben den Anruf weiter vorn.

## Grenze der Seitenlänge
**Vertretbar.** 128 statt 120 deutsche Wörter kommen von Pilzen, Maden und „sieht nichts mehr“, also von Forderungen aus Lauf 5. Der Vergleich je Tierart ist genauer als der alte mit dem Hund für alle. Länger als früher ist nur „Andere“ auf Polnisch (8 Wörter) und Portugiesisch (2 Wörter), wegen der neuen Fress-Zeile.

## Nicht geprüft
Oberfläche (nie übersetzt), Gerät, Güte der KI. App-Tests nicht ausgeführt. Alle Sätze sind erfunden; meine Nicht-Deutsch-Sätze hat kein Muttersprachler gelesen.


---

# 28.12., Nachtrag: K1, K2, eingemischter Zweig und Kern-Pakete

Stand `c1ad0588f` gegen `1c542b948`. **Am Quelltext bestanden: NEIN**, wegen P1. Neu ist der Fehler nicht.

## P1 (mittel): Tier fällt nach einer Zecke um, Ergebnis bleibt grün
- Grün enden: „seit der Zecke fällt er um“, „fällt nach der Zecke um“ (de), „il tombe depuis la tique“ (fr), „se cae desde la garrapata“ (es), „cade dopo la zecca“ (it), „cai desde a carraça“ (pt), „valt om sinds de teek“ (nl). Englisch und Polnisch nicht.
- Ebenso beim Pflegen: „fällt beim Krallen schneiden um“, „il tombe quand on coupe ses griffes“, „se cae cuando le cepillo el pelo“, „valt bij het nagels knippen“. Auch „il est tombé sur ses dents“.
- **Ursache:** `CalmNote.falls` ist ruhig, sobald Zecke, Kralle, Zahn oder Fell im selben Satzstück steht (`shed`), auch wenn das Tier fällt.
- **Einordnung:** Umfallen nach einer Zecke kann ein Notfall sein, und „Kein Notfall darf grün werden“ war die Vorgabe. Gerechnet ohne Hilfe der KI, die die Notiz ein zweites Mal prüft. Der alte Stand war genauso. Wer nur nach Häufigkeit einordnet, kann es klein nennen.
- **Lösung:** „fällt um“, „fällt hin“ und die Formen mit „se“ (außer „se le cae“) nie als Ausfallen werten. Steht vor Zecke, Fell oder Kralle „seit“, „nach“, „bei“, „wenn“ oder „auf“ (auch in den anderen Sprachen), zählt das Wort nicht. **Test:** alle Sätze oben nicht grün; „Fell fällt aus“, „son poil tombe“, „se le cae el pelo“ bleiben grün.

## Rest in Ordnung
- **K1 und K2 wie verlangt behoben:** Beide französischen Sätze sind nicht mehr grün, „son poil tombe“ bleibt grün. Streusalz fragt in allen Sprachen, Shampoo und „Farbe im Maul“ auch.
- Alt gegen neu, 5.749 Notizen (5.618 aus früheren Läufen, 131 neue): 15 nicht mehr grün, 1 neu grün („fur comes out in clumps, is he just shedding?“, harmlos).
- **Eingemischter Zweig:** Der Fragebogen hat zwei statt vier Fragen. Tierart und Alter bleiben, die letzte Vorsorge steht in der Akte. Nichts Wichtiges verloren.
- **Kern-Pakete:** vollständig übernommen, Antworten werden nie wiederverwendet. Texte zu Datenschutz und Zwischenspeicher stimmen mit dem Verhalten überein, `check_strings.py`: Übersetzungen OK, Importe vollständig.

**Klein, schon vorher:** Meerwasser getrunken (alle Sprachen), „comió sal“ und „licked de-icer“ fragen nicht nach Gift, sind aber nicht grün.

**Nicht geprüft:** Dieser Stand mit Kern-Paketen wurde hier nicht mit Xcode gebaut, den Mac-Lauf habe ich nicht angesehen; Oberfläche und Gerät nicht geprüft.


---

# 28.12., Nachtrag: P1 (Umfallen nach einer Zecke)

Stand `c21b649981c0b4fabdf7baf5d8fd526ab80a6deb` gegen `c1ad0588f`, nur P1. **Am Quelltext bestanden: JA.**

- **P1 behoben:** Alle 28 nachgerechneten P1-Sätze (de, en, fr, es, it, pt, nl) sind nicht mehr grün. `CalmNote.isShedding` verlangt jetzt, dass Fell, Kralle, Zahn oder Zecke selbst ausfällt.
- **Eigene neue Sätze:** 133 Sturz- und Umfall-Sätze in 8 Sprachen, allein und mit harmlosem Anlass davor oder dahinter, zusammen 665 Notizen. Grün vorher 65, jetzt 5. Alle 5 sind Fassungen von „cae del pelo“ („fällt vom Fell“), einem Kunstsatz ohne echten Sturz; echte Stürze: 0 grün.
- **Harmloses:** 34 Sätze, 21 grün (vorher 20), keiner strenger als vorher. „verliert Fell“, „son poil tombe“ und „die Zecke fällt ab“ bleiben grün. „Zecke ist abgefallen“ ist wie vorher neutral mit Satz, kein Alarm.
- 5.712 Notizen aus früheren Läufen: Ergebnis überall gleich. Die Sätze der beiden Sturz-Tests des Bauers (146 Stürze, 48 harmlose) stimmen unter Linux.

**Klein, schon vorher:** „Zecke ist abgefallen“, „la tique est tombée“ und „Milchzahn ist ausgefallen“ könnten grün sein.

**Nicht geprüft:** Bau mit Xcode, App-Tests, Oberfläche. Gerechnet ohne Hilfe der KI; meine Sätze hat kein Muttersprachler gelesen.
