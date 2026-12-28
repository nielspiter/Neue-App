# Kartenwert (im Store: Valtago): Nachprüfung der Funktion

# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext gelesen, Ordnerseiten unter Linux mit dem Original-Code nachgerechnet (`BinderPages.swift`), beide Proxy-Rezepte ausgeführt. Kein iPhone, kein Mac, keine echte KI-Auswertung.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter Stand mit grünem Lauf bei GitHub | `14d02a0ef` (20.12.) | TestFlight 50628114964 grün; letzter CI-Lauf 49929276860 (16.12.) grün |
| Letzter Stand mit grünen Tests laut Commit-Text | `1b06b3f69` | „126 Tests gruen“, kein Lauf dazu bei GitHub |
| Heute | `83b34d117` (26.12., 08:07 UTC) | alle Commits danach „ungetestet“, 17 Dateien, +740/−368; **kein Prüflauf zu diesem Stand** |

Pfade ohne Ordner liegen unter `Apps/Kartenwert/Sources/` oder `Sources/Views/`. „alt“ = `14d02a0ef`.

**Urteil: noch nicht bestanden.** Kein schwerer Mangel. Die Preisregeln („kein Preis ohne Quelle und Datum“) halten stand. Offen sind vier mittlere Mängel (N1 bis N4) und elf kleine, und der heutige Stand ist nach Aktenlage nie gebaut worden.

## 1. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Kein Preis ohne Quelle und Datum | bestanden (Ausnahme N1) | KI-Schätzung nie als Betrag, Valuation:33-78; Quelle und Datum am Preis, PriceParts:151-165; `testEstimateOfTheAIIsNeverAPrice` |
| „Preis unbekannt“ überall | bestanden | Ergebnis, Ordner (BinderView:558), Liste, Tabelle (leeres Feld, Herkunft „Unbekannt“), Inserat ohne Preis. PDF und Widget gibt es nicht |
| Summe | bestanden | Menge mal Preis, nur belegte Preise, offene Karten nicht dabei, Valuation:156-185; `testSummaryCountsOnlyProvenPrices` |
| Währung | bestanden | fremde Währung nicht mitgezählt und genannt, `testCurrenciesAreNeverMixed`; Datenbankpreise nur in EUR |
| Zustand | bestanden, Reste K6, K7 | direkt am Preis: „Marktpreis, Zustand nicht berücksichtigt“ |
| Andere Ausgabe gewählt | bestanden, Rest K3 | alte Preise fallen weg, Models:334-362; `testChoosingAnotherPrintDropsAllOldPrices` |
| Fehlende Nummern | bestanden bis zur Satzgröße, darüber K1 | nachgerechnet, siehe Abschnitt 4 |
| Doppelte Nummern (andere Sprache, Holo und normal) | bestanden | keine Karte geht verloren, sie kommt auf eine Zusatzseite; `testEveryCardAppearsExactlyOnce` |
| Unsichere Erkennung fragt nach | **nicht bestanden, N2** | CardResultView:46, CoinResultView:29 |
| Fälschungsverdacht | Anzeige bestanden, Verkauf **nicht bestanden, N3** | Hinweis „Echtheit prüfen“ bei Karten und Münzen, nie „echt“ behauptet |
| Grading-Rechnung | bestanden, Rest K8 | nur aus zwei belegten Preisen minus Kosten (35, einstellbar 10–200, mit Hinweis auf Versand und Versicherung), Valuation:302-307; `testGradingNeedsTwoKnownPrices` |
| Marken und Bilder | bestanden | keine Marken in Name, Symbol, Stichwörtern, Bildern; erfundene Beispielkarten (LIZENZEN.md); Hinweis „unabhängig“. Spielnamen nur beschreibend, die rechtliche Klärung ist laut APP.md offen |
| Löschen | bestanden | Stücke, Fotos, geteilte Tabelle, Zwischenspeicher (`core.resetOnboarding` leert `ResultCache`) |
| Umstieg alter Daten | bestanden (gelesen, nicht ausgeführt) | neue Felder haben Vorgaben oder sind freiwillig; `testOlderAnswersWithoutListsStillDecode` |
| Gratis-Grenzen | bestanden (Ausnahme N1) | 5 Auswertungen, abgelehnte und gleiche Fotos zählen nicht, Sammlung und Tabelle bleiben frei |
| Ohne Netz | bestanden | Fehlerseite, nichts verbraucht; alter Preis bleibt mit altem Datum |
| Ohne KI-Adresse | **nicht bestanden, N1** | KartenwertApp:25 |
| Proxy-Rezepte cards und coins | bestanden, Rest K10 | CH, GB, US in eigener Währung, sonst EUR; „never claim genuine“; `coins.test.ts` 2 von 2 grün. Für `cards` gibt es keinen eigenen Test |

## 2. Funktionen vorher und heute

