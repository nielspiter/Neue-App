# Startbahn (Avinota) – Bau Runde 12, 26.12.
Zweig `claude/flugtracker-leitbild`: Programmstand `0a562fc7e`, Kopf mit Fotosatz `936bd3151`. Kern unverändert. Nachweis: `bau/sb12/` (`trips.py` neue Regeln, `lauf.py` gegen `zufall.py` und `recht.py` des Prüfers, beide unverändert).

**Grundregel** in `Sources/Faelle.swift`: Kopfkommentar mit den 6 sicher abgedeckten Fällen, geprüft an einer Schranke (`Claim.checked`). Fehlt eine Angabe, fragt die App genau diese; sonst „Hier kann ein Anspruch bestehen. Bitte prüfen lassen.“ ohne Betrag, Summe, Schreiben.

## Beweis (im Python-Nachbau der neuen Regeln; Swift läuft hier nicht)
- **Eine Störung, je 100.000 Reisen in drei Eingabearten** (über „Nächste Schritte“, von Hand, neuer Flug fehlt): 0 falsche Beträge, 0 falsches „kein Anspruch“, geprüft nach jeder Antwort. Alte Regeln bei 20.000: 595 falsch. Je 1.777 Reisen mit Abbruch unterwegs nicht auswertbar.
- **„Prüfen lassen“** in gewöhnlichen Reisen (eine Buchung): 33 bis 56 von 63.000. Das Ziel „gar nicht“ ist damit knapp verfehlt. Die nachgelesenen: mindestens 14 Tage vorher umgebucht und danach noch einmal gestört; dort gibt `zufall.py` 0 € vor, was ich nicht für sicher halte. Getrennt gebucht 0 bis 197 von 25.000, gemischt 5 bis 75 von 10.000.
- **Falsch eingetragen und in beliebiger Reihenfolge berichtigt,** 3 × 50.000: 0 falsch.
- **Zwei Störungen,** 3 × 100.000: 7 Abweichungen, alle bei Eingabe von Hand. Einzeln angesehen: Sie liegen an meiner Erweiterung des Vergleichs (selbst neu gekaufte Flüge doppelt gezählt), nicht an `recht.py`. „Prüfen lassen“ hier rund 4 %.
- **In der App selbst:** 1.188 dieser Reisen und 1.440 Berichtigungen als Test (`Tests/FallTabelle.swift`), jede Frage beantwortet, nach jedem Schritt geprüft.

## Punkte
| Punkt | Stand | Beleg |
|---|---|---|
| S1 gemischte Buchung | umgesetzt: „Nur ein Teil“, dann je Umstieg | 2 Tests mit beiden Beispielen; 89, 90, 91, p83 |
| S2 nicht mitgeflogen | umgesetzt: „Sind Sie mit LH 400 geflogen?“ | 3 Tests; 92, p80, p86, p91 |
| S3, S4, S5 Ankunft | umgesetzt, Hinweis bei gelöschter Ankunft | 3 Tests; Hinweis ohne Foto |
| S6, S7, S8 | umgesetzt | je ein Test |
| S9 Endwert als Startwert | umgesetzt | 19, 38 |
| Zweite Zahlung | Hinweis, kein zweiter Betrag | Test; 94, p84 |
| Verspätung melden | „+15 min, +30 min, +1 h, Uhrzeit“ statt Schalter | 25, 26, 95, p50, p82, p85 |
| Änderbares erkennbar | grün, leere Felder „Eintragen“ | 25, 34, 35 |
| Airline-Zeile, Zielort | „Durchführende Airline … Wählen“; „Wien → Frankfurt“ | 04, 05 |
| p47, p48, Trennlinie, p55 | umgesetzt | p47, p48, 59, 85, p76, p79, p55 |
| Logbuch | Flugbögen; fast gleich weite Flüge teilen sich einen Bogen | Test 1/2/12/60; 61, 62, 96–98, p88–p90 |
| Texte, Breiten | 8 Sprachen, neue Texte überwiegend gerechnet | FR p80–p82, PL p83–p85 |

**Tests umgestellt, weil sie Falsches festhielten:** `testOldClaimSurvivesTheTrip` (600 € ungefragt), `testCancellation` und `testCauseAndDeniedBoarding` (Betrag bei Nichtbeförderung ohne Frage nach dem Ersatz), `testCancelledLegCountsForTheWholeTrip` (jetzt erst „mitgeflogen?“). `testRunwayScales` ersetzt, die Balken gibt es nicht mehr. Der Tabellentest verlangt am Ende den genauen Betrag, außer wo die App „prüfen lassen“ oder „unklar“ sagt.

**Läufe:** 1. CI 51912616902 rot (Namensgleichheit, nicht gebaut). 2. CI 51914839657 grün, 154 Tests; Fotos 51914982538, alle 189 angesehen. 3. CI 51969286850 grün, 154 Tests; Fotos 51969464437, 16 neue Bilder angesehen, die übrigen 173 im Satz sind aus Lauf 2. Der dritte behebt, was die Fotos zeigten: Anschlussnummer fehlte in 10, Bögen links zu dicht, „1 Flüge“.

**Weggelassen:** Einzahl bei „1 Airlines“ im Logbuch. „Prüfen lassen“ nennt keine bestimmte Stelle.
**Nicht nachgelesen:** Verordnung 261/2004, C-832/18, C-146/20, C-537/17, C-559/16 (eur-lex gesperrt); C-832/18 nur in Zusammenfassungen (ADAC, LTO, vzbv).
**Nicht geprüft:** echtes iPhone, VoiceOver, Kauf, Mitteilungen; EN, ES, IT, PT, NL ohne Foto. Rechte-Texte nicht juristisch geprüft.
