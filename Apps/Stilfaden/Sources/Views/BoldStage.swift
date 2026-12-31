import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung von „Heute“ (nur Testversionen, `LookVariant.bold`): Der Faden läuft von jedem Teil zu seinem Namen und wird dort zur
// Naht seiner Tragetage. Der leere Platz am Ende ist heute, „Trage ich heute“ füllt ihn. Maße: Entwurf 02-heute, 420 × 912.

/// Was die Seite über ein Teil wissen muss.
struct BoldPiece: Equatable {
    let id: UUID
    let category: GarmentCategory
    let name: String
    var needsCheck = false
    /// Echte Tragetage.
    let count: Int
    /// Heute schon gezählt: Der letzte Stich ist von heute, es gibt keinen leeren Platz mehr.
    var isWornToday = false
    /// Das einzige seiner Art: nichts zu tauschen.
    var isOnly = false
}

/// Die Naht eines Teils: ein Stich je Tragetag, höchstens `perRow` je Reihe, danach der leere Platz für heute.
struct BoldSeam: Equatable {
    static let pitch: CGFloat = 12
    static let row: CGFloat = 13
    static let stitch: CGFloat = 6.4

    /// Gezeichnete Stiche und ältere, die nur in der Zahl stehen.
    let shown: Int
    let hidden: Int
    let perRow: Int
    let opensToday: Bool

    init(count: Int, opensToday: Bool, perRow: Int, rows: Int) {
        let worn = max(count, 0)
        let columns = max(perRow, 2)
        let open = opensToday ? 1 : 0
        let room = columns * max(rows, 1) - open
        shown = min(worn, room)
        hidden = worn - min(worn, room)
        self.perRow = columns
        self.opensToday = opensToday
    }

    var slots: Int { shown + (opensToday ? 1 : 0) }
    var rows: Int { max((slots + perRow - 1) / perRow, 1) }
    var height: CGFloat { CGFloat(rows) * Self.row }

    /// Linkes Ende eines Platzes, auf der Mitte seiner Reihe.
    func spot(_ index: Int) -> CGPoint {
        let column = CGFloat(index % perRow), line = CGFloat(index / perRow)
        return CGPoint(x: column * Self.pitch + 1.5, y: (line + 0.5) * Self.row)
    }

    static func fitting(_ width: CGFloat, most: Int = 10) -> Int {
        let fit = Int((width + pitch - stitch - 3) / pitch)
        return min(max(fit, 2), most)
    }
}

/// Schriftgrößen der Namen, schon an die Einstellung des iPhones angepasst.
struct BoldType: Equatable {
    var name: CGFloat = 17
    var text: CGFloat = 15
}

/// Ein Name mit Naht, fertig ausgemessen.
struct BoldLabel: Identifiable, Equatable {
    let piece: BoldPiece
    let isCompact: Bool
    let seam: BoldSeam
    let nameSize: CGFloat
    let textSize: CGFloat
    let pictureHeight: CGFloat
    let nameHeight: CGFloat
    /// Platz unter der Naht, in dem die Nadel liegt.
    let needleRoom: CGFloat
    let countHeight: CGFloat
    let actionHeight: CGFloat
    var top: CGFloat = 0

    var id: UUID { piece.id }
    var seamGap: CGFloat { isCompact ? 3 : 7 }
    var countGap: CGFloat { isCompact ? 0 : 5 }
    var actionGap: CGFloat {
        if isCompact { return 1 }
        return piece.isOnly ? 2 : 8
    }
    var seamTop: CGFloat { pictureHeight + nameHeight + seamGap }
    var countTop: CGFloat { seamTop + seam.height + needleRoom + countGap }
    var height: CGFloat { countTop + countHeight + actionGap + actionHeight }
}

/// Ein Fadenstück zwischen zwei Stellen.
struct BoldCurve: Equatable {
    let from: CGPoint
    let first: CGPoint
    let second: CGPoint
    let to: CGPoint

    func point(_ t: CGFloat) -> CGPoint {
        let u = 1 - t
        let a = u * u * u, b = 3 * u * u * t, c = 3 * u * t * t, d = t * t * t
        let x1 = a * from.x + b * first.x, x2 = c * second.x + d * to.x
        let y1 = a * from.y + b * first.y, y2 = c * second.y + d * to.y
        return CGPoint(x: x1 + x2, y: y1 + y2)
    }

