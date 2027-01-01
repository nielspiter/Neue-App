import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Der Schrank: jedes Teil ohne Kachel, darunter seine Naht. Vorn liegt, was am meisten getragen wird, und größer.
struct ClosetView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Garment.addedAt, order: .reverse) private var garments: [Garment]
    @State private var sort: Sort = .most
    @State private var path: [UUID] = []
    @Binding var filter: Filter
    let start: (StartAction) -> Void

    enum Filter: Hashable { case all, resting, open, kind(GarmentCategory) }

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

    private func isResting(_ garment: Garment) -> Bool { WearMath.isSleeper(lastWorn: garment.lastWorn, addedAt: garment.addedAt) }

    private var shown: [Garment] {
        let list = garments.filter { garment in
            switch filter {
            case .all: return true
            case .resting: return isResting(garment)
            case .open: return garment.needsCheck
            case .kind(let category): return garment.category == category
            }
        }
        switch sort {
        case .recent: return list
        case .most: return list.sorted { $0.wearCount > $1.wearCount }
        case .least: return list.sorted { $0.wearCount < $1.wearCount }
        case .cost: return list.sorted { ($0.costPerWear ?? -1) > ($1.costPerWear ?? -1) }
        }
    }

    private var filters: [Filter] {
        var out: [Filter] = [.all]
        if garments.contains(where: \.needsCheck) { out.append(.open) }
        if garments.contains(where: isResting) { out.append(.resting) }
        return out + GarmentCategory.allCases.filter { category in garments.contains { $0.category == category } }.map(Filter.kind)
    }

    private func title(_ item: Filter) -> String {
        switch item {
        case .all: return T("closet.all")
        case .resting: return T("closet.filter.resting")
        case .open: return T("closet.filter.open")
        case .kind(let category): return category.title
        }
    }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if garments.isEmpty { StarterPicker(start: start) } else { filled }
            }
            .pageGround()
            .underClock()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let garment = garments.first(where: { $0.uid == id }) { GarmentDetailView(garment: garment) }
            }
            .onChange(of: filters) { _, now in if !now.contains(filter) { filter = .all } }
            .task {
                // Nur für automatische Bildschirmfotos (`-shotOpen piece`): das erste Teil mit Foto öffnen.
                guard ["piece", "merge"].contains(UserDefaults.standard.string(forKey: "shotOpen") ?? ""), path.isEmpty else { return }
                try? await Task.sleep(nanoseconds: 1_200_000_000)
                if let first = garments.first(where: { $0.photo != nil }) { path = [first.uid] }
            }
        }
    }

    private var filled: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageHead(title: T("closet.count", garments.count)) {
                    HStack(spacing: 8) {
                        tools
                        PlusMenu(start: start)
                    }
                }
                .padding(.horizontal, 24)
                filterLine
                grid.padding(.horizontal, 24).padding(.top, 8)
                Text(footer).font(Face.small).foregroundStyle(Tone.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.horizontal, 24).padding(.top, 20)
            }
            .padding(.top, 3).padding(.bottom, 24)
        }
        // Nur für automatische Bildschirmfotos (`-shotScroll bottom`): Ende der Liste zeigen.
        .defaultScrollAnchor(UserDefaults.standard.string(forKey: "shotScroll") == "bottom" ? .bottom : nil)
    }

    /// Bis sechs Teile alle gleich groß zu zweit; sonst die ersten vier zu zweit, alle weiteren zu dritt; bei großer Schrift gleich breit.
    @ViewBuilder
    private var grid: some View {
        let items = shown
        if typeSize >= .xxxLarge {
            LazyVGrid(columns: ClosetGrid.columns(typeSize), alignment: .leading, spacing: 28) {
                ForEach(items) { cell($0, height: 150) }
            }
        } else {
            let small = items.count <= 6
            VStack(spacing: 26) {
                LazyVGrid(columns: ClosetGrid.equal(2, spacing: 17), alignment: .leading, spacing: 24) {
                    ForEach(items.prefix(small ? 6 : 4)) { cell($0, height: small ? 108 : 124) }
                }
                if !small {
                    LazyVGrid(columns: ClosetGrid.equal(3, spacing: 15), alignment: .leading, spacing: 24) {
                        ForEach(items.dropFirst(4)) { cell($0, height: 92) }
                    }
                }
            }
        }
    }

    private func cell(_ garment: Garment, height: CGFloat) -> some View {
        NavigationLink(value: garment.uid) { ClosetItem(garment: garment, height: height) }.buttonStyle(.plain)
    }

    private var footer: String {
        sort == .most ? T("worn.sub.plain") + " " + T("closet.foot.most") : T("worn.sub.plain")
    }

    private var tools: some View {
        Menu {
            Picker(T("closet.sort"), selection: $sort) { ForEach(Sort.allCases) { Text($0.title).tag($0) } }
            Button { start(.build) } label: { Label(T("build.title"), systemImage: "square.on.square") }
            ShareLink(item: ClosetTable(garments: garments), preview: SharePreview(T("closet.export.title"))) {
                Label(T("closet.export"), systemImage: "tablecells")
            }
        } label: {
            RoundSymbol(systemImage: "arrow.up.arrow.down")
        }
        .accessibilityLabel(T("closet.tools"))
    }

    /// Eine Zeile Wörter statt Kapseln; das Gewählte ist dunkel und fett.
    private var filterLine: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 22) {
                ForEach(filters, id: \.self) { item in
                    Button { Haptics.tick(); filter = item } label: {
                        Text(title(item)).font(item == filter ? Face.strong : Face.body)
                            .foregroundStyle(item == filter ? Tone.ink : Tone.muted)
                            .frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(item == filter ? .isSelected : [])
                }
            }
            .padding(.leading, 24).padding(.trailing, 44)
        }
        // Läuft rechts weich aus, damit klar ist, dass es weitergeht.
        .mask {
            HStack(spacing: 0) {
                Color.black
                LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing).frame(width: 44)
            }
        }
    }
}

