import Foundation

/// GP-0344 (Bündel 3 „Daten vollständig“, Liste „gespeicherte Werte“ 10.12.2026): der Teil von „Alle Daten löschen“, der
/// gespeicherte Einstellungen und Export-Dateien entfernt, ohne Ansicht und darum testbar. `AppDataScreen.deleteAllData`
/// ruft ihn auf; Modelle, Fotos, Widgets, Uhr, Plan und Abzeichen räumt `deleteAllData` weiter selbst.
///
/// Grundsatz: „Alle Daten löschen“ = Werkszustand für alles Persönliche und alle Schalter (auch Test- und
/// Vorschau-Schalter). Dafür zwei Wege:
/// 1. `namedKeys`: jeder bekannte Schlüssel ausdrücklich (auch die ohne Präfix, z. B. die Test-Oberfläche).
/// 2. Präfix-Fegen über `prefixes`: jeder gespeicherte Schlüssel der App, auch künftige, die noch in keiner Liste stehen.
///
/// Bleibt bewusst stehen (`keepPrefixes`, sonst nicht berührt):
/// - `gain.premium.` (`EstimateQuota.countKey`/`.dayKey`, `TrialStatus.key`): Tageszähler der Gratis-Grenze und
///   Probe-Abo-Merker. Gehören zu Gerät und StoreKit; Löschen würde die Gratis-Grenze aushebeln (Liste Abschnitt 7).
/// - `core.*` liegt nicht unter den Präfixen: Fragebogen, Startstufe und KI-Zustimmung setzt danach
///   `core.resetOnboarding()` zurück, die Abzeichen `badges.reset()`; Entwickler-Freischaltung, Bewertungsfrage und
///   Erstangebot (`core.devUnlock`, `core.positiveMoments`, `core.reviewAskedVersion`, `core.firstOfferShown`) bleiben
///   wie bisher (gerätebezogen, keine Gesundheitsdaten).
/// - Keychain (Gratis-Auswertungen, Gerätekennung, Guthaben) ist keine `UserDefaults`-Ablage und wird hier nie berührt.
/// - App-Gruppe (Widgets) ist eine eigene Ablage; die leeren `GainWidgetValues.clear`, `GainWidget.clearExtras` und
///   `WidgetActionStore.clear`.
enum AppDataWipe {
    /// Präfixe, unter denen GainPlate selbst Werte ablegt (Standard-Ablage).
    static let prefixes: [String] = ["gain.", "gp.", "gp131.", "gp175.", "z2.", "ns.", "gainplate."]
    /// Ausnahmen vom Löschen (Begründung oben).
    static let keepPrefixes: [String] = ["gain.premium."]
    /// Die heute bekannten Schlüssel unter `keepPrefixes` (für Tests und als Nachweis).
    static var keptKeys: [String] { [EstimateQuota.countKey, EstimateQuota.dayKey, TrialStatus.key] }

