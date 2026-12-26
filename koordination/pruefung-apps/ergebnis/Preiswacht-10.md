# Preiswacht (LimitBell): Ergebnis Runde 10
App-Zweig `claude/preisalarme-leitbild`, Programmstand `38715eb00`, Fotos-Commit `92ee54267`. Kern unverändert. Pfade ab `Apps/Preiswacht/`, V = `Sources/Views/`.

| Punkt | Stand | Beleg |
|---|---|---|
| S1 Foto nach einem Link | umgesetzt | Im Reiter Foto Menü „Foto aufnehmen / Foto auswählen“, Link bleibt. V`AddWatchView.swift` (`fotoTitel`, `fotoMenue`), Foto 50. Test prüft nur, wann das Menü erscheint, nicht das Tippen |
| S2 Ausführung erneut wählen | umgesetzt, **ohne eigenen Test** | `varianten` in V`AddWatchView.swift`, Foto 51; nur Bildschirmzustand |
| S3 „Kauf eingetragen.“ | umgesetzt | `Claim.titel`, `testPurchaseTitleSaysOnlyWhatIsKnown`, Foto 52 |
| S4 Kauf ohne Versand | umgesetzt | `Watch.aufschlag`: Verlauf, tiefster Preis, Kopfleiste, Shopzeile; Hinweissatz angepasst; Test auf Modellebene |
| S5 Mitteilungen aus | umgesetzt | Hinweis nur, solange die Erinnerung noch aussteht; `testMissingReminderIsNamed`, Foto 53; `STORE.md` |
| S6 `STORE.md` | umgesetzt | 8 Sprachen: Preise ohne Link sieht der Nutzer selbst nach und trägt sie von Hand ein; Beispiel jetzt „von Hand“ (Foto 10) |
| S7 langer Name | umgesetzt | Seite der Wache zeigt ihn ganz, ab 61 Zeichen kleiner; `testWatchPageShowsTheWholeName`, probe-20 |
| Titel und Zahl trennen | umgesetzt | „1 von 3 Preisen bewacht.“ Gezählt wird nur, was die App selbst liest und vergleicht: nicht ohne Link, gesperrt, ohne lesbaren Preis, „ab“-Preis, offene Ausführung, fremde Währung. `Pruefstand.swift`, `testOnlyCheckedPricesCountAsWatched`, Foto 07 |
| Ausweg je Zeile | umgesetzt | „Sie prüfen selbst · Link einfügen“, „Shop sperrt die Prüfung · Preis eintragen“ usw., gepunktete Treppe; rot nur noch die Mitteilungen (Foto 07) |
| Foto-Weg | umgesetzt | Ohne Link: „Link einfügen und bewachen“, darunter „Nur merken, ohne Prüfung“ (19, 20, 29). Nannte die Seite keinen Preis, heißt der Knopf ebenfalls „Nur merken“ (28) |
| Link vor Foto | umgesetzt | Reihenfolge Link, Foto, Von Hand; Hinweis auf den Link schon vor der Aufnahme (17) |
| Foto-Schild | umgesetzt | größer, Text direkt darunter, „Beispiel“ auf dem Schild (17, 22) |
| Treffer als Moment | umgesetzt | Mulde 40 statt 28, Punkt 16, „18,90 € weniger als am 18. Nov.“ (04) |
| Leeres „Gekauft“ | umgesetzt | „Bezahlt“, „Heute“, „Differenz zurückholen“ (39) |
| Größte Schrift | umgesetzt | „Shops“ 32 pt Abstand (probe-11); 12 Seiten neu fotografiert; dabei behoben: abgeschnittener Knopf und Blatt-Titel, „Sichern“ unter der Tastatur, klebende Verlaufszeilen (probe-52, 54, 55, 60) |
| Kleines | umgesetzt | Bezahlseite: „Verlängert sich automatisch bis zur Kündigung.“; Schalter auf der Linie; „Preise in der Liste“ statt „Wachen gleichzeitig“; „Aus der Liste löschen“ |
| Fotos 15 und 21 | umgesetzt | Fenster und Blatt sind ganz offen |

**Bewusst weggelassen (je nur ein Prüfer):** Umrissknopf vor dem Treffer; Zeilen nach Prozent-Abstand; Mulde auch auf der Seite der Wache (die Linie ist dort der Regler). Auf der Bezahlseite steht „24 Stunden vor Ablauf“ weiter im Kleingedruckten; in größter Schrift fehlt die neue Zeile unter dem Knopf, der Text steht weiter unten.
**Geändert:** Wer per Plus-Knopf öffnet, landet beim Link; „Preisschild fotografieren“ führt immer zum Foto, auch mit kopiertem Link.

| Lauf | CI | Fotos |
|---|---|---|
| 1 `e765429d5` | 51858069032 grün, 112 Tests | 51858208570 grün, 111; 21, 24 und probe-42 zu früh aufgenommen |
| 2 `6b3a09c40` (gültiger Stand) | 51871859683 grün, 113 Tests, 0 Fehler | 51872113436 grün, 111; 31 und 33 zu früh aufgenommen |
| 3 nur Fotos 31 und 33, Programm unverändert | – | 51892772423 grün, 2 |

Tests 103 → 113, keiner gelöscht. Angepasste Erwartungen: Maße der Mulde, Titelzahl, Reihenfolge der Käufe um den neuen Titel ergänzt.
Fotos: 111, alle aus einem Programmstand. Lauf 1 ganz angesehen, danach die 23 abweichenden Bilder und die zwei Nachaufnahmen. Auf dem Prüfzweig wartet das Foto-Skript bis 20 statt 8 s.

**Nicht geprüft:** echtes iPhone, Tippen und Menüs von Hand, VoiceOver, Einfügen-Knopf im Formular, Link- und Preis-Fenster aus der Liste, echte Shops, Kauf, Mitteilungen. Die neuen Zeilen mit Ausweg sind in größter Schrift auf keinem Foto (erst nach Rollen sichtbar). 320 pt nur gerechnet. Übersetzungen nicht muttersprachlich gelesen. Gebaut auf Intel-Macs, Kern-Tests übersprungen.
