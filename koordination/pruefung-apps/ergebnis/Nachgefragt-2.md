# Nachgefragt (Klarilo), Bau-Lauf 2, 28.12.2026

## Stand
- App-Zweig `claude/kichat-leitbild`, Commit `2a29e29334b2acc959cf52be761e40bfd3c2fa3e` (vorher `79e3723d5`), gepusht.
- Prüfzweig `claude/pruef-nachgefragt2`, Commit `ff912ad38`: Prüflauf **52200707005**, voller Fotosatz **52200718080**, beide bei Übergabe nicht fertig. **Ob die App auf dem Mac baut, ist offen**; alle Ansichten sind bisher nur auf Schreibfehler geprüft, nicht gebaut und nicht angesehen.
- Alte Läufe: Abbruch für 52198005003 angefragt, als der App-Bau noch wartete; er kam nicht an, um 01:10 UTC ist der Mac angelaufen, der Lauf darf jetzt zu Ende laufen. Fotolauf 52198005014: Abbruch zweimal angefragt, zuletzt um 01:13 UTC, stand danach noch auf „wartet“.
- Kern und gemeinsame Skripte unverändert. Im Proxy nur Rezept `askhelper` (Fassung 4) und sein Test.

## Betrugs-Netz: gemessene Zahlen
| Messung | Betrug übersehen | harmlos mit Fehlalarm |
|---|---|---|
| Prüfer, nach Lauf 1 | 19 von 70 | 2 von 61 |
| **Erste Messung** mit den neuen allgemeinen Regeln | **12 von 70** (DE 5/28, EN 5/24, übrige 2/18) | **2 von 61** |
| Nach Nachbesserung an genau diesen Nachrichten | 0 von 70 | 0 von 61 |
| Eigene neue Nachrichten, erste Messung | 4 von 32 | 0 von 40 |
| Eigene neue Nachrichten, nach Nachbesserung | 0 von 32 | 0 von 40 |

Ehrlich dazu: Die Nullen nach der Nachbesserung sagen nichts über neue Nachrichten. Aussagekräftig ist nur die jeweils erste Messung: **etwa jede sechste bis achte neue Betrugsnachricht rutscht weiter durch.** Auch diese Zahlen sind eher geschönt, denn der Prüfbericht nannte einige übersehene Beispiele schon vor dem Schreiben der Regeln, und die 32 neuen Nachrichten stammen von derselben Stelle wie die Regeln. Eine Nachmessung mit fremden Nachrichten ist nötig. Im bisherigen Bestand bleiben 4 bekannte Fehlalarme (Fotoalbum- und Vereins-Links, DE und EN).

## Je Punkt
| Punkt | Änderung | Test |
|---|---|---|
| M1 | „Nichts zahlen und nichts antippen, bis Sie selbst nachgefragt haben.“ bei jedem Ergebnis, vorgelesen und geteilt, genau einmal; ebenso unter jeder Meldung ohne Ergebnis und auf der Bezahlseite. Titel „Kein klares Zeichen gefunden“, Grau statt Grün (auch Schnur und Perle) | `testFixedAdviceStandsOnEveryResultExactlyOnce`, `testNoResultStillGivesTheFixedAdviceAndTheEmergencyLine`, `testNoFindingIsNeutralNotGreen` |
| Netz | Allgemeine Regeln: Aufforderung + Betrag, Guthabenkarte + kaufen, Freigabe + Bank, Abholung, Link beliebiger Endung, Stillschweigen, neue Nummer + Bitte, Drohung + zahlen, Gewinn + Kosten | `testGeneralRulesAndRelativesWithNewNumbers`, Sammlung um 203 Nachrichten erweitert, dieselben im Rezept-Test |
| M2 | Notfall- und Krisensätze in 8 Sprachen, Tippfehler um einen Buchstaben; „In Not? 112 anrufen“ (Nummer des Landes) unter jeder Meldung ohne Antwort und auf der Bezahlseite nach einer Frage | `testUsualWordsForEmergencyAndCrisis`, `testUnknownEmergencyAfterThreeQuestionsShowsTheEmergencyLine` |
| M3, k14 | Codes nur in Verbindung mit Anmeldung, Bank oder „Ihr Code lautet“; Fehlercodes, Modelle, Postleitzahlen, Daten, Beträge bleiben; „Kennwort heißt …“ erkannt | `testOnlyRealSecretsAreMasked` |
| k11 | Mehr Entwarnungs-Sätze gefiltert; ohne Fund Titel, Text und Gründe nur aus der App | `testAssurancesAndRepeatedAdviceAreRecognised`, `testSafeIsNeverAVerdict` |
| k12 | Neue Nummer des Sohnes: kein Alarm. Dreimal falsche PIN: „Unklar“ | `testGeneralRules…`, Rezept-Test |
| k13 | „um den Schlaf bringen“, Film und Buch über Selbstmord lösen nichts aus | `testUsualWords…` |
| k15 | Serbien ohne Nummer, „örtlicher Notruf“ | `testEmergencyNumberFollowsTheCountry` |
| k16 | Rat der KI entfällt, wenn er nur den festen Satz wiederholt; „Rufen Sie Ihre Bank an und zahlen Sie nichts“ bleibt | `testFixedAdvice…`, Rezept-Test |