    /// Jeder bekannte Schlüssel ausdrücklich (bisherige Liste aus `deleteAllData`, ergänzt um die Lücken der Liste vom
    /// 10.12.2026). Was hier fehlt, erreicht das Präfix-Fegen.
    static var namedKeys: [String] {
        // Wochenplan-Tausch, Einkaufs-Häkchen, Wochen-Abgleich, einmalige Erinnerungsfrage, Ausschlüsse und die Antworten
        // „War gestern vollständig eingetragen?“.
        var keys: [String] = ["gain.week.swaps", "gain.shopping.checked", "gain.reminders.asked", WeeklyCheck.storageKey,
            FoodExclusion.storageKey, DayCompleteness.storageKey, TodayIdeas.pausedKey, TodayIdeas.skipDayKey,
            BodyMath.trackedKey, BodyMath.cycleEnabledKey,
            HelpTips.healthOfferKey, GoalHistory.storageKey, WeeklyCheckSettings.storageKey,
            ExpenditureSettings.storageKey] + PlanSetup.Keys.all + HealthSettings.allKeys + Units.allKeys
        // Tagesnotizen (Welle 3); Gesundheits-Abfrage vor dem Abnehmen (3.12.2026); Schutz-Meldung (P9); Hinweise.
        keys += [DayNotes.storageKey, LoseHealthCheck.storageKey, HealthProtein.pendingKey, LoseEndedNotice.storageKey, FastLossRaiseNote.storageKey]
        keys += [SafetyNotice.storageKey, SafetyNotice.belowCurrentShownKey]
        keys += HelpTips.resettableKeys
        // P1: Eintragen und Stückgewichte; Tagebuch-Darstellung (beide Hälften); Schutz-Schalter.
        keys += EntryPrefs.allKeys + [PieceWeights.storageKey]
        keys += DiaryPrefs.allLayoutKeys
        keys += [DiaryPrefs.viewKey, DiaryPrefs.startHourKey, DiaryPrefs.endHourKey, DiaryPrefs.timestampsKey,
                 DiaryPrefs.hourSumsKey, DiaryPrefs.noNegativeKey]
        keys += ProtectionDefaults.allKeys
        // F7–F9: Mahlzeitenplätze, Nährstoffziele mit Verlauf, angeheftete Nährstoffe, Wahl im Willkommen, Start-Merker.
        keys += [MealSlots.storageKey, NutrientTargets.storageKey, NutrientTargets.historyKey, NutrientPins.storageKey,
                 FirstStart.chosenKey, Z2StartName.askedKey, Z2StartPace.doneKey]
        // Entscheidung 30.11.2026: Profilname, gemerkter Schritte-Schnitt und die Alkohol-Schalter.
        keys += [ProfileName.storageKey, StepsActivity.averageKey, StepsActivity.averageDateKey,
                 NutrientPrefs.alcoholFieldKey, NutrientPrefs.alcoholShownKey]
        // F10: Wasser und Schritte; Tiefensensor (Test); Rückmeldungen zu Schätzungen; Erinnerungszeiten und -schalter.
        keys += EverydaySettings.allKeys
        keys += [DepthSetting.storageKey, DepthTestLog.modeKey, EstimateFeedback.storageKey]
        keys += ReminderTimes.allKeys + [AppetiteTimes.storageKey, FoodDislikes.storageKey]
        keys += ["gain.reminders.meals", "gain.reminders.weight"]
        // P4 Übertrag, P8 Start, D66 neue Oberfläche, GP-0061 Foto-Hinweis, P3 Ziele je Mahlzeit, P5 Kacheln/Wochenbericht.
        keys += RolloverSettings.allKeys + P8Start.allKeys + NewSurfacePrefs.allKeys + Z2PhotoPrivacy.deleteAllKeys
        keys += MealGoals.allKeys + TodayTileConfig.allKeys + WeeklyDigest.allKeys
        // Lücken laut Liste 10.12.2026: Heute-Aufbau, Serie/Körperfotos zeigen, gemerkte Ansichten.
        keys += [TodayLayout.storageKey, ProgressDefaults.streaksKey, ProgressDefaults.bodyPhotosKey,
                 "gain.today.showRemaining", "gain.insights.range", "gain.nutrients.knownOnly", LogTab.lastKey]
        // Sollbereich und Neu-Berechnung (sonst rechnet ein neuer Plan mit dem alten Gewicht), Meldungen dazu.
        keys += Z2TargetRange.userKeys + [Z2TargetRange.syncNoteKey, Z2RangeIntro.seenKey]
        // Stufe-2-Einstellungen.
        keys += [Z2StreakSwitch.hiddenKey, Z2Appearance.defaultsKey, Z2LiveActivity.defaultsKey,
                 Z2EntryAmount.unitStorageKey, Z2SearchExtras.modeStorageKey]
        // GP-0350: gemerkte Schutztage (nur auf dem iPhone, nicht in der Sicherung), neuer und alter Schlüssel.
        keys += [Z2OneCount.protectionDaysKey, Z2OneCount.legacyProtectionDaysKey]
        // Test-Oberfläche ohne Präfix (Werkszustand; ohne Wert gilt wieder der Ab-Werk-Wert der Fassung).
        keys += [NewSurface.defaultsKey, "gp374.plate.full", LookVariant.defaultsKey] + SurfaceStyle.deleteAllKeys
        return keys
    }

