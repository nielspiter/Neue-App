import SwiftUI
import PhotoCore

/// „Bon gelesen“ – Platz 1 Variante 2 „Bon neben Ergebnis + Bon-Streifen“ (`entwuerfe/bilder/bon-2.jpg`).
/// Schätzung der KI: gebucht wird erst mit „Stimmt“. Felder zeigen neutral „gut lesbar“ oder den Stempel „bitte prüfen“.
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
                VStack(alignment: .leading, spacing: 16) {
                    head
                    HStack(alignment: .top, spacing: 14) {
                        ReceiptPaper(reading: reading, currency: code)
                            .frame(width: 150)
                        fields
                    }
                    strip
                    if let hint = splitHint { hintBox(hint) }
                    MRRule(strong: true)
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("receipt.after")).mr(.body).foregroundStyle(MR.ink)
                        Spacer()
                        Text(store.perDayAfter(draft.amount).money(code)).mr(.figure).foregroundStyle(MR.ink)
                    }
                }
                .padding(.horizontal, 16)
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
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Button { scan.close() } label: { MRIcon(glyph: .close, size: 22).foregroundStyle(MR.ink) }
                    .buttonStyle(.plain)
                    .frame(minWidth: 44, minHeight: 44)
                    .accessibilityLabel(T("common.close"))
                Spacer()
                Text(T("receipt.title")).mr(.title).foregroundStyle(MR.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text(T("receipt.photoCount", 1, max(scan.images.count, 1))).mr(.note).foregroundStyle(MR.sub)
            }
            Text(T("receipt.estimate")).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
            if scan.isDemo { MRStamp(T("receipt.demo")) }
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
                Text(draft.amount.money(code)).mr(.moneyLarge).foregroundStyle(MR.ink)
            }
            MRRule()
            field(T("receipt.merchant"), unsure: merchantUnsure) {
                Text(draft.merchant.isEmpty ? T("receipt.unknown") : draft.merchant).mr(.bodyBold).foregroundStyle(MR.ink)
                    .lineLimit(2)
            }
            MRRule()
            field(T("receipt.date"), unsure: dateUnsure) {
                Text(draft.date.dayAndTime).mr(.bodyBold).foregroundStyle(MR.ink).lineLimit(1).minimumScaleFactor(0.7)
            }
            MRRule()
            field(T("receipt.pot"), unsure: potUnsure) {
                Menu {
                    ForEach(Category.spending) { c in
                        Button(c.title) { draft.category = c }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(draft.category.title).mr(.bodyBold).lineLimit(2)
                        MRIcon(glyph: .chevronDown, size: 12)
                    }
                    .foregroundStyle(MR.ink)
                }
            }
        }
    }

    private func field<Value: View>(_ name: String, unsure: Bool, @ViewBuilder value: () -> Value) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 6) {
                MRField(name)
                Spacer(minLength: 4)
                if unsure {
                    MRStamp(T("stamp.check"))
                } else {
                    HStack(spacing: 3) {
                        MRIcon(glyph: .check, size: 11)
                        Text(T("receipt.readable")).mr(.stamp)
                    }
                    .foregroundStyle(MR.sub)
                    .fixedSize()
                }
            }
            value()
        }
        .padding(.vertical, 9)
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
            let order = groups.map(\.category)
            let total = positive.reduce(Decimal(0)) { $0 + $1.amount }.double
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    MRField(T("receipt.strip", positive.count))
                    Spacer()
                    Text(T("receipt.strip.width")).mr(.note).foregroundStyle(MR.sub)
                }
                GeometryReader { geo in
                    let gap: CGFloat = 2
                    let usable = max(0, geo.size.width - gap * CGFloat(positive.count - 1))
                    HStack(spacing: gap) {
                        ForEach(Array(positive.enumerated()), id: \.offset) { _, item in
                            Rectangle()
                                .fill(mrSeriesColor(order.firstIndex(of: item.category) ?? 3))
                                .frame(width: total > 0 ? usable * CGFloat(item.amount.double / total) : 0)
                        }
                    }
                }
                .frame(height: 26)
                .accessibilityHidden(true)
                FlowLayout(spacing: 12) {
                    ForEach(Array(groups.enumerated()), id: \.offset) { index, group in
                        HStack(spacing: 6) {
                            Rectangle().fill(mrSeriesColor(index)).frame(width: 12, height: 12)
                            Text(group.category.title).mr(.note).foregroundStyle(MR.ink)
                            Text(group.amount.plain).mr(.moneySmall).foregroundStyle(MR.ink)
                        }
                    }
                }
            }
        }
    }

    // MARK: Aufteilen

    /// Posten, die nicht zur Hauptkategorie passen (z. B. Spülmittel auf einem Lebensmittel-Bon).
    private var splitHint: (item: String, category: Category)? {
        guard let other = draft.items.first(where: { $0.category != draft.category && $0.amount > 0 }) else { return nil }
        return (other.text, other.category)
    }

    private func hintBox(_ hint: (item: String, category: Category)) -> some View {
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
                Text(split ? T("receipt.split.undo") : T("receipt.split")).mr(.bodyBold).underline().foregroundStyle(MR.ink)
            }
            .buttonStyle(.plain)
            .frame(minHeight: 44)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(MR.tint)
        .mrFrame()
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
        VStack(alignment: .leading, spacing: 10) {
            Text(T("receipt.privacy")).mr(.note).foregroundStyle(MR.sub)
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
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(MR.bg)
    }
}

/// Abbild des Bons: Geschäft und Summe umrandet, Zackenrand unten.
struct ReceiptPaper: View {
    let reading: ReceiptReading
    let currency: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(reading.merchant.isEmpty ? "?" : reading.merchant)
                .mr(.moneySmall).bold()
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(4)
                .overlay(Rectangle().strokeBorder(MR.line, lineWidth: MR.border))
            MRRule(dashed: true, color: MR.ink.opacity(0.4))
            ForEach(Array(reading.items.prefix(8).enumerated()), id: \.offset) { _, item in
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(item.text).lineLimit(1)
                    Spacer(minLength: 2)
                    Text(Decimal(item.amount).cents.plain)
                }
                .font(MR.font(.moneySmall))
                .minimumScaleFactor(0.7)
            }
            if reading.items.count > 8 {
                Text(verbatim: "… +\(reading.items.count - 8)").mr(.moneySmall)
            }
            HStack {
                Text(T("receipt.sum")).bold()
                Spacer(minLength: 2)
                Text(Decimal(reading.total).cents.plain).bold()
            }
            .font(MR.font(.moneySmall))
            .padding(4)
            .overlay(Rectangle().strokeBorder(MR.line, lineWidth: MR.border))
            if !reading.date.isEmpty {
                Text(reading.date).mr(.moneySmall).foregroundStyle(MR.sub)
            }
        }
        .foregroundStyle(MR.ink)
        .padding(8)
        .padding(.bottom, 8)
        .background(MR.card, in: ZigzagBottom())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("receipt.paper.a11y", reading.merchant, Decimal(reading.total).cents.money(currency)))
    }
}

/// Rechteck mit gezacktem unteren Rand (abgerissener Bon).
struct ZigzagBottom: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let tooth: CGFloat = 6
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - tooth))
        var x = rect.maxX
        var down = true
        while x > rect.minX {
            x = max(rect.minX, x - tooth)
            p.addLine(to: CGPoint(x: x, y: down ? rect.maxY : rect.maxY - tooth))
            down.toggle()
        }
        p.closeSubpath()
        return p
    }
}
