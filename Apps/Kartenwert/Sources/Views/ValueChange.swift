import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung der Wertseite (`LookVariant.bold`): oben die Summe, darunter die Veränderung und die Karten, die sie ausmachen. Alle
// Bilder sind gleich hoch und stehen auf einer Linie, die größte Veränderung zuerst; zusammen ergeben sie genau den Betrag darüber.

/// Rechnung dahinter, nur aus Beträgen, wie sie dort stehen: So gibt es keine Abweichung durch Runden.
enum ValueChange {
    struct Plan {
        /// Höchstens drei Karten als Bild, die größte Veränderung zuerst.
        var shown: [Valuation.Move] = []
        /// Alle weiteren Karten mit verändertem Preis, in derselben Reihenfolge.
        var rest: [Valuation.Move] = []
        /// Alle Karten mit Verlauf am Anfang und heute, auch die unveränderten.
        var before: Double = 0
        var now: Double = 0
        var total: Double = 0

        /// Veränderung der Karten, die nach `rows` Zeilen noch fehlen.
        func left(after rows: Int) -> Double { ValueChange.cents(rest.dropFirst(rows).reduce(0) { $0 + $1.change }) }
    }

    static let most = 3

    static func plan(_ steady: [CollectedCard]) -> Plan {
        let lots = Valuation.lots(steady), moves = Valuation.moves(steady)
        var plan = Plan()
        plan.shown = Array(moves.prefix(most))
        plan.rest = Array(moves.dropFirst(most))
        plan.now = cents(lots.reduce(0) { $0 + $1.now })
        plan.before = cents(lots.reduce(0) { $0 + $1.now - $1.change })
        plan.total = cents(moves.reduce(0) { $0 + $1.change })
        return plan
    }

    static func cents(_ value: Double) -> Double { (value * 100).rounded() / 100 }

    /// Monatswerte aus denselben gerundeten Beträgen, damit Linie, Zeile und Karten dieselben Zahlen nennen.
    static func points(_ steady: [CollectedCard]) -> [Valuation.MonthValue] {
        let months = Valuation.history(steady).map(\.month)
        let single: [[Double]] = steady.map { card in Valuation.amounts(card, months: months) }
        return months.enumerated().map { index, month in
            Valuation.MonthValue(month: month, value: cents(single.reduce(0) { $0 + $1[index] }))
        }
    }

    // MARK: Texte

