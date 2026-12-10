# Scharfschalten GainPlate (Entwurf, ohne Code)

Stand 10.12.2026. Gelesen: Code auf `origin/claude/gp-0341-zunehmen` (788851d8), verglichen mit `700d324a` (heute in
TestFlight), dazu `Apps/GainPlate/APP.md` und `STORE.md`. Nichts geändert. „(unsicher)“ heißt: nicht am Code belegt oder nur
am Gerät prüfbar.

Ziel: Was in TestFlight geprüft ist, soll im App Store ab Werk gelten, ohne Seite „Vorschau“, ohne Testkarte und ohne
dass alte Testeinstellungen auf Geräten weiterwirken.

## 0. Das Wichtigste vorab

1. **Im App Store gilt heute die alte Oberfläche.** `NewSurface.released = false`, und `NewSurface.testDefault` ist nur bei
   TestFlight-Beleg („sandboxReceipt“) an. `SurfaceStyle.stage2Default` hängt am selben Wert. Ein App-Store-Käufer sähe also
   Fassung 1 mit Tagebuch-Reiter, ohne Stufe 2, ohne Bilanz, ohne Sollbereich, ohne alles aus `Z2*`. Die Grundlebensmittel
   wären ebenfalls aus (`BasicFoods.isEnabled = sourceVerified || NewSurface.testDefault`, `sourceVerified = false`).
   Wenn man nur `TestFeatures.inThisBuild` umstellt, reicht das **nicht**.
2. **Gespeicherte Testwerte wirken weiter.** Alle `gp.*`-Schalter und `surfaceStage2` werden aus den UserDefaults gelesen,
   auch wenn die Vorschau-Seite schon fehlt. Wer in TestFlight z. B. „Hafer und Tanne“ gewählt hat, behält das, findet aber
   keinen Schalter mehr zum Zurückstellen. Dafür braucht es eine einmalige Aufräum-Regel (Abschnitt 3).
3. **Werkswert steht an mehreren Stellen.** Viele Ansichten lesen den Schlüssel direkt mit `@AppStorage(…) = false`
   (z. B. `resultHead` in `MealResultView` und `NewMealSummaryHeader`, `fewerRings` in `NewTodayView` und `Z2MicroRings`,
   `measureStrips` in `NewProgressView`, `entrySheet` in `Z2PlusSheet`, `home`/`weekStyle` in `NewTodayView`,
   Profil-Varianten in `NewProfileView`). Wenn man nur die Lesefunktion in `Z2PreviewFlags` ändert, reicht das nicht.
   Vorschlag: Für die Abgabe wird jede gewählte Fassung eine **feste Konstante**. Sie liest keinen gespeicherten Wert mehr, und
   die Ansichten fragen nur noch diese Konstante.
4. **Sollbereich-Daten sind weder in der Sicherung noch in „Alle Daten löschen“.** Die Sicherung nimmt nur Schlüssel mit
   `gain.` (`BackupSettings.prefix`). Die Löschliste in `AppDataScreen` enthält kein `gp.*`. Betroffen:
   `gp.range.<ziel>.lower/upper` (eigene Grenzen), `gp.rangeHistory`, `gp.recalcReferenceKg`, `gp.rangeTargetSynced` und
   `gp.rangeIntroSeen`. Wird der Sollbereich ab Werk an, muss das vor der Abgabe gelöst sein (Datenregel: „Alle Daten
   löschen“ muss alles löschen).

## 1. Unterschied TestFlight (`700d324a`) zum Zweig

Gleich in beiden: `TestFeatures`, `NewSurface`, `SurfaceStyle` mit `gp.look`, `Z2TargetRange`, `Z2Recalculate`, `LoseRules`,
Bilanz-Formen A bis F, Profil-Fassungen bis Platz 5, `gp.preview.home`/`meals`/`weightStrip`/`weekBars`.
Nur auf dem Zweig (noch nicht in TestFlight, also auch noch von niemandem am Gerät gesehen): `gp.preview.weekStyle` (Kapseln),
`gp.preview.mealsVariant = rank3`, `gp.preview.measureStrips`, `gp.preview.fewerRings`, `gp.preview.resultHead`,
`gp.preview.entrySheet`, `gp.preview.singleGain`. Diese Punkte brauchen erst einen TestFlight-Build und Niels' Blick, bevor
sie Werkswert werden können.

## 2. Schalter einzeln

### A. Sperren