    /// Berührt der Faden eine dieser Flächen?
    func touches(_ areas: [CGRect]) -> Bool {
        for step in 0...48 {
            let spot = point(CGFloat(step) / 48)
            if areas.contains(where: { $0.contains(spot) }) { return true }
        }
        return false
    }
}

struct BoldNeedle: Equatable {
    let eye: CGPoint
    let angle: Double
    let length: CGFloat
}

/// Die ganze Seite in Punkten ihrer Fläche.
struct BoldPlan: Equatable {
    let factor: CGFloat
    let labelX: CGFloat
    let labelWidth: CGFloat
    var labels: [BoldLabel]
    /// Von links ins oberste Teil, von Teil zu Teil und von jedem Teil zu seiner Naht.
    var threads: [BoldCurve] = []
    var needle: BoldNeedle?
    /// Kurzes Stück vom letzten Stich ins Öhr.
    var needleThread: BoldCurve?
}

enum BoldStageMath {
    /// Linker Rand der Figur, Abstand zu den Namen und rechter Rand.
    static let left: CGFloat = 24
    static let gutter: CGFloat = 40
    static let right: CGFloat = 12
    /// Zehn Stiche je Reihe brauchen so viel Platz.
    static let labelRoom: CGFloat = 126
    static let order: [GarmentCategory] = [.outerwear, .top, .dress, .accessory, .bottom, .bag, .shoes]

    static func rank(_ category: GarmentCategory) -> Int { order.firstIndex(of: category) ?? 9 }

    /// Von oben nach unten wie am Körper; Tasche und Zubehör dort, wo ihr Faden aus der Figur kommt.
    static func sorted(_ pieces: [BoldPiece]) -> [BoldPiece] {
        let numbered = Array(pieces.enumerated())
        let ranked = numbered.sorted { a, b in
            let first = rank(a.element.category), second = rank(b.element.category)
            return first == second ? a.offset < b.offset : first < second
        }
        return ranked.map(\.element)
    }

    /// `nil`: Es passt nicht oder ein Faden liefe über einen Namen. Dann gilt die bisherige Ansicht.
    static func plan(_ pieces: [BoldPiece], size: CGSize, hem: CGFloat, type: BoldType) -> BoldPlan? {
        let items = sorted(pieces)
        let kinds = items.map(\.category)
        guard !items.isEmpty, items.count <= StagePlan.maxPieces, kinds.contains(where: { isUpper($0) }) else { return nil }
        let tall: CGFloat = hem + (kinds.contains(.shoes) ? 100 : 8)
        let wide: CGFloat = size.width - left - gutter - labelRoom - right
        let fit: CGFloat = min((size.height - 10) / tall, wide / StagePlan.size.width)
        let factor: CGFloat = max(fit, 0.3)
        let labelX: CGFloat = left + StagePlan.size.width * factor + gutter
        let labelWidth: CGFloat = size.width - labelX - right
        guard labelWidth >= 90 else { return nil }
        for style in styles(items.count) {
            let labels = items.indices.map { index in
                label(items[index], width: labelWidth, type: type, rows: style.rows, isCompact: style.isCompact,
                      shrink: style.shrink, hasNeedle: index == needleIndex(items))
            }
            let wanted = kinds.map { wish($0, among: kinds, hem: hem) * factor }
            guard let placed = place(labels, wanted: wanted, height: size.height - 4) else { continue }
            var plan = BoldPlan(factor: factor, labelX: labelX, labelWidth: labelWidth, labels: placed)
            thread(&plan, hem: hem)
            if isClear(plan) { return plan }
        }
        return nil
    }

    private struct Style {
        let isCompact: Bool
        let rows: Int
        var shrink: CGFloat = 1
    }

    /// Bis drei Teile luftig, notfalls mit weniger Reihen; ab vier Teilen gleich eine Reihe mit einfacher Zahl.
    private static func styles(_ count: Int) -> [Style] {
        let compact = [Style(isCompact: true, rows: 1), Style(isCompact: true, rows: 1, shrink: 0.88)]
        guard count <= 3 else { return compact }
        return [Style(isCompact: false, rows: 3), Style(isCompact: false, rows: 2), Style(isCompact: false, rows: 1)] + compact
    }