    /// Betrag mit Cent, sobald es welche gibt: Sonst ergäben die Karten nicht sichtbar die Summe.
    static func amount(_ value: Double) -> String {
        let hasCents = abs(value - value.rounded()) >= 0.005
        return money(value, cents: hasCents).replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    static func signed(_ value: Double) -> String {
        if abs(value) < 0.005 { return amount(0) }
        return (value < 0 ? "−" : "+") + amount(abs(value))
    }

    /// „86 → 96 €“; das Währungszeichen steht nur einmal.
    static func fromTo(_ move: Valuation.Move) -> String {
        var before = amount(move.before), now = amount(move.now)
        if before.first?.isNumber == true {
            while let last = before.last, !last.isNumber { before.removeLast() }
        } else {
            while let first = now.first, !first.isNumber { now.removeFirst() }
        }
        return before + "\u{00A0}→ " + now
    }

    static func titleKey(_ total: Double) -> String {
        if total > 0 { return "change.up" }
        return total < 0 ? "change.down" : "change.moved"
    }

    /// Monat nach „seit“: „August 2026“. Polnisch beugt ihn („od sierpnia 2026“); diese Form gibt es nur zusammen mit einem Tag.
    static func since(_ date: Date, now: Date = .now) -> String {
        guard AppLang.current() == "pl" else { return ValueHistoryChart.monthLabel(date, now: now) }
        let calendar = AppLang.calendar()
        let isThisYear = calendar.component(.year, from: date) == calendar.component(.year, from: now)
        let day = Date.FormatStyle().day().month(.wide)
        let text = date.text(isThisYear ? day : day.year())
        return String(text.drop { !$0.isLetter })
    }

    /// „für 6 von 8 Stück“: für wie viele Stücke die Veränderung gilt. Leer, wenn alle einen Verlauf haben.
    static func scope(included: Int, summary: Valuation.Summary) -> String {
        included < summary.pieceCount ? T("change.scope", included, summary.pieceCount) : ""
    }

    /// „für diese 6 Stück“ beim Preisverlauf: Die Linie endet darum unter der Summe. Steht darüber keine Veränderung, nennt es beide Zahlen.
    static func lineScope(included: Int, summary: Valuation.Summary, hasTitle: Bool) -> String {
        guard hasTitle, included < summary.pieceCount else { return scope(included: included, summary: summary) }
        return TN("change.these", included)
    }

    /// „2 × Lepus Magus, zusammen“, nur zum Vorlesen: Der Betrag gilt für alle Stücke, nicht für eines.
    static func name(_ title: String, count: Int) -> String { count > 1 ? T("change.together", title) : title }

    static func spoken(_ move: Valuation.Move) -> String {
        T("change.a11y", name(ValueHistoryChart.names([move.card]), count: move.card.pieces), amount(move.before), amount(move.now), signed(move.change))
    }
}

// MARK: - Kopf

/// Die eine große Zahl der Wertseite: die Summe der Sammlung und für wie viele Stücke sie gilt.
struct ChangeHeadline: View {
    let summary: Valuation.Summary
    /// Die Veränderung folgt direkt darunter; dann steht hier nur, wie viele Stücke einen Preis haben.
    let isShort: Bool
    let size: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("start.total"))
                .font(.system(size: min(KWStyle.scaled(17, .headline), 34), weight: .semibold))
                .accessibilityAddTraits(.isHeader)
            if summary.pricedCount > 0 {
                BigNumber(text: valueText(shownAmount(summary.value), currency: summary.currency), size: size)
            } else {
                Text(T("start.noPrice")).font(KWStyle.head(30)).padding(.vertical, 4)
            }
            Text(line).font(KWStyle.body(15, relativeTo: .subheadline, fitting: line)).foregroundStyle(KWStyle.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var line: String {
        guard isShort else { return SumSheet.line(summary) }
        return TN("change.priced", summary.pieceCount, summary.pricedCount, summary.pieceCount)
    }
}

/// „+17 € seit August 2026 für 6 von 8 Stück“: die Überschrift der Karten, die das ausmachen.
struct ChangeTitle: View {
    let total: Double
    let since: String
    /// Leer, wenn alle Stücke einen Verlauf haben.
    let scope: String

