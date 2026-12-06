# Die Optimierungs-Schleife (wiederkehrende Anweisung)

Auftrag des Inhabers (Niels, 2026-11-28): Jede App soll in ihrer Nische besser sein als die beste bestehende
App. Eingereicht wird erst, wenn das belegt ist (Ausnahme nur als ausdrücklich erlaubter Marktversuch je App, Messlatte
Nr. 12). Einreichen ist kein Zeitdruck. Punktzahl und Freigabe sind getrennt: Es gilt allein die Freigaberegel in
`docs/MESSLATTE.md`, Fassung 3.1 Nr. 11. Welche Apps es gibt und in welchem Zustand, steht in `docs/PORTFOLIO.md`. Diese Datei gilt für jeden
Arbeitsstrang, der an einer App, am Kern oder an den Tests arbeitet.


## Handbuch-Regel (Inhaber, 4.12.2026, dauerhaft)

`docs/BAUHANDBUCH.md` ist das laufend erneuerte Handbuch für jede Art von App. Für jeden Strang gilt in jeder Runde:

1. Jede neue App und jeder neue Strang liest zuerst das Handbuch (Lesereihenfolge dort in Teil A3).
2. Jede Entscheidung des Inhabers, die mehr als eine App betrifft, und jeder Befund aus Anwendung, Test oder Vergleich,
   bei dem sich ein Weg als überlegen durchsetzt (Modell, Werkzeug, Ablauf, Gestaltung), wird **in derselben Runde**
   gemeldet: mit Datum, Zahlen und Quelle an den Strang „Apps zum Branchenführer optimieren“, der das Handbuch als
   einziger schreibt (Register in Teil D, Schritt in Teil C, Regel in Teil E).
3. Ebenso jeder Fehler, der eine Runde oder Geld gekostet hat, als Falle im betroffenen Schritt.
4. Ohne Quelle wird ein Befund nur als „vorläufig“ eingetragen. Zahlen aus dem Gedächtnis gelten nicht.

## Reihenfolge

*Überholt für Apps mit Leitbild (Inhaber 4.12.2026 abends):* Statt „beste Vorlage“ gilt dort die Leitbild-Methode
(Handbuch Teil E, „Geltende Entscheidungen“). Wo unten und in den Abschnitten „Dauerauftrag und Ende“ und „‚Fertig‘
heißt für die erste App“ (Punkt 1) das Vorlagen-Blatt steht, gilt für diese Apps das Bildschirm-Inventar des Leitbilds.

**Oberste Priorität (Inhaber, 28.11. spät, Messlatte 3.2):** Gearbeitet wird nach der Methode „beste Vorlage“
(Nr. 34): die besten ähnlichen Apps als Vorlage, Summe ihrer Vorteile übernehmen, Nachteile weglassen, dann Eigenes.
Jede App muss erstens bei der KI-Leistung mindestens so gut sein wie dasselbe Foto in ChatGPT oder Claude und dabei
schneller und einfacher zum Ziel führen (Nr. 24, 33), zweitens mindestens den Funktionsumfang und die Ergebnis-Tiefe der engsten verwandten
Apps haben (Nr. 27, 27a), drittens sichtbar eigen aufgebaut sein (Nr. 28). Politur kommt danach.

1. Engpässe zuerst (Kern, Bauserver), damit alle Apps gleichzeitig vorankommen.
2. Alle Apps schnell auf ein gutes Grundniveau (70 Punkte), Feinschliff danach in Runden. Vorgabe des Inhabers: alle
   30 werden gebaut. Für die Fokus-Gruppe (5 bis 8 Apps) wird zuerst die Zahlungsfrage geklärt (Bedarfsblatt).
   „Zurückstellen“ oder „zusammenlegen“ ist ein erlaubtes Ergebnis einer Runde; es entscheidet der Inhaber.
3. ~~Einreichen erst ab 85 Punkten und ohne offenen Pflichtpunkt.~~ **Überholt:** Eingereicht wird nur nach der
   Freigaberegel der Messlatte Fassung 3.1 Nr. 11 und mit dem Ja des Inhabers (Punktzahl und Freigabe sind getrennt).

## Dauerauftrag und Ende (Inhaber, 28.11.2026 spät)

