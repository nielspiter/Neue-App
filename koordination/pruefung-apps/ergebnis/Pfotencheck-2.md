# Pfotencheck, Lauf 2 (28.12.2026)

**Stand:** `claude/pruefung-pfotencheck`, `ee3c8c00fb3d9254af3243a8cfb1df7cd34fea27`. Übernommen: `c9bbd5ca49a7079cba3223d93be3e58485fc5a8a` und `41a6a9c07784b4f87d5a54464196a9620f6bf9fe`.
**Prüflauf:** Zweig `claude/pruef-pfotencheck2`, `8f8e67f381d92b26324939333cf507ffa19f54a4`: CI 52220731161, voller Fotosatz 52220731711 (125 Bilder, fünf neue `notiz-fragen`). Beide liefen bei der Übergabe noch.
Die Läufe 52216449501 und 52216465376 aus Lauf 1 sind abgebrochen, der App-Bau hatte dort nicht begonnen; Baufehler gab es daraus also nicht mitzunehmen.
**Die Oberfläche (auch die von Lauf 1) ist noch nie übersetzt worden.** Auf Linux gelaufen: 68 Regel-Tests ohne Fehler, Vermittler 168 von 168 und `tsc` sauber, `check_strings` in Ordnung, Schreibweise aller geänderten Swift-Dateien geprüft.

## Punkte
| Punkt | Änderung | Test (`Nachpruefung2Tests`) |
|---|---|---|
| Grundsatz Nr. 23 | Neu `CalmNote`: Ruhig bleibt nur eine Notiz, deren Wörter die App alle als alltäglich kennt (acht Sprachen). Sonst Seite mit drei festen Fragen; Zeichen aus der Notiz (z. B. Blutung) werden zusätzlich gefragt. „Ja“ führt zur Notfall-Seite, bis zur Antwort gilt „heute“ und „Im Zweifel die Praxis anrufen“ | `testNoDangerousNoteStaysQuiet`, `testUnknownWordsAreNeverCalm`, `testOpenNoteIsNeverJustWatch`, `testOrdinaryNotesStayQuiet`, `testExtraSignsAreAskedToo` |
| M1 | Verneinung gilt nur direkt am eigenen Wort oder in einer Aufzählung bekannter Zeichen | `testReviewedDenialsAreCaught` (25 Sätze), `testDenialNeverHidesAnEmergency` (alle klaren Notfälle x übliche Verneinungen, über 500 Sätze, acht Sprachen), `testRealDenialsStayQuiet` |
| M2 | Die zwölf Sätze erkannt; Hinweis am Feld „Dein iPhone erkennt nicht jeden Notfall. Im Zweifel ruf an.“; eigenes Feld der KI `note_emergency`, ausgewertet vom iPhone | `testReviewedGapsAreRecognised`, `testOpenNoteIsNeverJustWatch`, Vermittler-Test |
| M3 | Österreich ohne Nummer, dafür Notdienst-Suche. Frankreich: „Laut Dritten kostenlos, sicher wissen wir es nicht.“ | `testAustriaHasNoHumanPoisonLine` |
| M4 | Zunahme beim Jungtier zählt nicht, Abnahme weiter. Ohne Zunahme: Hinweis mit Anruf bei Hund, Katze, Kaninchen in den ersten fünf Monaten nach dem ersten Wiegen | `testGrowingAnimalsAreNotJudgedByGain` |
| k1 | „Das trifft nicht zu“ auf der Notfall-Seite, wenn der Alarm nur aus der Notiz kommt; danach die drei Fragen. Genannte Sätze lösen keinen Alarm mehr aus | `testAlarmFromTheNoteCanBeDenied`, `testReviewedFalseAlarmsOnlyAsk` |
| k2 | Kompott, Haschee, Champignon ausgenommen | `testKompottIsNotCompost` |
| k3 | Warnungen, Vergiftungsgründe und „2 Tropfen Blut“ bleiben; Kohletabletten, Zinkoxid, Erbrechen auslösen fallen weg (iPhone und Vermittler) | `testWarningsStayAndAdviceGoes`, Vermittler-Test |
| k4 | Vergleich mit dem Schnitt der letzten beiden Wägungen, langsamer Verlust erst bei zwei Wägungen in Folge; unter 200 g höhere Grenzen; Satz zur geplanten Diät | `testStableWeightStaysQuiet` |
| k5 | Alle genannten Wörter bekannt. Eine Mengenabfrage gibt es weiter nicht | `testEverydayNamesOfPoisonsAreKnown` |
| k6, k7 | Text Frankreich; Quelltext nennt jetzt „Suchauszüge“ | gelesen |
| Kritik an Tests | „Nur heute“ zählt nicht mehr als erkannt; der Test ohne Dienst läuft auch, wenn eine Adresse gesetzt ist | `Nachpruefung1Tests`, `PfotencheckTests` |

