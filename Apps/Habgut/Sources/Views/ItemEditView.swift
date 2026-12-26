import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Alle Angaben, die ein Versicherer sehen will. Oben Foto und Name, dann Wert, Beleg und der Rest. Jedes Feld ist frei änderbar.
struct ItemEditView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    @Bindable var item: Item

    @State private var photoPick: PhotosPickerItem?
    @State private var receiptPick: PhotosPickerItem?
    @State private var morePicks: [PhotosPickerItem] = []
    @State private var date = Date.now
    @State private var hasDate = false
    @State private var warranty = Date.now
    @State private var hasWarranty = false
    @State private var price = ""
    @State private var ownValue = ""
    @FocusState private var typingOwn: Bool
    @State private var showReceipt = false
    @State private var loaded = false
    @State private var deleted = false
    @State private var confirmDelete = false
    @State private var suggestion: ReceiptReader.Suggestion?
    @State private var nothingRead = false
    @State private var shared: SharedFile?
    /// Darf iOS Mitteilungen zeigen? Danach richtet sich, was unter der Garantie steht.
    @State private var mayRemind = false
    @State private var denied = false
    /// Stand beim Öffnen; nur bei einer echten Änderung wird an eine frische Sicherung erinnert.
    @State private var before: BackupFile.ItemRecord?

    var body: some View {
        if deleted || item.isGone {
            Tone.page.ignoresSafeArea()
        } else {
            form
        }
    }

    private var form: some View {
        Form {
            Group {
                photoSection
                placeSection
                valueSection
                receiptSection
                detailSection
                morePhotosSection
                warrantySection
                moreSection
            }
            .listSectionSeparator(.hidden)
        }
        .flushForm()
        .scrollDismissesKeyboard(.interactively)
        // Der Name steht schon unter dem Foto.
        .navigationTitle(item.name.isEmpty ? T("item.new") : "")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(T("common.done")) { dismiss() }.accessibilityIdentifier("item.done")
            }
        }
        .sheet(isPresented: $showReceipt) { receiptSheet }
        .shareSheet($shared)
        .confirmationDialog(T("edit.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("edit.delete"), role: .destructive, action: remove)
        } message: {
            Text(T("edit.delete.message"))
        }
        .onAppear(perform: fillFields)
        .onDisappear(perform: store)
        .onChange(of: photoPick) { _, pick in
            Task { if let data = await Self.load(pick), !item.isGone { item.photo = data } }
        }
        .onChange(of: morePicks) { _, picks in addPhotos(picks) }
        .onChange(of: receiptPick) { _, pick in readReceipt(pick) }
        .onChange(of: price) { _, text in if loaded { item.purchasePrice = Amount.parse(text) } }
        .onChange(of: ownValue) { _, text in if loaded { item.ownNewValue = Amount.parse(text) } }
        .task(id: phase) { await readPermission() }
    }

    // MARK: Foto und Name

    private var photoSection: some View {
        Section {
            TextField(T("edit.name"), text: $item.name, axis: .vertical)
                .font(nameFont)
                .accessibilityIdentifier("item.name")
                .formRow()
                .listRowSeparator(.hidden)
            // Ohne Bild steht der Knopf gleich hier, sonst weiter unten bei den übrigen Fotos.
            if item.photo == nil { PhotosPicker(T("edit.photo.add"), selection: $photoPick, matching: .images).ruledRow() }
        } header: {
            // Im Kopf der Gruppe, nicht als Zeile: Eine Zeile bekäme die runden Ecken der Gruppe.
            if let data = item.photo, let image = UIImage(data: data) {
                mainPhoto(image)
                    .listRowInsets(EdgeInsets())
                    .accessibilityLabel(T("edit.photo.a11y"))
            }
        }
    }

    /// Randlos über die ganze Breite; der Ausschnitt liegt schon eng um die Sache (`Photo.wideRect`).
    private func mainPhoto(_ image: UIImage) -> some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: typeSize.isAccessibilitySize ? 160 : 190)
            .overlay { Image(uiImage: image).resizable().interpolation(.high).scaledToFill() }
            .clipped()
    }

    /// In sehr großer Schrift wird ein langes Wort kleiner statt getrennt.
    private var nameFont: Font {
        guard typeSize.isAccessibilitySize else { return .title3.weight(.semibold) }
        let size = WholeWords.size(item.name, wanted: WholeWords.points(.title3, typeSize), width: UIScreen.main.bounds.width - 2 * PageGrid.side,
                                   weight: .semibold)
        return .system(size: size, weight: .semibold)
    }

    private var morePhotosSection: some View {
        Section {
            Group {
                if item.photo != nil { PhotosPicker(T("edit.photo.change"), selection: $photoPick, matching: .images) }
                if !item.extraPhotos.isEmpty { extraPhotos }
                PhotosPicker(T("edit.photos.more"), selection: $morePicks, maxSelectionCount: 6, matching: .images)
            }
            .ruledRow()
        }
    }

    // MARK: Platz in der Wohnung

    /// Wo das Stück steht: sein Raum, ohne Foto dazu das Modell, die übrigen Sachen blass.
    private var placeSection: some View {
        Section {
            // Nur ohne Foto: Zwei gleich große Bilder untereinander nähmen dem Wert den Platz.
            if item.photo == nil, let room = item.room {
                let pieces = RoomPiece.list(around: item, among: room.items, in: room.kind)
                RoomFrame(pieces: pieces, metres: 6.4, focus: Set(pieces.filter { $0.belongs(to: item) }.map(\.id)))
                    .formRow()
                    .listRowSeparator(.hidden)
            }
            roomPicker
            // Darüber kürzt das System „Wohnzimmer“ in der Mitte.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .accessibilityIdentifier("item.room")
            .ruledRow()
        }
    }

    /// In sehr großer Schrift stehen „Raum“ und der Name untereinander auf der Kante der übrigen Zeilen; das System rückt den Namen sonst ein.
    @ViewBuilder private var roomPicker: some View {
        let choice = Picker(T("edit.room"), selection: Binding(get: { item.room?.id }, set: { id in item.room = rooms.first { $0.id == id } })) {
            ForEach(rooms) { Text($0.name).tag(Optional($0.id)) }
        }
        if typeSize.isAccessibilitySize {
            Menu { choice.pickerStyle(.inline) } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("edit.room")).foregroundStyle(Tone.ink)
                    HStack(spacing: 8) {
                        Text(item.room?.name ?? "–").lineLimit(1).minimumScaleFactor(0.5)
                        Image(systemName: "chevron.up.chevron.down").font(.footnote).accessibilityHidden(true)
                    }
                    .foregroundStyle(Tone.mute)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
        } else {
            choice
        }
    }

    private var extraPhotos: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(item.extraPhotos.sorted { $0.createdAt < $1.createdAt }) { extra in
                    Menu {
                        Button(T("edit.photos.remove"), role: .destructive) {
                            context.delete(extra)
                            try? context.save()
                        }
                    } label: {
                        ItemThumb(data: extra.data, piece: .other)
                    }
                    .accessibilityLabel(T("edit.photo.a11y"))
                }
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: Wert

    private var valueSection: some View {
        Section {
            Group {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.valueSource == .none ? T("value.none") : item.valueLine).font(.title3).foregroundStyle(Tone.ink)
                    if item.count > 1, item.valueSource != .none {
                        Text(T("edit.value.all", item.count)).font(.subheadline).foregroundStyle(Tone.mute)
                    }
                    if item.valueSource == .estimated, !item.aiReason.isEmpty {
                        WholeWordText(text: item.aiReason, style: .subheadline, margin: PageGrid.side).foregroundStyle(Tone.mute)
                    }
                    if item.isUnsureEstimate {
                        Text(T("edit.unsure")).font(.subheadline).foregroundStyle(Tone.ink)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 4)
                ownField
                Stepper(item.isCountEstimated ? T("edit.qty.about", "\(item.count)") : T("edit.qty", "\(item.count)"), value: count, in: 1...999)
                if item.isCountEstimated {
                    Button(T("qty.confirm")) { item.quantityConfirmed = true }
                }
            }
            .ruledRow()
        } header: {
            header(T("edit.value"))
        } footer: {
            footer(T("edit.value.footer"))
        }
    }

    /// Solange nichts eingetragen ist, sagt die Zeile, was man hier tun kann, statt „0 €“ zu behaupten.
    private var ownField: some View {
        let isAsking = ownValue.isEmpty && !typingOwn
        let title = isAsking ? T("edit.own.enter") : T("edit.own")
        return euroField(title, text: $ownValue, isAsking: isAsking, focus: $typingOwn)
            .contentShape(Rectangle())
            .onTapGesture { typingOwn = true }
            .accessibilityIdentifier("item.own")
    }

    private var count: Binding<Int> {
        Binding(get: { item.count }, set: {
            item.quantity = $0
            item.quantityConfirmed = true
        })
    }

    // MARK: Kauf und Beleg

    private var receiptSection: some View {
        Section {
            Group {
                if let data = item.receipt, let image = UIImage(data: data) {
                    Button { showReceipt = true } label: {
                        HStack(spacing: 14) {
                            Image(uiImage: image).resizable().scaledToFill().frame(width: 48, height: 64)
                                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            Text(T("edit.receipt.show"))
                        }
                    }
                }
                if let suggestion { reading(suggestion) }
                if nothingRead { Text(T("edit.receipt.read.nothing")).font(.subheadline).foregroundStyle(Tone.mute) }
                PhotosPicker(item.receipt == nil ? T("edit.receipt.add") : T("edit.receipt.change"), selection: $receiptPick, matching: .images)
                if item.receipt == nil {
                    Toggle(T("edit.receipt.gone"), isOn: $item.receiptUnavailable)
                } else {
                    Button(T("edit.receipt.remove"), role: .destructive) {
                        item.receipt = nil
                        suggestion = nil
                    }
                }
                euroField(T("edit.price"), text: $price).accessibilityIdentifier("item.price")
                Toggle(T("edit.date.known"), isOn: Binding(get: { hasDate }, set: { on in
                    hasDate = on
                    item.purchaseDate = on ? Self.noon(date) : nil
                }))
                if hasDate {
                    DatePicker(T("edit.date"), selection: Binding(get: { date }, set: { new in
                        date = new
                        item.purchaseDate = Self.noon(new)
                    }), in: ...Date.now, displayedComponents: .date)
                }
            }
            .ruledRow()
        } header: {
            header(T("edit.purchase"))
        } footer: {
            footer(T("edit.receipt.local"))
        }
    }

    /// Was auf dem Beleg stand. Gilt erst, wenn der Nutzer es übernimmt.
    private func reading(_ found: ReceiptReader.Suggestion) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("edit.receipt.read")).font(.body.weight(.semibold)).foregroundStyle(Tone.ink)
            if let merchant = found.merchant { Text(merchant) }
            if let day = found.date { Text(day.longText) }
            if let amount = found.amount { Text(Euro.exact(amount)) }
            Text(T("edit.receipt.read.check")).font(.footnote).foregroundStyle(Tone.mute)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 24) {
                Button(T("edit.receipt.read.apply")) { apply(found) }.fontWeight(.semibold)
                Button(T("edit.receipt.read.ignore")) { suggestion = nil }
            }
            .buttonStyle(.borderless)
            .frame(minHeight: 44)
        }
        .font(.subheadline)
        .foregroundStyle(Tone.ink)
        .padding(.vertical, 4)
    }

    @ViewBuilder private var receiptSheet: some View {
        NavigationStack {
            ScrollView {
                if let data = item.receipt, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFit().padding(24)
                }
            }
            .background(Tone.page.ignoresSafeArea())
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { showReceipt = false } } }
        }
    }

    // MARK: Angaben

    private var detailSection: some View {
        Section {
            Group {
                TextField(T("edit.brand"), text: $item.brandModel)
                TextField(T("edit.serial"), text: $item.serial).autocorrectionDisabled().textInputAutocapitalization(.characters)
                if !item.serialHint.isEmpty, item.serial.isEmpty {
                    Text(item.serialHint).font(.subheadline).foregroundStyle(Tone.mute)
                }
                Picker(T("edit.category"), selection: $item.category) {
                    ForEach(ItemCategory.allCases) { Text($0.title).tag($0) }
                }
                Picker(T("edit.condition"), selection: $item.condition) {
                    ForEach(ItemCondition.allCases) { Text($0.title).tag($0) }
                }
                TextField(T("edit.note.placeholder"), text: $item.note, axis: .vertical).lineLimit(1...6)
            }
            .ruledRow()
        } header: {
            header(T("edit.details"))
        }
    }

    // MARK: Garantie

    private var warrantySection: some View {
        Section {
            Group {
                Toggle(T("edit.warranty.known"), isOn: Binding(get: { hasWarranty }, set: setWarranty))
                if hasWarranty {
                    DatePicker(T("edit.warranty"), selection: Binding(get: { warranty }, set: { new in
                        warranty = new
                        item.warrantyUntil = Self.noon(new)
                    }), displayedComponents: .date)
                    Text(warrantyNote).font(.subheadline).foregroundStyle(isExpired ? Tone.ink : Tone.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .ruledRow()
        }
    }

    private var isExpired: Bool { warranty < Calendar.current.startOfDay(for: .now) }

    /// Sagt nur zu, was wirklich kommt.
    private var warrantyNote: String {
        if isExpired { return T("edit.warranty.expired") }
        if WarrantyReminder.remindDate(until: warranty) == nil { return T("edit.warranty.soon", WarrantyReminder.leadDays) }
        if mayRemind { return T("edit.warranty.reminder", WarrantyReminder.leadDays) }
        return denied ? T("reminder.denied") : T("edit.warranty.ask")
    }

    private func setWarranty(_ on: Bool) {
        hasWarranty = on
        guard on else {
            item.warrantyUntil = nil
            return
        }
        if item.warrantyUntil == nil {
            // Zwei Jahre ab Kauf ist die gesetzliche Gewährleistung in der EU und die häufigste Frist; der Nutzer prüft sie.
            warranty = Calendar.current.date(byAdding: .year, value: 2, to: item.purchaseDate ?? .now) ?? .now
        }
        item.warrantyUntil = Self.noon(warranty)
        // Nur hier, nach dem eigenen Fingertipp, fragt iOS nach Mitteilungen.
        Task {
            await Reminders.requestPermission()
            await readPermission()
        }
    }

    // MARK: Rest

    private var moreSection: some View {
        Section {
            Group {
                Button(T("edit.pdf")) {
                    let section = Export.Section(title: item.room?.name ?? "", items: [item])
                    if let url = Export.writePDF(kind: .inventory, sections: [section], check: nil) { shared = SharedFile(url: url) }
                }
                Button(T("edit.duplicate"), action: duplicate)
                Button(T("edit.delete"), role: .destructive) { confirmDelete = true }
                    .accessibilityIdentifier("item.delete")
            }
            .ruledRow()
        } footer: {
            footer(T("edit.duplicate.footer"))
        }
    }

    private func header(_ text: String) -> some View {
        Text(text).font(.subheadline.weight(.semibold)).foregroundStyle(Tone.ink).textCase(nil)
            // Abstand zum Hinweistext der Gruppe davor.
            .padding(.top, 16)
            .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 20))
    }

    private func footer(_ text: String) -> some View {
        Text(text).font(.footnote).foregroundStyle(Tone.mute)
            .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 4, trailing: 20))
    }

    @ViewBuilder private func euroField(_ title: String, text: Binding<String>, isAsking: Bool = false,
                                        focus: FocusState<Bool>.Binding? = nil) -> some View {
        let field = HStack(spacing: 6) {
            TextField(isAsking ? "" : "0", text: text)
                .modifier(OptionalFocus(focus: focus))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                .accessibilityLabel(title)
            Text("€").foregroundStyle(Tone.mute)
        }
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).foregroundStyle(isAsking ? Tone.line : Tone.ink)
                field
            }
        } else {
            HStack {
                Text(title).foregroundStyle(isAsking ? Tone.line : Tone.ink)
                Spacer(minLength: 12)
                field.frame(maxWidth: 130)
            }
        }
    }

    // MARK: Ablauf

    /// Tag ohne Uhrzeit: Mittag, damit ein Wechsel der Zeitzone den Tag nicht verschiebt.
    static func noon(_ date: Date, calendar: Calendar = .current) -> Date {
        calendar.date(bySettingHour: 12, minute: 0, second: 0, of: date) ?? date
    }

    private func readPermission() async {
        switch await Reminders.promise() {
        case .sure:
            mayRemind = true
            denied = false
        case .ifAllowed:
            mayRemind = false
            denied = false
        case .none:
            mayRemind = false
            denied = true
        }
    }

    private func fillFields() {
        guard !loaded else { return }
        before = BackupFile.ItemRecord(item)
        if let value = item.purchaseDate {
            hasDate = true
            date = value
        }
        if let value = item.warrantyUntil {
            hasWarranty = true
            warranty = value
        }
        price = item.purchasePrice.map(Amount.format) ?? ""
        ownValue = item.ownNewValue.map(Amount.format) ?? ""
        // Erst nach dem Füllen zählen Änderungen als Eingabe des Nutzers.
        DispatchQueue.main.async { loaded = true }
    }

    private func addPhotos(_ picks: [PhotosPickerItem]) {
        guard !picks.isEmpty else { return }
        Task {
            // Weitere Fotos (Rückseite, Typenschild, Schaden): nur für die Liste, keine KI.
            for (index, pick) in picks.enumerated() {
                guard let data = await Self.load(pick), !item.isGone else { continue }
                let extra = ItemPhoto(data: data)
                extra.createdAt = Date.now.addingTimeInterval(Double(index) / 1_000)
                context.insert(extra)
                extra.item = item
            }
            try? context.save()
            morePicks = []
        }
    }

    private func readReceipt(_ pick: PhotosPickerItem?) {
        Task {
            guard let data = await Self.load(pick), !item.isGone else { return }
            item.receipt = data
            item.receiptUnavailable = false
            suggestion = nil
            nothingRead = false
            // Datum und Betrag vom Beleg lesen, nur auf dem iPhone; der Nutzer entscheidet.
            if let image = UIImage(data: data) {
                let found = await ReceiptReader.read(image)
                suggestion = found.isEmpty ? nil : found
                nothingRead = found.isEmpty
            }
        }
    }

    private func apply(_ found: ReceiptReader.Suggestion) {
        if let value = found.date {
            date = value
            hasDate = true
            item.purchaseDate = Self.noon(value)
        }
        if let value = found.amount {
            // Der Belegbetrag gilt für alle Stücke zusammen; je Stück wird geteilt.
            price = Amount.format((value / Double(item.count)).rounded(toPlaces: 2))
        }
        if let merchant = found.merchant, !item.note.localizedCaseInsensitiveContains(merchant) {
            let line = T("edit.merchant.note", merchant)
            item.note = item.note.isEmpty ? line : "\(line)\n\(item.note)"
        }
        suggestion = nil
    }

    /// Gleiches Stück noch einmal (z. B. zweiter Stuhl): alles außer Seriennummer und Beleg.
    private func duplicate() {
        let copy = Item(name: item.name, category: item.category)
        copy.brandModel = item.brandModel
        copy.quantity = item.quantity
        copy.quantityConfirmed = item.quantityConfirmed
        copy.conditionRaw = item.conditionRaw
        copy.serialHint = item.serialHint
        copy.aiLow = item.aiLow
        copy.aiHigh = item.aiHigh
        copy.aiConfidence = item.aiConfidence
        copy.aiReason = item.aiReason
        copy.aiValuable = item.aiValuable
        copy.ownNewValue = item.ownNewValue
        copy.purchasePrice = item.purchasePrice
        copy.purchaseDate = item.purchaseDate
        copy.photo = item.photo
        copy.shapeRaw = item.shapeRaw
        copy.spotX = item.spotX
        context.insert(copy)
        copy.room = item.room
        try? context.save()
        ChangeLog.note()
        Haptics.success()
        dismiss()
    }

    /// Erst die Ansicht leeren, dann löschen: Sonst liest sie noch Felder des gelöschten Eintrags.
    private func remove() {
        let gone = item
        let store = context
        deleted = true
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            guard !gone.isGone else { return }
            store.delete(gone)
            try? store.save()
            ChangeLog.note()
            RoomSetup.refreshReminders(store)
        }
    }

    private func store() {
        guard !deleted, !item.isGone else { return }
        // Ein leerer Eintrag, der nie ausgefüllt wurde, wird nicht gespeichert.
        if item.isBlank {
            context.delete(item)
        } else if let before, before != BackupFile.ItemRecord(item) {
            ChangeLog.note()
        }
        try? context.save()
        RoomSetup.refreshReminders(context)
    }

    static func load(_ pick: PhotosPickerItem?) async -> Data? {
        guard let pick, let data = try? await pick.loadTransferable(type: Data.self), let image = UIImage(data: data) else { return nil }
        return Photo.small(image, maxSide: 1_400)
    }
}

