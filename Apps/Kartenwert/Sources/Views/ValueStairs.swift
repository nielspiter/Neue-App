import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung der Wertseite (`LookVariant.bold`): Jede Karte, deren Preis sich bewegt hat, steht auf ihrer Stufe. Erst die gestiegenen,
// dann die gefallenen; alle Stufen zusammen ergeben genau die große Zahl darüber.

/// Rechnung hinter der Treppe, nur aus Beträgen, wie sie dort stehen: So gibt es keine Abweichung durch Runden.
enum ValueStairs {
    struct Plan {
        /// Höchstens drei Karten mit eigener Stufe, in der Reihenfolge der Treppe.
        var steps: [Valuation.Move] = []
        /// Alle weiteren Karten mit verändertem Preis zusammen auf einer Stufe.
        var restCount = 0
        var restChange: Double = 0
        /// Alle Karten mit Verlauf am Anfang und heute, auch die unveränderten.
        var before: Double = 0
        var now: Double = 0
        var total: Double = 0

        /// Veränderung je Stufe von links nach rechts.
        var changes: [Double] { steps.map(\.change) + (restCount > 0 ? [restChange] : []) }
    }

    static let most = 3

    static func plan(_ steady: [CollectedCard]) -> Plan {
        let lots = Valuation.lots(steady), moves = Valuation.moves(steady)
        let own = Array(moves.prefix(most)), rest = Array(moves.dropFirst(most))
        var plan = Plan()
        // `moves` beginnt mit der größten Veränderung; das bleibt innerhalb von „gestiegen“ und „gefallen“ so.
        plan.steps = own.filter { $0.change > 0 } + own.filter { $0.change < 0 }
        plan.restCount = rest.count
        plan.restChange = cents(rest.reduce(0) { $0 + $1.change })
        plan.now = cents(lots.reduce(0) { $0 + $1.now })
        plan.before = cents(lots.reduce(0) { $0 + $1.now - $1.change })
        plan.total = cents(moves.reduce(0) { $0 + $1.change })
        return plan
    }

    private static func cents(_ value: Double) -> Double { (value * 100).rounded() / 100 }

    /// Monatswerte aus denselben gerundeten Beträgen, damit Linie, Zeile und Treppe dieselben Zahlen nennen.
    static func points(_ steady: [CollectedCard]) -> [Valuation.MonthValue] {
        let months = Valuation.history(steady).map(\.month)
        let single: [[Double]] = steady.map { card in Valuation.amounts(card, months: months) }
        return months.enumerated().map { index, month in
            Valuation.MonthValue(month: month, value: cents(single.reduce(0) { $0 + $1[index] }))
        }
    }

    // MARK: Lage der Stufen

    /// Eine Stufe: Der farbige Block liegt immer oben, die Karte steht darauf. Bei einem gestiegenen Preis reicht er von der vorigen Höhe
    /// nach oben; bei einem gefallenen liegt die Oberkante um die Blockhöhe tiefer als davor.
    struct Block: Equatable {
        var top: CGFloat
        var height: CGFloat
    }

    /// Dünnster Block, damit auch eine kleine Veränderung zu sehen ist.
    static let thinnest: CGFloat = 4
    /// Darunter steht der Betrag unter dem Block statt darin.
    static let labelRoom: CGFloat = 24

    /// `rise`: Höhe von der tiefsten bis zur höchsten Stelle. Blockhöhe und Betrag stehen im selben Verhältnis.
    static func blocks(_ changes: [Double], rise: CGFloat) -> [Block] {
        var level: Double = 0, low: Double = 0, high: Double = 0
        var levels: [Double] = []
        for change in changes {
            level += change
            levels.append(level)
            high = max(high, level)
            low = min(low, change < 0 ? level + change : level)
        }
        let scale = rise / CGFloat(max(high - low, 0.01))
        return zip(changes, levels).map { change, level in
            let height: CGFloat = change == 0 ? 0 : max(CGFloat(abs(change)) * scale, thinnest)
            return Block(top: max(CGFloat(level - low) * scale, height), height: height)
        }
    }

    // MARK: Texte

