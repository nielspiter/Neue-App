# Die Optimierungs-Schleife (wiederkehrende Anweisung)

Auftrag des Inhabers (Niels, 2026-11-28): Jede App soll in ihrer Nische besser sein als die beste bestehende
App. Eingereicht wird erst, wenn das belegt ist. Einreichen ist kein Zeitdruck. Diese Datei gilt für jeden
Arbeitsstrang, der an einer App, am Kern oder an den Tests arbeitet.

## Reihenfolge

1. Engpässe zuerst (Kern, Bauserver), damit alle Apps gleichzeitig vorankommen.
2. Alle Apps schnell auf ein gutes Grundniveau (70 Punkte), Feinschliff danach in Runden.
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
   Anbieter und Preise: `docs/branche/07-menschen-tests.md`.
6. **Nach der Veröffentlichung:** Apples kostenlose A/B-Tests der Store-Seite, Bewertungen, Bindung, Umwandlung.

Jede Rückmeldung von außen läuft wie jeder andere Befund durch Schritt 5 (einstufen: allgemein, Nische, einzeln) und
landet in Messlatte oder `SOLL.md`. Dabei gilt die Varianz-Regel.

## Regeln

- Kein Leerlauf: Schritte 1, 2 und die Teststufen 2 und 3 brauchen keinen Mac-Bauserver und laufen immer.
- Der Kern hat genau einen zuständigen Strang. Kern-Änderungen werden gebündelt eingespielt, weil jede alle
  Apps neu baut.
- Der Inhaber wird nur gebraucht für Sicherheit, Geheimnisse, Geld und Rechtliches, und dann gebündelt.
- Nichts in seinem Namen veröffentlichen oder verschicken, nichts Kostenpflichtiges ohne sein vorheriges Ja.
- Keine gekauften oder erfundenen Bewertungen. Ehrliche Bezahlseite. Nutzerdaten nur lokal.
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
