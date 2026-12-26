# Belego (Boerse): Ergebnis Runde 11
Zweig `claude/boerse-leitbild`, Programm `5d4f308b6`, darauf nur der Fotosatz. Kern unverändert. Pfade ab `Apps/Boerse/Sources/`, V = `Views/`, Tests: `Tests/RundeElfTests.swift`.

## Messung (richtig / nachgefragt / still falsch)
| Belege | vorher | nachher |
|---|---|---|
| Hälfte A, daran entwickelt: 195 (159 neue + 36 alte) | 55 / 114 / 26 | 104 / 91 / 0 |
| Hälfte B, zurückgehalten: 194 (157 neue + 37 alte) | 71 / 109 / 14 | 107 / 87 / 0 |
| Frische Stichprobe C: 162, die weder Prüfer noch ich hatten | 36 / 103 / 23 | 71 / 91 / 0 |

**„0“ bei B und C ist der Stand nach Nachbesserung.** Beim ersten Blick waren es bei B 3 echte Fehler (Ausbuchung nicht gefragt, drei Belege in einem Text, Preisnachlass), bei C 2 (Bonifikation; Verkauf als Ausschüttung gelesen). Alle 5 sind behoben, danach gibt es keine ungesehene Probe mehr. Für neue Belege ist also mit etwa 1 stillen Fehler je 100 zu rechnen, nicht mit 0.
- Aufteilung: je Bank abwechselnd nach Prüfsumme des Namens. Die 8 im Prüfbericht beschriebenen Belege liegen in A. Die Fehlerliste des Prüfers mit Namen aus B hatte ich gesehen, und die 73 alten kannte der Leser schon aus Runde 10.
- „Vorher“ ist der Python-Nachbau, „nachher“ der echte Swift-Leser, für Linux übersetzt. Beide mit derselben Auswertung; darum weicht „vorher“ von den Zahlen des Prüfers ab.
- Dem Beleg statt dem Prüfprogramm gefolgt: anrechenbare Steuer, die der Beleg nicht abzieht (9 Belege), Handelstag statt Valuta (1), getrennt gebuchte Quellensteuer bei comdirect/Commerzbank, Umsatz- und Börsensteuer als Gebühr. Der Zahltag darf bis 7 Tage abweichen. „Je Stück“ ist nur bei den 73 alten verglichen; ist die Art offen, zählt der Beleg als nachgefragt.
- Störprobe (Zeile fehlt, Ziffer verlesen, Wort unbekannt; je Hälfte rund 6.500 bis 7.600 Fälle): still falsch A 184 → 15, B 195 → 14, C 157 → 7. Der größere Teil des Rests sind Belege mit strittigem Sollwert; echte Reste unten.

## Punkte
| Punkt | Stand | Beleg |
|---|---|---|
| F1 | umgesetzt | `Belegbeweis.swift`: gilt nur, wenn Stück × Kurs, Abzüge und Endsumme aufgehen; sonst Frage, der Ausschnitt zeigt die Zeile oder die Summe. Mehrfache Steuerzeilen, Rabatt, Steuerausgleich, Fremdwährung mit Belegkurs. 11 Tests |
| F2 | umgesetzt | Seiten werden je Beleg geteilt; zwei auf einer Seite: Hinweis, keine Gratis-Auslesung. 338 zufällige Paare: 294 geteilt oder gemeldet, 44 nicht (meist fremdsprachig oder ohne Kennung). Kein Einzelbeleg der Muster fälschlich geteilt |
| F3 | umgesetzt | V`BelegAusschnitt.swift`, V`PruefBlatt.swift`: bewegt nur beim Feldwechsel; fr-Foto jetzt richtig |
| F4 | umgesetzt | „In den letzten 12 Monaten wurde nichts abgezogen.“, 8 Sprachen |
| F5 | umgesetzt | 31.02., Tag in der Zukunft und Storno werden gefragt |
| F6 | umgesetzt | Band nur, wenn der Beleg den Bestand ändert |
| Größte Schrift „Prüfen“ | umgesetzt | Marker nur auf dem Wert, 8 pt bis zum roten Hinweis, Linie und 24 pt zwischen den Paaren, kurze Paare nebeneinander |
| Zahlen doppelt | umgesetzt | ein Kasten, drei Belegzeilen, die Nachbarn blass; „Weitere Angaben“ meist nicht mehr angeschnitten |

## Tests und Läufe
195 Tests, 0 Fehler (vorher 175), Lauf 51905753445, Prüfstand `d7a7f1316`, `Apps/Boerse` gleich dem Zweig. Davor 51863114883 (2 rot) und 51886671560 (erst Mac verloren, dann 1 rot), behoben.
Fotos: 51863269535 (136 Bilder), 2 davon ohne Blatt aufgenommen und in 51905859922 neu gemacht. Alle angesehen.
**Alte Erwartungen geändert, bitte prüfen:** Ohne Summe wird jetzt nach Gebühren und Steuern gefragt (5 Stellen); bewiesene Fremdwährung und ein aus Stück × Kurs bewiesener Betrag werden nicht mehr gefragt (3). Vier Testbelege bekamen eine Summe, zwei auch den Betrag je Stück. Kein Test gelöscht.

## Offen und nicht geprüft
- Fehlt jede Summe, sind es bei Ausschüttungen drei Fragen (Gebühren, Steuern, Quellensteuer), auch wenn nichts abging.
- Weiter still möglich: Stückzahl bei Centkursen (16 oder 18 × 0,02 €), falsche Art, wenn die Zeile „Kauf“/„Verkauf“ unlesbar ist, zwei gleiche Papiere auf einer Seite.
- Englische Belege, Saxo und Swissquote: fast alles wird gefragt.
- Muster sind PDF-Texte, keine Fotos. Kein echtes iPhone, Kamera, VoiceOver oder Muttersprachler. Hinweise zu Storno und mehreren Belegen ohne Bildschirmfoto.
- Musterbelege liegen nur im Scratchpad, nicht im Repo. Swift-Übersetzer für Linux: swiftwasm-Ausgabe von GitHub, weil swift.org gesperrt ist.
