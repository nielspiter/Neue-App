import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung der Startseite (`LookVariant.bold`, Entwurf Runde 6): Die Teile stehen freigestellt auf dem Seitengrund, das wichtigste
// groß mit Name, Preis und nächstem Schritt daneben. Erst alles, was noch zu verkaufen ist, dann ein Streifen mit den Verkäufen des Monats.
// Die Daten und Wege liefert weiter `StackView`; bei sehr großer Schrift und unter 360 pt Breite bleibt der bisherige Aufbau.

/// Aufbau der Seite (reine Regeln, testbar).
enum FreeStartPlan {
    enum Style: Equatable { case single, tiles, rows }
    enum Block: Hashable { case hero, others, sold }

    static func isUsed(_ look: LookVariant, largeType: Bool, width: CGFloat) -> Bool {
        look == .bold && !largeType && width >= 360
    }

    /// Bis drei Teile (auf hohen iPhones fünf) mit Kacheln, darüber Zeilen.
    static func style(open: Int, short: Bool) -> Style {
        if open <= 1 { return .single }
        return open - 1 <= (short ? 2 : 4) ? .tiles : .rows
    }

    /// Verkauftes steht immer hinter allem, was noch offen ist.
    static func blocks(open: Int, sold: Int) -> [Block] {
        guard open > 0 else { return [] }
        var blocks: [Block] = [.hero]
        if open > 1 { blocks.append(.others) }
        if sold > 0 { blocks.append(.sold) }
        return blocks
    }

    /// Groß steht das erste Teil, das etwas braucht, sonst das oberste.
    static func hero<Item>(_ items: [Item], needs: (Item) -> Bool) -> Int? {
        items.firstIndex(where: needs) ?? (items.isEmpty ? nil : 0)
    }

    static func heroHeight(_ style: Style, size: CGSize) -> CGFloat {
        let short = size.height < 700
        switch style {
        case .single: return max(200, min(340, size.height - 540))
        case .tiles: return short ? 150 : 222
        case .rows: return short ? 132 : 150
        }
    }

    static func tileHeight(short: Bool) -> CGFloat { short ? 92 : 128 }
    static func soldHeight(short: Bool) -> CGFloat { short ? 44 : 66 }

    static let rowHeight: CGFloat = 76

    /// Zeilenhöhe, bei der über der Suchleiste eine ganze Zeile endet statt eines halben Bildes. `space`: Platz unter dem großen Teil.
    static func rowHeight(space: CGFloat, count: Int) -> CGFloat {
        guard count > 0, space > rowHeight, CGFloat(count) * rowHeight > space else { return rowHeight }
        let fitting = (space / rowHeight).rounded(.down)
        for rows in [fitting, fitting + 1] where rows > 0 {
            let height = space / rows
            if height >= 64, height <= 100 { return height }
        }
        return rowHeight
    }

    /// Verkäufe des laufenden Monats, neueste zuerst; dieselbe Grenze wie bei der Summe (`Selling.periodEarnings`).
    static func soldThisMonth(_ items: [ClosetItem], now: Date = .now, calendar: Calendar = .app) -> [ClosetItem] {
        guard let start = EarningsPeriod.month.start(now: now, calendar: calendar), let end = EarningsPeriod.month.end(now: now, calendar: calendar)
        else { return [] }
        let sold: [ClosetItem] = items.filter { item in
            guard item.stage.isSold, let at = item.soldAt else { return false }
            return at >= start && at < end
        }
        return sold.sorted { ($0.soldAt ?? .distantPast) > ($1.soldAt ?? .distantPast) }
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

    private static func text(_ field: BoerseField, item: ClosetItem) -> String {
        if field == .size { return T("show.line.size") }
        if field == .category, let part = MissingFlow.categoryPart(item) { return part.question }
        return T("show.offer.missing.one", BoerseAssistant.fieldName(field))
    }
}

/// Misst eine Stelle der Seite, ohne etwas zu zeigen.
struct FreeProbe: View {
    /// Name des Bereichs, in dem die Unterkante gezählt wird; `nil` = eigene Höhe.
    var space: String?
    let read: (CGFloat) -> Void

    var body: some View {
        GeometryReader { proxy in
            let value: CGFloat = space.map { proxy.frame(in: .named($0)).maxY } ?? proxy.size.height
            Color.clear
                .onAppear { read(value) }
                .onChange(of: value) { _, new in read(new) }
        }
        .accessibilityHidden(true)
    }
}

/// Das wichtigste Teil: Bild links, rechts Name, Preis und nächster Schritt. Als einziges Teil steht es groß über dem Text.
struct FreeHero: View {
    let item: ClosetItem
    let content: StackRowContent
    let style: FreeStartPlan.Style
    @State private var weakness: PhotoWeakness?

