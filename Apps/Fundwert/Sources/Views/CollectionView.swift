import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import PhotoCore

/// Die Sammlung: eine große Zahl, darunter die Stücke nach Zeit oder Art geordnet; Möbel als eigener Bereich.
struct CollectionView: View {
    @Query(filter: #Predicate<Find> { $0.inCollection == true }, sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    @Query(sort: \Piece.createdAt, order: .reverse) private var pieces: [Piece]
    /// timeline | category | furniture
    @AppStorage("fundwert.collectionMode") private var mode = "timeline"
    @State private var showGuide = false
    @AppStorage("fundwert.sort") private var sortRaw = Valuation.SortOrder.newest.rawValue
    @Environment(\.modelContext) private var context
    @State private var backupItem: BackupItem?
    @State private var showImporter = false
    @State private var backupMessage: String?
    @State private var shotFind: Find?
    @State private var shotPiece: Piece?
    @State private var searchText = ""
    @AppStorage("fundwert.shelf") private var shelf = ""
    @State private var exportItem: BackupItem?

    private var sortOrder: Valuation.SortOrder { Valuation.SortOrder(rawValue: sortRaw) ?? .newest }
    private var sortedFinds: [Find] { Valuation.sorted(finds, by: sortOrder) }
    /// Was Zeitstrahl und Arten zeigen: nach Regal und Suche gefiltert.
    private var visibleFinds: [Find] { Valuation.filtered(sortedFinds, shelf: shelf, search: searchText) }
    private var shelves: [String] { Valuation.shelves(of: finds) }
    let onScan: () -> Void
    var onFurniture: () -> Void = {}
    var onSplit: () -> Void = {}
    @Query private var heirs: [Heir]

    private var totals: Valuation.Totals { Valuation.totals(of: finds) }

    var body: some View {
        NavigationStack {
            Group {
                if finds.isEmpty && pieces.isEmpty {
                    EmptyStateView(systemImage: "building.columns", title: T("collection.empty.title"),
                                   message: T("collection.empty.body"), actionTitle: T("scan.button"), action: onScan)
                        .frame(maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            summary
                            RegisterTabs(selection: $mode, tabs: [
                                ("timeline", T("collection.timeline")),
                                ("category", T("collection.byCategory")),
                                ("furniture", T("collection.furniture"))
                            ])
                            if mode != "furniture" { shelfBar }
                            if mode != "furniture" && visibleFinds.isEmpty && !finds.isEmpty {
                                Text(searchText.isEmpty ? T("search.none", shelf) : T("search.none", searchText))
                                    .font(InvFont.text(17)).foregroundStyle(Inv.blue)
                            }
                            switch mode {
                            case "category": categories
                            case "furniture": furniture
                            default: timeline
                            }
                            VStack(spacing: 0) {
                                Rectangle().fill(Inv.line).frame(height: 1)
                                Button(action: onSplit) { InvZeile(title: T("split.row")) }.buttonStyle(.plain)
                            }
                            if mode != "furniture", !finds.isEmpty {
                                Text(T("collection.total.hint")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(.horizontal, Inv.edge)
                        .padding(.bottom, 24)
                    }
                }
            }
            .background(Inv.paper.ignoresSafeArea())
            .navigationTitle(T("tab.collection"))
            .navigationBarTitleDisplayMode(.inline)
            .solidHeader()
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .automatic), prompt: T("search.prompt"))
            .sheet(item: $exportItem, onDismiss: Ablage.clear) { item in ShareSheet(items: [item.url]) }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        if !finds.isEmpty || !pieces.isEmpty {
                            Picker(T("sort.title"), selection: $sortRaw) {
                                ForEach(Valuation.SortOrder.allCases) { Text($0.title).tag($0.rawValue) }
                            }
                            ShareLink(item: Valuation.inventory(of: sortedFinds, furniture: pieces), subject: Text(T("inventory.subject"))) {
                                Label(T("inventory.share"), systemImage: "list.bullet.rectangle.portrait")
                            }
                            if !finds.isEmpty {
                                Button { exportPDF() } label: { Label(T("export.pdf.collection"), systemImage: "doc.richtext") }
                            }
                            Button { exportCSV() } label: { Label(T("export.csv"), systemImage: "tablecells") }
                            Button { makeBackup() } label: { Label(T("backup.make"), systemImage: "externaldrive.badge.plus") }
                        }
                        Button { showImporter = true } label: { Label(T("backup.restore"), systemImage: "externaldrive.badge.checkmark") }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .accessibilityLabel(T("collection.more"))
                }
            }
            .navigationDestination(item: $shotFind) { FindDetailView(find: $0) }
            .navigationDestination(item: $shotPiece) { PieceDetailView(piece: $0) }
            .onAppear {
                // Nur für automatische Bildschirmfotos: `-shotDetail YES` öffnet das neueste Stück, `-shotPiece YES` das neueste Möbel.
                if UserDefaults.standard.bool(forKey: "shotPiece"), shotPiece == nil { shotPiece = pieces.first }
                if UserDefaults.standard.bool(forKey: "shotDetail"), shotFind == nil { shotFind = sortedFinds.first }
            }
            .sheet(item: $backupItem, onDismiss: Ablage.clear) { item in
                BackupShareSheet(url: item.url, count: item.count)
                    .presentationDetents([.medium, .large])
            }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json]) { result in
                restoreBackup(result)
            }
            .alert(T("backup.title"), isPresented: Binding(get: { backupMessage != nil }, set: { if !$0 { backupMessage = nil } })) {
                Button(T("common.ok")) {}
            } message: {
                Text(backupMessage ?? "")
            }
        }
    }

    /// Eine große Zahl und eine Zeile. Alles andere steht im Menü oben rechts.
    private var summary: some View {
        VStack(alignment: .leading, spacing: 4) {
            if mode == "furniture" {
                let sum = Selling.summary(of: pieces)
                if sum.high > 0 {
                    WertZahl(estimate: PriceEstimate(low: sum.low, typical: sum.typical, high: sum.high, currency: sum.currency), size: 48)
                    Text(T("furniture.total")).font(InvFont.text(17)).foregroundStyle(Inv.blue)
                }
                if sum.unclear > 0 { StatusPunkt(text: TZ("collection.unclear", sum.unclear, sum.unclear), color: Inv.warn) }
                if sum.foreign > 0 { StatusPunkt(text: TZ("collection.foreign", sum.foreign, sum.foreign), color: Inv.warn) }
            } else {
                if totals.count > 0 { WertZahl(estimate: totals.estimate, size: 48) }
                Text(Valuation.countLine(pieces: finds.count, totals: totals)).font(InvFont.text(17)).foregroundStyle(Inv.blue)
                if totals.unclearCount > 0 {
                    StatusPunkt(text: TZ("collection.unclear", totals.unclearCount, totals.unclearCount), color: Inv.warn)
                }
                if totals.foreignCount > 0 {
                    StatusPunkt(text: TZ("collection.foreign", totals.foreignCount, totals.foreignCount), color: Inv.warn)
                }
            }
        }
        .padding(.top, 4)
    }

    /// Regale als ruhige Auswahl über der Liste (nur wenn es Regale gibt).
    @ViewBuilder
    private var shelfBar: some View {
        if !shelves.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach([""] + shelves, id: \.self) { name in
                        let selected = shelf == name
                        Button { shelf = name } label: {
                            Text(name.isEmpty ? T("shelf.all") : name)
                                .font(InvFont.text(15, relativeTo: .subheadline, weight: selected ? .semibold : .regular))
                                .foregroundStyle(selected ? Inv.paper : Inv.ink)
                                .padding(.horizontal, 16)
                                .frame(minHeight: 36)
                                .background(selected ? Inv.ink : Inv.card, in: Capsule())
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
            }
            .onAppear { if !shelf.isEmpty && !shelves.contains(shelf) { shelf = "" } }
        }
    }

    private func exportPDF() {
        if let url = PDFReport.collection(visibleFinds) { exportItem = BackupItem(url: url) } else { backupMessage = T("export.failed") }
    }

    private func exportCSV() {
        do {
            // Im Bereich „Möbel“ die Tabelle der Möbel, sonst die der Stücke.
            let furniture = mode == "furniture" || finds.isEmpty
            let url = try Ablage.file(T("export.pdf.collection.file") + (furniture ? " " + T("collection.furniture") : "") + ".csv")
            let table = furniture ? Selling.exportCSV(pieces) : Valuation.csv(of: visibleFinds)
            try Valuation.csvFile(table).write(to: url, options: .atomic)
            exportItem = BackupItem(url: url)
        } catch {
            backupMessage = T("export.failed")
        }
    }

    private func makeBackup() {
        do {
            // Alle Stücke sichern, auch gemerkte Flohmarkt-Funde, die nicht in der Sammlung liegen.
            let all = try context.fetch(FetchDescriptor<Find>())
            backupItem = BackupItem(url: try Backup.write(all, pieces: pieces, heirs: heirs), count: all.count + pieces.count)
        } catch {
            backupMessage = T("backup.failed")
        }
    }

    private func restoreBackup(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { backupMessage = T("backup.failed"); return }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        do {
            let file = try Backup.decode(Data(contentsOf: url))
            let existing = Set((try? context.fetch(FetchDescriptor<Find>()))?.map(\.id) ?? [])
                .union((try? context.fetch(FetchDescriptor<Piece>()))?.map(\.id) ?? [])
            let added = Backup.restore(file, existing: existing, into: context)
            try? context.save()
            backupMessage = added == 0 ? T("backup.restored.none") : TZ("backup.restored", added, added)
        } catch {
            backupMessage = T("backup.failed")
        }
    }

    /// Nach Jahrhunderten, älteste zuerst.
    private var timeline: some View {
        VStack(alignment: .leading, spacing: 20) {
            ForEach(Valuation.eras(of: visibleFinds)) { era in
                group(era.title, nil, era.finds)
            }
        }
    }

    private func group(_ title: String, _ value: String?, _ items: [Find]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                CatalogHeading(title)
                Spacer(minLength: 8)
                if let value {
                    Text(value).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue).monospacedDigit()
                }
            }
            ForEach(items) { find in
                NavigationLink { FindDetailView(find: find) } label: { FindRow(find: find) }
                    .buttonStyle(.plain)
            }
        }
    }

    /// Bereich Möbel: behalten, herrichten oder verkaufen, mit eigener Rechnung je Stück.
    private var furniture: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(spacing: 0) {
                ForEach(pieces) { piece in
                    NavigationLink { PieceDetailView(piece: piece) } label: { PieceRow(piece: piece) }
                        .buttonStyle(.plain)
                }
                Button { showGuide = true } label: { InvZeile(title: T("furniture.guide")) }.buttonStyle(.plain)
            }
            Button(T("furniture.scan"), action: onFurniture).buttonStyle(.secondary)
            Text(T("furniture.lead")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
        }
        .sheet(isPresented: $showGuide) { FurnitureGuideView() }
    }

    private var categories: some View {
        let groups = Dictionary(grouping: visibleFinds) { $0.analysis?.object.category ?? "other" }
        let keys: [String] = groups.keys.sorted { lhs, rhs in
            let l = groups[lhs]?.count ?? 0, r = groups[rhs]?.count ?? 0
            return l != r ? l > r : lhs < rhs
        }
        return VStack(alignment: .leading, spacing: 20) {
            ForEach(keys, id: \.self) { key in
                let items = groups[key] ?? []
                let sum = Valuation.totals(of: items)
                group(T("cat.\(ObjectFacts.categories.contains(key) ? key : "other")"),
                      sum.count > 0 ? Money.span(sum.estimate) : nil, items)
            }
        }
    }
}

