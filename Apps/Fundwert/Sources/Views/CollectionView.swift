import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import PhotoCore

/// Die Sammlung: Gesamtwert, dann als Zeitstrahl nach Jahrhunderten oder nach Art geordnet.
struct CollectionView: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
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
                        VStack(alignment: .leading, spacing: 18) {
                            summary
                            // Platz 1 Sammlung: Karteikasten mit waagrechten Registern statt Segment-Schalter.
                            RegisterTabs(selection: $mode, tabs: [
                                ("timeline", T("collection.timeline")),
                                ("category", T("collection.byCategory")),
                                ("furniture", T("collection.furniture"))
                            ])
                            if mode != "furniture" { shelfBar }
                            if mode != "furniture" && visibleFinds.isEmpty && !finds.isEmpty {
                                Text(searchText.isEmpty ? T("search.none", shelf) : T("search.none", searchText))
                                    .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            }
                            switch mode {
                            case "category": categories
                            case "furniture": furniture
                            default: timeline
                            }
                            SectionHeader(T("collection.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                            Card { BadgeGrid(store: badges) }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                    }
                }
            }
            .background(Inv.paper.ignoresSafeArea())
            .navigationTitle(T("tab.collection"))
            .solidHeader()
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .automatic), prompt: T("search.prompt"))
            .sheet(item: $exportItem) { item in ShareSheet(items: [item.url]) }
            .toolbar {
                if mode != "furniture" && !(finds.isEmpty && pieces.isEmpty) {
                    // Aufnahme oben in der Leiste statt schwebend über der Liste (Möbel haben einen eigenen Knopf).
                    ToolbarItem(placement: .topBarLeading) {
                        Button(action: onScan) { Label(T("scan.button"), systemImage: "camera.fill") }
                            .labelStyle(.titleAndIcon)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        if !finds.isEmpty || !pieces.isEmpty {
                            Picker(T("sort.title"), selection: $sortRaw) {
                                ForEach(Valuation.SortOrder.allCases) { Text($0.title).tag($0.rawValue) }
                            }
                            ShareLink(item: Valuation.inventory(of: sortedFinds), subject: Text(T("inventory.subject"))) {
                                Label(T("inventory.share"), systemImage: "list.bullet.rectangle.portrait")
                            }
                            Button { exportPDF() } label: { Label(T("export.pdf.collection"), systemImage: "doc.richtext") }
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
            .onAppear {
                // Nur für automatische Bildschirmfotos: `-shotDetail YES` öffnet das neueste Stück.
                if UserDefaults.standard.bool(forKey: "shotDetail"), shotFind == nil { shotFind = sortedFinds.first }
            }
            .sheet(item: $backupItem) { item in
                BackupShareSheet(url: item.url, count: finds.count + pieces.count)
                    .presentationDetents([.medium])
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

    private var summary: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("collection.total")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                Text(Money.range(totals.estimate.normalized))
                    .font(InvFont.mono(26, relativeTo: .title2, bold: true))
                    .foregroundStyle(Inv.stamp)
                    .minimumScaleFactor(0.7).lineLimit(1)
                HStack(spacing: 10) {
                    StatTile(value: "\(totals.count)", label: T("collection.pieces"), systemImage: "square.grid.2x2.fill")
                    // Antippen öffnet das erste Stück mit offener Prüfung.
                    let open = Valuation.openChecks(sortedFinds)
                    Button { shotFind = open.first } label: {
                        StatTile(value: "\(open.count)", label: T("collection.openChecks"), systemImage: "checklist")
                    }
                    .buttonStyle(.plain)
                    .disabled(open.isEmpty)
                    .accessibilityHint(T("collection.openChecks.hint"))
                    StatTile(value: "\(totals.appraisedCount)", label: T("collection.appraised"), systemImage: "building.columns.fill")
                }
                Text(T("collection.total.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                if totals.unclearCount > 0 {
                    Label(T("collection.unclear", totals.unclearCount), systemImage: "questionmark.circle")
                        .font(theme.font(.footnote, weight: .semibold)).foregroundStyle(.orange)
                }
                HStack(spacing: 18) {
                    ShareLink(item: Valuation.inventory(of: sortedFinds), subject: Text(T("inventory.subject"))) {
                        Label(T("inventory.share"), systemImage: "list.bullet.rectangle.portrait")
                    }
                    Button { makeBackup() } label: { Label(T("backup.short"), systemImage: "externaldrive.badge.plus") }
                }
                .font(theme.font(.subheadline, weight: .semibold))
                .disabled(finds.isEmpty && pieces.isEmpty)
            }
        }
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
                                .font(theme.font(.subheadline, weight: selected ? .semibold : .regular))
                                .padding(.horizontal, 14).padding(.vertical, 8)
                                .frame(minHeight: 44)
                                .foregroundStyle(selected ? theme.onAccent : .primary)
                                .background(selected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.12)), in: Capsule())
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
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(T("export.pdf.collection.file") + ".csv")
        do {
            try Valuation.csv(of: visibleFinds).write(to: url, atomically: true, encoding: .utf8)
            exportItem = BackupItem(url: url)
        } catch {
            backupMessage = T("export.failed")
        }
    }

    private func makeBackup() {
        do { backupItem = BackupItem(url: try Backup.write(sortedFinds, pieces: pieces)) } catch { backupMessage = T("backup.failed") }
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
            backupMessage = T("backup.restored", added)
        } catch {
            backupMessage = T("backup.failed")
        }
    }

    /// Senkrechter Zeitstrahl: Jahrhundert als Marke links, Stücke rechts daneben.
    private var timeline: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Valuation.eras(of: visibleFinds)) { era in
                HStack(alignment: .top, spacing: 14) {
                    VStack(spacing: 0) {
                        Circle().fill(AppRecipe.brass).frame(width: 14, height: 14)
                            .overlay(Circle().stroke(Color.cardBackground, lineWidth: 3))
                        Rectangle().fill(AppRecipe.brass.opacity(0.4)).frame(width: 2)
                    }
                    .frame(width: 14)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(era.title).font(theme.heading(.title3)).accessibilityAddTraits(.isHeader)
                        ForEach(era.finds) { find in
                            NavigationLink { FindDetailView(find: find) } label: {
                                FindRow(find: find).padding(12).cardSurface()
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.bottom, 18)
                }
            }
        }
    }

    /// Bereich Möbel: behalten, herrichten oder verkaufen, mit eigener Rechnung je Stück.
    private var furniture: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: onFurniture) {
                Label(T("furniture.scan"), systemImage: "chair.lounge.fill")
            }
            .buttonStyle(.primary)
            Text(T("furniture.lead")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            if !pieces.isEmpty {
                // Möbel haben eine eigene Summe; die Summe oben zählt nur Fundstücke.
                let sum = Selling.summary(of: pieces)
                Card {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("furniture.total")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                        Text(Money.range(PriceEstimate(low: sum.low, typical: sum.typical, high: sum.high, currency: pieces.first?.analysis?.currency ?? "EUR").normalized))
                            .font(.system(.title3, design: .serif, weight: .bold)).monospacedDigit().foregroundStyle(theme.accent)
                        Text(T("furniture.total.hint", sum.count - sum.unclear - sum.sold))
                            .font(theme.font(.footnote)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            ForEach(pieces) { piece in
                NavigationLink { PieceDetailView(piece: piece) } label: {
                    PieceRow(piece: piece).padding(12).cardSurface()
                }
                .buttonStyle(.plain)
            }
            Button { showGuide = true } label: {
                Label(T("furniture.guide"), systemImage: "book.closed.fill")
                    .font(theme.font(.subheadline, weight: .semibold))
            }
            .sheet(isPresented: $showGuide) { FurnitureGuideView() }
        }
    }

    private var categories: some View {
        let groups = Dictionary(grouping: visibleFinds) { $0.analysis?.object.category ?? "other" }
        let keys: [String] = groups.keys.sorted { lhs, rhs in
            let l = groups[lhs]?.count ?? 0, r = groups[rhs]?.count ?? 0
            return l != r ? l > r : lhs < rhs
        }
        return VStack(alignment: .leading, spacing: 16) {
            ForEach(keys, id: \.self) { key in
                let items = groups[key] ?? []
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Label(T("cat.\(ObjectFacts.categories.contains(key) ? key : "other")"),
                              systemImage: items.first?.analysis?.object.categorySymbol ?? "shippingbox.fill")
                            .font(theme.heading(.headline))
                        Spacer()
                        Text(Money.range(Valuation.totals(of: items).estimate))
                            .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary).monospacedDigit()
                    }
                    ForEach(items) { find in
                        NavigationLink { FindDetailView(find: find) } label: {
                            FindRow(find: find).padding(12).cardSurface()
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

/// Die fertige Sicherungsdatei zum Ablegen in „Dateien“ oder Verschicken an sich selbst.
struct BackupShareSheet: View {
    @Environment(\.theme) private var theme
    let url: URL
    let count: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(T("backup.ready"), systemImage: "checkmark.seal.fill")
                .font(theme.heading(.title3)).foregroundStyle(theme.accent)
            Text(T("backup.ready.body", count)).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
            ShareLink(item: url) { Label(T("backup.save"), systemImage: "square.and.arrow.up") }
                .buttonStyle(.primary)
            Text(T("backup.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .screenBackground()
    }
}

/// Fertige Sicherungsdatei (für `.sheet(item:)`).
struct BackupItem: Identifiable {
    let url: URL
    var id: String { url.path }
}

/// Flohmarkt-Modus: Preis am Stand eingeben, ein Foto, sofort ein Urteil mit Gegenangebot.
struct FleaMarketView: View {
    @Environment(\.theme) private var theme
    @Query(filter: #Predicate<Find> { $0.askingPrice > 0 }, sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    @State private var priceText = ""
    @FocusState private var priceFocused: Bool
    let onCheck: (Double) -> Void

    private var price: Double { Double(priceText.replacingOccurrences(of: ",", with: ".")) ?? 0 }
    private var bought: [Find] { finds.filter { $0.paidPrice > 0 } }
    /// Käufe unter der unteren Schätzung (Anzahl statt scheingenauer Geldsumme).
    private var belowEstimate: Int {
        bought.filter(Valuation.boughtBelowEstimate).count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    priceCard
                    if !finds.isEmpty {
                        HStack(spacing: 10) {
                            StatTile(value: "\(finds.count)", label: T("flea.stat.checked"), systemImage: "magnifyingglass")
                            StatTile(value: "\(bought.count)", label: T("flea.stat.bought"), systemImage: "cart.fill")
                            StatTile(value: "\(belowEstimate)", label: T("flea.stat.below"), systemImage: "arrow.down.right")
                        }
                        CatalogHeading(T("flea.history"))
                        ForEach(finds) { find in
                            NavigationLink { FindDetailView(find: find) } label: { FleaRow(find: find) }
                                .buttonStyle(.plain)
                        }
                    } else {
                        tipsCard
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 96)
            }
            .scrollDismissesKeyboard(.interactively)
            .screenBackground()
            .navigationTitle(T("tab.flea"))
            .solidHeader()
        }
    }

    private var priceCard: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("flea.lead")).font(theme.heading(.title3)).fixedSize(horizontal: false, vertical: true)
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    TextField("0", text: $priceText)
                        .keyboardType(.decimalPad)
                        .focused($priceFocused)
                        .font(.system(size: 48, weight: .heavy, design: .serif))
                        .monospacedDigit()
                        .foregroundStyle(theme.accent)
                        .accessibilityLabel(T("flea.price.label"))
                    Text(currencySymbol).font(.system(size: 28, weight: .bold, design: .serif)).foregroundStyle(.secondary)
                }
                Text(T("flea.price.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                Button {
                    priceFocused = false
                    onCheck(price)
                    priceText = ""
                } label: {
                    Label(T("flea.check"), systemImage: "magnifyingglass")
                }
                .buttonStyle(.primary)
                .disabled(price <= 0)
            }
        }
    }

    private var currencySymbol: String { Locale.current.currencySymbol ?? "€" }

    private var tipsCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("flea.tips.title"), systemImage: "lightbulb.fill")
                    .font(theme.font(.subheadline, weight: .bold)).foregroundStyle(AppRecipe.brass)
                ForEach([T("flea.tips.1"), T("flea.tips.2"), T("flea.tips.3")], id: \.self) { tip in
                    Label(tip, systemImage: "checkmark").font(theme.font(.subheadline))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

/// Flohmarkt-Fund mit Urteil zum verlangten Preis.
private struct FleaRow: View {
    @Environment(\.theme) private var theme
    let find: Find

    var body: some View {
        HStack(spacing: 14) {
            FindThumb(data: find.photo, symbol: find.analysis?.object.categorySymbol ?? "shippingbox.fill", size: 50)
            VStack(alignment: .leading, spacing: 4) {
                Text(find.title).font(theme.font(.headline, weight: .semibold)).lineLimit(1)
                if let call = Valuation.priceCall(for: find) {
                    Label(call.title, systemImage: call.symbol)
                        .font(theme.font(.caption, weight: .semibold))
                        .foregroundStyle(call == .worthIfGenuine ? Color.primary : VerdictBanner.tint(call))
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(VerdictBanner.tint(call).opacity(0.18), in: Capsule())
                }
            }
            Spacer(minLength: 4)
            VStack(alignment: .trailing, spacing: 2) {
                Text(Money.format(find.paidPrice > 0 ? find.paidPrice : find.askingPrice, currency: currency))
                    .font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
                Text(find.paidPrice > 0 ? T("flea.row.bought") : T("flea.row.skipped"))
                    .font(theme.font(.caption2)).foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .cardSurface()
        .accessibilityElement(children: .combine)
    }

    private var currency: String { find.analysis?.value.normalized.currency ?? "EUR" }
}

/// Profil mit den gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    LanguagePicker()
                } header: {
                    Text(T("profile.language"))
                } footer: {
                    Text(T("profile.language.footer"))
                }
                Section {
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                } header: {
                    Text(T("profile.app"))
                } footer: {
                    Text(T("profile.independent"))
                }
            }
            .navigationTitle(T("tab.profile"))
            .solidHeader()
        }
    }

    private func deleteAll() {
        try? context.delete(model: Find.self)
        try? context.delete(model: Piece.self)
        try? context.save()
        badges.reset()
    }
}
