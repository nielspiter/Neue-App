# Linie „nur Apple, iPad/Mac über iCloud“ für GainPlate (GP-0169, D315)

- Stand: 7.12.2026, Konto 1 Dauerlauf GainPlate. Grundlage: `claude/project-thread-rszyxa` bei `a7702c3d`; Stellen relativ zu
  `Apps/GainPlate/`. Aus dem Quelltext gelesen, kein Gerät, kein Mac.
- **Nur Bericht. Gebaut wird erst mit Niels' Ja**, weil iCloud die Regel „Nutzerdaten nur lokal“ ändert. Bis dahin hält der
  neue Wächter-Test `Z2Gp0169LocalOnlyGuardTests` die geltende Linie fest (keine iCloud-Berechtigung, kein iCloud-Abgleich).

## Kurz für Niels

1. **Heute gleicht GainPlate nichts über iCloud ab.** Es gibt keine iCloud-Berechtigung (`Config/GainPlate.entitlements`: nur
   Apple Health und die App-Gruppe für Widgets/Uhr) und keinen Abgleich im Code. Ehrlich dazu: Ist die iCloud- oder
   Computer-Sicherung des iPhones an, sind die App-Daten darin wie bei jeder App enthalten (so steht es schon im Hilfe-Artikel
   „Fotos und Datenschutz“, `ns.help3.photoPrivacy.body`). Das ist eine Sicherung des ganzen iPhones, kein Abgleich mit iPad oder Mac.
2. **In die iCloud dürften:** eigene Einträge, eigene Gerichte und Lebensmittel, Ziele und Einstellungen, Merkliste, selbst
   eingetragenes Gewicht. **Nie in die iCloud:** alles, was aus Apple Health kommt (Apple-Regel 5.1.3). Das ist heute im
   selben Speicher gemischt und müsste zuerst getrennt werden. Das ist der größte Teil der Arbeit.
3. **iPad:** vorbereitet, aber aus. Die neuen Seiten (Heute, Fortschritt, Profil) haben noch keine iPad-Breite, und Kamera,
   Fragebogen, Bezahlseite und Menüleiste liegen im gemeinsamen Kern, den eine App nicht ändern darf.
4. **Mac:** über „iPhone-/iPad-App auf dem Mac“ ohne eigenen Bau möglich, aber ohne Kamera und ohne Apple Health. Für eine
   Foto-App ist das nur ein Nebenweg.
5. **Ohne Bauen schon da:** Die Sicherung als Datei (`Sources/Views/BackupViews.swift:71`, Teilen-Knopf) kann der Nutzer
   selbst in „iCloud Drive“ ablegen und auf einem anderen Gerät wieder einlesen. Das ist kein Abgleich, aber ein ehrlicher Umzug.

## 1. Was heute wo liegt

| Daten | Ort im Code | Herkunft | iCloud erlaubt? |
|---|---|---|---|
| Mahlzeiten (`Meal`) mit Foto-Vorschau | `Sources/Models.swift:7`, Foto `:17` (`externalStorage`) | eigene Einträge | **ja** (Fotos groß: eigener Schalter) |
| Tagessummen aus Apple Health (`Meal` mit Kennung in `plateID`) | `Sources/HealthImport.swift:33`, `:261` | **Apple Health** | **nie** |
| Gewicht (`WeightEntry`) | `Sources/Models.swift:246`; `source = "health"` bei Übernahme `Sources/HealthSync.swift:295` | eigen **oder Apple Health** | nur eigene |
| Körperfett (`BodyFatEntry`) | `Sources/BodyData.swift`; `source: "health"` `Sources/HealthSync.swift:310` | eigen **oder Apple Health** | nur eigene |
| Training (`ExerciseEntry`) | `Sources/Exercise.swift`; Übernahme `Sources/HealthImport.swift:234` (`healthID`) | eigen **oder Apple Health** | nur eigene |
| Körpermaße, Zyklustage (`BodyMeasure`, `CycleDay`) | `Sources/BodyData.swift` | eigene Einträge | ja, aber heikel (Zyklus): nur mit eigenem Hinweis |
| Fortschrittsfotos (`ProgressPhoto`) | `Sources/ProgressPhotos.swift` | eigene Fotos | ja, nur mit eigenem Schalter (die Seite `Sources/Z2PhotoPrivacy.swift` „wo die Fotos liegen“ müsste dann neu formuliert werden) |
| Eigene Gerichte, Lebensmittel, Merkliste, Produkt-Korrekturen, Plan-Mahlzeiten | `OwnDish`, `OwnFood`, `FavoriteMeal`, `ProductCorrection`, `PlannedMeal`, `ReplacedMeal` | eigene Einträge | ja |
| Plan und Ziele | `Sources/Plan.swift:247` (Schlüssel `gain.plan`, Geräte-Einstellungen) | Fragebogen, eigene Werte | ja |
| Einstellungen (Erinnerungen, Einheiten, Schutz-Merker) | Geräte-Einstellungen | eigene Wahl | ja; Schutz-Merker zuerst prüfen (darf nie auf einem Gerät fehlen, auf dem anderen gelten) |
| Werte aus Apple Health, die nur angezeigt werden (Schritte, Verbrannt) | `Sources/Z2Activity.swift`, `Sources/HealthSync.swift:187` | **Apple Health** | **nie** (werden heute nicht gespeichert, nur gelesen) |

