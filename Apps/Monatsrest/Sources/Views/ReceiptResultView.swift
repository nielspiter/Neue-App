import SwiftUI
import PhotoCore

/// „Bon gelesen“ – Platz 1 v2 „Bon neben Ergebnis + Posten-Streifen“ (`entwuerfe/bilder/bon-2.jpg`).
/// Schätzung der KI: gebucht wird erst mit „Stimmt“. Felder zeigen neutral „● gut lesbar“ oder „● bitte prüfen“.
struct ReceiptResultView: View {
    @Environment(BudgetStore.self) private var store
    let scan: ScanResult<ReceiptReading>
    let onConfirm: ([Entry]) -> Void
    let onShown: () -> Void

    @State private var draft: Entry
    @State private var split = false
    @State private var editing = false

    init(scan: ScanResult<ReceiptReading>, onConfirm: @escaping ([Entry]) -> Void, onShown: @escaping () -> Void) {
        self.scan = scan
        self.onConfirm = onConfirm
        self.onShown = onShown
        _draft = State(initialValue: scan.output.draft())
    }

    private var reading: ReceiptReading { scan.output }
    private var code: String { store.currency }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    head
                    HStack(alignment: .top, spacing: 16) {
                        ReceiptPaper(reading: reading, currency: code)
                            .frame(width: 136)
                            .padding(.top, 4)
                        fields
                    }
                    strip
                    if let hint = splitHint { hintLine(hint) }
                    afterLine
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            bottom
        }
        .mrScreen()
        .onAppear(perform: onShown)
        .sheet(isPresented: $editing) {
            EntryEditView(entry: draft, isNew: true) { edited in
                draft = edited
                split = false
            }
        }
    }

    // MARK: Kopf

    private var head: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Button { scan.close() } label: { MRRoundIcon(glyph: .close) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.close"))
                Spacer()
                Text(T("receipt.title")).mr(.titleSmall).foregroundStyle(MR.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text(T("receipt.photoCount", 1, max(scan.images.count, 1))).mr(.note).foregroundStyle(MR.mute)
                    .frame(minWidth: 44, alignment: .trailing)
            }
            if scan.isDemo { MRCheckNote(text: T("receipt.demo"), warn: true) }
        }
    }

    // MARK: Felder

    private var fields: some View {
        let unreadable = reading.unreadable.joined(separator: " ").lowercased()
        let totalUnsure = reading.confidence == "low" || reading.total <= 0 || unreadable.contains("total") || unreadable.contains("summe")
        let merchantUnsure = reading.merchant.trimmed.isEmpty
        let dateUnsure = reading.date.trimmed.isEmpty || unreadable.contains("dat")
        let categories = Set(reading.items.map(\.category))
        let potUnsure = reading.confidence != "high" || categories.count > 1 || draft.category == .other
        return VStack(alignment: .leading, spacing: 0) {
            field(T("receipt.total"), unsure: totalUnsure) {
                Text(draft.amount.money(code)).mr(.figure).foregroundStyle(MR.ink)
                    .lineLimit(1).minimumScaleFactor(0.5)
            }
            MRRule()
            field(T("receipt.merchant"), unsure: merchantUnsure) {
                Text(draft.merchant.isEmpty ? T("receipt.unknown") : draft.merchant).mr(.value).foregroundStyle(MR.ink)
                    .lineLimit(2)
            }
            MRRule()
            field(T("receipt.date"), unsure: dateUnsure) {
                Text(draft.date.dayAndTime).mr(.value).foregroundStyle(MR.ink).lineLimit(1).minimumScaleFactor(0.7)
            }
            MRRule()
            field(T("receipt.pot"), unsure: potUnsure) {
                Menu {
                    ForEach(Category.spending) { c in
                        Button(c.title) { draft.category = c }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(draft.category.title).mr(.value).lineLimit(2)
                        MRIcon(glyph: .chevronDown, size: 12)
                    }
                    .foregroundStyle(MR.ink)
                }
            }
            MRRule()
        }
    }

    private func field<Value: View>(_ name: String, unsure: Bool, @ViewBuilder value: () -> Value) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 6) {
                Text(name).mr(.field).foregroundStyle(MR.sub)
                Spacer(minLength: 4)
                MRCheckNote(text: unsure ? T("stamp.check") : T("receipt.readable"), warn: unsure)
            }
            value()
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }

    // MARK: Bon-Streifen

    /// Summen je Kategorie in der Reihenfolge des ersten Auftretens (nur positive Posten).
    private var groups: [(category: Category, amount: Decimal)] {
        var order: [Category] = []
        var sums: [Category: Decimal] = [:]
        for item in draft.items where item.amount > 0 {
            if sums[item.category] == nil { order.append(item.category) }
            sums[item.category, default: 0] += item.amount
        }
        return order.map { (category: $0, amount: sums[$0] ?? 0) }
    }

    @ViewBuilder
    private var strip: some View {
        let positive = draft.items.filter { $0.amount > 0 }
        if !positive.isEmpty {
            let parts = groups
            let total = parts.reduce(Decimal(0)) { $0 + $1.amount }.double
            VStack(alignment: .leading, spacing: 10) {
                Text(T("receipt.strip", positive.count)).mr(.section).foregroundStyle(MR.sub)
                    .accessibilityAddTraits(.isHeader)
                GeometryReader { geo in
                    let gap: CGFloat = 4
                    let usable = max(0, geo.size.width - gap * CGFloat(max(parts.count - 1, 0)))
                    HStack(spacing: gap) {
                        ForEach(Array(parts.enumerated()), id: \.offset) { index, part in
                            Capsule(style: .continuous)
                                .fill(mrSeriesColor(index))
                                .frame(width: total > 0 ? usable * CGFloat(part.amount.double / total) : 0)
                        }
                    }
                }
                .frame(height: 8)
                .accessibilityHidden(true)
                FlowLayout(spacing: 14) {
                    ForEach(Array(parts.enumerated()), id: \.offset) { index, part in
                        legendItem(index: index, category: part.category, amount: part.amount)
                    }
                }
            }
        }
    }

    private func legendItem(index: Int, category: Category, amount: Decimal) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Circle().fill(mrSeriesColor(index)).frame(width: 6, height: 6)
                .alignmentGuide(.firstTextBaseline) { d in d[.bottom] + 3 }
            Text(category.title).mr(.note).foregroundStyle(MR.ink)
            Text(amount.money(code)).mr(.moneySmall).foregroundStyle(MR.ink)
        }
        .accessibilityElement(children: .combine)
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
                Text(split ? T("receipt.split.undo") : T("receipt.split")).mr(.bodyStrong).underline().foregroundStyle(MR.ink)
            }
            .buttonStyle(.plain)
            .frame(minHeight: 44)
        }
        .padding(.leading, 13)
        .overlay(alignment: .leading) {
            Capsule(style: .continuous).fill(MR.ac).frame(width: 3).padding(.vertical, 8)
        }
    }

    private var afterLine: some View {
        VStack(spacing: 0) {
            MRRule()
            HStack(alignment: .firstTextBaseline) {
                Text(T("receipt.after")).mr(.body).foregroundStyle(MR.sub)
                Spacer()
                Text(store.perDayAfter(draft.amount).money(code)).mr(.moneyLarge).foregroundStyle(MR.ink)
            }
            .padding(.top, 14)
        }
        .accessibilityElement(children: .combine)
    }

    /// Buchungen beim Bestätigen: eine, oder aufgeteilt je Kategorie der Posten.
    private var entriesToBook: [Entry] {
        guard split else { return [draft] }
        var others: [Category: Decimal] = [:]
        for item in draft.items where item.category != draft.category {
            others[item.category, default: 0] += item.amount
        }
        let othersSum = others.values.reduce(Decimal(0), +)
        guard othersSum > 0, othersSum < draft.amount else { return [draft] }
        var main = draft
        main.amount = (draft.amount - othersSum).cents
        main.items = draft.items.filter { $0.category == draft.category }
        var out = [main]
        for (category, amount) in others.sorted(by: { $0.key.rawValue < $1.key.rawValue }) where amount > 0 {
            var e = draft
            e.id = UUID()
            e.category = category
            e.amount = amount.cents
            e.items = draft.items.filter { $0.category == category }
            out.append(e)
        }
        return out
    }

    // MARK: Unten

    private var bottom: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("receipt.estimate") + " " + T("receipt.privacy")).mr(.note).foregroundStyle(MR.mute)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                Button(T("receipt.change")) { editing = true }
                    .buttonStyle(MRButtonStyle(kind: .frame))
                    .frame(width: 120)
                Button {
                    guard draft.amount > 0 else {
                        editing = true
                        return
                    }
                    onConfirm(entriesToBook)
                } label: {
                    HStack(spacing: 8) {
                        MRIcon(glyph: .check, size: 18)
                        Text(T("receipt.confirm"))
                    }
                }
                .buttonStyle(MRButtonStyle(kind: .primary))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 10)
        .background(MR.bg)
    }
}