## Messungen
| Liste | Erste Messung | Jetzt |
|---|---|---|
| 76 neue Notfälle, vor dem Umbau geschrieben | alter Code: 16 erkannt, 1 nur „heute“, 59 still | 0 still (18 über die Zeichenliste, 58 nur über die Fragen) |
| 25 Sätze mit Verneinung | alter Code: 11 Alarm oder Frage, 9 nur „heute“, 5 still | 25 Alarm |
| 12 Lücken | alter Code: 0 | 12 |
| 28 Notfälle, Gegenprobe nach dem Bau | 1 still („one eye is bigger than the other“) | 0 still |
| 80 gewöhnliche Notizen | erste Fassung 79 ruhig (alter Code 80) | 80 ruhig |
| 30 gewöhnliche, Gegenprobe | 20 ruhig, 10 mit Fragen | 29 ruhig |
| 24 gewöhnliche, zweite Gegenprobe, nichts nachgebessert | **19 ruhig, 5 mit Fragen**, kein Alarm | gleich |

Realistisch ist also: Etwa jede fünfte harmlose Notiz löst die drei Fragen aus. Die Listen stammen alle von mir, nicht von echten Haltern.
Gewicht, je 2000 eigene Zufallsreihen mit 7 Wägungen: Bei 1, 2 und 3 Prozent Schwankung (5 kg) und 5 Prozent (40 g) bekommen unter 5 Prozent der stabilen Tiere im Halbjahr einen Hinweis. 4 Prozent Verlust im Monat führt in mindestens 95 Prozent der Reihen im Halbjahr zum Anruf.

## Entscheidungen
- Nach dreimal „Nein“ bleibt der Satz „Im Zweifel die Praxis anrufen“ stehen. „Weiter beobachten“ gibt es dann nur, wenn auch die KI die Notiz eindeutig harmlos findet, sonst „in den nächsten Tagen“.
- **Geänderte Erwartungen in alten Tests:** 7 Prozent weniger bei nur einer Wägung wird nicht mehr benannt (sonst war das Ziel unter 5 Prozent nicht erreichbar), der Anruf kommt bei anhaltendem Verlust wie bisher bei der dritten Wägung. AT hat keine Nummer mehr. Unklares führt zu drei Fragen statt zu einer.
- Preis der ruhigeren Waage: Unter 200 g meldet die App einen Sprung erst ab 20 Prozent, zwei Wägungen in Folge ab 12 (benannt) und 15 Prozent (Anruf).
- Die App kennt nur „unter einem Jahr“, kein genaues Alter und keine Rasse-Größe. Ein fast ausgewachsenes Jungtier kann deshalb einmal zu Unrecht den Hinweis „nicht zugenommen“ bekommen.

## Offen
- Vor dem Hochladen der App veröffentlichen: Rezepte `pethealth` (Fassung 3) und `petfood`, dazu `shared/pfote_text.ts` und `types.ts` (Antworten auf Niederländisch und Polnisch), sowie die Datenschutzseite `docs/pfotencheck/privacy.html`. Ohne das neue Rezept fehlt `note_emergency`; die App wertet das als „unklar“, also vorsichtig.
- Wie gut die KI `note_emergency` beantwortet, ist nicht gemessen (kein echter Aufruf).
- Ohne Quelle, vorsichtige Festlegung: Maden, Jungtier ohne Zunahme, die eigenen Gewichtsgrenzen. Quellen insgesamt nur Suchauszüge. Tierärztliche Durchsicht (B3) steht aus.
- Texte in FR, ES, IT, PT, NL, PL nicht von Muttersprachlern gelesen.