| Schalter | heute ab Werk | ab Werk (Vorschlag) | alte Wege, die wegfielen | bestehende Daten | Inhaber? |
|---|---|---|---|---|---|
| `TestFeatures.inThisBuild` (`Sources/TestFeatures.swift`) | `true` | **`false` vor jeder Einreichung** (STORE.md „Offen vor dem Einreichen“) | Seite „Vorschau“ (`Z2Preview.isShown`), Testkarte „Fassung 1/Stufe 2“ (`TestSurfaceSwitch`, über `DepthTestLog.isAvailable`), Testmodus Tiefe (`DepthTestLog`) | Gespeicherte Werte bleiben und wirken weiter (siehe 0.2). Testprotokoll Tiefe bleibt gespeichert, wird aber nicht mehr gezeigt | nein (schon beschlossen) |
| `LoseRules.released` (`Sources/GoalModes.swift`) | `false` | **bleibt `false`** | keine; Abnehmen und Definieren bleiben gebaut, aber verborgen (`LoseRules.offered`) | keine | ja, Inhaber-Entscheidung 4.12.: bleibt aus, bis jemand vom Fach es angesehen hat |
| `DepthTestLog.modeKey` `gain.depthTest.mode` | aus | aus (durch die Sperre ohnehin wirkungslos) | – | gespeichert „an“ wirkt nicht mehr (`isRecording` fragt `isAvailable`) | nein |

### B. Neue Oberfläche und Stufe 2 (Grundlage für alles Weitere)

| Schalter | heute ab Werk | ab Werk (Vorschlag) | alte Wege, die wegfielen | bestehende Daten | Inhaber? |
|---|---|---|---|---|---|
| `NewSurface.released` / `NewSurface.testDefault`, Schlüssel `newSurface` (`Sources/NewSurface.swift`) | App Store **aus**, TestFlight an, Tests/DEBUG aus | `released = true` | Fassung 1: `legacyTabs` mit Tagebuch-Reiter, alte Kern-Karten (`SurfaceOrCard`, `surfacePrimaryButton` usw. im `else`-Zweig), `TestSurfaceSwitch` | `released` übergeht jeden gespeicherten `newSurface`-Wert. Wer in TestFlight auf Fassung 1 zurückgeschaltet hat, sieht wieder die neue. Einträge und Plan bleiben gleich | ja (Freigabe P16 laut Code-Kommentar) |
| `SurfaceStyle.stage2Default`, Schlüssel `surfaceStage2` (`Sources/Design/SurfaceStyle.swift`) | wie `testDefault` (App Store **aus**) | **an**, als feste Konstante statt `NewSurface.testDefault`. Kein gespeicherter Wert soll Stufe 2 mehr abschalten können | Stufe 1 (`SurfaceStyle.stage1` als aktive Fassung) und alle `else`-Zweige der rund 40 `Z2*.isOn`-Stellen | Anders als bei `NewSurface` gibt es kein `released`: Ein gespeichertes `surfaceStage2 = false` würde Stufe 2 sonst dauerhaft abschalten, ohne Schalter zum Zurückstellen. Deshalb Konstante oder Schlüssel löschen | ja (zusammen mit `NewSurface`) |
| `Z2ErrorStates.isOn` (Fehlerseiten) | Rückfallwert für Stufe 2 ist **`NewSurface.testDefault`**, nicht `stage2Default` | auf denselben Werkswert wie Stufe 2 umstellen | sonst bleiben die alten Fehlertexte im App Store, obwohl Stufe 2 an ist | keine | nein (Fehlerbehebung) |
| `Z2Pace`, `Z2SavedCards`, `Z2SearchChips` (Rückfall `NewSurface.testDefault`) | wie oben | mit `released = true` wirkungslos, aufräumen | – | keine | nein |
| `BasicFoods.sourceVerified` (`Sources/P2BasicFoods.swift`) | `false`; Liste nur in TestFlight an | **Entscheidung nötig**: entweder die Prüfer-Bedingung erfüllen (USDA-Lauf „Abgleich mit dem Repo“ grün), dann `true`, oder bewusst ohne Grundlebensmittel einreichen | ohne `true` bleibt im App Store nur die Suche bei Open Food Facts | keine (Tabelle liegt in der App) | ja (Prüfer-Bedingung 3.12.) |

### C. Sollbereich und Profil (alle nur wirksam mit B)

