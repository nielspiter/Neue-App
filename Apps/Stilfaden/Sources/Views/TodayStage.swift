import PhotoCore
import SwiftUI
import UIKit

// „Heute“ in der neuen Gestaltung: eine Aussage, darunter die Kombi groß, direkt daneben Name und „Tauschen“. Kein Faden über der Kleidung:
// Genäht wird erst, was getragen ist (`WornView`).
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
        let swapWide: CGFloat = Self.widest([swap], quiet) + Self.iconRoom(quiet) + 2 * Self.pad(quiet)
        let quietNeed: CGFloat = max(swapWide, Self.widest(notes, quiet)) * Self.margin
        if quietNeed > most { quiet = .systemFont(ofSize: quiet.pointSize * most / quietNeed) }
        name = big
        small = quiet
        column = max(need, min(quietNeed, most), 92)
    }

    /// Platz für das Zeichen vor „Tauschen“ samt Abstand.
    static func iconRoom(_ font: UIFont) -> CGFloat { font.pointSize * 1.2 + 5 }

    /// Luft links und rechts in der Kapsel; wächst und schrumpft mit der Schrift.
    static func pad(_ font: UIFont) -> CGFloat { font.pointSize * 0.8 }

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

    /// Höhe der Kapsel „Tauschen“. Zu treffen ist die ganze Fläche samt Name.
    var capsule: CGFloat { max(small.lineHeight + (isCompact ? 8 : 14), isCompact ? 28 : 36) }
    /// Zwischen Name und Kapsel.
    var capsuleGap: CGFloat { isCompact ? 2 : 6 }
    var swapRow: CGFloat { capsule + capsuleGap }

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
    var gap: CGFloat { isCompact ? 6 : 12 }

    /// So hoch muss die Fläche mindestens sein, damit alle Namen untereinander passen.
    func least(_ items: [StageName]) -> CGFloat {
        let blocks: CGFloat = items.reduce(0) { $0 + height($1, width: column) }
        return blocks + gap * CGFloat(max(items.count - 1, 0))
    }
}

// MARK: - Plan

/// Wo Figur und Namen liegen. Die Teile selbst liegen wie überall (`StagePlan.frame`, Figur von 207 × 612).
struct CalmPlan {
    static let left: CGFloat = 20
    /// Zwischen einem Teil und seinem Namen.
    static let gap: CGFloat = 14
    static let right: CGFloat = 16
    /// Kleiner wird die Fläche der Kombi nie; darunter rollt die Seite.
    static let least: CGFloat = 320

    let kinds: [GarmentCategory]
    let hem: CGFloat
    let scale: CGFloat
    let x: CGFloat
    /// Linke Kante je Name. Neben der schmaleren Hose rückt er heran.
    let labelXs: [CGFloat]
    let labelWidth: CGFloat
    let heights: [CGFloat]
    let tops: [CGFloat]

    static func tall(_ kinds: [GarmentCategory], hem: CGFloat) -> CGFloat { hem + (kinds.contains(.shoes) ? 100 : 2) }

    /// Rechte Kante der Hose in Maßen der Figur; `aspect` ist Breite durch Höhe des Bildes.
    static func bottomEdge(aspect: CGFloat) -> CGFloat {
        guard aspect > 0, let frame = StagePlan.frame(.bottom, among: [.bottom]) else { return StagePlan.size.width }
        return frame.midX + min(frame.width, frame.height * aspect) / 2
    }

