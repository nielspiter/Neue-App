import PhotoCore
import SwiftUI
import UIKit

// „Heute“ in der neuen Gestaltung: eine Aussage, darunter die Kombi groß, daneben nur Name und ein leises „Tauschen“.
// Schrift und Platz der Namen werden gemessen, nicht geschätzt: Kein Wort bricht mittendrin, kein Name liegt auf einem anderen.

/// Die eine Aussage der Seite. Passt sie nicht in eine Zeile, wird sie kleiner und darf umbrechen.
struct Headline: View {
    let text: String

    var body: some View {
        let shown: String = Self.plain(text)
        ViewThatFits(in: .horizontal) {
            Text(shown).font(Face.title).tracking(-0.6).lineLimit(1)
            Text(shown).font(.system(.title2, weight: .semibold)).tracking(-0.4).fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Tone.ink)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityAddTraits(.isHeader)
    }

    /// Ein einzelner Satz steht als Überschrift ohne Punkt. Mehrere Sätze behalten ihre Punkte.
    static func plain(_ text: String) -> String {
        guard text.hasSuffix(".") else { return text }
        let rest = String(text.dropLast())
        return rest.contains { ".!?".contains($0) } ? text : rest
    }
}

/// Kopf in seiner eigenen Höhe, darunter die Kombi über den ganzen Rest der Seite. Reicht der Rest nicht, wird die Seite länger und rollt.
struct HeadOverStage: Layout {
    let page: CGFloat
    let least: CGFloat

    static func stage(page: CGFloat, head: CGFloat, least: CGFloat) -> CGFloat { max(page - head, least) }

    private func head(_ width: CGFloat, _ subviews: Subviews) -> CGFloat {
        subviews.first?.sizeThatFits(ProposedViewSize(width: width, height: nil)).height ?? 0
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width: CGFloat = proposal.width ?? 320
        let top: CGFloat = head(width, subviews)
        return CGSize(width: width, height: top + Self.stage(page: page, head: top, least: least))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let top: CGFloat = head(bounds.width, subviews)
        subviews[0].place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(width: bounds.width, height: top))
        let rest = ProposedViewSize(width: bounds.width, height: max(bounds.height - top, 0))
        subviews[1].place(at: CGPoint(x: bounds.minX, y: bounds.minY + top), anchor: .topLeading, proposal: rest)
    }
}

// MARK: - Namen messen

/// Was neben einem Teil steht.
struct StageName: Equatable {
    let kind: GarmentCategory
    let name: String
    /// Statt „Tauschen“, wenn es das einzige seiner Art ist.
    var only: String?
    /// „bitte ansehen“ bei unsicher erkannten Teilen.
    var check: String?

    /// Der Bindestrich trennt nicht: „T-Shirt“ bleibt ein Wort.
    static func whole(_ text: String) -> String { text.replacingOccurrences(of: "-", with: "\u{2011}") }
}

extension StageName {
    init(_ garment: Garment, owned: [GarmentCategory: Int]) {
        let isOnly: Bool = (owned[garment.category] ?? 0) <= 1
        self.init(kind: garment.category, name: garment.name,
                  only: isOnly ? OnlyOne.text(garment.category) : nil,
                  check: garment.needsCheck ? T("unsure.badge") : nil)
    }
}

/// Schrift und Breite der Namen einer Kombi: so groß, wie das längste Wort es zulässt.
struct NameFit {
    let name: UIFont
    let small: UIFont
    /// So breit muss die Spalte mindestens sein, damit kein Wort bricht.
    let column: CGFloat
    let isCompact: Bool

    static let margin: CGFloat = 1.06

