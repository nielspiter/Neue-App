import SwiftUI
import SwiftData
import PhotoCore

/// Das Fangbuch: Suche, Arten als Textreiter („Alle 12, Rotauge 3 …“), darunter die Fänge nach Monat: je Zeile das eigene Foto (ohne Foto die Zeichnung der Art), rechts die Länge und unten dieselbe als Linie im gemeinsamen Maßstab. Wischen löscht.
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
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let onScan: () -> Void
    /// `true`: aus „Heute“ oder „Ich“ geöffnet (dort gibt es schon einen Navigationsstapel).
    var embedded = false
    /// Auf einer schon geöffneten Seite öffnen sich Fang und Sicherung als Schritt im Pfad des Stapels. Nur als eigener Reiter, an der Wurzel
    /// ihres Stapels, öffnet die Seite sie selbst.
    var onEntry: ((Catch) -> Void)?
    var onBackup: (() -> Void)?

    private var filtered: [Catch] {
        // Gleiche Gruppen wie in den Rekorden (unbestätigte Arten bilden eine eigene Gruppe).
        let bySpecies = speciesFilter.map { key in catches.filter { CatchInsights.groupKey($0) == key } } ?? catches
        return CatchInsights.search(bySpecies, for: search)
    }

    /// Maßstab der Längenlinien: der längste Fisch der Liste.
    private var longest: Double { filtered.map(\.lengthCm).max() ?? 0 }

    private var days: [LogPage.Day] { LogPage.days(filtered) }

    var body: some View {
        if LookVariant.shown(lookRaw) == .bold { boldPage } else { classicPage }
    }

    /// Neue Gestaltung: Fotos groß im Wechsel (`BoldLog`). Die Wege hinaus sind dieselben.
    @ViewBuilder private var boldPage: some View {
        let page = BoldLog(catches: catches, isTab: !embedded, onScan: onScan, onManual: { showManual = true },
                           onOpen: { if let onEntry { onEntry($0) } else { opened = $0 } },
                           onBackup: { if let onBackup { onBackup() } else { showBackup = true } })
            .sheet(isPresented: $showManual) { ManualEntryView() }
        if embedded {
            page
        } else {
            NavigationStack { page.modifier(LogOwnPages(isOn: true, opened: $opened, showBackup: $showBackup)) }
        }
    }

    @ViewBuilder private var classicPage: some View {
        if embedded {
            content.fangSubpage(T("tab.log")) { backupLink }
        } else {
            NavigationStack {
                content
                    .fangTopBar(line: false)
                    .navigationTitle(T("tab.log"))
                    .toolbar(.hidden, for: .navigationBar)
            }
        }
    }

    @ViewBuilder private var backupLink: some View {
        if !catches.isEmpty { FangLink(title: T("backup.title")) { if let onBackup { onBackup() } else { showBackup = true } } }
    }

    /// Als Reiter ohne Kopfzeile steht der Titel groß auf der Seite.
    @ViewBuilder private var ownTitle: some View {
        if !embedded {
            VStack(alignment: .leading, spacing: 0) {
                FangTabTitle(text: T("tab.log"), onScan: onScan)
                backupLink
            }
        }
    }

    private var content: some View {
        Group {
            if catches.isEmpty {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        ownTitle.padding(.horizontal, FangStyle.gutter)
                        EmptyTape(title: T("log.empty.title"), message: T("log.empty.body"), actionTitle: T("scan.button"), action: onScan)
                        FangLink(title: T("manual.button")) { showManual = true }.padding(.horizontal, FangStyle.gutter)
                    }
                    .padding(.top, 12)
                    .padding(.bottom, 24)
                }
            } else {
                list
            }
        }
        .fangBackground()
        .modifier(LogOwnPages(isOn: !embedded, opened: $opened, showBackup: $showBackup))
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
    }

    private var list: some View {
        ScrollViewReader { proxy in
            List {
                Group {
                    ownTitle
                    FangSearchField(text: $search, prompt: T("log.search")).padding(.top, 14)
                }
                .fangRow()
                filterTabs
                    .padding(.top, 4)
                    .fangRow(wide: true)
                ForEach(days) { day in
                    if day.startsMonth {
                        monthHeader(day.id, first: day.id == days.first?.id).fangRow()
                    }
                    ForEach(day.items) { item in
                        Button { if let onEntry { onEntry(item) } else { opened = item } } label: {
                            CatchRow(item: item, detail: CatchTable.whenText(item.date, calendar: item.clock), longest: longest)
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
                Color.clear.frame(height: 24).fangRow()
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .environment(\.defaultMinListRowHeight, 1)
            // Neue und gelöschte Zeilen gleiten an ihren Platz.
            .animation(FangMotion.quick, value: catches.count)
            .onAppear {
                if ScreenshotSupport.shotFocus == "logEnd" { proxy.scrollTo("logEnd", anchor: .bottom) }
            }
        }
    }

    /// Arten als Textreiter: „Alle 12, Rotauge 3 …“, die gewählte in Schriftfarbe.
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
            .padding(.horizontal, FangStyle.gutter)
        }
        // Die Reihe läuft bis zum Bildschirmrand und wird dort leiser: Man sieht, dass sie weitergeht.
        .mask {
            HStack(spacing: 0) {
                Rectangle()
                LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing).frame(width: 36)
            }
        }
    }

    private func tab(_ text: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .font(FangStyle.font(15, selected ? .semibold : .regular))
                .foregroundStyle(selected ? FangStyle.ink : FangStyle.sub)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    /// „Juni“, in anderen Jahren mit Jahreszahl.
    private func monthHeader(_ date: Date, first: Bool) -> some View {
        let sameYear = WaterTime.calendar.isDate(date, equalTo: FangClock.now, toGranularity: .year)
        let style = sameYear ? Date.FormatStyle.dateTime.month(.wide) : Date.FormatStyle.dateTime.month(.wide).year()
        return Text(date.formatted(style.locale(FangLanguage.locale).local(WaterTime.calendar)))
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

    static func days(_ catches: [Catch], calendar given: Calendar? = nil) -> [Day] {
        let calendar = given ?? WaterTime.calendar
        // Der Tag, an dem am Wasser gefangen wurde, auch wenn dort eine andere Uhr gilt.
        let groups = Dictionary(grouping: catches) { item -> Date in
            let day = (given ?? item.clock).dateComponents([.year, .month, .day], from: item.date)
            return calendar.date(from: day) ?? calendar.startOfDay(for: item.date)
        }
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
    /// `wide` = bis an den Bildschirmrand (Textreiter).
    func fangRow(wide: Bool = false) -> some View {
        let side: CGFloat = wide ? 0 : FangStyle.gutter
        return listRowInsets(EdgeInsets(top: 0, leading: side, bottom: 0, trailing: side))
            .listRowSeparator(.hidden)
            .listRowBackground(FangStyle.paper)
    }
}

/// Unterseiten, die das Fangbuch selbst öffnet. Aus, wenn der Stapel sie über seinen Pfad öffnet.
private struct LogOwnPages: ViewModifier {
    let isOn: Bool
    @Binding var opened: Catch?
    @Binding var showBackup: Bool

    func body(content: Content) -> some View {
        if isOn {
            content
                .navigationDestination(item: $opened) { item in CatchDetailView(item: item) }
                .navigationDestination(isPresented: $showBackup) { BackupView() }
        } else {
            content
        }
    }
}