Notfall und Krise, eigene neue Sätze, erste Messung: 2 von 24 Notfällen und 4 von 15 Krisensätzen übersehen, 0 von 22 harmlosen falsch; danach ergänzt. Auch hier bleibt eine Lücke, dafür steht die „In Not?“-Zeile da.

## Was hier geprüft wurde
- Proxy-Tests 109 von 109, Typprüfung ohne Meldung, `check_strings.py` ohne Fehler.
- `SafetyNetTests` und `AskFlowTests` unter Swift für Linux **mit Ersatz-Bausteinen** für Kern, UIKit und XCTest: 2739 Einzelprüfungen, 0 rot; ohne die Foto-Tests. `NachgefragtTests` (Farbe, Serbien) läuft erst im Prüflauf.
- App und Rezept: 677 bisherige und 336 neue Texte, 0 Unterschiede im Urteil.

## Entscheidungen
- Der Hinweis „Bank unter der Nummer auf der Karte anrufen“ steckte im alten festen Satz; er steht jetzt als eigener Rat in der Prüfung ohne KI.
- Unterzeile ohne Fund: „Es kann trotzdem Betrug sein.“ statt „Im Zweifel fragen Sie nach“ (stünde sonst doppelt da).
- Bestehende Prüfungen angepasst, weil der Auftrag das Verhalten ändert: Ohne Fund erwarten sie jetzt keine Gründe und keinen Rat der KI mehr (`testSafeIsNeverAVerdict`; der Rezept-Test zu „sicher“ prüft das Filtern nun am Urteil „Unklar“).
- Store-Texte in 8 Sprachen: „bei Verdacht die Gründe“ statt „drei Gründe“, neuer Titel. Die Übersetzungen hat niemand gegengelesen.
- Meldungen ohne Ergebnis liest die App nicht von selbst vor (das tat sie nie); vorgelesen wird der feste Satz auf den Ergebnissen.
- Neue Motive: `04f-kein-klares-zeichen`, `04g-betrug-kein-netz`, `02e-fragen-kein-netz-in-not`, `06b-bezahlseite-nach-betrug-in-not`, dazu 14g, 14h, 14i (größte Schrift) und 08h (dunkel).

## Offen
1. **Vor dem Hochladen (N3):** Rezept `askhelper` Fassung 4 im Vermittlungs-Dienst veröffentlichen; auf dem Sammelzweig lag zuletzt Fassung 1. Dabei Kosten der hohen Bildgenauigkeit messen.
2. Prüflauf und Fotos auswerten, vor allem Bezahlseite und „Betrug?“ mit den neuen Zeilen bei größter Schrift.
3. „Was bedeutet Schlaganfall?“ zeigt weiter den Notruf (vom Prüfer als hinnehmbar eingestuft).
4. Anschrift und E-Mail in `privacy.html` und `support.html` sind weiter Platzhalter (Inhaber).