| Schalter | heute ab Werk | ab Werk (Vorschlag) | alte Wege, die wegfielen | bestehende Daten | Inhaber? |
|---|---|---|---|---|---|
| `gp.targetRangeOn` (`Z2TargetRange.switchKey`) | aus | an (Niels hat Sollbereich und Recherche-Werte am 9.12. abends bestätigt; der Code-Kommentar sagt noch „bis Niels die Grenzen bestätigt hat“) | Prozentregel 95 %…115 %/105 % auf Heute und im Fortschritt, Bilanz-Karte A–F (`balanceOnlyCard`), Trainingstag-Zuschlag, Wochenbudget und Übertrag aufs Tagesziel (`Program.targets(rangeOn:)`) | **Tagesziel:** Beim ersten Öffnen von „Heute“ setzt `syncTarget` einmal `gp.rangeTargetSynced`. Bei geführten Aufbau-Plänen außerhalb des Bereichs rückt `Z2TargetRange.synced` das `kcalTarget` in die Mitte (Kohlenhydrate folgen, Zielverlauf-Eintrag). Ausgenommen: manuell, gesperrt, Schutzfall. **Neue Pläne:** `GainPlan.make` nimmt dann +10 % des Bedarfs als Überschuss statt 300/375/450 kcal. **Verlauf:** `gp.rangeHistory` ist bis zur ersten Neu-Berechnung leer, alte Tage werden also am heutigen Bereich gemessen. **Übertrag** (`gain.rollover.*`) wirkt nicht mehr, die Einstellung bleibt gespeichert. Vermutlich ändern sich auch angezeigte Ziele vergangener Tage, weil `targets(on:)` jedes Mal neu rechnet (unsicher). **Wochen-Abgleich** bleibt im Bereich (`clampedTarget`) | ja: Sollbereich ab Werk und Umgang mit der einmaligen Ziel-Angleichung |
| `gp.rangePreset` | `research` | `research` (Konstante, keine Oberfläche) | Satz `owner` wird totes Material | keiner gesetzt außer per Startargument | nein (entschieden 9.12.) |
| `gp.rangeNeutralToday` | an | an | Wertung des laufenden Tags | – | nein (Vorschlag Zweitmeinung, ab Werk an; zur Kenntnis) |
| `gp.rangeLowNote` | an | an | – | – | nein |
| `gp.recalcReminder` | aus („nicht entschieden“) | an oder aus nach Wahl; Vorschlag an | – | **Falle:** Ohne `gp.recalcReferenceKg` gilt das Startgewicht. Bestehende Nutzer, die seit dem Start über 3 % zugenommen haben, bekämen die Erinnerung sofort. Bei der Umstellung den Bezug auf die letzte Wiegung setzen oder das bewusst so lassen | ja |
| `gp.profilePlanCard` (`Views/Z2ProfilePlanCard.swift`) | aus | an, wenn Sollbereich an ist (Platz 1 der Zweitmeinung) | Zeile „Ziel und Sollbereich“ allein oben im Profil | keine | ja |
| `gp.profileFlat` | aus; wird auch durch jede Profil-Vorschau ≠ „Bisher“ angeschaltet | zusammen mit `gp.preview.profileVariant` als **eine** Wahl festlegen | gewachsene Reihenfolge `Z2ProfileOrder.groupOrder` | keine | ja |
| `gp.calendarYear` (`Z2CalendarZoom.yearKey`) | aus | aus (Platz 1 beider Entwurfs-Sätze hat kein Jahr) | Jahresansicht bleibt ungenutzt | keine | nein (sonst ja, wenn Niels das Jahr will) |
| Zahlen ohne Schalter, die mit dem Sollbereich wirksam werden | – | – | – | – | ja: `Z2TargetRange.levelSteps` ist laut Code „VORLÄUFIG“, `maxDeficit = 1000` ein „Platzhalter“ |

### D. Aussehen und Bilanz

| Schalter | heute ab Werk | ab Werk (Vorschlag) | alte Wege, die wegfielen | bestehende Daten | Inhaber? |
|---|---|---|---|---|---|
| `gp.look` (`Z2Look`, `SurfaceStyle.swift`) | `standard` | gewählte Fassung als Konstante; ohne Wahl `standard` | nicht gewählte Sätze (`stage2Deep`, `stage2Oat`) und die Sonderwege für `.deepGreen` in `NewProgressView` und `Z2WeightHistoryView` | gespeicherter Wert würde sonst weiterwirken | ja |
| `gp.balanceVariant` (`Z2Balance.Variant` a–f) | `a` | gewählte Form; wirkt **nur ohne Sollbereich** (mit Sollbereich zeigt Heute immer `Z2RangeCard`) | übrige Formen | wie oben | ja, nur falls der Sollbereich aus bleibt |
| `gp.balanceHidesExtras` | an | an | Wisch-Seiten mit Wasser und weiteren Nährwerten auf Heute | – | nein. Unsicher, ob es dafür eine Oberfläche gibt; in der Vorschau-Seite steht er nicht |

