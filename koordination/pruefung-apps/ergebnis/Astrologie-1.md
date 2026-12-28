# Astrologie (Aspekta): Nachbesserung 1 nach der Funktionsprüfung vom 28.12.

**Stand:** Zweig `claude/astrologie-leitbild`, Commit `69f0278f4ca4ce0fdaa586819e4cff96ace74b23` (vorher `a94e3839237ef00db7c1dd743a01cc67f3463c54`).
**Prüfzweig:** `claude/pruef-astrologie1`, Commit `6b4eaa5b8fa272eda65ec14fbcd881e5e2e7c354`, gebaut aus `3fde30fd91845b5cb00e685bd542a0e00ac67951`. Danach kam auf dem App-Zweig nur noch eine Textberichtigung in `support.html` dazu.
**Läufe:** Bau und Tests [52205550402](https://github.com/nielspiter/Neue-App/actions/runs/52205550402), voller Fotosatz [52205565074](https://github.com/nielspiter/Neue-App/actions/runs/52205565074).
Bei Übergabe waren beide gerade gestartet. **Ob die App baut und die Tests durchlaufen, ist offen.**

## Was geprüft ist und was nicht
- Übersetzungen (`check_strings.py`): in Ordnung.
- Unter Linux mit Swift gebaut und ausgeführt, mit eigenem Prüfprogramm (nicht mit den XCTest-Tests selbst): Krisen-Sätze, Altersgrenze, Zeitumstellung, Texte der Prüfnotiz, Vorbelegung der Person. Ohne Fehler.
- Geänderte Swift-Dateien: nur die Schreibweise geprüft, die Oberfläche ist noch nie übersetzt worden.
- `NachbesserungTests` ist noch nirgends gelaufen. Nicht geprüft wurde auch, ob die neuen Tests ohne die Änderung wirklich rot sind; einige verwenden neue Bausteine und ließen sich im alten Stand gar nicht bauen.
- Himmelsrechnung, Kern, Proxy und gemeinsame Skripte sind unverändert.

## Punkte
| Punkt | Änderung | Test (`NachbesserungTests`) |
| --- | --- | --- |
| M1 Beispiel als Ergebnis | Beispiel nur noch mit Foto-Startargument `-shotScan`. Ohne Adresse kommt die Meldung, dass nichts verschickt wurde; kein Eintrag, keine Gratis-Auswertung verbraucht. „Das Foto ging an einen KI-Dienst“ steht nur nach echtem Versand. | `testTheExampleIsOnly…`, `testOwnPhotoWithoutService…` (ganzer Ablauf), `testTheMessageSays…` (8 Sprachen) |
| K3 Hilfe | Wortliste stark erweitert, auch Umstellungen und fehlende Akzente. Dazu immer eine leise Zeile „Dir geht es nicht gut?“ beim Eintragen und im Profil. Keine neue Nummer, nur das schon geführte findahelpline.com. | `testCrisisSentences…`, `testHelpIsAlways…` |
| K1 Letzter Standort | Kopf von „Himmel“ sagt bei altem Standort „Letzter Standort“. | `testTheSkyHeader…` |
| K2 Prüfnotiz | Prüfnotiz und Hilfeseite nennen jetzt die sichtbare Zeile, „Tiefer schauen“ und „So gerechnet“. | `testTheReviewNote…` |
| K4 Datenschutz-Datei | `C617.1` ergänzt. | `testPrivacyFile…` |
| K5 16. Geburtstag | Gilt ab Mitternacht statt erst ab der Uhrzeit. | `testSixteenFrom…` |
| K6 Zeitumstellung | Unter dem Ort steht der gerechnete Zeitversatz; doppelte und fehlende Uhrzeiten werden genannt. | `testClockChanges…` |
| K7 Sicherung, Export | Im Profil, auf Datenschutz- und Hilfeseite erklärt: eigene iPhone-Sicherung, Export nur zum Nachlesen. | `testBackupAndExport…` |
| K8 Person ändern | „Ändern“ beim Vergleich, Formular ist vorbelegt. | `testAPersonCanBeChanged` |

**Krisen-Sätze in Zahlen:** Von 110 Sätzen in 8 Sprachen erkannte die alte Liste 24, die neue alle 110. Von 34 Alltagssätzen meldete die alte 3 falsch, die neue keinen. Diese Zahlen sind geschönt: Sätze und Liste stammen von mir, und die Liste wurde an diesen Sätzen nachgebessert. Aussagekräftiger ist eine zweite Probe mit 35 neuen Sätzen vor der letzten Erweiterung: 19 erkannt, 16 nicht. Danach wurden die meisten davon ergänzt. Es wird also weiter Sätze geben, die sie nicht erkennt; deshalb die immer sichtbare Zeile. „Ich will nicht mehr“ allein löst absichtlich nichts aus, weil es zu oft Alltag ist.

## Entscheidungen
- K2: Texte an die App angepasst, nicht die Startseite umgebaut.
- K6: Die App nennt den Versatz, bietet aber keine Auswahl. Bei einer doppelten Uhrzeit ist die andere Stunde damit nicht erreichbar (steht auf der Hilfeseite).
- K7: Nur erklärt, kein Wieder-Einlesen gebaut.
- Zwei neue Fotos: `11-profil-hilfe`, `10-vergleich-aendern`. Für das erste springt die Profilseite nur beim Fotografieren zur Mitte.

## Offen
- Beide Läufe auswerten, dann die Fotos ansehen (besonders die zwei neuen).
- Westdeutschland Sommer 1945: Das iPhone rechnet mit UTC+3, dort galt UTC+2. Jetzt sichtbar und auf der Hilfeseite erklärt, aber nicht automatisch berichtigt.
- Neue Texte und Krisen-Wörter hat in keiner Sprache jemand mit dieser Muttersprache gegengelesen.
- `privacy.html` und `support.html` sind nur auf dem App-Zweig geändert, noch nicht veröffentlicht.
- Inhaber: Name, Anschrift und E-Mail auf diesen beiden Seiten.
- Echte KI und echtes iPhone: nichts geprüft.
