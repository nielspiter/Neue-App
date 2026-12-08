# Wiederwert – TestFlight für Block 2 (19.–23.12.2026)

Grundlage: Wiederwert · Masterplan Nr. 1 (7.12.2026, 23:50), Abschnitt 5 „Deine Blöcke“, Block 2 (19.–23.12.): „Test-Fassung auf
dem iPhone, ein echtes Inserat veröffentlichen und löschen“, ca. 30 Min. (`docs/masterplan/Wiederwert-Masterplan.html` auf
`claude/project-thread-cznay1`). Code-Stand: `claude/project-thread-e4wcma` @ `28132e54` (WW-0165, 8.12.2026 22:43). Alle
Zeilenangaben beziehen sich auf diesen Stand; Pfade ohne Zusatz ab `Apps/Wiederwert/`. Ablage später:
`docs/wiederwert/testflight-block-2.md` (Gegenstück: `docs/wiederwert/store-texte-masterplan-1.md`). Diese Seite ändert nichts am
Code und löst nichts aus. Vorbild: `Apps/GainPlate/docs/testflight-block-2.md` auf `claude/project-thread-rszyxa` (dort F12:
„nur ansehen, ohne Prüfauftrag“).

Abgrenzung: Abschnitt 1 ist der Text für Niels (TestFlight-Feld). Abschnitte 2 bis 5 sind für Claude und Zugang 2, nicht für Niels.

---

## 1 Testhinweis für TestFlight („Was soll getestet werden?“)

Zum Einfügen in App Store Connect → TestFlight → Build → „Was soll getestet werden?“. Kein Prüfauftrag, keine Liste zum Abhaken.
Der einzige Auftrag ist der aus dem Masterplan (ein echtes Inserat veröffentlichen und wieder löschen); er steht als solcher da.
Zeichenzahl (Python `len`): DE 2163, EN 2154, Grenze 4000.

### Deutsch

```text
Danke, dass du reinschaust! Du musst nichts prüfen und nichts abhaken. Schau dir in Ruhe an, was neu ist.

In dieser Test-Fassung kostet das Abo nichts. Apple bucht nichts ab, auch wenn ein Preis dasteht.

Was neu ist seit der letzten Liste (6.12.):

1. Fotos: Du kannst jetzt mehrere Fotos aus deinen Bildern wählen. Im Stapel unter „Mehr“ gibt es „Fotos sortieren“: Die App ordnet viele Fotos selbst zu Artikeln, du schaust kurz drüber.

2. Beim Warten: Während die App das Foto auswertet, siehst du, wie dein Inserat Stück für Stück entsteht.

3. Preis: Ein Preis ist schon vorgewählt, die Mitte der groben Orientierung. Darunter steht, wie sicher das ist und woher die Zahl kommt. Er gilt erst, wenn du ihn bestätigst oder änderst.

4. Einstellen bei der Börse: Im Ergebnis gibt es „Bei den Börsen einstellen“. Die App kopiert ein Feld nach dem anderen und öffnet dazu die App der Börse. Die Fotos legt sie dafür in deine Bilder. Einstellen tust du dort selbst. Beim dritten Mal fragt die App einmal nach deinen Börsen.

5. Viele Teile: Im Stapel unter „Mehr“ findest du „Alle prüfen“ und „Preise anpassen“; „Bei mehreren Börsen einstellen“ erscheint, sobald die Börsen eingerichtet sind (die App fragt danach beim dritten Weitergeben).

6. Einnahmen: Zeitraum wählbar (Woche, Monat, Jahr). Trägst du beim Teil ein, was du bezahlt hast, siehst du den Gewinn.

7. Sicherung: Im Profil unter „Sicherung“ kannst du deinen Stapel als Datei sichern und wieder einlesen.

Für diese Tage steht im Plan nur eins:
Ein echtes Inserat veröffentlichen und wieder löschen. So geht es mit dieser Fassung: Teil fotografieren, im Ergebnis „Bei den Börsen einstellen“, bei der Börse selbst veröffentlichen. Danach dort wieder löschen. Wenn du magst, trag es in Wiederwert als verkauft ein: Dann zeigt die App „Noch online? Dort löschen“.

Was bewusst noch fehlt:
– Anmelden bei der Börse direkt in Wiederwert. Daran wird noch gearbeitet.
– Fotos gehen noch nicht von selbst zur Börse. Du wählst sie dort aus deinen Bildern.
– iPad, Mac, Österreich und Schweiz kommen später.

Wenn dir etwas auffällt:
Sag es einfach, so wie es dir einfällt. Ein Satz reicht, zum Beispiel „Das verstehe ich nicht“ oder „Das sieht komisch aus“. Ein Bildschirmfoto hilft, ist aber kein Muss.
```

