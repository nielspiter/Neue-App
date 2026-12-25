import SwiftUI
import PhotoCore

/// Schonzeiten-Kalender: zuerst die eigenen Zielfische, dann alle übrigen Arten der Regel-Tabelle des Bundeslands, mit Stand heute.
struct SeasonCalendarView: View {
    let region: FishingRegion
    var targets: [FishSpecies] = []
    @State private var now = FangClock.now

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
        return table.rules.keys.sorted(by: FishSpecies.byTitle).compactMap { species in
            guard let rule = table.rule(for: species) else { return nil }
            let verdict = Self.status(species: species, region: region, now: now)
            let proven = table.proof(for: species) != nil
            return Row(species: species, rule: rule, verdict: verdict, proven: proven, marked: !proven && table.hasProofs)
        }
    }

    /// Stand einer Art heute für den Kalender. Schonzeit, die nur in bestimmten Gewässern gilt und heute läuft:
    /// „je nach Gewässer“ (`.checkArea`), nicht „offen“. Ohne Länge liefert die Prüfung oft „nachmessen“;
    /// für den Kalender zählt nur die Schonzeit.
    static func status(species: FishSpecies, region: FishingRegion, now: Date, calendar: Calendar = RuleCheck.calendar) -> Verdict {
        let verdict = RuleCheck.evaluate(species: species, region: region, date: now, length: .unknown, calendar: calendar).verdict
        guard verdict != .protected, verdict != .closedSeason,
              let rule = RulesTables.table(for: region, now: now)?.rule(for: species) else { return verdict }
        let today = MonthDay(date: now, calendar: calendar)
        return rule.seasons.contains(where: { $0.area != nil && $0.contains(today) }) ? .checkArea : verdict
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                FangTitle(text: T("calendar.title"), subtitle: T("calendar.today", todayText.glued), size: 22)
                if let table {
                    Link(destination: table.sourceURL) {
                        Text(table.coverageText)
                            .font(FangStyle.text(.subheadline))
                            .multilineTextAlignment(.leading)
                    }
                    .tint(FangStyle.chartreuse)
                    let own = rows.filter { targets.contains($0.species) }
                    let others = rows.filter { !targets.contains($0.species) }
                    if !targets.isEmpty {
                        Text(SeasonToday.line(targets: targets, region: region, now: now))
                            .font(FangStyle.font(17))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if !own.isEmpty { group(T("profile.section.targets"), own) }
                    if !others.isEmpty { group(own.isEmpty ? nil : T("calendar.others"), others) }
                    footer(table)
                } else {
                    Text(T("rules.notVerified", region.phrase)).font(FangStyle.text(.body))
                }
            }
            .foregroundStyle(FangStyle.ink)
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .fangBackground()
        .navigationTitle(T("calendar.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .fangTopBar()
        // Der Name steht groß auf der Seite, in der Leiste stünde er doppelt.
        .toolbar { ToolbarItem(placement: .principal) { Text(verbatim: "") } }
        .keepsFresh($now)
    }

    private func group(_ title: String?, _ rows: [Row]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let title { FangLabel(title).padding(.bottom, 8) }
            MonthInitialsRow()
            LazyVStack(spacing: 0) {
                ForEach(rows) { line($0) }
            }
        }
    }

    private var todayText: String {
        now.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: FangLanguage.locale))
    }

    /// Eine Art: Name, rechts der Stand heute, darunter das Jahr als Bahn, Schonzeit und Mindestmaß. Farbe nur, wenn heute etwas zu beachten ist.
    private func line(_ row: Row) -> some View {
        let status = statusText(row.verdict, proven: row.proven)
        let segments = SeasonBandMath.segments(row.rule.seasons)
        let area = SeasonBandMath.areaSegments(row.rule.seasons)
        return VStack(alignment: .leading, spacing: 4) {
            FangStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(row.species.title).font(FangStyle.text(.body, bold: true)).wholeWords(row.species.title)
                Spacer(minLength: 0)
                if !status.isEmpty {
                    Text(status).font(FangStyle.text(.subheadline, bold: true)).foregroundStyle(tint(row))
                }
            }
            if !segments.isEmpty || !area.isEmpty {
                SeasonBand(segments: segments, areaSegments: area, today: SeasonBandMath.middle(MonthDay(date: now)))
            }
            Text(seasonText(row.rule, proven: row.proven)).font(FangStyle.text(.subheadline)).foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
            if let size = sizeText(row.rule) {
                Text(size).font(FangStyle.text(.subheadline)).foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if row.marked {
                Text(T("plan.status.unproven")).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
        .accessibilityElement(children: .combine)
    }

    private func footer(_ table: RegionTable) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("calendar.unlisted"))
            if let scope = table.scopeNote { Text(T(scope)) }
            Text(T("rules.stricter"))
        }
        .font(FangStyle.text(.footnote))
        .foregroundStyle(FangStyle.sub)
    }

    private func sizeText(_ rule: FishRule) -> String? {
        guard let min = rule.minSizeCm else { return nil }
        if let max = rule.maxSizeCm { return T("rules.window", min.whole, CatchInsights.cm(max)) }
        return T("calendar.min", CatchInsights.cm(min))
    }

    private func tint(_ row: Row) -> Color {
        switch row.verdict {
        case .protected, .closedSeason: return FangStyle.bad
        case .checkArea: return FangStyle.warn
        default: return FangStyle.sub
        }
    }

    private func seasonText(_ rule: FishRule, proven: Bool) -> String {
        guard !rule.seasons.isEmpty else { return proven ? T("calendar.noSeason") : T("calendar.noSeason.table") }
        return rule.seasons.map { season in
            season.area == nil ? season.text : T("calendar.areaOnly", season.text)
        }.joined(separator: ", ")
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
