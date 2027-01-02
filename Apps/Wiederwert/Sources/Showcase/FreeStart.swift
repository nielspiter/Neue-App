import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung der Startseite (`LookVariant.bold`, Entwurf Runde 21 „stapel-a“): Das dringendste Teil ist die Überschrift, sein
// offener Schritt steht darunter, dann das Bild groß und ein Knopf, der weiterführt. Die übrigen Teile stehen klein zu dritt
// nebeneinander. Verkauftes und die anderen Stände liegen im Menü „…“. Die Daten und Wege liefert weiter `StackView`.

/// Aufbau der Seite (reine Regeln, testbar).
enum FreeStartPlan {
    static let gap: CGFloat = 12

    static func isUsed(_ look: LookVariant) -> Bool { look == .bold }

    /// Groß steht das erste Teil, das etwas braucht, sonst das neueste.
    static func hero<Item>(_ items: [Item], needs: (Item) -> Bool, date: (Item) -> Date) -> Int? {
        if let index = items.firstIndex(where: needs) { return index }
        return items.indices.max { date(items[$0]) < date(items[$1]) }
    }

    /// Drei kleine Teile nebeneinander; passt das längste Wort nicht in seine Spalte, zwei.
    static func columns(count: Int, width: CGFloat, widest: CGFloat) -> Int {
        guard count > 0 else { return 0 }
        let most = min(3, count)
        guard most == 3 else { return most }
        let one: CGFloat = (width - 2 * gap) / 3
        return widest * 1.06 <= one ? 3 : 2
    }

    /// Höhe des großen Bildes: so hoch, dass über der Suche noch die erste kleine Reihe ganz zu sehen ist.
    static func pictureRange(alone: Bool, large: Bool, short: Bool) -> ClosedRange<CGFloat> {
        if large { return 150...150 }
        let least: CGFloat = short ? 150 : 200
        return least...(alone ? 460 : 390)
    }

    /// Luft zwischen Kachelrand und Inhalt der kleinen Teile.
    static let inset: CGFloat = 8

    static func smallHeight(short: Bool) -> CGFloat { short ? 70 : 100 }

    static func rows<Item>(_ items: [Item], columns: Int) -> [[Item]] {
        guard columns > 0 else { return [] }
        return stride(from: 0, to: items.count, by: columns).map { start in
            Array(items[start..<min(start + columns, items.count)])
        }
    }
}

/// Breite des längsten Wortes in der Schrift, in der es gezeigt wird: Kein Wort darf mitten im Wort brechen.
enum WordWidth {
    static func words(_ texts: [String]) -> [String] {
        texts.flatMap { text in text.split { $0.isWhitespace }.map(String.init) }
    }

    static func widest(_ texts: [String], style: UIFont.TextStyle, weight: UIFont.Weight, type: DynamicTypeSize) -> CGFloat {
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(type))
        let size: CGFloat = UIFont.preferredFont(forTextStyle: style, compatibleWith: traits).pointSize
        let font = UIFont.systemFont(ofSize: size, weight: weight)
        let widths: [CGFloat] = words(texts).map { word in
            (word as NSString).size(withAttributes: [.font: font]).width
        }
        return (widths.max() ?? 0).rounded(.up)
    }

    /// Schriftgröße, in der das längste Wort mit etwas Luft in die Zeile passt.
    static func fitting(_ size: CGFloat, widest: CGFloat, width: CGFloat) -> CGFloat {
        let needed: CGFloat = widest * 1.06
        guard needed > width, width > 0 else { return size }
        return (size * width / needed).rounded(.down)
    }
}

/// Was beim großen Teil ansteht: das Teil als Überschrift, darunter sein offener Schritt mit dem Preis, und ein Knopf.
struct FreeStep: Equatable {
    enum Goal: Equatable { case item, sell, ship, scan }

    let headline: String
    /// „Größe fehlt noch“; `nil`, wenn die Überschrift schon den Stand nennt (alles verkauft).
    let state: String?
    /// Der Schritt ist offen: farbig, wie bei den kleinen Teilen.
    let isOpen: Bool
    /// Leise dahinter: der Preis.
    let detail: String?
    let button: String
    let goal: Goal