### English

```text
Thanks for taking a look! There is nothing to check and nothing to tick off. Just look around and see what is new.

In this test version the subscription costs nothing. Apple does not charge you, even if a price is shown.

What is new since the last list (6 Dec):

1. Photos: you can now pick several photos from your library. In the stack under "More" there is "Sort photos": the app groups many photos into items by itself, and you take a quick look.

2. While waiting: as the app analyses the photo, you see your listing take shape piece by piece.

3. Price: a price is already preselected, the middle of the rough guide. Below it you see how sure that is and where the number comes from. It only counts once you confirm or change it.

4. Posting on a marketplace: in the result there is "List on marketplaces". The app copies one field after another and opens the marketplace's app. It puts the photos into your library for this. You post the listing there yourself. The third time, the app asks once about your marketplaces.

5. Many items: in the stack under "More" you find "List on several marketplaces", "Check all" and "Adjust prices".

6. Earnings: choose a period (week, month, year). If you enter what you paid for an item, you see the profit.

7. Backup: in Profile under "Backup" you can save your stack as a file and read it back in.

For these days the plan has just one thing:
Publish one real listing and delete it again. With this version it works like this: photograph an item, tap "List on marketplaces" in the result, publish it yourself on the marketplace. Then delete it there again. If you like, mark it as sold in Wiederwert: the app then shows "Still listed? Delete it there".

What is deliberately still missing:
- Signing in to a marketplace directly inside Wiederwert. This is still being worked on.
- Photos do not go to the marketplace by themselves yet. You pick them there from your library.
- iPad, Mac, Austria and Switzerland come later.

If something catches your eye:
Just tell me, in your own words. One sentence is enough, for example "I don't get this" or "this looks odd". A screenshot helps but is not needed.
```

### Belege zum Text (für Claude, nicht zum Einfügen)