| Vorher | Heute | Ergebnis |
|---|---|---|
| Sicherheit der Erkennung in Worten („Recht sicher“, „Mittel sicher“, „Unsicher“) | weg | **verloren, siehe N2** (alt CardResultView:207, CoinResultView:139) |
| Preisspannen der KI, Wert je Erhaltung bei Münzen, Tabelle „Wo verkaufen?“ mit KI-Beträgen | weg | gewollt: kein Preis ohne Beleg |
| Pflegetipps der KI zur Karte | weg, der Proxy liefert sie weiter | verloren, ohne Schaden; bewusst entscheiden oder im Rezept streichen |
| Yu-Gi-Oh!: niedrigster Preis über alle Ausgaben | bei mehreren Ausgaben „Preis unbekannt“ | gewollt, ehrlicher |
| „Fragen neu beantworten“ | weg | klein, Folge des neuen Einstiegs |
| Korrigieren, Suche nach Name, Wertverlauf, Inserat, Paket, Tabelle, Ordner | da | bestanden |
| neu: Ausgabe-Frage nach sichtbarem Merkmal, Zustand unter der Lupe, Zentrierung messen | da | bestanden (Rechnung gelesen, Bild nicht prüfbar) |

## 3. Mängel

### N1, mittel: Ohne KI-Adresse kommt eine erfundene Karte als Ergebnis des eigenen Fotos
- **Ablauf:** Bau ohne hinterlegte KI-Adresse, eigene Karte fotografieren. Nach kurzer Zeit erscheint „Vulcanus“ mit 58 €. Der Hinweis „Das ist ein erfundenes Beispiel.“ steht erst ganz unten. Die Karte lässt sich ablegen, zählt in Summe und Tabelle, und eine Gratis-Auswertung ist verbraucht.
- **Ursache:** KartenwertApp:25 übergibt immer `demoResult`; CardResultView:276-278 setzt `ScreenshotSupport.demoQuote` (auch im Store-Bau enthalten); der Kern zählt den Versuch (ScanFlow:735). `testflight.yml:52` warnt nur.
- **Häufigkeit:** nur bei einem Bau ohne Adresse, dann bei jedem Foto.
- **Lösung:** Beispiel nur für Bildschirmfotos. Sonst „Zurzeit nicht möglich, es wurde nichts verschickt“, nichts ablegen, nichts zählen.
- **Test:** ohne Adresse und ohne Bildschirmfoto-Schalter ist `demoResult` leer, der Gratis-Zähler bleibt bei 5.

### N2, mittel: „Mittel sicher“ wird still als sicher übernommen
- **Ablauf:** Die KI erkennt die Karte, kann aber Set oder Nummer nicht klar lesen und meldet „medium“ mit bis zu drei anderen Ausgaben. Die App fragt nicht, zeigt die anderen Ausgaben nicht, holt einen Marktpreis und zählt ihn mit. Bei Münzen ohne Rückseite genauso.
- **Ursache:** `confirmed = Confidence(…) != .low`. Die Rezepte liefern Alternativen aber schon, sobald es nicht „high“ ist (`cards.ts`, `coins.ts`). Früher stand wenigstens „Mittel sicher“ da.
- **Folge:** Preis einer möglicherweise falschen Ausgabe ohne Hinweis. Widerspricht dem Store-Text („Ist die Ausgabe unklar, fragt die App …“, STORE.md:31) und SOLL P1.
- **Häufigkeit:** voraussichtlich oft (Hülle, Spiegelung, kleine Nummer); der Anteil ist ohne echte KI-Läufe nicht gemessen.
- **Lösung:** bei allem außer „high“ die Ausgabe-Frage zeigen, wenn Alternativen da sind; ohne Alternativen „Nicht ganz sicher, bitte Set und Nummer vergleichen“ und erst nach dem Bestätigen den Preis holen.
- **Test:** „medium“ mit Alternativen ist nicht bestätigt, Preisart „offen“, nicht in der Summe; dasselbe für Münzen. `CoinAndEditionTests:13` nutzt „medium“ heute nur zum Einlesen.

### N3, mittel: Fälschungsverdacht fehlt beim Verkaufen
- **Ablauf:** Die App zeigt an der Karte „Echtheit prüfen“. Unter „Karte verkaufen“ schlägt sie trotzdem den vollen Marktpreis vor, und weder das Blatt noch der Text erwähnen den Verdacht. Im Paket-Inserat und in der Summe ebenso.
- **Ursache:** `authenticity.concerns` wird nur in drei Ansichten gelesen (CardResultView:196, CardDetailView:151, CoinDetailView:209), nicht in Valuation:361-404 und PriceParts:754-835.
- **Häufigkeit:** selten bis gelegentlich, dann mit Folgen für Verkäufer und Käufer.
- **Lösung:** im Verkaufsblatt den Hinweis zeigen und keinen Preis vorschlagen; im Paket solche Karten nennen. Im Text nichts bestätigen oder ausschließen.
- **Test:** Karte mit `concerns` und Marktpreis: kein Vorschlag, Hinweis vorhanden.

### N4, mittel: Angabe C617.1 fehlt im Datenschutz-Manifest
- **Ursache:** Der Kern liest Dateizeiten (`ResultCache.swift`), `Resources/PrivacyInfo.xcprivacy` nennt den Grund C617.1 nicht.
- **Folge:** Apple kann beim Hochladen warnen oder ablehnen; im Alltag nicht spürbar.
- **Lösung:** Eintrag „File Timestamp, C617.1“ ergänzen. **Test:** Manifest enthält den Grund.

