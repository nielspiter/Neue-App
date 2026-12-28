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

# 28.12., Funktion nach Lauf 1

Geprüft: `75ca26231` gegen `83b34d117` (ein Commit, 40 Dateien, +1139/−173). Alle Änderungen gelesen, der Bericht des Bauers gilt nur als Behauptung. Ordnerseiten und Betrags-Filter mit dem Original-Code unter Linux nachgerechnet, Proxy-Tests für `cards` und `coins` ausgeführt (5 von 5 grün). Kein iPhone; die App ist weiter nicht mit Xcode übersetzt: Lauf 52200498238 stand am Ende der Prüfung noch in der Warteschlange („Übersetzungen und Proxy“ darin grün).

**Urteil: noch nicht bestanden.** N1 bis N4 sind behoben, zehn von elf kleinen Punkten auch. Neu ist ein mittlerer Mangel (N5), der durch die Lösung zu K3 entstanden ist. Dazu fünf kleine.

## 1. Mittlere Mängel aus der ersten Prüfung

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Erfundene Karte ohne KI-Adresse | **behoben** | `demoResult` ist im Store-Bau immer leer, sonst nur mit Bildschirmfoto-Schalter (ScreenshotSupport `demoResult`, KartenwertApp). Der Kern wirft dann `notConfigured`, bevor gezählt wird. Beispiel nicht ablegbar |
| N2 „Mittel sicher“ | **behoben** | nur „high“ gilt ohne Nachfrage (`isSure`, Karten und Münzen); leere oder unbekannte Angabe zählt als unsicher |
| N3 Fälschungsverdacht beim Verkauf | **behoben**, Rest K12 | kein Vorschlag, kein Rat, kein Grading-Urteil, Hinweis in Blatt, Text, Paket und Summe |
| N4 C617.1 | **behoben** | Eintrag im Manifest, Test dazu |

**N2, zählt bis zur Bestätigung irgendwo ein Preis? Nein.** Abfrage (`canAskMarket`, `loadLive`), Preisart („offen“), Summe, Wertwand, Verlauf (Valuation:326) und Paket verlangen die Bestätigung. Auch wer das Ergebnis beim Schließen unbestätigt ablegt, bekommt keinen Preis; der Start erinnert an die offene Karte.

**N2, wird es lästig?** Ohne andere Ausgabe ist es ein Tippen („Diese Ausgabe nehmen“), mit anderen Ausgaben sind es zwei oder wenige Ja/Nein-Fragen. Das ist vertretbar. Wie oft die KI „medium“ meldet, ist nie gemessen. Beim Fotosatz mit echten Karten mitzählen; liegt der Anteil über etwa einem Drittel, das Rezept nachschärfen, nicht die Nachfrage abschaffen.

## 2. Neuer Mangel

### N5, mittel: Ein Tippen auf einen anderen Zustand löscht den selbst eingetragenen Preis
- **Ablauf:** Karte in der Sammlung, eigener Preis 25 € und Preis mit Note 120 € eingetragen. „Karte unter der Lupe“, Zustand antippen, eine andere Stufe wählen. Die Wahl gilt sofort, und beide Beträge sind weg. Zurück auf die alte Stufe holt sie nicht wieder. Bei Münzen löscht „Sichern“ den eigenen Preis ebenso.
- **Hinweis:** nur in kleiner Schrift unter der letzten der sieben Stufen, auf kleinen iPhones erst nach dem Rollen zu sehen (EditSheets, `grade.price`).
- **Der Marktpreis verschwindet auch,** obwohl die App selbst sagt, dass er den Zustand nicht berücksichtigt. Mit Netz ist er gleich wieder da. Ohne Netz oder bei gestörter Datenbank steht dort „Preis unbekannt. Zu genau dieser Ausgabe haben wir keinen Marktpreis gefunden“, was nicht stimmt. Einen Tag lang ist keine neue Abfrage erlaubt, danach nur durch Ziehen im Ordner; von selbst fragt die Karte erst nach 14 Tagen wieder (Valuation `canAskMarket`, CardDetailView:76). Die Summe sinkt so lange.
- **Ursache:** Models `update(to:)`, `sameCondition`; CardParts:148 merkt auch die erfolglose Abfrage.
- **Häufigkeit:** Den Zustand der KI zu berichtigen ist ein normaler Schritt, und die Vergleichsbilder laden zum Probieren ein. Betroffen ist jede Karte mit eigenem Preis. Vor Lauf 1 blieben die Preise stehen.
- **Lösung:** Marktpreis und seinen Zeitpunkt bei reiner Zustandsänderung stehen lassen. Beim eigenen Preis fragen: „Dein Preis von 25 € galt für den alten Zustand. Behalten oder entfernen?“ Ebenso beim Preis mit Note.
- **Test:** nur Zustand geändert: Marktpreis, Quelle und Datum gleich; eigener Preis bleibt, bis „Entfernen“ gewählt ist.