| Satz | Fundstelle | Hinweis |
| --- | --- | --- |
| Abo kostet in TestFlight nichts | `docs/EINRICHTUNG.md:127` (`cznay1`): „Im TestFlight-Build kannst du Käufe kostenlos testen (Apple-Testumgebung)“; `STORE.md:411-412` | |
| Neue Oberfläche in TestFlight von selbst an | `Sources/NewSurface.swift:13-23` (`sandboxReceipt`), `:30` | deshalb im Text nicht erwähnt |
| 1 Mehrere Fotos aus den Bildern, „Fotos sortieren“ unter „Mehr“ | Galerie-Mehrfachwahl WW-0088 (`a5aa4562`); `Views/StackView.swift:213-242` (Menü „Mehr“ mit `csv.export`, `board.menu`, `allcheck.title`, `photoStack.menu`, `bulkPrice.title`); `Sources/PhotoStack.swift:6-12`; `Sources/PhotoGrouping.swift:5-11` | Sortier-Regel ist eine Annahme, „an echten Fotostapeln zu eichen“ (`PhotoGrouping.swift:9`) |
| 2 Inserat entsteht beim Warten | `Sources/ListingBuildUp.swift:4-6`; `Recipe.swift:143-145`; `de:1195` | nicht beim Prüfen fremder Angebote |
| 3 Preis vorgewählt, Sicherheit, Herkunft, gilt erst nach eigenem Schritt | `Sources/ResultPreselect.swift:15-17`, `:27-29`; `Sources/PriceChoice.swift:79`, `:89`; `de:696`, `:709`, `:730` | |
| 4 „Bei den Börsen einstellen“, Feld für Feld, Börsen-App öffnet, Fotos in die Bilder, Einrichtung beim dritten Mal | `de:497-498`; `Sources/BoerseAssistant.swift:5-14`; `Sources/PhotoPrep.swift:4-7`; `Sources/BoerseSetup.swift:3-4`, `:40`, `:52-53` (WW-0163) | Börsen ohne belegtes Wort zeigen den App-Text (`BoerseAssistant.swift:11-12`) |
| 5 Tafel, Alle prüfen, Preise anpassen | `Views/StackView.swift:220-238`; `Sources/BoerseBoard.swift:3-8`; `Sources/AllCheck.swift:3-6`; `Sources/BulkPrice.swift:4-6` | |
| 6 Zeitraum, Einkaufspreis, Gewinn | `Sources/EarningsPeriods.swift:3-4`, `:44-46`; `de:234-237` | DA-Z2-0011 |
| 7 Sicherung im Profil | `Views/BackupView.swift:54`, `:123`; `de:1138`, `:1142-1143`; `Sources/StackBackup.swift:4-7` | |
| Block-2-Auftrag | Masterplan Abschnitt 5, Block 2 | einziger Auftrag an Niels in diesem Text |
| „Noch online? Dort löschen“ | `de:200`; `Views/SellPlanView.swift:569-572`; `Sources/SoldElsewhere.swift:4-6` (öffnet nur die Seite der Börse, löscht nichts) | erscheint nur, wenn das Teil bei einer anderen Börse als „eingestellt“ abgehakt oder gespeichert ist (`SoldElsewhere.swift:32-41`) |
| Fehlt: Anmelden in der App | Masterplan E2, E6; `SOLL.md:38`, `:41` (Probe bei Zugang 2, nicht in diesem Zweig) | |
| Fehlt: Fotos von selbst zur Börse | Masterplan E10; `SOLL.md:44` („teilweise“) | |
| Fehlt: iPad, Mac, AT, CH | Masterplan E7, Meilensteine; `SOLL.md:42` | |

Bewusst nicht im Text: „Bei eBay veröffentlichen“ (nur mit eBay-Schlüssel sichtbar, ungeprüft bis Sandbox,
`Sources/EbayConnect.swift:8-9`, `Sources/EbayPublisher.swift:5-6`; Karte nur im eBay-Assistenten,
`Views/BoerseAssistantView.swift:136`). Ob die Karte in diesem Bau erscheint, hängt an den Repository-Variablen
`EBAY_CLIENT_ID`/`EBAY_RUNAME` (`.github/workflows/testflight.yml:25-27`, `:66-69`) und an der Vermittler-Route; nicht geprüft.
Erscheint sie, vor dem Hochladen einen Satz ergänzen („eBay verbinden ist neu und noch ungeprüft, bitte nicht für das echte
Inserat nehmen“) oder den Bau ohne die Variablen machen. Fassungsnummer im Profil: Der Kern zeigt sie
(`Packages/PhotoCore/Sources/PhotoCore/Profile/CoreSettingsView.swift:259`); ob die neue Profil-Seite von Wiederwert sie zeigt,
nicht geprüft, darum nicht im Text.

---

## 2 Was neu ist seit Build 116/119 (für Claude, Grundlage für Abschnitt 1)

- Build 116: erste TestFlight-Fassung mit naher Fassung (`APP.md:31-33`, Quelle Auftrag DA-0023, „nicht nachgeprüft“).
- Build 119: Liste ersetzt durch `docs/ansehen-testflight.md` (Stand `f8b5b8a0`, 6.12., Commit `1c6062bc`, Zeile 3). Was dort steht
  (Formular, Auswahlzeilen, Kategorie, Preisart, Vorschau, „Übergeben, noch nicht online“, Stapel-Zeilen, Bearbeiten, Antworten,
  Verkauf woanders, Dunkelmodus), ist im Text oben **nicht** wiederholt.