### E. `gp.preview.*` (`Sources/Z2PreviewFlags.swift`), alle ab Werk „aus“ bzw. „Bisher“

STORE.md, Stand 10.12.: „noch keine Wahl getroffen“. Mein Vorschlag ist überall „Bisher“, bis Niels wählt. Jede Wahl wird
eine Konstante, die gespeicherten Schlüssel werden gelöscht.

| Schalter | heute ab Werk | ab Werk (Vorschlag) | alte Wege, die wegfielen | bestehende Daten | Inhaber? |
|---|---|---|---|---|---|
| `gp.preview.home` | aus | nach Wahl | Kapsel „Noch x“ und „Sollbereich ändern“ an der Karte. Wirkt nur mit Sollbereich | keine | ja |
| `gp.preview.meals` (alt) + `gp.preview.mealsVariant` (standard/rank1/rank2/rank3) | standard | eine Fassung; den alten Schlüssel `meals` streichen (wird heute als rank1 gelesen) | nicht gewählte Mahlzeiten-Fassungen in `Z2MealsTabView`. rank3 nur auf dem Zweig | keine | ja |
| `gp.preview.profileGroups` (alt) + `gp.preview.profileVariant` (standard, rank1–rank5) | standard | eine Fassung, zusammen mit `gp.profileFlat` | übrige Reihenfolgen und Gruppentitel (`Z2ProfileFlat.order`, `rank2Order` …) | keine | ja |
| `gp.preview.weightStrip` | aus | nach Wahl; tritt hinter `measureStrips` zurück | – | keine | ja |
| `gp.preview.measureStrips` (nur Zweig) | aus | erst nach TestFlight wählbar | bei „an“: Wegkarte, Veränderungen, Energiebilanz, BMI-Karte im Fortschritt. Nie im Schutzfall | keine | ja |
| `gp.preview.fewerRings` (nur Zweig) | aus | erst nach TestFlight | kleine Nährwert-Ringe; macht „Bisher“ in der Wochenleiste zu Balken | keine | ja |
| `gp.preview.resultHead` (nur Zweig) | aus | erst nach TestFlight | bisheriger Ergebnis-Kopf (Foto, Suche, Strichcode, Tagebuch) | keine | ja |
| `gp.preview.entrySheet` (nur Zweig) | aus | erst nach TestFlight | 2×2-Kacheln im Eintragen-Blatt (nur wenn die Foto-Schätzung frei startet) | keine | ja |
| `gp.preview.singleGain` (nur Zweig) | aus | erst nach TestFlight | Unterziele Muskeln/Zunehmen/Beides und die Tempo-Frage im Fragebogen (`NewQuestionnaire.planAnswers`) | **Rechnung:** nur neue Fragebögen („Aufbauen“ = Muskeln, 300 kcal, 0,25 kg/Woche; mit Sollbereich +10 % des Bedarfs). Bestehende Pläne behalten ihre Zahlen. **Anzeige:** `Z2PlanFacts.goalKey` nennt aber auch bestehende Aufbau-Pläne nur noch „Zunehmen“ | ja (Entscheidung ausdrücklich offen) |
| `gp.preview.weekBars` (alt) + `gp.preview.weekStyle` (standard/bars/capsules) | standard | eine Form; den alten Schlüssel `weekBars` streichen | Ring um die Tageszahl bzw. nicht gewählte Form | keine | ja |

### F. Ältere Schalter mit Startargument (für Stufe 2 wichtig)

