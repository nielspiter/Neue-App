# Die Optimierungs-Schleife (wiederkehrende Anweisung)

Auftrag des Inhabers (Niels, 2026-11-28): Jede App soll in ihrer Nische besser sein als die beste bestehende
App. Eingereicht wird erst, wenn das belegt ist. Einreichen ist kein Zeitdruck. Diese Datei gilt für jeden
Arbeitsstrang, der an einer App, am Kern oder an den Tests arbeitet.

## Reihenfolge

1. Engpässe zuerst (Kern, Bauserver), damit alle Apps gleichzeitig vorankommen.
2. Alle Apps schnell auf ein gutes Grundniveau (70 Punkte), Feinschliff danach in Runden. Vorgabe des Inhabers: alle
   30 werden gebaut. Für die Fokus-Gruppe (5 bis 8 Apps) wird zuerst die Zahlungsfrage geklärt (Bedarfsblatt).
   „Zurückstellen“ oder „zusammenlegen“ ist ein erlaubtes Ergebnis einer Runde; es entscheidet der Inhaber.
3. Einreichen erst ab 85 Punkten und ohne offenen Pflichtpunkt (siehe `docs/MESSLATTE.md`).

## Die sechs Schritte jeder Runde

1. **Markt lesen.** Berichte in `docs/branche/` lesen und bei Bedarf auffrischen: Konkurrenz-Apps der Nische,
   Bewertungen (App Store, Reddit, Foren), Rangfolge, Lücke. Lehren aus verwandten Nischen übernehmen.
2. **Soll-Konzept schreiben oder schärfen.** `Apps/<Name>/SOLL.md` nach `docs/SOLL_VORLAGE.md`: Zielperson,
   Konkurrenz, Pflicht, Vorsprung, Vermeiden, Prüfpunkte, Stand.
3. **Bauen.** Die Lücke zwischen Ist und Soll schließen. Nur eigene Dateien der App; Wünsche an den Kern in
   `Apps/<Name>/APP.md` unter „Wünsche an den Kern“.
4. **Testen.** Vier Stufen:
   - Stufe 1 Technik: `.github/workflows/qualitaet.yml` (Rundgang-Roboter im Simulator, Berichte in `docs/qualitaet/`).
   - Stufe 2 KI-Qualität: Testfotos mit bekannter richtiger Antwort gegen das Rezept im Proxy.
   - Stufe 3 Simulierte Nutzer: fünf Rollen (eiliger Neuling, Abo-Skeptiker, Kenner der Nische, große Schrift und
     Bedienhilfen, Apple-Prüfer) sehen die Bildschirmfotos gegen `SOLL.md` und `docs/MESSLATTE.md` durch. Ein
     zweiter, unabhängiger Durchgang bestätigt jeden Befund am Foto. Nur bestätigte Befunde werden Aufgaben.
   - Stufe 4 Echte Menschen: nur mit Freigabe des Inhabers (Umfragen, TestFlight-Link, Foren).
5. **Lernen und übertragen.** Jeden Befund einstufen:
   - *Allgemein* (gilt für jede Foto-KI-App): im Kern lösen, neuer Prüfpunkt in `docs/MESSLATTE.md` Teil A.
   - *Nische* (gilt für verwandte Apps): Prüfpunkt in `docs/MESSLATTE.md` Teil B der Gruppe.
   - *Einzeln*: in `SOLL.md` der App.
6. **Messlatte anheben.** Was diese Runde gerade gereicht hat, wird Pflicht. Punktzahl der App in `SOLL.md`
   neu berechnen. Dann wieder Schritt 1.

## Übertragen, aber nicht gleichmachen (Apple-Regel 4.3)

Jede Erkenntnis gilt für die App, aus der sie stammt, und wird für alle anderen geprüft. Übertragen wird das
**Was** (die Funktion, die Regel, der Schutz), nicht das **Wie** (Aussehen, Anordnung, Ablauf, Wortlaut).

