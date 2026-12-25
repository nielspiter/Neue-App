# Bauplan, nach Wirkung sortiert
Pfade unter `Apps/Entdeckerfuchs/`. Maße in pt bei 393 × 852. Umrisse fertig als SVG in `quelle/fuchs.js`, `FoxArt.path` liest dieselben Befehle. Achtung: Es kennt nur M, L, C, Z; Q, H, V vorher in C und L umschreiben.

1. **`Sources/Views/FoxView.swift`**: `FoxPose { stand, stretch(length), sniff, back, curl }`, dazu `look: CGPoint`, `ears: (Double, Double)`. Kopf einmal, in allen Haltungen verwendet. Weißer Schnittrand weg. Schatten `#D24A12` 45 bis 55 %, Schwanzspitze `#F3F6FC` mit Schattenkante `#CBD5EA`. App-Symbol bleibt.
2. **`Sources/Scenes.swift`**: `Meadow` und `ThemeScene` ersetzen durch `Burrow`: Graslinie, Erde, `Shape` für Kammer (`kammer()` in `quelle/lib.js`) und Gang. Verschmelzen mit `Canvas` + `.blur(7)` + `.alphaThreshold`. Innenschatten x 3, y 8, weich 2. Oben an der Graslinie abschneiden.
3. **`Sources/Views/HomeView.swift`**: Aufgabe links 40/44 bei y 106, „Vorlesen“ als Kapsel 44 hoch, Sprechblase weg. Fuchs `stretch` Mitte x 243, Eingang y 336, Füße y 638, Kammer 357 × 192 bei y 452. Zwei neueste Funde davor. Knopf y 668. Erfüllt: der Fund liegt links neben dem Eingang, Text `home.mission.done`. Leer: Kammer mit „Hier ist noch Platz.“ Schloss mit Wort „Eltern“ (`PageHeader` in `RootView.swift`).
   Wartende Fotos (`home.waiting`): zweiter Knopf unter „Foto machen“, Kammer rückt 60 hoch.
4. **`Sources/Views/AlbumView.swift`**: `StickerPage` und `EmptyThemes` werden Kammern. Drei oder mehr Funde = volle Breite 369, sonst zwei nebeneinander je 177. Titel mittig 19 heavy, Name darunter 16. Volle Themen zuerst, dann leere. Ab vier Funden wächst die Kammer um eine Reihe. Der Fuchs schläft in der ersten leeren Kammer, sonst sitzt er neben dem neuesten Fund. Monatsaufgabe zieht zu „Abzeichen“, dort Haken statt Pfoten.
5. **`Sources/Views/FindResultView.swift`**: kein Foto mehr oben, sondern der ausgeschnittene Fund 240 breit mit Fuchs `sniff` 228 auf der Wiese (Graslinie y 322). Kammer y 366 bis 724: Sicherheit, Name 40, Schutzsatz, zwei Sätze, „Vorlesen“ und „Das stimmt nicht“, KI-Satz. `certainty`-Pfoten weg. Bis der Ausschnitt fertig ist oder wenn Eltern Bilder ausgeschaltet haben: runder Ausschnitt mit gleichem Rand. Im Test-Betrieb bleibt der Hinweis „Beispiel“ Pflicht. Bei „Nur geraten“ steht statt des Textes die Frage mit „Ja“ und „Nein“.
6. **`Sources/Views/DiscoverFlow.swift`, `ThinkingView`**: Foto randlos bis y 616, Fuchs `back` 240 breit auf der Graslinie, Satz 34/39, „Abbrechen“ als Kapsel. `intro` und Meldungen: gleiche Kammer, Fuchs `stand`.
7. **`Sources/Views/FamilyPlanView.swift`**: oben Wiese mit Fuchs und zwei Funden „mit Abo auch diese“, darunter Kammer mit drei Funden „3 am Tag gratis“. Preise als zwei Zeilen in einer Kammer, Monatspreis aus `yearly.price / 12` in der Währung von Apple. Direkt über dem Knopf: Abbuchung, Verlängerung, Kündigung, Erinnerung. „gratis testen“ nur, wenn `trialDays > 0`; sonst Knopf mit Preis. Bei „Monatlich“ nennt der Text den Monatspreis. „Beispielpreise“ in Bildschirmfotos bleibt.
8. **`Sources/Views/ParentsView.swift`**: Liste durch zwei Kammern ersetzen. Oben Funde der Woche und Gesprächsidee, unten Zeilen 52 hoch. „KI und Datenschutz“, „Familien-Abo“, „Sprache“ öffnen eigene Unterseiten mit den heutigen Texten. Unter dem Falz: Lieblingsthemen, Quiz richtig, Tagesaufgaben, Bilder im Bau, Einrichtung neu starten, Hilfe, Bedingungen, Alle Daten löschen. Nichts davon entfällt.
9. **Größte Schrift**: `HomeView` rollt, Knopf und Leiste bleiben stehen, „Eltern“ steht am Ende der Seite. Bau: eine Kammer je Zeile, Fund 96, Name daneben zweizeilig. Ergebnis und Bezahlseite: Szene auf 150 kürzen, alles rollt, nur der Knopf bleibt stehen.
10. **`Sources/Views/QuizView.swift`**: Fund in der Kammer, Fuchs `back` davor, drei Antworten 58 hoch. Richtig: Haken und Fuchs `stretch`. Farbfragen wie bisher. **Schlafen** (`RootView`, `RefusalView`): Fuchs `curl` 250 in der Kammer, immer dunkel.
11. **`Sources/Views/RootView.swift`, `FoxTabBar`**: zweites Ziel heißt „Bau“, Zeichen Hügel mit Eingang.

