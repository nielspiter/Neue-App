import SwiftUI
import PhotoCore

/// „Bon prüfen“: gelesen von der KI, gebucht wird erst mit „<Betrag> buchen“. Unsichere Felder tragen in Bernstein „bitte prüfen“.
struct ReceiptResultView: View {
    @Environment(BudgetStore.self) private var store
    let scan: ScanResult<ReceiptReading>
    let onConfirm: ([Entry]) -> Void
    let onShown: () -> Void

    @State private var draft: Entry
    @State private var split = false
    @State private var editing = false
    @State private var pickingDate = false
    @State private var showPhoto = false
    @State private var allItems = false
    /// Betrag in der Währung von Quedo eingetragen, nachdem der Bon eine andere hatte.
    @State private var isConverted = false
    @State private var editsAmount = false
    @State private var leaving: Leaving?
    @State private var isBooked = false

    private enum Leaving { case close, retake }

    init(scan: ScanResult<ReceiptReading>, onConfirm: @escaping ([Entry]) -> Void, onShown: @escaping () -> Void) {
        self.scan = scan
        self.onConfirm = onConfirm
        self.onShown = onShown
        _draft = State(initialValue: scan.output.draft(now: MRClock.now))
    }

    private var reading: ReceiptReading { scan.output }
    /// Fremde Währung auf dem Bon, solange der Betrag noch nicht umgerechnet ist.
    private var foreign: String? { isConverted ? nil : reading.otherCurrency(than: store.currency) }
    /// So steht der Betrag da: in der Währung des Bons, bis er umgerechnet ist.
    private var code: String { foreign ?? store.currency }

