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

Ehrlich dazu: Die Nullen nach der Nachbesserung sagen nichts über neue Nachrichten. Aussagekräftig ist nur eine erste Messung. **Berichtigt:** Meine Schätzung (jede sechste bis achte rutscht durch) war zu günstig; mit fremden Nachrichten maß der Prüfer **77 % erkannt**, fast jede vierte rutscht durch (siehe Lauf 3). Auch diese Zahlen sind eher geschönt, denn der Prüfbericht nannte einige übersehene Beispiele schon vor dem Schreiben der Regeln, und die 32 neuen Nachrichten stammen von derselben Stelle wie die Regeln. Eine Nachmessung mit fremden Nachrichten ist nötig. Im bisherigen Bestand bleiben 4 bekannte Fehlalarme (Fotoalbum- und Vereins-Links, DE und EN).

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

---

# Bau-Lauf 3, 28.12.2026 (M1 und k17 bis k21)

## Stand
- App-Zweig `claude/kichat-leitbild`, Commit `8bb8a9588845e98fea73d1c6800229f8c8ba1abd` (vorher `2a29e2933`), gepusht.
- Prüfzweig `claude/pruef-nachgefragt3`, Commit `ecfe2379f`: Prüflauf **52203587150**, voller Fotosatz **52203595802**, beide bei Übergabe nicht fertig. **Ob dieser Stand auf dem Mac baut, ist offen**; die Ansichten sind nur auf Schreibfehler geprüft und nicht angesehen.
- Alte Läufe 52200707005, 52200718080 und 52198005014: kein App-Bau hatte begonnen, abgebrochen (alle drei stehen auf „cancelled“).
- 52198005003 (Stand Lauf 1) baute mit Xcode, 1 von 72 Tests rot: genau k21.

## Wie gut erkennt das Netz fremde Nachrichten?
| Messung | Betrug übersehen | harmlos mit Fehlalarm |
|---|---|---|
| **Prüfer, fremde Nachrichten, Stand Lauf 2** | **14 von 60 (77 % erkannt)** | 1 von 61 |
| Dieselben, nachdem die Regeln sie kennen | 0 von 60 | 0 von 61 |
| Eigene neue Nachrichten, erste Messung mit den neuen Regeln | 5 von 20 (75 % erkannt) | 0 von 21 |
| Dieselben nach Nachbesserung | 0 von 20 | 0 von 21 |

**Einordnung:** Die Nullen belegen nichts über neue Nachrichten. Beide ersten Messungen liegen bei rund drei Vierteln; besser ist das Netz bei fremden Nachrichten auch nach Lauf 3 nicht belegt. In App, Store-Texten und Hilfe steht keine Trefferquote. Deshalb trägt der feste Satz die Sicherheit, nicht das Netz.

Notfall und Krise, eigene neue Sätze, erste Messung: 3 von 10 Notfällen und **6 von 10 Krisensätzen übersehen**, 2 von 18 harmlosen falsch; danach ergänzt. Auch hier trägt die immer sichtbare Zeile (k17), nicht die Wortliste.

## Je Punkt
| Punkt | Änderung | Test |
|---|---|---|
| M1 | „Nichts zahlen, nichts antippen. Keine Daten, Codes oder Karten herausgeben. Rufen Sie selbst an: unter einer Nummer, die Sie schon kennen, nicht der aus der Nachricht.“ in 8 Sprachen; ein Satz für jedes Ergebnis, jede Meldung ohne Ergebnis und die Bezahlseite nach einer Frage; gleicher Wortlaut im Rezept | `testFixedAdviceNamesDataCardsAndAKnownNumberInEveryLanguage`, `testFixedAdviceStandsOnEveryResultExactlyOnce` |
| k17 | „In Not? 112 anrufen“ und „Seelische Not? 116 123 anrufen“ (Nummern des Landes) auf der Zustimmungs-Seite, beim Warten, auf jeder Antwort ohne Notfall-Kasten, bei Meldungen und Bezahlseite. Bei Fragen fest unten, bei sehr großer Schrift unter der Antwort. Nur Nummern, die die App schon führt; sonst das Verzeichnis findahelpline.com. Italien mit Uhrzeit | `testUnclearInAPlainQuestionBecomesACheckAndCalmAnswersKeepTheNeedLine`, `testCrisisLines`; Sitz der Zeilen nur über Fotos |
| k18 | Alle sechs genannten Alltagssätze lösen nichts mehr aus; alle früheren Notfall- und Krisensätze werden weiter erkannt | `testUsualWordsForEmergencyAndCrisis` (87 / 62 / 79 Sätze) |
| k19 | „482913 ist Ihr Bestätigungscode“, „G-482913 is your …“, Code mit SMS oder Bank im selben Satz, sechsstelliges „Der Code ist …“ geschwärzt; Tür- und Fehlercodes bleiben | `testOnlyRealSecretsAreMasked` |
| k20 | „Unklar“ der KI in einer gewöhnlichen Frage wird als Prüfung gezeigt, mit festem Rat. Ohne Antwort steht der Rat auch unter „Fragen“, eingeleitet mit „Geht es um eine Nachricht, einen Anruf oder Besuch, der Ihnen komisch vorkommt?“ | `testUnclearInAPlainQuestion…`, Rezept-Test |
| k21 | `testSchemaSampleScamDecodes`: letztes Stück `careful`, vorletztes `todo.1` | selbst |
| 14 Nachrichten | 12 neue allgemeine Merkmale (u. a. Zugang neu freischalten, anderes Konto für Miete, Fremde am Computer, Kaution, Abstellen plus zahlen) | Sammlung in App- und Rezept-Test |

Nebenbei gefunden: „Tabletten“ galt als Gerät (Tablet) und konnte einen Notfallsatz unterdrücken; behoben.

## Was hier geprüft wurde
- Proxy-Tests 109 von 109, Typprüfung ohne Meldung, `check_strings.py` ohne Fehler.
- `SafetyNetTests` und `AskFlowTests` unter Swift für Linux mit Ersatz-Bausteinen: 3252 Einzelprüfungen, 0 rot, ohne Foto-Tests. `NachgefragtTests` (darin M1 je Sprache und k21) läuft erst im Prüflauf.
- App und Rezept: 677 und 593 Texte, 0 Unterschiede im Urteil.

## Entscheidungen
- Der Rezept-Test „Nachschritt hält Modus und Urteil zusammen“ erwartete, dass „unklar“ in einer Frage verworfen wird. k20 verlangt das Gegenteil; er prüft jetzt beides (harmlos bleibt Frage, unklar wird Prüfung).
- Auf einem Prüf-Ergebnis stehen die Notruf-Zeilen am Ende der Seite, damit Urteil und fester Rat oben bleiben. Dort muss man also rollen.

## Offen
1. **Vor dem Hochladen (N3):** Rezept `askhelper` **Fassung 5** im Vermittlungs-Dienst veröffentlichen.
2. Fotos ansehen: Der feste Satz ist deutlich länger. Vor allem `04-vorsicht`, `06b`/`06c` Bezahlseite, `10-antwort` (unten zwei Zeilen mehr), `02c` und `14j` Zustimmung, `02f` und `14k` Warten, auch auf kleinen iPhones.
3. Neue Übersetzungen hat niemand gegengelesen.
4. Anschrift und E-Mail in `privacy.html` und `support.html` weiter Platzhalter (Inhaber).
