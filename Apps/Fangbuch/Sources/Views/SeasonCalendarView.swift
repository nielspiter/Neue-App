import SwiftUI
import PhotoCore

/// Schonzeiten-Kalender: alle Arten der Regel-Tabelle des eigenen Bundeslands, mit Stand heute.
struct SeasonCalendarView: View {
    @Environment(\.theme) private var theme
    let region: FishingRegion
    var now: Date = .now

    private var table: RegionTable? { RulesTables.table(for: region) }

    private struct Row: Identifiable {
        let species: FishSpecies
        let rule: FishRule
        let verdict: Verdict
        let proven: Bool
        /// Nur in teilweise belegten Tabellen steht an unbelegten Zeilen eine Marke; sonst sagt es der Satz oben einmal.
        let marked: Bool
        var id: String { species.rawValue }
    }

    private var rows: [Row] {
        guard let table else { return [] }
        return table.rules.keys.sorted { $0.title < $1.title }.compactMap { species in
            guard let rule = table.rule(for: species) else { return nil }
            let verdict = Self.status(species: species, region: region, now: now)
            let proven = table.proof(for: species) != nil
            return Row(species: species, rule: rule, verdict: verdict, proven: proven, marked: !proven && table.hasProofs)
        }
    }

    /// Stand einer Art heute für den Kalender. Schonzeit, die nur in bestimmten Gewässern gilt und heute läuft:
    /// „je nach Gewässer“ (`.checkArea`), nicht „offen“. Ohne Länge liefert die Prüfung oft „nachmessen“;
    /// für den Kalender zählt nur die Schonzeit.
    static func status(species: FishSpecies, region: FishingRegion, now: Date, calendar: Calendar = .current) -> Verdict {
        let verdict = RuleCheck.evaluate(species: species, region: region, date: now, length: .unknown, calendar: calendar).verdict
        guard verdict != .protected, verdict != .closedSeason,
              let rule = RulesTables.table(for: region, now: now)?.rule(for: species) else { return verdict }
        let today = MonthDay(date: now, calendar: calendar)
        return rule.seasons.contains(where: { $0.area != nil && $0.contains(today) }) ? .checkArea : verdict
    }

    var body: some View {
        List {
            if let table {
                Section {
                    Link(destination: table.sourceURL) {
                        Label(table.coverageText, systemImage: "doc.text")
                            .font(theme.font(.subheadline))
                    }
                }
                Section {
                    ForEach(rows) { row in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: symbol(row))
                                .foregroundStyle(tint(row))
                                .frame(width: 22)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(row.species.title).font(theme.font(.body, weight: .semibold))
                                Text(seasonText(row.rule, proven: row.proven)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                if let min = row.rule.minSizeCm {
                                    Text(row.rule.maxSizeCm.map { T("rules.window", min.whole, CatchInsights.cm($0)) } ?? T("calendar.min", CatchInsights.cm(min)))
                                        .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                }
                                if row.marked {
                                    Text(T("plan.status.unproven")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Text(statusText(row.verdict, proven: row.proven)).font(theme.font(.caption, weight: .semibold))
                                .foregroundStyle(isCaution(row.verdict) ? tint(row) : Color.secondary)
                        }
                        .accessibilityElement(children: .combine)
                    }
                } header: {
                    Text(T("calendar.today", now.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: FangLanguage.locale))))
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("calendar.unlisted"))
                        if let scope = table.scopeNote { Text(T(scope)) }
                        Text(T("rules.stricter"))
                    }
                }
            } else {
                Section {
                    Label(T("rules.notVerified", region.phrase), systemImage: "doc.text.magnifyingglass")
                }
            }
        }
        .navigationTitle(T("calendar.title"))
        .toolbar(.visible, for: .navigationBar)
        .fangTopBar()
    }

    private func isCaution(_ verdict: Verdict) -> Bool {
        verdict == .protected || verdict == .closedSeason || verdict == .checkArea
    }

    private func symbol(_ row: Row) -> String {
        switch row.verdict {
        case .protected, .closedSeason: return "calendar.badge.exclamationmark"
        case .checkArea: return "map"
        default: return row.proven ? "checkmark.circle" : "calendar"
        }
    }

    private func tint(_ row: Row) -> Color {
        switch row.verdict {
        case .protected, .closedSeason: return .red
        case .checkArea: return .orange
        default: return row.proven ? theme.accent : .secondary
        }
    }

    private func seasonText(_ rule: FishRule, proven: Bool) -> String {
        guard !rule.seasons.isEmpty else { return proven ? T("calendar.noSeason") : T("calendar.noSeason.table") }
        return rule.seasons.map { season in
            season.area == nil ? season.text : T("calendar.areaOnly", season.text)
        }.joined(separator: " · ")
    }

    private func statusText(_ verdict: Verdict, proven: Bool) -> String {
        switch verdict {
        case .protected: return T("plan.status.protected")
        case .closedSeason: return T("plan.status.closed")
        case .checkArea: return T("calendar.status.area")
        default: return proven ? T("calendar.noSeason.today") : ""
        }
    }
}
