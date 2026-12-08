# Kaskade der neuen Oberfläche (GP-0168, D314)

- Stand: 7.12.2026, Konto 1 Dauerlauf GainPlate. Grundlage: Zweig `claude/project-thread-rszyxa` bei `a7702c3d`; alle Stellen
  relativ zu `Apps/GainPlate/Sources/`. Aus dem Quelltext gelesen, nicht am iPhone angesehen (kein Mac).
- Auftrag: Liste aller Funktionen der neuen Oberfläche (Stufe 2) mit **immer sichtbar / erst wenn gebraucht / nur im Profil**
  und ein Vorschlag. **Nichts wird entfernt** und nichts umgeschaltet; die Liste steht zusätzlich prüfbar in
  `Z2Cascade.swift` (Test `Z2Gp0168CascadeTests`).
- Ziel (Wunsch Niels, wie Cal AI): Heute zeigt als Inhalt nur **Tagesziel, Makros, Einträge und das Plus**. Seltene Funktionen
  (Wasser, Rezepte, PDF, Export, Widgets, Fasten) erscheinen erst bei Bedarf.

## Ergebnis in drei Sätzen

1. **Heute ist schon fast so schlank wie gewünscht:** Ohne Antippen stehen dort nur Kopf (Datum, Serie, Wochenleiste),
   Kalorien-Karte mit Ring, die drei Makro-Kacheln, die Eintragsliste und das Plus. Alles andere erscheint nur bei Bedarf
   (Wischen, Antippen, laufende Auswertung, leerer Tag, Schutz-Hinweis) oder steht im Profil.
2. **Von den sechs seltenen Funktionen steht keine dauerhaft auf Heute.** Wasser nur als dritte Wischseite und nur, wenn
   „Wasser erfassen“ an ist (`Views/NewTodayPages.swift:216`); PDF, Export und Widgets nur im Profil; Rezepte (Eigene Mahlzeit)
   nur im Plus-Blatt bzw. in der Suche.
3. **Drei kleine Vorschläge** bleiben (unten), davon ein echter Befund: „Nichts gegessen / Fastentag“ hat in der neuen
   Oberfläche keinen sichtbaren Weg.

## Liste

Stufen: **immer** = ohne Antippen sichtbar · **bei Bedarf** = erscheint von selbst, wenn es etwas zu tun gibt, oder eine Ebene
tiefer (Wischen, Antippen, Plus-Blatt, eigener Reiter) · **Profil** = nur über das Profil.

### Heute