    static func isUpper(_ category: GarmentCategory) -> Bool { category == .top || category == .dress || category == .outerwear }

    /// Die Nadel wartet am letzten Teil, das heute noch einen Stich bekommt.
    static func needleIndex(_ items: [BoldPiece]) -> Int? { items.lastIndex { !$0.isWornToday } }

    // MARK: Namen

    static func label(_ piece: BoldPiece, width: CGFloat, type: BoldType, rows: Int, isCompact: Bool, shrink: CGFloat = 1,
                      hasNeedle: Bool) -> BoldLabel {
        let isBeside = StagePlan.isBeside(piece.category)
        let shownName = piece.needsCheck ? piece.name + " ??" : piece.name
        let nameSize = fitted(shownName, size: type.name * shrink, width: width)
        let textSize = type.text * shrink
        let nameHeight = height(shownName, size: nameSize, weight: .semibold, width: width, most: isCompact ? 2 : 3)
        let opens = !piece.isWornToday
        let seam: BoldSeam
        let countHeight: CGFloat
        if isCompact {
            // Eine Reihe, daneben die Zahl.
            let number = lineWidth(shortCount(piece.count), size: textSize) + 8
            seam = BoldSeam(count: piece.count, opensToday: opens, perRow: BoldSeam.fitting(width - number, most: 8), rows: 1)
            countHeight = 0
        } else {
            // Sehr viele Tragetage: zwei Reihen, die Zahl darunter sagt den Rest.
            let perRow = BoldSeam.fitting(width)
            let total = piece.count + (opens ? 1 : 0)
            let lines = total > perRow * 3 ? min(rows, 2) : rows
            seam = BoldSeam(count: piece.count, opensToday: opens, perRow: perRow, rows: lines)
            countHeight = height(countText(piece.count), size: textSize, weight: .regular, width: width, most: 2)
        }
        let action: CGFloat
        if piece.isOnly {
            action = height(OnlyOne.text(piece.category), size: textSize, weight: .regular, width: width, most: 3)
        } else if isCompact {
            action = height(T("today.swap"), size: textSize, weight: .regular, width: width, most: 1)
        } else {
            action = max(44, (type.text * 2.4).rounded(.up))
        }
        var room: CGFloat = 0
        if hasNeedle { room = piece.count > 0 ? 12 : 22 }
        var picture: CGFloat = 0
        if isBeside { picture = isCompact ? 40 : 70 }
        return BoldLabel(piece: piece, isCompact: isCompact, seam: seam, nameSize: nameSize, textSize: textSize, pictureHeight: picture,
                         nameHeight: nameHeight, needleRoom: room, countHeight: countHeight, actionHeight: action)
    }

    static func countText(_ count: Int) -> String { count > 0 ? T("worn.times", count) : T("detail.never") }

    /// Nur eine Zahl neben der Naht, in jeder Sprache gleich.
    static func shortCount(_ count: Int) -> String { "\(count)×" }

    /// Wo ein Name am liebsten stünde, in Maßen der Figur.
    static func wish(_ category: GarmentCategory, among kinds: [GarmentCategory], hem: CGFloat) -> CGFloat {
        switch category {
        case .outerwear: return 8
        case .top: return 70
        case .dress: return 100
        case .accessory: return 150
        case .bottom: return min(294, hem - 130)
        case .bag: return hem - 160
        case .shoes: return hem - 10
        }
    }

    /// Keiner über einem anderen, alle in der Fläche. `nil`: Der Platz reicht nicht.
    static func place(_ labels: [BoldLabel], wanted: [CGFloat], height: CGFloat) -> [BoldLabel]? {
        guard let first = labels.first, labels.count == wanted.count else { return nil }
        let gap: CGFloat = first.isCompact ? 7 : 14
        let blocks: CGFloat = labels.reduce(0) { $0 + $1.height }
        let needed: CGFloat = blocks + gap * CGFloat(labels.count - 1)
        guard needed <= height else { return nil }
        var out = labels
        var free: CGFloat = 0
        for index in out.indices {
            out[index].top = max(wanted[index], free)
            free = out[index].top + out[index].height + gap
        }
        var limit = height
        for index in out.indices.reversed() {
            out[index].top = min(out[index].top, limit - out[index].height)
            limit = out[index].top - gap
        }
        return out
    }