/// Die fertige Sicherungsdatei zum Ablegen in „Dateien“ oder Verschicken an sich selbst.
struct BackupShareSheet: View {
    let url: URL
    let count: Int

    var body: some View {
        ScrollView { VStack(alignment: .leading, spacing: 14) {
            Text(T("backup.ready")).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(TZ("backup.ready.body", count, count)).font(InvFont.text(17)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("backup.hint")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Inv.edge)
        .padding(.top, 12)
        .frame(maxWidth: .infinity, alignment: .topLeading) }
        .safeAreaInset(edge: .bottom) {
            KnopfLeiste { ShareLink(item: url) { Text(T("backup.save")) }.buttonStyle(.primary) }
        }
        .background(Inv.paper.ignoresSafeArea())
    }
}

/// Fertige Sicherungsdatei (für `.sheet(item:)`).
struct BackupItem: Identifiable {
    let url: URL
    /// Zahl der Stücke in der Sicherung.
    var count = 0
    var id: String { url.path }
}

/// Flohmarkt-Werkzeug (D5): eine große Zahl mit sofort offener Zifferntastatur, ein Knopf, darunter die bisherigen Funde.
struct FleaMarketView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Find> { $0.askingPrice > 0 }, sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    @State private var priceText = ""
    @FocusState private var priceFocused: Bool
    let onCheck: (Double) -> Void