Alle Apps werden überarbeitet, in Schleifen gegen den strengen Vergleich mit den Wettbewerbern, ohne Pause und auch
über Nacht. **Ende je App:** Sie ist bei Funktionen, Design und Nutzererlebnis so gut wie die Konkurrenten oder wie
ähnliche Apps ihrer Nische. Gemessen wird das am Vorlagen-Blatt (Messlatte Nr. 34): Anteil der übernommenen
Funktionen und Abläufe der Vorlage-Apps, die gebaut und am Bildschirmfoto belegt sind, dazu Nr. 33 (Tipper, Zeit,
Übergabe) und Nr. 31 (Design). Erreicht ist das Ziel erst, wenn der unabhängige Prüfer es bestätigt, nicht der
App-Strang selbst. Jeder App-Strang meldet nach jeder Runde: Abdeckung des Vorlagen-Blatts in Prozent, die drei
größten Lücken, nächster Schritt. Die Übersicht je App steht in `docs/PORTFOLIO.md` und im Tagesbericht.

## Reihenfolge: erst eine App ganz fertig (Inhaber, 28.11.2026, 23:05 Wien)

Der Dauerauftrag bleibt, die Reihenfolge ändert sich: **Zuerst wird eine App nach allen Vorgaben des Inhabers so weit
wie möglich zur Perfektion gebracht, dann zwei bis drei weitere, erst danach die übrigen.** Erste App: Wiederwert
(Pilot), danach Rotstift und GainPlate; der Inhaber kann die Wahl ändern. *Überholt:* Es gilt `docs/PORTFOLIO.md` (Vorrang GainPlate, Rotstift ausgenommen). Kern, Prüfer, Test und die Mac-Rechner
arbeiten zuerst für die erste App. Die anderen App-Stränge laufen nachrangig weiter, sammeln ihre Änderungen und
starten höchstens einen Bau-Lauf je Runde, damit die Bau-Schlange frei bleibt.

**Familien (Inhaber, 23:26 Wien):** Die Apps sind in `docs/PORTFOLIO.md` in Familien mit je einem Champion geordnet.
Erst der Champion, daraus ein Familien-Baustein im gemeinsamen Code, dann die Geschwister. Der Baustein wird im
App-Strang des Champions erprobt und vom Kern-Strang in den Kern übernommen, sobald er sich bewährt hat; Geschwister
bauen ihn nicht selbst nach.

**Schnitt der Bausteine (Vorschlag Kern-Strang, übernommen):** kleine Bausteine, die mehrere Familien nutzen, getrennt
in „Maschine“ (Kern: Daten, Logik, unauffällige Standard-Ansicht) und „Gesicht“ (App: Kacheln, Reihenfolge, Farben,
Einstieg), damit die Apps nicht wieder gleich aussehen. 1. Ablage (Einträge mit Fotos, Feldern, Suche, Export).
2. Verlauf und Wert (Zeitreihe, Summe, Kurve). 3. Stapel-Aufnahme. 4. Übergabe und Fotostudio (vorhanden).
5. Dokument (markierte Stellen, Rückfrage, Schwärzen, PDF). 6. Tagebuch (Tagesziel, Wieder-Eintragen, Wochenblick).
Je Baustein mindestens zwei sichtbar verschiedene Ausführungen und die Möglichkeit, nur die Daten zu nutzen.
Reihenfolge: Ablage und Stapel-Aufnahme aus Wiederwert, dann Dokument, dann Tagebuch.

„Fertig“ heißt für die erste App, in dieser Reihenfolge:
1. Vorlagen-Blatt: jede Zeile gebaut und am Bildschirmfoto belegt oder mit Grund bewusst weggelassen.
2. Wunschablauf des Inhabers: Foto, Preis, Plattform vorausgewählt, Anzeige, Übergabe in höchstens vier Tippern.
3. Design nach Nr. 31 (ruhig, hochwertig, Apple-Stil mit eigenem Farbakzent), Bildschirm für Bildschirm durchgesehen.
4. Test: Ablauf im Simulator mit Bildschirmfotos, Zeitvergleich gegen einen neuen KI-Chat (Nr. 33), Direktvergleich
   der Auswertung (Nr. 24).
5. Unabhängiger Prüfer nach Messlatte 3.2.
6. Astra beurteilt den fertigen Stand nach genau diesen Vorgaben und im Vergleich zu den Vorlage-Apps (eine Runde,
   Kosten in `docs/qualitaet/kosten.md`, siehe „Zweite KI als Prüfer“ zu den zwei Kostenbüchern). Was Astra bemängelt, wird behoben, bevor die nächste App drankommt.
7. Der Inhaber testet auf dem iPhone über TestFlight.

## Zeit und Kosten messen (Inhaber, 2.12.2026, gilt für jede Runde)

Anlass: Der Bau-Lauf brauchte wochenlang 40 bis 55 Minuten, obwohl 30 bis 45 davon nur Bildschirmfotos waren. Niemand hatte gemessen, wo die Zeit hingeht.