extension Item {
    /// Nichts eingetragen, kein Foto, kein Wert.
    var isBlank: Bool {
        let noText = [name, brandModel, serial, note].allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        let noPictures = photo == nil && receipt == nil && extraPhotos.isEmpty
        let noValue = aiHigh == 0 && (purchasePrice ?? 0) == 0 && (ownNewValue ?? 0) == 0
        return noText && noPictures && noValue && purchaseDate == nil && warrantyUntil == nil
    }
}

/// Hängt ein Feld an eine Eingabemarke, wenn es eine gibt.
private struct OptionalFocus: ViewModifier {
    let focus: FocusState<Bool>.Binding?

    func body(content: Content) -> some View {
        if let focus { content.focused(focus) } else { content }
    }
}

/// Gegenstand-Seite mit Blättern zum vorigen und nächsten Eintrag.
struct ItemPager: View {
    let items: [Item]
    @State private var index: Int

    init(items: [Item], start: Item) {
        let list = items.contains(start) ? items : [start]
        self.items = list
        _index = State(initialValue: list.firstIndex(of: start) ?? 0)
    }

    private func step(_ delta: Int) {
        var next = index + delta
        while items.indices.contains(next), items[next].isGone { next += delta }
        if items.indices.contains(next) { index = next }
    }

    var body: some View {
        NavigationStack {
            if items.indices.contains(index), !items[index].isGone {
                ItemEditView(item: items[index])
                    .id(items[index].id)
                    .toolbar {
                        if items.count > 1 {
                            ToolbarItemGroup(placement: .bottomBar) {
                                Button { step(-1) } label: { Image(systemName: "chevron.up") }
                                    .disabled(index == 0)
                                    .accessibilityLabel(T("pager.previous"))
                                Spacer()
                                Text(T("pager.position", "\(index + 1)", "\(items.count)")).font(.footnote).foregroundStyle(Tone.mute)
                                Spacer()
                                Button { step(1) } label: { Image(systemName: "chevron.down") }
                                    .disabled(index >= items.count - 1)
                                    .accessibilityLabel(T("pager.next"))
                            }
                        }
                    }
            }
        }
        .tint(Tone.line)
    }
}
