# Ketoblick, Bau-Lauf 2 (K10–K14, Notrufnummern) · 28.12.2026

**Stand:** Zweig `claude/ketoblick-leitbild`, Commit `d8cc7003d804c4ed55652c83338b1632ecfb9c67` (vorher `33f0c32d8b541857cc123e571732ec00c834c9a4`).

**Kern-Commit 2 (Notruf nach Region):** `e8c1ea99c4e97a8af685a97ae8988ecca7f2ddf9`. Nur `Packages/PhotoCore`, einzeln übernehmbar, baut auf Kern-Commit 1 `b2a1e7da493301b7054d673380ddd4ca245e895a` auf (beide in dieser Reihenfolge übernehmen).

`41a6a9c07` ist übernommen (`c4ddd4417aab51bc07b06128c3b5501e596c52de`), `check_strings.py` endet jetzt ohne Fehler.

## Prüflauf
- **GitHub:** Prüfzweig `claude/pruef-ketoblick2`, Commit `7e515308a304c6895d7b235755b4de4aadc54e8f`, App-Stand wie oben, macos-26-intel, nur Ketoblick.
  - **Bau, App-Tests und Kern-Tests: Lauf 52218611137.** „Übersetzungen und Proxy“ grün. Kern-Tests eingereiht (nicht übersprungen), der App-Bau wartet hinter „Vorrang GainPlate abwarten“.
  - **Voller Fotosatz: Lauf 52218680323.** Gerade gestartet, Fotos nicht da und nicht angesehen.
  - Die alten Läufe 52216022399 und 52215765886 sind abgebrochen, der App-Bau hatte nicht begonnen.
- **Linux, nur Logik:** alle Logik-Tests 0 Fehler, 400 Zufallstagebücher mit 14.000 Tagen 0 Fehler. Die Notruf-Logik und die 6 `HelpResourcesTests` liefen dort mit einem Ersatz für XCTest, 0 Fehler.
- **Gegenprobe:** 7 neue Regeln einzeln ausgebaut (K10 zweimal, K11 zweimal, K12, K13, K14), jedes Mal scheitert der zugehörige Test. Bei K13 wurde nur „Tzatziki“ ausgebaut. Für die Notrufnummern gibt es keine Gegenprobe.
- **Oberfläche, `NachpruefungTests` und Kern-Tests auf iOS sind noch nirgends übersetzt oder gelaufen.** Die geänderten Dateien sind nur auf Schreibfehler (Syntax) geprüft.
- Proxy und Rezept sind in dieser Runde unverändert (Fassung 3).

## Je Punkt
Tests in `LogicTests`, außer beim Kern.

| Nr. | Änderung | Test |
|---|---|---|
| K10 | Mehr Zuckeralkohole oder (USA) Ballaststoffe als Kohlenhydrate: Seite „Bitte prüfen“ mit beiden Werten, kein Betrag, kein Eintrag, zählt nicht als Auswertung. Neben einem Teller: „ohne „X“ weiter“ möglich. | `testContradictoryLabelIsNeverZero` (2,6 statt 26 g mit 23 g; USA 5 g mit 12 g) |
| K10 | „0 g“ gelesen, aber die Kalorien sind mit Eiweiß, Fett und Ballaststoffen nicht erklärt: erst nachfragen, vorher „?“ statt 0 und nicht eintragbar. | `testZeroThatTheEnergyContradictsAsksFirst` |
| K14 | Essen ohne Bestandteile, auch alles abgewählt: keine Angabe, nicht eintragbar. | `testNoItemsIsNoValue` |
| K11 | Diabetes-/Blutdruckmittel oder SGLT2-Hemmer: kein Defizit, keine Serien, Etappen, Abzeichen. Warnung bleibt, ein Satz erklärt den Grund. | `testRiskyMedicationSwitchesOffDeficitAndRewards` |
| K12 | Selbst eintragen „je Portion“: Zahl der Portionen (auch 0,5), gilt auch für Eiweiß und Fett. | `testLabelByHandMatchesThePhoto` |
| K13 | Alle genannten Wörter ergänzt, dazu ähnliche in anderen Sprachen. | `testSwapsRespectWhatIsNotEatenInEveryLanguage` |
| Kern | Notruf nach Region, Krisentelefone ehrlich benannt, „kostenlos“ nur wo belegt, Sprechzeiten soweit belegt; acht Sprachen. | `HelpResourcesTests` (3 neue) |

## Geänderte Tests
- **Eine Erwartung entfernt:** `testNoAdviceToEatLessWithACaution` verlangte bei Medikamenten weiter Serien. Das widerspricht K11; der neue Test verlangt jetzt das Gegenteil.
- Sonst nur Ergänzungen, nichts abgeschwächt.

## Notrufnummern
| Region | Nummer | Quelle (nur Suchauszug) |
|---|---|---|
| US, CA | 911 | fcc.gov, alberta.ca |
| GB | 999 oder 112 | gov.uk |
| IE | 112 oder 999 | 112.ie |
| CH | 144 oder 112 | ch.ch, bs.ch |
| übrige EU, IS, LI, NO | 112 | europa.eu, eena.org |
| alle anderen | keine Nummer, nur „Notrufnummer des Landes, in dem du gerade bist“ | |

- AT 142 kostenlos, rund um die Uhr (dsp.at). CH 143 kostet 0,20 bis 0,70 Franken (ch.ch), deshalb nicht „kostenlos“.
- Sprechzeiten genannt für DE 0221 892031, AT 0800 201120, FR. Bei ANAD, Beat und Bodywhys widersprechen sich die Quellen: nur „feste Sprechzeiten, siehe Website“. IT: nicht belegt, nicht genannt. PT: „kostenlos“ nicht behauptet.

## Entscheidungen
- **K11 gilt für die ganze Medikamentenfrage.** Sie nennt Diabetes und Blutdruck zusammen, Insulin lässt sich nicht getrennt erkennen. Damit verlieren auch Menschen nur mit Blutdruckmitteln Defizit und Abzeichen. „Weiß nicht“ zählt wie „Ja“. Eine eigene Insulinfrage wäre genauer, war aber nicht beauftragt.
- Schwelle für die 0-g-Nachfrage: mehr als 20 kcal und mehr als ein Fünftel der Kalorien unerklärt. Selbst gewählt, nicht belegt. Eine unerklärte Restmenge darunter fragt nicht nach.
- Der Tausch-Filter lässt lieber eine Idee zu wenig zu: „Blumenkohl-Pizza“ fällt bei Gluten weg.

## Vor dem Hochladen
- Alles aus Ketoblick-1.md gilt weiter, auch: Rezept Fassung 3 veröffentlichen.
- **Fachlich gegenlesen:** K11 (reicht das, und soll die Grenze von 20 g mit diesen Mitteln wählbar bleiben?), dazu die übrigen Gesundheitssätze.
- Neue Texte in acht Sprachen hat niemand gegengelesen.
- Notrufnummern und Krisentelefone einmal auf den Originalseiten nachsehen.

## Offen
- Ergebnis beider Läufe.
- Fotos ansehen: `21-etikett-widerspruch`, `41-widerspruch-dunkel`, `25-verlauf-hinweise` (neu), dazu die Liste des Prüfers. Für die Zahl der Portionen und die Seite „Keine Angabe möglich“ gibt es kein eigenes Foto.
- Echte Lesung durch die KI nicht geprüft.
