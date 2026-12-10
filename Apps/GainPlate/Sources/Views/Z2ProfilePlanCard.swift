import SwiftUI
import SwiftData

/// GP-0304 (Vorschlag Zweitmeinung, Platz 1 im Profil; Niels wählt noch): Plan-Karte oben im Profil mit Ziel,
/// Tagesbedarf, Sollbereich und dem Knopf „Ziel neu berechnen“. Hinter Schalter `gp.profilePlanCard` (ab Werk aus) und
/// nur, wenn der Sollbereich an ist. Aussehen nur über `SurfaceStyle.current`.
enum Z2ProfilePlanCard {
    static let switchKey = "gp.profilePlanCard"

    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        Z2TargetRange.isOn(defaults: defaults) && defaults.bool(forKey: switchKey)
    }

    static func goalTitleKey(_ goal: Z2TargetRange.Goal) -> String {
        switch goal {
        case .lose: return "gp300.goal.lose"
        case .hold: return "gp300.goal.hold"
        case .gain: return "gp300.goal.gain"
        }
    }
}

/// GP-0305: Profil-Reihenfolge nach der Zweitmeinung (Schalter `gp.profileFlat`, ab Werk aus; Niels wählt noch):
/// Plan-Karte, Meine Angaben, Erinnerungen, Darstellung und Einheiten, Export und Sicherung, Hilfe und Fragen,
/// Datenschutz und Rechtliches, abgesetzt Alles löschen. Keine Zeile fällt weg: Apple Health und Abo stehen an
/// ruhiger Stelle; „Ziel und Sollbereich“ steckt in der Plan-Karte, sonst bleibt die Zeile oben.
enum Z2ProfileFlat {
    static let switchKey = "gp.profileFlat"

    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        // GP-0323: „Profil Platz 1“ in der Vorschau bringt die neue Reihenfolge mit.
        Z2ProfileOrder.isOn(defaults: defaults)
            && (defaults.bool(forKey: switchKey) || Z2PreviewFlags.profileVariant(defaults: defaults) != .standard)
    }

    static let order: [NewProfileRows.Row] = [.goals, .angaben, .reminders, .health, .settings, .subscription, .data,
                                              .help, .legal]

    /// GP-0327 „Profil Platz 2“ (Satz B): Plan-Karte, dann drei Gruppen ohne Titel: Ziel und Angaben; Darstellung,
    /// Erinnerungen, Gesundheit, Abo, Export; Hilfe und Rechtliches. Die Zeile „Ziel“ bleibt neben der Plan-Karte.
    static let rank2Order: [NewProfileRows.Row] = [.goals, .angaben, .settings, .reminders, .health, .subscription, .data,
                                                   .help, .legal]

    /// GP-0332 „Profil Platz 3“ („Häufiges zuerst“): Oft gebraucht (Ziel, Erinnerungen, Darstellung), Selten gebraucht
    /// (Angaben, Gesundheit, Abo, Export, Hilfe), Rechtliches und Löschen (Datenschutz, abgesetzt Alles löschen).
    static let rank3Order: [NewProfileRows.Row] = [.goals, .reminders, .settings, .angaben, .health, .subscription, .data,
                                                   .help, .legal]

    static func rank3SectionKey(_ row: NewProfileRows.Row) -> String {
        switch row {
        case .goals, .reminders, .settings: return "gp332.section.often"
        case .angaben, .health, .subscription, .data, .help: return "gp332.section.rare"
        case .legal, .deleteAll: return "gp332.section.legal"
        }
    }

    /// Titel vor einer Zeile in Platz 3, wenn mit ihr eine neue Gruppe beginnt.
    static func rank3TitleKey(before row: NewProfileRows.Row, in rows: [NewProfileRows.Row]) -> String? {
        guard let index = rows.firstIndex(of: row) else { return nil }
        let key: String = rank3SectionKey(row)
        if index == 0 { return key }
        return rank3SectionKey(rows[index - 1]) == key ? nil : key
    }

    /// GP-0333 „Hilfe weit oben“: Hilfe gleich nach dem Ziel, dann der Rest wie bisher; ohne Titel.
    static let rank4Order: [NewProfileRows.Row] = [.goals, .help, .angaben, .reminders, .settings, .health, .subscription,
                                                   .data, .legal]

    /// GP-0333 „Nur zwei Gruppen“: „Du und dein Plan“ und „Daten und Hilfe“.
    static let rank5Order: [NewProfileRows.Row] = [.goals, .angaben, .reminders, .settings, .health, .subscription,
                                                   .data, .help, .legal]

    static func rank5SectionKey(_ row: NewProfileRows.Row) -> String {
        switch row {
        case .goals, .angaben, .reminders, .settings, .health, .subscription: return "gp333.section.plan"
        case .data, .help, .legal, .deleteAll: return "gp333.section.data"
        }
    }

    /// Titel vor einer Zeile, wenn mit ihr eine neue Gruppe beginnt (Platz 3 und „nur zwei Gruppen“).
    static func sectionTitleKey(before row: NewProfileRows.Row, in rows: [NewProfileRows.Row],
                                key: (NewProfileRows.Row) -> String) -> String? {
        guard let index = rows.firstIndex(of: row) else { return nil }
        if index == 0 { return key(row) }
        return key(rows[index - 1]) == key(row) ? nil : key(row)
    }

    /// Gruppentitel je Profil-Fassung der Vorschau (Platz 1, Platz 3, „nur zwei Gruppen“); sonst keiner.
    static func previewTitleKey(variant: Z2PreviewFlags.ProfileVariant, before row: NewProfileRows.Row,
                                in rows: [NewProfileRows.Row]) -> String? {
        // Schutzfall: „Hilfe“ steht vorn außerhalb ihrer Gruppe. Ohne Titel davor, sonst stünde derselbe Gruppentitel
        // zweimal auf der Seite (vor der Hilfe und später vor dem Rest ihrer Gruppe).
        if row == .help, rows.first == .help, rows.count > 1 { return nil }
        switch variant {
        case .rank1: return titleKey(before: row, in: rows)
        case .rank3: return rank3TitleKey(before: row, in: rows)
        case .rank5: return sectionTitleKey(before: row, in: rows, key: rank5SectionKey)
        case .standard, .rank2, .rank4: return nil
        }
    }

    static func rank2Group(_ row: NewProfileRows.Row) -> Int {
        switch row {
        case .goals, .angaben: return 0
        case .settings, .reminders, .health, .subscription, .data: return 1
        case .help, .legal, .deleteAll: return 2
        }
    }

    /// Abstand vor einer Zeile, wenn mit ihr in Platz 2 eine neue Gruppe beginnt.
    static func startsRank2Group(_ row: NewProfileRows.Row, in rows: [NewProfileRows.Row]) -> Bool {
        guard let index = rows.firstIndex(of: row), index > 0 else { return false }
        return rank2Group(rows[index - 1]) != rank2Group(row)
    }

    /// Zeilen über dem Trennstrich; `cardShown`: die Plan-Karte ersetzt „Ziel und Sollbereich“. Im Schutzfall Hilfe zuerst.
    static func rows(_ visible: [NewProfileRows.Row], cardShown: Bool, protection: Bool,
                     variant: Z2PreviewFlags.ProfileVariant = .standard) -> [NewProfileRows.Row] {
        var out: [NewProfileRows.Row]
        switch variant {
        case .rank2: out = rank2Order.filter { visible.contains($0) }
        case .rank3: out = rank3Order.filter { visible.contains($0) }
        case .rank4: out = rank4Order.filter { visible.contains($0) }
        case .rank5: out = rank5Order.filter { visible.contains($0) }
        case .standard, .rank1: out = order.filter { visible.contains($0) && !(cardShown && $0 == .goals) }
        }
        if protection, let index = out.firstIndex(of: .help), index > 0 {
            out.remove(at: index)
            out.insert(.help, at: 0)
        }
        return out
    }

    /// GP-0323 (Vorschau „Profil Platz 1“): Gruppentitel „Über dich“, „Du und die App“, „Deine Daten“,
    /// „Hilfe und Rechtliches“.
    static func sectionKey(_ row: NewProfileRows.Row) -> String {
        switch row {
        case .angaben, .goals: return "gp323.section.about"
        case .reminders, .health, .settings, .subscription: return "gp323.section.app"
        case .data, .deleteAll: return "gp323.section.data"
        case .help, .legal: return "gp323.section.help"
        }
    }

    /// Titel vor einer Zeile, wenn mit ihr eine neue Gruppe beginnt (auch im Schutzfall, wenn Hilfe vorne steht).
    static func titleKey(before row: NewProfileRows.Row, in rows: [NewProfileRows.Row]) -> String? {
        guard let index = rows.firstIndex(of: row) else { return nil }
        let key: String = sectionKey(row)
        if index == 0 { return key }
        return sectionKey(rows[index - 1]) == key ? nil : key
    }

    /// „Alles löschen“ abgesetzt ganz unten.
    static func showsDelete(_ visible: [NewProfileRows.Row]) -> Bool { visible.contains(.deleteAll) }
}

