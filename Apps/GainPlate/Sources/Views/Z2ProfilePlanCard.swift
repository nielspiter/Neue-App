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

    /// GP-0352 (Bündel 11, eine Auswahl „Profil“ in der Vorschau): „Ich zuerst“: erst deine Angaben, dann dein Plan,
    /// dann der Alltag. Gleiche Zeilen wie überall, nur anders sortiert.
    static let meOrder: [NewProfileRows.Row] = [.angaben, .goals, .reminders, .settings, .health, .subscription, .data,
                                                .help, .legal]

    /// GP-0352 „Alltag zuerst“: Darstellung und Einheiten, Erinnerungen, Apple Health (was man täglich braucht), dann
    /// der Plan, dann die Angaben. Gleiche Zeilen, nur anders sortiert.
    static let everydayOrder: [NewProfileRows.Row] = [.settings, .reminders, .health, .goals, .angaben, .subscription,
                                                      .data, .help, .legal]

    /// GP-0333 „Hilfe zuerst“: Hilfe gleich nach dem Ziel, dann der Rest wie bisher; ohne Titel.
    static let rank4Order: [NewProfileRows.Row] = [.goals, .help, .angaben, .reminders, .settings, .health, .subscription,
                                                   .data, .legal]

    /// GP-0352: Gruppentitel für „Ich zuerst“ und „Alltag zuerst“ (dieselbe Zuordnung, nur andere Reihenfolge).
    static func orderSectionKey(_ row: NewProfileRows.Row) -> String {
        switch row {
        case .angaben: return "gp323.section.about"
        case .goals: return "gp352.section.plan"
        case .settings, .reminders, .health: return "gp352.section.everyday"
        case .subscription, .data, .deleteAll: return "gp352.section.account"
        case .help, .legal: return "gp323.section.help"
        }
    }

    /// Titel vor einer Zeile, wenn mit ihr eine neue Gruppe beginnt.
    static func sectionTitleKey(before row: NewProfileRows.Row, in rows: [NewProfileRows.Row],
                                key: (NewProfileRows.Row) -> String) -> String? {
        guard let index = rows.firstIndex(of: row) else { return nil }
        if index == 0 { return key(row) }
        return key(rows[index - 1]) == key(row) ? nil : key(row)
    }

    /// Gruppentitel je Profil-Fassung der Vorschau („Plan zuerst“, „Ich zuerst“, „Alltag zuerst“); sonst keiner.
    static func previewTitleKey(variant: Z2PreviewFlags.ProfileVariant, before row: NewProfileRows.Row,
                                in rows: [NewProfileRows.Row]) -> String? {
        // Schutzfall: „Hilfe“ steht vorn außerhalb ihrer Gruppe. Ohne Titel davor, sonst stünde derselbe Gruppentitel
        // zweimal auf der Seite (vor der Hilfe und später vor dem Rest ihrer Gruppe).
        if row == .help, rows.first == .help, rows.count > 1 { return nil }
        switch variant {
        case .rank1: return titleKey(before: row, in: rows)
        case .me, .everyday: return sectionTitleKey(before: row, in: rows, key: orderSectionKey)
        case .standard, .rank4: return nil
        }
    }

    /// GP-0352: Die Plan-Karte steht direkt vor der Zeile „Ziel“; ersetzt sie die Zeile (Bisher, „Plan zuerst“), ganz oben.
    static func planCardIndex(in rows: [NewProfileRows.Row]) -> Int {
        rows.firstIndex(of: .goals) ?? 0
    }

    /// Zeilen über dem Trennstrich; `cardShown`: die Plan-Karte ersetzt „Ziel und Sollbereich“. Im Schutzfall Hilfe zuerst.
    static func rows(_ visible: [NewProfileRows.Row], cardShown: Bool, protection: Bool,
                     variant: Z2PreviewFlags.ProfileVariant = .standard) -> [NewProfileRows.Row] {
        var out: [NewProfileRows.Row]
        switch variant {
        case .me: out = meOrder.filter { visible.contains($0) }
        case .everyday: out = everydayOrder.filter { visible.contains($0) }
        case .rank4: out = rank4Order.filter { visible.contains($0) }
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
        // GP-0343 (H2): das neuere von letzter Wiegung und Rechen-Gewicht.
        Z2TargetRange.current(plan: planStore.plan, latest: Z2TargetRange.weighing(weights.first), protection: protection)
    }

    var body: some View {
        if let range {
            VStack(alignment: .leading, spacing: style.spacing.s) {
                Text(T("gp304.title")).font(.headline).foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
                // GP-0343 (H2): nur eine Wiegung nach der letzten Neu-Berechnung zählt.
                if Z2TargetRange.reminderDue(plan: planStore.plan, latest: Z2TargetRange.weighing(weights.first)) {
                    Label(T("gp305.reminder"), systemImage: "arrow.clockwise")
                        .font(.footnote)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                line(T("gp302.goal"), T(Z2ProfilePlanCard.goalTitleKey(range.goal)))
                line(T("gp300.goal.need"), Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(range.need)))
                line(T("gp300.goal.range"),
                     Z2Units.sentence("gp300.range.band", Z2Balance.energy(range.low), Z2Balance.energy(range.high)))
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