    /// So viele Posten sind gleich zu sehen, lange Bons klappen auf.
    private static let shortList = 8

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        head
                        totalBlock.padding(.top, 8)
                        fields.padding(.top, 8)
                        items
                        if let hint = splitHint { splitLine(hint).padding(.top, 16) }
                        if foreign == nil, store.summary().income > 0 {
                            AfterLine(now: store.summary(), then: store.summary(adding: draft.amount, on: draft.date), isEmpty: draft.amount <= 0, currency: code)
                                .padding(.top, 12)
                        }
                        Text(T("receipt.privacy").mrTied).mr(.note).foregroundStyle(MR.sub).mrWrap().padding(.top, 16).id("end")
                    }
                    .padding(.horizontal, MRGrid.margin)
                    .padding(.top, MRGrid.top)
                    .padding(.bottom, 16)
                }
                .task { await shotScroll(proxy) }
            }
            foot
        }
        .mrScreen()
        .onAppear(perform: onShown)
        .sheet(isPresented: $editing) {
            EntryEditView(entry: draft, onSave: take)
        }
        .sheet(isPresented: $pickingDate) { DayPicker(title: T("receipt.date"), date: $draft.date, through: store.today) }
        .sheet(isPresented: $showPhoto) { ReceiptPhotoSheet(images: scan.images) }
        // Der Bon ist schon gelesen und zählt: Ein Tipp daneben wirft ihn nicht weg.
        .confirmationDialog(T("receipt.discard.title"), isPresented: Binding(get: { leaving != nil }, set: { if !$0 { leaving = nil } }),
                            titleVisibility: .visible, presenting: leaving) { way in
            Button(T(way == .close ? "receipt.discard" : "receipt.newPhoto"), role: .destructive) {
                if way == .close { scan.close() } else { scan.retake() }
            }
            Button(T("draft.keep"), role: .cancel) {}
        }
    }

    /// Geändert zurück aus dem Blatt. Aus Franken werden nie still Euro: Erst ein neuer oder bestätigter Betrag gilt, und die Posten
    /// in der fremden Währung gehen nicht mit.
    private func take(_ edited: Entry) {
        let isNewAmount = edited.amount != draft.amount || editsAmount
        let wasForeign = foreign != nil
        draft = edited
        split = false
        if wasForeign && isNewAmount {
            isConverted = true
            draft.items = []
        }
    }

    private func edit(amount: Bool) {
        editsAmount = amount
        editing = true
    }

    /// Nur für Bildschirmfotos: der untere Teil.
    private func shotScroll(_ proxy: ScrollViewProxy) async {
        guard UserDefaults.standard.bool(forKey: "shotScroll") else { return }
        try? await Task.sleep(nanoseconds: 500_000_000)
        proxy.scrollTo("end", anchor: .bottom)
    }

    // MARK: Kopf

    private var head: some View {
        VStack(alignment: .leading, spacing: 0) {
            MRCloseHead(title: T("receipt.check.title"), label: T("receipt.discard"), id: "discard") { leaving = .close }
            Text(T("receipt.check.hint").mrTied).mr(.text).foregroundStyle(MR.sub).mrWrap().padding(.top, 4)
            HStack(spacing: 12) {
                Button { showPhoto = true } label: { MRLink(T("receipt.viewPhoto"), type: .link, glyph: .doc) }
                    .buttonStyle(.plain)
                Spacer(minLength: 0)
                if scan.isDemo { Text(T("receipt.demo")).mr(.note).foregroundStyle(MR.sub) }
            }
        }
    }

    // MARK: Gesamtsumme

    private var totalUnsure: Bool {
        let unreadable = reading.unreadable.joined(separator: " ").lowercased()
        return reading.confidence == "low" || reading.total <= 0 || unreadable.contains("total") || unreadable.contains("summe")
    }

    private var totalBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                Text(T("receipt.total")).mr(.text).foregroundStyle(MR.sub)
                if totalUnsure { MRCheckNote(text: T("stamp.check")) }
            }
            // Bei großer Schrift und langem Betrag steht der Verweis darunter.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 12) {
                    sum
                    changeAmount
                }
                VStack(alignment: .leading, spacing: 0) {
                    sum
                    changeAmount
                }
            }
            if let foreign { Text(T("receipt.otherCurrency", foreign, store.currency)).mr(.link).foregroundStyle(MR.over).mrWrap() }
        }
    }

    @ViewBuilder
    private var sum: some View {
        if draft.amount > 0 {
            BigAmount(text: draft.amount.plain, currency: code, type: .figure)
        } else {
            Text(T("receipt.unknown")).mr(.text).foregroundStyle(MR.over).frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var changeAmount: some View {
        Button { edit(amount: true) } label: { MRInlineLink(T("receipt.changeAmount")) }
            .buttonStyle(.plain)
            .accessibilityIdentifier("changeAmount")
    }

    // MARK: Felder

    @ViewBuilder
    private var fields: some View {
        let unreadable = reading.unreadable.joined(separator: " ").lowercased()
        let categories = Set(reading.items.map(\.category))
        let unknown = draft.merchant.isEmpty ? T("receipt.unknown") : draft.merchant
        VStack(spacing: 0) {
            Button { edit(amount: false) } label: {
                field(T("receipt.merchant"), unknown, glyph: .chevronRight, unsure: reading.merchant.trimmed.isEmpty, first: true)
            }
            .buttonStyle(.plain)
            Button { pickingDate = true } label: {
                field(T("receipt.date"), draft.date.day(store.today), unsure: !reading.isDateSure(now: store.today) || unreadable.contains("dat"))
            }
            .buttonStyle(.plain)
            Menu {
                ForEach(store.spendingCategories) { c in Button(c.title) { draft.category = c } }
            } label: {
                field(T("receipt.category"), draft.category.title, unsure: reading.confidence != "high" || categories.count > 1 || draft.category == .other)
            }
            MRRule()
        }
    }

    private func field(_ title: String, _ value: String, glyph: MRGlyph = .chevronDown, unsure: Bool, first: Bool = false) -> some View {
        MRFormRow(title: title, first: first, hasNote: unsure) {
            if unsure { MRCheckNote(text: T("stamp.check")) }
        } value: {
            MRValue(text: value, glyph: glyph)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: Posten

    /// Auch Rabatte und Pfand mit Minus: Sonst stimmt die Postensumme nicht.
    private var listedItems: [ReceiptItem] { draft.items.filter { $0.amount != 0 } }

    @ViewBuilder
    private var items: some View {
        let list = listedItems
        if !list.isEmpty {
            let shown = allItems ? list : Array(list.prefix(Self.shortList))
            MRSectionHead(title: T("receipt.items", list.count)).padding(.top, 16).padding(.bottom, 4)
            ForEach(Array(shown.enumerated()), id: \.offset) { _, item in itemRow(item) }
            if list.count > Self.shortList {
                Button {
                    allItems.toggle()
                } label: {
                    MRLink(allItems ? T("receipt.items.less") : T("receipt.items.all", list.count), type: .link)
                }
                .buttonStyle(.plain)
            }
            sumCheck(list).padding(.top, 8)
        }
    }

    private func itemRow(_ item: ReceiptItem) -> some View {
        MRRow(padding: 6, largePadding: 6) {
            Text(item.text).mr(.link).foregroundStyle(MR.ink).mrWrap()
        } value: {
            Text(item.amount.balancePlain(code)).mr(.amount).foregroundStyle(MR.ink).lineLimit(1).fixedSize()
        }
        .accessibilityElement(children: .combine)
    }

    /// Postensumme gegen die Gesamtsumme: stimmt → grüner Haken; weicht ab → beide Summen neutral, nichts wird korrigiert.
    @ViewBuilder
    private func sumCheck(_ list: [ReceiptItem]) -> some View {
        let sum = list.reduce(Decimal(0)) { $0 + $1.amount }
        if abs((sum - draft.amount).double) < 0.005 {
            HStack(alignment: .top, spacing: 6) {
                MRIcon(glyph: .check, size: 20, lineWidth: 2).padding(.leading, -5)
                Text(T("receipt.sumOk", draft.amount.money(code))).mr(.link).mrWrap()
            }
            .foregroundStyle(MR.ok)
        } else {
            Text(T("receipt.sumDiff", sum.balancePlain(code), draft.amount.money(code))).mr(.link).foregroundStyle(MR.sub).mrWrap()
        }
    }

    // MARK: Aufteilen

    /// Posten, die nicht zur Hauptkategorie passen (z. B. Spülmittel auf einem Lebensmittel-Bon). Nur wenn sich der Bon wirklich teilen
    /// lässt: Sonst stünde da „wird aufgeteilt“, und gebucht würde ein Betrag.
    private var splitHint: (item: String, category: Category)? {
        guard foreign == nil, ReceiptSplit.entries(draft).count > 1, let other = draft.items.first(where: { $0.category != draft.category && $0.amount > 0 }) else { return nil }
        return (other.text, other.category)
    }

    private func splitLine(_ hint: (item: String, category: Category)) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            MRRule()
            Text(split ? T("receipt.split.done") : T("receipt.split.hint", hint.item, hint.category.title)).mr(.link).foregroundStyle(MR.ink).mrWrap()
                .padding(.top, 12)
            Button {
                split.toggle()
                Haptics.tick()
            } label: { MRLink(split ? T("receipt.split.undo") : T("receipt.split")) }
                .buttonStyle(.plain)
            MRRule()
        }
    }

    /// Nur einmal, auch bei zwei schnellen Tipps.
    private func book() {
        guard !isBooked else { return }
        isBooked = true
        onConfirm(entriesToBook)
    }

    /// Buchungen beim Bestätigen: eine, oder aufgeteilt je Kategorie der Posten.
    private var entriesToBook: [Entry] { split ? ReceiptSplit.entries(draft) : [draft] }

    // MARK: Unten

    private var foot: some View {
        MRFoot {
            Button {
                if draft.amount > 0 && foreign == nil { book() } else { edit(amount: true) }
            } label: {
                Text(draft.amount > 0 && foreign == nil ? T("receipt.book", draft.amount.money(code)) : T("receipt.enterAmount"))
            }
            .buttonStyle(MRButtonStyle())
            Button { leaving = .retake } label: { MRLink(T("receipt.newPhoto")) }
                .buttonStyle(.plain)
                .padding(.top, 4)
                .padding(.bottom, -14)
        }
    }
}

/// Teilt einen Bon nach den Kategorien seiner Posten auf. Die Summe bleibt auf den Cent die des Bons.
enum ReceiptSplit {
    static func entries(_ draft: Entry) -> [Entry] {
        var others: [Category: Decimal] = [:]
        for item in draft.items where item.category != draft.category { others[item.category, default: 0] += item.amount }
        // Nur was nach Rabatten noch übrig ist, wird eine eigene Buchung; alles andere bleibt in der Hauptbuchung.
        let parts = others.filter { $0.value > 0 }.sorted { $0.key.rawValue < $1.key.rawValue }
        let sum = parts.reduce(Decimal(0)) { $0 + $1.value }
        guard sum > 0, sum < draft.amount else { return [draft] }
        let moved = Set(parts.map(\.key))
        var main = draft
        main.amount = (draft.amount - sum).cents
        main.items = draft.items.filter { !moved.contains($0.category) }
        return [main] + parts.map { part -> Entry in
            var e = draft
            e.id = UUID()
            e.category = part.key
            e.amount = part.value.cents
            e.items = draft.items.filter { $0.category == part.key }
            return e
        }
    }
}

/// „Bon ansehen“: die eigenen Fotos (nur auf dem iPhone angezeigt).
struct ReceiptPhotoSheet: View {
    @Environment(\.dismiss) private var dismiss
    let images: [UIImage]

    var body: some View {
        MRSheetPage {
            MRCloseHead(title: T("receipt.viewPhoto")) { dismiss() }
            VStack(spacing: 16) {
                ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .circular))
                        .accessibilityLabel(T("receipt.photoCount", index + 1, images.count))
                }
            }
            .padding(.top, 16)
        } foot: { EmptyView() }
    }
}
