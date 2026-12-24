# Boerse (Belego): Ergebnis Runde 9

- Zweig `claude/boerse-leitbild`. Letzter Programmstand `5fafe6ea1`; danach kommt nur noch ein Commit mit Bildern (Zweigspitze). Kern unverändert.
- **Bau und Tests auf dem Endstand:** Lauf 51650795670, grün, 138 Tests, 0 Fehler, Prüfstand `12dabc48d` (weicht nur in `scripts/aktive_apps.txt` und der Mac-Sorte `macos-26-intel` ab). Kern-Tests liefen nicht.
- **Fotos:** 64 Bilder (vorher 57), 63 aus Lauf 51637221035 (Prüfstand `a836dfd37`), `11-depot` aus Lauf 51663656806 (`ab69ccf32`). Programm, Texte und Kern sind in beiden Prüfständen und im Endstand dieselben (Ordner-Kennungen verglichen); seit `a836dfd37` änderte sich nur die Schreibweise in der Testdatei.
- **Vier Mac-Durchgänge**, nicht einer: (1) CI 51615342802 rot, die Tests ließen sich nicht übersetzen; Fotos 51615517377 mit drei Mängeln. (2) CI 51636901680 rot, eine Testzeile war dem Übersetzer zu lang; Fotos 51637221035 brauchbar bis auf `11-depot` (mitten in der Startanimation aufgenommen). (3) CI 51650795670 grün. (4) nur `11-depot` neu.

Pfade ab `Apps/Boerse/Sources/`, V = `Views/`. Tests in `Tests/WirkungTests.swift`, Klasse `RundeNeunTests`.

## Funktion
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| F-D1 | umgesetzt | `DokumentLeser.swift:676`: Ausführungstag, Ausführungsdatum, Ausführung, Handelsdatum gelten als Handelstag. Gilt bei Kauf oder Verkauf nur Valuta, Zahltag, Ex-Tag, „Buchungsdatum“ oder ein Tag mit unbekannter Bezeichnung, wird immer gefragt. Feld heißt „Handelstag“, bei Ausschüttungen „Zahltag“. Tests: Jahreswechsel (Verkauf 30.12., Valuta 4.1. zählt 2026), sechs Nebentage samt unbekannter Bezeichnung. Foto 4c-pruefen-nachfrage | Steht nur ein einziger Tag mit dem Wort „Datum“ da, gilt er weiter ohne Frage. Bei der Frage ist der Nebentag schon eingetragen, „Stimmt so“ übernimmt ihn |
| F-D2 | umgesetzt | Zahl in der nächsten Zeile wird gelesen (`:841`). Gleiche Beschriftung mit gleichem Betrag zählt einmal, außer der ausmachende Betrag enthält sie zweimal; verschieden benannte (Orderentgelt und Börsenentgelt je 4,90) bleiben zwei. Probe für jeden Beleg (`:347`): geht sie nicht auf, sind Gebühren (und beim Verkauf Steuern) offen, bis die Summe stimmt. Beim Kauf Vorschlag mit Rechnung „632,00 € − 630,50 €“. Tests: `testFeesAreNeitherLostNorDoubled`, `testMissingFeeIsAskedUntilTheSumFits` | Nennt der Beleg keinen ausmachenden Betrag, fragt die App nur bei Gebührenzeile ohne Zahl oder doppelter Zeile. Stückzinsen einer Anleihe liest sie nicht, dort wird nun nach der Gebühr gefragt |
| F-D3 | umgesetzt | `:705`; Test mit Spaltenköpfen in beiden Reihenfolgen und zwei Tagen nebeneinander | – |
| F-D4 | umgesetzt | V`PositionView.swift:506`, Tippfläche in der Beschriftung | Am Gerät nicht getippt |
| F-D5 | umgesetzt | V`ErfassenView.swift:806`, „Stück × Kurs = …, eingetragen sind …“, sperrt nicht; Test | Kein Foto |