    init(_ items: [StageName], swap: String, width: CGFloat, typeSize: DynamicTypeSize) {
        isCompact = items.count > 3
        let most: CGFloat = width * 0.36
        let styles: [UIFont.TextStyle] = isCompact ? [.subheadline, .footnote] : [.body, .subheadline, .footnote]
        let side: UIFont.TextStyle = isCompact ? .footnote : .subheadline
        let names: [String] = items.map(\.name)
        var notes: [String] = items.compactMap(\.only) + items.compactMap(\.check)
        if notes.isEmpty { notes = [""] }

        var big: UIFont = Self.font(styles[0], .semibold, typeSize)
        var need: CGFloat = 0
        for style in styles {
            big = Self.font(style, .semibold, typeSize)
            need = Self.widest(names, big) * Self.margin
            if need <= most { break }
        }
        if need > most {
            big = .systemFont(ofSize: big.pointSize * most / need, weight: .semibold)
            need = most
        }
        var quiet: UIFont = Self.font(side, .regular, typeSize)
        let swapWide: CGFloat = Self.widest([swap], quiet) + Self.iconRoom(quiet)
        let quietNeed: CGFloat = max(swapWide, Self.widest(notes, quiet)) * Self.margin
        if quietNeed > most { quiet = .systemFont(ofSize: quiet.pointSize * most / quietNeed) }
        name = big
        small = quiet
        column = max(need, min(quietNeed, most), 92)
    }

    /// Platz für das Zeichen vor „Tauschen“ samt Abstand.
    static func iconRoom(_ font: UIFont) -> CGFloat { font.pointSize * 1.2 + 5 }

    static func font(_ style: UIFont.TextStyle, _ weight: UIFont.Weight, _ typeSize: DynamicTypeSize) -> UIFont {
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(typeSize))
        let points: CGFloat = UIFont.preferredFont(forTextStyle: style, compatibleWith: traits).pointSize
        return .systemFont(ofSize: points, weight: weight)
    }

    /// Breite des längsten Wortes.
    static func widest(_ texts: [String], _ font: UIFont) -> CGFloat {
        let words: [String] = texts.flatMap { StageName.whole($0).split(separator: " ").map(String.init) }
        return words.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
    }

    static func high(_ text: String, _ font: UIFont, width: CGFloat) -> CGFloat {
        let room = CGSize(width: width, height: .greatestFiniteMagnitude)
        let box: CGRect = (StageName.whole(text) as NSString)
            .boundingRect(with: room, options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: [.font: font], context: nil)
        return box.height.rounded(.up) + 1
    }

    /// Höhe der Zeile „Tauschen“.
    var swapRow: CGFloat { max(small.lineHeight + 8, isCompact ? 24 : 32) }

    /// Höhe des Bildes neben Tasche und Zubehör.
    var picture: CGFloat { isCompact ? 40 : 64 }
    static let pictureGap: CGFloat = 6

    /// Höhe eines Namens mit allem, was dazugehört, in einer Spalte von `width`.
    func height(_ item: StageName, width: CGFloat) -> CGFloat {
        var sum: CGFloat = Self.high(item.name, name, width: width)
        if let check = item.check { sum += Self.high(check, small, width: width) }
        if let only = item.only { sum += Self.high(only, small, width: width) } else { sum += swapRow }
        sum = max(sum, 44)
        return StagePlan.isBeside(item.kind) ? sum + picture + Self.pictureGap : sum
    }

    /// Luft zwischen zwei Namen.
    var gap: CGFloat { isCompact ? 4 : 10 }

    /// So hoch muss die Fläche mindestens sein, damit alle Namen untereinander passen.
    func least(_ items: [StageName]) -> CGFloat {
        let blocks: CGFloat = items.reduce(0) { $0 + height($1, width: column) }
        return blocks + gap * CGFloat(max(items.count - 1, 0))
    }
}

// MARK: - Plan

/// Wo Figur, Namen, Faden und Nadel liegen. Die Teile selbst liegen wie überall (`StagePlan.frame`, Figur von 207 × 612).
struct CalmPlan {
    static let left: CGFloat = 28
    /// Zwischen Figur und Namen; der Faden schwingt dort hinein.
    static let gap: CGFloat = 27
    static let right: CGFloat = 20
    /// Kleiner wird die Fläche der Kombi nie; darunter rollt die Seite.
    static let least: CGFloat = 320

    let kinds: [GarmentCategory]
    let hem: CGFloat
    let scale: CGFloat
    let x: CGFloat
    let labelX: CGFloat
    let labelWidth: CGFloat
    let heights: [CGFloat]
    let tops: [CGFloat]
    /// Steil zwischen Figur und Namen, wenn unter den Namen kein Platz für die liegende Nadel ist.
    let isAside: Bool
    /// Öhr der Nadel in Maßen der Figur.
    let eye: CGPoint
    /// Länge der Nadel in Punkten der Fläche.
    let length: CGFloat

