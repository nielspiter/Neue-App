import SwiftUI
import SwiftData
import PhotoCore

/// Das Fangbuch: Suche, Arten als Textreiter („Alle 12, Rotauge 3 …“), darunter das Lineal von 0 bis 100 cm und die Fänge nach Monat.
/// Auf jeder Trennlinie liegt die Länge im Maßstab dieses Lineals. Wischen löscht wie bisher.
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
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        FangTitle(text: T("tab.log"), size: 22).padding(.horizontal, FangStyle.gutter)
                        EmptyTape(title: T("log.empty.title"), message: T("log.empty.body"), actionTitle: T("scan.button"), action: onScan)
                        FangLink(title: T("manual.button")) { showManual = true }.padding(.horizontal, FangStyle.gutter)
                    }
                    .padding(.top, 12)
                    .padding(.bottom, FangStyle.dockOverhang + 24)
                }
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
        .alert(T("detail.delete.ask", deletion.name), isPresented: Binding(get: { deletion.isAsking }, set: { if !$0 { deletion.cancel() } }),
               presenting: deletion.item) { asked in
            Button(T("detail.delete"), role: .destructive) {
                do { try deletion.confirm(asked, in: context) } catch { deleteFailed = true }
            }
            Button(T("common.cancel"), role: .cancel) { deletion.cancel() }
        } message: { _ in
            Text(deletion.info)
        }
        .alert(T("delete.failed.title"), isPresented: $deleteFailed) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("delete.failed.body"))
        }
        .sheet(isPresented: $showManual) { ManualEntryView() }
        .toolbar {
            ToolbarItem(placement: .principal) { Text(verbatim: "") }
            if !catches.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(T("backup.title")) { showBackup = true }
                }
            }
        }
    }

    private var list: some View {
        ScrollViewReader { proxy in
            List {
                Group {
                    FangTitle(text: T("tab.log"), size: 22)
                    searchField.padding(.top, 14)
                    filterTabs.padding(.top, 4)
                }
                .fangRow()
                MeasureTape(top: TapeMath.standard)
                    .fangRow(wide: true)
                ForEach(days) { day in
                    if day.startsMonth {
                        monthHeader(day.id, first: day.id == days.first?.id).fangRow()
                    }
                    ForEach(day.items) { item in
                        Button { opened = item } label: {
                            CatchRow(item: item, detail: CatchTable.whenText(item.date), showsLine: true)
                        }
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
                FangLink(title: T("manual.button")) { showManual = true }
                    .padding(.top, 12)
                    .fangRow()
                Text(T("log.export.hint"))
                    .font(FangStyle.text(.footnote))
                    .foregroundStyle(FangStyle.sub)
                    .padding(.top, 4)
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
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .frame(minHeight: 44)
        .background(FangStyle.shade, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    /// Arten als Textreiter: „Alle 12, Rotauge 3 …“, die gewählte in Petrol.
    private var filterTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 22) {
                tab(T("log.chip.all") + " \(catches.count)", selected: speciesFilter == nil) { speciesFilter = nil }
                ForEach(CatchInsights.records(catches)) { record in
                    tab("\(record.name) \(record.count)", selected: speciesFilter == record.key) {
                        speciesFilter = speciesFilter == record.key ? nil : record.key
                    }
                }
            }
        }
    }

    private func tab(_ text: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .font(FangStyle.font(15, selected ? .semibold : .regular))
                .foregroundStyle(selected ? FangStyle.chartreuse : FangStyle.sub)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    /// „Juni“, in anderen Jahren mit Jahreszahl.
    private func monthHeader(_ date: Date, first: Bool) -> some View {
        let sameYear = Calendar.current.isDate(date, equalTo: FangClock.now, toGranularity: .year)
        let style = sameYear ? Date.FormatStyle.dateTime.month(.wide) : Date.FormatStyle.dateTime.month(.wide).year()
        return Text(date.formatted(style.locale(FangLanguage.locale)))
            .font(FangStyle.font(15, .semibold))
            .foregroundStyle(FangStyle.sub)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, first ? 14 : 22)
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
    /// `wide` = bis an den Bildschirmrand (Lineal).
    func fangRow(wide: Bool = false) -> some View {
        let side: CGFloat = wide ? 0 : FangStyle.gutter
        return listRowInsets(EdgeInsets(top: 0, leading: side, bottom: 0, trailing: side))
            .listRowSeparator(.hidden)
            .listRowBackground(FangStyle.paper)
    }
}
