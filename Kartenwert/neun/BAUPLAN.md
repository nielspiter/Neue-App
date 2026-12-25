# Bauplan gegenüber dem Code (Stand 1d9dbdc3), nach Wirkung
Pfade ab `Apps/Kartenwert/`. Maße in pt bei 393 Breite. Texte de / en; alle acht Sprachen füllen, danach `check_strings.py`. „neu“ = neuer Schlüssel, „ändern“ = Wortlaut des vorhandenen.

**Nach beiden Prüfungen geändert; wo es dem Text darunter widerspricht, gilt diese Liste (und die Bilder):**
- 01: „Zu vielen Karten siehst du den Marktpreis. Bei Münzen trägst du den Preis selbst ein.“ (`welcome.sub`).
- 02, 09: Mehrfache als Stapel (Versatz 5, höchstens zwei dahinter, erst ab Breite 64). Satz `value.where.sub.stack` „Größer heißt zusammen mehr wert“. Kleinstes Bild 44, bevor der Münzfaktor dazukommt.
- 04: `price.market.noCondition` „Marktpreis, Zustand nicht eingerechnet“ statt `price.market.for`, darunter `quote.asOf` mit Pfeil. Die Zustandszeile ist als Ganzes tippbar: `cond.byPhoto`, darunter `cond.look` „Ecken und Kanten ansehen“, Pfeil statt „Ändern“. `cond.*.notPriced` entfallen.
- 05: „Ändern“ (`fix.short`) rechts neben „Zustand: fast neu“. Vorschauen Zoom 1,4.
- 06: Taschen 98 bei 393 Breite, höchstens 104. Streifen 52 hoch, 16 darüber, 12 darunter.
- 07: Statt der Rechnung in drei Spalten: `history.pieces` „für 6 von 8 Stück“ unter dem Zuwachs, unter der Linie eine Zeile `history.without` „64 € noch ohne Verlauf“ mit `history.without.sub`. Summe auch bei „Zum Verkaufen vorgemerkt“. „Als Nächstes“ nutzt `road.next`.
- 10: Titel höchstens 34, Nebentext höchstens 28, ohne den Satz zur Bildgröße.

1. **Ergebnis** (`Sources/Views/CardResultView.swift` `first`, `RevealedCard`; `PriceParts.swift` `PriceBlock`, `PriceScale`, `ConditionRow`; Bild 04)
   - Alles bis zur Linie mittig. Karte 188 breit, Oberkante 76 (zwischen den Kopfknöpfen), Schatten 0/22/34. `sizes: [188, 176, 164, 150, 140, 128, 116, 104, 92, 80]`. Die zwei Rückseiten liegen nur beim Umdrehen dahinter, danach in 0,25 s ausblenden.
   - Name 22 semibold (17 unter der Karte), Set und Nummer 15 grau, Betrag 84.
   - Skala 216 breit, 6 unter dem Betrag: eine Zeile 13 mit „55 €“, „Letzte 30 Tage“ grau, „62 €“; darunter Linie 2 und blauer Strich 3 × 20. Endstriche entfallen.
   - Tippzeile, 21 darunter, zwei Zeilen: `price.market.for` neu „Marktpreis für gut erhaltene Karten“ / “Market price for well-kept cards” (15 medium), darunter Quelle, Stand und Pfeil (15 grau): `live.stampShort` neu „%1$@, Stand %2$@“ / “%1$@, as of %2$@”.
   - Linie, 13 Abstand, Zustand linksbündig mit „Ändern“ rechts. Unterzeile bei Marktpreis: `cond.byPhoto.notPriced` neu „Nach dem Foto eingeschätzt, nicht im Preis eingerechnet“ / “Estimated from the photo, not included in the price”; `cond.byYou.notPriced` neu „Von dir eingestellt, nicht im Preis eingerechnet“ / “Set by you, not included in the price”. Ohne Marktpreis wie heute. Bei sichtbaren Spuren bleibt `live.caveat.condition` darunter.
   - `RankRow` samt Linie an den Anfang von `more`. Mindestens 16 Luft über und 8 unter „Mehr“.
   - Andere Preisarten (eigener Preis, unbekannt) auf dieser Seite ebenfalls mittig. `PriceBlock` bekommt dafür `isCentered`; Kartendetail bleibt linksbündig, übernimmt aber die neuen Texte. Große Schrift: linksbündig untereinander wie heute.