    var spoken: String { FreeWords.spoken([headline, state, detail]) }

    @MainActor
    static func make(_ content: StackRowContent, item: ClosetItem, allSold: Bool) -> FreeStep {
        let price: String? = content.priceOpen ? nil : content.price
        let needs: Bool = content.isOpen && !item.stage.isSold
        func step(_ state: String, _ button: String, _ goal: Goal = .item) -> FreeStep {
            FreeStep(headline: content.title, state: state, isOpen: needs, detail: price, button: button, goal: goal)
        }
        if item.stage.isSold {
            let ships = item.stage == .sold
            let button = T(ships ? "stack.task.ship" : "stack.scan.next")
            let goal: Goal = ships ? .ship : .scan
            guard allSold else { return step(T("stack.filter.sold"), button, goal) }
            return FreeStep(headline: T("free.allSold"), state: nil, isOpen: false, detail: FreeWords.spoken([content.title, price]),
                            button: button, goal: goal)
        }
        guard content.isOpen else {
            if item.stage >= .listed { return step(T("stack.filter.online"), T("earn3.sell"), .sell) }
            return step(T("show.state.started"), T("show.publish.continue.short"))
        }
        let missing = MissingCount.fields(item)
        let asked: BoerseField? = ask(missing, priceOpen: content.priceOpen)
        // Kommt danach noch mehr, steht es gleich dabei: Mit der Größe allein ist das Inserat nicht fertig.
        let more: String? = asked.flatMap { also($0, missing: missing) }
        switch asked {
        case .size?: return step(more ?? T("show.line.size"), T("size.question.add"))
        case .price?: return step(more ?? T("price.step.open"), T("price.step.title"))
        case let field?: return step(more ?? FreeLine.text(field, item: item), T("show.offer.complete"))
        case nil: return step(content.nextTask ?? content.status, T("missing.next"))
        }
    }

    /// „Größe und 5 weitere Angaben fehlen“; `nil`, wenn nur diese eine fehlt.
    static func also(_ field: BoerseField, missing: [BoerseField]) -> String? {
        let others: Int = missing.filter { $0 != field }.count
        guard others > 0 else { return nil }
        let name: String = BoerseAssistant.fieldName(field)
        return others == 1 ? T("free.missing.one", name) : T("free.missing.many", name, others)
    }

    /// Die Größe zuerst, dann der noch offene Preis, dann die übrigen Angaben.
    static func ask(_ missing: [BoerseField], priceOpen: Bool) -> BoerseField? {
        if missing.contains(.size) { return .size }
        if priceOpen { return .price }
        return missing.first
    }
}

/// Zeile unter dem Namen: der nächste Schritt beim Namen („Größe fehlt noch“) statt einer Zahl.
@MainActor
enum FreeLine {
    static func make(_ content: StackRowContent, item: ClosetItem, begun: Bool = false) -> WareLine {
        guard !item.stage.isSold, content.isOpen, let field = first(MissingCount.fields(item)) else {
            return WareLine.make(content, item: item, begun: begun)
        }
        return WareLine(text: text(field, item: item), open: true)
    }

    /// Die Größe fragen Käufer zuerst; sonst die erste offene Angabe.
    nonisolated static func first(_ fields: [BoerseField]) -> BoerseField? { fields.contains(.size) ? .size : fields.first }

    /// Unter einem kleinen Bild genügt der Stand; die Börse sagt VoiceOver.
    static func short(_ line: WareLine, item: ClosetItem) -> String {
        if item.stage.isSold { return WareLine.soldTiny(item) }
        return line.open ? line.text : T(item.stage >= .listed ? "stack.filter.online" : "show.state.started")
    }

    static func text(_ field: BoerseField, item: ClosetItem) -> String {
        if field == .size { return T("show.line.size") }
        if field == .category, let part = MissingFlow.categoryPart(item) { return part.question }
        return T("show.offer.missing.one", BoerseAssistant.fieldName(field))
    }
}

/// Misst die Höhe einer Stelle, ohne etwas zu zeigen.
struct FreeProbe: View {
    let read: (CGFloat) -> Void