struct Z2ProfilePlanCardView: View {
    let protection: Bool
    /// In der neuen Profil-Reihenfolge ersetzt die Karte die Zeile „Ziel und Sollbereich“ und führt selbst dorthin.
    var showsRangeLink: Bool = false
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]
    private var style: SurfaceStyle { SurfaceStyle.current }

    private var range: Z2TargetRange.Range? {
        Z2TargetRange.current(plan: planStore.plan, latestKg: weights.first?.kg, protection: protection)
    }

    var body: some View {
        if let range {
            VStack(alignment: .leading, spacing: style.spacing.s) {
                Text(T("gp304.title")).font(.headline).foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
                if Z2TargetRange.reminderOn(),
                   Z2TargetRange.needsRecalculation(latestKg: weights.first?.kg,
                                                    referenceKg: Z2TargetRange.referenceKg(plan: planStore.plan)) {
                    Label(T("gp305.reminder"), systemImage: "arrow.clockwise")
                        .font(.footnote)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                line(T("gp302.goal"), T(Z2ProfilePlanCard.goalTitleKey(range.goal)))
                line(T("gp300.goal.need"), Z2Units.relabel(T("gp300.range.eaten", Z2Balance.energy(range.need))))
                line(T("gp300.goal.range"),
                     Z2Units.relabel(T("gp300.range.band", Z2Balance.energy(range.low), Z2Balance.energy(range.high))))
                NavigationLink {
                    Z2RecalculateView()
                } label: {
                    Label(T("gp302.title"), systemImage: "arrow.clockwise")
                }
                .buttonStyle(SurfacePrimaryButtonStyle())
                if showsRangeLink {
                    NavigationLink {
                        Z2GoalRangeView()
                    } label: {
                        Label(T("gp296.row.goals"), systemImage: "slider.horizontal.3")
                    }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .surfaceCard()
        }
    }

    private func line(_ title: String, _ value: String) -> some View {
        // GP-0325: bei größter Schrift untereinander statt beide Texte gequetscht.
        Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
            Text(title).foregroundColor(style.secondaryText.color)
        } trailing: {
            Text(value)
                .font(.system(.body, design: style.numberDesign).weight(.semibold))
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
        }
        .accessibilityElement(children: .combine)
    }
}
