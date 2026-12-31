import SwiftUI
import PhotoCore

/// Maße der Seite „Training“ in der neuen Gestaltung, aus Breite und Höhe samt Uhr. Reine Rechnung, testbar.
struct BoldTrainingLook: Equatable {
    /// Radius einer 20-kg-Scheibe und ihre Mitte von oben.
    let radius: CGFloat
    let y: CGFloat
    /// Größte Zahl.
    let number: CGFloat
    let isSmall: Bool

    /// Vom iPhone SE (613 hoch ohne Menüleiste) bis zum größten iPhone (828).
    static func of(width: CGFloat, height: CGFloat) -> BoldTrainingLook {
        let share = min(max((height - 613) / 215, -0.2), 1.1)
        return BoldTrainingLook(radius: min(110 + 90 * share, width * 0.5), y: 158 + 100 * share, number: 80 + 44 * share, isSmall: share < 0.3)
    }

    /// Höchste Stelle für Übung und Gewicht, von ganz oben gemessen: Die Mitte der Zahl steht dort, wo die Scheibe schon wieder schmal wird.
    var loadTop: CGFloat { y + radius * 0.85 - number * 0.48 - (isSmall ? 23 : 26) }

    /// Höhe der Zeile mit Übung und Sätzen, in Punkt ohne Vergrößerung.
    var nameLine: CGFloat { isSmall ? 18 : 21 }
    /// Kleinste Höhe einer Zeile der Liste.
    static let row: CGFloat = 44

    /// So viel Platz brauchen Übung, Zahl und Vorschlag.
    func loadHeight(number: CGFloat, scale: CGFloat) -> CGFloat {
        2 * nameLine * 1.26 * scale + number * 0.96 + (isSmall ? 2 : 6) + Self.loadGap
    }

    /// Abstand zwischen Vorschlag und Liste.
    static let loadGap: CGFloat = 12

    /// Oberkante von Übung und Gewicht, von ganz oben gemessen: so hoch, wie der Text neben der Beladung frei steht. Die Ziffern bleiben
    /// immer unter der Hülse. Weiter unten als bei `loadTop` steht er nie; reicht der Platz auch dort nicht, wird die Zahl kleiner (`room`).
    func loadPlace(_ item: PlannedLift, bar: BoldBar?, width: CGFloat, scale: CGFloat) -> (top: CGFloat, room: CGFloat) {
        let most: CGFloat = width * 0.56
        guard let bar else { return (loadTop, most) }
        let left = BoldHeadRoom.left
        let size: CGFloat = BoldNumber.fit(item.number, unit: item.unit, room: most, largest: number)
        let digits: CGFloat = (BoldNumber.breadth(item.number) + 0.06) * size
        let letters: CGFloat = BoldNumber.breadth(item.unit) * BoldNumber.unitSize(size, share: 0.24)
        let line: CGFloat = nameLine * 1.26 * scale
        let nameEnd: CGFloat = left + width * 0.43
        let numberEnd: CGFloat = left + digits + letters
        // Ein Hinweis statt des Vorschlags darf über die ganze Breite laufen.
        var offerEnd: CGFloat = item.note == nil ? left : width
        if let offer = item.offer { offerEnd = left + BoldNumber.breadth(offer) * nameLine * scale }
        func isFree(_ top: CGFloat, _ bottom: CGFloat, _ end: CGFloat) -> Bool {
            guard let edge = bar.left(from: top, to: bottom) else { return true }
            return end + 8 <= edge
        }
        // Oberkante der Ziffern unter der Oberkante des Textblocks.
        let digitsTop: CGFloat = line + size * 0.15
        // Die Liste beginnt erst unter der größten Scheibe.
        let bottom: CGFloat = bar.y + (bar.spots.map(\.radius).max() ?? 0) + 6
        let list: CGFloat = bottom - loadHeight(number: size, scale: scale)
        var start: CGFloat = max(bar.y + bar.sleeveRadius + 8 - digitsTop, list)
        while start < loadTop {
            let number = start + digitsTop
            let offer = start + line + size * 0.96
            if isFree(start, start + line, nameEnd), isFree(number, number + size * 0.7, numberEnd), isFree(offer, offer + line + 6, offerEnd) {
                return (start, most)
            }
            start += 2
        }
        let first = loadTop + digitsTop
        let edge: CGFloat = bar.left(from: first, to: first + size * 0.7) ?? width
        return (loadTop, min(max(edge - 8 - left, width * 0.36), most))
    }

