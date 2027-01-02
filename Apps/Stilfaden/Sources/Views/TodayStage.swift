import PhotoCore
import SwiftUI
import UIKit

// „Heute“ in der neuen Gestaltung: eine Aussage, darunter die Kombi groß, rechts an einer Kante auf Höhe jedes Teils
// Name und „Tauschen“, mit einem feinen Strich bis zum Rand des Teils. Ist die Kombi getragen, steht dort statt „Tauschen“, wie oft das Teil schon dran war. Kein Faden über der Kleidung:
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

/// Erledigt: großer Haken vor „Heute getragen“, darunter eine kurze Bestätigung.
struct DoneHeadline: View {
    let text: String
    let note: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(.largeTitle, weight: .regular))
                .foregroundStyle(Tone.onInk, Tone.ink)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Headline(text: text)
                Text(note).font(.subheadline).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .combine)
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
    /// Statt „Tauschen“: wenn es das einzige seiner Art ist, oder „5-mal getragen“, wenn die Kombi heute schon getragen ist.
    var only: String?
    /// „bitte ansehen“ bei unsicher erkannten Teilen.
    var check: String?

    /// Der Bindestrich trennt nicht: „T-Shirt“ bleibt ein Wort.
    static func whole(_ text: String) -> String { text.replacingOccurrences(of: "-", with: "\u{2011}") }
}