enum ClosetGrid {
    static func equal(_ count: Int, spacing: CGFloat) -> [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: spacing, alignment: .top), count: count)
    }

    /// Drei Spalten, bei sehr großer Schrift eine, damit kein Name zerbricht.
    static func columns(_ size: DynamicTypeSize) -> [GridItem] {
        let count = size >= .accessibility3 ? 1 : (size >= .xxxLarge ? 2 : 3)
        return Array(repeating: GridItem(.flexible(), spacing: 8, alignment: .top), count: count)
    }
}

/// Ein Teil im Schrank: Bild, Name, wie oft getragen, darunter für jedes Mal ein Stich.
struct ClosetItem: View {
    let garment: Garment
    let height: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Bild, Name und Naht stehen auf einer Kante.
            GarmentPiece(garment: garment).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading).frame(height: height)
            Text(garment.name).font(.subheadline.weight(.semibold)).foregroundStyle(Tone.ink)
                .lineLimit(3).multilineTextAlignment(.leading).padding(.top, 8)
            if garment.needsCheck {
                Text(T("unsure.badge")).font(Face.small).foregroundStyle(Tone.warn).fixedSize(horizontal: false, vertical: true)
            }
            Text(garment.wearCount == 0 ? T("detail.never") : T("closet.times", garment.wearCount))
                .font(Face.small).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
            StitchField(count: garment.wearCount).padding(.top, 7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([garment.name, garment.needsCheck ? T("unsure.badge") : nil,
                             garment.wearCount == 0 ? T("detail.never") : T("worn.times", garment.wearCount)].compactMap { $0 }.joined(separator: ", "))
    }
}

/// Ein Teil in einer Auswahl: Bild und Name.
struct ClosetCell: View {
    let garment: Garment
    var selected = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GarmentTile(garment: garment, selected: selected).aspectRatio(0.8, contentMode: .fit)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                if garment.needsCheck { Image(systemName: "questionmark.circle").foregroundStyle(Tone.warn).accessibilityHidden(true) }
                Text(garment.name).foregroundStyle(Tone.ink).lineLimit(2).multilineTextAlignment(.leading)
            }
            .font(Face.small).padding(.horizontal, 2)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(garment.needsCheck ? garment.name + ", " + T("unsure.badge") : garment.name)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Ein Teil: groß ohne Kasten, darunter was es pro Tragen kostet, dann die Angaben.