    /// Dieselbe Seite mit größerer Scheibe, soweit Gewicht und `rows` Zeilen dann noch ganz über den Tasten stehen. `top`: Höhe der Uhr-Leiste.
    func grown(_ item: PlannedLift, width: CGFloat, top: CGFloat, viewport: CGFloat, rows: Int, scale: CGFloat, unit: WeightUnit = .current) -> BoldTrainingLook {
        guard Gear.of(item.lift, kg: item.todayKg) == .barbell else { return self }
        let plates = Self.plates(item, unit: unit)
        for share in [CGFloat(1.24), 1.18, 1.12, 1.06] {
            let big: CGFloat = min(radius * share, width * 0.6)
            // Der obere Rand der Scheibe bleibt, wo er ist.
            let look = BoldTrainingLook(radius: big, y: y + big - radius, number: number, isSmall: isSmall)
            let bar = BoldBar.make(plates, width: width, y: look.y, radius: look.radius)
            let start: CGFloat = look.loadPlace(item, bar: bar, width: width, scale: scale).top - top
            let list: CGFloat = CGFloat(rows) * (Self.row + 2)
            if start + look.loadHeight(number: number, scale: scale) + list <= viewport { return look }
        }
        return self
    }

    /// Nur ein echtes Gewicht auf Scheiben, an Kurzhantel, Kettlebell oder Block trägt eine ganze Seite. Alles andere (eigener Körper,
    /// Ausdauer, leere Stange, erstes Mal ohne Gewicht) zeigt die bisherige Ansicht.
    static func fits(_ item: PlannedLift, unit: WeightUnit = .current) -> Bool {
        guard let kg = item.todayKg, kg > 0 else { return false }
        switch Gear.of(item.lift, kg: kg) {
        case .barbell: return !plates(item, unit: unit).isEmpty
        case .dumbbell, .kettlebell, .stack: return true
        case .pin, .disc, .mat, .watch: return false
        }
    }

    /// Das Gewicht vom letzten Mal, nie der Vorschlag: Vor dem Annehmen liegt nichts Oranges auf der Stange.
    static func plates(_ item: PlannedLift, unit: WeightUnit = .current) -> [LoadPlate] {
        LiftLoad.plates(kg: item.todayKg, previous: nil, equipment: item.lift.equipment, unit: unit)
    }
}

/// Wie breit Titel und Unterzeile oben links sein dürfen, ohne die Scheibe zu berühren. Reine Rechnung, testbar.
struct BoldHeadRoom: Equatable {
    /// Titel in einer Zeile, umbrochen in zwei, und die Unterzeile.
    let one: CGFloat
    let two: CGFloat
    let note: CGFloat

    static let left: CGFloat = 24
    static let gap: CGFloat = 22

    /// `top`: Oberkante des Titels, `line` und `noteLine`: Zeilenhöhen. Ohne Langhantel (`bar` ist `nil`) gelten feste Anteile der Breite.
    static func of(bar: BoldBar?, width: CGFloat, top: CGFloat, line: CGFloat, noteLine: CGFloat) -> BoldHeadRoom {
        guard let bar else { return BoldHeadRoom(one: width * 0.56, two: width * 0.56, note: width * 0.42) }
        func room(_ bottom: CGFloat) -> CGFloat {
            let edge = bar.left(above: bottom) ?? width
            return min(max(edge - gap - left, 100), width * 0.7)
        }
        return BoldHeadRoom(one: room(top + line), two: room(top + 2 * line), note: min(room(top + 2 * line + 2 * noteLine), width * 0.42))
    }
}

