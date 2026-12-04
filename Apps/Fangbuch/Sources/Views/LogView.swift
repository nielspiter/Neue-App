import SwiftUI
import SwiftData
import PhotoCore

/// Das Fangbuch: alle Fänge nach Angeltagen, filterbar nach Art, mit Fangliste zum Teilen.
struct LogView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @Query(sort: \BlankDay.date, order: .reverse) private var blanks: [BlankDay]
    @State private var speciesFilter: String?
    @State private var showManual = false
    let onScan: () -> Void

    private var filtered: [Catch] {
        guard let speciesFilter else { return catches }
        // Gleiche Gruppen wie in den Rekorden (unbestätigte Arten bilden eine eigene Gruppe).
        return catches.filter { CatchInsights.groupKey($0) == speciesFilter }
    }

    private struct Day: Identifiable {
        let id: Date
        let items: [Catch]
        let blanks: [BlankDay]
    }

    /// Angeltage mit Fängen und (ohne Artfilter) Tage ohne Fang.
    private var days: [Day] {
        let calendar = Calendar.current
        let groups = Dictionary(grouping: filtered) { calendar.startOfDay(for: $0.date) }
        let blankGroups = speciesFilter == nil ? Dictionary(grouping: blanks) { calendar.startOfDay(for: $0.date) } : [:]
        let keys = Set(groups.keys).union(blankGroups.keys)
        return keys.sorted(by: >).map { Day(id: $0, items: groups[$0] ?? [], blanks: blankGroups[$0] ?? []) }
    }

    private var yearStats: FishingLog.DayStats {
        FishingLog.dayStats(catches: CatchInsights.thisYear(catches),
                            blanks: blanks.filter { Calendar.current.component(.year, from: $0.date) == year })
    }

    private var year: Int { Calendar.current.component(.year, from: .now) }

    var body: some View {
        NavigationStack {
            Group {
                if catches.isEmpty && blanks.isEmpty {
                    EmptyStateView(systemImage: "book.closed", title: T("log.empty.title"), message: T("log.empty.body"),
                                   actionTitle: T("scan.button"), action: onScan)
                } else {
                    list
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.log"))
            .sheet(isPresented: $showManual) { ManualEntryView() }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showManual = true } label: { Label(T("manual.title"), systemImage: "plus") }
                }
                if !catches.isEmpty {
                    ToolbarItem(placement: .topBarLeading) { filterMenu }
                    ToolbarItem(placement: .topBarTrailing) {
                        ShareLink(item: CatchInsights.seasonList(catches, year: year)) {
                            Label(T("log.export"), systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
    }

    private var list: some View {
        ScrollViewReader { proxy in
        List {
            Section {
                HStack(spacing: 10) {
                    StatTile(value: "\(CatchInsights.thisYear(catches).count)", label: T("log.stat.year"), systemImage: "fish.fill")
                    StatTile(value: "\(yearStats.total)", label: T("log.stat.days"), systemImage: "calendar")
                    StatTile(value: "\(Int((CatchInsights.releaseShare(catches) * 100).rounded())) %", label: T("log.stat.released"), systemImage: "arrow.uturn.backward")
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
            ForEach(days) { group in
                let items = group.items
                Section {
                    ForEach(items) { item in
                        NavigationLink { CatchDetailView(item: item) } label: { LogRow(item: item) }
                    }
                    .onDelete { offsets in delete(offsets.map { items[$0] }) }
                    ForEach(group.blanks) { blank in BlankRow(day: blank) }
                        .onDelete { offsets in deleteBlanks(offsets.map { group.blanks[$0] }) }
                } header: {
                    HStack {
                        Text(group.id.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                        Spacer()
                        Text(waters(items, group.blanks)).lineLimit(1)
                    }
                }
            }
            Section {
                Text(T("log.export.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .listRowBackground(Color.clear)
                    .id("logEnd")
            }
            // Platz für den schwebenden Foto-Knopf: die letzte Zeile lässt sich immer darüber schieben.
            Color.clear.frame(height: 72).listRowBackground(Color.clear)
        }
        .scrollContentBackground(.hidden)
        .onAppear {
            if ScreenshotSupport.shotFocus == "logEnd" { proxy.scrollTo("logEnd", anchor: .bottom) }
        }
        }
    }

    private var filterMenu: some View {
        Menu {
            Button {
                speciesFilter = nil
            } label: {
                menuLabel(T("log.filter.all"), selected: speciesFilter == nil)
            }
            ForEach(CatchInsights.records(catches)) { record in
                Button {
                    speciesFilter = record.key
                } label: {
                    menuLabel("\(record.name) (\(record.count))", selected: speciesFilter == record.key)
                }
            }
        } label: {
            Label(T("log.filter"), systemImage: speciesFilter == nil ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
        }
    }

    @ViewBuilder
    private func menuLabel(_ text: String, selected: Bool) -> some View {
        if selected {
            Label(text, systemImage: "checkmark")
        } else {
            Text(text)
        }
    }

    private func waters(_ items: [Catch], _ blankDays: [BlankDay]) -> String {
        var names = CatchInsights.waters(items)
        for blank in blankDays where !blank.water.isEmpty && !names.contains(blank.water) { names.append(blank.water) }
        return names.joined(separator: ", ")
    }

    private func deleteBlanks(_ items: [BlankDay]) {
        for item in items { context.delete(item) }
        try? context.save()
    }

    private func delete(_ items: [Catch]) {
        for item in items { context.delete(item) }
        try? context.save()
    }
}

/// Zeile für einen Angeltag ohne Fang.
struct BlankRow: View {
    @Environment(\.theme) private var theme
    let day: BlankDay

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Color.secondary.opacity(0.1)
                Image(systemName: "moon.zzz").foregroundStyle(.secondary)
            }
            .frame(width: 48, height: 48)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(T("log.blank")).font(theme.font(.body, weight: .semibold))
                Text(day.displayWater).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .accessibilityElement(children: .combine)
    }
}

/// Kompakte Zeile in der Liste.
struct LogRow: View {
    @Environment(\.theme) private var theme
    let item: Catch

    var body: some View {
        HStack(spacing: 12) {
            CatchThumbnail(item: item, size: 48)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.displaySpecies).font(theme.font(.body, weight: .semibold))
                Text("\(item.verdict.decision) · \(item.bait.title) · \(item.date.formatted(date: .omitted, time: .shortened))")
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(item.displayLength).font(theme.font(.body, weight: .bold)).monospacedDigit()
                Text(item.released ? T("result.log.released") : T("result.log.kept"))
                    .font(theme.font(.caption2))
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Vorschaubild eines Fangs (Foto oder Fisch-Zeichen) mit kleiner Ampel-Marke unten rechts.
struct CatchThumbnail: View {
    @Environment(\.theme) private var theme
    let item: Catch
    var size: CGFloat = 48

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Group {
                if let data = item.photo, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    ZStack {
                        theme.accent.opacity(0.12)
                        Image(systemName: "fish.fill").foregroundStyle(theme.accent)
                    }
                }
            }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            Image(systemName: item.verdict.symbol)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.white)
                .padding(3)
                .background(VerdictBanner.tint(item.verdict, theme: theme), in: Circle())
                .offset(x: 4, y: 4)
        }
        .accessibilityLabel(item.verdict.decision)
    }
}
