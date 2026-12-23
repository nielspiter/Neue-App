# Hausrunde (Lapio) – Ergebnis Runde 4
- Zweig `claude/laufen-leitbild`, Commit `d9039f8e2` (Kern in dieser Runde unverändert)
- Bau und Tests: Lauf 51305969059 grün, 55 Tests, 0 Fehler, auf genau diesem Stand
- Fotos: volle Serie Lauf 51262148745 (Stand `482ae2daa`), danach nur 6, 6b, 21, 27 neu (Lauf 51279865664), zuletzt 6b und 27 (Lauf 51306188604, letzter Stand). Alle angesehen, keine leeren Fotos. Zweig `claude/pruef-hausrunde`
- `scripts/screenshots.sh` von hebc7k (73469fc0a) übernommen

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| H1 Umwege und Abkürzungen | umgesetzt | `RouteMath.usualLength`, Regel unten. Test `testUmwegeUndAbkuerzungenVerfaelschenNichts` mit 14 Reihen, darunter beide aus der Prüfung (jeweils 24:40) | Grenze unten |
| H2 Bestzeit aus einer Abkürzung | umgesetzt | Rundenlänge hängt immer an allen Einheiten, auch wenn eine nicht mit verglichen wird. `testAbkuerzungHatKeinenAbstand` | Einzige ganze Runde: kein Vergleich, der Name der Runde bleibt stehen |
| H3 VoiceOver „kürzer“ | umgesetzt | `Library.spoken` nutzt denselben Text wie die Zeile. Test `testVorlesenNenntDieAbkuerzung` | VoiceOver nicht angehört |
| H4 Lupe nennt den Rest falsch | umgesetzt | `SummaryView.splitName`: „0,5 km“ statt „km 5“, gleiche Quelle wie die Tafel. Test `testLetzterAbschnittHeisstNachSeinerLaenge` | – |
| D1 Jahresringe | umgesetzt, Weg geändert | Bilder 4, 11, 15, 20. Test `testRingeJeLauf` | Abweichung unten; Animation nicht angesehen |
| D2 Auswertung | umgesetzt | Bilder 6, 6b, 6c, 21, 24: ein Knopf unten fest, Karte rund 318 pt breit, Höhenprofil unter „Alle Kilometer“ | Verwerfen ist ein Papierkorb-Symbol und fragt jetzt nach |
| D3 Größte Schrift | umgesetzt | Bilder 15, 16, 17, 18, 26, 27: Wahl in Zeilen mit Haken, Wochen als Liste mit Balken, Tempo sichtbar | Statt der verlangten 180 pt ist die Karte beim Aufzeichnen bis 280 pt hoch, weil Platz war |
| D4 „Schneller“ sichtbar | umgesetzt | Bilder 6, 21, 24: Strichstärken 7, 5 und 3 pt, Kontur im Hellen | Der Test verlangte bisher gleiche Stärke; auf die neue Vorgabe umgestellt |
| D5 Zahlen, Ende von Heute | umgesetzt | Überall +36 s (4, 6, 7). Test `testAbstandAusDenAngezeigtenSekunden`. Seerunde steht auf 4 nur einmal, jede Zeile ganz | Die gerundeten Kilometer-Abstände können zusammen 1 s neben dem Gesamtabstand liegen (6b: 37 statt 36) |
| D6 Kleintext, Bezahlseite | umgesetzt | Bilder 8, 9, 10, 23, 25: nichts unter 13 pt, drei Zeilen Nutzen, Lupe frei in der Runde, 9 beginnt mit dem Wochenziel | – |

**H1, so gilt es jetzt:** Es zählt die Gruppe der Läufe, die höchstens 3,5 % auseinander liegen. Ihre ersten drei legen die Länge fest (mittlerer Wert). Einzelne Umwege und Abkürzungen ändern nichts. Erst fünf gleiche andere Läufe in Folge gelten als dauerhaft geänderte Strecke; steht die alte Länge nur auf einem einzigen Lauf, reichen drei. Die Reihenfolge richtet sich nach dem Datum.
- Nachgerechnet in Python mit 19 Reihen und je 4000 Zufallsreihen: Bei 1 % GPS-Schwankung gelten rund 4 % der ganzen Runden als „kürzer“, bei 1,5 % rund 12 %. Eine 8 % kürzere Strecke zählte in höchstens 1 von 4000 Reihen.
- **Grenze:** Wer fünfmal in Folge abkürzt, bekommt die kürzere Strecke als neue Runde mit eigener Bestzeit. Abkürzungen bis 2 % sind nicht von GPS-Fehlern zu unterscheiden. War der erste Lauf ein Umweg, stimmt die Länge nach drei gleichen Läufen.

**D1, Abweichung:** Die Ringe liegen außen statt innen. An 11 Streckenformen als Bild erprobt (`scratchpad/r4/rings.png`): Innen laufen sie bei eingeschnürten Strecken zusammen und fehlen bei Hin-und-zurück-Wegen ganz; außen bleiben alle Formen sauber. Ein Ring je Lauf, höchstens sechs, deshalb bei 6 Läufen 6 Ringe statt der verlangten 5. Genau einer ist grün: der echte Bestzeit-Lauf.

**Zusätzlich behoben:** „Ich“ zeigte Beispielpreise, solange der App Store keine Preise geliefert hatte. Jetzt stehen dort nur echte Preise. Schnelle Kilometer nebeneinander haben keine Naht mehr.
**Geänderter Test:** `testAbkuerzungHatKeinenAbstand` erwartet jetzt, wie in der Prüfung verlangt, kein Ziel, wenn nur die Abkürzung übrig bleibt.
**Nicht angesehen oder geprüft:** neuer Ring nach dem Speichern, „Bewegung reduzieren“, Ringe in der Einzelansicht einer Runde, kleine iPhones, die Sprachen fr, es, it, pt, nl als Bild; kein Gerät.
**Offen beim Inhaber:** P2 Apple Health in TestFlight, P8 Feldtest (echte GPS-Schwankung).
