import SwiftUI
import SwiftData
import PhotoCore

/// Der digitale Kleiderschrank: Teile nach Kategorie, mit Tragen-Zähler und Kosten pro Tragen.
struct ClosetView: View {
    @Environment(\.theme) private var theme
    @Query(sort: \Garment.addedAt, order: .reverse) private var garments: [Garment]
    @State private var filter: GarmentCategory?
    @State private var sort: Sort = .recent
    let onAddPiece: () -> Void

    enum Sort: String, CaseIterable, Identifiable {
        case recent, most, least, cost
        var id: String { rawValue }
        var title: String {
            switch self {
            case .recent: return T("closet.sort.recent")
            case .most: return T("closet.sort.most")
            case .least: return T("closet.sort.least")
            case .cost: return T("closet.sort.cost")
            }
        }
    }

    private var shown: [Garment] {
        let list = garments.filter { filter == nil || $0.category == filter }
        switch sort {
        case .recent: return list
        case .most: return list.sorted { $0.wearCount > $1.wearCount }
        case .least: return list.sorted { $0.wearCount < $1.wearCount }
        case .cost: return list.sorted { ($0.costPerWear ?? -1) > ($1.costPerWear ?? -1) }
        }
    }

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationStack {
            Group {
                if garments.isEmpty {
                    EmptyStateView(systemImage: "square.grid.2x2", title: T("closet.empty.title"), message: T("closet.empty.body"),
                                   actionTitle: T("closet.add"), action: onAddPiece)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            filters
                            LazyVGrid(columns: columns, spacing: 12) {
                                ForEach(shown) { garment in
                                    NavigationLink { GarmentDetailView(garment: garment) } label: { GarmentTile(garment: garment) }
                                        .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                    }
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.closet"))
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Picker(T("closet.sort"), selection: $sort) {
                            ForEach(Sort.allCases) { Text($0.title).tag($0) }
                        }
                    } label: {
                        Label(T("closet.sort"), systemImage: "arrow.up.arrow.down")
                    }
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    if !garments.isEmpty {
                        ShareLink(item: exportText, preview: SharePreview(T("closet.export.title"))) {
                            Label(T("closet.export"), systemImage: "square.and.arrow.up")
                        }
                    }
                    Button(action: onAddPiece) { Label(T("closet.add"), systemImage: "plus") }
                }
            }
        }
    }

    /// Ganzer Schrank als Tabelle (Text mit Semikolons), immer frei, auch ohne Abo.
    private var exportText: String {
        ClosetExport.csv(garments.map {
            ClosetExport.Row(name: $0.name, category: $0.category.title, color: $0.colorName,
                             price: $0.price, wears: $0.wearCount, lastWorn: $0.lastWorn)
        })
    }

    private var filters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button { filter = nil } label: {
                    TagLabel(text: T("closet.all", garments.count), systemImage: "square.grid.2x2", selected: filter == nil)
                }
                .buttonStyle(.plain)
                ForEach(GarmentCategory.allCases) { category in
                    let count = garments.filter { $0.category == category }.count
                    if count > 0 {
                        Button { filter = category } label: {
                            TagLabel(text: "\(category.title) \(count)", systemImage: category.symbol, selected: filter == category)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }
}

struct GarmentTile: View {
    @Environment(\.theme) private var theme
    let garment: Garment

    private var sleeper: Bool { WearMath.isSleeper(lastWorn: garment.lastWorn, addedAt: garment.addedAt) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                GarmentArt(garment: garment)
                    .frame(height: 140)
                    .frame(maxWidth: .infinity)
                if sleeper {
                    Image(systemName: "moon.zzz.fill")
                        .font(.caption.weight(.bold))
                        .padding(6)
                        .background(.regularMaterial, in: Circle())
                        .padding(8)
                        .accessibilityLabel(T("closet.sleeper"))
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(garment.name).font(theme.font(.subheadline, weight: .semibold)).lineLimit(2, reservesSpace: true)
                Text(T("closet.worn", garment.wearCount)).font(theme.font(.caption)).foregroundStyle(.secondary)
                if let cpw = garment.costPerWear {
                    Text(T("closet.cpw", cpw.money)).font(theme.font(.caption, weight: .bold)).foregroundStyle(theme.accent)
                } else {
                    Text(T("closet.noPrice")).font(theme.font(.caption)).foregroundStyle(.tertiary)
                }
            }
            .padding(12)
        }
        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .cardSurface()
        .accessibilityElement(children: .combine)
    }
}