    // MARK: Faden

    /// Wo der Faden aus dem Teil kommt, das er mit seinem Namen verbindet. Maße der Figur 207 × 612.
    static func anchor(_ category: GarmentCategory, among kinds: [GarmentCategory], hem: CGFloat) -> CGPoint {
        let hasCoat = kinds.contains(.outerwear)
        let hasDress = kinds.contains(.dress)
        switch category {
        case .outerwear: return CGPoint(x: 166, y: 96)
        case .top: return hasCoat ? CGPoint(x: 128, y: 190) : CGPoint(x: 164, y: 113)
        case .dress: return hasCoat ? CGPoint(x: 128, y: 190) : CGPoint(x: 144, y: 113)
        case .accessory: return hasDress && !hasCoat ? CGPoint(x: 136, y: 165) : CGPoint(x: 160, y: hasCoat ? 220 : 165)
        case .bottom: return CGPoint(x: 150, y: min(hasCoat ? 388 : 320, hem - 60))
        case .bag: return CGPoint(x: hasDress ? 130 : 142, y: min(hasCoat ? 430 : 404, hem - 25))
        case .shoes: return CGPoint(x: 138, y: hem + 58)
        }
    }

    /// Der Faden von links und die Bögen von Teil zu Teil, in Maßen der Figur.
    static func arcs(_ kinds: [GarmentCategory], hem: CGFloat) -> [BoldCurve] {
        let hasCoat = kinds.contains(.outerwear)
        // Ein Kleid ohne Mantel ist oben schmal.
        let narrow: CGFloat = kinds.contains(.dress) && !hasCoat ? 20 : 0
        var out = [BoldCurve(from: CGPoint(x: -60, y: 112), first: CGPoint(x: -20, y: 92), second: CGPoint(x: 8, y: 96),
                             to: CGPoint(x: 42 + narrow, y: 108))]
        if kinds.contains(.bottom), !kinds.contains(.dress) {
            if hasCoat {
                let end = min(372, hem - 70)
                out.append(BoldCurve(from: CGPoint(x: 168, y: end - 62), first: CGPoint(x: 226, y: end - 70),
                                     second: CGPoint(x: 230, y: end + 4), to: CGPoint(x: 148, y: end)))
            } else {
                out.append(BoldCurve(from: CGPoint(x: 158, y: 205), first: CGPoint(x: 222, y: 196), second: CGPoint(x: 228, y: 268),
                                     to: CGPoint(x: 148, y: 262)))
            }
        }
        if kinds.contains(.shoes), kinds.contains(.bottom) || kinds.contains(.dress) {
            out.append(BoldCurve(from: CGPoint(x: 140, y: hem - 46), first: CGPoint(x: 206, y: hem - 54), second: CGPoint(x: 212, y: hem + 46),
                                 to: CGPoint(x: 138, y: hem + 40)))
        }
        return out
    }

    static func scaled(_ spot: CGPoint, by factor: CGFloat) -> CGPoint { CGPoint(x: left + spot.x * factor, y: spot.y * factor) }

    private static func thread(_ plan: inout BoldPlan, hem: CGFloat) {
        let kinds = plan.labels.map(\.piece.category)
        let factor = plan.factor
        for arc in arcs(kinds, hem: hem) {
            plan.threads.append(BoldCurve(from: scaled(arc.from, by: factor), first: scaled(arc.first, by: factor),
                                          second: scaled(arc.second, by: factor), to: scaled(arc.to, by: factor)))
        }
        let needleAt = needleIndex(plan.labels.map(\.piece))
        for (index, label) in plan.labels.enumerated() {
            let spot = anchor(label.piece.category, among: kinds, hem: hem)
            let start = scaled(spot, by: factor)
            let seamTop: CGFloat = label.top + label.seamTop
            if label.seam.shown > 0 {
                let target = CGPoint(x: plan.labelX - 2, y: seamTop + BoldSeam.row / 2)
                plan.threads.append(link(from: start, to: target, sag: index == 0 ? 16 : 24))
                if index == needleAt { hangNeedle(&plan, label: label, seamTop: seamTop) }
            } else if index == needleAt {
                // Noch nie getragen: Der Faden wartet in der Nadel unter dem leeren Platz.
                let eye = CGPoint(x: plan.labelX + 8, y: seamTop + BoldSeam.row / 2 + 18)
                let length = min(CGFloat(88), plan.labelWidth - 14)
                let before = Needle.before(eye, angle: -8, by: 38)
                plan.needle = BoldNeedle(eye: eye, angle: -8, length: length)
                plan.threads.append(BoldCurve(from: start, first: CGPoint(x: start.x + 40, y: start.y + 34), second: before, to: eye))
            }
        }
    }