**Waren die beiden umgestellten Tests berechtigt?** Teilweise.
- `testAnotherCoinDropsTheOldPrice`: richtig gedacht, denn ein eigener Preis hängt am Zustand. Er darf nur nicht ohne Rückfrage verschwinden.
- `testChangingTheConditionDropsTheOldPrices`: beim eigenen Preis dasselbe. Beim Marktpreis ist die neue Erwartung falsch; der Test begründet selbst, warum der Verlauf bleibt: „Der Marktpreis hängt nicht vom Zustand ab“.
- Mein K3 betraf nur das geänderte Spiel. Das ist gelöst und richtig getestet (`testGameSetOrNumberDropTheOldPrices`).

## 3. Kleine Punkte aus der ersten Prüfung

| Punkt | Ergebnis |
|---|---|
| K1 Sonderkarten | behoben, nachgerechnet (Abschnitt 5) |
| K2 Set je Sprache | behoben, wenn das Kürzel gelesen ist; ohne Kürzel bleiben die Sets getrennt, das ist ehrlich |
| K3 Spiel geändert | behoben; beim Zustand zu weit gegangen, siehe N5 |
| K4 Beträge im KI-Text | behoben, Rest K13 |
| K5 „älter als zwei Wochen“ | behoben |
| K6 Hinweis unter der Summe | behoben auf Start, Wert, Verkauf und Münztablett |
| K7 Inserat | behoben: Satz zum Zustand, „je Stück“ |
| K8 Rat | behoben; die Grenze 20 gilt weiter in jeder Währung |
| K9 Marktplätze | behoben; die Adressen hat niemand im Browser geöffnet |
| K10 Proxy | Rezepte und Test richtig; vor dem Hochladen aus diesem Zweig veröffentlichen |
| K11 Papiere | Überschriften berichtigt; Name, Anschrift und E-Mail in `privacy.html` fehlen weiter (Inhaber) |

Zurück sind auch die Sicherheit in Worten, die Pflegetipps und „Fragen neu beantworten“.

## 4. Neue kleine Mängel
- **K12 Verdacht lässt sich nicht abhaken (klein, nicht mittel):** Wer die Karte hat prüfen lassen, liest weiter „Echtheit nicht geprüft“, auch im Inserat, und bekommt nie wieder einen Preisvorschlag oder eine Grading-Rechnung. Das gilt sogar für Karten, die als „graded“ aufbewahrt werden. Klein, weil Verdacht, echte Prüfung und Verkauf selten zusammentreffen, der eigene Preis eintragbar bleibt und der Satz sich nach dem Einfügen löschen lässt. Lösung: „Ich habe sie prüfen lassen“ mit Datum. Danach steht „Laut Besitzer geprüft am …“, nie „echt“. Test: danach kein `listing.doubt`, Vorschlag wieder da. Meldet die KI bei echten Karten oft Verdacht, wird daraus ein mittlerer Mangel; beim Fotosatz mitzählen.
- **K13 Münznamen gelten als Betrag:** „Die 2 Euro Münze ist am Rand abgenutzt“, „Bei 5 Franken Stücken …“, „1 dollar coin …“ werden ausgeblendet (nachgerechnet). Der Befund fehlt dann still; beim Echtheitshinweis steht dafür der allgemeine Satz. Lösung: den Nennwert der erkannten Münze ausnehmen.
- **K14 Alte bestätigte Stücke:** Wer eine unsichere Karte in einer früheren Fassung bestätigt hat, liest jetzt „Unsicher erkannt“ statt „Von dir bestätigt“, der Preis zählt trotzdem. Betrifft nur bisherige Testgeräte. Lösung: „low“ und bestätigt beim Nachtragen als eigene Bestätigung übernehmen.
- **K15 Falsch gelesene Satzgröße:** Stehen in einem Set eine Karte „150/197“ und eine falsch gelesene „20/19“, gewinnt bei Gleichstand die kleinere Zahl: „0 von 19 Karten und 2 Sonderkarten“. Selten, mit der dritten Karte oder nach Berichtigung weg.
- **K16 Schreibweise des Sets:** „Karmesin & Purpur“ und „Karmesin und Purpur“ bleiben trotz gleichem Kürzel zwei Ordner. Heißt dagegen die englische Ausgabe verschieden, finden sie über die deutsche zusammen. Lösung: „&“ und „und/and“ gleich behandeln.