/// Kopf oben, darunter Übung mit Gewicht, dann die Liste. Was an Höhe übrig bleibt, macht zuerst die Zeilen luftiger, der Rest liegt
/// zwischen Kopf und Gewicht; so endet der erste Ausschnitt immer genau zwischen zwei Zeilen, und keine steht halb über den festen Tasten.
struct BoldFold: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let viewport: CGFloat
    /// Höher darf das Gewicht nicht beginnen, sonst läge es auf der Scheibe.
    let start: CGFloat

    /// Höchstens so viel höher als nötig wird eine Zeile.
    static let most: CGFloat = 12

    /// Obere Kanten, die ganze Höhe und was jede Zeile an Höhe dazubekommt. `heights`: Kopf, Gewicht, dann die Zeilen.
    static func tops(_ heights: [CGFloat], viewport: CGFloat, start: CGFloat) -> (tops: [CGFloat], total: CGFloat, extra: CGFloat) {
        guard let head = heights.first else { return ([], 0, 0) }
        guard heights.count > 1 else { return ([0], head, 0) }
        var y: CGFloat = max(head + 8, start)
        var shown: CGFloat = y + heights[1]
        var rows = 0
        for height in heights.dropFirst(2) {
            guard shown + height <= viewport + 0.5 else { break }
            shown += height
            rows += 1
        }
        let free: CGFloat = max(viewport - shown, 0)
        let extra: CGFloat = rows > 0 ? min(free / CGFloat(rows), most) : 0
        y += free - extra * CGFloat(rows)
        var tops: [CGFloat] = [0]
        for (index, height) in heights.enumerated().dropFirst() {
            tops.append(y)
            y += height + (index > 1 ? extra : 0)
        }
        return (tops, y, extra)
    }

    private func heights(_ subviews: Subviews, width: CGFloat) -> [CGFloat] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width: CGFloat = proposal.width ?? ideal
        return CGSize(width: width, height: Self.tops(heights(subviews, width: width), viewport: viewport, start: start).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let heights = self.heights(subviews, width: bounds.width)
        let fold = Self.tops(heights, viewport: viewport, start: start)
        for (index, subview) in subviews.enumerated() {
            let height: CGFloat? = index > 1 ? heights[index] + fold.extra : nil
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + fold.tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: height))
        }
    }
}

/// Das Motiv der Trainingsseite: das Hantelende über den rechten Rand hinaus, sonst das Gerät der Übung.
struct BoldLoadImage: View {
    let item: PlannedLift
    let radius: CGFloat
    let y: CGFloat