| Schalter | heute ab Werk | ab Werk (Vorschlag) | alte Wege, die wegfielen | bestehende Daten | Inhaber? |
|---|---|---|---|---|---|
| `z2Pace` (`Z2Pace`: etwa-Datum und Tempo) | aus, nur per Startargument | aus lassen (nie geprüft gezeigt) | – | keine | nein |
| `z2Plate` (`Z2Plate`: Teller statt Ring) | aus, nur per Startargument | aus lassen | – | keine | nein |
| `todayOneCard` (`Z2TodayOneCard`) | aus, nur per Startargument | aus lassen | – | `ns.todayMoreOpen` wird schon mit „Alles löschen“ entfernt | nein |
| `Z2TileVariant.chosen` | `nil` (Konstante) | `nil` | – | – | nein |
| `Z2MicroRings`, `Z2Balance.isOn`, `Z2ProgressBoard.isOn`, `Z2CardBook`, `Z2Units`, `Z2MealsTab` (vierter Reiter), `Z2Start`/`Z2StartPace`, `Z2Appearance`, `Z2LiveActivity`, `WelcomeDemo` und rund 30 weitere `Z2*.isOn` | an, sobald neue Oberfläche **und** Stufe 2 an sind (also App Store heute aus) | kommen mit B automatisch | jeweilige Stufe-1-Wege | `Z2Appearance` (`z2.appearance`) und `Z2LiveActivity` (`z2.liveActivity`) sind echte Nutzer-Einstellungen: behalten | nein |
| `DepthSetting.defaultOnForDepthDevices` | `false` | `false` | – | – | nein (Entscheidung 2.12.) |
| DEBUG-Schalter `shotLoseOffer`, `p2BasicFoods` | nur in Entwicklungs-Builds | unverändert | – | – | nein |

## 3. Reihenfolge der Schritte

1. **Entscheidungen bei Niels einholen, in einem Durchgang:** Freigabe neue Oberfläche und Stufe 2 (B), Grundlebensmittel
   (B), Sollbereich ab Werk mit einmaliger Ziel-Angleichung (C), Erinnerung 3 % (C), Plan-Karte und Profil-Fassung (C/E),
   Aussehen (D), Bilanz-Form nur falls ohne Sollbereich (D), die Vorschau-Punkte (E), „Ein einziges Zunehmen“ (E).
   `LoseRules.released` bleibt aus, ohne neue Frage.
2. **Zweig-Punkte zuerst in TestFlight:** Die sieben Punkte aus Abschnitt 1 hat Niels noch nicht am Gerät gesehen.
3. **Grundschalter zuerst:** `NewSurface.released = true` und Stufe 2 als Konstante, dazu `Z2ErrorStates` und die
   Grundlebensmittel. Alles andere hängt daran (`Z2TargetRange.isOn` braucht `Z2Balance.isOn`, das braucht beide).
4. **Dann der Sollbereich** mit `gp.rangePreset`, `gp.rangeNeutralToday`, `gp.rangeLowNote` und `gp.recalcReminder`,
   zusammen mit der Lösung für Sicherung und „Alle Daten löschen“ (0.4).
5. **Dann Profil** (`gp.profilePlanCard`, `gp.profileFlat`/`profileVariant`) und die übrigen gewählten Vorschau-Punkte als
   Konstanten. Nicht gewählte Wege bleiben vorerst im Code (Fassung 1 soll zurückholbar bleiben), werden aber nirgends mehr
   erreicht.
6. **Aufräum-Regel** für bestehende Geräte einbauen (unten).
7. **Tests anpassen:** Viele Tests prüfen Fassung 1 oder Stufe 1 ausdrücklich. Grob gezählt 43 Testdateien mit 96 Stellen,
   nur per Suchmuster gezählt (unsicher). Dazu Bildschirmfotos neu.
8. **TestFlight-Build mit `TestFeatures.inThisBuild = true`:** Niels prüft, ob ohne jedes Umschalten alles so aussieht wie
   gewählt. Einmal neu installieren, einmal über den alten Build aktualisieren.
9. **Letzter Schritt: `TestFeatures.inThisBuild = false`.** Prüfen, dass Vorschau, Testkarte und Testmodus Tiefe weg sind
   und sich sonst nichts ändert. Erst dieser Build darf eingereicht werden (Freigaberegel und Ja des Inhabers).

## 4. Was eine Umstellung für bestehende TestFlight-Nutzer braucht

Einmal beim ersten Start des neuen Builds, mit eigenem Merker (z. B. „Umstellung 1 erledigt“). Ob der Merker `gain.` heißt
und damit in die Sicherung geht, ist bewusst zu entscheiden.

- **Löschen** (Testwahlen, die sonst ohne Schalter weiterwirken): alle `gp.preview.*`, `gp.look`, `gp.balanceVariant`,
  `gp.calendarYear`, `gp.profilePlanCard`, `gp.profileFlat`, `gp.targetRangeOn` (sobald Konstante), `gp.rangePreset`,
  `newSurface`, `surfaceStage2`, `z2Pace`, `z2Plate`, `todayOneCard`, `gain.depthTest.mode`.