    /// Betrag mit Cent, sobald es welche gibt: Sonst ergäben die Stufen nicht sichtbar die Summe.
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
        if total > 0 { return "stair.up" }
        return total < 0 ? "stair.down" : "stair.moved"
    }

    static func spoken(_ move: Valuation.Move) -> String {
        T("stair.a11y", ValueHistoryChart.names([move.card]), amount(move.before), amount(move.now), signed(move.change))
    }
}

// MARK: - Kopf

/// Große Zahl der Wertseite: was seit dem Anfang des Verlaufs dazukam oder wegfiel, sonst die Summe der Sammlung.
struct StairHeadline: View {
    let summary: Valuation.Summary
    /// `nil`: Kein Preis hat sich bewegt, oder es gibt noch keinen Verlauf.
    var change: (total: Double, since: String)?
    let size: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.system(size: min(KWStyle.scaled(17, .headline), 34), weight: .semibold))
                .accessibilityAddTraits(.isHeader)
            if let change {
                BigNumber(text: ValueStairs.signed(change.total), size: size)
                quiet(T("start.total") + ": " + sum)
                if summary.pricedCount < summary.pieceCount { quiet(SumSheet.line(summary)) }
            } else if summary.pricedCount > 0 {
                BigNumber(text: sum, size: size)
                quiet(SumSheet.line(summary))
            } else {
                Text(T("start.noPrice")).font(KWStyle.head(30)).padding(.vertical, 4)
                quiet(SumSheet.line(summary))
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var title: String {
        guard let change else { return T("start.total") }
        return T(ValueStairs.titleKey(change.total), change.since)
    }

    private var sum: String { valueText(shownAmount(summary.value), currency: summary.currency) }

    private func quiet(_ text: String) -> some View {
        Text(text).font(KWStyle.body(15, relativeTo: .subheadline, fitting: text)).foregroundStyle(KWStyle.mute)
    }
}

// MARK: - Treppe