    var angle: Double { Self.angle(isAside) }
    static func angle(_ aside: Bool) -> Double { aside ? -50 : -10 }

    static func tall(_ kinds: [GarmentCategory], hem: CGFloat) -> CGFloat { hem + (kinds.contains(.shoes) ? 100 : 6) }

    init(_ items: [StageName], hem: CGFloat, size: CGSize, fit: NameFit) {
        let kinds: [GarmentCategory] = items.map(\.kind)
        let hasShoes: Bool = kinds.contains(.shoes)
        let byHeight: CGFloat = (size.height - 6) / Self.tall(kinds, hem: hem)
        let byWidth: CGFloat = (size.width - Self.left - Self.gap - Self.right - fit.column) / StagePlan.size.width
        let scale: CGFloat = max(min(byHeight, byWidth), 0.3)
        let wide: CGFloat = StagePlan.size.width * scale
        // Bleibt neben kleiner Figur viel frei, rückt sie ein wenig zur Mitte.
        let spare: CGFloat = size.width - Self.left - wide - Self.gap - Self.right - fit.column
        let x: CGFloat = Self.left + min(max(spare, 0) / 3, 14)
        let labelX: CGFloat = x + wide + Self.gap
        let labelWidth: CGFloat = max(size.width - labelX - Self.right, 60)
        let heights: [CGFloat] = items.map { fit.height($0, width: labelWidth) }
        let sum: CGFloat = heights.reduce(0, +) + fit.gap * CGFloat(max(items.count - 1, 0))

        let lying = CGPoint(x: 225, y: hasShoes ? hem + 74 : hem - 28)
        let needleTop: CGFloat = (lying.y - 18) * scale - 8
        let isAside: Bool = fit.isCompact || sum > needleTop
        let limit: CGFloat = isAside ? size.height : min(needleTop, size.height)

        self.kinds = kinds
        self.hem = hem
        self.scale = scale
        self.x = x
        self.labelX = labelX
        self.labelWidth = labelWidth
        self.heights = heights
        self.isAside = isAside
        tops = Self.places(kinds, hem: hem, scale: scale, heights: heights, gap: fit.gap, limit: limit)
        if isAside {
            let eye = CGPoint(x: 180, y: hasShoes ? hem + 76 : hem - 14)
            let turn = CGFloat(Self.angle(true) * Double.pi / 180)
            let room: CGFloat = wide + Self.gap - 8 - eye.x * scale
            self.eye = eye
            // Der Rahmen der Nadel ist drei Punkte länger als sie selbst.
            length = min(104 * scale, room / cos(turn) - 3)
        } else {
            eye = lying
            // Die Spitze bleibt auch auf breiter Figur im Bild.
            let turn = CGFloat(Self.angle(false) * Double.pi / 180)
            let room: CGFloat = size.width - x - lying.x * scale - 6
            length = min(104 * scale, room / cos(turn) - 3)
        }
    }

    /// Jeder Name auf Höhe seines Teils, in fester Reihenfolge, alle über `limit`.
    private static func places(_ kinds: [GarmentCategory], hem: CGFloat, scale: CGFloat, heights: [CGFloat],
                               gap: CGFloat, limit: CGFloat) -> [CGFloat] {
        var tops: [CGFloat] = []
        var free: CGFloat = 0
        for (index, kind) in kinds.enumerated() {
            let top: CGFloat = max(wanted(kind, hem: hem) * scale, free)
            tops.append(top)
            free = top + heights[index] + gap
        }
        var end: CGFloat = limit
        for index in tops.indices.reversed() {
            tops[index] = min(tops[index], end - heights[index])
            end = tops[index] - gap
        }
        // Reicht die Höhe nicht, beginnen sie oben und laufen nach unten hinaus, statt übereinander zu liegen.
        guard let first = tops.first, first < 0 else { return tops }
        var next: CGFloat = 0
        for index in tops.indices {
            tops[index] = max(tops[index], next)
            next = tops[index] + heights[index] + gap
        }
        return tops
    }

    private static func wanted(_ kind: GarmentCategory, hem: CGFloat) -> CGFloat {
        switch kind {
        case .outerwear: return 0
        case .top: return 62
        case .dress: return 110
        case .bottom: return min(306, hem - 130)
        case .shoes: return hem + 4
        case .bag: return 300
        case .accessory: return 420
        }
    }

