# Stilfaden

**Zweck:** Outfit fotografieren und eine ehrliche Bewertung der Kleidung bekommen. Daraus wächst ein digitaler
Kleiderschrank, und jeden Morgen schlägt die App drei Kombinationen aus dem vor, was man schon besitzt.

**Zielgruppe:** Menschen, die morgens schneller entscheiden, mehr aus ihrem Schrank tragen und weniger
Fehlkäufe machen wollen.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.stilfaden` |
| Proxy-ID | `outfit` (`proxy/src/recipes/outfit.ts`) |
| Abos | `stilfaden.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `stilfaden.premium.monthly` (5,99 €); kein Wochenabo |
| Gratis | 3 Checks (Outfit oder Einzelteil) |
| Aufbau | iPhone-Leiste mit vier Seiten (Heute, Schrank, Bilanz, Ich), Aufnahme über das Plus oben, Begrüßung mit Kombi am Faden, eigener Fragebogen mit kleinen Outfits und Faden (`StyleQuestions`), eigene Bezahlseite erst nach den Gratis-Checks |
| Farben | Weiß, Tinte `#1A1A1A` für Knöpfe und Text; Rot `#C81F22` nur für Faden und Stich (`LEITBILD.md`) |
| Schrift | Systemschrift, keine Serifen |
| Bildsprache | Die eigenen Kleidungsstücke, freigestellt auf Weiß und angeordnet wie am Körper; ohne Foto das passende Teil aus dem Stoff-Satz in seiner Farbe. Jedes Tragen ist ein roter Stich |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL; umschaltbar unter Ich |

Werkzeuge: `tools/texte.txt` (alle Texte) und `tools/beispiel.json` (Beispiel-Ergebnis) von Hand ändern, dann
`python3 tools/texte.py`. App-Symbol: `python3 tools/icon.py`.

## Eigener Nutzen
- **Jeden Morgen drei Kombis aus dem eigenen Schrank**, auf dem iPhone berechnet, nach Anlass, Wetter, Farbe, Wärme und
  dem, was lange hängt. Einzelne Teile tauschen, eigene Kombis bauen, für morgen vormerken.
- **Tragen zählt:** „Trage ich heute“ zählt je Teil höchstens einmal am Tag und lässt sich zurücknehmen. Daraus
  entstehen Kosten pro Tragen, Lieblinge, lange nicht Getragenes, Monatskalender und der Faden.
- **Woche und Reise planen** nur mit vorhandenen Teilen; die Packliste bleibt gespeichert.
- **Antworten wirken auf dem iPhone:** Stil, Farben und Ziel aus dem Fragebogen ordnen die Vorschläge (`Taste`), Anlass und Wetter gehen vor.
- **Serie bricht nicht ab:** Jedes Foto liegt erst als Datei in der Warteschlange (`SeriesQueue`), wird einzeln verarbeitet und nach einem Abbruch
  beim nächsten Start weiter abgearbeitet. Ist ein Mensch im Bild, bleibt das Foto ganz und das Teil heißt „bitte ansehen“.
- **Schrank füllen:** Outfit-Foto (Teile werden erkannt), Serie fotografieren (nur auf dem iPhone), Fotos wählen,
  übliche Teile antippen oder ohne Foto eintragen. Doppelte zusammenlegen.
- **Outfit-Rückmeldung ohne Note** zu Farben, Zusammenspiel und Anlass, mit Begründung; Teile korrigieren, nachfragen.
- **Vor dem Kauf:** Das Foto im Laden wird mit dem ganzen Schrank verglichen (Ähnliches, passende Teile, neue Kombis).
  Den Vergleich rechnet das iPhone (`ClosetMatch`), die KI erkennt nur das Teil.
- Sicherung als Datei und Tabelle sind frei.