/// Die Karten auf ihren Stufen. In sehr großer Schrift stehen sie untereinander.
struct StairView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: ValueStairs.Plan
    /// Breite der Seite ohne Ränder.
    let width: CGFloat
    /// Höchstens so hoch, samt Karten.
    let height: CGFloat

    var body: some View {
        if typeSize.isAccessibilitySize { list } else { stairs }
    }

    private var stairs: some View {
        let changes = plan.changes
        let count = max(changes.count, 2)
        let column: CGFloat = (width / CGFloat(count)).rounded(.down)
        let names: [String] = plan.steps.map { ValueHistoryChart.names([$0.card]) } + (plan.restCount > 0 ? [restTitle] : [])
        let caption = StairCaption.height(names, width: column - 14)
        // So hoch darf die Karte samt Stapel sein; der Rest der Höhe gehört den Stufen.
        let picture = min((column - 18) / cardAspect, height * 0.42, 180)
        // Bei einer oder zwei Stufen wäre ein hoher Block nur eine große Farbfläche.
        let steepest: CGFloat = changes.count > 2 ? .infinity : 150
        let free: CGFloat = height - picture - caption - StairCaption.around
        let guess = ValueStairs.blocks(changes, rise: max(min(free, steepest), 40))
        // Passt ein Betrag nicht in seinen Block, steht er darunter und braucht dort Platz.
        let hasThin = guess.contains { $0.height < ValueStairs.labelRoom }
        let extra: CGFloat = hasThin ? ValueStairs.labelRoom : 0
        let blocks = ValueStairs.blocks(changes, rise: max(min(free - extra, steepest), 40))
        let base = caption + StairCaption.around + extra
        return HStack(alignment: .bottom, spacing: 0) {
            ForEach(Array(plan.steps.enumerated()), id: \.element.id) { index, move in
                NavigationLink(value: CardStep.card(move.card)) {
                    VStack(spacing: 0) {
                        StairPicture(card: move.card, column: column, height: picture)
                        floor(blocks[index], change: move.change, base: base, width: column) {
                            StairCaption(name: names[index], detail: ValueStairs.fromTo(move))
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(ValueStairs.spoken(move))
                .accessibilityAddTraits(.isButton)
            }
            if plan.restCount > 0, let block = blocks.last {
                NavigationLink(value: CardStep.value(.history)) {
                    floor(block, change: plan.restChange, base: base, width: column) { StairCaption(name: restTitle, detail: "") }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(restTitle + ", " + ValueStairs.signed(plan.restChange))
                .accessibilityAddTraits(.isButton)
            }
            // Eine einzelne Stufe endet auf einem Absatz statt im Leeren.
            if changes.count == 1, let block = blocks.last {
                Rectangle().fill(KWStyle.stairFloor).frame(width: column, height: base + block.top).accessibilityHidden(true)
            }
        }
        .frame(width: width, alignment: .leading)
    }

    private var restTitle: String { TN("stair.rest", plan.restCount) }

    private func floor<Caption: View>(_ block: ValueStairs.Block, change: Double, base: CGFloat, width: CGFloat,
                                      @ViewBuilder caption: () -> Caption) -> some View {
        let isInside = block.height >= ValueStairs.labelRoom
        let label = Text(ValueStairs.signed(change))
            .font(.system(size: min(KWStyle.scaled(17, .headline), 22), weight: .semibold)).monospacedDigit()
            .lineLimit(1).minimumScaleFactor(0.6)
            .padding(.leading, 10).padding(.trailing, 4)
        return ZStack(alignment: .topLeading) {
            KWStyle.stairFloor
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .leading) {
                    // Gefallene Preise sind ruhig grau, nie rot.
                    Rectangle().fill(change < 0 ? KWStyle.mute : KWStyle.ac)
                    if isInside { label.foregroundStyle(KWStyle.onAc) }
                }
                .frame(height: block.height)
                if !isInside { label.foregroundStyle(KWStyle.fg).frame(height: ValueStairs.labelRoom) }
            }
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                caption().padding(.leading, 10).padding(.trailing, 4).padding(.bottom, StairCaption.below)
            }
        }
        .frame(width: width, height: base + block.top)
    }

    // MARK: Große Schrift

    private var list: some View {
        VStack(alignment: .leading, spacing: 24) {
            ForEach(plan.steps) { move in
                NavigationLink(value: CardStep.card(move.card)) { StairRow(move: move) }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(ValueStairs.spoken(move))
                    .accessibilityAddTraits(.isButton)
            }
            if plan.restCount > 0 {
                NavigationLink(value: CardStep.value(.history)) {
                    KWListLabel(title: restTitle, value: ValueStairs.signed(plan.restChange))
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Name und Beträge am Fuß einer Stufe.
private struct StairCaption: View {
    let name: String
    let detail: String

    static let below: CGFloat = 14
    /// Abstand über und unter dem Text.
    static let around: CGFloat = below + 9
    private static var nameSize: CGFloat { KWStyle.scaled(13, .footnote) }

    /// Gemeinsame Höhe aller Texte: Braucht ein Name zwei Zeilen, bekommen alle den Platz.
    static func height(_ names: [String], width: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: nameSize, weight: .semibold)
        let widest = names.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        let lines: CGFloat = widest + 2 > width ? 3 : 2
        return (lines * nameSize * 1.25).rounded(.up) + 2
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(name).font(.system(size: Self.nameSize, weight: .semibold)).lineLimit(2)
            if !detail.isEmpty {
                Text(detail).font(.system(size: Self.nameSize)).monospacedDigit().lineLimit(1)
            }
        }
        .minimumScaleFactor(0.7)
        .multilineTextAlignment(.leading)
        .foregroundStyle(KWStyle.fg)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Karte, die mittig auf ihrer Stufe steht; Mehrfache als Stapel.
private struct StairPicture: View {
    let card: CollectedCard
    let column: CGFloat
    /// Höchstens so hoch, samt den Karten dahinter.
    let height: CGFloat

    var body: some View {
        let behind = CGFloat(ValueSize.behind(card.pieces, isCoin: false, width: column, least: ValueSize.smallest)) * ValueSize.step
        let width = max(min(column - 18 - behind, (height - behind) * cardAspect), 24)
        CardStack(photo: card.photo, name: card.name, count: card.pieces, width: width, least: 0)
            .padding(.top, behind)
            .padding(.trailing, behind)
            .frame(width: column)
    }
}

/// Eine Karte mit Beträgen als Zeile: in sehr großer Schrift auf der Wertseite und in der Liste des Preisverlaufs.
struct StairRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let move: Valuation.Move

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let picture: CGFloat = isLarge ? 96 : 41
        let name = ValueHistoryChart.names([move.card])
        let room = KWStyle.narrowest - picture - 18
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 10))
        return HStack(spacing: isLarge ? 18 : 14) {
            CardThumb(data: move.card.photo, name: move.card.name, width: picture)
            layout {
                VStack(alignment: .leading, spacing: 1) {
                    Text(name).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: name, width: room))
                    Text(ValueStairs.fromTo(move)).font(KWStyle.body(15, relativeTo: .subheadline)).monospacedDigit()
                        .foregroundStyle(KWStyle.mute).minimumScaleFactor(0.7)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(ValueStairs.signed(move.change)).font(KWStyle.figure(20, relativeTo: .title3)).lineLimit(1).minimumScaleFactor(0.6)
            }
        }
        .foregroundStyle(KWStyle.fg)
        .contentShape(Rectangle())
    }
}

