import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Alle Angaben, die ein Versicherer sehen will. Jedes Feld ist frei änderbar, ohne Abo.
struct ItemEditView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    @Bindable var item: Item

    @State private var photoPick: PhotosPickerItem?
    @State private var receiptPick: PhotosPickerItem?
    @State private var hasDate = false
    @State private var date = Date.now
    @State private var price = ""
    @State private var ownValue = ""
    @State private var showReceipt = false
    @State private var loaded = false
    @State private var deleted = false
    @State private var hasWarranty = false
    @State private var warranty = Date.now
    @State private var suggestion: ReceiptReader.Suggestion?
    @State private var shared: SharedFile?
    @State private var morePicks: [PhotosPickerItem] = []

    var body: some View {
        Form {
            Section {
                HStack(spacing: 14) {
                    ItemThumb(data: item.photo, category: item.category, size: 72)
                    PhotosPicker(selection: $photoPick, matching: .images) {
                        Label(item.photo == nil ? T("edit.photo.add") : T("edit.photo.change"), systemImage: "photo")
                    }
                }
                if !item.extraPhotos.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(item.extraPhotos.sorted { $0.createdAt < $1.createdAt }) { extra in
                                ItemThumb(data: extra.data, category: item.category, size: 56)
                                    .contextMenu {
                                        Button(T("edit.photos.remove"), role: .destructive) {
                                            context.delete(extra)
                                            try? context.save()
                                        }
                                    }
                            }
                        }
                    }
                }
                PhotosPicker(selection: $morePicks, maxSelectionCount: 6, matching: .images) {
                    Label(T("edit.photos.more"), systemImage: "photo.on.rectangle.angled")
                }
                TextField(T("edit.name"), text: $item.name)
                    .font(theme.font(.body, weight: .semibold))
                TextField(T("edit.brand"), text: $item.brandModel)
                TextField(T("edit.serial"), text: $item.serial)
                if !item.serialHint.isEmpty {
                    Label(item.serialHint, systemImage: "barcode").font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                Picker(T("edit.category"), selection: $item.category) {
                    ForEach(ItemCategory.allCases) { Text($0.title).tag($0) }
                }
                Stepper(item.isCountEstimated ? T("edit.qty.about", "\(item.count)") : T("edit.qty", "\(item.count)"),
                        value: $item.quantity, in: 1...999)
                    .onChange(of: item.quantity) { _, _ in item.quantityConfirmed = true }
                if item.isCountEstimated {
                    Button(T("qty.confirm")) { item.quantityConfirmed = true }
                }
                Picker(T("edit.condition"), selection: $item.condition) {
                    ForEach(ItemCondition.allCases) { Text($0.title).tag($0) }
                }
                Picker(T("edit.room"), selection: Binding(get: { item.room?.id }, set: { id in item.room = rooms.first { $0.id == id } })) {
                    ForEach(rooms) { Text($0.name).tag(Optional($0.id)) }
                }
            } header: {
                Text(T("edit.what"))
            }

            Section {
                Toggle(T("edit.date.known"), isOn: $hasDate)
                if hasDate {
                    DatePicker(T("edit.date"), selection: $date, in: ...Date.now, displayedComponents: .date)
                }
                euroField(T("edit.price"), text: $price)
                if let receipt = item.receipt, let image = UIImage(data: receipt) {
                    Button { showReceipt = true } label: {
                        HStack {
                            Image(uiImage: image).resizable().scaledToFill().frame(width: 44, height: 58)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                            Text(T("edit.receipt.show"))
                        }
                    }
                    Button(T("edit.receipt.remove"), role: .destructive) { item.receipt = nil }
                }
                if let suggestion, !suggestion.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Label(T("edit.receipt.read"), systemImage: "text.viewfinder").font(theme.font(.subheadline, weight: .semibold))
                        if let found = suggestion.date {
                            Text(T("edit.receipt.read.date", found.formatted(date: .long, time: .omitted))).font(theme.font(.footnote))
                        }
                        if let found = suggestion.amount {
                            Text(T("edit.receipt.read.amount", Euro.euro(found))).font(theme.font(.footnote))
                        }
                        if let found = suggestion.merchant {
                            Text(T("edit.receipt.read.merchant", found)).font(theme.font(.footnote))
                        }
                        HStack {
                            Button(T("edit.receipt.read.apply")) { apply(suggestion) }.buttonStyle(.borderless)
                            Spacer()
                            Button(T("edit.receipt.read.ignore")) { self.suggestion = nil }
                                .buttonStyle(.borderless).foregroundStyle(.secondary)
                        }
                        Text(T("edit.receipt.read.check")).font(theme.font(.caption2)).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                PhotosPicker(selection: $receiptPick, matching: .images) {
                    Label(item.receipt == nil ? T("edit.receipt.add") : T("edit.receipt.change"), systemImage: "doc.text.viewfinder")
                }
                Toggle(T("edit.warranty.known"), isOn: $hasWarranty)
                if hasWarranty {
                    DatePicker(T("edit.warranty"), selection: $warranty, displayedComponents: .date)
                    if warranty < Calendar.current.startOfDay(for: .now) {
                        Label(T("edit.warranty.expired"), systemImage: "exclamationmark.circle")
                            .font(theme.font(.caption, weight: .semibold))
                            // HG-0003: nahe Fassung mit eigener Warnfarbe (Ocker), nie rotes Schild; sonst wie bisher Rot.
                            .foregroundStyle(NewSurface.isOn ? SurfaceStyle.current.warningText.color : Color.red)
                    } else {
                        Text(T("edit.warranty.reminder", "\(WarrantyReminder.leadDays)"))
                            .font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                }
            } header: {
                Text(T("edit.purchase"))
            } footer: {
                Text(T("edit.receipt.local"))
            }

            Section {
                if item.aiHigh > 0 {
                    HStack {
                        SourceTag(source: .estimated)
                        Spacer()
                        Text(ValueRange(low: item.aiLow * Double(item.count), high: item.aiHigh * Double(item.count)).text(approximate: true))
                            .font(theme.font(.body, weight: .semibold))
                    }
                    if !item.aiReason.isEmpty {
                        Text(item.aiReason).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                    if let level = item.aiLevel { ConfidenceTag(level: level) }
                }
                euroField(T("edit.own"), text: $ownValue)
                HStack {
                    Text(T("edit.counts"))
                    Spacer()
                    SourceTag(source: item.valueSource)
                    if item.isUnsureEstimate { ConfidenceTag(level: .low) }
                    Text(item.valueText).font(theme.font(.body, weight: .semibold))
                }
            } header: {
                Text(T("edit.value"))
            } footer: {
                Text(T("edit.value.footer"))
            }

            Section(T("edit.note")) {
                TextField(T("edit.note.placeholder"), text: $item.note, axis: .vertical)
                    .lineLimit(2...5)
            }

            Section {
                Button {
                    let section = Export.Section(title: item.room?.name ?? "", items: [item])
                    if let url = Export.writePDF(kind: .inventory, sections: [section], check: nil) { shared = SharedFile(url: url) }
                } label: {
                    Label(T("edit.pdf"), systemImage: "doc.richtext")
                }
                Button(action: duplicate) {
                    Label(T("edit.duplicate"), systemImage: "plus.square.on.square")
                }
            } footer: {
                Text(T("edit.duplicate.footer"))
            }

            Section {
                Button(T("edit.delete"), role: .destructive) {
                    deleted = true
                    WarrantyReminder.cancel(item.id)
                    context.delete(item)
                    try? context.save()
                    dismiss()
                }
            }
        }
        .navigationTitle(item.name.isEmpty ? T("item.new") : item.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(T("common.done")) { dismiss() }
            }
        }
        .sheet(isPresented: $showReceipt) {
            if let data = item.receipt, let image = UIImage(data: data) {
                ScrollView { Image(uiImage: image).resizable().scaledToFit().padding() }
            }
        }
        .shareSheet($shared)
        .onAppear(perform: fillFields)
        .onDisappear(perform: store)
        .onChange(of: photoPick) { _, pick in
            Task { if let data = await Self.load(pick) { item.photo = data } }
        }
        .onChange(of: morePicks) { _, picks in
            guard !picks.isEmpty else { return }
            Task {
                // Weitere Fotos (Rückseite, Typenschild, Schaden): bleiben auf dem iPhone, keine KI.
                for (index, pick) in picks.enumerated() {
                    guard let data = await Self.load(pick) else { continue }
                    let extra = ItemPhoto(data: data)
                    extra.createdAt = Date.now.addingTimeInterval(Double(index) / 1_000)
                    context.insert(extra)
                    extra.item = item
                }
                try? context.save()
                morePicks = []
            }
        }
        .onChange(of: receiptPick) { _, pick in
            Task {
                guard let data = await Self.load(pick) else { return }
                item.receipt = data
                // Datum und Betrag vom Beleg lesen, nur auf dem iPhone; der Nutzer entscheidet.
                if let image = UIImage(data: data) {
                    let found = await ReceiptReader.read(image)
                    suggestion = found.isEmpty ? nil : found
                }
            }
        }
        .onChange(of: price) { _, _ in item.purchasePrice = Amount.parse(price) }
        .onChange(of: ownValue) { _, _ in item.ownNewValue = Amount.parse(ownValue) }
        .onChange(of: hasDate) { _, on in item.purchaseDate = on ? date : nil }
        .onChange(of: date) { _, value in if hasDate { item.purchaseDate = value } }
        .onChange(of: hasWarranty) { _, on in
            item.warrantyUntil = on ? warranty : nil
            // Erinnerung vor Ende der Garantie: Erlaubnis erst fragen, wenn jemand sie wirklich braucht.
            if on { Task { _ = await Reminders.requestPermission() } }
        }
        .onChange(of: warranty) { _, value in if hasWarranty { item.warrantyUntil = value } }
    }

    private func euroField(_ title: String, text: Binding<String>) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 120)
            Text("€").foregroundStyle(.secondary)
        }
    }

    private func fillFields() {
        guard !loaded else { return }
        loaded = true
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
    }

    /// Gleiches Stück noch einmal (z. B. zweiter Stuhl): alles außer Seriennummer und Beleg.
    private func duplicate() {
        let copy = Item(name: item.name, category: item.category)
        copy.brandModel = item.brandModel
        copy.quantity = item.quantity
        copy.conditionRaw = item.conditionRaw
        copy.aiLow = item.aiLow
        copy.aiHigh = item.aiHigh
        copy.aiConfidence = item.aiConfidence
        copy.aiReason = item.aiReason
        copy.aiValuable = item.aiValuable
        copy.ownNewValue = item.ownNewValue
        copy.purchasePrice = item.purchasePrice
        copy.purchaseDate = item.purchaseDate
        copy.photo = item.photo
        context.insert(copy)
        copy.room = item.room
        try? context.save()
        Haptics.success()
        dismiss()
    }

    private func apply(_ found: ReceiptReader.Suggestion) {
        if let value = found.date {
            date = value
            hasDate = true
            item.purchaseDate = value
        }
        if let value = found.amount {
            // Der Belegbetrag gilt für alle Stücke zusammen; je Stück wird geteilt.
            let perPiece = value / Double(item.count)
            price = Amount.format(perPiece.rounded(toPlaces: 2))
            item.purchasePrice = perPiece
        }
        if let merchant = found.merchant, !item.note.localizedCaseInsensitiveContains(merchant) {
            let line = T("edit.merchant.note", merchant)
            item.note = item.note.isEmpty ? line : "\(line)\n\(item.note)"
        }
        suggestion = nil
    }

    private func store() {
        guard !deleted else { return }
        // Ein leerer Eintrag, der nie ausgefüllt wurde, wird nicht gespeichert.
        let empty = item.name.trimmingCharacters(in: .whitespaces).isEmpty && item.photo == nil && item.receipt == nil
            && item.extraPhotos.isEmpty
            && item.aiHigh == 0 && (item.purchasePrice ?? 0) == 0 && (item.ownNewValue ?? 0) == 0
        if empty {
            WarrantyReminder.cancel(item.id)
            context.delete(item)
        } else {
            let id = item.id, name = item.name, until = item.warrantyUntil
            Task { await WarrantyReminder.update(itemID: id, name: name, until: until) }
        }
        try? context.save()
        Achievements.evaluate(rooms: rooms, badges: badges)
    }

    static func load(_ pick: PhotosPickerItem?) async -> Data? {
        guard let pick, let data = try? await pick.loadTransferable(type: Data.self), let image = UIImage(data: data) else { return nil }
        return Photo.small(image, maxSide: 1_400)
    }

}

