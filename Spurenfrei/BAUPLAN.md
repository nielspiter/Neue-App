# Bauplan Spurenfrei (nach Wirkung sortiert)
Pfade unter `Apps/Spurenfrei/`. Abgleich, Urteile, Datenmodell und `CardTexts.swift` bleiben unverändert. Maße und Regeln: MEISTER.md, Geometrie: `quelle/lib.js`.

1. **Neu `Sources/Views/CrumblePlane.swift`** (Grundlage für alles). `CrumblePlane(edge: .crumbs(height:) | .flat, clear: [CGRect], seed:)`. Bruchstücke als Voronoi-Zellen (Raster 13 pt, versetzt), Funktion `shards` nach Swift übertragen, fester Zufallswert je Seite, EIN `Path`, einmal je Größe berechnet und gemerkt. Text sperrt seine Rechtecke. `accessibilityHidden(true)`. Dazu `SolidWord` (Wort auf Fläche, 15 semibold, Innenrand 8/2, Radius 3).
2. **`Views/CheckReport.swift`, `Views/CheckResultView.swift`, `Views/Parts.swift`** (Bild 04, z2, z3, z5). `VerdictBanner` und `VerdictStyle`-Farben entfallen. Aufbau: Titel, Produkt, „Enthält“ mit gelesenem Wort groß (`TextMatch.source`, ohne Prozent; bei Sammelzutaten der eigene Eintrag), Krümel, „Spuren von“. Neu-Hinweis aus `changes` direkt am Wort. Zutatenliste als eigene Seite z3 mit `reason`, weiteren Allergenen in Grau, `T("report.wrong")`, Tipp, Herstellerangabe und Notfallsatz unter der Liste. `actions`: „Nächste Packung“ ruft `onRetake`; X schließt. Bei Gericht/Speisekarte bleibt „Karte zeigen“ Hauptknopf. Speisekarte: Gerichte mit Treffern auf der Fläche, übrige weiß unter „Nichts erkannt“ samt `report.dishes.ask`.
3. **`Views/AllergyCardView.swift`** (03, z4). `FullCardView`: Inhalt 606 pt hoch, `rotationEffect(.degrees(180))`, Zustand `facing` gemerkt, Start gedreht. Helligkeit und Bildschirm-an bleiben. Beispiele in Klammern aus `label(for:)` abtrennen und 15 pt darunter setzen. VoiceOver liest die Karte ungedreht, danach die deutschen Namen. Reiter „Karte“: aufrechte Fassung z4, Hauptknopf „Dem Gegenüber zeigen“ statt „Fertig“.
4. **`Views/ShieldView.swift`** (02, 07, 08). `shieldCard`, `scanCard` mit drei Kacheln, Fahrplan und Trennkarten entfallen. Kameraknopf per `safeAreaInset`. „Zuletzt geprüft“: zwei Zeilen. Fällige Nachprüfung steht in „Produkte“; hat die App noch keine Prüfung, steht hier „Erste Packung prüfen“. Notruf 112 und Medikamente: unter der Liste, bei schwerer Allergie, rollbar.
5. **`Views/ShelfView.swift`** (05). Filterleiste entfällt, vier Gruppen nach `Verdict.level`; neueste zuerst, gleiche Produkte zusammengefasst. Ab 4 Einträgen je Gruppe „Alle 12 zeigen“. Stern oben = nur Merkliste. Export ins Menü unter „Ich, Abo und Daten“. „Nachprüfen“ für `dueForRecheck`.
6. **`Sources/Recipe.swift`** (Farbe, 06, 01). Akzent `#99168D`/`#A8249B`, `accentSecondary` entfällt, Knöpfe Schwarz statt Verlauf, Grund weiß statt gruppiert. `PaywallContent` ohne ✓/∞-Tabelle, Beispiel über die vorhandene Stelle `paywallHero`; Aufbau der Preiszeilen liegt im Kern (Kern-Strang fragen, nicht hier ändern). Ob der Kern im Einstieg eine eigene Ansicht statt Bild zulässt, ist zu prüfen (`showcase` nimmt `imageName`); sonst Bild 01 oben als Bilddatei hell/dunkel. Der volle Datenschutzsatz `q.welcome.b3` muss auf der Zustimmungsseite vor dem ersten Foto stehen bleiben.
7. **`Views/ProfileScreen.swift`** (z1). Eigene Person als Fläche, weitere als Zeilen. Abzeichen nach „Abo und Daten“. Menüpunkt heißt „Ich“.
8. **`Sources/Views/RootView.swift`**: Menüleiste fest, vier Punkte, ohne schwebenden Kameraknopf (`shell` in Recipe).