1. Jede Runde beginnt mit einem Blick auf die Laufzeiten: Dauer je CI-Schritt, Wartezeit in der Schlange, doppelte oder überflüssige Läufe, Verbrauch des Wochen-Kontingents (geschätzt).
2. Der größte Zeitfresser wird zuerst beseitigt, vor neuer inhaltlicher Arbeit, sofern die Abhilfe kostenlos und umkehrbar ist.
3. Lange Schritte, die nicht jeder Lauf braucht (Bildschirmfotos, volle Testsätze), laufen getrennt und nur auf Abruf.
4. Bezahlte Tests nur nach Gesamtplan: Zweck, Anzahl, Summe bis zur Marktreife, festes Ende. Kostenliste in `docs/RUNDEN.md`. Nie „bis X € je Test“.
5. Jede Runde hält in `docs/RUNDEN.md` eine Zeile fest: längster Schritt, Dauer, was dagegen getan wurde.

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
     zweiter, unabhängiger Durchgang bestätigt jeden Befund am Foto. Bestätigte Befunde werden Aufgaben. Ein schwerer, am Foto
     nicht bestätigbarer Verdacht wird trotzdem Aufgabe mit Verantwortlichem und Prüfschritt am laufenden Stand und
     sperrt bis dahin.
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
- Nach jeder Übertragung prüfen: Sehen zwei Apps an dieser Stelle jetzt gleich aus? Gleiches Aussehen ist ein Warnsignal.
  Sperrpunkt A20 prüft Zielgruppe, Aufgabe und Ergebnis (Messlatte 3.0 Nr. 6). Rechtlich geprüfte Texte und
  vertraute Kauf- und Bedienmuster dürfen gleich sein.

## Über 85 hinaus: klüger statt teurer

85 ist nicht das Ziel. (Überholt ist „85 als Schwelle zum Einreichen“: Es gilt die Freigaberegel der Messlatte
Fassung 3.1 Nr. 11 und das Ja des Inhabers.) Höhere Stufen gibt es nur gegen Beleg (`docs/MESSLATTE.md`).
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
7. **Ähnlichkeit messen:** Bildschirmfotos und Sätze aller Apps gegeneinander prüfen; zu ähnliche Paare sind ein Warnsignal für A20, keine Sperre.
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

## Zweite KI als Prüfer: sparsam

- Einziges Modell für Bewertung, Kritik und Soll-Konzepte ist das stärkste OpenAI-Modell (`gpt-6.2-astra`), kein
  schwächerer Ersatz. Das Fotomodell in den Apps ist eine getrennte Frage.
- Vorgabe des Inhabers (28.11. abends): zurückfahren. Die zweite KI läuft nur noch an drei Stellen: Konzept-Runden an
  den Vorgaben (höchstens drei je Thema), Soll-Konzept einer App vor dem Bau oder Umbau, Freigabe-Prüfung eines
  Standes vor dem Einreichen. Keine Routine-Läufe, keine Wiederholung ohne neuen Anlass (Messlatte Nr. 19).
- 50 € im Monat sind Obergrenze für das ganze OpenAI-Konto (Gegenlesen und Mess-Läufe zusammen), kein Ziel und kein
  Budget (Handbuch Teil E, Vorrang-Tabelle „Geld für Tests“). Zwei Bücher mit getrennter Aufgabe: Zweck und erwartete
  Kosten stehen vor jedem bezahlten Lauf in `docs/RUNDEN.md`; die tatsächlichen Kosten je Aufruf schreiben die Abläufe
  selbst in `docs/qualitaet/kosten.md`. Droht die Grenze, früh melden, nie still auf ein schwächeres Modell wechseln.
- Auslöser: `docs/qualitaet/gegenlesen/anfrage.txt` auf dem Zweig des Schleifen-Strangs.

## Produktionsstraße und Überwachung

Vorgabe des Inhabers (28.11.): Die Arbeit läuft aus eigener Initiative weiter und stoppt nicht von selbst; er wird
einmal am Tag kurz informiert, was neu dazugekommen ist (Tagesbericht unten; *überholt:* „ein- bis zweimal“). Seit
5.12. ist das nur Information, nichts wartet darauf (Handbuch Teil E, „Dauerbetrieb ohne Inhaber“).
- Nachschub neuer Ideen: `docs/NACHSCHUB.md`, Stufenplan: `docs/PRODUKTIONSSTRASSE.md` (Strang „Ideen-Nachschub“).
  Eine Idee wird nur gezogen, wenn sie Anspruch, Bedarfsblatt, skizzierten Freigabetest und Datenblatt hat, und darf
  auch als Funktion in einer bestehenden App landen. Bau-Tempo ist nicht Einreich-Tempo (`docs/EINREICHEN.md`).