extension StageName {
    init(_ garment: Garment, owned: [GarmentCategory: Int], isWorn: Bool = false) {
        let isOnly: Bool = (owned[garment.category] ?? 0) <= 1
        self.init(kind: garment.category, name: garment.name,
                  only: isWorn ? T("worn.times", garment.wearCount) : isOnly ? OnlyOne.text(garment.category) : nil,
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

    /// `slot`: Beschriftung des freien Platzes für Schuhe, falls er gezeigt wird.
    init(_ items: [StageName], swap: String, slot: String? = nil, width: CGFloat, typeSize: DynamicTypeSize) {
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
        let swapWide: CGFloat = Self.widest([swap] + [slot].compactMap { $0 }, quiet) + Self.iconRoom(quiet) + 2 * Self.pad(quiet)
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

    /// Höhe des freien Platzes „Schuhe dazu“ samt Rand; nie kleiner als eine Fingerkuppe.
    func slotHeight(_ text: String, width: CGFloat) -> CGFloat {
        let room: CGFloat = width - Self.iconRoom(small) - 2 * Self.pad(small)
        return max(Self.high(text, small, width: max(room, 1)) + 14, 44)
    }

    /// So hoch muss die Fläche mindestens sein, damit alle Namen untereinander passen.
    func least(_ items: [StageName], slot: String? = nil) -> CGFloat {
        let blocks: CGFloat = items.reduce(0) { $0 + height($1, width: column) }
        let free: CGFloat = slot.map { slotHeight($0, width: column) + gap } ?? 0
        return blocks + gap * CGFloat(max(items.count - 1, 0)) + free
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
    /// Linke Kante aller Namen.
    let labelX: CGFloat
    let labelWidth: CGFloat
    let heights: [CGFloat]
    let tops: [CGFloat]
    /// Freier Platz für Schuhe am unteren Ende der Figur; `nil`, wenn keiner gezeigt wird.
    let slot: CGRect?

    static func tall(_ kinds: [GarmentCategory], hem: CGFloat) -> CGFloat { hem + (kinds.contains(.shoes) ? 100 : 2) }

    init(_ items: [StageName], hem: CGFloat, size: CGSize, fit: NameFit, slot text: String? = nil) {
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
        let figure: CGFloat = min(Self.tall(kinds, hem: hem) * scale, size.height)
        var limit: CGFloat = size.height
        var slot: CGRect?
        if let text {
            let high: CGFloat = fit.slotHeight(text, width: labelWidth)
            slot = CGRect(x: labelX, y: max(figure - high, 0), width: labelWidth, height: high)
            limit = max(figure - high, 0) - fit.gap
        }
        let tops: [CGFloat] = Self.places(kinds, hem: hem, scale: scale, heights: heights, gap: fit.gap, limit: limit)
        // Brauchen die Namen mehr Platz, rückt der freie Platz unter den letzten.
        if let place = slot, let last = tops.last, let high = heights.last {
            slot = place.offsetBy(dx: 0, dy: max(last + high + fit.gap - place.minY, 0))
        }

        self.kinds = kinds
        self.hem = hem
        self.scale = scale
        self.x = x
        self.labelX = labelX
        self.labelWidth = labelWidth
        self.heights = heights
        self.tops = tops
        self.slot = slot
    }

    /// Jeder Name steht mittig neben dem sichtbaren Stück seines Teils, in fester Reihenfolge, keiner über einem anderen, alle über `limit`.
    private static func places(_ kinds: [GarmentCategory], hem: CGFloat, scale: CGFloat, heights: [CGFloat],
                               gap: CGFloat, limit: CGFloat) -> [CGFloat] {
        var tops: [CGFloat] = []
        var free: CGFloat = 0
        for index in kinds.indices {
            let top: CGFloat = max(middle(index, of: kinds, hem: hem) * scale - heights[index] / 2, free)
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

    /// Mitte dessen, was von einem Teil zu sehen ist, im Maß der Figur (207 × 612).
    static func middle(_ index: Int, of kinds: [GarmentCategory], hem: CGFloat) -> CGFloat {
        let hasCoat: Bool = kinds.contains(.outerwear)
        switch kinds[index] {
        case .outerwear: return 60
        case .top:
            if hasCoat { return 160 }
            guard kinds.filter({ $0 == .top }).count > 1 else { return 117 }
            return index == kinds.firstIndex(of: .top) ? 75 : 165
        case .dress: return hasCoat ? hem * 0.6 : hem * 0.45
        // Oben verdeckt das Oberteil den Bund.
        case .bottom: return (234 + hem) / 2
        case .shoes: return hem + 40
        case .bag: return 340
        case .accessory: return 460
        }
    }

    /// Feiner Strich vom Namen zu seinem Teil. Er beginnt hinter dem Teil, darum endet er sichtbar genau an dessen Rand. `nil` bei Tasche und
    /// Zubehör (ihr Bild steht beim Namen) und bei Lagen, deren Rand von einem anderen Teil verdeckt ist.
    func tie(_ index: Int, nameLine: CGFloat) -> (from: CGPoint, to: CGPoint)? {
        let kind: GarmentCategory = kinds[index]
        let isCovered: Bool = kinds.contains(.outerwear) && (kind == .top || kind == .dress)
        let isDouble: Bool = kinds.filter { $0 == kind }.count > 1
        guard !isCovered, !isDouble, let frame = StagePlan.frame(kind, among: kinds, hem: hem) else { return nil }
        let high: CGFloat = kind == .bottom ? 245 : kind == .shoes ? frame.minY + 8 : frame.minY + 24
        let low: CGFloat = kind == .bottom || kind == .dress ? hem - 24 : kind == .shoes ? frame.minY + 44 : frame.maxY - 24
        let y: CGFloat = tops[index] + nameLine / 2
        let end: CGFloat = min(max(y, high * scale), max(low, high) * scale)
        let start = CGPoint(x: x + (frame.minX + frame.width * 0.7) * scale, y: end)
        return (start, CGPoint(x: labelX - 5, y: y))
    }
}

// MARK: - Ansicht

/// Die Kombi groß wie angezogen, rechts an jedem Teil sein Name mit „Tauschen“.
struct CalmStage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let pieces: [Garment]
    let owned: [GarmentCategory: Int]
    /// Heute schon getragen: nichts mehr zu tauschen.
    var isWorn = false
    /// Der Kombi fehlen Schuhe: ein leiser freier Platz unten neben der Figur.
    var onShoes: (() -> Void)?
    let onTap: (Garment) -> Void

    /// „Schuhe dazu“, solange keine dabei sind und die Kombi nicht schon getragen ist.
    static func slot(_ pieces: [Garment], isWorn: Bool) -> String? {
        let hasShoes: Bool = pieces.contains { $0.category == .shoes }
        return hasShoes || isWorn || pieces.isEmpty ? nil : T("today.add.shoes")
    }

    static func shown(_ pieces: [Garment]) -> [Garment] {
        Array(BodyOrder.sorted(pieces) { $0.category }.prefix(StagePlan.maxPieces))
    }

    /// Höhe, unter der die Namen dieser Kombi nicht mehr alle Platz hätten.
    static func least(_ pieces: [Garment], owned: [GarmentCategory: Int], width: CGFloat, typeSize: DynamicTypeSize) -> CGFloat {
        let items: [StageName] = shown(pieces).map { StageName($0, owned: owned) }
        let free: String? = slot(pieces, isWorn: false)
        let fit = NameFit(items, swap: T("today.swap"), slot: free, width: width, typeSize: typeSize)
        return max(fit.least(items, slot: free), CalmPlan.least)
    }

    var body: some View {
        let items: [Garment] = Self.shown(pieces)
        let ids: [UUID] = items.map(\.uid)
        GeometryReader { geo in
            let names: [StageName] = items.map { StageName($0, owned: owned, isWorn: isWorn) }
            let free: String? = onShoes == nil ? nil : Self.slot(pieces, isWorn: isWorn)
            let fit = NameFit(names, swap: T("today.swap"), slot: free, width: geo.size.width, typeSize: typeSize)
            let worn: [FigurePiece] = items.filter { $0.category == .bottom || $0.category == .dress }.map { FigurePiece($0) }
            let plan = CalmPlan(names, hem: StagePlan.hemLine(of: worn), size: geo.size, fit: fit, slot: free)
            ZStack(alignment: .topLeading) {
                Color.clear
                ties(items, plan: plan, nameLine: fit.name.lineHeight).zIndex(0.5)
                figures(items, plan: plan)
                ForEach(Array(items.enumerated()), id: \.element.uid) { index, garment in
                    CalmName(garment: garment, item: names[index], fit: fit) { onTap(garment) }
                        .frame(width: plan.labelWidth, alignment: .leading)
                        .offset(x: plan.labelX, y: plan.tops[index])
                        .zIndex(30)
                }
                if let free, let place = plan.slot, let onShoes {
                    ShoeSlot(text: free, fit: fit, height: place.height, action: onShoes)
                        .frame(width: place.width, alignment: .leading)
                        .offset(x: place.minX, y: place.minY)
                        .zIndex(30)
                }
            }
            .animation(reduceMotion ? nil : .snappy(duration: 0.3), value: ids)
        }
    }

    /// Die feinen Striche liegen hinter der Kleidung.
    private func ties(_ items: [Garment], plan: CalmPlan, nameLine: CGFloat) -> some View {
        Path { path in
            for index in items.indices {
                guard let tie = plan.tie(index, nameLine: nameLine) else { continue }
                path.move(to: tie.from)
                path.addLine(to: tie.to)
            }
        }
        .stroke(Tone.muted.opacity(0.7), style: StrokeStyle(lineWidth: 1, lineCap: .round))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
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
        .allowsHitTesting(!isWorn && (garment.category != .outerwear || garment.photo != nil))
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

/// Freier Platz, wo die Schuhe ständen: gestrichelter Rand statt Fläche, damit er leiser ist als „Tauschen“.
struct ShoeSlot: View {
    let text: String
    let fit: NameFit
    let height: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: "plus").font(.system(size: fit.small.pointSize * 0.87, weight: .medium)).accessibilityHidden(true)
                Text(text).font(Font(fit.small)).multilineTextAlignment(.leading).minimumScaleFactor(0.8)
            }
            .foregroundStyle(Tone.ink)
            .padding(.horizontal, NameFit.pad(fit.small))
            .frame(height: height)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(Tone.muted, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