    var body: some View {
        let unit = WeightUnit.current
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                // Er läuft aus, bevor die festen Tasten beginnen.
                BoldGlow(reach: min(radius * 1.9, 380))
                    .position(x: geo.size.width - 128, y: y)
                if Gear.of(item.lift, kg: item.todayKg) == .barbell {
                    let bar = BoldBar.make(BoldTrainingLook.plates(item, unit: unit), width: geo.size.width, y: y, radius: radius)
                    Arriving { seated in
                        BoldBarImage(bar: bar, unitText: unit.symbol.uppercased(), seated: seated)
                    }
                } else {
                    let side = min(geo.size.width * 0.52, radius * 1.35)
                    LiftImage(lift: item.lift, kg: item.todayKg, previous: nil, place: .alone)
                        .frame(width: side, height: side)
                        .offset(x: geo.size.width - side - 16, y: y - side / 2)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// Übung mit Sätzen, darunter das Gewicht vom letzten Mal und der Vorschlag.
struct BoldLoadText: View {
    let item: PlannedLift
    let size: CGFloat
    let room: CGFloat
    /// Neben dem Motiv ist für den Namen nur ein Teil der Breite frei.
    let nameRoom: CGFloat
    var isSmall = false

    var body: some View {
        let number = BoldNumber.fit(item.number, unit: item.unit, room: room, largest: size)
        let line: CGFloat = isSmall ? 18 : 21
        VStack(alignment: .leading, spacing: 0) {
            (Text(item.name.softHyphens).font(Brand.sized(line, medium: true)).foregroundStyle(Brand.ink)
                + Text(" " + item.sets.replacingOccurrences(of: " ", with: "\u{00A0}")).font(Brand.sized(line)).foregroundStyle(Brand.muted))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: nameRoom, alignment: .leading)
            BoldNumber(value: item.number, unit: item.unit, size: number)
                .padding(.vertical, -number * 0.15)
                .padding(.leading, -number * 0.03)
            if let offer = item.offer {
                Text(offer)
                    .font(Brand.sized(line, medium: true))
                    .foregroundStyle(Brand.accent)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, isSmall ? 2 : 6)
            } else if let note = item.note {
                Text(note)
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, isSmall ? 2 : 6)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Maße der Seite „Ich“ in der neuen Gestaltung.
struct BoldMeLook: Equatable {
    let radius: CGFloat
    let number: CGFloat
    let best: CGFloat
    let isSmall: Bool

    static func of(width: CGFloat, height: CGFloat, isLargeType: Bool = false) -> BoldMeLook {
        let whole = min(max((height - 613) / 215, 0), 1.2)
        let share = min(whole, 1)
        // Samt Schatten 28 bis 30 % der Bildschirmhöhe; in größter Schrift kleiner, dort braucht der Text den Platz.
        let radius: CGFloat = isLargeType ? 52 : min(84 + 36 * whole, width * 0.3)
        return BoldMeLook(radius: radius, number: 52 + 24 * share, best: 40 + 12 * share, isSmall: share < 0.3)
    }
}

/// Der Stapel mit freiem Rand auf beiden Seiten und was eine Scheibe bedeutet.
struct BoldStackPicture: View {
    let stack: BoldStack
    let radius: CGFloat
    let unit: WeightUnit

    static let bleed: CGFloat = 40
    /// So weit reicht der Schein über die Scheiben hinaus. Titel, Zahl und Unterzeile darüber sind auch auf dem kleinsten iPhone höher.
    static let above: CGFloat = 150

    var body: some View {
        VStack(spacing: 0) {
            Arriving { seated in
                BoldStackImage(stack: stack, radius: radius, unitText: unit.symbol.uppercased(), seated: seated)
            }
            // Die Zeichenfläche reicht weiter als ihr Platz, sonst endete der weiche Schatten unten an einer geraden Kante.
            .frame(height: 2 * radius + 56 + 2 * Self.bleed)
            .padding(.vertical, -Self.bleed)
            .background {
                GeometryReader { geo in
                    BoldGlow(reach: geo.size.width * 0.8, high: radius + Self.above)
                        .position(x: geo.size.width / 2, y: geo.size.height / 2)
                }
            }
            Text(T("stats.slab", unit.movedText(stack.step)))
                .font(Brand.font(.subheadline))
                .foregroundStyle(Brand.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24)
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
    }
}

/// Ein Bestwert ohne Bild: Zahl groß, Name darunter.
struct BoldBest: View {
    let item: LiftLoad.Lifted
    let custom: [CustomLift]
    let size: CGFloat

    var body: some View {
        let unit = WeightUnit.current
        VStack(alignment: .leading, spacing: 0) {
            BoldNumber(value: unit.number(item.kg ?? 0), unit: unit.symbol, size: size, unitShare: 0.35)
                .padding(.vertical, -size * 0.06)
            Text(LiftLibrary.lift(item.liftID, custom: custom).name.softHyphens)
                .font(Brand.font(.subheadline))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .combine)
    }

    /// Eine Größe für alle, damit die Zahlen auf einer Linie stehen.
    static func size(_ items: [LiftLoad.Lifted], room: CGFloat, largest: CGFloat) -> CGFloat {
        let unit = WeightUnit.current
        return items.map { BoldNumber.fit(unit.number($0.kg ?? 0), unit: unit.symbol, room: room, largest: largest, unitShare: 0.35) }.min() ?? largest
    }
}
