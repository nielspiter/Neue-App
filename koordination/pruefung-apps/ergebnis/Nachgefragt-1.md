# Nachgefragt (Klarilo), Bau-Lauf 1, 28.12.2026

## Stand
- App-Zweig `claude/kichat-leitbild`, Commit `79e3723d5` (vorher `449e6f85b`), gepusht.
- Prüfzweig `claude/pruef-nachgefragt1`: CI-Lauf **52198005003**, voller Fotosatz **52198005014**, bei Übergabe noch nicht fertig. **Ob die App auf dem Mac baut, ist damit noch offen.**
- Kern `Packages/PhotoCore` und gemeinsame Skripte unverändert. Im Proxy nur das Rezept `askhelper` und sein Test.

## Vor dem Hochladen
1. **N3:** Rezept `askhelper` **Fassung 3** aus diesem Zweig im Vermittlungs-Dienst veröffentlichen, **bevor** die App hochgeladen wird. Auf dem Sammelzweig liegt noch Fassung 1. Nichts davon ist veröffentlicht.
2. Dabei die Kosten von `detail: "high"` messen (k9).
3. Anschrift und E-Mail in `docs/nachgefragt/privacy.html` und `support.html` sind weiter Platzhalter (Inhaber).

## Was geprüft wurde und wie
| Prüfung | Wo | Ergebnis |
|---|---|---|
| Proxy-Tests, Typprüfung | hier, Node 22 | 107 von 107, davon 15 zu `askhelper`; Typprüfung ohne Meldung; der gleiche Schritt im CI-Lauf ist ebenfalls grün |
| `scripts/check_strings.py` | hier | ohne Fehler |
| `SafetyNetTests` und `AskFlowTests` | hier, Swift für Linux, **mit Ersatz-Bausteinen** für Kern, UIKit und XCTest | 1989 Einzelprüfungen, 0 rot; ohne die zwei Foto-Tests |
| App und Rezept gleich? | 677 Nachrichten in beiden | 0 Unterschiede |
| Ansichten (SwiftUI), Foto-Texterkennung, alte Tests in `NachgefragtTests` | nur CI-Lauf oben | offen |

Die neuen Tests benutzen neue Bausteine und lassen sich am alten Stand nicht übersetzen. Dass jeder ohne die Änderung scheitert, ist darum nicht vorgeführt.

## Zahlen zum Betrugs-Netz (nur das feste Netz, ohne KI)
| Sammlung | Betrug | übersehen | harmlos | Fehlalarm |
|---|---|---|---|---|
| Deutsch | 60 | 0 | 60 | 1 |
| Englisch | 60 | 0 | 60 | 1 |
| FR, ES, IT, PT, NL, PL (je) | 12 | 0 | 10 | 0 |
| Zusatzrunden | 149 | 0 | 156 | 2 |

**Wichtig zum Lesen:** Diese Nullen gelten erst **nach** Nachbesserung an genau diesen Nachrichten. Alle Nachrichten sind selbst geschrieben, nach bekannten Mustern, keine gesammelten Originale.
- Erste Messung vor Nachbesserung: Deutsch 5 von 60 übersehen, Englisch 4 von 60, Spanisch 1 von 12, sonst 0.
- Sechs Runden mit neuen, dem Netz unbekannten Nachrichten, übersehen: 16/30, 11/20, 13/20, 17/20, 13/20 (Runde 5 absichtlich ausgefallen), 12/40 (typische Muster, 8 Sprachen).
- Eine weitere Nachricht („Hi, is this Dr. Lee?“, falsche Nummer als Einstieg) wird nicht erkannt und steht **nicht** in der Sammlung.
- Folgerung: Neue Formulierungen übersieht ein festes Netz oft. Es ist die Untergrenze; die KI bleibt die zweite Schicht, und die App gibt nie Entwarnung.
- Alle vier Fehlalarme sind „Unklar“ wegen eines Links zu einer unbekannten Seite (Fotoalbum, Vereinsfest).

