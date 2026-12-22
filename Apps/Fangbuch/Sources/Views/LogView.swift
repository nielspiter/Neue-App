import SwiftUI
import SwiftData
import PhotoCore

/// Das Fangbuch (Entwurf v3 Fangbuch, Platz 1): großer Titel mit Messbrett-Leiste, Suche als Zeile, Arten als Textreiter
/// („Alle 41 · Barsch 14 …“), darunter die Fänge als linierte Tabelle nach Monat und Angeltag. Wischen löscht wie bisher.
struct LogView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @State private var speciesFilter: String?
    @State private var search = ""
    @State private var showManual = false
    @State private var opened: Catch?
    @State private var showBackup = false
    @State private var deletion = DeletionRequest()
    @State private var deleteFailed = false
    let onScan: () -> Void
    /// `true`: im Bereich „Ich“ geöffnet (dort gibt es schon einen Navigationsstapel).
    var embedded = false

    private var filtered: [Catch] {
        // Gleiche Gruppen wie in den Rekorden (unbestätigte Arten bilden eine eigene Gruppe).
        let bySpecies = speciesFilter.map { key in catches.filter { CatchInsights.groupKey($0) == key } } ?? catches
        return CatchInsights.search(bySpecies, for: search)
    }

    private var days: [LogPage.Day] { LogPage.days(filtered) }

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
                VStack(alignment: .leading, spacing: 16) {
                    FangTitle(text: T("tab.log"))
                    EmptyStateView(systemImage: "book.closed", title: T("log.empty.title"), message: T("log.empty.body"),
                                   actionTitle: T("scan.button"), action: onScan)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, FangStyle.gutter)
            } else {
                list
            }
        }
        .fangBackground()
        .navigationTitle(T("tab.log"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .fangTopBar()
        .navigationDestination(item: $opened) { item in CatchDetailView(item: item) }
        .navigationDestination(isPresented: $showBackup) { BackupView() }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: Binding(get: { deletion.isAsking }, set: { if !$0 { deletion.cancel() } }),
                            titleVisibility: .visible, presenting: deletion.item) { asked in
            Button(T("detail.delete"), role: .destructive) {
                do { try deletion.confirm(asked, in: context) } catch { deleteFailed = true }
            }
            Button(T("common.cancel"), role: .cancel) { deletion.cancel() }
        }
        .alert(T("delete.failed.title"), isPresented: $deleteFailed) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("delete.failed.body"))
        }
        .sheet(isPresented: $showManual) { ManualEntryView() }
        .toolbar {
            ToolbarItem(placement: .principal) { Text(verbatim: "") }
            ToolbarItem(placement: .topBarTrailing) {
                Button { showManual = true } label: { Label(T("manual.title"), systemImage: "plus") }
            }
            if !catches.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showBackup = true } label: {
                        Label(T("backup.title"), systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
    }

    private var list: some View {
        ScrollViewReader { proxy in
            List {
                Group {
                    FangTitle(text: T("tab.log"))
                    searchField
                    filterTabs
                    CatchTableHeader()
                }
                .fangRow()
                ForEach(days) { day in
                    if day.startsMonth {
                        monthHeader(day.id).fangRow()
                    }
                    dayHeader(day).fangRow()
                    ForEach(day.items) { item in
                        Button { opened = item } label: { CatchTableRow(item: item) }
                            .buttonStyle(.plain)
                            .fangRow()
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(T("detail.delete")) { deletion.ask(item) }
                                    .tint(FangStyle.bad)
                            }
                    }
                }
                if days.isEmpty {
                    Text(T("log.none"))
                        .font(FangStyle.text(.subheadline))
                        .foregroundStyle(FangStyle.sub)
                        .padding(.vertical, 16)
                        .fangRow()
                }
                Text(T("log.export.hint"))
                    .font(FangStyle.text(.footnote))
                    .foregroundStyle(FangStyle.sub)
                    .padding(.top, 16)
                    .id("logEnd")
                    .fangRow()
                // Platz unter der letzten Zeile, damit sie sich immer über die Menüleiste schieben lässt.
                Color.clear.frame(height: 96).fangRow()
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .environment(\.defaultMinListRowHeight, 1)
            .onAppear {
                if ScreenshotSupport.shotFocus == "logEnd" { proxy.scrollTo("logEnd", anchor: .bottom) }
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(FangStyle.sub)
            TextField(T("log.search"), text: $search)
                .font(FangStyle.text(.body))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
            if !search.isEmpty {
                Button { search = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(FangStyle.sub) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.cancel"))
            }
        }
        .foregroundStyle(FangStyle.ink)
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
    }

    /// Arten als Textreiter: „Alle 41 · Barsch 14 …“, die gewählte unterstrichen.
    private var filterTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 20) {
                tab(T("log.chip.all") + " \(catches.count)", selected: speciesFilter == nil) { speciesFilter = nil }
                ForEach(CatchInsights.records(catches)) { record in
                    tab("\(record.name) \(record.count)", selected: speciesFilter == record.key) {
                        speciesFilter = speciesFilter == record.key ? nil : record.key
                    }
                }
            }
            .padding(.vertical, 6)
        }
    }

    private func tab(_ text: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .font(FangStyle.text(.subheadline, bold: true))
                .foregroundStyle(selected ? FangStyle.ink : FangStyle.sub)
                .padding(.vertical, 8)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(selected ? FangStyle.petrol : Color.clear).frame(height: 2)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func monthHeader(_ date: Date) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(date.formatted(.dateTime.month(.wide).year().locale(FangLanguage.locale)))
                .font(FangStyle.display(28, relativeTo: .title))
                .foregroundStyle(FangStyle.ink)
                .accessibilityAddTraits(.isHeader)
            Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair)
        }
        .padding(.top, 18)
    }

    private func dayHeader(_ day: LogPage.Day) -> some View {
        let waters = CatchInsights.waters(day.items).joined(separator: ", ")
        let date = day.id.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(FangLanguage.locale))
        let place = waters.isEmpty ? "" : " · " + waters
        return (Text(date).font(FangStyle.text(.subheadline, bold: true)) + Text(place).font(FangStyle.text(.subheadline)))
            .foregroundStyle(FangStyle.ink)
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 10)
            .padding(.bottom, 6)
            .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
    }

}

/// Seiten des Fangbuchs: Angeltage, neueste zuerst, mit Monatswechsel (reine Logik, getestet).
enum LogPage {
    struct Day: Identifiable {
        /// Beginn des Angeltags.
        let id: Date
        /// Fänge des Tages, neueste zuerst.
        let items: [Catch]
        /// Erster Tag eines neuen Monats in der Liste (darüber steht der Monat groß).
        let startsMonth: Bool
    }

    static func days(_ catches: [Catch], calendar: Calendar = .current) -> [Day] {
        let groups = Dictionary(grouping: catches) { calendar.startOfDay(for: $0.date) }
        var previous: DateComponents?
        return groups.keys.sorted(by: >).map { start -> Day in
            let month = calendar.dateComponents([.year, .month], from: start)
            defer { previous = month }
            let items = (groups[start] ?? []).sorted { $0.date > $1.date }
            return Day(id: start, items: items, startsMonth: month != previous)
        }
    }
}

private extension View {
    /// Zeile der Fangbuch-Liste ohne Systemrand, Trennlinie und Hintergrund: Linien zeichnet die Tabelle selbst.
    func fangRow() -> some View {
        listRowInsets(EdgeInsets(top: 0, leading: FangStyle.gutter, bottom: 0, trailing: FangStyle.gutter))
            .listRowSeparator(.hidden)
            .listRowBackground(FangStyle.paper)
    }
}