struct GarmentDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Bindable var garment: Garment
    @Query private var others: [Garment]
    @Query(sort: \WearEvent.date, order: .reverse) private var events: [WearEvent]
    @AppStorage(DayChoice.occasionKey) private var occasionRaw = ""
    @State private var priceText = ""
    /// Mit diesem Teil soll zusammengelegt werden: erst nachfragen.
    @State private var merging: Garment?
    @State private var showCamera = false
    @State private var showLibrary = false
    @State private var photoPick: PhotosPickerItem?
    @State private var cutting = false
    /// Das letzte Foto zeigte einen Menschen und blieb darum ganz.
    @State private var personSeen = false
    /// Das gewählte Foto ließ sich nicht öffnen.
    @State private var unreadable = false

    private var todayEvent: WearEvent? {
        events.first { Calendar.current.isDateInToday($0.date) && $0.garmentIDs.contains(garment.uid) }
    }
    private var wornToday: Bool { garment.lastWorn.map(Calendar.current.isDateInToday) ?? false }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                picture
                if personSeen {
                    Text(T("photo.person")).font(Face.small).foregroundStyle(Tone.ink)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                }
                if unreadable {
                    Text(T("photo.unreadable")).font(Face.small).foregroundStyle(Tone.warn)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                }
                TextField(T("detail.name"), text: $garment.name, axis: .vertical)
                    .font(Face.title).foregroundStyle(Tone.ink).padding(.top, 8)
                Text(costLine).font(Face.body).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 6)
                if garment.wearCount > 0 {
                    StitchField(count: garment.wearCount, pitch: 11.5, row: 13, width: 3).padding(.top, 12).accessibilityHidden(true)
                }
                wearButton.padding(.top, 18)
                if garment.needsCheck { check.padding(.top, 20) }
                fields.padding(.top, 24)
                footer.padding(.top, 28)
            }
            .padding(.horizontal, 24).padding(.bottom, 32)
        }
        .scrollDismissesKeyboard(.interactively)
        .pageGround()
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(T("common.done")) { Keyboard.hide() }
            }
        }
        .onAppear { priceText = garment.price?.priceInput ?? "" }
        .onDisappear(perform: tidy)
        .photosPicker(isPresented: $showLibrary, selection: $photoPick, matching: .images)
        .onChange(of: photoPick) { _, item in
            guard let item else { return }
            Task {
                unreadable = false
                if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    await setPhoto(image)
                } else {
                    unreadable = true
                }
                photoPick = nil
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraGate {
                SingleCamera { image in
                    showCamera = false
                    if let image { Task { await setPhoto(image) } }
                }
                .ignoresSafeArea()
            }
        }
        .sheet(item: $merging) { target in
            MergeView(old: garment, target: target) {
                merging = nil
                Task { @MainActor in
                    // Erst das Blatt schließen, dann zurück zum Schrank.
                    try? await Task.sleep(nanoseconds: 450_000_000)
                    merge(into: target)
                }
            }
        }
        // Nur für automatische Bildschirmfotos (`-shotOpen merge`).
        .task {
            guard UserDefaults.standard.string(forKey: "shotOpen") == "merge" else { return }
            try? await Task.sleep(nanoseconds: 900_000_000)
            merging = others.first { $0.uid != garment.uid && $0.category == garment.category }
        }
    }

    // MARK: Bild

    private var picture: some View {
        VStack(spacing: 14) {
            ZStack {
                GarmentPiece(garment: garment).frame(maxWidth: .infinity).frame(height: garment.photo == nil ? 210 : 280).opacity(cutting ? 0.3 : 1)
                if cutting { ProgressView() }
            }
            .overlay(alignment: .bottomTrailing) {
                if garment.photo != nil {
                    photoMenu { RoundSymbol(systemImage: "camera") }.accessibilityLabel(T("detail.photo.change"))
                }
            }
            if garment.photo == nil {
                photoMenu {
                    Text(T("detail.photo.make")).font(Face.strong).foregroundStyle(Tone.ink).multilineTextAlignment(.center)
                        .padding(.horizontal, 24).padding(.vertical, 10).frame(minHeight: 48)
                        .background(Tone.soft, in: Capsule()).contentShape(Capsule())
                }
            }
        }
        .padding(.vertical, 12)
    }

    private func photoMenu<Knob: View>(@ViewBuilder _ knob: () -> Knob) -> some View {
        Menu {
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                Button { showCamera = true } label: { Label(T("detail.photo.camera"), systemImage: "camera") }
            }
            Button { showLibrary = true } label: { Label(T("detail.photo.library"), systemImage: "photo") }
            if garment.photo != nil {
                Button(role: .destructive, action: removePhoto) { Label(T("detail.photo.remove"), systemImage: "trash") }
            }
        } label: {
            knob()
        }
        .disabled(cutting)
    }

    private func setPhoto(_ image: UIImage) async {
        cutting = true
        UndoCenter.shared.clear()
        let ready = await Cutout.prepare(image)
        garment.photo = ready.photo
        personSeen = ready.person
        unreadable = false
        cutting = false
        if context.keep() { Haptics.success() }
    }

    private func removePhoto() {
        guard let old = garment.photo else { return }
        let piece = garment, store = context
        garment.photo = nil
        personSeen = false
        guard context.keep() else { return }
        UndoCenter.shared.propose(T("undo.photo")) {
            guard !piece.isDeleted, piece.modelContext != nil else { return true }
            piece.photo = old
            return store.keep()
        }
    }

    // MARK: Tragen

    private var costLine: String {
        let worn = garment.wearCount == 0 ? T("detail.never") : T("worn.times", garment.wearCount)
        guard let cost = garment.costPerWear, garment.wearCount > 0 else { return worn }
        return worn + ", " + T("detail.cost", cost.money)
    }

    @ViewBuilder
    private var wearButton: some View {
        if let event = todayEvent, event.garmentIDs.count == 1 {
            Button { Wardrobe.undo(event, context: context) } label: {
                VStack(spacing: 1) {
                    Text(T("today.worn"))
                    Text(T("common.undo")).font(Face.small).foregroundStyle(Tone.muted)
                }
            }
            .buttonStyle(.quietInk)
        } else {
            Button(wornToday ? T("today.worn") : T("detail.wear")) {
                Wardrobe.wear([garment], occasion: DayChoice.occasion(occasionRaw), context: context, badges: badges)
            }
            .buttonStyle(.ink).disabled(wornToday)
        }
    }

    private var check: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("unsure.detail")).font(Face.body).foregroundStyle(Tone.ink).fixedSize(horizontal: false, vertical: true)
            Button(T("unsure.confirm")) {
                withAnimation(Moves.snappy) { garment.needsCheck = false }
                if context.keep() { Haptics.success() }
            }
            .buttonStyle(.quietInk)
        }
    }

    // MARK: Angaben

    private var fields: some View {
        VStack(alignment: .leading, spacing: 0) {
            GarmentFields(category: $garment.category, colorName: $garment.colorName, colorHex: $garment.colorHex,
                          warmth: $garment.warmth, formality: $garment.formality, occasions: $garment.occasions)
            PriceRow(text: $priceText)
                .onChange(of: priceText) { _, text in garment.price = WearMath.parsePrice(text) }
            Stepper(value: $garment.wearCount, in: 0...9999) {
                Text(T("worn.times", garment.wearCount)).font(Face.body).foregroundStyle(Tone.ink)
            }
            .padding(.vertical, 10).overlay(alignment: .bottom) { Hairline() }
            Text(costHint).font(Face.small).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
        }
    }

    /// Erklärt die Rechnung und nennt, wenn es passt, das nächste Ziel.
    private var costHint: String {
        guard garment.price != nil else { return T("detail.price.hint") }
        if let left = WearMath.wearsUntil(price: garment.price, wears: garment.wearCount, target: 2), left > 0 {
            return T("detail.until", left, 2.0.money)
        }
        if garment.wearCount < WearMath.wearGoal { return T("detail.goal", WearMath.wearGoal - garment.wearCount) }
        return T("detail.price.hint")
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 0) {
            let same = others.filter { $0.uid != garment.uid && $0.category == garment.category }
            if !same.isEmpty {
                Menu {
                    ForEach(same, id: \.uid) { other in Button(other.name) { merging = other } }
                } label: {
                    TapRow(title: T("detail.merge"), detail: T("detail.merge.footer"), symbol: "chevron.up.chevron.down")
                }
            }
            Button(action: remove) { TapRow(title: T("detail.delete"), symbol: "") }
        }
        .buttonStyle(.plain)
    }

    /// Ohne Nachfrage: Im Schrank steht danach „Zurücknehmen“.
    private func remove() {
        leave {
            let text = T("undo.garment", garment.name)
            if let restore = Wardrobe.remove(garment, context: context) { UndoCenter.shared.propose(text, restore: restore) }
        }
    }

    private func merge(into target: Garment) {
        leave {
            guard !target.isDeleted, target.modelContext != nil else { return }
            Wardrobe.merge(garment, into: target, context: context)
        }
    }

    /// Erst zurück zum Schrank, dann löschen: Die Seite darf kein gelöschtes Teil mehr zeichnen.
    private func leave(_ work: @escaping @MainActor () -> Void) {
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            guard !garment.isDeleted, garment.modelContext != nil else { return }
            work()
        }
    }

    /// Ein leerer Name bekommt wieder Art und Farbe.
    private func tidy() {
        guard !garment.isDeleted, garment.modelContext != nil else { return }
        if garment.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            garment.name = SeriesColor.name(category: garment.category.title, color: garment.colorName)
        }
        context.keep(keepsEdits: true)
    }
}

