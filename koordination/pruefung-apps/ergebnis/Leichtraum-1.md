# Leichtraum, Bau 1 nach der Nachprüfung (28.12.2026)

## Stand
- App-Zweig `claude/leichtraum-leitbild`: `60675c8f72b163789caf979e0fd99da004fcef3c` (davor `b1299f32d`: nur die Beispiele zu N4, vor den Wortlisten geschrieben). Ausgang `1061dc0f8c8e65f4ff3d54ed6a8179305ce70dfb`.
- Prüfzweig `claude/pruef-leichtraum1`: `f80947706a33f3f0adec9f1b728260387ba88b14` (nur Rechnerart, Zeitgrenze und App-Liste geändert).
- Prüflauf (Bau und Tests): **52215818606**. Voller Fotosatz (132 Fotos, drei Teile): **52215817759**. Beide gestartet, **Ergebnis bei Übergabe offen**.
- **Die Bildschirme sind noch nie übersetzt worden.** Hier gibt es keinen Mac; geprüft ist bei allen Swift-Dateien nur die Schreibweise.
- **Vor dem Hochladen veröffentlichen: Rezept `declutter`, Fassung 3.** Ohne sie kommt kein Urteil „derselbe Raum“ zurück, die App fragt dann bei jedem Nachher-Foto.

## Was hier schon gelaufen ist
- 26 Tests der Regeln unter Linux (Vorsicht, Raum-Zustand, Uhr, Beispiele) mit Platzhaltern für Kern und Datenbank: ohne Fehler. Darin 300 zufällige Pläne und 120 mal 40 zufällige Schritte.
- Vermittler: 170 Tests ohne Fehler, Typprüfung sauber.
- `check_strings.py`: keine Fehler bei Leichtraum. Das Skript endet trotzdem mit Fehler, weil im Ausgangsstand `Apps/Restitu/Resources` ohne Texte liegt (fremd, nicht angefasst). **Der Teil „Übersetzungen und Proxy“ im Prüflauf wird deshalb rot**; der App-Bau hängt nicht daran.

## Schwere Punkte
| Punkt | Änderung | Test |
| --- | --- | --- |
| N1 | Ohne Adresse öffnet sich statt der Kamera eine Seite „Zurzeit nicht möglich“, auch beim Nachher-Foto. Das Beispiel gibt es als Ergebnis nur noch für automatische Bildschirmfotos. | `testWithoutAServiceTheAppSaysSo`, `testWithoutAServiceNothingComesBackAndNothingCounts` |
| N2 | Nachher- und Vorher-Foto gehen zusammen in einer Anfrage mit (erst nachher, dann vorher), ohne Kern-Änderung. Veränderungen gelten nur bei zwei Fotos und sicher demselben Raum. Zustimmungstext, Datenblatt und Hilfeseite nennen es. | `testAfterPhotoTravelsWithTheBeforePhoto`, `testVerdictNeedsBothPhotos`, Vermittler: Reihenfolge und Wortlaut |
| N3 | Fertig nur, wenn alle Aufgaben abgehakt sind oder der Mensch „Für mich ist der Raum fertig“ tippt. Nicht sicher derselbe Raum: beide Fotos nebeneinander und Frage, vorher wird nichts gespeichert. Raumname in der Kamera, Abzeichen-Knopf fragt nach dem Raum, vorhandenes Nachher-Foto wird nur nach Frage ersetzt. | `testOpenTaskKeepsTheRoomOpen`, `testWithoutComparisonNothingIsClaimed`, `testRandomStepsKeepTheRoomHonest`. **Kein Test** für die Frage-Seiten selbst (nur Fotos). |
| N4 | Regel am Gerät mit Wortlisten in acht Sprachen, zusätzlich im Vermittler. Statt „Entsorgen“ ein Satz, wohin damit, je Land nur Belegtes. Gilt auch für Aufgaben und die geteilte Liste. | `VorsichtTests` (500 vorher geschriebene und 247 später geschriebene Beispiele), Vermittler: „Reisepass, Entsorgen“ wird „Behalten“ |
| N5 | Beim ersten Uhr-Start eine freundliche Frage; ohne Erlaubnis steht in der Uhr „Mitteilungen sind aus, schau selbst nach.“ Bei offener App leiser Ton. | `testFirstTimerAsksOnce`. Ton: **kein Test**. |
| N6 | Der getippte Text steht in der Nachricht an die KI, als Zitat, das keine Anweisung sein kann. | `testTypedTextLeavesTheApp` und Vermittler-Test mit derselben Datei `AnfrageMitText.json`. **Lücke:** Das Einsetzen des Textfelds macht der Kern; diesen Schritt stellt der Test nach. |