| Funktion | Stelle | Jetzt | Vorschlag |
|---|---|---|---|
| Kopf: Datum | `Views/NewTodayView.swift` (`header`) | immer (Kopf) | immer (Kopf) |
| Kopf: Serie (Blatt-Zähler, nie im Schutzfall) | `Views/NewTodayView.swift:267`, `Z2Streak.swift` | immer (Kopf) | immer (Kopf, wie Vorbild) |
| Kopf: Wochenleiste mit Tagesring | `Views/NewTodayView.swift:63`, `Z2WeekRings.swift` | immer (Kopf) | immer (Kopf, wie Vorbild) |
| **Tagesziel** (Kalorien-Karte, Ring, übrig/gegessen) | `Views/NewTodayView.swift:73` (`kcalCard`) | immer | immer |
| **Makros** (Eiweiß, KH, Fett) | `Views/NewTodayView.swift:74` (`macroTiles`) | immer | immer |
| **Einträge** (nach Mahlzeit gruppiert, Wischen: Löschen/Bearbeiten) | `Views/NewTodayView.swift:150-156`, `Z2MealGroups.swift:13`, `Z2TodaySwipe.swift` | immer | immer |
| **Plus** (Mittelknopf) | `Views/RootView.swift` (`onScan`) | immer | immer |
| Schutz-Hinweis | `Views/NewTodayView.swift:66` (`SafetyNoticeCard`) | bei Bedarf | bei Bedarf |
| Ballaststoffe, Zucker, Natrium (Ringe) | `Views/NewTodayPages.swift` (Seite 2), `Z2MicroRings.swift` | bei Bedarf (Wischen) | bei Bedarf |
| Wasser | `Views/NewTodayPages.swift:216`, `Z2WaterSheet.swift` | bei Bedarf (Seite 3, nur mit „Wasser erfassen“) | bei Bedarf |
| Schritte, Verbrannt (Apple Health) | `Z2Activity.swift:44` | bei Bedarf (Seite 3, nur mit Health) | bei Bedarf |
| Laufende/fehlgeschlagene Foto-Auswertung | `Views/NewTodayView.swift:117-122` | bei Bedarf | bei Bedarf |
| Hinweis „Auswertung lag zu lange“ | `Views/NewTodayView.swift:86` | bei Bedarf | bei Bedarf |
| Training des Tages | `Views/NewTodayView.swift:124` | bei Bedarf (nur mit Eintrag) | bei Bedarf |
| Leerer Tag: „Erste Mahlzeit eintragen“ | `Views/NewTodayView.swift:143` | bei Bedarf | bei Bedarf |
| Rückgängig-Leiste | `UndoBar.swift` | bei Bedarf | bei Bedarf |
| Tagesübersicht mit Haken (Kalorien-Karte antippen) | `Views/NewDaySheet.swift` | bei Bedarf | bei Bedarf |
| Eintrag-Detail (Ändern, Kopieren, Teilen, Merken; Gesundheitswert mit GP-0185 ausgebaut) | `Z2EntryDetail.swift`, `Views/DiaryView.swift:1018` | bei Bedarf | bei Bedarf |
| Ideen „Was noch passt“ (nur heute, nur bei offener Lücke) | `Views/NewTodayIdeasCard.swift:36`, `TodayIdeasSources.swift:87` | bei Bedarf | bei Bedarf |
| Zeile „Wieder einschalten“ bei pausierten Ideen | `TodayIdeasSources.swift:91` | **immer** (jeden Tag, solange pausiert) | **Profil** (Vorschlag 1) |
| Leere Mahlzeit-Kopfzeilen (z. B. „Abend“ ohne Eintrag, mit kleinem Plus) | `Z2MealGroups.swift:13` (GP-0125) | **immer** | **bei Bedarf** (Vorschlag 2) |

### Plus-Blatt (eine Ebene tiefer)

Foto, Strichcode, Suchen, Gemerkt, Schnell (`Z2QuickEntry.swift`) (`Z2PlusSheet.swift`) und
**Rezepte** (Eigene Mahlzeit erstellen, aus der Suche: `Views/OwnDishViews.swift`): alle **bei Bedarf**, Vorschlag unverändert.

### Fortschritt (eigener Reiter)

Gewichtskurve, Wochen-Balken, BMI, Fortschrittsfotos, Wochenrückblick, Wochen-Abgleich (`Views/NewProgressView.swift:54-79`):
**bei Bedarf** (eigener Reiter, einzelne Karten nur mit Daten), Vorschlag unverändert.

### Profil

Ziele, Erinnerungen, Apple Health, Einheiten, Sprache, Erscheinungsbild, **Widgets** (`Views/NewProfileView.swift:63`),
Live-Aktivität, **PDF-Bericht** (`Views/NewProfileView.swift:416`), **Export** und Sicherung, eigene Lebensmittel,
Gewichtsverlauf, „Was die Farben bedeuten“, „So rechnet GainPlate“, Hilfe: alle **nur im Profil**, Vorschlag unverändert.

## Vorschläge (nichts davon ist gebaut)

1. **Pausierte Ideen nicht täglich auf Heute erinnern.** Heute steht bei pausierten Ideen jeden Tag eine ruhige Zeile
   „Wieder einschalten“ unter der Liste (`TodayIdeasSources.swift:91`). Vorschlag: die Zeile weglassen und das Einschalten
   im Profil anbieten. Die Funktion bleibt, sie wandert nur eine Ebene tiefer.