/// Art, Farbe, Wärme, Schick-Stufe und Anlässe: dieselben Felder beim Bearbeiten und beim Eintragen ohne Foto.
struct GarmentFields: View {
    @Binding var category: GarmentCategory
    @Binding var colorName: String
    @Binding var colorHex: String
    @Binding var warmth: Warmth
    @Binding var formality: Int
    @Binding var occasions: Set<Occasion>
    @Environment(\.dynamicTypeSize) private var typeSize
    @FocusState private var editsColor: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            pick(T("detail.category"), selection: $category, options: GarmentCategory.allCases) { $0.title }
            VStack(alignment: .leading, spacing: 10) {
                // Punkt und Stift zeigen, dass das Wort die Farbe meint und sich ändern lässt.
                let big = typeSize.isAccessibilitySize
                let line = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
                line {
                    Text(T("detail.color")).font(Face.body).foregroundStyle(Tone.ink)
                    if !big { Spacer(minLength: 12) }
                    HStack(spacing: 8) {
                        ColorDot(hex: colorHex)
                        TextField(T("detail.color"), text: $colorName).font(Face.body).foregroundStyle(Tone.muted)
                            .fixedSize(horizontal: !big, vertical: false).focused($editsColor)
                        Button { editsColor = true } label: {
                            Image(systemName: "pencil").font(.body.weight(.medium)).foregroundStyle(Tone.muted)
                                .frame(width: 32, height: 44).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain).accessibilityHidden(true)
                    }
                }
                ShadeLine(hex: colorHex) { shade in
                    colorHex = shade.hex
                    colorName = T(shade.key)
                }
            }
            .padding(.vertical, 14).overlay(alignment: .bottom) { Hairline() }
            pick(T("detail.warmth"), selection: $warmth, options: Warmth.allCases) { $0.title }
            pick(T("detail.formality"), selection: $formality, options: [1, 2, 3, 4, 5]) { Self.formalityTitle($0) }
            VStack(alignment: .leading, spacing: 10) {
                Text(T("detail.section.occasions")).font(Face.body).foregroundStyle(Tone.ink)
                OccasionChoice(selection: $occasions)
            }
            .padding(.vertical, 14).overlay(alignment: .bottom) { Hairline() }
        }
    }

    static func formalityTitle(_ value: Int) -> String {
        switch value {
        case ...1: return T("formality.1")
        case 2: return T("formality.2")
        case 3: return T("formality.3")
        case 4: return T("formality.4")
        default: return T("formality.5")
        }
    }

    private func pick<Value: Hashable>(_ title: String, selection: Binding<Value>, options: [Value],
                                       name: @escaping (Value) -> String) -> some View {
        Menu {
            Picker(title, selection: selection) { ForEach(options, id: \.self) { Text(name($0)).tag($0) } }
        } label: {
            HStack(spacing: 12) {
                Text(title).foregroundStyle(Tone.ink)
                Spacer(minLength: 8)
                Text(name(selection.wrappedValue)).foregroundStyle(Tone.muted).multilineTextAlignment(.trailing)
                Image(systemName: "chevron.up.chevron.down").font(.caption).foregroundStyle(Tone.muted).accessibilityHidden(true)
            }
            .font(Face.body).frame(minHeight: 56).contentShape(Rectangle())
            .overlay(alignment: .bottom) { Hairline() }
        }
    }
}