/// Abbild des Bons: weißes Papier, leicht gedreht, Geschäft und Summe mit `acsoft` markiert.
struct ReceiptPaper: View {
    let reading: ReceiptReading
    let currency: String

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(reading.merchant.isEmpty ? "?" : reading.merchant)
                .font(Self.mono.weight(.semibold))
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 3)
                .background(MR.acsoft, in: RoundedRectangle(cornerRadius: 2, style: .continuous))
            MRRule(dashed: true, color: MR.ink.opacity(0.35))
            ForEach(Array(reading.items.prefix(8).enumerated()), id: \.offset) { _, item in
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(item.text).lineLimit(1)
                    Spacer(minLength: 2)
                    Text(Decimal(item.amount).cents.plain)
                }
                .font(Self.mono)
                .minimumScaleFactor(0.7)
            }
            if reading.items.count > 8 {
                Text(verbatim: "… +\(reading.items.count - 8)").font(Self.mono)
            }
            MRRule(dashed: true, color: MR.ink.opacity(0.35))
            HStack {
                Text(T("receipt.sum"))
                Spacer(minLength: 2)
                Text(Decimal(reading.total).cents.plain)
            }
            .font(Self.mono.weight(.semibold))
            .padding(.horizontal, 3)
            .padding(.vertical, 3)
            .background(MR.acsoft, in: RoundedRectangle(cornerRadius: 2, style: .continuous))
            if !reading.date.isEmpty {
                Text(reading.date).font(Self.mono).foregroundStyle(MR.sub)
            }
        }
        .foregroundStyle(MR.ink)
        .padding(10)
        .background(MR.paper, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
        .mrShadow()
        .rotationEffect(.degrees(-1.2))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("receipt.paper.a11y", reading.merchant, Decimal(reading.total).cents.money(currency)))
    }

    /// Kassenschrift des Bons (gleich breit, wächst mit Dynamic Type).
    private static var mono: Font { .system(.caption2, design: .monospaced) }
}