    /// Vom Teil zur Naht, leicht durchhängend wie im Entwurf.
    private static func link(from start: CGPoint, to target: CGPoint, sag: CGFloat) -> BoldCurve {
        BoldCurve(from: start, first: CGPoint(x: start.x + 46, y: start.y + 26), second: CGPoint(x: target.x - 38, y: target.y + sag), to: target)
    }

    /// Am letzten Stich hängt die kleine Nadel. Ist rechts kein Platz mehr, zeigt sie nach links.
    private static func hangNeedle(_ plan: inout BoldPlan, label: BoldLabel, seamTop: CGFloat) {
        let last = label.seam.spot(label.seam.shown - 1)
        let start = CGPoint(x: plan.labelX + last.x + BoldSeam.stitch, y: seamTop + last.y)
        let length: CGFloat = 38
        let straight: CGFloat = start.x + 14
        if straight + length <= plan.labelX + plan.labelWidth + 10 {
            let eye = CGPoint(x: straight, y: start.y + 13)
            plan.needle = BoldNeedle(eye: eye, angle: -7, length: length)
            plan.needleThread = BoldCurve(from: start, first: CGPoint(x: start.x + 2, y: start.y + 9),
                                          second: Needle.before(eye, angle: -7, by: 10), to: eye)
        } else {
            let eye = CGPoint(x: start.x - 12, y: start.y + 14)
            plan.needle = BoldNeedle(eye: eye, angle: 183, length: length)
            plan.needleThread = BoldCurve(from: start, first: CGPoint(x: start.x + 10, y: start.y + 5),
                                          second: Needle.before(eye, angle: 183, by: 12), to: eye)
        }
    }

    /// Alles, worüber kein Faden laufen darf: Bild, Name, Zahl und Taste. Die Naht selbst ist sein Ziel.
    static func blocked(_ plan: BoldPlan) -> [CGRect] {
        var out: [CGRect] = []
        for label in plan.labels {
            let head = CGRect(x: plan.labelX, y: label.top, width: plan.labelWidth, height: label.pictureHeight + label.nameHeight)
            let foot = CGRect(x: plan.labelX, y: label.top + label.countTop, width: plan.labelWidth, height: label.height - label.countTop)
            out.append(head)
            out.append(foot)
        }
        return out
    }

    static func isClear(_ plan: BoldPlan) -> Bool {
        let areas = blocked(plan)
        for curve in plan.threads where curve.touches(areas) { return false }
        if let small = plan.needleThread, small.touches(areas) { return false }
        return true
    }

    // MARK: Schrift messen

    static func height(_ text: String, size: CGFloat, weight: UIFont.Weight, width: CGFloat, most: Int) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: weight)
        let attributes: [NSAttributedString.Key: Any] = [.font: font]
        let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
        let room = CGSize(width: max(width - 1, 1), height: 10_000)
        let box = (text as NSString).boundingRect(with: room, options: options, attributes: attributes, context: nil)
        let line: CGFloat = max(font.lineHeight, 1)
        let lines = min(max(Int((box.height / line).rounded()), 1), max(most, 1))
        return (CGFloat(lines) * (line + 1)).rounded(.up)
    }

    static func lineWidth(_ text: String, size: CGFloat, weight: UIFont.Weight = .regular) -> CGFloat {
        let attributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: size, weight: weight)]
        return (text as NSString).size(withAttributes: attributes).width.rounded(.up)
    }

    /// Lange Wörter werden etwas kleiner statt mitten im Wort zu brechen.
    static func fitted(_ text: String, size: CGFloat, width: CGFloat) -> CGFloat {
        let words = text.split(separator: " ").map { lineWidth(String($0), size: size, weight: .semibold) }
        guard let longest = words.max(), longest > width - 2, longest > 0 else { return size }
        return max(size * (width - 2) / longest, size * 0.72)
    }
}