    /// Vom Rand der Seite ins Oberteil, an der Hüfte heraus und in die Hose. Mit Schuhen führt ein zweiter Bogen zum Saum.
    var arcs: Path {
        let edge: CGFloat = -(x + 12) / scale
        let isDress: Bool = kinds.contains(.dress)
        var path = Path()
        path.move(to: CGPoint(x: edge, y: 126))
        path.addCurve(to: CGPoint(x: isDress ? 64 : 44, y: 118), control1: CGPoint(x: max(edge + 8, -4), y: 98), control2: CGPoint(x: 16, y: 104))
        path.move(to: isDress ? CGPoint(x: 147, y: 206) : CGPoint(x: 154, y: 200))
        path.addCurve(to: CGPoint(x: 147, y: 276), control1: CGPoint(x: 226, y: 190), control2: CGPoint(x: 232, y: 284))
        guard kinds.contains(.shoes) else { return path }
        if isDress {
            path.move(to: CGPoint(x: 160, y: 333))
            path.addCurve(to: CGPoint(x: 150, y: 412), control1: CGPoint(x: 232, y: 326), control2: CGPoint(x: 240, y: 396))
        } else {
            let from: CGFloat = 205 + (hem - 205) * 0.43
            let to: CGFloat = hem - 34
            path.move(to: CGPoint(x: 150, y: from))
            path.addCurve(to: CGPoint(x: 140, y: to), control1: CGPoint(x: 236, y: from), control2: CGPoint(x: 247, y: from + (to - from) * 0.72))
        }
        return path
    }

    /// Aus den Schuhen oder dem Bein bis ins Öhr der Nadel.
    var tail: Path {
        let hasShoes: Bool = kinds.contains(.shoes)
        let start = hasShoes ? CGPoint(x: 140, y: hem + 44) : CGPoint(x: 145, y: 205 + (hem - 205) * 0.65)
        let first = CGPoint(x: start.x + (hasShoes ? 18 : 26), y: start.y + (hasShoes ? 42 : 32))
        var path = Path()
        path.move(to: start)
        path.addCurve(to: eye, control1: first, control2: Needle.before(eye, angle: angle, by: isAside ? 24 : 40))
        return path
    }
}

// MARK: - Ansicht