struct OccasionChoice: View {
    @Binding var selection: Set<Occasion>
    /// Mindestens ein Anlass muss gewählt bleiben (Reise).
    var needsOne = false

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(Occasion.allCases) { item in
                let on = selection.contains(item)
                Button {
                    Haptics.tick()
                    if !on { selection.insert(item) } else if !needsOne || selection.count > 1 { selection.remove(item) }
                } label: { WordChoice(text: item.title, selected: on) }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

struct PriceRow: View {
    @Binding var text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(T("detail.price")).foregroundStyle(Tone.ink)
            Spacer(minLength: 12)
            TextField(T("detail.price.placeholder"), text: $text).keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing).foregroundStyle(Tone.muted)
            if !text.isEmpty { Text(Locale.current.currencySymbol ?? "€").foregroundStyle(Tone.muted) }
        }
        .font(Face.body).frame(minHeight: 56).overlay(alignment: .bottom) { Hairline() }
    }
}

/// Stoffproben zum Antippen.
struct ShadeLine: View {
    let hex: String
    let pick: (ManualGarmentView.Shade) -> Void

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(ManualGarmentView.palette, id: \.self) { shade in
                let on = shade.hex.lowercased() == hex.lowercased()
                Button { Haptics.tick(); pick(shade) } label: {
                    RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color(hexString: shade.hex))
                        .overlay { RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Tone.line, lineWidth: 1) }
                        .padding(4)
                        .overlay { RoundedRectangle(cornerRadius: 13, style: .continuous).strokeBorder(Tone.ink, lineWidth: on ? 2 : 0) }
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T(shade.key))
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