- Code-Kommentare nennen Builds 124 und 125 (`Sources/WWMotion.swift:17`, `Views/SellPlanView.swift:702`: Compiler-Absturz im
  Release-Bau, umgangen am 7.12.). Welche Funktionen in 124/125 schon steckten, ist im Repo nicht belegt; der Text oben sagt
  deshalb „seit der letzten Liste (6.12.)“.

Seit `f8b5b8a0` 128 Commits unter `Apps/Wiederwert` (`git log --oneline f8b5b8a0..28132e54 -- Apps/Wiederwert`). Für Niels
sichtbar und darum oben genannt:

| Gruppe | Commits (Auswahl) |
| --- | --- |
| Galerie, Fotos sortieren, bis 10 Fotos je Teil, Zuschneiden | WW-0077 `3f3235ca`, WW-0088 `a5aa4562`, WW-0095 `bf72d0f0`, WW-0111 `a5ab88ad`, WW-0121, WW-0124, WW-0127, WW-0128, WW-0139 `e14e668b`, WW-0140 `36cf6624`, WW-0141 `cba56d0d`, WW-0150 `d204f279`; DA-Z2-0013 `e8eaa00b` |
| Inserat baut sich beim Warten auf | Soll 3 `3b45248d` |
| Preis vorgewählt, offen bis zum eigenen Schritt, Quelle/Stand, Spanne/Stufe, Grund | WW-0079 `61bff5d6`, WW-0097 `75989a4a`, WW-0102 `9beb9502`, WW-0118 `ded0d9e5`, WW-0119 `04499f04`, WW-0134 `fe9527ca`, WW-0144 `4f661b7f`, WW-0146 `fa15bb6c`, WW-0147 `e66241e7` |
| Einstell-Hilfe je Börse, Fotos in die Bilder, Kopieren nur auf diesem Gerät, Einrichtung ab dem 3. Mal | WW-0070 `f4b1e384`, WW-0071 `6a553304`, WW-0072 `9de4dd4b`, WW-0073 `950495fb`, WW-0074 `a20d2bd6`, WW-0075 `77ff66a4`, WW-0076 `a2bd9c7d`, WW-0084 `79d113f2`, WW-0089 `fa2b03a0`, WW-0090 `59eb262d`, WW-0163/0164 `389e52f9` |
| Tafel, Alle prüfen, Preise anpassen, Vorschlag bei Ladenhütern | WW-0082 `c8c9858e`, WW-0092 `c80167a2`, WW-0091 `f20d363b`, WW-0113 `d5b8cff7`, WW-0125 `296297c0` |
| Fragebogen (Erfahrung, Geld-Ziel im Monat), Start mit großer Zahl | DA-Z2-0015 `e1c22556`, DA-Z2-0017 `5eab5114`, WW-0096 `b3f39b0d`, WW-0145 `1e39d149`, WW-0158 (in `f3ba1101`) |
| Einnahmen: Zeitraum, Einkaufspreis, Gewinn; Menge und Maße | DA-Z2-0011 `5208c0a6`, DA-Z2-0012 `e30c8f8c` |
| Sicherung | WW-0110 `16b3b112`, WW-0120 `83a97b73`, WW-0129 `fc08f4e1`, WW-0142 `8ade8984`, WW-0151 `5988c179` |

Nicht im Text, weil unsichtbar oder klein (für Zugang 2 trotzdem relevant):

