import SwiftUI
import SwiftData
import PhotosUI
import UniformTypeIdentifiers
import PhotoCore

/// Alle Angaben, die ein Versicherer sehen will. Oben Foto und Name, dann Wert, Beleg und der Rest. Jedes Feld ist frei änderbar.
struct ItemEditView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    @Query(sort: \Item.createdAt) private var allItems: [Item]
    @FocusState private var onBrand: Bool
    @Bindable var item: Item

    /// Wofür gerade ein Bild gesucht wird.
    private enum Target { case main, more, receipt }
    private enum Field { case own, price }

    @State private var target = Target.main
    @State private var picks: [PhotosPickerItem] = []
    @State private var showLibrary = false
    @State private var showCamera = false
    @State private var showFiles = false
    @State private var fileNote: String?
    @State private var date = Date.now
    @State private var hasDate = false
    @State private var warranty = Date.now
    @State private var hasWarranty = false
    @State private var amounts = AmountDraft()
    @FocusState private var typing: Field?
    @State private var showReceipt = false
    @State private var loaded = false
    @State private var deleted = false
    @State private var confirmDelete = false
    @State private var confirmReceiptRemove = false
    @State private var removingPhoto: ItemPhoto?
    @State private var suggestion: ReceiptReader.Suggestion?
    @State private var nothingRead = false
    @State private var shared: SharedFile?
    /// Darf iOS Mitteilungen zeigen? Danach richtet sich, was unter der Garantie steht.
    @State private var mayRemind = false
    @State private var denied = false
    /// Stand beim Öffnen; nur bei einer echten Änderung wird an eine frische Sicherung erinnert.
    @State private var before: ItemState?

    var body: some View {
        if deleted || item.isGone {
            Tone.page.ignoresSafeArea()
        } else {
            form
        }
    }

    private var form: some View {
        ScrollViewReader { reader in
            fields.onAppear {
                // Nur für automatische Bildschirmfotos: `-shotReceipt euro`, `foreign` oder `ask` zeigt einen gelesenen Beleg.
                guard let kind = UserDefaults.standard.string(forKey: "shotReceipt") else { return }
                // `count`: Beleg über 600 € für vier Stück.
                if kind == "count" {
                    item.setCount(4)
                    item.setReceiptTotal(600)
                    amounts.fill(from: item)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { reader.scrollTo("receipt.total", anchor: .center) }
                    return
                }
                suggestion = ReceiptReader.Suggestion(date: .now, amount: 1_299, merchant: "Media Markt",
                                                      currency: kind == "foreign" ? .foreign("zł") : (kind == "ask" ? .unknown : .euro))
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { reader.scrollTo("receipt", anchor: .top) }
            }
        }
    }

    private var fields: some View {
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
                Button(T("common.done")) {
                    // Scheitert es, bleibt die Seite mit allen Eingaben offen.
                    if save() { dismiss() }
                }
                .accessibilityIdentifier("item.done")
            }
            // Die Zifferntastatur hat keine eigene Taste zum Beenden.
            ToolbarItemGroup(placement: .keyboard) {
                if typing != nil {
                    Spacer()
                    Button(T("common.done")) { typing = nil }.accessibilityIdentifier("item.amount.done")
                }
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
        .photosPicker(isPresented: $showLibrary, selection: $picks, maxSelectionCount: target == .more ? 6 : 1, matching: .images)
        .fileImporter(isPresented: $showFiles, allowedContentTypes: [.pdf, .image]) { openFile($0) }
        .fullScreenCover(isPresented: $showCamera) {
            OnePhotoCamera { image in if let data = Photo.small(image, maxSide: 1_400) { use([data]) } }
        }
        .alert(fileNote ?? "", isPresented: Binding(get: { fileNote != nil }, set: { if !$0 { fileNote = nil } })) {
            Button(T("common.ok"), role: .cancel) {}
        }
        .onChange(of: picks) { _, new in loadPicks(new) }
        // Ein Betrag gilt, sobald das Feld verlassen ist, nicht bei jeder Ziffer.
        .onChange(of: typing) { old, _ in if old != nil { commitAmounts() } }
        .onChange(of: phase) { _, new in if new != .active { save() } }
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
            if item.photo == nil { sourceMenu(T("edit.photo.add"), .main).ruledRow() }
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
                if item.photo != nil { sourceMenu(T("edit.photo.change"), .main) }
                if !item.extraPhotos.isEmpty { extraPhotos }
                sourceMenu(T("edit.photos.more"), .more)
            }
            .ruledRow()
        }
    }

    private func sourceMenu(_ title: String, _ wanted: Target) -> some View {
        PhotoSourceMenu(title: title, onFile: wanted == .receipt ? { showFiles = true } : nil,
                        onCamera: { open(wanted) { showCamera = true } }, onLibrary: { open(wanted) { showLibrary = true } })
    }

    private func open(_ wanted: Target, _ show: () -> Void) {
        target = wanted
        show()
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
                        Button(T("edit.photos.remove"), role: .destructive) { removingPhoto = extra }
                    } label: {
                        ItemThumb(data: extra.data, piece: .other)
                    }
                    .accessibilityLabel(T("edit.photo.a11y"))
                }
            }
            .padding(.vertical, 4)
        }
        .confirmationDialog(T("photo.remove.title"), isPresented: Binding(get: { removingPhoto != nil }, set: { if !$0 { removingPhoto = nil } }),
                            titleVisibility: .visible, presenting: removingPhoto) { extra in
            Button(T("edit.photos.remove"), role: .destructive) {
                context.delete(extra)
                context.sichernOderMelden(behalten: true)
            }
        } message: { _ in
            Text(T("remove.final"))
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
        let isAsking = amounts.own.isEmpty && typing != .own
        let title = isAsking ? T("edit.own.enter") : T("edit.own")
        return euroField(title, text: $amounts.own, field: .own, isAsking: isAsking)
            .contentShape(Rectangle())
            .onTapGesture { typing = .own }
            .accessibilityIdentifier("item.own")
    }

    private var count: Binding<Int> {
        Binding(get: { item.count }, set: {
            // Erst gilt, was gerade getippt ist; danach zeigt das Feld den neu geteilten Preis je Stück.
            commitAmounts()
            item.setCount($0)
            amounts.fill(from: item)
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
                if let suggestion { reading(suggestion).id("receipt") }
                if nothingRead { Text(T("edit.receipt.read.nothing")).font(.subheadline).foregroundStyle(Tone.mute) }
                sourceMenu(item.receipt == nil ? T("edit.receipt.add") : T("edit.receipt.change"), .receipt)
                    .accessibilityIdentifier("item.receipt.add")
                if item.receipt == nil {
                    Toggle(T("edit.receipt.gone"), isOn: $item.receiptUnavailable)
                } else {
                    Button(T("edit.receipt.remove"), role: .destructive) { confirmReceiptRemove = true }
                        .confirmationDialog(T("receipt.remove.title"), isPresented: $confirmReceiptRemove, titleVisibility: .visible) {
                            Button(T("edit.receipt.remove"), role: .destructive) {
                                item.setReceipt([])
                                suggestion = nil
                                nothingRead = false
                            }
                        } message: {
                            Text(T("remove.final"))
                        }
                }
                euroField(T("edit.price"), text: $amounts.price, field: .price).accessibilityIdentifier("item.price")
                if let total = item.receiptTotal, item.count > 1 {
                    Text(T("edit.receipt.total", Euro.exact(total), "\(item.count)")).font(.subheadline).foregroundStyle(Tone.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .id("receipt.total")
                }
                if let foreign = item.foreignPriceText {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("edit.foreign", foreign)).foregroundStyle(Tone.ink)
                        Text(T("edit.foreign.d")).font(.footnote).foregroundStyle(Tone.mute)
                        Button(T("edit.foreign.remove")) {
                            item.foreignPrice = nil
                            item.foreignCurrency = nil
                        }
                        .buttonStyle(.borderless).frame(minHeight: 44)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                Toggle(T("edit.date.known"), isOn: Binding(get: { hasDate }, set: { on in
                    hasDate = on
                    setPurchaseDate(on ? Self.noon(date) : nil)
                }))
                if hasDate {
                    DatePicker(T("edit.date"), selection: Binding(get: { date }, set: { new in
                        date = new
                        setPurchaseDate(Self.noon(new))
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
            if let amount = found.amount { currencyLines(amount, found.currency) }
            Text(T("edit.receipt.read.check")).font(.footnote).foregroundStyle(Tone.mute)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 24) {
                Button(T("edit.receipt.read.apply")) { apply(found) }.fontWeight(.semibold)
                    // Erst klären, ob es Euro sind.
                    .disabled(found.amount != nil && found.currency == .unknown)
                Button(T("edit.receipt.read.ignore")) { suggestion = nil }
            }
            .buttonStyle(.borderless)
            .frame(minHeight: 44)
        }
        .font(.subheadline)
        .foregroundStyle(Tone.ink)
        .padding(.vertical, 4)
    }

    /// Der Betrag so, wie er auf dem Beleg steht. Ist die Währung nicht zu sehen, fragt Habgut, statt Euro anzunehmen.
    @ViewBuilder private func currencyLines(_ amount: Double, _ currency: ReceiptCurrency) -> some View {
        switch currency {
        case .euro:
            Text(Euro.exact(amount))
        case .foreign(let mark):
            Text(verbatim: "\(Amount.exact(amount)) \(mark)")
            Text(T("edit.receipt.foreign")).fixedSize(horizontal: false, vertical: true)
        case .unknown:
            Text(Amount.exact(amount))
            Text(T("edit.receipt.currency.ask")).fontWeight(.semibold).fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 24) {
                Button(T("edit.receipt.currency.yes")) { suggestion?.currency = .euro }
                Button(T("edit.receipt.currency.no")) { suggestion?.amount = nil }
            }
            .buttonStyle(.borderless)
            .frame(minHeight: 44)
        }
    }

    @ViewBuilder private var receiptSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(Array(item.receiptPages.enumerated()), id: \.offset) { _, data in
                        if let image = UIImage(data: data) { Image(uiImage: image).resizable().scaledToFit() }
                    }
                }
                .padding(24)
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
                    .focused($onBrand)
                    .accessibilityIdentifier("item.brand")
                if onBrand { brandChoices }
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

    /// Schon einmal eingetragene Marken zum Antippen.
    @ViewBuilder private var brandChoices: some View {
        let others: [String] = allItems.filter { $0.id != item.id }.map(\.brandModel)
        ForEach(BrandSuggestions.make(typed: item.brandModel, brands: others), id: \.self) { brand in
            Button {
                item.brandModel = brand
                onBrand = false
            } label: {
                Text(brand)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(T("edit.brand.use", brand))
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
                        item.warrantySuggested = false
                    }), displayedComponents: .date)
                    if !isExpired, WarrantyReminder.remindDate(until: warranty) != nil {
                        Toggle(T("edit.warranty.remind"), isOn: Binding(get: { !item.warrantyReminderOff }, set: { item.warrantyReminderOff = !$0 }))
                            .accessibilityIdentifier("item.warranty.remind")
                    }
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
        if item.warrantyReminderOff { return T("edit.warranty.off") }
        if mayRemind { return T("edit.warranty.reminder", WarrantyReminder.leadDays) }
        return denied ? T("reminder.denied") : T("edit.warranty.ask")
    }

    private func setWarranty(_ on: Bool) {
        hasWarranty = on
        guard on else {
            item.warrantyUntil = nil
            item.warrantySuggested = false
            return
        }
        if item.warrantyUntil == nil {
            warranty = Item.suggestedWarranty(from: item.purchaseDate ?? .now)
            item.warrantySuggested = true
        }
        item.warrantyUntil = Self.noon(warranty)
        // Nur hier, nach dem eigenen Fingertipp, fragt iOS nach Mitteilungen.
        Task {
            await Reminders.requestPermission()
            await readPermission()
        }
    }

    /// Eine nur vorgeschlagene Garantie zieht mit dem Kaufdatum mit.
    private func setPurchaseDate(_ new: Date?) {
        item.setPurchaseDate(new)
        if let until = item.warrantyUntil { warranty = until }
    }

    // MARK: Rest

    private var moreSection: some View {
        Section {
            Group {
                Button(T("edit.pdf")) {
                    commitAmounts()
                    let section = Export.Section(title: item.room?.name ?? "", items: [item])
                    if let url = Export.writePDF(kind: .inventory, sections: [section], check: nil) {
                        shared = SharedFile(url: url)
                    } else {
                        fileNote = T("export.failed")
                    }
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

    @ViewBuilder private func euroField(_ title: String, text: Binding<String>, field target: Field, isAsking: Bool = false) -> some View {
        let field = HStack(spacing: 6) {
            TextField(isAsking ? "" : "0", text: text)
                .focused($typing, equals: target)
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
    static func noon(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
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
        before = ItemState(item)
        if let value = item.purchaseDate {
            hasDate = true
            date = value
        }
        if let value = item.warrantyUntil {
            hasWarranty = true
            warranty = value
        }
        amounts.fill(from: item)
        loaded = true
    }

    /// Getippte Beträge gelten jetzt.
    private func commitAmounts() {
        guard loaded, !deleted, !item.isGone else { return }
        amounts.commit(to: item)
    }

    private func loadPicks(_ new: [PhotosPickerItem]) {
        guard !new.isEmpty else { return }
        let wanted = target
        Task {
            var pages: [Data] = []
            for pick in new { if let data = await Self.load(pick) { pages.append(data) } }
            picks = []
            target = wanted
            use(pages)
            if let note = Self.loadNote(missing: new.count - pages.count, of: new.count) { Sicherungsfehler.zeigen(note) }
        }
    }

    /// Bilder aus Kamera oder Mediathek an ihren Platz.
    private func use(_ pictures: [Data]) {
        guard let first = pictures.first, !item.isGone else { return }
        switch target {
        case .main:
            item.photo = first
        case .more:
            // Weitere Fotos (Rückseite, Typenschild, Schaden): nur für die Liste, keine KI.
            for (index, data) in pictures.enumerated() {
                let extra = ItemPhoto(data: data)
                extra.createdAt = Date.now.addingTimeInterval(Double(index) / 1_000)
                context.insert(extra)
                extra.item = item
            }
            context.sichernOderMelden(behalten: true)
        case .receipt:
            readReceipt([first], isDocument: false)
        }
    }

    private func openFile(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else {
            fileNote = T("file.unopened")
            return
        }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        do {
            let file = try ReceiptFile.load(Data(contentsOf: url))
            guard !item.isGone else { return }
            if file.isCut { fileNote = T("receipt.file.cut", "\(file.pages.count)", "\(file.pageCount)") }
            readReceipt(file.pages, isDocument: file.isDocument)
        } catch ReceiptFile.Failure.locked {
            fileNote = T("receipt.file.locked")
        } catch ReceiptFile.Failure.unreadable {
            fileNote = T("receipt.file.failed")
        } catch {
            fileNote = T("file.unopened")
        }
    }

    private func readReceipt(_ pages: [Data], isDocument: Bool) {
        item.setReceipt(pages, isDocument: isDocument)
        suggestion = nil
        nothingRead = false
        Task {
            // Datum und Betrag vom Beleg lesen, nur auf dem iPhone; der Nutzer entscheidet.
            let found = await ReceiptReader.read(pages.compactMap { UIImage(data: $0) })
            // Inzwischen ersetzt oder entfernt: Dann gehört das Gelesene zu nichts mehr.
            guard !item.isGone, item.receipt == pages.first else { return }
            suggestion = found.isEmpty ? nil : found
            nothingRead = found.isEmpty
        }
    }

    private func apply(_ found: ReceiptReader.Suggestion) {
        // Erst übernehmen, was gerade getippt ist, dann den Beleg; sonst überschriebe das Feld ihn beim Verlassen.
        commitAmounts()
        item.take(found)
        amounts.fill(from: item)
        if let day = item.purchaseDate {
            date = day
            hasDate = true
        }
        if let until = item.warrantyUntil { warranty = until }
        suggestion = nil
    }

    /// Gleiches Stück noch einmal (z. B. zweiter Stuhl): alles außer Seriennummer und Beleg.
    private func duplicate() {
        commitAmounts()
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
        // Der Belegbetrag gilt nur einmal: Kopiert stünde derselbe Einkauf doppelt in der Liste.
        copy.purchasePrice = item.receiptTotal == nil ? item.purchasePrice : nil
        copy.purchaseDate = item.purchaseDate
        copy.photo = item.photo
        copy.shapeRaw = item.shapeRaw
        copy.spotX = item.spotX
        context.insert(copy)
        copy.room = item.room
        guard context.sichernOderMelden(behalten: true) else {
            // Nur die Kopie zurücknehmen: Was in dieser Sache gerade getippt wurde, bleibt.
            context.delete(copy)
            return
        }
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
            guard store.sichernOderMelden() else { return }
            ChangeLog.note()
            RoomSetup.refreshReminders(store)
        }
    }

    private func store() {
        guard !deleted, !item.isGone else { return }
        save()
        // Nur von Kamera oder Auswahl verdeckt: Der noch leere Eintrag wartet auf sein Foto.
        if showCamera || showLibrary || showFiles || showReceipt { return }
        // Ein leerer Eintrag, der nie ausgefüllt wurde, wird nicht gespeichert.
        if item.isBlank {
            context.delete(item)
            try? context.save()
        }
        RoomSetup.refreshReminders(context)
    }

    /// Eingaben übernehmen und sichern: beim Schließen, beim Blättern und wenn die App in den Hintergrund geht.
    @discardableResult
    private func save() -> Bool {
        guard loaded, !deleted, !item.isGone else { return true }
        commitAmounts()
        let now = ItemState(item)
        if let before, before != now, !item.isBlank { ChangeLog.note() }
        before = now
        return context.sichernOderMelden(behalten: true)
    }

    static func load(_ pick: PhotosPickerItem?) async -> Data? {
        guard let pick, let data = try? await pick.loadTransferable(type: Data.self), let image = UIImage(data: data) else { return nil }
        return Photo.small(image, maxSide: 1_400)
    }

    /// Satz zu Fotos, die sich nicht laden ließen (etwa noch in iCloud); `nil`, wenn alle da sind.
    nonisolated static func loadNote(missing: Int, of count: Int) -> String? {
        guard missing > 0 else { return nil }
        return count == 1 ? T("photo.load.failed") : T("photos.load.failed", "\(missing)", "\(count)")
    }
}

extension Item {
    /// Nichts eingetragen, kein Foto, kein Wert.
    var isBlank: Bool {
        let noText = [name, brandModel, serial, note].allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        let noPictures = photo == nil && receipt == nil && extraPhotos.isEmpty
        let noValue = aiHigh == 0 && (unitPrice ?? 0) == 0 && (ownNewValue ?? 0) == 0
        return noText && noPictures && noValue && purchaseDate == nil && warrantyUntil == nil
    }
}

/// Gegenstand-Seite mit Blättern zum vorigen und nächsten Eintrag (`ItemWalk`).
struct ItemPager: View {
    @State private var walk: ItemWalk

    init(items: [Item], start: Item) { _walk = State(initialValue: ItemWalk(items: items, start: start)) }

    var body: some View {
        NavigationStack {
            if let item = walk.current {
                ItemEditView(item: item)
                    .id(item.id)
                    .toolbar {
                        if walk.items.count > 1 {
                            ToolbarItemGroup(placement: .bottomBar) {
                                Button { walk.step(-1) } label: { Image(systemName: "chevron.up") }
                                    .disabled(!walk.canStep(-1))
                                    .accessibilityLabel(T("pager.previous"))
                                Spacer()
                                Text(T("pager.position", "\(walk.position)", "\(walk.items.count)")).font(.footnote).foregroundStyle(Tone.mute)
                                Spacer()
                                Button { walk.step(1) } label: { Image(systemName: "chevron.down") }
                                    .disabled(!walk.canStep(1))
                                    .accessibilityLabel(T("pager.next"))
                            }
                        }
                    }
            }
        }
        .tint(Tone.line)
    }
}