/// Teil ohne Foto eintragen: Es erscheint sofort als feiner Umriss mit der gewählten Farbe als Punkt.
struct ManualGarmentView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @State private var name = ""
    @State private var category: GarmentCategory = .top
    @State private var colorHex = ManualGarmentView.palette[3].hex
    @State private var colorName = T(ManualGarmentView.palette[3].key)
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

    private var cleanName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var hasChanges: Bool {
        if !cleanName.isEmpty || !priceText.isEmpty || category != .top || colorHex != Self.palette[3].hex { return true }
        return warmth != .medium || formality != 3 || occasions != [.casual]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    GarmentFigure(cut: GarmentCut.best(category: category, name: name, warmth: warmth, formality: formality), hex: colorHex)
                        .frame(maxWidth: .infinity).frame(height: 200).padding(.vertical, 12)
                        .animation(Moves.snappy, value: category)
                    TextField(T("manual.name.placeholder"), text: $name, axis: .vertical)
                        .font(Face.title).foregroundStyle(Tone.ink).padding(.vertical, 8)
                    GarmentFields(category: $category, colorName: $colorName, colorHex: $colorHex, warmth: $warmth,
                                  formality: $formality, occasions: $occasions)
                    PriceRow(text: $priceText)
                    Text(T("manual.footer")).font(Face.small).foregroundStyle(Tone.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 12)
                }
                .padding(.horizontal, 24).padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) {
                Button(T("manual.save"), action: save).buttonStyle(.ink)
                    .padding(.horizontal, 24).padding(.vertical, 10).background(Tone.page).softEdge()
            }
            .pageGround()
            .navigationTitle(T("add.manual"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { DraftClose(hasChanges: hasChanges) } }
            .interactiveDismissDisabled(hasChanges)
        }
        .presentationBackground(Tone.page)
    }

    /// Ohne Namen heißt das Teil nach Art und Farbe, damit niemand tippen muss.
    private func save() {
        let title = cleanName.isEmpty ? SeriesColor.name(category: category.title, color: colorName) : cleanName
        context.insert(Garment(name: title, category: category, colorName: colorName, colorHex: colorHex, formality: formality,
                               warmth: warmth, occasions: Occasion.allCases.filter(occasions.contains),
                               price: WearMath.parsePrice(priceText)))
        // Nicht gespeichert: Das Blatt bleibt mit allem Eingetippten offen.
        guard context.keep() else { return }
        Wardrobe.evaluate(context: context, badges: badges)
        Haptics.success()
        dismiss()
    }
}