### Kleine Mängel
- **K1 Sonderkarten über der Satzgröße:** Bei 201/197 zeigt der Ordner 199 und 200 als fehlend, und die Seite hat keine Seitenangabe. Sonderkarten zählen im Fortschritt mit: 197 Karten plus 201/197 ergibt „198 von 197 Karten“; fehlt eine normale Karte, steht dort „197 von 197“. Lösung: Karten über der Satzgröße getrennt zählen („dazu 1 Sonderkarte“), dort keine Lücken. Test: diese beiden Fälle. `testNoGapBeyondTheEndOfTheSet` prüft nur 10/12.
- **K2 Set-Name je Sprache:** „Karmesin & Purpur“ und „Scarlet & Violet“ werden zwei Ordner, jede Karte fehlt im jeweils anderen.
- **K3 Spiel geändert:** Wird beim Bearbeiten nur das Spiel geändert, bleibt der alte Marktpreis (Models:341-345 vergleicht das Spiel nicht).
- **K4 Beträge im KI-Text:** Der Filter `remark` gilt nur für `note`. Hinweise zu Echtheit und Zustand laufen ungefiltert; ausgeschriebene Beträge („hundert Euro“) erkennt er nicht.
- **K5 Alte Preise:** „älter als zwei Wochen“ auf dem Start zählt auch Karten, die nie einen Preis hatten.
- **K6 Summe:** Der Start sagt nicht, dass der Zustand nicht berücksichtigt ist und dass alte Preise mitzählen.
- **K7 Inserat:** Der Preisvorschlag ist der volle Marktpreis, auch bei stark bespielten Karten, ohne den Satz zum Zustand. Bei drei Stück steht „Anzahl: 3“ und „Preis: 10 €“, ohne „je Stück“.
- **K8 Rat:** „Einzeln verkaufen lohnt sich hier“ ab 20, gleich in jeder Währung und vor Gebühren. Die Grading-Rechnung nennt keine Verkaufsgebühren und nicht, dass die Note offen ist.
- **K9 Marktplätze:** „Verkaufte Artikel“ und die Verkaufsknöpfe öffnen in allen acht Sprachen die deutschen Seiten von eBay und Kleinanzeigen.
- **K10 Proxy-Fassungen:** Auf dem Sammelzweig (`870de4ef4`) fehlt in beiden Rezepten der Satz, der Beträge im Text verbietet. Vor dem Veröffentlichen des Proxys die Fassung dieses Zweigs übernehmen.
- **K11 Papiere:** `docs/kartenwert/privacy.html` hat noch Platzhalter für Name, Anschrift und E-Mail (braucht den Inhaber); `store/TEXTE.md` beschreibt veraltete Bilder.

## 4. Nachgerechnet (Original-Code, Linux)

| Fall | Ergebnis |
|---|---|
| 201/197 allein | 199, 200 „fehlt“, „1 von 197“, keine Seitenangabe (K1) |
| 196/197 und 201/197 | Seite 22 von 22 richtig bis 198, „2 von 197“; 198 über der Satzgröße als „fehlt“ (K1) |
| 1 bis 197 und 201/197 | „198 von 197“ (K1) |
| 25/197 zweimal, 26/197 | alle drei sichtbar, „2 von 197“, richtig |
| deutscher und englischer Set-Name | zwei Sets (K2) |
| TG12/TG30, SWSH001, 5/30 | keine erfundenen Lücken, richtig |
| Karte ohne Set | eigene Seite ohne Lücken, richtig |

## 5. Tests, Sprachen, Datenschutz
- 52 verschiedene Tests im alten Stand, 131 heute (gezählt, nicht ausgeführt). 31 alte Namen gibt es nicht mehr; viele hingen an den gewollt entfernten KI-Schätzungen, oder es gibt für das Thema neue Tests. Einzeln verglichen habe ich nur die Änderungen seit `1b06b3f69`: dort `testBlankStripCoversTheNumber` weg (Funktion entfallen), keine Abschwächung erkennbar.
- `check_strings.py`: „Übersetzungen OK“, acht Sprachen. Preis-, Zustands- und Echtheitssätze in allen acht gelesen, sinngleich.
- Was das Gerät verlässt, steht im Datenblatt (`DataSheetTests`). C617.1 fehlt (N4).

## 6. Nicht prüfbar
- Ob echte Karten, Ausgaben, Sprachen und Münzen richtig erkannt werden (laut SOLL.md nie gemessen).
- Bau und Tests des heutigen Stands, echte Abfragen der Preis-Datenbanken, Kauf und Wiederherstellen, Umstieg auf einem echten Gerät.
- **Wartet auf Fotos:** echte Karten mit bekannter Antwort (deutsch, englisch, 1. Edition, Holo, Sonderkarte, in Hülle), Münzen mit und ohne Rückseite, bekannte Fälschung; Ausschneiden, Ecken und Zentrierung am eigenen Foto.