    var body: some View {
        GeometryReader { proxy in
            let value: CGFloat = proxy.size.height
            Color.clear
                .onAppear { read(value) }
                .onChange(of: value) { _, new in read(new) }
        }
        .accessibilityHidden(true)
    }
}

/// Text, Bild, Text: Das Bild in der Mitte nimmt, was bis zur Suche übrig bleibt. Passt es nicht, rollt die Seite.
struct FreeFold: Layout {
    let height: CGFloat
    let range: ClosedRange<CGFloat>

    private func heights(_ width: CGFloat, _ subviews: Subviews) -> [CGFloat] {
        let free = ProposedViewSize(width: width, height: nil)
        var result: [CGFloat] = subviews.indices.map { index in index == 1 ? 0 : subviews[index].sizeThatFits(free).height }
        guard result.count > 1 else { return result }
        let content: CGFloat = result.reduce(0, +)
        result[1] = FoldLayout.photoHeight(available: height, content: content, range: range)
        return result
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        return CGSize(width: width, height: heights(width, subviews).reduce(0, +))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for (view, height) in zip(subviews, heights(bounds.width, subviews)) {
            view.place(at: CGPoint(x: bounds.minX, y: y), proposal: ProposedViewSize(width: bounds.width, height: height))
            y += height
        }
    }
}

@MainActor
enum FreeWords {
    static func weak(_ weakness: PhotoWeakness?) -> String? { weakness.map { $0.text + " · " + T("show.photo.retake") } }
    nonisolated static func spoken(_ parts: [String?]) -> String { parts.compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: ", ") }

    /// „4 Teile, zusammen 115 €“: was noch zu verkaufen ist; „bisher“, solange ein Preis offen ist. Ist alles verkauft, wie viele es waren.
    static func total(open: Int, sold: Int, money: String?, pricesOpen: Bool = false) -> String {
        guard open > 0 else { return StackFilter.sold.accessibilityLabel(count: sold) }
        let count: String = open == 1 ? T("free.count.one") : T("free.count.many", open)
        guard let money, open > 1 else { return spoken([count, money]) }
        return T(pricesOpen ? "free.total.sofar" : "free.total.all", count, money)
    }
}

/// Das Teil als Überschrift, darunter der offene Schritt und der Preis.
struct FreeHeadline: View {
    let step: FreeStep
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        let large = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 3) {
            Balanced {
                Text(step.headline).font(.system(size: titleSize, weight: .semibold))
                    .foregroundStyle(style.primaryText.color)
                    .lineLimit(large ? nil : 2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            line.font(.body)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(step.spoken)
        .accessibilityAddTraits(.isHeader)
        .accessibilityHint(T("stack.row.menuHint"))
    }

    private var line: Text {
        let style = SurfaceStyle.current
        let color: Color = step.isOpen ? style.accentText.color : style.primaryText.color
        let detail: Text = Text(step.detail ?? "").foregroundColor(style.secondaryText.color)
        guard let state = step.state else { return detail }
        let first: Text = Text(state).fontWeight(.medium).foregroundColor(color)
        guard step.detail != nil else { return first }
        return first + Text(verbatim: " · ").foregroundColor(style.secondaryText.color) + detail
    }

    /// Schriftgrad der Überschrift; ein sehr langes Wort im Namen macht sie kleiner, statt mitten im Wort zu brechen.
    private var titleSize: CGFloat {
        let text: UIFont.TextStyle = PhoneSize.isShort || typeSize.isAccessibilitySize ? .title1 : .largeTitle
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(typeSize))
        let normal: CGFloat = UIFont.preferredFont(forTextStyle: text, compatibleWith: traits).pointSize
        let widest = WordWidth.widest([step.headline], style: text, weight: .semibold, type: typeSize)
        return WordWidth.fitting(normal, widest: widest, width: PhoneSize.size.width - 40)
    }
}

/// Das Teil groß in der Mitte, so hoch wie der freie Platz. Ein schwaches Foto steht darunter beim Namen.
struct FreeHeroPicture: View {
    let item: ClosetItem
    let content: StackRowContent
    @State private var weakness: PhotoWeakness?

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { proxy in
                CutoutPicture(item: item, photo: content.photo, box: proxy.size) { weakness = $0 }
            }
            if !item.stage.isSold, let weak = FreeWords.weak(weakness) {
                Text(weak).font(.subheadline.weight(.medium)).foregroundStyle(SurfaceStyle.current.accentText.color)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
        }
        .padding(.horizontal, 20)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(FreeWords.spoken([content.title, item.stage.isSold ? nil : FreeWords.weak(weakness)]))
    }
}