2. **Wertseite** (`ValueView.swift`; `ValueHistoryChart`, `HistoryLine` in `PriceParts.swift`; Bild 07)
   - `ValueHeadline` entfällt hier. Oben `history.title.since` neu „Marktpreise seit %@“ / “Market prices since %@” (17 semibold), darunter der Zuwachs mit Vorzeichen als `BigNumber` 64, schwarz.
   - Linie über die volle Breite, Bereich 236 hoch, Zeichenfläche 176, Strich 3, Fläche darunter Blau 13 % auf 0, gepunktete Waagerechte auf Höhe des Anfangs. Anfangsbetrag 15 grau, heutiger Betrag 17 semibold über dem letzten Punkt. `yDomain` bleibt.
   - Darunter die Rechnung in drei Spalten (x 0, 158, rechtsbündig; „+“ bei 122, „=“ bei 244, 20 grau): Bilder in Wertgröße, höchstes 44 hoch, höchstens drei, dann „+n“; Betrag 20 semibold; Beschriftung 13 grau: `history.sum.with` neu „im Verlauf“ / “in the chart”, `history.sum.without` neu „ohne Verlauf“ / “not in the chart”, `history.sum.all` neu „Sammlung“ / “Collection”.
   - Erster Betrag = letzter Punkt der Linie, dritter = Summe wie auf dem Start, zweiter = Differenz der angezeigten Beträge. Nur zeigen, wenn alle Karten der Linie mit Marktpreis in der Summe stehen, die Währung stimmt und die Differenz größer 0 ist. Differenz 0: Rechnung weglassen. Sonst (etwa eigener Preis auf einer Karte der Linie): Bilder und `history.others` wie heute. Vorlesen als ein Satz. Große Schrift: drei Zeilen, Beschriftung links, Betrag rechts.
   - Drei Zeilen je 64 hoch (Teilung 72), Linie dazwischen, Pfeil rechts: `value.paid.more` neu „Mehr wert als bezahlt“ / “Worth more than you paid”, bei Minus `value.paid.less` neu „Weniger wert als bezahlt“ / “Worth less than you paid”, führt auf `PaidPage`; `value.trade.title`; `value.badges` mit `value.badges.count`. Unterzeile: bis zwei Namen, sonst `count.cards`; bei Abzeichen `value.badges.next` neu „Als Nächstes: %@“ / “Next: %@” mit dem ersten offenen.
   - Verkaufsliste mit Paket-Inserat und Abzeichenliste ziehen unverändert auf je eine Unterseite. `value.sources` und `value.foreign` ans Seitenende. Zeilen ohne Inhalt entfallen. Ohne Verlauf: heutige `ValueHeadline` und `history.notYet`.
3. **Nahansicht** (`Inspection.swift` `InspectionPage`, `InspectionScores.tab`, `CornerLoupe`; `CardDetailView.swift`; Bild 05)
   - Titel mittig: `lead` (Stern) entfällt hier und steht als erster Eintrag im „…“-Menü (`detail.favorite`, `detail.unfavorite`). Im Kartendetail bleibt der Stern in der Leiste.
   - Über den Noten: `result.conditionLine` 22 semibold, darunter `cond.byPhoto` bzw. `cond.byYou` 15 grau. Abstand zu den Noten 14.
   - Noten: Zahl 24, daneben „von 10“ 13 grau (`cond.score` zerlegt wie in `CardPaywall.lastText`), darunter der Name 13. Gilt auch im Kartendetail und in großer Schrift. Zu schmal: „8/10“.
   - Foto 353 × 360. Kreis 84 (heute 72), mittig auf der Fundstelle, weiß 2,5, feine dunkle Kante. Vorschauen 80 × 62, Abstand 11, bis an beide Textkanten, Zoom 1,65; gewählt = schwarzer Rahmen 2 mit 2 weißer Fuge statt Strich darunter.
   - Text unter dem Bild: Befund 17 semibold (erster Eintrag aus `condition.flaws`, nur beim schwächsten Prüfpunkt; sonst `inspect.score`), darunter 15 grau `grade.<note>.help`. Weitere Befunde je eine Zeile. `inspect.spot`, `inspect.corners` und `inspect.tap` entfallen bei den Ecken; der Licht-Hinweis bleibt bei Oberfläche (`inspect.surface`). `inspect.notCut` bleibt.
   - Große Schrift: Zustand zuerst, dann Bild, Befund, Noten.