| Was | Commits |
| --- | --- |
| eBay verbinden und veröffentlichen (nur mit Schlüssel) | WW-0081 `6a454948`, WW-0093 `c675e15e`, WW-0100 `a342db5b`, WW-0143 `9aacdde6` |
| „Deine Handschrift“ (Satz am Ende des Inserats, Frage ab dem 3. Inserat) | WW-0094 `a17e3d16` |
| Bedienungshilfen: VoiceOver-Ansagen, größte Schrift, Tippflächen, Kontrast | WW-0103 `b7323dc5`, WW-0104 `6d5ad461`, WW-0105 `2ef143ec`, WW-0112 `d5c545c9`, WW-0123 `3c8bdf43`, WW-0126 `9073f91f`, WW-0132 `ec0a1e9f`, WW-0135 `05685cc7`, WW-0152/0153 `ccc66703`, WW-0154 bis 0158 `f3ba1101`, WW-0159 `3a47a601`, WW-0160/0161 `b0028aa6` |
| Datenschutz-Sätze und Datenblatt | WW-0107 `1ec44d6d`, WW-0114 `5fb559b4`, WW-0122 `c3587baf`, WW-0138 `b82bb444`, WW-0165 `28132e54` |
| Ehrlichkeit (keine Zusatzkäufe, keine künstliche Wartezeit; kein widersprüchliches „weil“) | WW-0148 `95a32ca5`, WW-0149 `c03642f1` |
| Benannte Zustände (Laden, Fehler, Rückgängig, gesperrt), ruhige Hinweise | WW-0106 `29e0818e`, WW-0165 `28132e54` |
| Nur Doku | WW-0115 `3c404ef8`, WW-0162 `203fbef4`, WW-0137 `c44b8931` |

---

## 3 Für Zugang 2 / Rundgang (nicht für Niels)

Laut `SOLL.md:74-78` („Braucht Zugang 2 oder Gerät, kein Auftrag an den Inhaber“). Gehört nicht in den Testhinweis.

1. **W-12 Gerätetest Übergabe** (`APP.md:83-106`): je Börse zwei Teile nacheinander, je Feld „richtig / Hand / offen“, Spalte
   „Rest vom vorigen Teil?“, Pflichtangaben Preis und Größe ankreuzen, Zwischenablage-Handgriff (`APP.md:104`). Achtung: Die
   Anleitung in `APP.md:85` beschreibt noch „Inserat für … teilen“; mit gewählten Börsen führt der feste Knopf heute zur
   Einstell-Hilfe (`Sources/ResultPreselect.swift:61-69`). Beide Wege prüfen. Tabelle bleibt Voraussetzung für jede stärkere
   Store-Aussage (`STORE.md:25-28`). Laut `SOLL.md:172` ist sie zugleich „Gerätetest durch den Inhaber offen“; der Masterplan
   nennt dafür keinen Block, also nicht an Niels weitergeben.
2. **Vorschau** (`APP.md:54`): Mit neuer Oberfläche öffnet „Inserat für … teilen“ erst die Vorschau; Teilen steht darin.
3. **Preisart bei Vinted und eBay** (`APP.md:51`): Gibt es dort eine Entsprechung zu „VB“?
4. **Sicherung einlesen unter iOS 17** (`APP.md:55`): Profil › „Sicherung“ › „Sicherung einlesen“ mit einer Datei aus einem anderen
   Stapel; ohne Neustart zum Stapel wechseln: Erscheinen die neuen Teile sofort? Auch nach Teilerfolg („Abgebrochen, nachdem n
   Teile eingelesen waren“). Falls nicht: nur die Liste neu laden (WW-0161 hat das Neuaufbauen der ganzen Ansicht zurückgenommen).
5. **Größte Schrift** (Bedienungshilfen, größte Stufe): Stapel, Ergebnis, Einstell-Hilfe, Tafel, Bezahlseite, Sicherung; nichts
   abgeschnitten (WW-0103, WW-0154; Layout-Tests WW-0160 laufen nur im Simulator).
6. **VoiceOver**: Ansagen bei Kopieren, Fehler, Erfolg, Rückgängig (WW-0152/0153), „Alle prüfen“ mit Fortschritt (WW-0132),
   Zuschnitt ohne Ziehen (WW-0109, WW-0126), Fotos sortieren mit angesagtem Ergebnis (WW-0124).
7. **Fotos in die Mediathek** (`Sources/PhotoPrep.swift:4-12`): Recht „nur hinzufügen“ wird erst beim ersten Tipp erfragt;
   erscheinen die Fotos in der Auswahl der Börsen-App ganz oben? Kein Doppel innerhalb 10 Minuten. Mit iCloud-Fotos lädt iOS sie
   hoch (`APP.md:173`).