Alle 13 Speicher-Arten stehen in `Sources/Backup.swift:15` (`modelTypes`). Gute Nachricht für einen späteren Bau: Alle Felder
haben schon Startwerte, es gibt keine „eindeutig“-Felder und keine Verknüpfungen (`@Attribute(.unique)`, `@Relationship`
kommen nicht vor). Das ist genau, was Apples iCloud-Abgleich für SwiftData verlangt.

## 2. Was vor iCloud getrennt werden muss

Apple-Regel 5.1.3 (ii): Daten aus Apple Health dürfen nicht in die iCloud. Heute stehen übernommene Health-Werte in denselben
Speicher-Arten wie eigene Einträge, nur ein Feld (`source`, `healthID`, `plateID`) unterscheidet sie. Der iCloud-Abgleich
arbeitet aber je Art, nicht je Eintrag. Zwei Wege:

- **Weg A (empfohlen): Health-Werte gar nicht mehr speichern, sondern bei Bedarf frisch aus Health lesen.** Für Schritte und
  Verbrannt ist das schon so. Für Gewicht, Körperfett, Training und Tagessummen müssten Anzeige und Rechnung lesen statt
  speichern. Vorteil: ein Speicher, eine Regel. Nachteil: Werte fehlen, wenn Health gesperrt ist.
- **Weg B: zweiter, rein lokaler Speicher** nur für übernommene Health-Werte (eigene Arten wie „Gewicht aus Health“), der
  nie abgeglichen wird. Vorteil: Verhalten bleibt gleich. Nachteil: doppelte Arten, mehr Tests.

Außerdem: „Alles löschen“ (`Sources/Backup.swift:23`) müsste auch die iCloud-Kopie löschen und das ehrlich sagen; Datenkarte
im Profil, `APP.md` (Datenblatt), Datenschutzerklärung und Angaben im App Store ändern sich („Daten liegen auf dem iPhone
und, wenn eingeschaltet, in deiner iCloud“).

## 3. iPad

- Heute aus: `project.yml:94` `TARGETED_DEVICE_FAMILY: "1"`; Kommentar `:92-93`: iPad bleibt aus, bis Kamera, Fragebogen,
  Bezahlseite und Menüleiste im **Kern** auf dem iPad passen. Das ist Kern-Arbeit, kein GainPlate-Paket.
- Die alte Oberfläche hat schon eine lesbare Spalte (Paket P7, z. B. `Sources/Views/TodayView.swift`,
  `Sources/Views/ProgressScreen.swift:45`). **Die neuen Seiten der Stufe 2 noch nicht:** `NewTodayView`, `NewProgressView`,
  `NewProfileView` und die Z2-Blätter nutzen keine iPad-Breite (nur `PlanRevealView` und `MealResultView` tun es). Auf dem
  iPad würden Karten über die ganze Breite laufen.
- Vorschlag: Heute auf dem iPad zweispaltig (links Tagesziel und Makros, rechts Einträge), Fortschritt als Raster mit zwei
  Karten nebeneinander, Profil als Liste mit Detail rechts. Kein vergrößertes iPhone-Bild.

## 4. Mac

- „iPhone- und iPad-Apps auf Macs mit Apple-Chip“ geht ohne eigenen Bau; im App Store ist es ein Häkchen.
- Einschränkungen: keine Kamera hinten (Foto nur aus der Mediathek), **kein Apple Health** (`HKHealthStore.isHealthDataAvailable`
  ist dort falsch, die App fällt sauber zurück: `Sources/HealthSync.swift:104`), kein Strichcode-Scanner, keine Uhr, Widgets
  nur eingeschränkt. Ohne iCloud wären die Daten auf dem Mac getrennt vom iPhone.
- Empfehlung: Mac erst nach iCloud und iPad; bis dahin im App Store für den Mac abschalten, damit niemand eine halbe App bekommt.

## 5. Aufwand (geschätzt, Agentenarbeit, ohne Gewähr)

| Schritt | Inhalt | Größe |
|---|---|---|
| 0 | Niels entscheidet: iCloud ja/nein, ab Werk aus (nur nach eigener Wahl) | Entscheidung |
| 1 | Health-Werte trennen (Weg A oder B), mit Tests | groß (3–5 Pakete) |
| 2 | iCloud-Abgleich für die eigenen Arten, Schalter im Profil (ab Werk aus), Fotos extra | mittel (2–3 Pakete) |
| 3 | Plan, Ziele, Einstellungen über iCloud-Einstellungen; Schutz-Merker zuerst | klein (1 Paket) |
| 4 | „Alles löschen“, Datenkarte, `APP.md`, Datenschutz, App-Store-Angaben, DE/EN | mittel (2 Pakete) |
| 5 | iPad-Ansicht der neuen Seiten (App) | mittel (2–3 Pakete) |
| 6 | iPad im Kern (Kamera, Fragebogen, Bezahlseite, Menüleiste) | groß, Kern-Strang |
| 7 | Mac-Häkchen, Prüfung ohne Kamera und Health | klein |

Prüfen ist hier teurer als bei anderen Paketen: iCloud-Abgleich lässt sich in der CI nicht echt testen (kein iCloud-Konto im
Simulator der CI). Es braucht einen Lauf auf zwei echten Geräten mit demselben Apple-Account.

## Was dieser Bericht nicht tut

- Nichts gebaut, keine Berechtigung angelegt, Kern, Bezahlseite und `Estimate.swift` unberührt.
- Keine Aussage über Kosten: iCloud des Nutzers kostet den Entwickler nichts, der Speicher zählt beim Nutzer.