- Tagesbericht an den Inhaber (einmal abends, 19 Uhr Wien, höchstens 5 Zeilen; *überholt:* „morgens und abends“, `docs/ERFAHRUNG.md` G1): was neu ist, Stand des Piloten, Zustand je App aus
  `docs/PORTFOLIO.md`, offene Entscheidungen, Verbrauch.
- Feste Kennzahlen zum Verbrauch: OpenAI-Kosten im laufenden Monat (aus `kosten.md`, Grenze 50 €), Mac-Bauminuten der
  CI je Tag, Zahl der laufenden Arbeitsstränge. Steigt eine davon ohne sichtbaren Fortschritt, wird zuerst dort gespart.

## Regeln

- Kein Warten auf den Bauserver: Schritte 1, 2 und die Teststufen 2 und 3 brauchen keinen Mac. Bezahlte Prüfläufe
  starten aber nur, wenn eine Änderung einen früheren Beleg ungültig gemacht hat (Messlatte Nr. 19). Eine Runde darf
  leer enden.
- Der Kern hat genau einen zuständigen Strang. Kern-Änderungen werden gebündelt eingespielt, weil jede alle
  Apps neu baut.
- Der Inhaber wird nur gebraucht für Sicherheit, Geheimnisse, Geld und Rechtliches, und dann gebündelt.
- Nichts in seinem Namen veröffentlichen oder verschicken, nichts Kostenpflichtiges ohne sein vorheriges Ja.
- Keine gekauften oder erfundenen Bewertungen. Ehrliche Bezahlseite. Nutzerdaten werden nur auf dem iPhone gespeichert; was zur
  Auswertung an wen übertragen wird und wie lange dort eine Kopie bleibt, steht im Datenblatt der App (Messlatte Nr. 17).
- Jede Runde endet mit einem kurzen Bericht: was besser wurde, Punktzahl vorher und nachher, was offen ist.

## Zuständigkeiten (Stand 2026-11-28, überholt)

**Überholt.** Heutige Stränge und ihre Aufgaben: `docs/UEBERGABE.md` „Begriffe“ und `docs/ERFAHRUNG.md` „Verweise“.

| Aufgabe | Strang |
| --- | --- |
| Schleife, Messlatte, Branchenanalyse | „Apps zum Branchenführer optimieren“ |
| Bau aller Apps, Fortschrittsübersicht | „Alle 30 Apps fertigstellen und Fortschritt zeigen“ |
| Test-Roboter (Stufe 1), Rückmeldungen von Apple | „Testen automatisieren und Startstrategie bewerten“ |
| Kern | ein eigener Kern-Strang |

## Selbstlauf: die nächste Runde startet von allein

**Takt überholt (5.12.2026, Dauerbetrieb):** Den Takt beider Zugänge regelt nur noch `koordination/STATUS.md`
(„Wachsein“). Für den führenden Strang bleiben die tägliche Prüfung um 18:37 Wien und die große Überplanung (Handbuch
Teil E „Fertigungsstraße“). Früher: alle zwei Stunden, danach 7:21 und 13:21 Wien. Der Absatz unten ist Geschichte.

- Eine wiederkehrende Aufgabe weckt den Strang „Apps zum Branchenführer optimieren“ alle zwei Stunden. Er holt den
  Stand, liest den Markt nach, schreibt die Messlatte fort, bewertet geänderte Apps neu, verteilt Aufträge und
  trägt die Runde in `docs/RUNDEN.md` ein. Der Inhaber muss nichts anstoßen.
- Jeder App-Strang gilt erst als fertig mit seiner Runde, wenn er `Apps/<Name>/SOLL.md` (Stand, Punktzahl, Verlauf)
  aktualisiert und die offenen Punkte unter „Nächste Runde“ neu geordnet hat. Danach beginnt er ohne Rückfrage mit
  dem obersten offenen Punkt.
- Für Apps, die noch gebaut werden, liegt die Bauvorgabe unter `docs/soll/<Name>.md`. Der App-Strang übernimmt sie
  als `Apps/<Name>/SOLL.md` und bewertet sich selbst streng nach `docs/MESSLATTE.md`. Diese Selbstnote ist nur
  vorläufig; die Punktzahl vergibt allein der unabhängige Prüfer („Das gilt ab sofort“ Nr. 1).
- Eine neue Fassung der Messlatte gilt für Bewertungen, die danach beginnen; laufende Prüfungen enden nach ihrer
  Fassung. Sofort gelten nur Schutzregeln. Punktzahlen dürfen dadurch sinken.