4. **Start** (`ValueWall.swift`, `StartView.swift` `total`; Bilder 02, 09)
   - Reihe 1 füllt die Textbreite: `largest` = (Breite − 26) geteilt durch die Summe der Verhältnisse, hier 184; Obergrenze 200, bei nur einem Stück 184. Reihe 2 mit demselben Maßstab; passt sie nicht, werden beide Reihen kleiner. Bei zwei Stück in Reihe 1 und ab drei Spalten in Reihe 2 gleiche Lücken bis zum rechten Rand (hier 26 und 23), mindestens 20. `ValueSize.column` 84 → 88. Abstand der Reihen 17, Zahl zu Bildern 16.
   - `TimesMark` sitzt 7 außerhalb der Kartenecke, Schatten 0/1/5, 28 %.
   - `note`: bei Mehrfachen `price.each` „je 21 €“ statt „2 × 21 €“; zeigt das Bild kein Schild (Breite unter 64), bleibt „2 × 21 €“.
   - `value.where.sub` ändern: „Größer heißt mehr wert“ / “Bigger means worth more”.
5. **Größte Schrift** (`Style.swift` `largestText`, `largestTraits`; `ValueWall.column`; Bild 10)
   - Die App deckelt heute bei Stufe 3 (Fließtext 40). Auf Stufe 5 heben (`.accessibility5`, `.accessibilityExtraExtraExtraLarge`): 17 → 53, 15 → 49, 13 → 44. `number` bleibt bei höchstens + 27 %.
   - Danach jede Seite in Stufe 5 ansehen: Wörter nie in der Mitte trennen (`ViewThatFits`: nebeneinander, dann untereinander, erst zuletzt `minimumScaleFactor` 0,7).
   - `column`: Bild links in fester Spalte 140, höchstes Stück 140 breit, Größen im selben Verhältnis; Abstand 18, Zeilen 28. Rechts Name (13er Stil, grau), Betrag 58, dann `note`. Passt ein Wort nicht, Text unter das Bild.
   - Über der Menüleiste ein Verlauf von 0 auf Hintergrund, 64 hoch, ohne Tippen abzufangen; gilt für alle rollbaren Hauptseiten, bei normaler Schrift 24 hoch.
   - Überschrift bricht vor „Größer“ um (zwei Sätze, zwei Absätze).
6. **Bezahlseite** (`CardPaywall.swift`; Bild 08)
   - `paywall.headline` ändern: „Jetzt der ganze Karton“ / “Now the whole box”.
   - `paywall.used` ändern: „Deine %d Gratis-Auswertungen sind aufgebraucht. Mit Premium fotografierst du unbegrenzt weiter.“ / “Your %d free scans are used up. With Premium you can keep going without a limit.” `paywall.sub` bleibt.
   - `lastText` und `paywall.last` entfallen. Fächer 18 unter der Kopfleiste, Titel 34 unter der Münze, Preise 26 unter dem Text, Abstand der Preise 10.
   - `finePrint` je eine Zeile, 13 grau: `paywall.renews` neu „Verlängert sich automatisch, jederzeit kündbar.“ / “Renews automatically, cancel anytime.” (auch bei Gratis-Tagen, fehlt heute), dann `paywall.remind`, dann `paywall.free`.
   - Gleiches Wort auch auf dem Start: `start.free.*` „Noch %d Auswertungen gratis“ / “%d free scans left”, `start.free.none` „Gratis-Auswertungen aufgebraucht“ / “Free scans used up”.
7. **Sammlung** (`BinderView.swift` `BinderBook`; Bild 06)
   - Taschen 104 breit, Spaltenlücke 20, `rowGap` 9, `captionGap` 5. Umschalter bis Titel und Titel bis Raster je rund 20 sichtbar.
   - Kopf: Set-Name 32 links, rechts zwei Zeilen 13 grau, rechtsbündig: `binder.progress`, `binder.page`. Die Zeile „Seite 13 von 20“ über dem Streifen entfällt; `pocketWidth` rechnet unten 60 statt 106.
   - Auf kleineren Geräten rollt das Raster, der Streifen bleibt fest über der Menüleiste.
8. **Kartenbilder** (`Resources/DemoPhotos/`): `sample-1.jpg` (Leuchtturm bei Nacht, ohne Sonne), `sample-2.jpg` (Segelboot mit Stern), `sample-4.jpg` (helle Pusteblume) durch die Dateien aus `neun/karten/` ersetzen, `corner-2.jpg` durch `neun/karten/ecke-2.jpg` (eine kleine helle Stelle). Selbst gerendert, keine Marken; `LIZENZEN.md` anpassen. Beispielbefund: „Kleine helle Stelle unten links“ / “Small light spot, bottom left”. Store-Bilder erst mit dem Ja des Inhabers neu.
9. Unverändert: Einstieg, Kamera.