    /// `bottomEdge`: rechte Kante der Hose, wenn eine dabei ist.
    init(_ items: [StageName], hem: CGFloat, size: CGSize, fit: NameFit, bottomEdge: CGFloat? = nil) {
        let kinds: [GarmentCategory] = items.map(\.kind)
        let byHeight: CGFloat = (size.height - 2) / Self.tall(kinds, hem: hem)
        let room: CGFloat = size.width - Self.left - Self.gap - Self.right - fit.column
        // Mantel und zwei Lagen Oberteile ragen links und rechts gleich weit über die Figur hinaus.
        let over: CGFloat = kinds.filter { $0 == .top }.count > 1 ? 24 : kinds.contains(.outerwear) ? 8 : 0
        let span: CGFloat = StagePlan.size.width + 2 * over
        let scale: CGFloat = max(min(byHeight, room / span), 0.3)
        let wide: CGFloat = span * scale
        // Was frei bleibt, schiebt die Figur zur Mitte, so weit die Namen es zulassen, nie darüber hinaus.
        let spare: CGFloat = max(room - wide, 0)
        let middle: CGFloat = (size.width - wide) / 2
        let start: CGFloat = max(min(Self.left + spare, middle), Self.left)
        let x: CGFloat = start + over * scale
        let labelX: CGFloat = start + wide + Self.gap
        let labelWidth: CGFloat = max(size.width - labelX - Self.right, 60)
        let heights: [CGFloat] = items.map { fit.height($0, width: labelWidth) }
        let tops: [CGFloat] = Self.places(kinds, hem: hem, scale: scale, heights: heights, gap: fit.gap, limit: size.height)

        self.kinds = kinds
        self.hem = hem
        self.scale = scale
        self.x = x
        self.labelWidth = labelWidth
        self.heights = heights
        self.tops = tops
        let low: CGFloat = x + Self.lowEdge(kinds, bottomEdge: bottomEdge) * scale + Self.gap
        let isClear: Bool = !fit.isCompact && Self.isClear(kinds, tops: tops, hem: hem, scale: scale)
        labelXs = kinds.map { isClear && Self.isLow($0) ? min(low, labelX) : labelX }
    }

    private static func isLow(_ kind: GarmentCategory) -> Bool { kind == .bottom || kind == .shoes }

    /// Rechte Kante von Hose und Schuhen zusammen: Ihre Namen stehen in einer Flucht.
    private static func lowEdge(_ kinds: [GarmentCategory], bottomEdge: CGFloat?) -> CGFloat {
        let shoes: CGFloat = kinds.contains(.shoes) ? StagePlan.frame(.shoes, among: kinds)?.maxX ?? 0 : 0
        let bottom: CGFloat = kinds.contains(.bottom) ? bottomEdge ?? StagePlan.size.width : 0
        return max(shoes, bottom)
    }

    /// Die Namen von Hose und Schuhen dürfen nur heranrücken, wenn neben ihnen kein Ärmel, Mantel oder Kleid mehr liegt.
    private static func isClear(_ kinds: [GarmentCategory], tops: [CGFloat], hem: CGFloat, scale: CGFloat) -> Bool {
        guard !kinds.contains(where: { StagePlan.isBeside($0) }) else { return false }
        var end: CGFloat = 0
        for kind in kinds where !isLow(kind) {
            let low: CGFloat = kind == .dress ? hem : StagePlan.frame(kind, among: kinds)?.maxY ?? 0
            end = max(end, low * scale)
        }
        return zip(kinds, tops).allSatisfy { !isLow($0.0) || $0.1 >= end }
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
}

// MARK: - Ansicht

/// Die Kombi groß wie angezogen, rechts an jedem Teil sein Name mit „Tauschen“.
struct CalmStage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let pieces: [Garment]
    let owned: [GarmentCategory: Int]
    let onTap: (Garment) -> Void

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
            let edge: CGFloat? = worn.first(where: { $0.category == .bottom }).map { CalmPlan.bottomEdge(aspect: $0.aspect) }
            let plan = CalmPlan(names, hem: StagePlan.hemLine(of: worn), size: geo.size, fit: fit, bottomEdge: edge)
            ZStack(alignment: .topLeading) {
                Color.clear
                figures(items, plan: plan)
                ForEach(Array(items.enumerated()), id: \.element.uid) { index, garment in
                    CalmName(garment: garment, item: names[index], fit: fit) { onTap(garment) }
                        .frame(width: plan.labelWidth, alignment: .leading)
                        .offset(x: plan.labelXs[index], y: plan.tops[index])
                        .zIndex(30)
                }
            }
            .animation(reduceMotion ? nil : .snappy(duration: 0.3), value: ids)
        }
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
                    .padding(.horizontal, NameFit.pad(fit.small))
                    .frame(height: fit.capsule)
                    .background(Tone.soft, in: Capsule())
                    .padding(.top, fit.capsuleGap)
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
        .contentShape(Rectangle())
    }
}

/// Zeichen und Wort; die Kapsel darum gibt die Ansicht dazu.
struct SwapWord: View {
    let font: Font
    let icon: Font

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "arrow.up.arrow.down").font(icon).accessibilityHidden(true)
            Text(T("today.swap")).font(font).lineLimit(1).minimumScaleFactor(0.8)
        }
        .foregroundStyle(Tone.ink)
    }
}