2. **Leere Mahlzeit-Kopfzeilen nur bei Bedarf.** Seit GP-0125 stehen alle vier Mahlzeiten als Kopfzeile da, auch ohne Eintrag.
   Vorschlag: leere Kopfzeilen erst zeigen, wenn die Mahlzeit nach Uhrzeit dran ist (z. B. „Abend“ ab 17 Uhr), vorher
   reicht das Plus. Das kleine Plus je Mahlzeit bleibt in der gefüllten Kopfzeile. Vorher Bildpaar ansehen (Mac oder CI-Fotolauf).
3. **Befund: „Nichts gegessen / Fastentag“ ohne Weg in der neuen Oberfläche.** Die Funktion steht im Bereich Tagebuch
   (`RouteMap.swift:303`, `Views/BookingViews.swift:303` `DayStatusSheet`; Aufrufe nur aus `DiaryView`, `DiaryParts` und der
   Einstellungsseite `AppDataScreen.swift:341`). Der Tagebuch-Reiter ist in der neuen Oberfläche abgeschaltet
   (`NewSurface.swift:38`). Vorschlag: **bei Bedarf** in der Tagesübersicht eines vergangenen Tages ohne Einträge anbieten
   („Nichts gegessen“), nie im Schutzfall (die Regel `DayStatusRules.nothingCheck` kennt den Schutzfall schon). Ob der
   Weg über die Einstellungsseite in der neuen Oberfläche erreichbar ist, ist am iPhone zu prüfen.

## Was absichtlich nicht vorgeschlagen wird

- Wochenleiste und Serie bleiben als Kopf: Das Vorbild zeigt beides oben; das Zwischenziel „Cal AI zu 100 %“ geht vor.
- Keine Funktion wird entfernt oder umbenannt; Stufe 1 bleibt unberührt.
- Keine Zahlen für den Schutzfall: Alle Schutz-Regeln (`ProtectionGate`) bleiben, wie sie sind.

## Prüfung

- `Z2Gp0168CascadeTests`: eindeutige Kennungen; genau drei Stufen (keine Stufe „weg“); nach dem Vorschlag ist der Inhalt
  von Heute genau Tagesziel, Makros, Einträge, Plus; die sechs seltenen Funktionen sind nie „immer“; die drei Vorschläge
  stimmen mit diesem Bericht überein.

## Nachtrag 8.12.2026 (GP-0186, GainPlate · Masterplan Nr. 1)

Seit dieser Liste umgesetzt und in `Z2Cascade.swift` nachgeführt:

- Vorschlag 3 umgesetzt (GP-0172): „Erfassungsstand“ mit „nichts gegessen“ an vergangenen Tagen auf Heute, **bei Bedarf**.
- Plus-Blatt nur Mahlzeiten (GP-0180, E13): Training und Gewicht stehen auf **Fortschritt** (Karten Bewegung und Gewicht).
- Kalender Woche, Monat, Jahr über den Knopf im Kopf von Heute (GP-0181, E11), **bei Bedarf**; Wochenleiste wischbar.
- Serie abschaltbar (GP-0175), Schalter im Serien-Blatt und unter „Heute anpassen“ (**Profil**).
- Kacheln auf Heute ohne Natrium (GP-0179, E12); Tageswertung aus (GP-0177, E10); verbrannte Kalorien nicht aufs Ziel (GP-0178, E10).
- Fortschritt: Körperwerte (GP-0171) und weitere Auswertungen (GP-0173), beide **bei Bedarf**.

Offen bleiben die Vorschläge 1 (Zeile „Wieder einschalten“ ins Profil) und 2 (leere Mahlzeit-Kopfzeilen nur bei Bedarf); sie hängen
an den Kachel-Varianten (Frage F7 im Fragebogen).