- Vor jeder Übertragung `docs/VARIANTEN.md` lesen: Jede App behält ihre zugeteilte Aufbau-Variante.
- Lösungen im Kern kommen in mehreren Ausführungen (`LayoutVariants`), nicht als ein Bildschirm, der in 30 Apps
  gleich aussieht. Beispiel Zustimmung vor dem ersten Foto: gleiche Aussage, aber je App eigener Text, eigener Platz
  im Ablauf und eigenes Aussehen.
- Texte je App eigen formulieren, nie denselben Satz in mehrere Apps kopieren.
- Unterschiede müssen schon vor der Bezahlseite sichtbar sein (Start, Kamera, Ergebnis).
- Nach jeder Übertragung prüfen: Sehen zwei Apps an dieser Stelle jetzt gleich aus? Wenn ja, eine von beiden ändern.
  Das ist Sperrpunkt A20 der Messlatte.

## Über 85 hinaus: klüger statt teurer

85 ist die Schwelle zum Einreichen, nicht das Ziel. Höhere Stufen gibt es nur gegen Beleg (`docs/MESSLATTE.md`).
Die Hebel, nach Wirkung je Aufwand geordnet:

1. **Kern zuerst.** Jeder allgemeine Punkt wird einmal gelöst und hebt alle Apps.
2. **Genauigkeit messen statt schätzen.** Je App ein Zielwert und mindestens 20 Testfotos mit Fallen. Die
   KI-Anweisung wird in einer eigenen kleinen Schleife verbessert: Variante schreiben, gegen die Testfotos messen,
   nur behalten, was besser ist. Das ist billig (Cent je Lauf) und trifft Beschwerde Nummer eins der Branche.
3. **Blindvergleich mit dem Besten.** Unser Ergebnis-Bildschirm neben dem des stärksten Konkurrenten (Store-Foto),
   ohne Namen. Erst urteilen simulierte Nutzer und das zweite Modell, dann echte Menschen. Verlieren wir, wird der
   Grund zum Pflichtpunkt.
4. **Rückmeldung in der App.** Unter jedem Ergebnis „War das richtig?“ mit einem Tipp; bleibt lokal und fließt nur
   mit Zustimmung über TestFlight-Feedback oder später anonym zurück. Daraus werden neue Testfotos-Fälle.
5. **Echte Menschen, in drei Stufen** (alles Bezahlte und alles in seinem Namen nur mit vorherigem Ja des Inhabers):
   - *kostenlos:* TestFlight-Link für Bekannte; Rückmeldungen mit Bildschirmfoto und Abstürze werden automatisch
     über die App-Store-Connect-Schnittstelle als Aufgaben eingelesen (`rueckmeldungen.yml`); kurzer Fragebogen je
     App, dessen Antworten in einer Tabelle landen und ausgelesen werden.
   - *klein bezahlt:* Vergleichstests ohne Installation (Bildschirmfotos, Bezahlseite, Store-Seite) mit 20 bis 50
     Personen der Zielgruppe.
   - *groß bezahlt:* Nutzertests mit Video, nur für Apps über 85.
   Anbieter und Preise: `docs/branche/07-menschen-tests.md`. Empfehlung: TestFlight-Link (kostenlos), Prolific-Umfrage
   mit Bildschirmfotos (rund 45 $ je App), TestFi-Videos (30 bis 60 $ je App), Userbrain nur für 3 bis 5 Apps.
   Mechanical Turk gibt es seit 30.09.2026 nicht mehr.
6. **Nach der Veröffentlichung:** Apples kostenlose A/B-Tests der Store-Seite, Bewertungen, Bindung, Umwandlung.

Jede Rückmeldung von außen läuft wie jeder andere Befund durch Schritt 5 (einstufen: allgemein, Nische, einzeln) und
landet in Messlatte oder `SOLL.md`. Dabei gilt die Varianz-Regel.

## Das gilt ab sofort (aus dem Maßnahmenkatalog)

Der ganze Katalog (95 Maßnahmen) steht im Konzept-Dokument. Diese sind feste Regel:

