import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Der digitale Kleiderschrank: Teile nach Kategorie, mit Tragen-Zähler und Kosten pro Tragen.
struct ClosetView: View {
    @Environment(\.theme) private var theme
    @Query(sort: \Garment.addedAt, order: .reverse) private var garments: [Garment]
    @State private var filter: GarmentCategory?
    @State private var sort: Sort = .recent
    @State private var showManual = false
    @State private var sleepersOnly = false
    @State private var showBuild = false
    @State private var showSeries = false
    let onAddPiece: () -> Void

    private func isSleeper(_ garment: Garment) -> Bool { WearMath.isSleeper(lastWorn: garment.lastWorn, addedAt: garment.addedAt) }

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
        let list = garments.filter { (filter == nil || $0.category == filter) && (!sleepersOnly || isSleeper($0)) }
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
                    StarterPicker(onPhoto: onAddPiece)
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
                        .padding(.bottom, 110)
                    }
                    // Nur für automatische Bildschirmfotos (`-shotScrollEnd YES`): Ende der Liste zeigen, damit belegt ist,
                    // dass der mittlere Knopf das letzte Teil nicht verdeckt.
                    .defaultScrollAnchor(UserDefaults.standard.bool(forKey: "shotScrollEnd") ? .bottom : nil)
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.closet"))
            .sheet(isPresented: $showManual) { ManualGarmentView() }
            .sheet(isPresented: $showBuild) { BuildOutfitView() }
            .fullScreenCover(isPresented: $showSeries) { SeriesCaptureView() }
            .onAppear {
                // Nur für automatische Bildschirmfotos (`-shotSeries YES`).
                if UserDefaults.standard.bool(forKey: "shotSeries") { showSeries = true }
            }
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
                    Menu {
                        Button(action: onAddPiece) { Label(T("closet.add.photo"), systemImage: "camera.aperture") }
                        Button { showSeries = true } label: { Label(T("series.open"), systemImage: "square.stack.3d.down.right") }
                        Button { showManual = true } label: { Label(T("closet.add.manual"), systemImage: "square.and.pencil") }
                        if garments.count >= 2 {
                            Divider()
                            Button { showBuild = true } label: { Label(T("build.open"), systemImage: "square.stack.3d.up") }
                        }
                    } label: {
                        Label(T("closet.add"), systemImage: "plus")
                    }
                }
            }
        }
    }

    /// Ganzer Schrank als Tabelle (Text mit Semikolons), immer frei, auch ohne Abo.
    private var exportText: String {
        ClosetExport.csv(garments.map {
            ClosetExport.Row(name: $0.name, category: $0.category.title, color: $0.colorName,
                             price: $0.price, wears: $0.wearCount, lastWorn: $0.lastWorn, needsCheck: $0.needsCheck)
        })
    }

    private var filters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button { filter = nil; sleepersOnly = false } label: {
                    TagLabel(text: T("closet.all", garments.count), systemImage: "square.grid.2x2", selected: filter == nil && !sleepersOnly)
                }
                .buttonStyle(.plain)
                let resting = garments.filter(isSleeper).count
                if resting > 0 {
                    Button { sleepersOnly.toggle(); if sleepersOnly { filter = nil } } label: {
                        TagLabel(text: T("closet.filter.sleepers", resting), systemImage: "moon.zzz.fill", selected: sleepersOnly)
                    }
                    .buttonStyle(.plain)
                }
                ForEach(GarmentCategory.allCases) { category in
                    let count = garments.filter { $0.category == category }.count
                    if count > 0 {
                        Button { filter = category; sleepersOnly = false } label: {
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
                    .overlay(alignment: .bottom) {
                        if garment.photo == nil {
                            Label(T("closet.photo.add"), systemImage: "camera.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(theme.accent)
                                .padding(.horizontal, 10).padding(.vertical, 5)
                                .background(.regularMaterial, in: Capsule())
                                .padding(.bottom, 8)
                        }
                    }
                if garment.needsCheck {
                    Label(T("unsure.badge"), systemImage: "questionmark.circle.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.orange)
                        .padding(.horizontal, 8).padding(.vertical, 5)
                        .background(.regularMaterial, in: Capsule())
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                }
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

extension GarmentDetailView {
    /// Foto hinzufügen oder ändern: Kamera oder Fotos, freigestellt auf dem iPhone.
    var photoMenu: some View {
        Menu {
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                Button { showCamera = true } label: { Label(T("detail.photo.camera"), systemImage: "camera") }
            }
            PhotosPicker(selection: $photoPick, matching: .images) { Label(T("detail.photo.library"), systemImage: "photo") }
        } label: {
            Label(garment.photo == nil ? T("closet.photo.add") : T("detail.photo.change"), systemImage: "camera.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(theme.accent)
                .padding(.horizontal, 12).padding(.vertical, 7)
                .background(.regularMaterial, in: Capsule())
        }
        .fullScreenCover(isPresented: $showCamera) {
            SingleCamera { image in
                showCamera = false
                if let image { setPhoto(image) }
            }
            .ignoresSafeArea()
        }
        .onChange(of: photoPick) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) { setPhoto(image) }
                photoPick = nil
            }
        }
    }

    func setPhoto(_ image: UIImage) {
        let small = image.preparingThumbnail(of: CGSize(width: 1200, height: 1600)) ?? image
        let shown = Cutout.make(from: small) ?? small
        garment.photo = shown.preparingThumbnail(of: CGSize(width: 480, height: 640))?.jpegData(compressionQuality: 0.8)
        try? context.save()
        Haptics.success()
    }
}

/// Ein Teil bearbeiten: Name, Kategorie, Preis, Anlässe. Dazu Kosten pro Tragen und das 30-mal-Ziel.
struct GarmentDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Bindable var garment: Garment
    @Query private var allGarments: [Garment]
    @State private var priceText = ""
    @State private var confirmDelete = false
    @State private var showCamera = false
    @State private var photoPick: PhotosPickerItem?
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
                        .overlay(alignment: .bottomTrailing) { photoMenu.padding(12) }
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

            if garment.needsCheck {
                Section {
                    Label(T("unsure.detail"), systemImage: "questionmark.circle.fill").foregroundStyle(.orange)
                    Button {
                        withAnimation { garment.needsCheck = false }
                        try? context.save()
                        Haptics.success()
                    } label: { Label(T("unsure.confirm"), systemImage: "checkmark.circle") }
                } footer: {
                    Text(T("unsure.detail.footer"))
                }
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
                let others = allGarments.filter { $0.uid != garment.uid && $0.category == garment.category }
                if !others.isEmpty {
                    Menu {
                        ForEach(others, id: \.uid) { other in
                            Button(other.name) { merge(into: other) }
                        }
                    } label: {
                        Label(T("detail.merge"), systemImage: "arrow.triangle.merge")
                    }
                }
                Button(T("detail.delete"), role: .destructive) { confirmDelete = true }
            } footer: {
                Text(T("detail.merge.footer"))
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

    /// Doppelt erkanntes Teil zusammenlegen: Tragetage zusammenzählen, Preis und Foto übernehmen, wo sie fehlen.
    private func merge(into target: Garment) {
        target.wearCount += garment.wearCount
        if let last = garment.lastWorn, last > (target.lastWorn ?? .distantPast) { target.lastWorn = last }
        if target.price == nil { target.price = garment.price }
        if target.photo == nil { target.photo = garment.photo }
        target.addedAt = min(target.addedAt, garment.addedAt)
        let oldID = garment.uid.uuidString, newID = target.uid.uuidString
        for event in (try? context.fetch(FetchDescriptor<WearEvent>())) ?? [] where event.garmentIDsRaw.contains(oldID) {
            event.garmentIDsRaw = event.garmentIDsRaw.replacingOccurrences(of: oldID, with: newID)
        }
        context.delete(garment)
        try? context.save()
        Haptics.success()
        dismiss()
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

/// Teil ohne Foto eintragen: schnell, kostet keinen Check. Gegen die größte Hürde der Nische (mühsames Einpflegen).
struct ManualGarmentView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @State private var name = ""
    @State private var category: GarmentCategory = .top
    @State private var color = ManualGarmentView.palette[0]
    @State private var warmth: Warmth = .medium
    @State private var formality = 3
    @State private var occasions: Set<Occasion> = [.casual]
    @State private var priceText = ""

    struct Shade: Hashable { let key: String; let hex: String }

    static let palette: [Shade] = [
        Shade(key: "shade.black", hex: "#1B1B1D"), Shade(key: "shade.white", hex: "#F4F2EE"),
        Shade(key: "shade.grey", hex: "#8E8E93"), Shade(key: "shade.navy", hex: "#1F2A44"),
        Shade(key: "shade.beige", hex: "#D8C3A5"), Shade(key: "shade.brown", hex: "#5A3A25"),
        Shade(key: "shade.olive", hex: "#6B6B3A"), Shade(key: "shade.green", hex: "#2E7D4F"),
        Shade(key: "shade.blue", hex: "#2F6FD1"), Shade(key: "shade.red", hex: "#C62828"),
        Shade(key: "shade.pink", hex: "#E79AB5"), Shade(key: "shade.yellow", hex: "#E8B931")
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section(T("detail.section.piece")) {
                    TextField(T("manual.name.placeholder"), text: $name)
                    Picker(T("detail.category"), selection: $category) {
                        ForEach(GarmentCategory.allCases) { Text($0.title).tag($0) }
                    }
                    Picker(T("detail.warmth"), selection: $warmth) {
                        ForEach(Warmth.allCases) { Text($0.title).tag($0) }
                    }
                    Stepper(T("detail.formality", formality), value: $formality, in: 1...5)
                }
                Section(T("detail.color")) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6), spacing: 10) {
                        ForEach(Self.palette, id: \.self) { shade in
                            Button { color = shade } label: {
                                Swatch(hex: shade.hex, category: category, size: 40)
                                    .overlay(Circle().strokeBorder(theme.accent, lineWidth: color == shade ? 3 : 0).padding(-4))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(T(shade.key))
                            .accessibilityAddTraits(color == shade ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 6)
                    Text(T(color.key)).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                Section(T("detail.section.occasions")) {
                    ForEach(Occasion.allCases) { occasion in
                        Toggle(isOn: Binding(
                            get: { occasions.contains(occasion) },
                            set: { on in if on { occasions.insert(occasion) } else { occasions.remove(occasion) } }
                        )) { Label(occasion.title, systemImage: occasion.symbol) }
                    }
                }
                Section {
                    TextField(T("detail.price.placeholder"), text: $priceText).keyboardType(.decimalPad)
                } header: {
                    Text(T("detail.price"))
                } footer: {
                    Text(T("manual.footer"))
                }
            }
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle(T("closet.add.manual"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("manual.save"), action: save)
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        let garment = Garment(name: name.trimmingCharacters(in: .whitespaces), category: category, colorName: T(color.key),
                              colorHex: color.hex, formality: formality, warmth: warmth,
                              occasions: Occasion.allCases.filter(occasions.contains), price: WearMath.parsePrice(priceText))
        context.insert(garment)
        try? context.save()
        Wardrobe.evaluate(context: context, badges: badges)
        Haptics.success()
        dismiss()
    }
}
