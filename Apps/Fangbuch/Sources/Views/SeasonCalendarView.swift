import SwiftUI
import PhotoCore

/// Schonzeiten-Kalender: alle Arten der geprüften Tabelle des eigenen Bundeslands, mit Stand heute.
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
        var id: String { species.rawValue }
    }

    private var rows: [Row] {
        guard let table else { return [] }
        return table.rules.keys.sorted { $0.title < $1.title }.compactMap { species in
            guard let rule = table.rule(for: species) else { return nil }
            let verdict = Self.status(species: species, region: region, now: now)
            return Row(species: species, rule: rule, verdict: verdict, proven: table.proof(for: species) != nil)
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
                    ForEach(rows) { row in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: row.verdict == .protected || row.verdict == .closedSeason ? "calendar.badge.exclamationmark"
                                  : row.verdict == .checkArea ? "map" : row.proven ? "checkmark.circle" : "questionmark.circle")
                                .foregroundStyle(row.verdict == .protected || row.verdict == .closedSeason ? Color.red
                                                 : row.verdict == .checkArea ? Color.orange : row.proven ? theme.accent : Color.secondary)
                                .frame(width: 22)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(row.species.title).font(theme.font(.body, weight: .semibold))
                                Text(seasonText(row.rule, proven: row.proven)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                if let min = row.rule.minSizeCm {
                                    Text(row.rule.maxSizeCm.map { T("rules.window", min.whole, CatchInsights.cm($0)) } ?? T("calendar.min", CatchInsights.cm(min)))
                                        .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                }
                                if !row.proven {
                                    Text(T("plan.status.unproven")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Text(statusText(row.verdict, proven: row.proven)).font(theme.font(.caption, weight: .semibold))
                                .foregroundStyle(row.verdict == .protected || row.verdict == .closedSeason ? Color.red
                                                 : row.verdict == .checkArea ? Color.orange : .secondary)
                        }
                        .accessibilityElement(children: .combine)
                    }
                } header: {
                    Text(T("calendar.today", now.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: FangLanguage.locale))))
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("calendar.unlisted"))
                        if let scope = table.scopeNote { Text(T(scope)) }
                        Link(table.coverageText, destination: table.sourceURL)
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

    private func seasonText(_ rule: FishRule, proven: Bool) -> String {
        guard !rule.seasons.isEmpty else { return proven ? T("calendar.noSeason") : "–" }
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