1. **Unabhängiger Prüfer.** Die Punktzahl einer App zählt erst, wenn ein Strang sie bestätigt hat, der die App nicht
   gebaut hat. Er nimmt auch die Soll-Punkte ab (keine leichten Ziele). Selbstnoten heißen bis dahin „vorläufig“.
2. **Angreifer-Prüfer.** Vor jeder Bestätigung über 85 versucht der Prüfer gezielt, die App zu Fehlern zu bringen
   (falsches Motiv, mehrere Dinge, schlechtes Licht, Abbruch mitten im Ablauf).
3. **Genauigkeit:** je App Zielwert, mindestens 20 Testfotos mit Fallen (`qa/testfotos/faelle.json`), dasselbe Foto
   fünfmal (Streuung), Anweisungs-Schleife (Variante schreiben, messen, nur Besseres behalten). Eine Änderung am
   Rezept, die ungenauer ist als der letzte Stand, wird nicht eingespielt.
4. **Fotoprüfung auf dem iPhone** vor dem Senden (unscharf, dunkel, kein Motiv) und **„War das richtig?“** unter
   jedem Ergebnis: beides Kern-Aufträge, jeweils in mehreren Ausführungen.
5. **Konkurrenz-Bewertungen:** einmal im Monat die neuesten 1- und 2-Sterne-Bewertungen der drei stärksten
   Konkurrenten je Nische lesen; daraus Vermeiden-Punkte.
6. **Blindvergleich:** Ergebnis-Bildschirm gegen den des Besten, ohne Namen, erst simuliert und mit Zweitmodell.
7. **Ähnlichkeit messen:** Bildschirmfotos und Sätze aller Apps gegeneinander prüfen; zu ähnliche Paare sind A20.
8. **Erkenntnis-Register** `docs/ERKENNTNISSE.md`: jede Lehre mit Quelle, Einstufung und Stand je App.
9. **Reihenfolge nach Hebel:** zuerst alles, was Freigabetest, Sperrfehler oder die Zahlungsfrage einer Fokus-App
   klärt; danach Punktgewinn mal Zahl der betroffenen Apps, geteilt durch Aufwand.
10. **Fotosätze trennen:** Entwicklung, verdeckte Freigabe, Praxis (`docs/MESSLATTE.md`, Fassung 3.0). An
    Freigabe-Fotos wird nie verbessert.
11. **Prüfer urteilen zuerst getrennt.** Erst danach sehen sie die Befunde der anderen.
12. **Konzept-Gegenlesen.** Bei jeder neuen Fassung der Messlatte oder dieser Datei liest das stärkste OpenAI-Modell
    gegen (`qa/gegenlesen.py`, Auftrag in `docs/qualitaet/gegenlesen/anfrage.txt`). Ablauf: Kritik, schriftliche
    Stellungnahme (übernommen oder verworfen, mit Grund) in `docs/qualitaet/gegenlesen/<Thema>-antwort-<n>.md`,
    Erwiderung. Höchstens drei Runden; Schluss, sobald kein Einwand mit Gewicht „hoch“ mehr kommt. Kurzfassung in
    `docs/RUNDEN.md`. Entschieden wird nach Argument und Beleg, nicht danach, welches Modell es sagt.
13. **Eine Runde darf leer enden.** Gibt es keine Änderung und keinen neuen Beleg, wird nichts geprüft und nichts
    bezahlt. Zweitprüfung nur für Apps mit neuem Stand.

## Kennzahlen: messen, was messbar ist

Jede Runde misst der Test-Strang diese Werte je App und trägt sie in `docs/qualitaet/<App>/kennzahlen.md` ein (Übersicht `docs/qualitaet/kennzahlen.md`). Die
Schwellen sind Startwerte und werden mit den ersten Messungen geeicht. Ein Wert unter der Schwelle ist ein Befund.

