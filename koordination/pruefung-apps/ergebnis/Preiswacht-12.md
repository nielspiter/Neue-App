# Preiswacht (LimitBell): Ergebnis Runde 12
App-Zweig `claude/preisalarme-leitbild`, Programmstand `d5ca24fd1`, Fotos-Commit `aabb71f2c`. Kern, CI und Skripte unverändert. Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`.

| Punkt | Stand | Beleg |
|---|---|---|
| U1 Kaufknopf und großer Preis | umgesetzt | Eine Regel `Watch.zaehlt` für Treppe, Alarm, Reihenfolge und Knopf. Gerechnet ab der letzten gelesenen Seite, damit Preis und Knopf auch ohne Netz beim selben Shop bleiben. Wird ein Shop zu „ab“ oder „Ausführungen“, gilt sofort der nächste. `testButtonLeadsToTheShopWithTheShownPrice` (10 Tage, beide Reihenfolgen, alle Seiten-Zustände) |
| U2 Zahl am Reiter | umgesetzt | `PriceRules.treffer` zählt wie der Titel; echte Treffer stehen über nicht lieferbaren. `testTabCountsOnlyRealHits` |
| U3 Zwischenwert als Wunschpreis | umgesetzt | Ohne Preis kein Vorschlag, eigener Wunschpreis bleibt. Gleicher Fehler beim Foto gefunden und behoben: Nach einem neuen Foto galt der Vorschlag des alten Preises. `testNoLeftoverSuggestionBecomesTheTarget` (Ziffer für Ziffer, dann Shop-Antwort) |
| 2 Mehrere Ausführungen | umgesetzt | 51, probe-64: ein gefüllter Knopf, keine 0; „Preis selbst eintragen“ zeigt das Formular (56). `testVariantQuestionStandsAlone` |
| 3 Seite ohne lesbaren Preis | umgesetzt | 28, 50, probe-53 „Preis eintragen“; 54 Schreibmarke im Feld; 55, probe-65, probe-68 „Preis merken“ mit Satz. Wunschpreis direkt unter dem Preis. `testButtonPromisesWhatTheWatchKeeps`: Knopf und Satz gegen `Watch.befund`, alle sieben Befunde, drei Reiter |
| 4 Eingabestrich | umgesetzt | 31, 54, probe-55; `testCaretMatchesTheDigits` misst am echten Feld: Ziffernhöhe, 4 pt Abstand, mindestens 8 pt zur Beschriftung |
| 5 Eigenes Foto im Schild | umgesetzt | 18, probe-67. Keine neue Bewegung |
| 6 Kauf ohne Link | umgesetzt | 52, 57, probe-66, probe-69, auch auf der Seite des Kaufs. `testPurchaseWithoutLinkAsksForIt` |
| 6 „30 € zurück“ | umgesetzt | 41 |
| 6 Doppelte Prüfzeile | umgesetzt | 40, probe-59. Ohne Plus steht „Plus ansehen“ jetzt unter „Shops“ (nicht fotografiert) |

**Entscheidungen, bitte prüfen**
- Der Satz lautet „LimitBell kann diesen Shop **derzeit** nicht automatisch prüfen“, weil die App es bei jedem Öffnen weiter versucht. Eigene Sätze für „Ausführung nicht gewählt“ und „Shop rechnet in CHF“.
- Steht der eigene Preis in einer anderen Währung als der Shop, heißt der Knopf „Preis merken“, und die Wache fragt sofort nach der Währung (bisher erst nach der ersten Prüfung).
- Mit Link lässt sich auch ohne Produktnamen sichern; dann steht überall der Shopname. Sonst wäre der Knopf auf Seiten ohne lesbaren Preis oft grau geblieben.
- Das Preisfeld ist jetzt ein UIKit-Feld, nur dort lässt sich der Strich einstellen. Das betrifft auch „Kauf eintragen“.
- Zusätzlich: 12 pt zwischen Knopf und Tastatur, vorher klebte er daran.

**Nicht gebaut** wie vorgegeben: Mulden auf „Ich“, Umrissknopf, Beschriftung der Treppe, wandernde Linie. Das Bild in 52 ist nicht gekürzt, der Knopf ist auch klein ohne Rollen sichtbar.

| Lauf | CI | Fotos |
|---|---|---|
| ohne Mac, von mir abgebrochen `9d9a3f6d8` | 51971480839 | 51971721124 |
| 1 `395279b2e` | 51972714432 grün, 135 Tests | 51974088820 grün, 123 |
| 2 `d5ca24fd1` (gültiger Stand) | 52001526888 grün, 135 Tests, 0 Fehler | 52001689153 grün, 3 (31, 54, probe-37) |

Tests 128 → 135, keiner gelöscht oder abgeschwächt. Die Logiktests liefen vorab auch auf Linux.
**Fotos:** 123, alle angesehen. 120 aus Lauf 1; Lauf 2 änderte nur den Abstand zur Tastatur und hält die Schreibmarke auf Fotos ruhig. probe-37 kam in beiden Läufen zu früh; dort bleibt das Bild aus Runde 11, der Code dieser Seite ist unverändert. Das „eigene Foto“ in 18 und probe-67 ist gezeichnet.

**Nicht geprüft:** echtes iPhone; Tippen, Löschen und Einfügen im neuen Preisfeld von Hand; Schreibmarke mitten in der Zahl; echtes Kamerafoto im Schild; VoiceOver gehört; echte Shops, Kauf, Mitteilungen. 320 pt nur gerechnet. Neue Texte nicht muttersprachlich gelesen und nur auf Deutsch fotografiert. Gebaut auf Intel-Macs, Kern-Tests übersprungen.
