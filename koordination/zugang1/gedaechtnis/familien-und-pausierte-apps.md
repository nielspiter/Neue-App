# Familien, Fokus und Stand pausierter Apps (Notizen 28.11.–4.12.)

## Fokus (gilt)
- Niels 4.12. 19:52 UTC: bis auf Weiteres nur GainPlate. Wiederwert, Zutatenklar, Fundwert, Fangbuch pausiert (Wiederaufnahme ca. 9.12. laut Notizen). Vorher (3.12.): GainPlate + Wiederwert + Zutatenklar bis Monatsende marktreif, GainPlate Vorrang.
- scripts/aktive_apps.txt steuert, welche Apps die CI baut. Aufheben nur auf Niels' Wort; danach einmal alle Apps bauen (übrige Apps sind gegen den neuen Kern ungeprüft).
- Kern-Arbeit nur, was die aktiven Apps brauchen; andere Kern-Wünsche notieren. Kern-Push baut alle aktiven Apps: sparsam pushen.

## Familien und Champions (Niels 28.11.)
- Je Familie EINE App (Champion) zur Perfektion, daraus ein Familien-Baustein im Kern, erst dann die Geschwister.
- 1 Verkaufen/Wert: Wiederwert (Kartenwert, Fundwert, Habgut). 2 Verstehen/Korrigieren: Rotstift (Briefklar). 3 Essen/Tagesziel: GainPlate (Grünteller, Ketoblick, Restlos, Menüwahl). 4 Schaden/Rat: Wandklar (Handfest, Pfotencheck, Rasenrat, Leichtraum). 5 Verträglichkeit: Zutatenklar (Spurenfrei, Bauchgefühl). 6 Verlauf am Körper: offen (Formwerk, Haltungscheck, Haarbild, Lächelcheck). 7 Stil: Stilfaden (Farbsaison). 8 Entdecken/Logbuch: Fangbuch (Entdeckerfuchs).
- Zusammengelegt: Wiederwert + Verkaufsklar + Kaufradar = eine App; Fundwert trägt Möbelwert als Bereich „Möbel“ (Rezept furniture.ts).

## Git-Regel Kern
- Kern-Dateien auf App-Zweigen nie per `git checkout <zweig> -- <datei>` zurücksetzen. Nur origin/claude/project-thread-hebc7k einmischen; bei Konflikten in fremden Bildschirmfotos die hebc7k-Fassung nehmen. (Lehre 29.11.: so gingen zwei Kern-Korrekturen verloren.)

## Kauf-Prüfung (Kern)
- Test qa/StoreTests/StoreFlowTests.swift (Apps/<App>/Config/Store.storekit aus scripts/qa_storekit.py). In der CI werden Preise/Gratis-Tage geprüft (live aus App Store Connect); Kauf selbst geht nicht (CODE_SIGNING_ALLOWED=NO), Test meldet „übersprungen“. Kauf/Wiederherstellen nur auf echtem iPhone.
- Kern hat u. a. Theme.premium, ScanFailure/ScanFallback, ScanFlowConfig.alternateEntry („Anders eintragen“), AppConfig(freeScans: 0), Tiefensensor (measuresDepth, Standard aus). Proxy sendet prompt_cache_key = Rezept + Sprache.

## Fangbuch (Zweig 4jj6gj, pausiert)
- Schonmaß/Schonzeit nie von der KI, nur aus Tabellen Apps/Fangbuch/Sources/Rules.swift. Geprüft aus amtlichen Texten: Bayern, BW, Hessen, Niedersachsen, NRW; Ablaufdatum 31.12.2027 (danach „nicht geprüft“). Nächste: RP, SN, TH, dann AT. BW/HE nur über Chrome lesbar.
- Grün nur mit vom Nutzer bestätigter Art UND selbst gemessener Länge. Wetter über WeatherKit (Schalter FANGBUCH_WEATHERKIT=YES).
- Stand 4.12.: 408a7b2b grün, Kopf 6d7ef4c8. Preis-Karte 24,99 €/Jahr, 3,49 €/Monat (Frist 11.12.). Grenze vorläufig 20 Fänge/Tag. Prüfwerkzeug Apps/Fangbuch/tools/regeln_pruefen.py.
- Beim Wiederaufnehmen: Fotos [fotos:3-,5-,6-,7-,8-,10-g], wortgetreue Verordnungs-Auszüge per Chrome, Modellwahl 12.12.

## Fundwert (Zweig cyklnn, pausiert)
- Letzter grüner Bau 468b645d (in hebc7k 4f3a437a, Prüfer 83,9). Danach ungebaut 01a1b4e7 (laut Prüfer dann 86,4). Preis-Karte 39,99/7,99 (Frist 11.12.). Faire Grenze Abo 10/Tag, 100/Monat (vorläufig).
- Möbel über zweiten CoreServices mit id „furniture“ (Notlösung). Preise auf feste Stufen gerundet (gleiche Zahl bei gleichem Stück). Flohmarkt-Urteil 3 Stufen.
- Beim Weitermachen: hebc7k einmischen (aktive_apps.txt der cyklnn-Fassung behalten), ein Bau mit [fotos], Prüfer neu. Nicht selbst in hebc7k einmischen.

## Entdeckerfuchs (Zweig v7gu3c), Farbsaison (Zweig npwn79)
- Entdeckerfuchs (Proxy kids): Lehre: Vision-Körper-/Hand-Modelle fehlen im Simulator; Menschen-Sperre braucht Gesicht + Umriss als Pflicht. Offen: Familien-App oder Kinder-Kategorie.
- Farbsaison: Menü Typ · Palette · Tücher-Probe · Verlauf · Profil; gleiches Foto = gleiches Ergebnis (Fingerabdruck); schlechtes Licht wird abgelehnt.

## Funktionsvergleich je App
- docs/branche/funktionen/<App>.md (README mit N5 je App), Kurzblock in Apps/<App>/SOLL.md, Kennzahlen docs/ERLEBNIS_KENNZAHLEN.md, Lehren docs/ERKENNTNISSE.md.
- Store-Daten: itunes.apple.com/search, /lookup, /{cc}/rss/customerreviews/id={id}/sortBy=mostHelpful/json per fetch im eingebauten Browser auf Niels' Mac. IDs nie raten.
- Befunde: Sterne täuschen (geschriebene Bewertungen 1,5–2,8, wo die Bezahlseite erst nach allen Eingaben kommt). „Foto rein“ ist fast überall besetzt; Vorsprung über Ehrlichkeit, deutschen Bezug, Schritt danach.