    var body: some View {
        let text = T("change.since", ValueChange.signed(total), since)
        WithScope(title: Text(text).font(KWStyle.body(20, weight: .semibold, relativeTo: .title3, fitting: text)), scope: scope)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Eine Überschrift und leise dahinter, wofür sie gilt; passt beides nicht in eine Zeile, steht es darunter.
struct WithScope: View {
    let title: Text
    let scope: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 7) {
                title.fixedSize()
                if !scope.isEmpty { quiet.fixedSize() }
            }
            VStack(alignment: .leading, spacing: 0) {
                title
                if !scope.isEmpty { quiet }
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var quiet: some View {
        Text(scope).font(KWStyle.body(15, relativeTo: .subheadline, fitting: scope)).foregroundStyle(KWStyle.mute)
    }
}

// MARK: - Karten auf einer Linie

/// Ein Stück der Reihe: das Bild, darunter groß der Betrag, klein die Einzelheit und der Name.
struct ChangeTile: Identifiable {
    let piece: ValuePiece
    /// Groß: die Veränderung oder der Preis; darf leer sein.
    let main: String
    var isGain = false
    let detail: String
    let spoken: String
    let step: CardStep
    var id: UUID { piece.id }
    /// „2 × Lepus Magus“.
    var name: String { ValueWall.title(piece) }

    init(piece: ValuePiece, main: String, detail: String, spoken: String, step: CardStep) {
        self.piece = piece
        self.main = main
        self.detail = detail
        self.spoken = spoken
        self.step = step
    }

    init(move: Valuation.Move) {
        let card = move.card
        piece = ValuePiece(id: card.id, name: card.name, photo: card.photo, isCoin: false, count: card.pieces, unit: 0, isOwnPrice: false)
        main = ValueChange.signed(move.change)
        isGain = move.change > 0
        detail = ValueChange.fromTo(move)
        spoken = ValueChange.spoken(move)
        step = .card(card)
    }
}

/// Höchstens drei Stücke nebeneinander, alle Bilder gleich groß und unten auf einer Linie. Ein einzelnes steht groß neben seinem Text.
/// Nur für normale Schrift; in sehr großer stehen die Stücke als Zeilen untereinander.
struct ChangeTiles: View {
    let tiles: [ChangeTile]
    /// Breite der Seite ohne Ränder.
    let width: CGFloat
    /// 1 = so groß, wie es die Breite erlaubt.
    let scale: CGFloat

    /// Breiter als der Stapel hinter einer Karte hervorschaut.
    static let gap: CGFloat = 16

    /// Breite einer Spalte; rechts bleibt Platz für den Stapel der letzten Karte.
    static func column(_ count: Int, width: CGFloat, overhang: CGFloat) -> CGFloat {
        guard count > 1 else { return (width * 0.5).rounded(.down) }
        let gaps: CGFloat = gap * CGFloat(count - 1)
        return ((width - gaps - overhang) / CGFloat(count)).rounded(.down)
    }

    /// Gemeinsame Schriftgröße: Der breiteste Text passt mit etwas Luft in eine Zeile. `byWord`: nur jedes Wort muss passen.
    static func fitted(_ texts: [String], size: CGFloat, weight: UIFont.Weight, width: CGFloat, byWord: Bool = false) -> CGFloat {
        let font = UIFont.monospacedDigitSystemFont(ofSize: size, weight: weight)
        let parts: [String] = byWord ? texts.flatMap { $0.split(separator: " ").map { String($0) } } : texts
        let widest: CGFloat = parts.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        let needed: CGFloat = widest * 1.06
        return needed > width && needed > 0 ? max(size * width / needed, 10) : size
    }

    /// Namen stehen in einer Zeile, wenn sie dafür höchstens ein wenig kleiner werden; sonst brechen sie zwischen den Wörtern um.
    static func nameSize(_ names: [String], size: CGFloat, width: CGFloat) -> CGFloat {
        let oneLine: CGFloat = fitted(names, size: size, weight: .regular, width: width)
        return oneLine >= size * 0.9 ? oneLine : fitted(names, size: size, weight: .regular, width: width, byWord: true)
    }

    private func overhang(_ tile: ChangeTile) -> CGFloat {
        CGFloat(ValueSize.behind(tile.piece.count, isCoin: tile.piece.isCoin, width: width, least: 0)) * ValueSize.step
    }

    var body: some View {
        if tiles.count == 1, let tile = tiles.first { alone(tile) } else { row }
    }

    private var row: some View {
        let column = Self.column(tiles.count, width: width, overhang: tiles.last.map(overhang) ?? 0)
        let picture: CGFloat = (column * scale).rounded(.down)
        let top: CGFloat = tiles.map(overhang).max() ?? 0
        let big = Self.fitted(tiles.map(\.main), size: KWStyle.scaled(28, .title2), weight: .semibold, width: column)
        let small = Self.fitted(tiles.map(\.detail), size: KWStyle.scaled(15, .subheadline), weight: .regular, width: column)
        let name = Self.nameSize(tiles.map(\.name), size: KWStyle.scaled(13, .footnote), width: column)
        return HStack(alignment: .top, spacing: Self.gap) {
            ForEach(tiles) { tile in
                link(tile) {
                    VStack(alignment: .leading, spacing: 0) {
                        self.picture(tile, picture)
                            .frame(height: picture / cardAspect + top, alignment: .bottomLeading)
                            .padding(.bottom, 10)
                        if !tile.main.isEmpty { mainText(tile, size: big) }
                        if !tile.detail.isEmpty { Text(tile.detail).font(.system(size: small)).monospacedDigit().lineLimit(1) }
                        Text(tile.name).font(.system(size: name)).foregroundStyle(KWStyle.mute).lineLimit(2).padding(.top, 2)
                    }
                    .frame(width: column, alignment: .leading)
                }
            }
        }
        .frame(width: width, alignment: .leading)
    }

    private func alone(_ tile: ChangeTile) -> some View {
        let most = Self.column(1, width: width, overhang: 0)
        let picture: CGFloat = (most * scale).rounded(.down)
        let behind = overhang(tile)
        let room: CGFloat = width - picture - behind - 22
        let title = tile.name
        let name = Self.fitted([title], size: KWStyle.scaled(20, .title3), weight: .semibold, width: room, byWord: true)
        let big = Self.fitted([tile.main], size: KWStyle.scaled(34, .title), weight: .semibold, width: room)
        let small = Self.fitted([tile.detail], size: KWStyle.scaled(17, .body), weight: .regular, width: room, byWord: true)
        return link(tile) {
            HStack(spacing: 22) {
                self.picture(tile, picture).padding(.top, behind).padding(.trailing, behind)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.system(size: name, weight: .semibold))
                    if !tile.main.isEmpty { mainText(tile, size: big) }
                    if !tile.detail.isEmpty { Text(tile.detail).font(.system(size: small)).monospacedDigit() }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(width: width, alignment: .leading)
        }
    }

    /// Vor jeder Veränderung steht ein Plus oder Minus; die Farbe kommt nur dazu. Ein Verlust ist so deutlich wie ein Zuwachs.
    private func mainText(_ tile: ChangeTile, size: CGFloat) -> some View {
        Text(tile.main).font(.system(size: size, weight: .semibold)).monospacedDigit().lineLimit(1)
            .foregroundStyle(tile.isGain ? KWStyle.gain : KWStyle.fg)
    }

    private func link<Label: View>(_ tile: ChangeTile, @ViewBuilder label: () -> Label) -> some View {
        NavigationLink(value: tile.step) {
            label().multilineTextAlignment(.leading).foregroundStyle(KWStyle.fg).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(tile.spoken)
        .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder
    private func picture(_ tile: ChangeTile, _ width: CGFloat) -> some View {
        if tile.piece.isCoin {
            CoinPicture(data: tile.piece.photo, size: width)
        } else {
            CardStack(photo: tile.piece.photo, name: tile.piece.name, count: tile.piece.count, width: width, least: 0)
        }
    }
}

/// Die Karten mit verändertem Preis: bis zu drei als Bild, weitere als Zeilen. Was danach noch fehlt, steht zusammen in einer letzten Zeile.
struct ChangeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: ValueChange.Plan
    let width: CGFloat
    let scale: CGFloat
    /// So viele weitere Karten bekommen eine eigene Zeile.
    let rows: Int
    /// Breite der Bilder in den Zeilen.
    let rowPicture: CGFloat

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let listed: [Valuation.Move] = (isLarge ? plan.shown : []) + Array(plan.rest.prefix(rows))
        let left = plan.rest.count - min(rows, plan.rest.count)
        VStack(alignment: .leading, spacing: 0) {
            if !isLarge {
                ChangeTiles(tiles: plan.shown.map { ChangeTile(move: $0) }, width: width, scale: scale).padding(.bottom, 12)
            }
            ForEach(listed) { move in
                if !isLarge { KWHairline() }
                NavigationLink(value: CardStep.card(move.card)) {
                    ChangeRow(move: move, picture: rowPicture).padding(.vertical, isLarge ? 12 : 4)
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(ValueChange.spoken(move))
                .accessibilityAddTraits(.isButton)
            }
            if left > 0 {
                KWHairline()
                NavigationLink(value: CardStep.value(.history)) {
                    KWListLabel(title: TN("change.rest", left), value: ValueChange.signed(plan.left(after: rows)))
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Stücke ohne Veränderung in sehr großer Schrift, untereinander.
struct ChangeTileList: View {
    let tiles: [ChangeTile]

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            ForEach(tiles) { tile in
                let title = tile.name
                let detail = [tile.main, tile.detail].filter { !$0.isEmpty }.joined(separator: ", ")
                NavigationLink(value: tile.step) {
                    HStack(spacing: 18) {
                        if tile.piece.isCoin {
                            CoinPicture(data: tile.piece.photo, size: 96)
                        } else {
                            CardThumb(data: tile.piece.photo, name: tile.piece.name, width: 96)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: title, width: KWStyle.narrowest - 114))
                            Text(detail).font(KWStyle.body(15, relativeTo: .subheadline, fitting: detail, width: KWStyle.narrowest - 114))
                                .foregroundStyle(KWStyle.mute)
                        }
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(tile.spoken)
                .accessibilityAddTraits(.isButton)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Eine Karte mit Beträgen als Zeile: in sehr großer Schrift auf der Wertseite und in der Liste des Preisverlaufs.
struct ChangeRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let move: Valuation.Move
    /// Bildbreite bei normaler Schrift.
    var picture: CGFloat = 41

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let picture: CGFloat = isLarge ? 96 : self.picture
        let name = ValueHistoryChart.names([move.card])
        let room = KWStyle.narrowest - picture - 18
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 10))
        return HStack(spacing: isLarge ? 18 : 14) {
            CardThumb(data: move.card.photo, name: move.card.name, width: picture)
            layout {
                VStack(alignment: .leading, spacing: 1) {
                    Text(name).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: name, width: room))
                    Text(ValueChange.fromTo(move)).font(KWStyle.body(15, relativeTo: .subheadline)).monospacedDigit()
                        .foregroundStyle(KWStyle.mute).minimumScaleFactor(0.7)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(ValueChange.signed(move.change)).font(KWStyle.price(20, relativeTo: .title3))
                    .foregroundStyle(move.change > 0 ? KWStyle.gain : KWStyle.fg).lineLimit(1).minimumScaleFactor(0.6)
            }
        }
        .foregroundStyle(KWStyle.fg)
        .contentShape(Rectangle())
    }
}

// MARK: - Preisverlauf

/// Die kleine Linie in der Zeile „Preisverlauf“: dieselben Monatswerte und dieselbe Achse wie auf der Seite dahinter. Anfang und Ende
/// stehen mit Betrag und Monat neben der Linie auf der Höhe ihres Punkts; so braucht sie keine Zeile für sich.
struct ChangeLine: View {
    /// Mit zwei Monaten wäre sie nur ein Strich: Dann bleibt es bei der Textzeile.
    static let least = 3
    /// Platz für den Punkt am Rand der Linie.
    static let inset: CGFloat = 7
    private static let gap: CGFloat = 5

    let points: [Valuation.MonthValue]
    let height: CGFloat
    let isLarge: Bool

    private var big: CGFloat { isLarge ? 22 : min(KWStyle.scaled(17, .body), 21) }
    private var small: CGFloat { isLarge ? 18 : min(KWStyle.scaled(15, .subheadline), 18) }
    private var labelHeight: CGFloat { (big + small) * 1.22 }

    /// Lage der Punkte in einem Feld ohne Ränder für Betrag und Monat.
    static func spots(_ points: [Valuation.MonthValue], width: CGFloat, height: CGFloat) -> [CGPoint] {
        let side: CGFloat = HistoryLine.inset - inset
        let wide = HistoryLine.spots(points, width: width + 2 * side, height: height)
        return wide.map { CGPoint(x: $0.x - side, y: $0.y - HistoryLine.plotTop) }
    }

    /// Mitte der Beschriftung: auf der Höhe des Punkts, aber ganz im Feld.
    static func middle(_ y: CGFloat, label: CGFloat, height: CGFloat) -> CGFloat {
        guard height > label else { return height / 2 }
        return min(max(y, label / 2), height - label / 2)
    }

    var body: some View {
        GeometryReader { proxy in
            let most: CGFloat = proxy.size.width * 0.3
            let left: CGFloat = min(labelWidth(points.first, .regular), most)
            let right: CGFloat = min(labelWidth(points.last, .semibold), most)
            let room: CGFloat = max(proxy.size.width - left - right - 2 * Self.gap, 1)
            let spots = Self.spots(points, width: room, height: height)
            if let first = spots.first, let last = spots.last, spots.count > 1 {
                ZStack(alignment: .topLeading) {
                    line(spots, from: first, to: last)
                        .frame(width: room, height: height)
                        .offset(x: left + Self.gap)
                    label(points.first, isLast: false)
                        .frame(width: left, alignment: .leading)
                        .position(x: left / 2, y: Self.middle(first.y, label: labelHeight, height: height))
                    label(points.last, isLast: true)
                        .frame(width: right, alignment: .trailing)
                        .position(x: proxy.size.width - right / 2, y: Self.middle(last.y, label: labelHeight, height: height))
                }
            }
        }
        .frame(height: height)
    }

    private func line(_ spots: [CGPoint], from first: CGPoint, to last: CGPoint) -> some View {
        ZStack(alignment: .topLeading) {
            Path { path in
                path.addLines(spots)
                path.addLine(to: CGPoint(x: last.x, y: height))
                path.addLine(to: CGPoint(x: first.x, y: height))
                path.closeSubpath()
            }
            .fill(LinearGradient(colors: [KWStyle.ac.opacity(0.26), KWStyle.ac.opacity(0.04)], startPoint: .top, endPoint: .bottom))
            Path { path in
                path.move(to: first)
                path.addLine(to: CGPoint(x: last.x, y: first.y))
            }
            .stroke(KWStyle.scale, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [0.5, 5]))
            Path { path in path.addLines(spots) }
                .stroke(KWStyle.ac, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            Circle().fill(KWStyle.bg).overlay { Circle().strokeBorder(KWStyle.ac, lineWidth: 2.5) }
                .frame(width: 12, height: 12).position(first)
            Circle().fill(KWStyle.ac).frame(width: 12, height: 12).position(last)
        }
    }

    private func label(_ point: Valuation.MonthValue?, isLast: Bool) -> some View {
        VStack(alignment: isLast ? .trailing : .leading, spacing: 0) {
            Text(ValueChange.amount(point?.value ?? 0))
                .font(.system(size: big, weight: isLast ? .semibold : .regular)).monospacedDigit()
                .foregroundStyle(isLast ? KWStyle.fg : KWStyle.mute)
            Text(ValueHistoryChart.monthShort(point?.date ?? .now))
                .font(.system(size: small)).foregroundStyle(KWStyle.mute)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }

    /// Gemessene Breite von Betrag und Monat mit 6 % Luft.
    private func labelWidth(_ point: Valuation.MonthValue?, _ weight: UIFont.Weight) -> CGFloat {
        let amount = ValueChange.amount(point?.value ?? 0) as NSString
        let month = ValueHistoryChart.monthShort(point?.date ?? .now) as NSString
        let amountWidth: CGFloat = amount.size(withAttributes: [.font: UIFont.monospacedDigitSystemFont(ofSize: big, weight: weight)]).width
        let monthWidth: CGFloat = month.size(withAttributes: [.font: UIFont.systemFont(ofSize: small)]).width
        return (max(amountWidth, monthWidth) * 1.06).rounded(.up)
    }
}

/// Hinter der Wertseite: die Linie über alle Monate, woraus die Summe besteht, und jede Karte, deren Preis sich bewegt hat.
struct ChangeHistoryPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let cards: [CollectedCard]
    let summary: Valuation.Summary

    var body: some View {
        let steady = Valuation.shownSteady(cards)
        let plan = ValueChange.plan(steady), points = ValueChange.points(steady), moves = Valuation.moves(steady)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                if points.count >= 2 {
                    head(plan, since: ValueChange.since(points.first?.date ?? .now))
                    HistoryLine(points: points, isLarge: typeSize.isAccessibilitySize, isStrong: true, text: ValueChange.amount)
                        .padding(.top, 12)
                    parts(plan, included: steady.reduce(0) { $0 + $1.pieces }).padding(.vertical, 16)
                }
                ForEach(moves) { move in
                    KWHairline()
                    NavigationLink(value: CardStep.card(move.card)) { ChangeRow(move: move).padding(.vertical, 12) }
                        .buttonStyle(.plain)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(ValueChange.spoken(move))
                        .accessibilityAddTraits(.isButton)
                }
                ValueSources(summary: summary).padding(.top, 20)
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, KWStyle.side)
            .padding(.bottom, 24)
        }
        .kwScreen()
        .navigationTitle(T("change.history"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func head(_ plan: ValueChange.Plan, since: String) -> some View {
        let isStill = plan.shown.isEmpty
        let title = T(isStill ? "change.still" : ValueChange.titleKey(plan.total), since)
        return VStack(alignment: .leading, spacing: 0) {
            Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: title)).accessibilityAddTraits(.isHeader)
            if !isStill { BigNumber(text: ValueChange.signed(plan.total)) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func parts(_ plan: ValueChange.Plan, included: Int) -> some View {
        let count = summary.pricedCount - included, value = shownAmount(summary.value) - plan.now
        return VStack(spacing: 4) {
            KWListLine(title: TN("history.with", included), value: ValueChange.amount(plan.now))
            if summary.currency == "EUR", count > 0, value > 0 {
                KWListLine(title: TN("history.without", count), value: ValueChange.amount(value))
                // Beide Zeilen ergeben die Summe, die groß auf der Wertseite steht.
                KWListLine(title: T("start.total"), value: valueText(shownAmount(summary.value), currency: summary.currency))
            }
        }
    }
}

/// Leise Zeile mit Betrag.
private struct KWListLine: View {
    let title: String
    let value: String

    var body: some View {
        let size = min(KWStyle.scaled(15, .subheadline), 26)
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title).font(.system(size: size)).foregroundStyle(KWStyle.mute).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            Text(value).font(.system(size: size, weight: .semibold)).monospacedDigit().fixedSize()
        }
        .accessibilityElement(children: .combine)
    }
}