extension TodayHead {
    /// Neue Gestaltung: Steht im Kopf schon ein Wetter, wird nicht noch einmal gefragt; ein Tipp auf die Zeile ändert es.
    static func quiet(_ head: TodayHead) -> TodayHead { head == .weather ? .caption : head }
}

// MARK: - Ansicht

/// Eine Kombi in der neuen Gestaltung. Passt sie nicht, steht hier die bisherige Ansicht.
struct BoldStage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .body) private var nameSize: CGFloat = 17
    @ScaledMetric(relativeTo: .subheadline) private var textSize: CGFloat = 15
    let pieces: [Garment]
    let owned: [GarmentCategory: Int]
    let day: Date
    var active = true
    let onTap: (Garment) -> Void
    @State private var drawn: CGFloat = 1

    private var shown: [Garment] { Array(BodyOrder.sorted(pieces) { $0.category }.prefix(StagePlan.maxPieces)) }

    private func info(_ garment: Garment) -> BoldPiece {
        let isToday = garment.lastWorn.map { Calendar.current.isDate($0, inSameDayAs: day) } ?? false
        return BoldPiece(id: garment.uid, category: garment.category, name: garment.name, needsCheck: garment.needsCheck,
                         count: garment.wearCount, isWornToday: isToday && garment.wearCount > 0,
                         isOnly: (owned[garment.category] ?? 0) <= 1)
    }

    var body: some View {
        let items = shown
        let ids = items.map(\.uid)
        let lower = items.filter { $0.category == .bottom || $0.category == .dress }
        let hem = StagePlan.hemLine(of: lower.map { FigurePiece($0) })
        GeometryReader { geo in
            if let plan = BoldStageMath.plan(items.map { info($0) }, size: geo.size, hem: hem, type: BoldType(name: nameSize, text: textSize)) {
                sewn(plan, items: items, hem: hem)
                    .animation(reduceMotion ? nil : .snappy(duration: 0.35), value: ids)
            } else {
                OutfitStage(pieces: pieces, owned: owned, active: active, onTap: onTap)
            }
        }
        .onChange(of: ids) { _, _ in sew() }
        .onChange(of: active) { _, now in if now { sew() } }
    }

    private func sewn(_ plan: BoldPlan, items: [Garment], hem: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            figure(plan, items: items, hem: hem)
            Twine(line: ThreadPath(line: Self.path(plan.threads)), width: 3.4, drawn: drawn, ends: .start).zIndex(19)
            if let small = plan.needleThread {
                Twine(line: ThreadPath(line: Self.path([small])), width: 2.2, drawn: drawn, ends: .start).zIndex(31)
            }
            if let needle = plan.needle {
                Needle(x: needle.eye.x, y: needle.eye.y, angle: needle.angle, length: needle.length, width: needle.length > 50 ? 5 : 3.6)
                    .zIndex(31)
            }
            ForEach(plan.labels) { label in
                if let garment = items.first(where: { $0.uid == label.id }) {
                    BoldPieceLabel(label: label, garment: garment) { onTap(garment) }
                        .frame(width: plan.labelWidth, height: label.height, alignment: .topLeading)
                        .offset(x: plan.labelX, y: label.top)
                        .zIndex(30)
                }
            }
        }
    }

    private func figure(_ plan: BoldPlan, items: [Garment], hem: CGFloat) -> some View {
        let kinds = items.map(\.category)
        return ForEach(items, id: \.uid) { garment in
            if let place = StagePlan.frame(garment.category, among: kinds, hem: hem) {
                let isDrawn = garment.photo == nil
                let lift: CGFloat = garment.category == .shoes ? StagePlan.shoeLift(kinds, hem: hem, drawn: isDrawn) : 0
                let moved = place.offsetBy(dx: Self.layerShift(garment, among: items), dy: -lift)
                part(garment, frame: moved.scaled(plan.factor), opens: StagePlan.opens(kinds))
                    .zIndex(Double(1 + StagePlan.layer(garment.category, drawn: isDrawn)))
            }
        }
    }

    /// Zwei Oberteile: leicht versetzt, damit beide Lagen zu sehen sind.
    private static func layerShift(_ garment: Garment, among items: [Garment]) -> CGFloat {
        let tops = items.filter { $0.category == .top }
        guard tops.count > 1, garment.category == .top else { return 0 }
        return garment.uid == tops.first?.uid ? -24 : 24
    }

    private func part(_ garment: Garment, frame: CGRect, opens: Bool) -> some View {
        Button { onTap(garment) } label: {
            GarmentPiece(garment: garment, open: opens)
                .frame(width: frame.width, height: frame.height, alignment: StagePlan.anchor(garment.category))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Der offene Mantel liegt über allem; Tippen trifft das Teil darunter, getauscht wird er an seinem Namen.
        .allowsHitTesting(garment.category != .outerwear || garment.photo != nil)
        .offset(x: BoldStageMath.left + frame.minX, y: frame.minY)
        .transition(.opacity)
        // Der Name rechts trägt dieselbe Handlung.
        .accessibilityHidden(true)
    }

    static func path(_ curves: [BoldCurve]) -> Path {
        var path = Path()
        for curve in curves {
            path.move(to: curve.from)
            path.addCurve(to: curve.to, control1: curve.first, control2: curve.second)
        }
        return path
    }

    /// Der Faden wird neu gezogen.
    private func sew() {
        guard !reduceMotion else { return }
        drawn = 0
        withAnimation(.easeInOut(duration: 0.55)) { drawn = 1 }
    }
}