| Kennzahl | Schwelle (Start) | Wie gemessen |
| --- | --- | --- |
| Erkennungsrate auf den Testfotos | Zielwert der App, mindestens 85 % | `scripts/qa_ki_eval.py` |
| Wiederholbarkeit (gleiches Foto fünfmal) | gleiche Einstufung in 5 von 5, Zahlen höchstens 10 % Streuung | wie oben |
| Ablehnung von Fehlfotos | mindestens 90 % werden erkannt statt bewertet | wie oben |
| Dauer der Auswertung | Mittel unter 8 Sekunden, kein Lauf über 15 | Proxy-Zeitmessung |
| Kosten je Auswertung | unter 1 Cent, sonst Begründung | Token-Zählung im Proxy-Test |
| Startzeit der App | unter 6 Sekunden im Simulator (vorläufig, Roboter-Start eingerechnet) | Rundgang-Roboter |
| Tipps vom Start bis zum Hauptbereich | höchstens 12 (vorläufig; Ziel: nicht mehr als der stärkste Konkurrent) | Rundgang-Roboter |
| Zeit vom ersten Öffnen bis zum ersten Ergebnis | unter 90 Sekunden einschließlich Fragebogen | Rundgang-Roboter |
| Abstürze im Rundgang | 0 | Rundgang-Roboter |
| Lesbarkeit: Kontrast und große Schrift | Kontrast mindestens 4,5 zu 1, nichts abgeschnitten bei größter Schrift | Bildschirmfotos |
| Beschriftung für Vorlesen | jede Schaltfläche beschriftet | Rundgang-Roboter |
| Größe der App | nur Trend (Test-Bau ist größer als die Store-Fassung) | Rundgang-Roboter |
| Ähnlichkeit zur ähnlichsten Schwester-App | Bilder unter 90 %, gleiche Sätze unter 15 % (vorläufig, wird nach der ersten Messung geeicht) | `scripts/qa_kennzahlen.py` |

Diese Tabelle prüft, ob die App *funktioniert*. Ob man sie *gern benutzt*, misst die Erlebnis-Zahl
(`docs/ERLEBNIS_KENNZAHLEN.md`: Nutzen, Finden, Gefühl, Wiederkommen, Menschen). Grundlage für Schritt 2 jeder Runde
ist außerdem die Funktionstabelle der Nische (`docs/branche/funktionen/<App>.md`): jede Funktion der Konkurrenz mit
Note und Urteil übernehmen, besser machen oder weglassen.

Eine Messung gilt nur für das, was sie misst. Widerspricht sie einer Bewertung derselben Sache, gilt die Messung.
Erzeugt der Roboter den Brief in 40 Sekunden, der Mensch kann ihn aber nicht abschicken, wurde das Falsche gemessen.
Grenzwerte: bei Dauer, Kosten, Abstürzen, Tipps und Ähnlichkeit ist weniger besser, bei Raten mehr.

## Varianten vergleichen (A/B)

- **Vor dem Start:** Zwei Ausführungen eines Bildschirms (Bezahlseite, erster Bildschirm, Ergebnis) bauen, beide
  fotografieren, blind von simulierten Nutzern und dem Zweitmodell beurteilen lassen; bei der Fokus-Gruppe zusätzlich
  mit echten Personen (bezahlt, nur mit Ja des Inhabers). KI-Anweisungen werden immer gegen Testfotos verglichen.
- **Nach dem Start:** Apples kostenlose Vergleichstests der Store-Seite; Zahlen aus App Store Connect.
- **Nicht:** eigene Nutzungsmessung auf Servern. Nutzerdaten bleiben lokal.
- Simulierte Urteile sind ein Filter, kein Beweis. Sie sortieren schlechte Varianten aus; welche von zwei guten
  gewinnt, entscheiden nur Menschen oder Marktzahlen.

## Mehrere KIs als Prüfer

- Zweitprüfer ist OpenAI über die Programmierschnittstelle (`qa/zweitpruefung.py`, `qa/gegenlesen.py`). **Vorgabe des
  Inhabers vom 28.11.2026: Für Bewertung, Kritik, Verbesserung und Soll-Konzepte nur das stärkste Modell
  (`gpt-6.2-astra`), kein schwächeres, auch nicht als stiller Rückfall.** Kosten etwa 12 Cent je App mit Fotos, 20 bis
  90 Cent je Gegenlese-Auftrag. Ein ChatGPT-Abo ändert daran nichts; bezahlt wird je Aufruf, im Deckel von 50 € im
  Monat. Droht der Deckel zu reißen, wird das früh gemeldet und nicht auf ein schwächeres Modell gewechselt. (Das
  Modell, das in den Apps die Fotos auswertet, ist eine andere Frage: Dort entscheidet der Modellvergleich nach Güte
  und Kosten je Auswertung.)