Die zweite Beispielliste lag beim ersten Versuch 46-mal von 247 daneben; danach wurden die Wortlisten ergänzt. Bei neuen Wörtern sind also Lücken zu erwarten; dort hilft nur die Meldung der KI.

## Sprachen und kleine Punkte
| Punkt | Änderung | Test |
| --- | --- | --- |
| Sprachen | Texte, Kamera-Satz, Beispiele, Hilfeseiten und Store-Texte in acht Sprachen. Von mir übersetzt, **nicht von Muttersprachlern gelesen**. | `testAppSpeaksEightLanguages`, `testExamplesExistInEveryLanguage` |
| K1 | Apple-Angaben: C617.1, Geräte-Kennung, getippter Text | `testPrivacyFileNamesWhatIsSent` |
| K2 | gleiche Namen bekommen eine Nummer | `testSameNamesCanBeDecidedSeparately` |
| K3 | neue Aufgabe oder zurückgenommener Haken öffnet den Raum wieder | `testUntickingOrAddingReopensAFinishedRoom` |
| K4 | „Keine Aufgaben mehr im Plan“; Streichen lässt keine Zone verschwinden | `testEmptyPlanIsNotCalledDone`, `testStrikingDoesNotMakeZonesDisappear` |
| K5 | Uhr übersteht das Ende der App; Schließen nach Ablauf zählt die Zeit | `testTimerSurvivesTheEndOfTheApp`, `testElapsedTimeCounts` |
| K6 | Erinnerung folgt neuem Warum und leerem Plan; bei Ablehnung Grund und Weg in die Einstellungen | `testDailyReminderOnlyPromisesWhatIsThere` |
| K7 | Abzeichen nennt die Pausentage | `testStreakBadgeMentionsRestDays` |
| K8 | Rückfragen vor Raum löschen (mit Zahl der losgelassenen Dinge), Nachher-Foto löschen, Fragebogen neu | **kein Test**, auch kein Foto |
| K9 | Liste „Was immer bleibt“ unter „Ich“, einzeln und ganz löschbar; höchstens 300 Zeichen gehen mit | `testKeepListCanBeSeenAndCleared`, `testOnlyWholeNamesAreSent` |
| K10 | Datenschutz- und Hilfeseite neu, „Werte“ entfernt; Name, Anschrift, E-Mail bleiben Platzhalter | `testPrivacySentenceNamesEverything` (Satz in der App); Seiten von Hand gegen App-Namen abgeglichen |
| K11 | Vorlesen in der Sprache der App | `testVoiceSpeaksTheLanguageOfTheApp` |

## Entscheidungen
- Quellen zu N4 sind **alle „nur Suchauszug“**; die Seiten ließen sich hier nicht öffnen. Italien (Medikamente) nur aus zweiter Hand. Batterien in AT, GB und PT, Geräte außerhalb von DE: „örtliche Sammelstelle fragen“. Liste in `APP.md`.
- „Entsorgen“ bleibt als Wahl des Menschen möglich, die App schlägt es bei diesen Dingen nur nie vor. Eigene Aufgaben behalten ihren Wortlaut, der Satz steht dabei.
- Nachher-Foto in zwei Schritten: Die Auswertung mit nur einem Foto, die der Kern beginnt, wird vor dem Versand angehalten. Dass dabei nichts hinausgeht, ist aus dem Kern-Code gelesen, **nicht gemessen**.
- Nach einem Fehler führt „Neues Foto“ des Kerns zu einem einzelnen Nachher-Foto: Dann fragt die App und behauptet keine Veränderung.
- „Was immer bleibt“ steht unter „Ich“ nur, wenn etwas darin ist.
- Kleines iPhone: Das Foto-Skript kennt nur ein Gerät. Eine Testfassung zeigt acht Seiten in 375 mal 667; Seiten, die sich darüberlegen (Uhr, Ergebnis, Bezahlseite), sind so **nicht** klein zu sehen.

## Offen
- Beide Läufe ansehen, Baufehler beheben, alle Fotos ansehen.
- Rezept `declutter` Fassung 3 veröffentlichen; danach Vergleich und Vorsicht mit echten Fotos prüfen (bisher keine echte KI-Antwort gesehen).
- Name, Anschrift und E-Mail auf den Hilfeseiten (Inhaber); Muttersprachler; Quellen im Original.

## Für andere gemeldet
- Vermittler, gemeinsamer Teil: `languageName` kennt Niederländisch und Polnisch nicht, die KI antwortet dort englisch. Leichtraum hat eine eigene Liste; andere Apps mit diesen Sprachen sind wahrscheinlich betroffen.
- `Apps/Restitu/Resources/verfahren.json` (Commit `d09dd4ced`) lässt `check_strings.py` auf allen Zweigen mit diesem Stand scheitern.