/// Name, Naht, Zahl und „Tauschen“. Alle Höhen kommen aus dem Plan, damit der Faden genau an der Naht ankommt.
private struct BoldPieceLabel: View {
    let label: BoldLabel
    let garment: Garment
    let onSwap: () -> Void

    private var piece: BoldPiece { label.piece }
    private var spokenName: String { piece.needsCheck ? piece.name + ", " + T("unsure.badge") : piece.name }
    private var spokenCount: String { BoldStageMath.countText(piece.count) }

    var body: some View {
        if label.isCompact { tight } else { roomy }
    }

    private var roomy: some View {
        VStack(alignment: .leading, spacing: 0) {
            info
            if piece.isOnly {
                only.padding(.top, label.actionGap)
            } else {
                Button(action: onSwap) {
                    Text(T("today.swap")).font(.system(size: label.textSize, weight: .medium)).foregroundStyle(Tone.ink)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .padding(.horizontal, 17).frame(height: label.actionHeight)
                        .background(Tone.soft, in: Capsule()).contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.top, label.actionGap)
                .accessibilityLabel(T("today.swap") + ", " + piece.name)
                .accessibilityHint(T("today.swap.hint"))
            }
        }
    }

    /// Ab vier Teilen: Der ganze Block ist die Taste.
    @ViewBuilder
    private var tight: some View {
        if piece.isOnly {
            VStack(alignment: .leading, spacing: 0) {
                info
                only.padding(.top, label.actionGap)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spokenName + ", " + spokenCount + ", " + OnlyOne.text(piece.category))
        } else {
            Button(action: onSwap) {
                VStack(alignment: .leading, spacing: 0) {
                    info
                    Text(T("today.swap")).font(.system(size: label.textSize)).underline().foregroundStyle(Tone.muted)
                        .lineLimit(1).minimumScaleFactor(0.8)
                        .frame(height: label.actionHeight, alignment: .topLeading)
                        .padding(.top, label.actionGap)
                }
                .frame(maxWidth: .infinity, alignment: .topLeading).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(spokenName + ", " + spokenCount + ", " + T("today.swap"))
        }
    }

    private var info: some View {
        VStack(alignment: .leading, spacing: 0) {
            if label.pictureHeight > 0 {
                GarmentPiece(garment: garment).frame(maxWidth: 90, alignment: .leading)
                    .frame(height: label.pictureHeight - 4).padding(.bottom, 4)
            }
            name.frame(height: label.nameHeight, alignment: .topLeading).padding(.bottom, label.seamGap)
            HStack(alignment: .center, spacing: 8) {
                BoldSeamView(seam: label.seam, isFresh: piece.isWornToday)
                if label.isCompact {
                    Text(verbatim: BoldStageMath.shortCount(piece.count)).font(.system(size: label.textSize)).foregroundStyle(Tone.muted)
                        .lineLimit(1).fixedSize()
                }
            }
            .frame(height: label.seam.height)
            .padding(.bottom, label.needleRoom)
            if !label.isCompact {
                Text(spokenCount).font(.system(size: label.textSize)).foregroundStyle(Tone.muted)
                    .lineLimit(2).minimumScaleFactor(0.8)
                    .frame(height: label.countHeight, alignment: .topLeading)
                    .padding(.top, label.countGap)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenName + ", " + spokenCount)
    }

    private var name: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(piece.name).font(.system(size: label.nameSize, weight: .semibold)).foregroundStyle(Tone.ink)
                .lineLimit(label.isCompact ? 2 : 3).minimumScaleFactor(0.75).multilineTextAlignment(.leading)
            if piece.needsCheck {
                Image(systemName: "questionmark.circle").font(.system(size: label.textSize)).foregroundStyle(Tone.warn)
            }
        }
    }