## Abstand zu den Nachbar-Apps
| App | Frage | Gegenstand | Wie oft |
|---|---|---|---|
| Farbsaison | Welche Farben stehen mir? | Selfie, Farbtyp | selten |
| Haarbild | Wie verändert sich mein Haar? | Kopfhaut, Dichte | alle paar Wochen |
| **Stilfaden** | Was ziehe ich heute aus meinem Schrank an? | eigene Kleidung | täglich |

Stilfaden bestimmt keinen Farbtyp, wertet kein Selfie aus und sagt nichts über Haut oder Haar. Zu Wiederwert: Stilfaden hilft beim
Behalten und Tragen, nicht beim Verkaufen.

## Besonderheiten
- **Nur Kleidung, nie der Körper:** Die KI-Anleitung verbietet jede Aussage über Körper, Gewicht, Figur, Gesicht oder
  Aussehen. Hinweis darauf im Plan und unter jedem Ergebnis. Daher kein Mindestalter nötig.
- Keine Kaufempfehlungen für Marken oder Läden.
- Gespeichert wird nur auf dem iPhone. Was zur Auswertung gesendet wird, steht im Datenblatt.

## Offene Punkte
- Name „Stilfaden“ auf Marken und App-Store-Verfügbarkeit prüfen (Niels).
- Name und Anschrift in `docs/stilfaden/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).
- Vermittler neu veröffentlichen, sonst antwortet die KI auf Niederländisch und Polnisch womöglich in einer anderen Sprache.
- Stand 25.12.2026 noch nie übersetzt: Bau, Tests und Fotos in der CI stehen aus.
- Beispiel-Schrank für Bildschirmfotos (nur Testfassung): sechs Teile aus `Resources/Demo/`, dazu die Handtasche als Kauf-Beispiel; Herkunft in `BILDNACHWEISE.md`.
- Später möglich: Wetter automatisch über WeatherKit.

## Kleidungsbilder
Seit 25.12.2026 mit KI erzeugte Beispielbilder statt gerechneter Schablonen, Herkunft in `BILDNACHWEISE.md`. Teile ohne eigenes Foto, Fragebogen und
leerer Schrank zeigen `stoff-<Schnitt>.png` (ohne Farbe); `Cloth.curve` legt die Farbe über eine Tonwertkurve hinein. Den ganzen Satz baut
`python3 tools/kleider.py bauen <Ordner>`, alle Kombis hell und dunkel zeigt `python3 tools/kleider.py blatt <Ziel.png>`. Kurve und Maße stehen dort
und in `Cloth`/`StagePlan` doppelt: immer beide ändern. Ein einzelnes neues Foto: `python3 tools/bilder.py <Bild> <Name>`.
Schuhe sind von vorn fotografiert und stecken unter langen Hosen. Der Beispiel-Schrank hat noch keine: Kommen sie dazu, ändern sich die Zahlen in
`Wardrobe.seedDemo` und im Test. Der Ring ist noch gerechnet.

## Startargumente für Bildschirmfotos
`-seedDemo YES` legt den Beispiel-Schrank neu an und ersetzt alles Vorhandene; `-seedWorn YES` trägt dazu die Kombi von heute ein.
`-shotOpen` kennt `worn`, `swap`, `day`, `week`, `trip`, `piece`, `manual`, `build`, `series` und unter „Ich“ `reminder`, `premium`, `backup`,
`privacy`, `help`, dazu `dayedit`, `daylist` (Bilanz) und `merge` (Schrank), im leeren Schrank `starter`. `-shotStage 0` zeigt die Begrüßung, mit `-shotQuestion 0` die erste Frage. `-showPaywall YES` zeigt ohne Preise von Apple Beispielpreise.

`-seedExtra coat:shoes:whiteshirt:bag:backpack:own:oldweather` ergänzt den Beispiel-Schrank für einzelne Fotos (`Wardrobe.seedExtras`).

## Neue Gestaltung zum Testen
Unter „Ich“ lässt sich in Debug- und TestFlight-Fassungen zwischen „Bisher“ und „Neu“ wählen (`Sources/LookVariant.swift`, Startargument
`-lookVariant bold`). Im App Store gilt immer „Bisher“. „Alles löschen“ stellt zurück. Seit Runde 21 (31.12.2026) hat „Neu“
eine eigene Heute-Seite (`Sources/Views/TodayStage.swift`): oben als Kapsel „Freitag, mild, Alltag“ (Antippen ändert Wetter und Anlass), darunter als Überschrift
der Grund für die Kombi, dann die Kombi groß, rechts an einer Kante Name und Kapsel „Tauschen“, jeweils mittig neben dem Teil (`CalmPlan.middle`) und mit einem feinen Strich bis zu dessen Rand (`CalmPlan.tie`), kein Faden über der Kleidung; fehlen Schuhe, steht unten neben der Figur gestrichelt „Schuhe dazu“ (aus dem Schrank, sonst ein neues Foto), unten „Andere Kombi“ als ruhige Taste neben „Trage ich heute“.
Ist die Kombi getragen: großer Haken, „Heute getragen“ und eine kurze Bestätigung (`DoneHeadline`), an jedem Teil „5-mal getragen“ statt „Tauschen“, unten nur leise „Zurücknehmen“; „Andere Kombi“ steht dann im Plus.
Den Knopf „…“ gibt es dort nicht mehr; sein Inhalt steht im Plus („Mehr zu dieser Kombi“, „Deine Kombis“, Woche, Reise, Kombi bauen). Wie oft ein Teil getragen
ist, steht im Schrank beim Teil. Schrift und Höhe der Namen werden gemessen (`NameFit`, `CalmPlan`); reicht die Höhe nicht, rollt die Seite (`HeadOverStage`).
Nach dem Wetter fragt sie nur, wenn es noch nie gewählt wurde: als Überschrift mit drei Tasten.
In „Bisher“ gilt: Der letzte Name endet über der Nadel; ab vier Teilen, bei wenig Höhe oder größerer Schrift steht sie steil zwischen Figur und Namen (`StagePlan.needleDodges`).
Eine Fassung mit Nähten aus Stichen neben den Namen verlor den blinden Vergleich am Gerät 0:3 (zu gedrängt, 31.12.2026) und ist entfernt.
Seit 31.12.2026 zeigt „Neu“ auch zwei Zustände anders: Liegt etwas im Schrank, aber keine Kombi geht, nennt „Heute“ das fehlende Teil, und ein Tipp auf ein
Grundteil ergänzt es, mit „Zurücknehmen“ (`MissingPiece`, `MissingPieceView`). Ein Foto ohne auswertbare Kleidung steht neben einem, das klappt, dazu drei
kurze Punkte (`RetakeView`). Noch nicht gebaut oder blind verglichen. Bilder: `90-…`, `91-…`, `92-…`.
Vor dem Einreichen `LookVariant.inThisBuild` auf `false` stellen. Bilder: `80n-…`, `klein-80n-…`; Sonderfälle über `-seedExtra never|many|three|four|six|unsure|longnames`.

## Haken im Kern
`paywallPage` (`Theme.swift`): Eine App kann ihre eigene Bezahlseite liefern; ohne Angabe bleibt die des Kerns. Test: `PaywallPageTests`.

## Wünsche an den Kern
- `ScanResult`: den eigenen Satz (`userDescription`) mitgeben. Bis dahin schickt ihn das Rezept als `user_sentence` zurück.
- Soll-Konzept und Punktzahl: `SOLL.md`.
- `ScanFlowView`: Ergebnis-Ansicht erfährt nicht, mit welchem Modus der Ablauf gestartet wurde; die App merkt sich den
  Modus selbst (`scanMode` in `RootView`).

## Datenblatt (Messlatte 3.0, Stand 2026-11-28, Code-Stand nach A11)
Gespeichert wird nur auf dem iPhone (Schrank, Looks, Fotos, Preise, Trage-Tage). Zur Auswertung verlässt nur das hier
Genannte das Gerät, und erst nach der Zustimmung im Kern (A21), nur beim Tippen auf „Auswerten“ oder „Neu auswerten“.
Empfänger: Vermittler (Cloudflare Worker, speichert nichts) und von dort der KI-Dienst (derzeit OpenAI).

| Feld | Inhalt | Wann | Warum |
| --- | --- | --- | --- |
| images | 1 bis 2 Fotos, verkleinert als JPEG neu erzeugt (keine Orts- und Kameradaten) | jede Auswertung | Kleidung erkennen |
| app, locale, region | „outfit“, Sprache, Ländercode | jede Auswertung | Rezept und Sprache |
| X-Device-Id | zufällige Kennung dieser Installation | jede Auswertung | Missbrauchsschutz im Vermittler |
| services | KI-Dienst, dem zugestimmt wurde | sobald eine Zustimmung gespeichert ist | nur dieser Dienst darf antworten |
| mode, occasion, weather | Outfit oder Teil, gewählter Anlass, Wetter-Stufe | jede Auswertung | Rückmeldung zum Anlass |
| style, colors, goal | Antworten aus dem Fragebogen | jede Auswertung | Tipps passend zum Stil |
| wardrobe, wardrobe_b bis wardrobe_e | Namen der eigenen Teile, je Feld höchstens 290 Zeichen (zusammen rund 75 Teile, reihum aus jeder Art), keine Preise, keine Fotos | wenn der Schrank Teile hat | Wiedererkennen und Kombis nur aus Vorhandenem |
| description | freiwilliger eigener Satz; kommt als `user_sentence` im Ergebnis zurück und geht bei „Neu auswerten“ und „Nachfragen“ wieder mit | nur wenn eingetragen | Zusatzwissen, geht dem gewählten Anlass vor |
| corrections | Korrekturen an erkannten Teilen, höchstens 290 Zeichen | bei „Neu auswerten“; danach auch bei jeder weiteren Prüfung und Nachfrage zu diesem Ergebnis | A11 |
| note | „Sonst noch etwas?“, höchstens 290 Zeichen | wenn eingetragen, bei „Neu auswerten“; danach auch bei jeder weiteren Prüfung und Nachfrage zu diesem Ergebnis | A11 |
| question, previous | eigene Nachfrage (höchstens 280 Zeichen) und Kurzfassung des ersten Ergebnisses | nur bei „Nachfragen“ | Nachfragen zum Ergebnis |
| mode = buy | Kauf-Check statt Outfit-Rückmeldung | nur beim Kauf-Check | Teil erkennen; der Vergleich mit dem ganzen Schrank läuft auf dem iPhone |

**Gesicht:** Ist es im Bild, geht es mit dem Foto mit und bleibt im Verlauf auf dem iPhone. Das steht vor dem ersten Senden im
Zustimmungs-Bildschirm (`consent.face`), vor der Kamera und unter „Ich“, samt dem Weg, es zu vermeiden. Kinder: nur Teile, keine Bewertung
(`rated` = false, vom Vermittler zusätzlich geleert). Mehrere Personen: nur die Kleidung der Person in der Mitte, sonst Bitte um ein neues Foto
(`several_people`, eigene Überschrift).
Datenschutz-Datei (`PrivacyInfo.xcprivacy`) und Store-Angaben: Fotos, Geräte-Kennung, sonstige Nutzerinhalte; nicht verknüpft, kein Verfolgen.

Nicht gesendet: Preise, Trage-Zählungen, Verlauf, Fotos aus dem Schrank, eigene Kombis, Wochenplan, Alter, Körperangaben.
„Serie fotografieren“ sendet nichts: Freistellen und Farbe laufen auf dem iPhone. Abfang-Test: `Tests/DataSheetTests.swift`. Urteilsfärbend wäre am
ehesten `goal` („wohler fühlen“, „schicker wirken“); es steuert nur die Tipps, das Rezept bewertet Stufen nach Kleidung,
Anlass und Wetter. Am gebauten Stand noch zu prüfen (Test-Strang): kein Aufruf vor oder nach abgelehnter Zustimmung.
