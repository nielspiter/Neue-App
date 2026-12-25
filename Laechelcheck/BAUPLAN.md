# Bauplan Lächelcheck, nach Wirkung sortiert (Pfade ab Apps/Laechelcheck/)
Nichts davon ist gebaut. Maße in pt bei 393 Breite, Daten in `daten.md`. Alle Texte über `T()`, in den vorhandenen Sprachen.

1. **Fotostreifen** `Sources/Views/Pieces.swift`, neu `SmileStrip(check:height:label:)`, ersetzt `CheckPhoto`. Randlos, Radius 0. Ausschnitt auf dem iPhone mit Vision (`VNDetectFaceLandmarksRequest`, äußere Lippen): Mundbreite 50 % der Streifenbreite, Mundmitte bei 57 % der Breite, Neigung der Mundwinkel ausgleichen. Kein Mund gefunden: Foto mittig füllen. Datum links 20, 20/23 semibold, #221F27. Liegt links keine helle, gleichmäßige Fläche, bekommt es einen weißen Grund (Radius 8). VoiceOver: Datum, Spanne, vergleichbar oder nicht.
2. **Heute** `Views/TodayView.swift`: Datum 15/20, Titel aus `ShadeTrend.between(erstes, neuestes)` der `TrendSet`-Fotos, zwei Streifen je 182 ab y 174, Putzen als zwei Pillen (44 hoch), Knopf 54 über der Leiste statt schwebendem Kamera-Knopf. Färbe-Last und Zahnarzt-Karte entfallen hier; eine fällige Kontrolle erscheint als eine Zeile unter Putzen. Kein Foto: Bild 11. Ein Foto: ein Streifen, Titel „Dein Anfang ist gemacht“. Größte Schrift: rollbar, Knopf direkt unter dem Titel und rollt mit, Datum vollständig über jedem Streifen.
3. **Ergebnis** `Views/ShadeResultView.swift`: neuer Streifen 232 bis unter die Statusleiste, darunter der erste vergleichbare 122, Schließen links auf dem Blatt. Titel gegen das erste Foto, Zeile darunter gegen das letzte (beide Aufrufe von `ShadeTrend` gibt es). `ShadeLadder`: 22 hoch, Spanne heute als Rahmen, Anfang als Punkt. Darunter beim Rollen: Zahnarzt-Hinweis (falls gemeldet, dann direkt unter dem Titel), Beobachtungen, Tipps, Aufhellung, Ergänzen, voller Hinweis `result.disclaimer`. Erstes Foto ohne Vergleich: Titel ist die Farbgruppe („Hell“).
4. **Verlauf** `Views/HistoryView.swift`: Streifen 276 × 96, neueste oben, rechts die Spanne 22/26. Nicht vergleichbare: „zählt nicht“ mit Grund in Lampengelb. Grund aus `analysis.photo.lighting`: Lampenlicht, Blitz, bläuliches Licht, zu dunkel. „Vergleichen“ öffnet den vorhandenen Vergleich mit Schieberegler, Teilen und Kurve als eigene Seite. Löschen bleibt lang drücken, zusätzlich im geöffneten Foto als Knopf. Untertitel nur, wenn Fotos ausfallen.
5. **Lampenlicht** `ShadeResultView.swift`: eigener Zustand bei `comparability == .poor` (Bild 12), Titel je Ursache; „gelb statt weiß“ nur, wenn `LightCheck` `.warm` misst. Neu: „Morgen am Fenster erinnern“ mit `Reminders.scheduleOnce`, 10 Uhr.
6. **Farben** `Sources/Recipe.swift`: accent 0x8C1232, dunkel 0xF0A3B4, `backdrop` schlicht, Karten ohne Schatten, Titel semibold, Pillenknopf, `fontDesign` Standard. AccentColor im Asset-Katalog und App-Symbol mitziehen.
7. **Foto** `RootView.swift` und `Recipe.swift`: sofort mit vorhandenen Mitteln `referenceImages: [letztes vergleichbares Foto]` und `showsLevel`. Bild 03 (letztes Foto als Streifen über dem Kamerabild) braucht eine neue Anordnung im Kern, `PhotoCore/Capture/CaptureView.swift`; vorher mit dem Kern-Strang abstimmen. Vorgabe in allen Hinweisen: Blatt auf der **linken Bildseite**.
8. **Bezahlseite** `Recipe.swift` und `paywallHero` des Kerns: zwei Streifen je 104 mit „Beispiel“. Im Rezept `sampleYearlyPrice: 19.99`, `sampleMonthlyPrice: 3.99` setzen (Bildschirmfotos zeigen heute 29,99 und 4,99). Abbuchungsdatum und Gratis-Tage aus StoreKit.
9. **Einstieg** `Recipe.swift` (Frage `welcome`): zwei Beispielfotos statt Symbol und Punkten.
10. **Tagebuch** `Views/DiaryView.swift`: sieben Spalten auf Weiß, je Eintrag ein glatter Punkt (36), Farbe je Getränk, dieselbe Farbe als 12-pt-Punkt vor dem Namen. Ab vier an einem Tag kleiner. Darunter sechs Zeilen mit Plus (44), Tipp auf die Zahl nimmt zurück. Aufhellung zieht nach „Ich“, Tipps mit Anlass stehen unter den Zeilen.
11. **Ich** `Views/ProfileScreen.swift`: neuester Streifen 206 als Kopf, Zeilen 52. Abzeichen, Fragebogen und Angaben auf einer Unterseite. Kündigen unter „Premium“.
12. **Beispieldaten** `RootView.swift`: Reihe nach `daten.md`, Methode `dentistHome`, echte Fotos statt `DemoArt` (siehe MEISTER.md).

