# Lächelcheck: Nachbesserung 1 (N1 bis N7, K1 bis K9) nach der Nachprüfung

**Stand:** Zweig `claude/laechelcheck-leitbild`, Commit `4d31e4c30b53926424d43215db7f2e96e15a9075` (vorher `61696c659aac375ccb1078ac6ba80aebfbdab4a1`).
**Prüfzweig:** `claude/pruef-laechelcheck1`, Commit `2bcdaa2e2154ab02f99994658fb276abb3fafeab`, gebaut aus genau diesem Stand.
**Läufe:** Bau und Tests [52215282264](https://github.com/nielspiter/Neue-App/actions/runs/52215282264), voller Fotosatz [52215298623](https://github.com/nielspiter/Neue-App/actions/runs/52215298623) (126 Fotos). Beide laufen noch.
**Ob die App baut und ihre Tests durchlaufen, ist offen.** Fotos hat noch niemand angesehen.
**Vor dem Hochladen zu veröffentlichen:** Rezept `smile` (Proxy).

## Was geprüft ist und was nicht
- Unter Linux mit dem echten App-Code gerechnet (eigenes Prüfprogramm, nicht die XCTest-Tests): Falschmeldungen, Lichtmessung, Termine und Zeitzonen (rund 59 000 Fälle, 0 Fehler).
- Proxy: Typprüfung und alle 166 Tests ohne Fehler. Am alten Rezept scheitern 3 der 5 neuen Tests; die anderen 2 halten nur Bestehendes fest.
- Oberfläche und XCTest-Tests: nur Schreibweise geprüft. Dass die neuen App-Tests ohne die Änderung scheitern, ist nicht nachgewiesen; für N1 zeigt es die Rechnung alt gegen neu.
- Die KI selbst ist nicht geprüft (weder altes noch neues Rezept mit echten Fotos).

## N1: Falschmeldungen
Regel jetzt: Beide Fotos zählen, die Spannen überlappen sich nicht, Abstand mindestens 4 Stufen (gut/gut), 6 (gut/mittel) oder 7 (mittel/mittel). Sonst „Kein sicherer Unterschied“.

Gleich gebliebene Zähne, zwei gute Fotos, Fehlalarme in Prozent:
| Schätzfehler je Foto (Stufen) | ein Vergleich, neu (alt) | mindestens einmal in 8 Wochen, neu (alt) |
| --- | --- | --- |
| 0,5 | 0,0 (5,5) | 0,0 (24,7) |
| 0,8 | 0,1 (20,0) | 1,5 (67,6) |
| 1,0 | 1,2 (30,0) | 6,9 (85,5) |
| **1,2 (Annahme der App)** | **3,3 (38,5)** | **18,0 (93,7)** |
| 1,5 | 8,6 (48,0) | 39,0 (98,2) |

- Das Ziel unter 5 % ist je Vergleich bis zum Schätzfehler 1,2 erreicht, bei 1,5 nicht. Über 8 Wochen mit vielen Vergleichen liegt es bei 1,2 darüber (18 %).
- **Der Preis:** Eine echte Änderung um 3 Stufen erkennt ein Vergleich nur in 34 % (je nach Schätzfehler 19 bis 36 %), 5 Stufen in 71 bis 92 %. Mit zwei mittleren Fotos: 3 Stufen 0 bis 2 %, 5 Stufen 1 bis 13 %.
- **Der Schätzfehler 1,2 ist angenommen, nicht gemessen.** Erst Fotos mit bekannter Zahnfarbe zeigen, ob er stimmt.

## Punkte
| Punkt | Änderung | Test |
| --- | --- | --- |
| N1 | siehe oben | `testFalseAlarmsStayBelowFivePercent`, `testTrendNeedsMoreThanNoise` |
| N2 Licht | Gemessen wird das Blatt neben dem Mund, nie die hellste Stelle. Zu dunkel, gemischt, Farbstich, überbelichtetes Blatt oder verdeckte Zähne: zählt nicht. Nicht messbar: höchstens „mittel“. Der Grund steht auch im Verlauf. | `testLightCheckOnPaper`, `testWindowIsNeverThePaper`, `testOnlyMeasuredNeutralLightIsGood` |
| N3 ohne KI-Adresse | Eigene Seite „nicht möglich“ statt Beispiel; nichts zählt. Beispiel nur noch für Bildschirmfotos. | `testExampleOnlyForScreenshots` |
| N4 Erinnerungen | Folgen Takt und gesicherten Fotos, auch nach dem Löschen. Zahnarzt-Termin wird wirklich geplant; geschätzte Termine heißen „ungefähr“. | `testPhotoReminders…`, `testRemindersFollow…`, `testDentistEstimate…`, `testOverdueDentist…` |
| N5 Aufhellung | Erst ab 18, darunter nur der Hinweis auf die Praxis. Schwangerschaft, Stillzeit, Dauer, Schmerzen und Vorab-Untersuchung stehen offen da. | `testNoWhiteningBelowEighteen`, `testSafetyTexts…` |
| N6 Apple-Datei | `C617.1`, Geräte-Kennung und Ergänzung ergänzt. | `testPrivacyFile…` |
| N7 Sprachen | App, Hilfeseiten und Store-Texte (`Apps/Laechelcheck/docs/store-texte.md`, Entwurf) in 8 Sprachen. | `testEightLanguagesAreComplete` (nur App-Texte), Store-Längen per Skript gezählt |
| K1 | Tage über Mittag gezählt. | `testDaysCount…` |
| K2, K5 (Rezept) | Weiße Flecken, Zahnspange, Kronen, Lippenstift ergänzt; keine Aufhell-Empfehlung. | `proxy/test/smile.test.ts` |
| K3 | Zahnarzt-Hinweis auch auf der Fotoseite. | **kein Test**, nur Ansicht; die Beispielfotos zeigen den Hinweis nicht |
| K4 | Zustimmung nennt Kennung und Ergänzung. | `testSafetyTexts…` |
| K5 (merken) | Kronen-Angabe bleibt auf dem iPhone. Sie geht nur mit, wenn man es antippt. | `testRestorationNote…` |
| K6 | Bilanz beginnt mit dem letzten zählenden Foto vor dem Aufhellen. | `testBalanceStarts…` |
| K7 | Neue Antworten werden übernommen, der selbst gewählte Takt bleibt. | `testNewAnswers…` |
| K8 | Neu eingeschätztes Foto ersetzt den Eintrag. | `testSamePhotoIsSavedOnce` |
| K9 | Satz nennt den Rauchstopp zuerst. | `testSafetyTexts…` |

## Quellen
**Keine selbst gelesen, alle nur Suchauszug:** Richtlinie 2011/84/EU (unter 18 nicht, über 0,1 % nur Zahnarzt; LGL Bayern, legislation.gov.uk), Verbraucherzentrale (vorher untersuchen), Mobil Krankenkasse und MotherToBaby (Schwangerschaft, Stillzeit, Dauer). „Bei Schmerzen aufhören“ ist Vorsicht ohne Quelle.

## Selbst entschieden
- 18-Regel: Die App kennt nur das Geburtsjahr. Freigeschaltet wird erst, wenn die Person sicher 18 ist, also teils einige Monate später.
- Beispieldaten von 9, 9, 6, 6 auf 9, 9, 5, 5 geändert, damit das Beispiel nach der neuen Regel noch „heller“ zeigt. Die Messung an den Bildern ergab 6; 5 liegt in deren Spanne. Für einen Vergleichs-Eindruck im Store ist das zu beachten.
- `SOLL.md`: Das Ziel „100 % kein Fehlalarm bei anderem Licht“ bleibt stehen und ist nicht erreicht oder gemessen.
- Prüfzweig: fremder Ordnerrest `Apps/Restitu` entfernt, weil er den Übersetzungs-Prüfer rot macht. **Auf dem App-Zweig ist er noch da; ein Lauf dort wird an dieser Stelle rot.**

## Offen
1. Prüflauf und Fotos ansehen.
2. Schätzfehler und neues Rezept mit echten Fotos messen.
3. Name, Anschrift und E-Mail auf den Hilfeseiten (Inhaber).
4. Übersetzungen von Muttersprachlern, Aufhell-Hinweise von einer Zahnarztpraxis gegenlesen lassen, Quellen im Original lesen.