    var body: some View {
        let line = FreeLine.make(content, item: item)
        let price = content.priceOpen ? nil : content.price
        let height = FreeStartPlan.heroHeight(style, size: PhoneSize.size)
        Group {
            if style == .single {
                VStack(alignment: .leading, spacing: 18) {
                    CutoutPicture(item: item, photo: content.photo, box: CGSize(width: PhoneSize.size.width - 40, height: height)) { weakness = $0 }
                    words(line, price: price)
                }
                .padding(.horizontal, 20)
            } else {
                HStack(spacing: PhoneSize.size.width > 390 ? 18 : 14) {
                    CutoutPicture(item: item, photo: content.photo, box: CGSize(width: (height * 0.885).rounded(), height: height)) { weakness = $0 }
                    words(line, price: price)
                }
                .padding(.leading, 14)
                .padding(.trailing, 20)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(FreeWords.spoken([content.title, price, line.text, FreeWords.weak(weakness)]))
        .accessibilityHint(T("stack.row.menuHint"))
    }

    private func words(_ line: WareLine, price: String?) -> some View {
        let style = SurfaceStyle.current
        return VStack(alignment: .leading, spacing: 4) {
            Text(content.title).font(.title3.weight(.semibold)).foregroundStyle(style.primaryText.color)
                .lineLimit(3)
            if let price { BigNumber(text: price, size: self.style == .rows ? 36 : 40) }
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text(line.text).font(.subheadline.weight(line.open ? .medium : .regular))
                if line.open { Image(systemName: "chevron.right").font(.caption.weight(.semibold)) }
            }
            .foregroundStyle(line.open ? style.accentText.color : style.secondaryText.color)
            if let weak = FreeWords.weak(weakness) {
                Text(weak).font(.subheadline.weight(.medium)).foregroundStyle(style.accentText.color)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

@MainActor
enum FreeWords {
    static func weak(_ weakness: PhotoWeakness?) -> String? { weakness.map { $0.text + " · " + T("show.photo.retake") } }
    static func spoken(_ parts: [String?]) -> String { parts.compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: ", ") }
}

/// Die übrigen Teile, solange es wenige sind: zu zweit nebeneinander.
struct FreeTile: View {
    let item: ClosetItem
    let content: StackRowContent
    @State private var weakness: PhotoWeakness?

    static let gap: CGFloat = 28

    var body: some View {
        let style = SurfaceStyle.current
        let line = FreeLine.make(content, item: item)
        let price = content.priceOpen ? nil : content.price
        let width = ((PhoneSize.size.width - 40 - Self.gap) / 2).rounded(.down)
        VStack(alignment: .leading, spacing: 0) {
            CutoutPicture(item: item, photo: content.photo, box: CGSize(width: width, height: FreeStartPlan.tileHeight(short: PhoneSize.isShort))) { weakness = $0 }
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(content.title).lineLimit(2).multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if let price { Text(price).lineLimit(1).layoutPriority(1) }
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(style.primaryText.color)
            .padding(.top, PhoneSize.isShort ? 9 : 12)
            Text(line.text).font(.subheadline.weight(line.open ? .medium : .regular))
                .foregroundStyle(line.open ? style.accentText.color : style.secondaryText.color)
                .lineLimit(2).multilineTextAlignment(.leading)
            if let weak = FreeWords.weak(weakness) {
                Text(weak).font(.subheadline.weight(.medium)).foregroundStyle(style.accentText.color).multilineTextAlignment(.leading)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(FreeWords.spoken([content.title, price, line.text, FreeWords.weak(weakness)]))
        .accessibilityHint(T("stack.row.menuHint"))
    }
}

/// Vorn im Streifen: Erlös des laufenden Monats, ein Tipp öffnet die Gruppe „Verkauft“.
struct FreeSoldSum: View {
    let items: [ClosetItem]
    let action: () -> Void

    static let width: CGFloat = 104

    var body: some View {
        let style = SurfaceStyle.current
        let sum = Money.exact(Selling.periodEarnings(items, period: .month).revenue, currency: EarningsOne.currency(of: items).code)
        let caption = SoldHeader.caption(.month)
        Button {
            Haptics.tick()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(sum).font(.title.weight(.light)).foregroundStyle(style.accentText.color)
                    .lineLimit(1).minimumScaleFactor(0.5)
                Text(caption).font(.subheadline).foregroundStyle(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(.leading)
            .frame(width: Self.width, alignment: .leading)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(sum + " " + caption)
        .accessibilityHint(T("stack.filter.hint"))
        .accessibilityIdentifier("soldMonth")
    }
}

/// Ein verkauftes Teil im Streifen: in seinen eigenen Farben, mit Name und Erlös.
struct FreeSoldPiece: View {
    let item: ClosetItem
    let content: StackRowContent

    static let gap: CGFloat = 14

    var body: some View {
        let style = SurfaceStyle.current
        let currency = item.analysis?.price.normalized.currency ?? "EUR"
        let price: String? = item.soldPrice > 0 ? Money.exact(item.soldPrice, currency: currency) : nil
        let width = ((PhoneSize.size.width - 40 - FreeSoldSum.width - 2 * Self.gap) / 2).rounded(.down)
        VStack(spacing: 0) {
            CutoutPicture(item: item, photo: content.photo, box: CGSize(width: width, height: FreeStartPlan.soldHeight(short: PhoneSize.isShort)))
                .padding(.bottom, 7)
            Text(content.title).font(.subheadline).foregroundStyle(style.primaryText.color)
                .lineLimit(2)
            if let price { Text(price).font(.subheadline.weight(.semibold)).foregroundStyle(style.accentText.color) }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(width: width)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(FreeWords.spoken([content.title, price, WareLine.soldText(item)]))
        .accessibilityHint(T("stack.row.menuHint"))
    }
}