## Neue Texte
| Schlüssel | Deutsch | Englisch |
|---|---|---|
| allergen.nuts.short | Nüsse | Tree nuts |
| home.avoid | Das meide ich | I avoid |
| person.forme | Für mich | For me |
| home.scan | Zutatenliste fotografieren | Photograph ingredients |
| home.scan.short | Prüfen | Check |
| home.card | Karte zeigen | Show card |
| result.notforyou | Nicht für dich | Not for you |
| result.new | neu seit deiner Prüfung am %@ | new since your check on %@ |
| result.severe | Bei schwerer Allergie auch meiden. | With a severe allergy, avoid these too. |
| result.listfull | Ganze Liste gelesen | Whole list read |
| result.listfull.d | %d Zutaten, mit Grund je Fund | %d ingredients, with a reason for each match |
| result.next | Nächste Packung | Next package |
| result.none | Nichts davon gefunden | None of these found |
| result.searched | Gesucht | Searched for |
| result.none.g | Das ist keine Garantie. | This is not a guarantee. |
| result.none.d | Es heißt nur: Diese Wörter und ihre bekannten Decknamen stehen nicht in der gelesenen Liste. | It only means: these words and their known aliases are not in the list we read. |
| result.foot | Die KI kann sich verlesen. Es gilt immer die Packung, bei schwerer Allergie lies sie selbst. | The AI can misread. The package always counts; with a severe allergy, read it yourself. |
| result.ask | Unklar, frag das Personal | Unclear, ask the staff |
| result.ask.d | Ein Foto zeigt nicht, was in Soße oder Öl steckt. Frag nach allen Zutaten, die du meidest, bevor du bestellst. | A photo cannot show what is in the sauce or oil. Ask about everything you avoid before you order. |
| shelf.recheck.short | Nachprüfen | Recheck |
| shelf.none | Nichts davon gefunden, keine Garantie | None found, no guarantee |
| card.table | Leg das iPhone auf den Tisch | Lay your iPhone on the table |
| card.table.d | Auf %@. Die Karte ersetzt kein Gespräch. | In %@. The card does not replace a conversation. |
| card.turn | Umdrehen | Turn around |
| card.face | Dem Gegenüber zeigen | Show the other person |
| welcome.title | Drin, oder nur Spuren davon? | In it, or just traces? |
| welcome.body | Fotografiere die Zutatenliste. Spurenfrei sucht darin nach dem, was du meidest. | Photograph the ingredients. Spurenfrei looks for what you avoid. |
| paywall.title | Rezepte ändern sich. Prüf nach. | Recipes change. Check again. |
| paywall.example | Beispiel: dasselbe Müsli, zweimal fotografiert | Example: the same muesli, photographed twice |
| paywall.benefit | Mit Premium prüfst du unbegrenzt. | Premium gives you unlimited checks. |
| paywall.free | Karte, Personen und Verlauf bleiben gratis. | Card, people and history stay free. |
| profile.traces | Auch Spuren / Spuren nur als Hinweis | Traces too / Traces as a note only |

## Abnahme
Kein Wort „sicher“ oder „frei von“ als Zusage, kein Grün. Teilweise gelesene Liste, Gericht und Speisekarte dürfen nie die weiße Seite „Nichts davon gefunden“ zeigen (Test). 14 Allergene plus 12 Einträge, längste Übersetzung (Griechisch), größte Schrift, dunkel, VoiceOver auf der gedrehten Karte prüfen.