## Punkte
| Punkt | Änderung | Test |
|---|---|---|
| N1 | 44 Merkmale in 8 Sprachen (`netz/regeln.py` erzeugt App **und** Rezept); liest auch Text auf Fotos; strengeres Urteil gewinnt; „Wohl harmlos“ heißt jetzt „Nichts Auffälliges gefunden“; Zusagen wie „ist sicher“ werden entfernt; Hilfeblatt und Vertrauensperson bei jedem Urteil | `testNetFindsEveryKnownScam`, `testNetRarelyAlarms…`, `testStricterVerdictWins…`, `testSafeIsNeverAVerdict`, 6 im Rezept |
| N2, N8 | Notfall und Krise am Text, schon beim Schreiben; vor Zustimmung, Netz und Bezahlseite; zählt nicht; bleibt, was auch die KI sagt | `testEmergencyAndCrisisComeBeforeConsentNetworkAndPaywall`, `testAlertsStayWhateverTheAISays` |
| N3 | nur festgehalten, siehe oben | – |
| N4 | kein Beispiel mehr als Antwort, sondern ehrliche Meldung; Netz und Notruf arbeiten | `testWithoutServiceThereIsNoMadeUpAnswer` |
| N5 | Pausen löschen nichts; „Sprechen“ hängt an | `testNothingSpokenIsLostAfterAPause` |
| N6, N7 | „Nichts zahlen, nichts antippen“ steht bei „Vorsicht“ und „Unklar“ fest da; mit Unsicherheit und Rat zu Fachleuten vorgelesen und geteilt | `testFixedAdviceUncertaintyAndExpertsAreReadAloud` |
| N9 | PIN, TAN, Passwort, IBAN, Karten-, Steuer-, Ausweisnummer werden im Text zu „•••“, vor Speichern, Senden, Teilen; Hinweis bei Fotos | `testSecretsAreMasked`, `testFraudQuestionIsCheckedMaskedAndStaysStrict` |
| N10 | Betrugsfragen unter „Fragen“ laufen durch dasselbe Netz und werden zur Prüfung | `testFraudQuestionsGoThroughTheNet…` |
| k1, k2 | Zeiten je Krisentelefon (Italien 9 bis 24 Uhr); Notruf nach Länderliste, sonst „örtlicher Notruf“ | `testCrisisLines`, `testEmergencyNumberFollowsTheCountry` |
| k3 | mehr Krisen-Sätze, 8 Sprachen | `testCrisisCheckFindsClearWordsOnly` |
| k4 | mit N5 | mit N5 |
| k5 | geht ein Foto nicht, wird nichts geschickt, es kommt ein Hinweis | `testNoPhotoIsDroppedSilently` |
| k6, k10 | „Alle Antworten löschen“ bricht laufende Frage ab; „Abbrechen“ beim Warten | `testCancelledQuestionLeavesNothingBehind` |
| k7 | Kennung, Datum, Notrufnummer in Zustimmung und Datenschutzseite; „Zettel“, „Prüfen“ dort ersetzt | nur Text |
| k8 | „Nochmal einfacher“ zählt nicht, wenn die strengere Fassung bleibt; „Andere Fassung“ führt nie zu einem milderen Urteil | `testMilderRewriteIsNotCounted`, `testPreviousVersionIsNeverMilder` |
| k9 | Rezept verlangt hohe Bildgenauigkeit | im Rezept-Test |

## Geänderte vorhandene Tests (bitte ansehen)
- Notruf ohne bekanntes Land: früher 112, jetzt keine Nummer (laut Auftrag).
- Vorlese-Reihenfolge: zwei Erwartungen um die neuen festen Sätze ergänzt.
- Rezept: Frage mit Urteil „caution“ wurde früher zu „none“, jetzt zur Prüfung (N10). „unclear“ bleibt „none“.

## Entscheidungen
- Link zu unbekannter Seite allein: „Unklar“, nicht „Vorsicht“.
- Ohne KI: bei Verdacht feste Prüfung mit „nur auf dem iPhone geprüft“; ohne Verdacht eine Meldung, nie „nichts gefunden“.
- Notfall ohne Zustimmung: Notruf steht da, die Zustimmung öffnet sich erst mit „Trotzdem Klarilo fragen“.
- Eine verdächtige Nachricht mit vorgespieltem Unfall gilt im Betrugs-Check nicht als eigener Notfall.
- Geheime Angaben werden ohne Nachfrage unkenntlich gemacht (weniger Knöpfe); ein Hinweis steht bei der Antwort.
- Gespeicherte alte Antworten bleiben unverändert, gezeigt werden sie nach den neuen Regeln.
- Notrufnummern ohne Beleg weggelassen: SG, KR, IN, IL, TW, PA, DO, ZA. Belege stammen aus einer Websuche vom 28.12.2026, nicht aus Testanrufen.

## Offen
- Beide GitHub-Läufe auswerten; Fotos vor allem 02d (Notfall), 04, 04f, 12 und 16b wegen der neuen festen Sätze.
- Geheime Angaben auf Fotos werden nicht unkenntlich gemacht, nur der Hinweis steht da. Auch im Text ist die Erkennung nicht lückenlos.
- Texterkennung auf Fotos: Polnisch und Niederländisch sind nicht als eigene Sprache eingestellt. Gibt der Simulator keinen Text zurück, überspringt sich der Foto-Test; dann bleibt das am iPhone zu prüfen.
- Sprechen mit echten Pausen und die Güte der KI sind nicht am Gerät geprüft.
- Neue Texte in 8 Sprachen sind nicht von Muttersprachlern gegengelesen. Store-Text in FR, ES, IT, PT, NL, PL sagt noch „Zettel“ (fiche, nota …), die App „Antworten“.