- Gegenseitige Kritik in höchstens zwei Durchgängen: Befund des einen wird dem anderen vorgelegt („stimmt das am
  Foto?“). Widerspruch ist das Signal. Entschieden wird nach Beleg (Foto, Messung, Mensch), nie nach Mehrheit.
- Ein dritter Prüfer eines anderen Herstellers nur für die Fokus-Gruppe und nur, wenn er im Probelauf Befunde
  liefert, die die ersten beiden nicht hatten. Er braucht einen eigenen Schlüssel des Inhabers.
- Kostenlose oder lokale KIs übernehmen keine Bau- oder Prüfarbeit: Der Engpass ist nicht Rechenleistung, und
  schwächere Modelle erzeugen Fehler, die geprüft werden müssen. Ausnahme und ausdrücklich gewünscht: Apples
  eingebaute Bilderkennung auf dem iPhone (kostenlos, lokal) für die Fotoprüfung vor dem Senden.

## Regeln

- Kein Leerlauf: Schritte 1, 2 und die Teststufen 2 und 3 brauchen keinen Mac-Bauserver und laufen immer.
- Der Kern hat genau einen zuständigen Strang. Kern-Änderungen werden gebündelt eingespielt, weil jede alle
  Apps neu baut.
- Der Inhaber wird nur gebraucht für Sicherheit, Geheimnisse, Geld und Rechtliches, und dann gebündelt.
- Nichts in seinem Namen veröffentlichen oder verschicken, nichts Kostenpflichtiges ohne sein vorheriges Ja.
- Keine gekauften oder erfundenen Bewertungen. Ehrliche Bezahlseite. Gespeichert wird nur auf dem iPhone; was zur
  Auswertung übertragen wird, steht im Datenblatt der App.
- Jede Runde endet mit einem kurzen Bericht: was besser wurde, Punktzahl vorher und nachher, was offen ist.

## Zuständigkeiten (Stand 2026-11-28)

| Aufgabe | Strang |
| --- | --- |
| Schleife, Messlatte, Branchenanalyse | „Apps zum Branchenführer optimieren“ |
| Bau aller Apps, Fortschrittsübersicht | „Alle 30 Apps fertigstellen und Fortschritt zeigen“ |
| Test-Roboter (Stufe 1), Rückmeldungen von Apple | „Testen automatisieren und Startstrategie bewerten“ |
| Kern | ein eigener Kern-Strang |

## Selbstlauf: die nächste Runde startet von allein

- Eine wiederkehrende Aufgabe weckt den Strang „Apps zum Branchenführer optimieren“ alle zwei Stunden. Er holt den
  Stand, liest den Markt nach, schreibt die Messlatte fort, bewertet geänderte Apps neu, verteilt Aufträge und
  trägt die Runde in `docs/RUNDEN.md` ein. Der Inhaber muss nichts anstoßen.
- Jeder App-Strang gilt erst als fertig mit seiner Runde, wenn er `Apps/<Name>/SOLL.md` (Stand, Punktzahl, Verlauf)
  aktualisiert und die offenen Punkte unter „Nächste Runde“ neu geordnet hat. Danach beginnt er ohne Rückfrage mit
  dem obersten offenen Punkt.
- Für Apps, die noch gebaut werden, liegt die Bauvorgabe unter `docs/soll/<Name>.md`. Der App-Strang übernimmt sie
  als `Apps/<Name>/SOLL.md` und bewertet sich selbst streng nach `docs/MESSLATTE.md`.
- Eine neue Fassung der Messlatte gilt sofort für alle. Punktzahlen dürfen dadurch sinken.
