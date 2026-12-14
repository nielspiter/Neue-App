import SwiftUI
import SwiftData
import PhotoCore

/// Das Fangbuch: alle Fänge nach Angeltagen, filterbar nach Art, mit Fangliste zum Teilen.
struct LogView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @State private var speciesFilter: String?
    @State private var search = ""
    @State private var showManual = false
    let onScan: () -> Void
    /// `true`: im Bereich „Ich“ geöffnet (dort gibt es schon einen Navigationsstapel).
    var embedded = false

    private var filtered: [Catch] {
        // Gleiche Gruppen wie in den Rekorden (unbestätigte Arten bilden eine eigene Gruppe).
        let bySpecies = speciesFilter.map { key in catches.filter { CatchInsights.groupKey($0) == key } } ?? catches
        return CatchInsights.search(bySpecies, for: search)
    }

    private struct Day: Identifiable {
        let id: Date
        let items: [Catch]
    }

    private var days: [Day] {
        let groups = Dictionary(grouping: filtered) { Calendar.current.startOfDay(for: $0.date) }
        return groups.keys.sorted(by: >).map { Day(id: $0, items: groups[$0] ?? []) }
    }

    private var year: Int { Calendar.current.component(.year, from: .now) }

    var body: some View {
        if embedded {
            content
        } else {
            NavigationStack { content }
        }
    }

    private var content: some View {
            Group {
                if catches.isEmpty {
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
                    ToolbarItem(placement: .topBarTrailing) {
                        ShareLink(item: CatchInsights.seasonList(catches, year: year)) {
                            Label(T("log.export"), systemImage: "square.and.arrow.up")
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
                    StatTile(value: "\(CatchInsights.fishingDays(CatchInsights.thisYear(catches)))", label: T("log.stat.days"), systemImage: "calendar")
                    StatTile(value: "\(Int((CatchInsights.releaseShare(catches) * 100).rounded())) %", label: T("log.stat.released"), systemImage: "arrow.uturn.backward")
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                filterChips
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
                } header: {
                    // Entwurf Fangbuch-A1: „Sonntag, 13. Dezember · Ammersee“.
                    Text([group.id.formatted(.dateTime.weekday(.wide).day().month(.wide)), waters(items)]
                        .filter { !$0.isEmpty }.joined(separator: " · "))
                        .lineLimit(1)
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
        .searchable(text: $search, prompt: T("log.search"))
        .onAppear {
            if ScreenshotSupport.shotFocus == "logEnd" { proxy.scrollTo("logEnd", anchor: .bottom) }
        }
        }
    }

    /// Entwurf Fangbuch-A1: Filter als Reihe „Alle 41 · Hecht 9 · Barsch 14 …“ statt eines Menüs.
    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(T("log.chip.all") + " \(catches.count)", selected: speciesFilter == nil) { speciesFilter = nil }
                ForEach(CatchInsights.records(catches)) { record in
                    chip("\(record.name) \(record.count)", selected: speciesFilter == record.key) {
                        speciesFilter = speciesFilter == record.key ? nil : record.key
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    private func chip(_ text: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .font(theme.font(.subheadline, weight: .semibold))
                .padding(.horizontal, 12).padding(.vertical, 7)
                .foregroundStyle(selected ? theme.onAccent : Color.primary)
                .background(selected ? theme.accent : Color.secondary.opacity(0.12), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func waters(_ items: [Catch]) -> String {
        CatchInsights.waters(items).joined(separator: ", ")
    }

    private func delete(_ items: [Catch]) {
        for item in items { context.delete(item) }
        try? context.save()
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