// MARK: - Ohne Bewegung

/// Noch kein Verlauf oder kein Preis hat sich bewegt: Die wertvollsten Stücke stehen auf ebenem Boden. Gestrichelt daneben die Stufen,
/// die mit Preisen aus zwei Monaten kommen.
struct FlatStairView: View {
    struct Item: Identifiable {
        let piece: ValuePiece
        let detail: String
        let step: CardStep
        var id: UUID { piece.id }
    }

    @Environment(\.dynamicTypeSize) private var typeSize
    /// Höchstens drei.
    let items: [Item]
    /// Es gibt Marktpreise, aber noch keine zwei Monate davon.
    let isWaiting: Bool
    let width: CGFloat
    let height: CGFloat

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Breite einer besetzten Stufe im Verhältnis zur Seite.
    static func share(_ count: Int) -> CGFloat {
        switch count {
        case 1: return 0.45
        case 2: return 0.36
        default: return 1.0 / 3
        }
    }

    var body: some View {
        if isLarge { list } else { stairs }
    }

    private var stairs: some View {
        let column: CGFloat = (width * Self.share(items.count)).rounded(.down)
        let free: CGFloat = width - column * CGFloat(items.count)
        let empty = 3 - items.count
        let base = StairCaption.height(items.map { ValueWall.title($0.piece) }, width: column - 14) + StairCaption.around
        let card: CGFloat = min(column - 20, (height - base) * cardAspect)
        let picture = card / cardAspect
        return HStack(alignment: .bottom, spacing: 0) {
            ForEach(items) { item in
                NavigationLink(value: item.step) {
                    VStack(spacing: 0) {
                        self.picture(item.piece, card)
                        ZStack(alignment: .top) {
                            KWStyle.stairFloor
                            Rectangle().fill(KWStyle.ac).frame(height: 5)
                            VStack(spacing: 0) {
                                Spacer(minLength: 0)
                                StairCaption(name: ValueWall.title(item.piece), detail: item.detail)
                                    .padding(.leading, 10).padding(.trailing, 4).padding(.bottom, StairCaption.below)
                            }
                        }
                        .frame(width: column, height: base)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(ValueWall.title(item.piece) + ", " + item.detail)
                .accessibilityAddTraits(.isButton)
            }
            if empty > 0 {
                if isWaiting {
                    ForEach(0..<empty, id: \.self) { index in
                        let isLast = index == empty - 1
                        OpenStep(isLast: isLast)
                            .stroke(KWStyle.outline, style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                            .frame(width: free / CGFloat(empty), height: base + picture * (index == 0 ? 0.28 : 0.57))
                    }
                    .accessibilityHidden(true)
                } else {
                    Rectangle().fill(KWStyle.stairFloor).frame(width: free, height: base).accessibilityHidden(true)
                }
            }
        }
        .frame(width: width, alignment: .leading)
    }

    @ViewBuilder
    private func picture(_ piece: ValuePiece, _ width: CGFloat) -> some View {
        if piece.isCoin {
            CoinPicture(data: piece.photo, size: width)
        } else {
            let behind = CGFloat(ValueSize.behind(piece.count, isCoin: false, width: width, least: 0)) * ValueSize.step
            CardStack(photo: piece.photo, name: piece.name, count: piece.count, width: width - behind, least: 0)
                .padding(.top, behind)
                .padding(.trailing, behind)
        }
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: 24) {
            ForEach(items) { item in
                let title = ValueWall.title(item.piece)
                NavigationLink(value: item.step) {
                    HStack(spacing: 18) {
                        if item.piece.isCoin {
                            CoinPicture(data: item.piece.photo, size: 96)
                        } else {
                            CardThumb(data: item.piece.photo, name: item.piece.name, width: 96)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: title, width: KWStyle.narrowest - 114))
                            Text(item.detail).font(KWStyle.body(15, relativeTo: .subheadline, fitting: item.detail, width: KWStyle.narrowest - 114))
                                .foregroundStyle(KWStyle.mute)
                        }
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Umriss einer Stufe, die noch kommt. Die rechte Seite zeichnet nur die letzte, sonst lägen zwei Linien übereinander.
private struct OpenStep: Shape {
    let isLast: Bool

    func path(in rect: CGRect) -> Path {
        let area = rect.insetBy(dx: 1, dy: 1)
        var path = Path()
        path.move(to: CGPoint(x: area.minX, y: area.maxY))
        path.addLine(to: CGPoint(x: area.minX, y: area.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: area.minY))
        if isLast {
            path.move(to: CGPoint(x: area.maxX, y: area.minY))
            path.addLine(to: CGPoint(x: area.maxX, y: area.maxY))
        }
        path.move(to: CGPoint(x: area.minX, y: area.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: area.maxY))
        return path
    }
}

// MARK: - Preisverlauf

/// Hinter der Treppe: die Linie über alle Monate, woraus die Summe besteht, und jede Karte, deren Preis sich bewegt hat.
struct StairHistoryPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let cards: [CollectedCard]
    let summary: Valuation.Summary

    var body: some View {
        let steady = Valuation.shownSteady(cards)
        let plan = ValueStairs.plan(steady), points = ValueStairs.points(steady), moves = Valuation.moves(steady)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                if points.count >= 2 {
                    head(plan, since: ValueHistoryChart.monthLabel(points.first?.date ?? .now))
                    HistoryLine(points: points, isLarge: typeSize.isAccessibilitySize, isStrong: true, text: ValueStairs.amount)
                        .padding(.top, 12)
                    parts(plan, included: steady.reduce(0) { $0 + $1.pieces }).padding(.vertical, 16)
                }
                ForEach(moves) { move in
                    KWHairline()
                    NavigationLink(value: CardStep.card(move.card)) { StairRow(move: move).padding(.vertical, 12) }
                        .buttonStyle(.plain)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(ValueStairs.spoken(move))
                        .accessibilityAddTraits(.isButton)
                }
                ValueSources(summary: summary).padding(.top, 20)
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, KWStyle.side)
            .padding(.bottom, 24)
        }
        .kwScreen()
        .navigationTitle(T("stair.history"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func head(_ plan: ValueStairs.Plan, since: String) -> some View {
        let isStill = plan.steps.isEmpty
        let title = T(isStill ? "stair.still" : ValueStairs.titleKey(plan.total), since)
        return VStack(alignment: .leading, spacing: 0) {
            Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: title)).accessibilityAddTraits(.isHeader)
            if !isStill { BigNumber(text: ValueStairs.signed(plan.total)) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func parts(_ plan: ValueStairs.Plan, included: Int) -> some View {
        let count = summary.pricedCount - included, value = shownAmount(summary.value) - plan.now
        return VStack(spacing: 4) {
            KWListLine(title: TN("history.with", included), value: ValueStairs.amount(plan.now))
            if summary.currency == "EUR", count > 0, value > 0 {
                KWListLine(title: TN("history.without", count), value: ValueStairs.amount(value))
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