    private var only: some View {
        Text(OnlyOne.text(piece.category)).font(.system(size: label.textSize)).foregroundStyle(Tone.muted)
            .lineLimit(3).minimumScaleFactor(0.8).multilineTextAlignment(.leading)
            .frame(height: label.actionHeight, alignment: .topLeading)
    }
}

/// Die Stiche eines Teils und der leere Platz für heute.
private struct BoldSeamView: View {
    let seam: BoldSeam
    /// Der letzte Stich ist von heute und steht kräftiger.
    let isFresh: Bool

    var body: some View {
        let columns = CGFloat(min(max(seam.slots, 1), seam.perRow))
        Canvas { context, _ in draw(in: context) }
            .frame(width: columns * BoldSeam.pitch, height: seam.height)
            .accessibilityHidden(true)
    }

    private func draw(in context: GraphicsContext) {
        for index in 0..<seam.shown {
            var layer = context
            // Gibt es ältere Stiche, die nur in der Zahl stehen, läuft die Naht vorn weich an.
            if seam.hidden > 0, index < 3 { layer.opacity = [0.25, 0.5, 0.75][index] }
            let isLast = index == seam.shown - 1
            stitch(at: seam.spot(index), width: isFresh && isLast ? 4 : 3, in: layer)
        }
        guard seam.opensToday else { return }
        let spot = seam.spot(seam.shown)
        let place = CGRect(x: spot.x - 0.8, y: spot.y - 2.6, width: 9.6, height: 5.2)
        context.stroke(Path(roundedRect: place, cornerRadius: 2.6), with: .color(Tone.muted), lineWidth: 1.2)
    }

    private func stitch(at spot: CGPoint, width: CGFloat, in context: GraphicsContext) {
        var line = Path()
        line.move(to: CGPoint(x: spot.x, y: spot.y + 0.4))
        line.addLine(to: CGPoint(x: spot.x + BoldSeam.stitch, y: spot.y - 0.3))
        var holes = Path()
        for end in line.pierces(.both) {
            let corner = CGPoint(x: end.x - 2.4, y: end.y - 1.8)
            holes.addEllipse(in: CGRect(origin: corner, size: CGSize(width: 4.8, height: 3.8)))
        }
        let round = StrokeStyle(lineWidth: width, lineCap: .round)
        let shine = StrokeStyle(lineWidth: width * 0.35, lineCap: .round)
        context.fill(holes, with: .color(Color.black.opacity(0.4)))
        context.stroke(line.offsetBy(dx: 0, dy: 1.2), with: .color(Color.black.opacity(0.16)), style: round)
        context.stroke(line, with: .color(Tone.thread), style: round)
        context.stroke(line.offsetBy(dx: 0, dy: -0.6), with: .color(Tone.threadLight), style: shine)
    }
}