## Neue Texte (de / en)
| Stelle | Deutsch | Englisch |
|---|---|---|
| Heute | als am %@ | than on %@ |
| Heute | Foto mit Blatt machen | Take photo with paper |
| Heute, ein Foto | Dein Anfang ist gemacht | You have your starting point |
| Erster Tag | Alles, was du brauchst: ein weißes Blatt | All you need: a sheet of white paper |
| Einstieg | Wirklich heller oder nur Licht? | Really brighter, or just the light? |
| Einstieg | Dieselben Zähne, zwei Fotos. Das weiße Blatt verrät, wann das Licht täuscht. | Same teeth, two photos. The white paper shows when the light is misleading. |
| Einstieg | Zahnfarbe geschätzt, nicht gemessen. | Tooth shade is estimated, not measured. |
| Foto | Wie letztes Mal | Like last time |
| Foto | Blatt an die Wange, breit lächeln | Paper to your cheek, big smile |
| Ergebnis | Seit %@ höchstens 1 Stufe | At most 1 step since %@ |
| Ergebnis | So wenig kann allein am Licht liegen. | That little can come from the light alone. |
| Ergebnis | Aus einem Handyfoto geschätzt, keine Diagnose | Estimated from a phone photo, not a diagnosis |
| Lampe | Das Licht täuscht | The light is misleading |
| Lampe | Auf dem Blatt siehst du es: gelb statt weiß. | You can see it on the paper: yellow, not white. |
| Lampe | Dieses Foto zählt nicht mit | This photo does not count |
| Lampe | Trotzdem sichern / Morgen am Fenster erinnern | Save anyway / Remind me tomorrow by the window |
| Verlauf | %d von %d Fotos zählen | %d of %d photos count |
| Verlauf | Am %@ war das Blatt nicht weiß. | On %@ the paper was not white. |
| Verlauf | zählt nicht | not counted |
| Verlauf | Stufe 1 ist am hellsten, 16 am dunkelsten. | Step 1 is the lightest, 16 the darkest. |
| Bezahlseite | Jede Woche vergleichen | Compare every week |
| Bezahlseite | 3 Stufen heller, nicht nur Licht | 3 steps brighter, not just the light |
| Bezahlseite | Mit Premium wertest du beliebig viele Fotos aus. 3 Fotos sind gratis, der Verlauf bleibt immer frei. | Premium lets you check as many photos as you like. 3 photos are free, and your history always stays free. |
| Tagebuch | Was in 7 Tagen Farbe hinterlassen kann | What can leave colour in 7 days |