## Texte (`Resources/*.lproj/Localizable.strings`, danach in alle acht Sprachen und `scripts/check_strings.py`)
| Schlüssel | de | en |
|---|---|---|
| tab.album | Bau | Den |
| album.title (neu) | Dein Bau | Your den |
| album.mode.stickers | Kammern | Rooms |
| home.go | Foto machen | Take a photo |
| home.go.short (neu) | Foto | Photo |
| home.recent (neu) | Zuletzt gefunden | Found lately |
| home.empty (neu) | Hier ist noch Platz. | There is room here. |
| result.save | Ab in den Bau | Off to the den |
| result.saved | Liegt im Bau! | It is in the den! |
| result.done | Zum Bau | To the den |
| result.lead.sure (neu) | Sicher %@ | Definitely %@ |
| result.lead.fairly_sure (neu) | Ziemlich sicher %@ | Quite sure: %@ |
| result.lead.guess (neu) | Nur geraten: %@ | Just a guess: %@ |
| q.welcome.sub | Fotografiert etwas. Ich erkläre es und trage es in meinen Bau. | Take a photo of something. I explain it and carry it to my den. |
| q.welcome.b3 | Keine Werbung, kein Konto | No ads, no account |
| q.welcome.next (neu) | Weiter mit Eltern | Continue with a parent |
| sleep.title | Der Fuchs schläft | The fox is asleep |
| sleep.body | Heute hat er schon %d Fotos angeschaut. Morgen ist er wieder wach! Bau und Quiz gehen immer. | He has looked at %d photos today. Tomorrow he will be awake again! Den and quiz always work. |
| parents.week.count (neu) | %d Funde in 7 Tagen | %d finds in 7 days |
| paywall.headline | Alle Funde dürfen mit in den Bau | Every find may come to the den |
| paywall.outside (neu) | mit Abo auch diese | with the plan, these too |
| paywall.inside (neu) | %d am Tag gratis | %d a day free |
| paywall.permonth (neu) | %@ im Monat | %@ a month |
| paywall.l3 | Bau, Quiz und Vorlesen bleiben immer gratis. | Den, quiz and reading aloud always stay free. |

- `result.lead.*`: `%@` ist der Artikel aus `display_name` („ein“). Fehlt er in einer Sprache, nur die Sicherheit zeigen.
- Alle übrigen Texte mit „Album“ oder „kleben“ (Quiz, Abzeichen, Löschen, Zustimmung, Erinnerung, Entdecker-Buch) mit umstellen, sonst heißt dieselbe Sache zweimal anders. In der Zustimmung ändert sich nur dieses Wort.