    private var price: Double { SoldItems.parse(priceText) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("flea.lead")).font(InvFont.text(17)).foregroundStyle(Inv.blue)
                            .fixedSize(horizontal: false, vertical: true)
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            TextField("0", text: $priceText)
                                .keyboardType(.decimalPad)
                                .focused($priceFocused)
                                .font(InvFont.wert(64))
                                .foregroundStyle(Inv.ink)
                                .tint(Inv.stamp)
                                .fixedSize(horizontal: true, vertical: false)
                                .accessibilityLabel(T("flea.price.label"))
                            Text(Self.currencySymbol).font(InvFont.wert(40)).foregroundStyle(Inv.blue)
                            Spacer(minLength: 0)
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { priceFocused = true }
                    }
                    Button(T("flea.check")) {
                        priceFocused = false
                        onCheck(price)
                    }
                    .buttonStyle(.primary)
                    .disabled(price < 1)
                    if finds.isEmpty {
                        Text(T("flea.tips.2")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        VStack(alignment: .leading, spacing: 0) {
                            CatalogHeading(T("flea.history"))
                            ForEach(finds) { find in
                                NavigationLink { FindDetailView(find: find) } label: { FleaRow(find: find) }
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, Inv.edge)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Inv.paper.ignoresSafeArea())
            .navigationTitle(T("tab.flea"))
            .navigationBarTitleDisplayMode(.inline)
            .solidHeader()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
            .task {
                // Kurz warten, bis das Blatt steht; dann ist die Zifferntastatur sofort offen.
                try? await Task.sleep(nanoseconds: 350_000_000)
                priceFocused = true
            }
        }
    }

    /// Zeichen der Währung, in der auch geschätzt wird (Land des iPhones).
    static var currencySymbol: String { Markt.symbol() }
}