8. **Echtes Inserat (Block 2 des Inhabers) begleiten**: Börsen-Sicherheit zählt je Börse höchstens 10 Weitergaben am Tag
   (`Sources/BoerseSafety.swift:13`, Annahme); Zustimmung je Börse mit Datum (`:61`). Nach dem Löschen bei der Börse: Fahrplan
   „Noch online? Dort löschen“ und „erledigt“.
9. **Datenblatt**: Der Abfang-Test prüft den Strom-Weg (`stream: true`) nicht (`APP.md:33`). Ein Mitschnitt am Gerät mit neuer
   Oberfläche wäre der Beleg.
10. **Fotos sortieren eichen**: Zeit- und Ähnlichkeitsgrenzen sind Annahmen (`Sources/PhotoGrouping.swift:9-21`); an einem echten
    Fotostapel ansehen, wie oft „bitte prüfen“ kommt.

## 4 Vor dem Hochladen (Liste für Claude)

1. Bau nur nach Auftrag des Koordinators; Termin laut Masterplan 19.–23.12.
2. Stand zusammenführen nach dem Sammelzweig (`docs/UEBERGABE.md` Abschnitt 0 auf `cznay1`); Wiederwert-Code liegt auf `e4wcma`,
   der Kopf `28132e54` trägt `[skip ci]`.
3. Grüne CI auf genau dem Bau-Stand (`workflow_dispatch`). Wegen des Compiler-Absturzes im Release-Bau (Builds 124/125,
   `WWMotion.swift:17`) zählt nur ein Release-Bau als Beleg; die normale CI baut Debug.
4. Workflow „TestFlight“ (`.github/workflows/testflight.yml`) mit Eingabe `app` = `Wiederwert` (Standard ist GainPlate, `:11`).
   Build-Nummer = Lauf-Nummer (`:91`). Proxy-Adresse muss im Protokoll erscheinen, sonst nur Beispiel-Ergebnisse.
   eBay-Variablen: siehe Abschnitt 1 „Bewusst nicht im Text“.
5. Testhinweis (Abschnitt 1) vor dem Einfügen mit dem gebauten Stand abgleichen: Knopf-Namen am Gerät oder in frischen
   Bildschirmfotos (Fotos laufen in Debug, neue Oberfläche nur mit `-newSurface YES`, `NewSurface.swift:5`, `:18-19`).
6. Nicht benutzen ohne Ja des Inhabers: öffentlicher Beta-Link, Abo-/Preis-Workflows in App Store Connect.

## 5 Offen / unsicher

- **Schalter zum Zurückwechseln:** `APP.md:33` sagt „In TestFlight lässt sich zurückwechseln“, `docs/ansehen-testflight.md:7` und
  der Code sagen: kein Schalter in der App (nur `NewSurface.defaultsKey`, gelesen in `NewSurface.swift:30`; keine Oberfläche
  gefunden). Der Text für Niels erwähnt das nicht. `APP.md:33` sollte berichtigt werden (nicht Teil dieses Auftrags).
- **Was Niels zuletzt gesehen hat:** Builds 124/125 sind nur aus Kommentaren bekannt; ihr Inhalt ist nicht belegt.
- **Testzeit und Preise** kommen in TestFlight von Apple (Sandbox); was in App Store Connect steht (30,99 € laut Annahme in
  `STORE.md:198`, Testzeit nur beim Jahresabo), ist aus dem Repo nicht zu sehen. Der Text nennt deshalb keine Zahl.
- **Block 2 „veröffentlichen“** heißt mit dieser Fassung: selbst bei der Börse einstellen. Ob die Börsen-App die kopierten Felder
  und die Fotos aus den Bildern sauber übernimmt, ist genau W-12 und noch offen. Laut Masterplan Abschnitt 7 lehnt Kleinanzeigen
  in der Probe (App-Fenster) das Foto ab; ob das auch beim Weg über die Börsen-App gilt, ist nicht bekannt.
- **Kein Satz über eBay direkt**, solange unklar ist, ob die Karte im Bau sichtbar wird.
- Knopf-Namen im Text stammen aus `Localizable.strings` (DE/EN), nicht vom Gerät.