/// Die Kombi groß wie angezogen, durch sie der Faden, rechts die Namen mit „Tauschen“.
struct CalmStage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let pieces: [Garment]
    let owned: [GarmentCategory: Int]
    /// Nur die sichtbare Seite näht.
    let active: Bool
    let onTap: (Garment) -> Void
    @State private var drawn: CGFloat = 1

    static func shown(_ pieces: [Garment]) -> [Garment] {
        Array(BodyOrder.sorted(pieces) { $0.category }.prefix(StagePlan.maxPieces))
    }

    /// Höhe, unter der die Namen dieser Kombi nicht mehr alle Platz hätten.
    static func least(_ pieces: [Garment], owned: [GarmentCategory: Int], width: CGFloat, typeSize: DynamicTypeSize) -> CGFloat {
        let items: [StageName] = shown(pieces).map { StageName($0, owned: owned) }
        let fit = NameFit(items, swap: T("today.swap"), width: width, typeSize: typeSize)
        return max(fit.least(items), CalmPlan.least)
    }

    var body: some View {
        let items: [Garment] = Self.shown(pieces)
        let ids: [UUID] = items.map(\.uid)
        GeometryReader { geo in
            let names: [StageName] = items.map { StageName($0, owned: owned) }
            let fit = NameFit(names, swap: T("today.swap"), width: geo.size.width, typeSize: typeSize)
            let worn: [FigurePiece] = items.filter { $0.category == .bottom || $0.category == .dress }.map { FigurePiece($0) }
            let plan = CalmPlan(names, hem: StagePlan.hemLine(of: worn), size: geo.size, fit: fit)
            ZStack(alignment: .topLeading) {
                Color.clear
                figures(items, plan: plan)
                Twine(line: ThreadPath(line: plan.arcs.fitted(plan.scale, x: plan.x)), width: 3.4, drawn: drawn, ends: .both).zIndex(19)
                Twine(line: ThreadPath(line: plan.tail.fitted(plan.scale, x: plan.x)), width: 3.4, drawn: drawn, ends: .start).zIndex(20)
                Needle(x: plan.x + plan.eye.x * plan.scale, y: plan.eye.y * plan.scale, angle: plan.angle, length: plan.length).zIndex(20)
                ForEach(Array(items.enumerated()), id: \.element.uid) { index, garment in
                    CalmName(garment: garment, item: names[index], fit: fit) { onTap(garment) }
                        .frame(width: plan.labelWidth, alignment: .leading)
                        .offset(x: plan.labelX, y: plan.tops[index])
                        .zIndex(30)
                }
            }
            .animation(reduceMotion ? nil : .snappy(duration: 0.3), value: ids)
        }
        .onChange(of: ids) { _, _ in sew() }
        .onChange(of: active) { _, now in if now { sew() } }
    }

    private func figures(_ items: [Garment], plan: CalmPlan) -> some View {
        ForEach(items, id: \.uid) { garment in
            if let place = StagePlan.frame(garment.category, among: plan.kinds, hem: plan.hem) {
                let isDrawn: Bool = garment.photo == nil
                let lift: CGFloat = garment.category == .shoes ? StagePlan.shoeLift(plan.kinds, hem: plan.hem, drawn: isDrawn) : 0
                // Zwei Oberteile: leicht versetzt, damit beide Lagen zu sehen sind.
                let moved: CGRect = place.offsetBy(dx: OutfitStage.layerShift(garment, among: items), dy: -lift)
                figure(garment, frame: moved.scaled(plan.scale), x: plan.x, opens: StagePlan.opens(plan.kinds))
                    .zIndex(Double(1 + StagePlan.layer(garment.category, drawn: isDrawn)))
            }
        }
    }

    private func figure(_ garment: Garment, frame: CGRect, x: CGFloat, opens: Bool) -> some View {
        Button { onTap(garment) } label: {
            GarmentPiece(garment: garment, open: opens)
                .frame(width: frame.width, height: frame.height, alignment: StagePlan.anchor(garment.category))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Der offene Mantel liegt über allem; Tippen trifft das Teil darunter, getauscht wird er an seinem Namen.
        .allowsHitTesting(garment.category != .outerwear || garment.photo != nil)
        .offset(x: x + frame.minX, y: frame.minY)
        .transition(.opacity)
        // Der Name rechts trägt dieselbe Handlung, darum liest VoiceOver das Bild nicht noch einmal vor.
        .accessibilityHidden(true)
    }

    /// Der Faden wird neu gezogen.
    private func sew() {
        guard !reduceMotion else { return }
        drawn = 0
        withAnimation(.easeInOut(duration: 0.3)) { drawn = 1 }
    }
}

/// Name eines Teils; Name und „Tauschen“ sind eine gemeinsame Taste.
struct CalmName: View {
    let garment: Garment
    let item: StageName
    let fit: NameFit
    let onSwap: () -> Void

    var body: some View {
        if item.only == nil {
            Button(action: onSwap) { content }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spoken + ", " + T("today.swap"))
                .accessibilityHint(T("today.swap.hint"))
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { onSwap() }
        } else {
            content.accessibilityElement(children: .combine)
        }
    }

    private var spoken: String { [item.name, item.check].compactMap { $0 }.joined(separator: ", ") }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            if StagePlan.isBeside(item.kind) {
                GarmentPiece(garment: garment).frame(maxWidth: 90, alignment: .leading).frame(height: fit.picture)
                    .padding(.bottom, NameFit.pictureGap)
            }
            Text(StageName.whole(item.name)).font(Font(fit.name)).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let check = item.check {
                Text(check).font(Font(fit.small)).foregroundStyle(Tone.warn).fixedSize(horizontal: false, vertical: true)
            }
            if let only = item.only {
                Text(only).font(Font(fit.small)).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
            } else {
                SwapWord(font: Font(fit.small), icon: Font.system(size: fit.small.pointSize * 0.87, weight: .medium))
                    .frame(height: fit.swapRow)
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
        .contentShape(Rectangle())
    }
}

/// Zeichen und Wort, ohne Kapsel.
struct SwapWord: View {
    let font: Font
    let icon: Font

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "arrow.up.arrow.down").font(icon).accessibilityHidden(true)
            Text(T("today.swap")).font(font).lineLimit(1).minimumScaleFactor(0.8)
        }
        .foregroundStyle(Tone.muted)
    }
}