## 5. Nachgerechnet (Original-Code, Linux)
- 4.000 zufällige Sammlungen, je ein bis vier Sets mit bis zu 59 Karten, Größen 1 bis 198, Sonderkarten, doppelte Nummern, zwei Sprachen, Nummern mit Buchstaben und ohne Nummer: **keine Abweichung.** Jede Karte steckt genau einmal im Ordner, Fortschritt und Zahl der Sonderkarten stimmen, nie mehr Karten als die Satzgröße, alle Lücken richtig, Seitenangabe immer da, Reihenfolge der Eingabe ohne Einfluss.
- Nur 201/197: „0 von 197 Karten und 1 Sonderkarte“, Seite 23 von 23.
- Geldsummen: Regel gelesen, nicht als Zufallstest gerechnet (hängt an SwiftData). Die Änderung zählt nur zusätzlich alte und zweifelhafte Preise; der Betrag wird gerechnet wie vorher.
- Alte Sammlungen: zwei neue freiwillige Felder und ein freiwilliges Feld in der Antwort, Kürzel und Sprache werden einmal nachgetragen, nichts wird gelöscht. Gelesen, nicht auf einem Gerät ausgeführt.

## 6. Tests und Lesart der Ansichten
- 19 Swift-Tests neu, einer umbenannt und umgestellt, eine Zeile in einem zweiten umgestellt (siehe N5). Sonst keine Abschwächung.
- Alle geänderten Ansichten auf Typfehler, Aufrufe des Kerns und fehlende Texte gelesen: nichts gefunden. Das ersetzt den Xcode-Bau nicht.
- `check_strings.py`: „Übersetzungen OK“. 22 der neuen und geänderten Texte in allen acht Sprachen gelesen, sinngleich.

## 7. Nicht prüfbar
Xcode-Bau und Swift-Tests (Lauf offen), echte Erkennung, Preis-Datenbanken, eBay-Seiten der Länder, Kauf, Umstieg auf einem Gerät. **Wartet auf Fotos:** neue Zeilen auf Start, Wert, Verkauf, Ergebnis und Karte, auch auf kleinen iPhones und in großer Schrift.

# 28.12., Nachbesserung N5

Geprüft: `b4bdbc170` gegen `75ca26231` (ein Commit, 30 Dateien, +779/−131). Alle Änderungen am Quelltext und an den Tests gelesen; die Preis-Frage, der Betrags-Filter und die Ordnerseiten mit dem Original-Code unter Linux ausgeführt.

**Urteil: Funktion nach Quelltext bestanden, unter dem Vorbehalt, dass Xcode-Bau und Tests grün werden.** Kein schwerer und kein mittlerer Mangel mehr offen. Fünf kleine Punkte bleiben (K17 bis K21) und müssen nichts aufhalten. Lauf 52202359738: am Ende der Prüfung noch in der Warteschlange, „Übersetzungen und Proxy“ darin grün, der Bau der App nicht begonnen.

## 1. N5: behoben

**Eigene Abläufe:** 20.000 Zufallsfolgen mit je 25 Schritten (500.000 Schritte, 33.945 Antworten): Preis eintragen, Zustand beliebig hin und her, Behalten, Entfernen, Speichern und neu Laden wie nach dem Schließen der App. **Keine Abweichung**: Der Preis verschwindet nur mit „Entfernen“, kommt mit seinem alten Datum zurück, sobald wieder ein Zustand gilt, für den er stand, und die Frage steht genau dann da, wenn sie offen ist.

| Frage | Ergebnis |
|---|---|
| Mehrfach hin und her | bestanden, kein Verlust, Frage verschwindet beim alten Zustand |
| Entfernen, dann zurücktippen | bestanden, Preis und Datum wieder da |
| App dazwischen geschlossen | bestanden (Speichern und Laden nachgerechnet; jede Antwort und jede Zustandsänderung wird sofort gespeichert) |
| Münzen | bestanden, dieselbe Rechnung (`UserPrice`), Frage auf der Münzseite |
| Marktpreis | bestanden, bleibt mit Quelle und Datum stehen |
| Karte „gegradet“ | vertretbar: Der Preis mit Note wird bei solchen Karten nirgends gezeigt und nirgends gerechnet. Er bleibt gespeichert; wird die Aufbewahrung zurückgestellt, kommt die Frage. Nach dem eigenen Preis fragt die App auch hier |
| Summe bei offener Frage | rechnerisch richtig: Der alte Preis zählt einmal weiter, nach „Entfernen“ gilt der Marktpreis oder „Preis unbekannt“. Hinweis dazu fehlt, siehe K17 |

