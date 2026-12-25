import Foundation

/// GP-0355 Stufe 3 (Video des Inhabers 10.12.2026, Punkte I31–I37): Profil ab Werk der Testversion nach Themen
/// gegliedert: „Persönliche Angaben“, „Einstellungen“, „Ziele und Tracking“, „Sonstiges“. Jede Zeile öffnet eine
/// vorhandene Seite; nichts wird neu gerechnet. Reine Zuordnung ohne SwiftUI, damit ohne Bildschirm prüfbar.
///
/// - Nur neue Oberfläche und Stufe 2; App-Store-Fassung und Stufe 1 bleiben unverändert.
/// - Das bisherige Profil mit den Vorschau-Fassungen (GP-0352) kommt über das Archiv zurück (`profileOld`).
/// - Schutz: Sichtbarkeit wie bisher über `NewProfileRows.Row.visibility(gate:)` und `ProtectionGate`. Hilfe (mit der
///   Essstörungs-Hilfe) und „Zahlenarme Ansicht“ bleiben immer erreichbar; im Schutzfall steht „Sonstiges“ mit der Hilfe
///   zuerst (wie bisher die Hilfe vorn).
enum Z2ProfileTen {
    /// Neue Gliederung an (neue Oberfläche, Stufe 2, Archiv-Schalter „Bisheriges Profil“ aus).
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        simplifies(defaults: defaults) && !Z2Archive.isOn(.profileOld, defaults: defaults)
    }

    /// Unterseiten vereinfacht (Programmstil, Zielverlauf, Nährstoffziele, Wünsche): neue Oberfläche und Stufe 2,
    /// unabhängig von der Gliederung; jedes Teil hat seinen eigenen Archiv-Schalter.
    static func simplifies(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    enum Section: String, CaseIterable, Identifiable {
        case personal, settings, goals, other
        var id: String { rawValue }
        var titleKey: String { "gp355c.profile.section.\(rawValue)" }
    }

    static let sectionOrder: [Section] = [.personal, .settings, .goals, .other]

    enum Entry: String, CaseIterable, Identifiable, Hashable {
        // Persönliche Angaben
        case angaben
        // Einstellungen
        case units, language, fewNumbers, moreSettings, settingsExtras
        // Ziele und Tracking
        case nutritionGoals, goalWeight, health, reminders, weightHistory, rings
        // Sonstiges
        case sources, help, supportMail, featureRequest, report, legal, subscription, data, privacy, deleteAll

        var id: String { rawValue }

        var section: Section {
            switch self {
            case .angaben: return .personal
            case .units, .language, .fewNumbers, .moreSettings, .settingsExtras: return .settings
            case .nutritionGoals, .goalWeight, .health, .reminders, .weightHistory, .rings: return .goals
            case .sources, .help, .supportMail, .featureRequest, .report, .legal, .subscription, .data, .privacy, .deleteAll:
                return .other
            }
        }

        /// Zeile des bisherigen Profils, deren Seite und Schutzregel gelten (nil = eigene Regel).
        var row: NewProfileRows.Row? {
            switch self {
            case .angaben: return .angaben
            case .nutritionGoals, .goalWeight: return .goals
            case .health: return .health
            case .reminders: return .reminders
            case .help: return .help
            case .legal: return .legal
            case .subscription: return .subscription
            case .data: return .data
            case .deleteAll: return .deleteAll
            default: return nil
            }
        }

        /// Zusatzzeile aus `Z2ProfileExtras` (nil = keine).
        var extra: Z2ProfileExtras.Extra? {
            switch self {
            case .weightHistory: return .weightHistory
            case .rings: return .rings
            case .supportMail: return .supportMail
            case .featureRequest: return .featureRequest
            case .report: return .report
            default: return nil
            }
        }
    }

    /// Was außer den Schutzregeln zählt (aus den Einstellungen gelesen, damit die Zuordnung testbar bleibt).
    struct Context: Equatable {
        /// Einheiten als Karte (`Z2Units.isOn`); sonst eine Zeile zur Seite „Einheiten“.
        var unitsCard: Bool = true
        /// Zeile „Sprache“ (`Z2LanguageRow.isShown`).
        var language: Bool = true
        /// I37: Darstellung, Widgets, „Übersicht anpassen“, Live-Aktivität, Übertrag: Archiv-Schalter an ODER eine dieser
        /// Einstellungen ist gerade an (dann bleibt der Weg zum Ausschalten sichtbar).
        var settingsExtras: Bool = false
        /// I35: „Ringfarben erklärt“ nur mit Archiv-Schalter.
        var rings: Bool = false
        /// Mail-Zeilen nur mit hinterlegter Adresse (`Z2ProfileExtras.extras(in: .help, …)`).
        var mailRows: Bool = false
    }

    /// Abschnitte mit ihren Zeilen; leere Abschnitte entfallen. Im Schutzfall „Sonstiges“ zuerst und darin die Hilfe vorn.
    static func sections(gate: GateState, context: Context) -> [(section: Section, entries: [Entry])] {
        var entries: [Entry] = Entry.allCases.filter { isShown($0, gate: gate, context: context) }
        var order: [Section] = sectionOrder
        if gate.protection {
            order = [.other] + order.filter { $0 != .other }
            if let index = entries.firstIndex(of: .help) {
                entries.remove(at: index)
                entries.insert(.help, at: 0)
            }
        }
        return order.compactMap { section in
            let members: [Entry] = entries.filter { $0.section == section }
            return members.isEmpty ? nil : (section: section, entries: members)
        }
    }

    static func isShown(_ entry: Entry, gate: GateState, context: Context) -> Bool {
        let audience = SettingsAudience(gate: gate)
        switch entry {
        case .nutritionGoals: return NewProfileRows.pageShown(.dailyTargets, for: audience)
        case .goalWeight: return NewProfileRows.pageShown(.goalEditor, for: audience)
        case .language: return context.language
        case .units, .fewNumbers, .moreSettings, .sources, .privacy: return true
        case .settingsExtras: return context.settingsExtras
        // I34: Gewichtsverlauf wie bisher nur, wo Gewichtszahlen gezeigt werden.
        case .weightHistory: return ProtectionGate.showsNumbers(.progressTrend, gate)
        case .rings: return context.rings
        case .supportMail, .featureRequest: return context.mailRows
        case .report: return true
        default: return entry.row?.visibility(gate: gate) ?? true
        }
    }

    // MARK: GP-0356 (Auswahl des Inhabers 13.12., Punkt 6): Platz 3 „Häufiges zuerst“

    /// Gruppen nach Häufigkeit, ohne Plan-Karte oben. Die Gliederung nach Themen aus Video 10 (`sections`) kommt über das
    /// Archiv („Profil aus Video 10“) zurück.
    enum Group: String, CaseIterable, Identifiable {
        case frequent, rare, legal
        var id: String { rawValue }
        var titleKey: String { "gp356.profile.group.\(rawValue)" }
    }

    /// Oft gebraucht: Ziel und Sollbereich (darüber auch „Ziel neu berechnen“), Ziel und aktuelles Gewicht, Erinnerungen,
    /// Darstellung und Einheiten.
    static let frequentOrder: [Entry] = [.nutritionGoals, .goalWeight, .reminders, .units]
    /// Selten gebraucht: zuerst Meine Angaben, Export und Sicherung, Hilfe und Fragen, dann der Rest.
    static let rareOrder: [Entry] = [.angaben, .data, .help, .health, .weightHistory, .language, .fewNumbers, .moreSettings,
                                     .settingsExtras, .rings, .sources, .supportMail, .featureRequest, .report, .subscription]
    /// Rechtliches und Löschen, „Alle Daten löschen“ zuletzt. GP-0375: davor „Datenschutz“ mit der Zustimmung (steht so auch im
    /// Zustimmungstext).
    static let legalOrder: [Entry] = [.privacy, .legal, .deleteAll]

    /// GP-0371 (D12): nur in der Anzeige zusammengelegt. „Mein Ziel“ führt zu Ziel, Sollbereich, Tagesmengen und Zielgewicht;
    /// die zweite Ziel-Zeile entfällt darum, sobald die erste zu sehen ist. Die Liste selbst bleibt, wie der Inhaber sie wählte.
    static func merged(_ entries: [Entry]) -> [Entry] {
        entries.contains(.nutritionGoals) ? entries.filter { $0 != .goalWeight } : entries
    }

    /// Kurzwert der Zeile „Einheiten“, z. B. „kg, cm“.
    static func unitsValue(mass: Units.Mass = Units.mass, length: Units.Length = Units.length) -> String {
        Units.symbol(mass) + ", " + Units.symbol(length)
    }

    static func group(of entry: Entry) -> Group {
        if frequentOrder.contains(entry) { return .frequent }
        if legalOrder.contains(entry) { return .legal }
        return .rare
    }

    static func order(of group: Group) -> [Entry] {
        switch group {
        case .frequent: return frequentOrder
        case .rare: return rareOrder
        case .legal: return legalOrder
        }
    }

    /// Sichtbarkeit wie bisher (`isShown`, Schutz unverändert). Im Schutzfall „Selten gebraucht“ zuerst und darin die Hilfe
    /// (mit Essstörungs-Hilfe) ganz oben, wie in der bisherigen Gliederung.
    static func frequentSections(gate: GateState, context: Context) -> [(group: Group, entries: [Entry])] {
        let groups: [Group] = gate.protection ? [.rare, .frequent, .legal] : [.frequent, .rare, .legal]
        return groups.compactMap { group in
            var members: [Entry] = order(of: group).filter { isShown($0, gate: gate, context: context) }
            if gate.protection, group == .rare, let index = members.firstIndex(of: .help) {
                members.remove(at: index)
                members.insert(.help, at: 0)
            }
            return members.isEmpty ? nil : (group: group, entries: members)
        }
    }

    /// Ab Werk die Gruppen nach Häufigkeit; mit dem Archiv-Schalter die Themen aus Video 10.
    static func usesFrequentGroups(defaults: UserDefaults = .standard) -> Bool {
        !Z2Archive.isOn(.profileTen, defaults: defaults)
    }

    static let groupKeys: [String] = ["gp356.profile.group.frequent", "gp356.profile.group.rare", "gp356.profile.group.legal",
                                      "gp356.profile.goal", "gp356.profile.goal.d", "gp296.row.settings", "gp379.profile.display.d"]

    // MARK: Unterseiten (I32, I33, I36, I37)

    /// I32: „Wer die Zahlen festlegt“ zeigen? Immer, wenn schon ein anderer Stil als „Geführt“ gilt (sonst gäbe es keinen
    /// Weg zurück), sonst nur mit Archiv-Schalter.
    static func showsProgramStyle(plan: GainPlan?, defaults: UserDefaults = .standard) -> Bool {
        !simplifies(defaults: defaults) || Z2Archive.isOn(.programStyle, defaults: defaults)
            || (plan.map { $0.style != .guided } ?? false)
    }

    /// I32: „Zielverlauf“ zeigen?
    static func showsGoalHistory(defaults: UserDefaults = .standard) -> Bool {
        !simplifies(defaults: defaults) || Z2Archive.isOn(.goalHistory, defaults: defaults)
    }

    /// I33: „Weitere Nährstoffziele“ zeigen? Ein Direktweg (Anker „more“, z. B. aus der Suche) bleibt offen.
    static func showsMoreNutrients(focus: String?, defaults: UserDefaults = .standard) -> Bool {
        !simplifies(defaults: defaults) || Z2Archive.isOn(.moreNutrients, defaults: defaults) || focus == "more"
    }

    /// I36: „Was möchtest du noch erreichen?“ zeigen? Die Antwort hat keine Folge (nur gespeichert und hier zurückgezeigt).
    static func showsWishes(defaults: UserDefaults = .standard) -> Bool {
        !simplifies(defaults: defaults) || Z2Archive.isOn(.wishes, defaults: defaults)
    }

    /// I37: Zeile „Darstellung und Widgets“: mit Archiv-Schalter oder solange eine dieser Einstellungen an ist.
    /// `countsAppearance`: `false`, wo das Erscheinungsbild schon unter „Darstellung und Einheiten“ steht (GP-0379).
    static func showsSettingsExtras(defaults: UserDefaults = .standard, countsAppearance: Bool = true) -> Bool {
        Z2Archive.isOn(.settingsExtras, defaults: defaults)
            || settingsExtrasActive(defaults: defaults, countsAppearance: countsAppearance)
    }

    /// Ist gerade eine der archivierten Einstellungen an (Live-Aktivität, Übertrag, eigenes Erscheinungsbild)?
    static func settingsExtrasActive(defaults: UserDefaults = .standard, countsAppearance: Bool = true) -> Bool {
        defaults.bool(forKey: Z2LiveActivity.defaultsKey) || defaults.bool(forKey: RolloverSettings.enabledKey)
            || (countsAppearance && Z2Appearance.stored(defaults: defaults) != .system)
    }

    /// GP-0355f (Nachtrag 10): Seiten unter „Weitere Einstellungen“ ohne Wirkung in der Werks-Ansicht (neue Oberfläche,
    /// Stufe 2). Geprüft, wo das Gespeicherte gelesen wird:
    /// - Feste Mahlzeiten, Mahlzeit einplanen: seit GP-0370 nicht mehr hier, „Heute“ zeigt Geplantes und bestätigt es.
    /// - Apple Watch, Siri und Kurzbefehle: reine Erklärseiten ohne Einstellung.
    /// - Feineinstellungen zum Essen: „Ideen auf Heute“ (`TodayIdeas.pausedKey`) liest nur die Ideen-Karte (Archiv
    ///   `todayIdeas`) und die alte Oberfläche; die Plan-Vorlieben stehen auch im Wochenplan selbst (`PlanSetupSheet`).
    /// Schutz-Seiten (Untergrenze, Ziel und Phase, Essstörungs-Hilfe) stehen nicht darin.
    static let noEffectPages: Set<SettingsPage> = [.watch, .siri, .foodFine]

    /// Seiten unter „Weitere Einstellungen“, die ins Archiv gehören (Programmstil, Zielverlauf, Seiten ohne Wirkung).
    static func hiddenMorePages(plan: GainPlan?, defaults: UserDefaults = .standard) -> Set<SettingsPage> {
        var out: Set<SettingsPage> = []
        if !showsProgramStyle(plan: plan, defaults: defaults) { out.insert(.program) }
        if !showsGoalHistory(defaults: defaults) { out.insert(.goalHistory) }
        if simplifies(defaults: defaults) && !Z2Archive.isOn(.settingsNoEffect, defaults: defaults) {
            var pages: Set<SettingsPage> = noEffectPages
            // Ideen-Karte zurückgeholt: dann wirkt „Ideen auf Heute“ wieder, die Seite bleibt sichtbar.
            if Z2Archive.isOn(.todayIdeas, defaults: defaults) { pages.remove(.foodFine) }
            out.formUnion(pages)
        }
        return out
    }

    /// Leiser Hinweis auf das Archiv (nur Test-Fassungen, eine Zeile unten im Profil, kein Fenster).
    static func showsArchiveHint(previewShown: Bool, defaults: UserDefaults = .standard) -> Bool {
        previewShown && isOn(defaults: defaults)
    }

    static let keys: [String] = Section.allCases.map(\.titleKey) + [
        "gp355c.profile.nutrition", "gp355c.profile.nutrition.d", "gp355c.profile.goalWeight",
        "gp355c.profile.goalWeight.d", "gp355c.profile.extras", "gp355c.profile.extras.d", "gp355c.profile.units",
        "gp355c.profile.units.d", "gp355c.profile.sources.d", "gp355c.profile.archiveHint",
    ]
}
