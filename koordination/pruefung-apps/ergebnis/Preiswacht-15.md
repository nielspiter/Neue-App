# Preiswacht (LimitBell): Ergebnis Runde 15, Nachtrag Runde 16
App-Zweig `claude/preisalarme-leitbild`. Runde 15: `74dcb3820` (Hauptteil `37a768f02`). Runde 16: `c7de40eeb6dac905e286ae8386211923ff3adfbe`. Kern, CI und Skripte unverändert. Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`, Tests in `Tests/PruefstandTests.swift`.

## Nachtrag Runde 16 (Aufgaben aus der Design-Prüfung der Bilder 15)
Gebaut, auf GitHub gestartet, Ergebnis steht aus. Neue Bilder sind noch nicht angesehen.

| Punkt | Stand | Änderung und Test |
|---|---|---|
| E1 Kopfleiste (13) | gebaut | Deckt auf jeder Unterseite immer, nicht erst mit dem Titel. Titel ganz oder gar nicht, ohne Übergang; er erscheint, wenn der Seitentitel ganz verdeckt ist. Ursache in 13: Aufnahme mitten im Einblenden. `testHeaderBarAlwaysCovers` (rote Fläche darf hell und dunkel nicht durchscheinen, dazu die Rollpositionen) |
| E2 Blatt „Preis eintragen“ (probe-55, probe-54) | gebaut | Kein Fehler der App: Das Bild der Runde 14 zeigt dasselbe Blatt vollständig. Die in Runde 15 eingebaute Foto-Wartezeit hielt den Inhalt zurück, während die Tastatur schon stand. Aus Code und altem Bild geschlossen, nicht im Simulator nachgestellt. Jetzt kommt die Tastatur auf Fotos erst nach dem Blatt, Blatt und Seite dahinter erscheinen zusammen. Aufbau wie probe-70: Hinweis entfällt bei größter Schrift, VoiceOver liest ihn am Knopf. Kein Test möglich, Beleg sind die neuen Fotos |
| E3 Strich statt Preis (67, 68, 27) | gebaut | „Welche Ausführung?“ bzw. „Noch kein Preis“. 67: Titel „Noch eine Angabe fehlt.“, gepunktete Treppe, kein Safari-Tipp. Gilt für jede Wache ohne Preis, auch vorgelesen. `testNoPriceIsSaidInWords` |
| E4 Ausführungen (51, 60, 30-Blatt) | gebaut | Kreis vor jeder Zeile, füllt sich beim Tippen mit Haken; „Welche Ausführung?“ als einzige Überschrift, „Preis selbst eintragen“ grau. Name und Laden folgen nach der Wahl. `testVariantQuestionIsAskedOnce`; die Kreise belegen nur die Fotos |
| E5 „Ich“ (43–45) | gebaut | Absatz und Überschrift weg, erste Zeile unter „Datenschutz und Hilfe“: „Ihre Daten“, darunter „Nie: Konto, Werbung, Tracking“, öffnet das Datenblatt. Alle gestrichenen Angaben stehen dort. Kein eigener Test |
| E6 „frei“ beim Versand (69) | gebaut | „frei“, „gratis“, „kostenlos“ und die Wörter der acht Sprachen gelten als 0 €, im Formular und auf der Einzelseite. „frei ab 50 €“ und „nicht frei“ bleiben unlesbar. `testFreeShippingMayBeWritten`; die Regel lief zusätzlich unter Linux mit allen Wörtern fehlerfrei |

**Entscheidungen**
- 67 behält die Zeile „Ohne Ausführung nicht geprüft“ (nur Prüfer A wollte sie streichen): Sie sagt ehrlich, dass gerade nichts geprüft wird.
- 51 und 60 behalten die Zeile „Link“ (Prüfer C: erst nach der Wahl): Sonst ließe sich ein falscher Link nicht mehr ändern.
- Falltabelle (`alleSagenDasselbe`): Der erwartete Titel einer einzelnen Wache mit offener Ausführung ist jetzt der neue Satz. Sonst kein Test geändert.
- Nicht gebaut, weil nicht beauftragt: Name am gelben Griff (A-D4), Knopf ohne Preis (B-D3), Währungszeile (B-D5), Zeichnung bei größter Schrift (B-D6), neuer Fehlersatz (C-D3).

**Fotos:** 158 statt 153. Neu: 70 (Versand „frei“), probe-88 bis 91 (offene Ausführung groß und klein, gelöschte Messung dunkel). 69 zeigt jetzt echten Unsinn („abc“).

| Lauf 16, Zweig `claude/pruef-preiswacht16` (`cc80f8f00`) | Nummer | Stand 28.12., 08:43 UTC |
|---|---|---|
| Bau und Tests | 52259039953 | läuft |
| voller Fotosatz, drei Teile | 52259063909 | läuft |

## Runde 15

| Punkt | Stand | Änderung und Test |
|---|---|---|
| E1 offene Ausführung | gebaut | Ein voller Knopf „Ausführung wählen“ beim Kauf und auf der Einzelseite, Shop als Textlink; der Tipp in der Liste öffnet gleich die Auswahl. Gleiche Art mit behoben: Wache in der Liste und ihre Einzelseite (67, 68); ohne Netz sagt es ein Fenster statt nichts. `testMissingVariantIsTheNextStep` |
| E2 Bezahlseite | gebaut | Treppe mit nachgebender Linie, nimmt nur den freien Platz; Pflichtangaben unverändert. `testPaywallPictureNeverPushesThePrices` |
| E3 Shop-Knopf | gebaut | Vor dem Treffer nur Umriss, beim Treffer voll. Im Verlauf kein inhaltlicher Einwand dagegen gefunden |
| E4 neuer Link (27) | gebaut | Alter Preis, Wunsch, Name, Laden und Meldung gelten nicht mehr; mit dem alten Link kommt alles zurück. `testAnotherLinkHidesTheOldPage` |
| E5 Startpreis (66) | gebaut | Steht unter der ersten Stufe, wenn die Treppe gleich steigt. `testStartPriceStandsAtTheFirstStep` |
| X1 Versand je Messung | gebaut | Wechselt der Versand, wird der bisherige an den alten Messungen festgehalten; ältere Daten bleiben lesbar. `testEveryPriceKeepsItsShipping`, `testOldPricesWithoutShippingStayReadable` |
| X2 Währung nach der Frist | gebaut | `testCurrencyIsSilentAfterTheDeadline` |
| X3 unlesbare Beträge beim Anlegen | gebaut | Grund steht da, Sichern gesperrt. `testUnreadableAmountsInTheFormNameAReason` |

| Lauf 15, Zweig `claude/pruef-preiswacht15` | CI | Fotos |
|---|---|---|
| 1 `37a768f02` | 52144039673 rot: zwei Schreibfehler in der Testdatei, kein Test lief | nicht gestartet |
| 2 `74dcb3820` | 52166089360 grün, 160 Tests, 0 Fehler | 52179133273 grün |

Die Fotos der Runde 15 liegen nur auf dem Prüfzweig (`f5973ce8b`), nicht auf dem App-Zweig. Dort liegt noch der Satz der Runde 14.

**Offen**
- Ergebnis beider Läufe 16, dann den vollen Satz auf den App-Zweig holen und jedes Bild ansehen, zuerst 13, probe-90, probe-55, probe-54, 27, 67, 68, 51, 60, 43 bis 45, 69, 70.
- `testflight.yml` warnt nur, wenn die Dienst-Adresse fehlt, und lädt trotzdem hoch. CI nicht geändert.