/// Flohmarkt-Fund mit Urteil zum verlangten Preis: Name, Punkt mit Satz, rechts der Preis.
struct FleaRow: View {
    let find: Find

    var body: some View {
        StueckZeile(photo: find.photo, symbol: find.analysis?.object.categorySymbol ?? "shippingbox") {
            Text(find.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                .lineLimit(3).multilineTextAlignment(.leading)
            if let call = Valuation.priceCall(for: find) {
                StatusPunkt(text: T("flea.status.\(call.rawValue)"), color: call.color)
                    .multilineTextAlignment(.leading)
            }
        } ende: { _ in
            Text(Money.format(find.paidPrice > 0 ? find.paidPrice : find.askingPrice, currency: currency))
                .font(InvFont.text(17)).foregroundStyle(Inv.ink).monospacedDigit()
            Text(find.paidPrice > 0 ? T("flea.row.bought") : T("flea.row.skipped"))
                .font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
        }
    }

    private var currency: String { find.analysis?.value.normalized.currency ?? "EUR" }
}

/// Profil mit den gemeinsamen Einstellungen auf dem Grund der App.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @State private var deleteFailed = false

    /// Nur für automatische Bildschirmfotos: `-shotBottom YES` stellt die unteren Abschnitte nach oben (eine Liste lässt sich
    /// beim Start nicht zuverlässig ans Ende rollen).
    private static var order: [CoreSettingsLayout.Block] {
        UserDefaults.standard.bool(forKey: "shotBottom") ? [.privacy, .help, .legal, .app, .subscription]
            : [.subscription, .app, .privacy, .help, .legal]
    }

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: Self.order, titles: [.legal: ""]),
                             onDeleteAllData: deleteAll) {
                Section {
                    LanguagePicker()
                    NavigationLink { BadgesScreen() } label: {
                        HStack {
                            Text(T("collection.badges"))
                            Spacer()
                            Text("\(badges.unlocked.count)/\(badges.all.count)").foregroundStyle(Inv.blue).monospacedDigit()
                        }
                    }
                } header: {
                    Text(T("profile.app"))
                } footer: {
                    Text(T("profile.language.footer") + "\n\n" + T("profile.independent"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(Inv.paper.ignoresSafeArea())
            .navigationTitle(T("tab.profile"))
            .navigationBarTitleDisplayMode(.inline)
            .solidHeader()
            .alert(T("delete.failed"), isPresented: $deleteFailed) { Button(T("common.ok")) {} }
        }
    }

    private func deleteAll() {
        do { try Loeschen.alles(context: context, badges: badges) } catch { deleteFailed = true }
    }
}

/// Auszeichnungen als eigene Seite: ruhige Liste statt Kreise.
struct BadgesScreen: View {
    @Environment(BadgeStore.self) private var badges

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(badges.all) { badge in
                    let unlocked = badges.isUnlocked(badge.id)
                    HStack(spacing: 14) {
                        Image(systemName: unlocked ? "checkmark.circle.fill" : "circle")
                            .font(.title3).foregroundStyle(unlocked ? Inv.stamp : Inv.blue)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(badge.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(unlocked ? Inv.ink : Inv.blue)
                            Text(badge.detail).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 12)
                    .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(unlocked ? .isSelected : [])
                }
            }
            .padding(.horizontal, Inv.edge)
            .padding(.bottom, 24)
        }
        .background(Inv.paper.ignoresSafeArea())
        .navigationTitle(T("collection.badges"))
        .navigationBarTitleDisplayMode(.inline)
        .solidHeader()
    }
}