**Geht je ein eingetragener Preis still verloren?** Beim Zustand nein. Bei geänderter Ausgabe ja, siehe K18.

**Umgestellte Tests:** Beide sind jetzt richtig. Sie prüfen Bleiben, Entfernen und Zurücktippen, auch mit Datum.

## 2. „Gerade keine Verbindung“: bestanden
- Zeitüberschreitung (8 Sekunden), kein Netz, Serverfehler (500, 503), „zu viele Anfragen“ (429) und die Anmeldeseite eines WLANs gelten als keine Verbindung. Nur eine echte Antwort (gefunden, 400, 404) zählt als Suche (LivePrices `get`; `testOnlyAnAnswerCountsAsASearch` prüft alles davon außer der Zeitüberschreitung, die im Quelltext denselben Weg nimmt).
- Ohne Verbindung gibt es keine Tagessperre; beim nächsten Öffnen fragt die Karte wieder.
- **„Preise auffrischen“ auf dem Start meldet die fehlende Verbindung nicht: klein (K19).** Es entsteht keine falsche Aussage: Der Ladekreis endet, die Zeile „… Preise sind älter als zwei Wochen“ bleibt stehen, und die alten Preise behalten ihr Datum. Der Ordner sagt es schon. Lösung: denselben Satz `price.offline` zeigen.

## 3. K12 bis K16

| Punkt | Ergebnis |
|---|---|
| K12 Prüfung eintragen | behoben. Nach Datum „Laut Besitzer geprüft am …“; rücknehmbar. Das Blatt sagt klar, dass die App nichts bestätigt |
| K12, nirgends „echt“ | bestanden: Inserat, Teilen, Paket und Tabelle nennen das Stück nie echt, in acht Sprachen gelesen. PDF gibt es nicht. „Echtheit“ steht nur im Hinweis und als „nicht geprüft“. „Gegradet“ allein hebt den Verdacht nicht auf, das ist richtig |
| K13 Nennwert | behoben für Ziffern: „Die 2 Euro Münze ist abgenutzt“ bleibt, „… ist 12 Euro wert“ und „kostet 22 Euro“ verschwinden (elf Sätze gerechnet). Ausgeschrieben („zwei Euro Münze“) weiter verborgen, ohne Schaden |
| K14 Alte Bestätigungen | behoben |
| K15 Falsche Satzgröße | behoben |
| K16 „&“ und „und“ | behoben; 3.000 Zufallssammlungen mit beiden Schreibweisen, keine Karte verloren oder doppelt |

## 4. Kleine Punkte, die bleiben
- **K17 Offene Frage außerhalb der Karte unsichtbar:** Solange sie offen ist, zählt der Preis für den alten Zustand in der Summe, und das Verkaufsblatt schlägt ihn vor, beides ohne Hinweis. Lösung: im Verkaufsblatt „galt für den alten Zustand“ dazuschreiben.
- **K18 Ausgabe berichtigt:** Schon ein verbesserter Schreibfehler im Set-Namen oder „DE“ statt „Deutsch“ löscht eigenen Preis und Preis mit Note, ohne Rückfrage und ohne Weg zurück. Der Hinweis steht im selben Blatt unter den Feldern, deshalb klein. Das war vor Lauf 1 schon so. Lösung: dieselbe Frage „Behalten oder entfernen?“ stellen.
- **K19** Start ohne Meldung bei fehlender Verbindung (Abschnitt 2).
- **K20 Yu-Gi-Oh!:** Kennt die Datenbank den Namen gar nicht, steht trotzdem „Von dieser Karte gibt es mehrere Ausgaben“. Alt, erst jetzt aufgefallen. Lösung: diesen Satz nur zeigen, wenn es wirklich mehrere sind, sonst „keinen Marktpreis gefunden“.
- **K21** Name, Anschrift und E-Mail in `docs/kartenwert/privacy.html` (vorher K11, braucht den Inhaber).

## 5. Tests und nicht prüfbar
- Kein Test abgeschwächt. `check_strings.py`: „Übersetzungen OK“; 13 der neuen und geänderten Texte in allen acht Sprachen gelesen, sinngleich.
- Ansichten auf Typfehler gelesen, nichts gefunden; die eine ungewöhnliche Schreibweise (Auswahl über eine Antwort, die auch fehlen kann) ist unter Linux übersetzt und richtig.
- Offen: Xcode-Bau und Swift-Tests, echte Erkennung, Preis-Datenbanken, eBay-Seiten, Kauf, Gerät. **Wartet auf Fotos:** Preis-Frage, Prüfeintrag und „keine Verbindung“; für die Frage bei Münzen und „keine Verbindung“ gibt es laut Bauer kein Foto.