- **Behalten** (eigene Daten und Wahl der Person): `gp.range.<ziel>.lower/upper`, `gp.rangeHistory`,
  `gp.recalcReferenceKg`, `gp.rangeIntroSeen`, `gp.rangeTargetSynced`, `z2.appearance`, `z2.liveActivity`, alle `gain.*`.
- **Tagesziel:** Wer den Sollbereich noch nie anhatte, bekommt beim ersten Öffnen von „Heute“ einmal ein neues Tagesziel
  (siehe C). Niels entscheidet: so lassen und mit der vorhandenen ruhigen Meldung zeigen, oder die Angleichung für
  bestehende Pläne abschalten (`gp.rangeTargetSynced` vorab auf „erledigt“ setzen). Dann kann das Tagesziel aber außerhalb
  des Bereichs liegen, bis der Wochen-Abgleich es hineinholt.
- **Gewicht:** Wiegungen bleiben unverändert. Für die 3-%-Erinnerung den Bezug auf die letzte Wiegung setzen (C).
- **Verlauf:** Damit alte Tage nicht am neuen Bereich gemessen werden, könnte die Umstellung den heutigen Bereich als ersten
  Eintrag in `gp.rangeHistory` schreiben. Das verhindert aber nicht, dass er mit dem Gewicht mitwandert. Vorschlag:
  hinnehmen und Niels Bescheid geben.
- **App Store über TestFlight installiert:** Vermutlich bleiben die App-Daten erhalten (unsicher, am Gerät prüfen). Gerade
  deshalb ist die Aufräum-Regel auch im App-Store-Build nötig.

## 5. Risiken

- **Schutzfall bleibt unverändert, so gelesen:** Im Schutzfall gibt es keine Zahlenkarte (`showsNumbers`) und keinen
  Abnehm-Bereich. Der Bereich geht nie unter den Bedarf (`range(… protection:)`). Keine Ziel-Angleichung (`synced` prüft
  `protection`), kein neuer Vorschlag im Wochen-Abgleich (`Protection.allowsGoalSuggestion` greift nach dem Einklemmen in
  den Bereich). Messstreifen nie im Schutzfall. Das beim Scharfschalten nicht anfassen und nach der Umstellung mit den
  vorhandenen Schutzfall-Tests und einem Schutzfall-Durchgang am Gerät belegen.
- **Harte Untergrenze:** `KcalFloor` (1.200/1.500/1.350 kcal) gilt immer, dazu höchstens 1.000 kcal unter Bedarf
  (`maxDeficit`, laut Code Platzhalter) und der Hinweis ab −750 kcal. **Offener Befund (aus dem Code gelesen, am Gerät
  ungeprüft):** Bei „Zunehmen“ oder „Halten“ lässt der Ziel-Bildschirm die eigenen Grenzen bis zu 1.000 kcal unter den
  Bedarf schieben. Auch die obere Grenze darf unter den Bedarf, denn `limited` hält nur „oben ≥ unten“ ein. Mit Sollbereich
  hält der Wochen-Abgleich das Ziel in diesem Bereich und könnte dann ein Ziel unter dem Bedarf vorschlagen. Das wäre
  Abnehmen durch die Hintertür, obwohl `LoseRules.released = false`. Vor dem Scharfschalten vom Prüfer-Strang klären
  lassen. Vorschlag: Außerhalb von „abnehmen“ darf keine Grenze unter dem Bedarf liegen.
- **Vorläufige Zahlen werden sichtbar:** `levelSteps` (Monatsfarben) und `maxDeficit`.
- **Stille Testreste:** Ohne Aufräum-Regel bleiben Aussehen und Fassungen hängen (0.2).
- **Datenregel:** Sollbereich-Daten fehlen in Sicherung und „Alle Daten löschen“ (0.4).
- **Einseitige Umstellung:** Wird nur `NewSurface.released` umgestellt und nicht Stufe 2, gibt es im App Store eine
  ungeprüfte Mischung aus neuer Oberfläche und Stufe 1. Beide gehören in denselben Build.
- **Prüfung durch Apple:** Die Vorschau-Texte (`gp317.*` … `gp341.*`) bleiben in den Sprachdateien. Das ist unschädlich, solange
  die Seite nicht erreichbar ist. Optional später streichen.