/// Leerer Schrank: Grundteile antippen, die man so ähnlich hat. Damit gibt es nach einer Minute die erste Kombi.
struct StarterPicker: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    let start: (StartAction) -> Void
    /// Gemeinsam mit den leeren Seiten „Heute“ und „Dein Faden“: Dort Angetipptes hängt hier schon am Faden.
    @AppStorage(StarterChoice.key) private var raw = ""

    private var picked: [StarterPiece] { StarterChoice.pieces(raw) }

    var body: some View {
        ScrollView { list }
            .safeAreaInset(edge: .bottom, spacing: 0) { tray }
    }

    /// Was angetippt ist, reiht sich auf den Faden, und darunter steht, was schon daraus wird.
    private var tray: some View {
        let count = StarterPiece.outfits(picked)
        return VStack(alignment: .leading, spacing: 8) {
            // Ohne Auswahl bleibt der Platz für die Kleidung.
            if !typeSize.isAccessibilitySize && !picked.isEmpty { ThreadedPieces(pieces: picked) }
            Text(count == 0 ? T("starter.outfits.none") : T("starter.outfits", count)).font(.subheadline.weight(.semibold)).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true).padding(.horizontal, 24)
            Button(T("starter.add", picked.count), action: add).buttonStyle(.ink).disabled(picked.isEmpty).padding(.horizontal, 24)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8).padding(.bottom, 12)
        .background(Tone.page).softEdge()
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageHead(title: T("starter.title")) { PlusMenu(start: start) }
            Text(T("starter.body")).font(Face.body).foregroundStyle(Tone.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 8).padding(.bottom, 20)
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(StarterPiece.all) { piece in tile(piece) }
            }
        }
        .padding(.horizontal, 24).padding(.top, 6).padding(.bottom, 28)
    }

    /// Zu viert nebeneinander stehen alle drei Reihen über der Leiste, statt dass die letzte nur angeschnitten hervorschaut.
    private var columns: [GridItem] { typeSize >= .xLarge ? ClosetGrid.columns(typeSize) : ClosetGrid.equal(4, spacing: 8) }

    private func tile(_ piece: StarterPiece) -> some View {
        let on = StarterChoice.contains(piece, in: raw)
        return Button {
            Haptics.tick()
            withAnimation(Moves.snappy) { raw = StarterChoice.toggled(piece, in: raw) }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                GarmentFigure(cut: piece.cut, hex: piece.hex).padding(8)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .pickMark(on)
                    .aspectRatio(0.86, contentMode: .fit)
                Text(T(piece.key)).font(Face.small).foregroundStyle(Tone.ink).lineLimit(2, reservesSpace: true)
                    .minimumScaleFactor(0.85).multilineTextAlignment(.leading)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func add() {
        if StarterChoice.add(picked, context: context, badges: badges) { raw = "" }
    }
}

/// Angetippte Grundteile in der Reihenfolge des Antippens, gemerkt bis sie im Schrank liegen („Alles löschen“ räumt sie mit weg).
enum StarterChoice {
    static let key = "stilfaden.starter"

    static func pieces(_ raw: String) -> [StarterPiece] {
        raw.split(separator: ":").compactMap { part in StarterPiece.all.first { $0.key == String(part) } }
    }

    static func contains(_ piece: StarterPiece, in raw: String) -> Bool { pieces(raw).contains(piece) }

    static func toggled(_ piece: StarterPiece, in raw: String) -> String {
        var list = pieces(raw)
        if let place = list.firstIndex(of: piece) { list.remove(at: place) } else { list.append(piece) }
        return list.map(\.key).joined(separator: ":")
    }

    @MainActor
    @discardableResult
    static func add(_ pieces: [StarterPiece], context: ModelContext, badges: BadgeStore) -> Bool {
        for piece in pieces {
            context.insert(Garment(name: T(piece.key), category: piece.category, colorName: T(piece.colorKey), colorHex: piece.hex,
                                   formality: piece.formality, warmth: piece.warmth, occasions: piece.occasions))
        }
        guard context.keep() else { return false }
        Wardrobe.evaluate(context: context, badges: badges)
        Haptics.success()
        return true
    }
}

/// Leere Seite: oben der Faden, der mit jedem angetippten Teil länger wird, darunter die Grundteile zum Antippen.
struct GrowingThread: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(StarterChoice.key) private var raw = ""

    var body: some View {
        let picked = StarterChoice.pieces(raw), count = StarterPiece.outfits(picked)
        VStack(alignment: .leading, spacing: 14) {
            ThreadedPieces(pieces: picked, size: 1.9).padding(.horizontal, -24)
            if !picked.isEmpty {
                Text(count == 0 ? T("starter.outfits.none") : T("starter.outfits", count)).font(.subheadline.weight(.semibold))
                    .foregroundStyle(Tone.ink).fixedSize(horizontal: false, vertical: true)
            }
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: 8) {
                    ForEach(StarterPiece.all) { piece in
                        choice(piece).containerRelativeFrame(.horizontal, count: perPage, spacing: 8)
                    }
                }
                .scrollTargetLayout()
            }
            // Es passen immer ganze Teile hinein und das Rollen rastet dort ein: Kein Rahmen endet angeschnitten am Rand.
            .scrollTargetBehavior(.viewAligned)
            .scrollIndicatorsFlash(onAppear: true)
        }
    }

    private var perPage: Int { typeSize.isAccessibilitySize ? 2 : (typeSize >= .xLarge ? 3 : 4) }

    private func choice(_ piece: StarterPiece) -> some View {
        let on = StarterChoice.contains(piece, in: raw)
        return Button {
            Haptics.tick()
            withAnimation(Moves.snappy) { raw = StarterChoice.toggled(piece, in: raw) }
        } label: {
            VStack(spacing: 6) {
                GarmentFigure(cut: piece.cut, hex: piece.hex).frame(height: 64)
                    // Oben ein eigener Streifen für den Haken, damit er neben der Kleidung steht.
                    .padding(.top, 30).padding(.bottom, 6).padding(.horizontal, 6)
                    .frame(maxWidth: .infinity)
                    .pickMark(on)
                Text(T(piece.key)).font(Face.small).foregroundStyle(Tone.ink).multilineTextAlignment(.center)
                    .lineLimit(2, reservesSpace: true).minimumScaleFactor(0.85)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(piece.key))
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// Die angetippten Teile auf dem Faden, dahinter wartet die Nadel auf das nächste.
struct ThreadedPieces: View {
    let pieces: [StarterPiece]
    /// 1 = Leiste über dem Knopf, größer auf den leeren Seiten.
    var size: CGFloat = 1
    static let height: CGFloat = 60

    var body: some View {
        GeometryReader { geo in
            let count = CGFloat(pieces.count), wide = geo.size.width
            // Der Faden ist so lang wie die Auswahl; ganz ohne Teile kommt nur ein kurzes Stück herein.
            let step = pieces.isEmpty ? 0 : min(56 * size, (wide - 24 - 100) / count)
            let end = pieces.isEmpty ? wide * 0.2 : 24 + step * count + 8
            ZStack(alignment: .topLeading) {
                ForEach(Array(pieces.enumerated()), id: \.element.id) { index, piece in
                    GarmentFigure(cut: piece.cut, hex: piece.hex).frame(width: 50 * size, height: 54 * size)
                        .offset(x: 21 + step * CGFloat(index), y: 3 * size)
                        .transition(.opacity)
                }
                // Über den Teilen: Man sieht jeden Einstich.
                if pieces.isEmpty {
                    ThreadLine(points: Self.points(end: end / max(wide, 1)), endsUpright: false, width: thick, into: -8)
                } else {
                    Twine(line: ThreadPath(line: thread(step: step)), width: thick, ends: .both)
                    Twine(line: ThreadPath(line: tail(step: step, end: end)), width: thick, ends: .start)
                }
                Needle(x: end, y: Self.height * size * 0.5, angle: -8, length: 66, width: size > 1 ? 5 : 4.4)
            }
        }
        .frame(height: Self.height * size)
        .accessibilityHidden(true)
    }

    private var thick: CGFloat { size > 1 ? 3.6 : 3 }
    private func reach(_ step: CGFloat) -> CGFloat { min(8 * size, step * 0.2) }
    private func middle(_ index: Int, step: CGFloat) -> CGPoint {
        CGPoint(x: 21 + 25 * size + step * CGFloat(index), y: Self.height * size * 0.5)
    }

    /// Von links herein und durch jedes Teil.
    private func thread(step: CGFloat) -> Path {
        let spots = pieces.indices.map { middle($0, step: step) }
        return ThreadRow.path(spots, reach: spots.map { _ in reach(step) }, left: -14, right: nil)
    }

    /// Aus dem letzten Teil bis ins Öhr.
    private func tail(step: CGFloat, end: CGFloat) -> Path {
        let last = middle(pieces.count - 1, step: step), needle = CGPoint(x: end, y: Self.height * size * 0.5)
        let start = CGPoint(x: last.x + reach(step), y: last.y), long = max(end - start.x, 0)
        var path = Path()
        path.move(to: start)
        path.addCurve(to: needle, control1: CGPoint(x: start.x + long * 0.3, y: start.y + 5), control2: Needle.before(needle, angle: -8, by: long * 0.35))
        return path
    }

    /// Von links herein, leicht geschwungen, bis ins Öhr.
    private static func points(end: CGFloat) -> [CGPoint] {
        [CGPoint(x: -0.03, y: 0.62), CGPoint(x: end * 0.3, y: 0.42), CGPoint(x: end * 0.65, y: 0.6), CGPoint(x: end, y: 0.5)]
    }
}
