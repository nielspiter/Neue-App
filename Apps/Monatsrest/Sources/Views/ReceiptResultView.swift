import SwiftUI
import PhotoCore

/// „Bon prüfen“: Schätzung der KI: gebucht wird erst mit „<Betrag> buchen“. Unsichere Felder zeigen neutral „● bitte prüfen“.
struct ReceiptResultView: View {
    @Environment(BudgetStore.self) private var store
    let scan: ScanResult<ReceiptReading>
    let onConfirm: ([Entry]) -> Void
    let onShown: () -> Void

    @State private var draft: Entry
    @State private var split = false
    @State private var editing = false
    @State private var showPhoto = false
    @State private var allItems = false

    init(scan: ScanResult<ReceiptReading>, onConfirm: @escaping ([Entry]) -> Void, onShown: @escaping () -> Void) {
        self.scan = scan
        self.onConfirm = onConfirm
        self.onShown = onShown
        _draft = State(initialValue: scan.output.draft(now: CoreClock.now))
    }

    private var reading: ReceiptReading { scan.output }
    private var code: String { store.currency }

    /// Posten, die nach dem Lesen höchstens 8 Zeilen zeigen (lange Bons klappen auf).
    private static let shortList = 8

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head
                    totalBlock
                        .padding(.top, 22)
                    fields
                        .padding(.top, 14)
                    items
                    if let hint = splitHint {
                        hintLine(hint)
                            .padding(.top, 16)
                    }
                    if store.summary().income > 0 {
                        afterLine.padding(.top, 18)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            bottom
        }
        .mrScreen()
        .onAppear(perform: onShown)
        .sheet(isPresented: $editing) {
            EntryEditView(entry: draft, onSave: { edited in
                draft = edited
                split = false
            })
        }
        .sheet(isPresented: $showPhoto) {
            ReceiptPhotoSheet(images: scan.images)
        }
    }

    // MARK: Kopf

    private var head: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Button { scan.retake() } label: {
                    HStack(spacing: 4) {
                        MRIcon(glyph: .chevronLeft, size: 14)
                        Text(T("receipt.newPhoto")).mr(.body).lineLimit(1)
                    }
                    .foregroundStyle(MR.sub)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Spacer(minLength: 8)
                Button { showPhoto = true } label: {
                    HStack(spacing: 6) {
                        MRIcon(glyph: .doc, size: 18)
                        Text(T("receipt.viewPhoto")).mr(.body).lineLimit(1)
                    }
                    .foregroundStyle(MR.ac)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            Text(T("receipt.check.title")).mr(.title).foregroundStyle(MR.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 14)
            Text(T("receipt.check.hint")).mr(.body).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
            if scan.isDemo { MRCheckNote(text: T("receipt.demo"), warn: true) }
        }
    }

    // MARK: Gesamtsumme

    private var totalUnsure: Bool {
        let unreadable = reading.unreadable.joined(separator: " ").lowercased()
        return reading.confidence == "low" || reading.total <= 0 || unreadable.contains("total") || unreadable.contains("summe")
    }

    private var totalBlock: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Text(T("receipt.total")).mr(.pill).foregroundStyle(MR.sub)
                    if totalUnsure { MRCheckNote(text: T("stamp.check"), warn: true) }
                }
                Text(draft.amount > 0 ? draft.amount.money(code) : T("receipt.unknown"))
                    .mr(.figure)
                    .foregroundStyle(draft.amount > 0 ? MR.ink : MR.over)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
            Spacer(minLength: 8)
            Button { editing = true } label: { MRLink(T("receipt.change")) }
                .buttonStyle(.plain)
        }
    }

    // MARK: Prüfzeilen

    private var fields: some View {
        let merchantUnsure = reading.merchant.trimmed.isEmpty
        let unreadable = reading.unreadable.joined(separator: " ").lowercased()
        let dateUnsure = reading.date.trimmed.isEmpty || unreadable.contains("dat")
        let categories = Set(reading.items.map(\.category))
        let potUnsure = reading.confidence != "high" || categories.count > 1 || draft.category == .other
        return VStack(alignment: .leading, spacing: 0) {
            checkRow(T("receipt.merchant"), unsure: merchantUnsure) {
                Button { editing = true } label: {
                    HStack(spacing: 6) {
                        Text(draft.merchant.isEmpty ? T("receipt.unknown") : draft.merchant)
                            .mr(.bodyLarge).foregroundStyle(MR.ink)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 4)
                        MRIcon(glyph: .chevronRight, size: 14).foregroundStyle(MR.ac)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            checkRow(T("receipt.date"), unsure: dateUnsure) {
                DatePicker(T("receipt.date"), selection: $draft.date, in: ...store.today, displayedComponents: .date)
                    .labelsHidden()
                    .datePickerStyle(.compact)
                    .tint(MR.ac)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            checkRow(T("receipt.category"), unsure: potUnsure) {
                Menu {
                    ForEach(Category.spending) { c in
                        Button(c.title) { draft.category = c }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(draft.category.title).mr(.bodyLarge).foregroundStyle(MR.ink).lineLimit(2)
                        Spacer(minLength: 4)
                        MRIcon(glyph: .chevronDown, size: 12).foregroundStyle(MR.ac)
                    }
                    .contentShape(Rectangle())
                }
            }
        }
    }

    /// Prüfzeile: Name links (100 pt), Wert rechts; bei großer Schrift untereinander.
    private func checkRow<Value: View>(_ name: String, unsure: Bool, @ViewBuilder value: () -> Value) -> some View {
        let label = VStack(alignment: .leading, spacing: 2) {
            Text(name).mr(.pill).foregroundStyle(MR.sub)
            if unsure { MRCheckNote(text: T("stamp.check"), warn: true) }
        }
        let content = value()
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 12) {
                label.frame(width: 100, alignment: .leading)
                content
            }
            VStack(alignment: .leading, spacing: 4) {
                label
                content
            }
        }
        .frame(minHeight: 48)
        .padding(.vertical, 4)
    }

    // MARK: Posten

    /// Auch Rabatte und Pfand mit Minus: Sonst stimmt die Postensumme nicht.
    private var listedItems: [ReceiptItem] { draft.items.filter { $0.amount != 0 } }

    @ViewBuilder
    private var items: some View {
        let list = listedItems
        if !list.isEmpty {
            let shown = allItems ? list : Array(list.prefix(Self.shortList))
            VStack(alignment: .leading, spacing: 0) {
                MRRule(color: MR.line)
                    .padding(.top, 20)
                MRSectionHead(title: T("receipt.items", list.count)) {
                    Button { editing = true } label: { MRLink(T("book.edit"), type: .pill) }
                        .buttonStyle(.plain)
                }
                .padding(.top, 12)
                ForEach(Array(shown.enumerated()), id: \.offset) { _, item in
                    itemRow(item)
                }
                if list.count > Self.shortList {
                    Button {
                        withAnimation(.easeOut(duration: 0.2)) { allItems.toggle() }
                    } label: {
                        MRLink(allItems ? T("receipt.items.less") : T("receipt.items.all", list.count), type: .pill)
                    }
                    .buttonStyle(.plain)
                }
                sumCheck(list)
                    .padding(.top, 12)
            }
        }
    }

    private func itemRow(_ item: ReceiptItem) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(item.text).mr(.body).foregroundStyle(MR.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Text(item.amount.balancePlain(code)).mr(.money).foregroundStyle(MR.ink).lineLimit(1)
        }
        .padding(.vertical, 7)
        .accessibilityElement(children: .combine)
    }

    /// Postensumme gegen die Gesamtsumme: stimmt → grüner Haken; weicht ab → beide Summen neutral, nichts wird korrigiert.
    private func sumCheck(_ list: [ReceiptItem]) -> some View {
        let sum = list.reduce(Decimal(0)) { $0 + $1.amount }
        let diff = abs((sum - draft.amount).double)
        return Group {
            if diff < 0.005 {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    MRIcon(glyph: .check, size: 15).foregroundStyle(MR.ok)
                    Text(T("receipt.sumOk", draft.amount.money(code))).mr(.pill).foregroundStyle(MR.ok)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                Text(T("receipt.sumDiff", sum.money(code), draft.amount.money(code))).mr(.pill).foregroundStyle(MR.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Aufteilen

    /// Posten, die nicht zur Hauptkategorie passen (z. B. Spülmittel auf einem Lebensmittel-Bon).
    private var splitHint: (item: String, category: Category)? {
        guard let other = draft.items.first(where: { $0.category != draft.category && $0.amount > 0 }) else { return nil }
        return (other.text, other.category)
    }

    private func hintLine(_ hint: (item: String, category: Category)) -> some View {
        HStack(alignment: .center, spacing: 10) {
            Text(split ? T("receipt.split.done") : T("receipt.split.hint", hint.item, hint.category.title))
                .mr(.note)
                .foregroundStyle(MR.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 6)
            Button {
                split.toggle()
                Haptics.tick()
            } label: {
                Text(split ? T("receipt.split.undo") : T("receipt.split")).mr(.bodyStrong).foregroundStyle(MR.ac)
            }
            .buttonStyle(.plain)
            .frame(minHeight: 44)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 4)
        .background(MR.tint, in: RoundedRectangle(cornerRadius: MR.radiusSmall, style: .continuous))
    }

    private var afterLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(T("receipt.after")).mr(.body).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Text(store.perDayAfter(draft.amount).money(code)).mr(.moneyLarge).foregroundStyle(MR.ink)
                .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
    }

    /// Buchungen beim Bestätigen: eine, oder aufgeteilt je Kategorie der Posten.
    private var entriesToBook: [Entry] { split ? ReceiptSplit.entries(draft) : [draft] }

    // MARK: Unten

    private var bottom: some View {
        VStack(spacing: 10) {
            Text(T("receipt.notBooked")).mr(.note).foregroundStyle(MR.sub)
            Button {
                guard draft.amount > 0 else {
                    editing = true
                    return
                }
                onConfirm(entriesToBook)
            } label: {
                Text(draft.amount > 0 ? T("receipt.book", draft.amount.money(code)) : T("receipt.enterAmount"))
            }
            .buttonStyle(MRButtonStyle(kind: draft.amount > 0 ? .primary : .frame))
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(T("receipt.privacy")).mr(.caption).foregroundStyle(MR.sub)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Button { scan.close() } label: { MRLink(T("receipt.discard"), type: .pill, color: MR.sub) }
                    .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(MR.bg)
        .overlay(alignment: .top) { MRRule() }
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
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: MR.radiusSmall, style: .continuous))
                            .accessibilityLabel(T("receipt.photoCount", index + 1, images.count))
                    }
                }
                .padding(20)
            }
            .mrScreen()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }
                }
            }
        }
    }
}