## Design
| ID | Stand | Beleg | Rest |
|---|---|---|---|
| Boerse-D1 | umgesetzt | Ein Weg für Belegliste, Position und Erträge (V`BelegBlatt.swift:33`). Markiert ist der angetippte Betrag, die letzte Rechenzeile endet mit ihm, sonst steht keine da. Test: Kauf, Verkauf mit Steuer, mit Steuergutschrift, Ausschüttung, Fremdwährung. Fotos 3b-belegzeile, -dunkel, -verkauf, 3b-ertragszeile | Krumme Kurse (15 × 248,6733 €): nur die zweite Zeile. Früher gespeicherte Belege, denen die Zeile „Zu Ihren Gunsten“ oder „… zu Lasten Konto“ fehlt, bleiben dort ohne Marker |
| Boerse-D2 | umgesetzt | V`StartplanView.swift:167`, Bauteil aus 2-startplan verallgemeinert; Fotos 1, 9-en, 11-begruessung, Knopf auf dem kleinen iPhone sichtbar; Test auf Lücken | Das Band liegt hinter der unteren Hälfte der Frage, wie bei der großen Zahl im Startplan. Bewegung nicht angesehen, kein dunkles Foto |
| Boerse-D3 | umgesetzt | Foto 10-begruessung: Gebühr, Frage und Antwort ganz über der Fußleiste | Nur Deutsch angesehen |
| Boerse-D4 | umgesetzt | Fotos 4c-pruefen-unsicher, 10-pruefen | – |
| Boerse-D5 | umgesetzt | Fotos 3e-position, -dunkel, 9-fr-position, 11-position; Teilverkauf unverändert | – |

## Beim eigenen Durchgang gefunden und behoben
- „480 € / 1.000 €“ heißt jetzt „480 € von 1.000 €“; „Noch 3 gratis“ heißt „Noch 3 Belege gratis“.
- Tipp auf den Wert einer Position zeigt jetzt die Rechnung (85 × 128,40 € = 10.914,00 €) statt nur eines Satzes; Tipp auf „0,14 €“ in der Auswertung zeigt, wie daraus 0,14 wird. Fotos 3e-position-wert, 3d-auswertung-rechnung.
- „So gerechnet“ in „Ich“ öffnete Steuerregeln: heißt jetzt „Was steuerlich gilt“, das Blatt ebenso.
- Wissen: Pfeil nach unten statt nach rechts, weil die Zeile an Ort und Stelle aufklappt. Erträge: Pfeil an jeder Zeile, die einen Beleg öffnet.
- Kennzahlen der Erträge sagen, dass sie vor Steuern gelten. „Netto erhalten“ zieht nun auch eine Gebühr auf die Ausschüttung ab.
- Gebühr aus zwei Zeilen: Das Blatt aus „Wissen“ markiert beide und zählt sie zusammen.
- Umgerechnete Belege: Cent-Differenzen gehen in den Kurswert, damit der Betrag in der Liste der abgebuchte ist.
- Nach den ersten Fotos: „Freistellungsauf-trag“ brach auf dem kleinen iPhone um; Rechnung neben dem Vorschlag brach um; Pfeil machte Erträge bei größter Schrift länger.
- Bewusst gelassen: Pfeile in den Erträgen sitzen etwa 1 Punkt unter der Zeilenmitte (erst auf den letzten Fotos gesehen; eine Änderung hätte einen fünften Durchgang gebraucht). Freie Flächen in 1-fragebogen-land, 2c-leer, 3a wie im Design-Bericht.

## Tests
127 vorher, 138 jetzt, kein Name entfallen. Eine Erwartung angepasst: `testMissingDateMustBeConfirmed` erwartet „Handelstag“ statt „Datum“.

## Nicht geprüft
Echtes iPhone, Kamera, echte Belege und PDFs, VoiceOver, Bewegungen, Kauf, Mitteilung, echtes Tippen. Die Rückfrage zur Zahl steht auf dem Foto auf Englisch (4d-rueckfrage-zahl), der ganze Beleg auf Deutsch (4b-ganzer-beleg), Zoom nicht. Neue Texte in es, it, pt, nl stehen auf keinem Foto; kein Muttersprachler hat sie gelesen. „Verkaufte Positionen“ und „Angaben und Buchungen“ haben weiter kein Foto.

**Braucht den Inhaber:** echte anonymisierte Abrechnungen mehrerer Banken (klären F-D1 bis F-D3 am echten Fall); Name, Anschrift und E-Mail auf den Webseiten.