/// Ein Teil bearbeiten: Name, Kategorie, Preis, Anlässe. Dazu Kosten pro Tragen und das 30-mal-Ziel.
struct GarmentDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Bindable var garment: Garment
    @State private var priceText = ""
    @State private var confirmDelete = false
    @FocusState private var priceFocused: Bool

    var body: some View {
        Form {
            Section {
                VStack(spacing: 14) {
                    GarmentArt(garment: garment)
                        .frame(height: 200)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                        .stitched(.white, inset: 8)
                    costBlock
                    Button {
                        Wardrobe.wear([garment], occasion: garment.occasions.first ?? .casual, context: context, badges: badges)
                    } label: {
                        Label(wornToday ? T("detail.worn.today") : T("detail.wear"), systemImage: wornToday ? "checkmark" : "hanger")
                    }
                    .buttonStyle(.primary)
                    .disabled(wornToday)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }

            Section(T("detail.section.piece")) {
                TextField(T("detail.name"), text: $garment.name)
                Picker(T("detail.category"), selection: $garment.category) {
                    ForEach(GarmentCategory.allCases) { Text($0.title).tag($0) }
                }
                TextField(T("detail.color"), text: $garment.colorName)
                Picker(T("detail.warmth"), selection: $garment.warmth) {
                    ForEach(Warmth.allCases) { Text($0.title).tag($0) }
                }
                Stepper(T("detail.formality", garment.formality), value: $garment.formality, in: 1...5)
            }

            Section {
                ForEach(Occasion.allCases) { occasion in
                    Toggle(isOn: Binding(
                        get: { garment.occasions.contains(occasion) },
                        set: { on in
                            var set = garment.occasions
                            if on { set.insert(occasion) } else { set.remove(occasion) }
                            garment.occasions = set
                        }
                    )) {
                        Label(occasion.title, systemImage: occasion.symbol)
                    }
                }
            } header: {
                Text(T("detail.section.occasions"))
            }

            Section {
                HStack {
                    Text(T("detail.price"))
                    Spacer()
                    TextField(T("detail.price.placeholder"), text: $priceText)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .focused($priceFocused)
                        .onChange(of: priceText) { _, text in garment.price = WearMath.parsePrice(text) }
                }
                Stepper(T("detail.wears", garment.wearCount), value: $garment.wearCount, in: 0...999)
                if let last = garment.lastWorn {
                    KeyValueRow(T("detail.last"), value: last.formatted(.relative(presentation: .named)))
                }
            } header: {
                Text(T("detail.section.cost"))
            } footer: {
                Text(T("detail.section.cost.footer"))
            }

            if WearMath.isSleeper(lastWorn: garment.lastWorn, addedAt: garment.addedAt) {
                Section {
                    Label(T("detail.sleeper.hint"), systemImage: "moon.zzz.fill")
                        .font(theme.font(.footnote))
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                Button(T("detail.delete"), role: .destructive) { confirmDelete = true }
            }
        }
        .scrollContentBackground(.hidden)
        .screenBackground()
        .navigationTitle(garment.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(T("common.done")) { priceFocused = false }
            }
        }
        .onAppear { priceText = garment.price.map { $0.formatted(.number.precision(.fractionLength(0...2))) } ?? "" }
        .onDisappear { try? context.save() }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                context.delete(garment)
                try? context.save()
                dismiss()
            }
        }
    }

    private var wornToday: Bool { garment.lastWorn.map(Calendar.current.isDateInToday) ?? false }

    @ViewBuilder
    private var costBlock: some View {
        HStack(spacing: 10) {
            StatTile(value: garment.costPerWear?.money ?? "–", label: T("detail.cpw"), systemImage: "eurosign.circle")
            StatTile(value: "\(min(garment.wearCount, WearMath.wearGoal))/\(WearMath.wearGoal)", label: T("detail.goal30"), systemImage: "rosette")
        }
        if let left = WearMath.wearsUntil(price: garment.price, wears: garment.wearCount, target: 2), left > 0 {
            Text(T("detail.until", left, 2.0.money))
                .font(theme.font(.footnote)).foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
