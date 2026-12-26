# Preiswacht (LimitBell): Ergebnis Runde 11
App-Zweig `claude/preisalarme-leitbild`, Programmstand `c404dcb18`, Fotos-Commit `e3eb92253`. Kern, CI und Skripte unverändert. Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`.

| Punkt | Stand | Beleg |
|---|---|---|
| T1 Prüfstand an einer Stelle | umgesetzt | `Watch.befund` in `Sources/Models.swift`, abgeleitet aus allen Shops, unabhängig von der Reihenfolge. Titel, Zeile, Einzelseite und VoiceOver lesen nur noch das. `lastError` wird nicht mehr geschrieben und gilt nur für alte Wachen ohne Shop-Liste |
| T1a „ab“ beim Anlegen | umgesetzt | Das Formular sichert den Befund der Seite am Shop, auch „gesperrt“, „kein Preis“, „Ausführungen“ (`Eingabe.wache`) |
| T1b ohne Netz geöffnet | umgesetzt | Ein Grund, der von der Seite kam, bleibt bis zum nächsten Lesen (`ShopLink.gescheitert`). Der falsche Test ist umgestellt |
| T1c lesbarer Shop entfernt | umgesetzt | folgt aus der Ableitung |
| Falltabelle | umgesetzt | `Tests/PruefstandTests.swift`: 7 Shop-Zustände, 0 bis 3 Shops, jede Reihenfolge der Antworten; dazu angelegt, ohne Netz, jeder Shop entfernt, Link geändert. Neustart mit echtem Speicher für alle Einzelfälle und Paare. Meldung gegen Titel. Alte Daten |
| T2 Ausführung bleibt | umgesetzt | `testChosenVariantSurvivesAnOwnPrice`: Seite holen, wählen, Preis ändern oder Foto, sichern, prüfen |
| T3 „Kein Link gefunden.“ | umgesetzt | verschwindet mit jeder Änderung des Links; `testMissingLinkMessageGoesWithTheNextInput` |
| Treffer auf der Einzelseite | umgesetzt | dieselbe Mulde wie auf dem Start, Schild auf der geraden Linie, Kaufknopf direkt unter dem Diagramm und nur einmal; ohne Bewegung. Fotos 16, probe-62 (größte Schrift), probe-63 (klein) |
| Seite ohne lesbaren Preis | umgesetzt | zweizeiliger Hinweis ohne Rot, Knopf bis zur Preiseingabe grau, beim Wunschpreis „Freiwillig“ statt „0“. Fotos 28, probe-53 |
| Bezahlseite, größte Schrift | umgesetzt | Abbuchungstag, Betrag und Verlängerung ohne Rollen, Knopf einzeilig „7 Tage gratis“; ging ohne Kern. Foto probe-18 |
| Versandzeile beim Preis | umgesetzt | größte Schrift: direkt unter „75 €“, Knopf ohne Rollen sichtbar. Foto probe-10 |
| Doppelte Trennlinie | umgesetzt | genau eine Linie. Fotos 12, 13, 41; in probe-60 liegt die Zeile „Versand“ unter dem Bildrand |
| Kleine Linien ehrlich | **teilweise** | Fehlen 30 % oder mehr, ist die gelbe Linie gestrichelt und liegt ganz unten (probe-19). Den Abstand nach Prozent habe ich nicht gebaut: Dann wäre 1 € in einer Treppe nicht mehr überall gleich hoch (Regel und Test aus Runde 9) |

**Zusätzlich:** Shops mit verschiedenen fremden Währungen galten als bewacht, jetzt nicht mehr, mit Ausweg „Preis eintragen“. „zuletzt …“ stand auch da, wenn kein Preis gelesen war. „Ausführungen“ (51) und „Foto ohne Preis“ (20) sind ebenfalls ruhige Hinweise.
**Umbau:** Die Logik des Formulars liegt jetzt in `Sources/Eingabe.swift`, nur so geht ein Test durch das Sichern. Aussehen und Wege sind gleich.
**Weggelassen (je nur ein Prüfer):** großer Betrag in „Gekauft“ bei größter Schrift, größeres Schild im Anlegen, Vibration beim Öffnen des Treffers.

| Lauf | CI | Fotos |
|---|---|---|
| 1 `eb37625f2` | 51901526130 grün, 128 Tests | 51901646665: Teil 1 hing nach 150 Minuten ohne ein Bild, zweiter Anlauf grün; 113 |
| 2 `c404dcb18` (gültiger Stand) | 51953956693 grün, 128 Tests, 0 Fehler | 51954109503 grün, 3 (20, probe-03, probe-18) |

Tests 113 → 128, keiner gelöscht. Vier Erwartungen lesen `befund` statt `lastError`, der Netzfall ist umgedreht. Die Logiktests liefen vorab auch auf Linux; mit dem alten Verhalten schlagen sie dort an.
**Fotos:** 113, alle angesehen. 110 stammen aus Lauf 1: Lauf 2 änderte nur den Umbruch der Abbuchungszeile in größter Schrift und die Farbe der Meldung in 20. probe-03 war in Lauf 1 zu früh aufgenommen.

**Nicht geprüft:** echtes iPhone, Tippen und Ziehen von Hand (auch das Ziehen der Linie über die Trefferschwelle), VoiceOver gehört, echte Shops, Kauf, Mitteilungen auf dem Gerät. 320 pt nur gerechnet; auf Französisch und Portugiesisch bricht die Abbuchungszeile dort einmal mehr um. Neue Texte nicht muttersprachlich gelesen. Die neue Zeile „Shop mit anderer Währung“ ist auf keinem Foto. Gebaut auf Intel-Macs, Kern-Tests übersprungen.
