# Preiswacht (LimitBell): Ergebnis Runde 13
App-Zweig `claude/preisalarme-leitbild`, Programmstand `a6ccc7872` (aufbauend auf `984084ee7`), Fotos-Commit `00bf09c8e`. Kern, CI und Skripte unverändert. Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`. Den Hauptteil hat der vorige Bau-Chat geschrieben, `a6ccc7872` ist die Übernahme.

**Warum CI 52015633225 rot war:** kein Fehler der App und kein durchgefallener Test. Die Testdatei ließ sich nicht übersetzen („Expected named member of numeric literal“, `Tests/PruefstandTests.swift:671, 674, 680`). Der Übersetzer kommt mit einer Kommazahl samt Eigenschaft direkt nach einer eckigen Klammer nicht zurecht (`[79.0.editable, …]`). Darum lief in diesem Lauf kein einziger Test. Die drei Listenvergleiche sind jetzt acht Einzelvergleiche mit denselben Sollwerten.

| Punkt | Stand | Beleg |
|---|---|---|
| V1 Wache ohne Namen | umgesetzt | Ohne Angabe wird der Shopname aus dem Link gesichert, er bleibt auch nach „Shop entfernen“. Neue Zeile „Produkt“ zum Ändern (12, 63). `testWatchAlwaysHasAName` |
| V2 Eingabe ohne Link endet stumm | umgesetzt | Einzelseite benutzt denselben Baustein `Behebung`; eigener Satz, wenn der Link schon da ist. `testRejectedLinkIsExplained` prüft die Sätze; das Fenster selbst ist nicht fotografiert |
| V3 „Gekauft“ verspricht eine Prüfung | umgesetzt | Zeile mit Grund und Ausweg (62, probe-73). Auf den Fotos des ersten Laufs stand darüber noch „Prüft auch im Hintergrund“: Der Satz fehlt jetzt, solange alle Käufe mit Link auf die Wahl der Ausführung warten. `testPurchaseSaysWhyItIsNotChecked`, `testNoCheckIsPromisedBeforeTheVariantIsChosen` (neu) |
| V4 „1.299 €“ wird 1,30 | umgesetzt | Drei Ziffern nach dem einzigen Zeichen sind in jeder Region Tausender, außer nach führender 0. `testThreeDigitsAreThousands` ersetzt `testThreeDigitsFollowTheRegion`, der das alte Verhalten verlangte |
| V5 Bild lädt nicht | umgesetzt | Meldung `add.failed`, Eingaben bleiben. `testUnreadablePictureIsReported`; mit echter Mediathek nicht geprüft |
| Wunschpreis eintippen ohne Systemfenster | umgesetzt | Eigenes Blatt, der Satz rechnet beim Tippen mit: 15, 58, 59, probe-70, 71, 74, 75, 78, 79. `testTargetSheetTellsTheTruthWhileTyping`, `testTargetSheetAndPageAgree` |
| Ausführungen direkt auf der Seite | umgesetzt | 51, 60, probe-64, 76, 80; Wahl änderbar (30, 61). `testChosenVariantCanBeChanged` |
| Größte Schrift: „Link einfügen“ und „Nur merken“ | umgesetzt | probe-52 |
| Größte Schrift: Griff frei nach Preiseingabe | umgesetzt | probe-65. `testDoneRequestDisappears` |
| „Ich“ mit Kopfzeile beim Rollen | umgesetzt | 45, probe-72, probe-77 |

**An den Fotos gefunden und behoben**
- „Nutzungsbedingung / en“ brach in größter Schrift ohne Trennstrich um (probe-72), jetzt „Nutzungsbedingun-gen“. Niederländisch genauso geändert, nicht fotografiert.
- 63 zeigte die Liste statt des Blatts, weil das Foto zu früh kam. Bei Fotos bleibt der Schirm jetzt leer, bis die Unterseite oder das Blatt offen ist. Im normalen Gebrauch ohne Wirkung.

**Bitte prüfen**
- Auf „Wache“ steht der Prüfsatz auch dann noch, wenn alles auf eine Ausführung wartet. Dort sagt der Titel schon „0 von 1 Preisen bewacht.“, darum nicht geändert.

**Nicht gebaut** aus den Designlisten von Runde 12: Mulden unter der Ersparnis auf „Ich“, Mulde statt Zahl im Menüsymbol, höhere Zeichnung in 39, „bisher 75 €“ in 14, kürzerer Absatz in 33.

| Lauf | CI | Fotos |
|---|---|---|
| 1 `984084ee7` (voriger Chat) | 52015633225 rot, Testdatei nicht übersetzbar | 52015822973 grün |
| 2 `a6ccc7872` (gültiger Stand) | 52100387565 grün, 144 Tests, 0 Fehler | 52103536795: 1. Versuch rot, der Mac verlor nach 45 Minuten die Verbindung zu GitHub; 2. Versuch grün, 37 Bilder auf einem Mac |

Tests 135 → 144. Außer dem in V4 genannten keiner ersetzt, keiner abgeschwächt.
**Fotos:** 140 im Satz, 36 neu oder geändert, diese alle angesehen. Im gültigen Stand sind nur die 37 Seiten neu aufgenommen, die `a6ccc7872` berührt (Einzelseiten, Blätter darauf, „Gekauft“ mit Ausführung, „Ich“ gerollt); der Rest stammt aus `984084ee7` oder ist seit Runde 12 gleich. 15 kam im letzten Lauf vor der Tastatur; im Satz liegt das Bild aus `984084ee7`, der Code dieses Blatts ist gleich. probe-37 ist nach zwei verfrühten Aufnahmen jetzt aus dem gültigen Stand bestätigt.

**Nicht geprüft:** echtes iPhone; Tippen, Löschen und Einfügen von Hand; Bild nur in iCloud; VoiceOver gehört; echte Shops, Kauf, Mitteilungen. Neue Texte nicht muttersprachlich gelesen und nur auf Deutsch fotografiert. Gebaut auf Intel-Macs, Kern-Tests übersprungen. Noch nicht unabhängig nachgeprüft, keine neuen Designnoten.
