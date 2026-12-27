# Preiswacht (LimitBell): Ergebnis Runde 14
App-Zweig `claude/preisalarme-leitbild`, Programmstand `6a009569a` (Hauptteil `03d797b96`, danach nur eine Zeile im Test), Fotos-Commit `dad089e66`. Kern, CI und Skripte unverändert. Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`.

| Punkt | Stand | Beleg |
|---|---|---|
| W1 Prüfsatz trotz offener Ausführung | umgesetzt | `Pruefstand.zeile` sagt dann überall, dass nicht geprüft wird, nie „beim Öffnen“ oder „im Hintergrund“ (64). `testNoCheckLineWithoutAVariant` |
| W2 Vorschlag bleibt nach dem Sichern hängen | umgesetzt | Unverändert gesichert folgt er weiter der Ausführung, ein eigener Betrag bleibt. `testSavedSuggestionFollowsTheVariant` |
| W3 fremde Währung auch in der Kaufzeile | umgesetzt | 65 „Shop rechnet in CHF“, auch im Vorlesetext. `testEveryPurchaseNamesTheForeignCurrency` |
| W4 Beispiel statt eigenem Foto | umgesetzt | Fehlt die Dienst-Adresse, bricht die App vor Kamera und Auswertung ab, übernimmt nichts und zählt nichts. `testPhotoWithoutServiceIsNeverAnExample` prüft das Auslesen; die Meldung im Formular ist nicht fotografiert |
| W5 unlesbarer Versand endet stumm | umgesetzt | `Watch.nimmVersand` nennt den Grund, ein zweites Fenster zeigt ihn. `testUnreadableShippingIsExplained` prüft die Regel; das Fenster ist nicht fotografiert |
| E1 Hauptbild beschriftet | umgesetzt, eine Schwäche (siehe unten) | Erster Preis mit Tag, „Ihr Preis 75 €“ an der Linie: 03, 05, 06, 07, probe-01, 08, 19, 34. Versand steht dafür nur noch auf der Einzelseite und im Vorlesetext. Kleine Treppen und der Treffer (04) unverändert. `testStairLabelsNeverTouchTheStairs`, `testStairLabelsNameStartAndTarget` |
| E2 Bezahlseite | umgesetzt | 42, probe-06, 18, 45: drei Haken-Zeilen statt Tabelle, keine Treppe, Gratis-Test nur einmal genannt. Preis, Laufzeit, Verlängerung, Kündigung stehen fest am Knopf; Wiederherstellen, Bedingungen, Datenschutz ebenfalls, bei größter Schrift erst nach Rollen |
| E3 Einstieg und leere Seiten | umgesetzt | 01, 02, 22, 39, dazu probe-07, 13, 16, 22, 27, 29, 32, 33 |
| E4 Kauf ohne Preisbewegung | umgesetzt | Nur Frist und Tage: 37, 52, 57, 62, 64, probe-39, 58, 66, 69, 73. `testUnchangedPurchaseShowsOnlyTheDeadline` |
| E5 Blätter | umgesetzt | „Abbrechen“ statt Kreuz und immer die Produktzeile (15, 58, probe-71, 75, 78, 79); „Freiwillig“ beim Versand (29); Hinweis bei größter Schrift ganz über der Tastatur (probe-55); grauer Knopf ohne Preis (28, 50, 54, 56, probe-53) |
| Zustimmungszeile | umgesetzt | 45: 14 Punkt Abstand, einzeilige Zeilen gleich hoch wie bisher |

**An den Fotos gefunden, nicht behoben**
- 66 (neu, gestiegener Preis): „78,90 € · 18. Nov.“ steht über der zweiten, höheren Stufe statt über der ersten. Nichts überlappt, aber die Zuordnung ist missverständlich. Betrifft Preise, die kurz nach dem Anlegen steigen. Vorschlag: dann den Tag weglassen oder die Beschriftung unter die erste Stufe setzen. Nicht mehr geändert, weil es einen weiteren Mac-Lauf gebraucht hätte.
- 47 und 59 wurden zu früh ausgelöst: 47 zeigt das Blatt noch in Bewegung, in 59 ist das Blatt „Wunschpreis“ noch nicht offen. Dasselbe Blatt ist in probe-71 und probe-79 richtig zu sehen.

**Bitte prüfen**
- Auf der Bezahlseite fehlt der Satz, was immer gratis bleibt. Die Grenzen stehen jetzt in den Haken-Zeilen („statt 3“, „statt 5 insgesamt“), „Kostenlos nutzbar“ steht im Einstieg.
- probe-18: Bei größter Schrift schneidet der Fuß die Erinnerungszeile an. Das zeigt, dass es weitergeht, sieht aber unruhig aus.

**Nicht gebaut** wie vorgegeben: Produktbilder je Zeile, Rand-Knopf beim ersten Preis, „+“ im Reiter Gekauft.

**Offen außerhalb der App:** `testflight.yml` warnt nur, wenn die Dienst-Adresse (`PROXY_URL`) fehlt, und lädt trotzdem hoch. Die App sagt es dann ehrlich, kann aber keine Fotos lesen. CI nicht geändert.

| Lauf | CI | Fotos |
|---|---|---|
| 1 `6e14c8189` | 52117557793 rot: App übersetzt, Testdatei nicht (fehlende Zeile `import PhotoCore`), kein Test lief | nicht gestartet |
| 2 `778357953` (gültiger Stand) | 52120299249 grün, 152 Tests, 0 Fehler | 52124570013 grün, ein Mac |

Tests 144 → 152. `testPaywallMatchesBehaviour` umgestellt, weil Tabelle und Gratis-Satz entfallen: 3, 5 und iOS werden weiter geprüft, neu sind drei Zeilen als feste Zahl und die Zahlen im Satz selbst. Nicht mehr geprüft werden der entfallene Gratis-Satz und die Tabellenspalte „unbegrenzt“. `testTextsPromiseOnlyWhatHappens` prüft zusätzlich in 8 Sprachen Gratis-Grenzen, 24-Stunden-Frist und Zeitraum. Die neuen Tests liefen nicht gegen den alten Stand; sie benutzen neue Funktionen und ließen sich dort nicht übersetzen, W1 ausgenommen.
**Fotos:** 143 im Satz, alle im gültigen Stand neu aufgenommen, außer 25: Die neue Aufnahme kam zu früh, darum liegt dort das Bild aus Runde 13 (sein Bildschirm ist seither nicht geändert). 78 Bilder des Laufs wichen ab (3 neu: 64, 65, 66), diese alle angesehen.

**Nicht geprüft:** echtes iPhone; Tippen, Ziehen und Einfügen von Hand; VoiceOver gehört; echte Shops, Kauf, Mitteilungen; echtes Foto mit und ohne Dienst. Neue Texte nicht muttersprachlich gelesen; Bezahlseite nur auf Deutsch fotografiert. Gebaut auf Intel-Macs, Kern-Tests übersprungen. Noch nicht unabhängig nachgeprüft, keine neuen Designnoten.