    static func isKept(_ key: String) -> Bool { keepPrefixes.contains { key.hasPrefix($0) } }

    /// Fällt der Schlüssel unter das Löschen (ausdrücklich oder per Präfix) und steht nicht auf der Ausnahmeliste?
    static func removes(_ key: String) -> Bool {
        guard !isKept(key) else { return false }
        return prefixes.contains { key.hasPrefix($0) } || namedKeys.contains(key)
    }

    /// Entfernt alle Werte der App aus `defaults` außer den Ausnahmen. Startargumente (flüchtig) bleiben unberührt,
    /// `removeObject` wirkt auf sie nicht.
    static func wipe(defaults: UserDefaults) {
        for key in namedKeys where !isKept(key) { defaults.removeObject(forKey: key) }
        let named: Set<String> = Set(namedKeys)
        for key in defaults.dictionaryRepresentation().keys where !isKept(key) {
            if named.contains(key) || prefixes.contains(where: { key.hasPrefix($0) }) {
                defaults.removeObject(forKey: key)
            }
        }
    }

    // MARK: Export-Dateien im Zwischenordner

    /// Dateien, die GainPlate selbst zum Teilen in den Zwischenordner schreibt (lesbare Gesundheitsdaten bleiben sonst bis
    /// zur Aufräumung durch iOS liegen):
    /// - „<App>….csv“: Tagebuch-Export (`DiaryExport.fileName`) und Gesamt-Export (`FullExport.fileName`),
    /// - „<App>-….pdf“: Arztbericht (`DoctorReportFile.fileName`) und Zeitraum-Bericht (`SummaryReport.fileName`),
    /// - „<App>-JJJJ-MM-TT.gainplate-backup“: Sicherung (`BackupArchive.fileName`),
    /// - „….gainplate.json“: geteiltes eigenes Lebensmittel oder Gericht (`OwnShareFile.fileName`),
    /// - „gainplate-tiefe-test.csv“: Testprotokoll Tiefensensor (`DepthTestLog`).
    static let exportExtensions: [String] = ["csv", "pdf", "gainplate-backup"]
    static let ownShareSuffix = ".gainplate.json"
    static let depthTestFileName = "gainplate-tiefe-test.csv"

    /// Namen, mit denen Export-Dateien beginnen (der angezeigte App-Name und der feste Name, falls er sich ändert).
    static var appNames: [String] { [AppName.display, "GainPlate"] }

    static func isAppExport(_ name: String, appNames: [String]) -> Bool {
        if name == depthTestFileName || name.hasSuffix(ownShareSuffix) { return true }
        let ext: String = (name as NSString).pathExtension.lowercased()
        guard exportExtensions.contains(ext) else { return false }
        return appNames.contains { !$0.isEmpty && name.hasPrefix($0) }
    }

    /// Entfernt nur die Export-Dateien der App (Name/Endung wie oben) direkt in `directory`, keine Ordner, nichts anderes.
    /// Gibt die Namen der entfernten Dateien zurück.
    @discardableResult
    static func removeTemporaryExports(in directory: URL, appNames: [String]) -> [String] {
        let manager: FileManager = FileManager.default
        guard let names = try? manager.contentsOfDirectory(atPath: directory.path) else { return [] }
        var removed: [String] = []
        for name in names.sorted() where isAppExport(name, appNames: appNames) {
            let url: URL = directory.appendingPathComponent(name)
            var isFolder: ObjCBool = false
            guard manager.fileExists(atPath: url.path, isDirectory: &isFolder), !isFolder.boolValue else { continue }
            if (try? manager.removeItem(at: url)) != nil { removed.append(name) }
        }
        return removed
    }

    /// Zwischenordner der App (nur für diese App sichtbar).
    @discardableResult
    static func removeTemporaryExports() -> [String] {
        removeTemporaryExports(in: FileManager.default.temporaryDirectory, appNames: appNames)
    }
}