/// Gegenstand-Seite mit Blättern zum vorigen und nächsten Eintrag des Raums.
struct ItemPager: View {
    @Environment(\.theme) private var theme
    let items: [Item]
    @State private var index: Int

    init(items: [Item], start: Item) {
        let list = items.contains(start) ? items : [start]
        self.items = list
        _index = State(initialValue: list.firstIndex(of: start) ?? 0)
    }

    private func step(_ delta: Int) {
        var next = index + delta
        while items.indices.contains(next), items[next].isDeleted { next += delta }
        if items.indices.contains(next) { index = next }
    }

    var body: some View {
        NavigationStack {
            if items.indices.contains(index), !items[index].isDeleted {
                ItemEditView(item: items[index])
                    .id(items[index].id)
                    .toolbar {
                        if items.count > 1 {
                            ToolbarItemGroup(placement: .bottomBar) {
                                Button { step(-1) } label: { Image(systemName: "chevron.up") }
                                    .disabled(index == 0)
                                    .accessibilityLabel(T("pager.previous"))
                                Spacer()
                                Text(T("pager.position", "\(index + 1)", "\(items.count)"))
                                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
                                Spacer()
                                Button { step(1) } label: { Image(systemName: "chevron.down") }
                                    .disabled(index >= items.count - 1)
                                    .accessibilityLabel(T("pager.next"))
                            }
                        }
                    }
            }
        }
    }
}