/// Eines der übrigen Teile: klein, mit Name, Preis und Stand.
struct FreeSmall: View {
    let item: ClosetItem
    let content: StackRowContent
    @State private var weakness: PhotoWeakness?

    static func title(_ content: StackRowContent) -> String { FreeWords.spoken([content.title, content.priceOpen ? nil : content.price]) }

    var body: some View {
        let style = SurfaceStyle.current
        let line = FreeLine.make(content, item: item)
        let weak: String? = item.stage.isSold ? nil : FreeWords.weak(weakness)
        VStack(spacing: 0) {
            GeometryReader { proxy in
                CutoutPicture(item: item, photo: content.photo, box: proxy.size) { weakness = $0 }
            }
            .frame(height: FreeStartPlan.smallHeight(short: PhoneSize.isShort))
            .padding(.bottom, 9)
            Text(Self.title(content)).font(.callout.weight(.semibold)).foregroundStyle(style.primaryText.color)
                .lineLimit(3)
            state(line)
            if let weakness, weak != nil {
                Text(weakness.text).font(.footnote.weight(.medium)).foregroundStyle(style.accentText.color)
            }
        }
        .minimumScaleFactor(0.8)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(FreeStartPlan.inset)
        .padding(.vertical, 2)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(style.secondaryButtonFill.color, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(FreeWords.spoken([Self.title(content), line.text, weak]))
        .accessibilityHint(T("stack.row.menuHint"))
    }

    /// „Online“ trägt einen vollen Haken, „Begonnen“ einen leeren Kreis und leise Schrift: auch ohne Farbe zu unterscheiden.
    private func state(_ line: WareLine) -> some View {
        let style = SurfaceStyle.current
        let isLive: Bool = item.stage >= .listed
        let color: Color = line.open ? style.accentText.color : isLive ? style.primaryText.color : style.secondaryText.color
        let words: Text = Text(FreeLine.short(line, item: item))
        let sign: Text = Text(Image(systemName: isLive ? "checkmark.circle.fill" : "circle.dotted")) + Text(verbatim: " ")
        let shown: Text = line.open || item.stage.isSold ? words : sign + words
        return shown.font(.callout.weight(line.open || isLive ? .medium : .regular))
            .foregroundStyle(color)
            .lineLimit(3)
    }
}

/// Leerer Start: Überschrift, ein Satz und ein Beispiel; das Wort „Beispiel“ hält es ehrlich. Ein Tipp aufs Bild öffnet die Kamera.
struct FreeEmpty: View {
    let onScan: () -> Void
    @State private var image: UIImage?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        let height: CGFloat = typeSize.isAccessibilitySize ? 150 : PhoneSize.isShort ? 230 : 350
        let box = CGSize(width: PhoneSize.size.width - 40, height: height)
        VStack(alignment: .leading, spacing: 0) {
            Text(T("show.empty.title")).font((PhoneSize.isShort ? Font.title : .largeTitle).weight(.semibold))
                .foregroundStyle(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            Text(T("show.empty.body")).font(.body).foregroundStyle(style.secondaryText.color).padding(.top, 4)
            Button {
                Haptics.tap()
                onScan()
            } label: {
                VStack(spacing: 14) {
                    Group {
                        if let image { StandingPiece(image: image, size: CutoutPicture.fitted(image.size, in: box)) } else { Color.clear }
                    }
                    .frame(width: box.width, height: box.height, alignment: .bottom)
                    Text(T("corner.example")).font(.subheadline).foregroundStyle(style.secondaryText.color)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, PhoneSize.isShort ? 14 : 28)
            .accessibilityElement(children: .ignore)
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel(T("stack.scan.first"))
            .accessibilityIdentifier("emptyShowcase")
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 20)
        .task { image = FreeSamples.cutoutData(FreeSamples.pullover).flatMap(UIImage.init(data:)) }
    }
}
