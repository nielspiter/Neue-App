import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Messrahmen, das Zeichen dieser App: vier Winkel um die Karte, oben und links ein Lineal. Er trägt Angaben: Je besser die
/// Ecken, desto länger die Winkel; die blaue Marke auf dem Lineal zeigt, wie weit das Bild aus der Mitte gerückt ist
/// (nur, wenn der Nutzer nachgemessen hat).
struct MeasureFrame<Content: View>: View {
    var pad: CGFloat = 14
    var corners: Int?
    var guides: CenteringGuides?
    var highlight: InspectionPart?
    var isQuiet = false
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(pad)
            .background {
                Canvas { context, size in draw(context, size) }
                    .accessibilityHidden(true)
            }
    }

    private func draw(_ context: GraphicsContext, _ size: CGSize) {
        let line = max(pad * 0.17, 1.5)
        let inset = line / 2
        let width = size.width - 2 * pad
        let reach = pad + width * (0.05 + 0.012 * CGFloat(corners ?? 8))
        let bend = pad * 0.65
        let ink = isQuiet ? KWStyle.pocket : KWStyle.fg
        let cornerColor = highlight == .corners ? KWStyle.ac : ink
        let right = size.width - inset, bottom = size.height - inset
        let places: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [(inset, inset, 1, 1), (right, inset, -1, 1), (inset, bottom, 1, -1), (right, bottom, -1, -1)]
        for (x, y, dx, dy) in places {
            var path = Path()
            path.move(to: CGPoint(x: x, y: y + dy * reach))
            path.addLine(to: CGPoint(x: x, y: y + dy * bend))
            path.addQuadCurve(to: CGPoint(x: x + dx * bend, y: y), control: CGPoint(x: x, y: y))
            path.addLine(to: CGPoint(x: x + dx * reach, y: y))
            context.stroke(path, with: .color(cornerColor), style: StrokeStyle(lineWidth: line, lineCap: .round, lineJoin: .round))
        }
        drawRulers(context, size, width: width)
        if highlight == .edges { drawEdges(context, size, reach: reach, line: line) }
    }

    private func drawRulers(_ context: GraphicsContext, _ size: CGSize, width: CGFloat) {
        let step = width * 0.045
        var ticks = Path()
        for index in -6...6 {
            let length = index % 6 == 0 ? pad * 0.6 : pad * 0.32
            let x = size.width / 2 + CGFloat(index) * step
            let y = size.height / 2 + CGFloat(index) * step
            ticks.move(to: CGPoint(x: x, y: 1))
            ticks.addLine(to: CGPoint(x: x, y: 1 + length))
            ticks.move(to: CGPoint(x: 1, y: y))
            ticks.addLine(to: CGPoint(x: 1 + length, y: y))
        }
        context.stroke(ticks, with: .color(KWStyle.tick), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
        guard let guides else { return }
        let x = size.width / 2 + CGFloat(CenteringGuides.offset(guides.horizontal)) * 6 * step
        let y = size.height / 2 + CGFloat(CenteringGuides.offset(guides.vertical)) * 6 * step
        var marks = Path()
        marks.move(to: CGPoint(x: x, y: 1))
        marks.addLine(to: CGPoint(x: x, y: pad * 0.8))
        marks.move(to: CGPoint(x: 1, y: y))
        marks.addLine(to: CGPoint(x: pad * 0.8, y: y))
        context.stroke(marks, with: .color(KWStyle.ac), style: StrokeStyle(lineWidth: 3, lineCap: .round))
    }

    /// Kanten hervorgehoben: rechts und unten eine Linie, oben und links steht das Lineal.
    private func drawEdges(_ context: GraphicsContext, _ size: CGSize, reach: CGFloat, line: CGFloat) {
        let gap = reach + 10
        var path = Path()
        for y in [line / 2, size.height - line / 2] {
            path.move(to: CGPoint(x: gap, y: y))
            path.addLine(to: CGPoint(x: size.width - gap, y: y))
        }
        for x in [line / 2, size.width - line / 2] {
            path.move(to: CGPoint(x: x, y: gap))
            path.addLine(to: CGPoint(x: x, y: size.height - gap))
        }
        context.stroke(path, with: .color(KWStyle.ac), style: StrokeStyle(lineWidth: line, lineCap: .round))
    }
}

/// Die Karte unter der Lupe: Karte im Messrahmen, darunter die vier Prüfpunkte. Ein Tipp zeigt die Ecken, die Kanten oder den
/// Rand des eigenen Fotos ganz nah.
struct InspectionStage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Foto der Karte; `nil` = keins gespeichert.
    let image: UIImage?
    let name: String
    /// Die Karte ist sauber ausgeschnitten. Nur dann stimmen Nahansicht und Messung.
    let isCut: Bool
    let condition: CardCondition
    let guides: CenteringGuides?
    var width: CGFloat = 200
    /// Stufe und Erklärung zeigen, solange kein Punkt gewählt ist.
    var explains = false
    let onMeasure: (CenteringGuides) -> Void

    @State private var part: InspectionPart?
    @State private var showMeasure = false
    @State private var zoom: CGFloat = 1
    @State private var zoomAnchor: UnitPoint = .center

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            picture.frame(maxWidth: .infinity)
            InspectionScores(condition: condition, guides: guides, selection: part) { tapped in
                Haptics.tick()
                withAnimation(.easeOut(duration: 0.2)) { part = part == tapped ? nil : tapped }
            }
            if part != nil || explains { caption }
        }
        .foregroundStyle(KWStyle.fg)
        .sheet(isPresented: $showMeasure) {
            if let image { CenteringSheet(image: image, guides: guides ?? .start, onSave: onMeasure) }
        }
        .onAppear {
            if let shot = ScreenshotSupport.inspectionPart { part = shot }
            if ScreenshotSupport.showsMeasure { showMeasure = true }
        }
    }

    @ViewBuilder
    private var picture: some View {
        if part == .corners, isCut, let image {
            CornerLoupes(image: image)
        } else if part == .edges, isCut, let image {
            EdgeStrips(image: image)
        } else {
            let shown = typeSize.isAccessibilitySize ? min(width, 150) : width
            MeasureFrame(corners: InspectionPart.corners.score(condition), guides: guides, highlight: part) {
                CardFace(image: image, name: name, width: shown)
                    .scaleEffect(zoom, anchor: zoomAnchor)
            }
            .zIndex(1)
            .gesture(
                MagnifyGesture()
                    .onChanged { value in
                        zoomAnchor = value.startAnchor
                        zoom = min(max(value.magnification, 1), 4)
                    }
                    .onEnded { _ in withAnimation(.easeOut(duration: 0.25)) { zoom = 1 } }
            )
        }
    }

    private var caption: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let part {
                Text(T("inspect.score", part.title, part.score(condition)))
                    .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                note(hint(part))
                if part == .centering, isCut, image != nil {
                    Button { showMeasure = true } label: {
                        Text(guides == nil ? T("center.measure") : T("center.again"))
                            .font(KWStyle.body(16, weight: .semibold, relativeTo: .headline))
                            .foregroundStyle(KWStyle.ac)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            } else {
                Text(condition.title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                note(T("grade.\(condition.safeGrade).help"))
                ForEach(Array(condition.flaws.enumerated()), id: \.offset) { _, flaw in
                    Text(flaw).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.warn)
                }
                Text(T("cond.photoNote")).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func note(_ text: String) -> some View {
        Text(text).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
    }

    private func hint(_ part: InspectionPart) -> String {
        if part != .surface, !isCut { return T("inspect.notCut") }
        switch part {
        case .centering:
            guard let guides else { return T("center.none") }
            return T("center.result", CenteringGuides.text(guides.horizontal), CenteringGuides.text(guides.vertical))
        case .corners: return T("inspect.corners")
        case .edges: return T("inspect.edges")
        case .surface: return T("inspect.surface")
        }
    }
}

/// Vier Prüfpunkte nebeneinander; in sehr großer Schrift untereinander. Ohne `onTap` nur zum Ansehen.
struct InspectionScores: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let condition: CardCondition
    let guides: CenteringGuides?
    var selection: InspectionPart?
    var onTap: ((InspectionPart) -> Void)?

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 0) {
                ForEach(InspectionPart.allCases) { part in
                    button(part) {
                        ViewThatFits(in: .horizontal) {
                            HStack(alignment: .firstTextBaseline, spacing: 12) {
                                title(part).fixedSize()
                                Spacer(minLength: 0)
                                value(part).fixedSize()
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                title(part)
                                value(part)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    }
                    KWHairline()
                }
            }
        } else {
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(InspectionPart.allCases) { part in
                    button(part) {
                        VStack(spacing: 2) {
                            value(part)
                            title(part).lineLimit(1).minimumScaleFactor(0.65)
                        }
                        .padding(.horizontal, 3)
                        .padding(.bottom, 8)
                        .frame(maxWidth: .infinity, minHeight: 52, alignment: .bottom)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(selection == part ? KWStyle.ac : KWStyle.line).frame(height: 2)
                        }
                    }
                }
            }
        }
    }

    private func title(_ part: InspectionPart) -> some View {
        Text(part.title)
            .font(KWStyle.body(12, relativeTo: .caption))
            .foregroundStyle(KWStyle.mute)
    }

    private func value(_ part: InspectionPart) -> some View {
        Text(shown(part))
            .font(KWStyle.figure(20, relativeTo: .title3))
            .foregroundStyle(selection == part ? KWStyle.ac : KWStyle.fg)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }

    private func shown(_ part: InspectionPart) -> String {
        if part == .centering, let guides { return CenteringGuides.text(guides.worst) }
        return "\(part.score(condition))"
    }

    @ViewBuilder
    private func button<Label: View>(_ part: InspectionPart, @ViewBuilder label: () -> Label) -> some View {
        let spoken = part == .centering && guides != nil ? shown(part) : T("cond.score", part.score(condition))
        if let onTap {
            Button { onTap(part) } label: { label().contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityLabel(part.title)
                .accessibilityValue(spoken)
                .accessibilityAddTraits(selection == part ? .isSelected : [])
        } else {
            label()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(part.title)
                .accessibilityValue(spoken)
        }
    }
}

/// Kartenbild in Kartenform mit feiner Kante.
struct CardFace: View {
    let image: UIImage?
    let name: String
    let width: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: width * 0.05, style: .continuous)
        Group {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                CardPlaceholder(name: name, width: width)
            }
        }
        .frame(width: width, height: width / cardAspect)
        .clipShape(shape)
        .overlay { shape.strokeBorder(KWStyle.pocket, lineWidth: 0.5) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
        .accessibilityAddTraits(.isImage)
    }
}

/// Die vier Ecken des Fotos, stark vergrößert.
struct CornerLoupes: View {
    let image: UIImage

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                loupe(.topLeading, "inspect.corner.tl")
                loupe(.topTrailing, "inspect.corner.tr")
            }
            HStack(spacing: 10) {
                loupe(.bottomLeading, "inspect.corner.bl")
                loupe(.bottomTrailing, "inspect.corner.br")
            }
        }
        .frame(maxWidth: 380)
    }

    private func loupe(_ corner: Alignment, _ label: String) -> some View {
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        return Color.clear
            .aspectRatio(1.2, contentMode: .fit)
            .overlay {
                GeometryReader { proxy in
                    let zoomed = proxy.size.width * 4
                    Image(uiImage: image)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: zoomed, height: zoomed / cardAspect)
                        .frame(width: proxy.size.width, height: proxy.size.height, alignment: corner)
                }
            }
            .clipShape(shape)
            .overlay { shape.strokeBorder(KWStyle.pocket, lineWidth: 0.5) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T(label))
            .accessibilityAddTraits(.isImage)
    }
}

/// Die vier Kanten des Fotos als lange Streifen, linke und rechte liegen quer.
struct EdgeStrips: View {
    let image: UIImage

    var body: some View {
        let strips = Self.strips(image)
        VStack(alignment: .leading, spacing: 12) {
            ForEach(strips) { strip in
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("inspect.edge.\(strip.id)"))
                        .font(KWStyle.body(12, relativeTo: .caption))
                        .foregroundStyle(KWStyle.mute)
                    Image(uiImage: strip.image)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .accessibilityHidden(true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: 380)
    }

    struct Strip: Identifiable {
        let id: String
        let image: UIImage
    }

    /// Schneidet je Seite einen Streifen von 13 % der Kartenbreite aus.
    static func strips(_ image: UIImage) -> [Strip] {
        guard let source = image.cgImage else { return [] }
        let width = CGFloat(source.width), height = CGFloat(source.height)
        let depth = (width * 0.13).rounded()
        let areas: [(String, CGRect, UIImage.Orientation)] = [
            ("top", CGRect(x: 0, y: 0, width: width, height: depth), .up),
            ("bottom", CGRect(x: 0, y: height - depth, width: width, height: depth), .up),
            ("left", CGRect(x: 0, y: 0, width: depth, height: height), .right),
            ("right", CGRect(x: width - depth, y: 0, width: depth, height: height), .left)
        ]
        return areas.compactMap { name, area, orientation in
            source.cropping(to: area).map { Strip(id: name, image: UIImage(cgImage: $0, scale: 1, orientation: orientation)) }
        }
    }
}

/// Zentrierung selbst messen: vier Linien auf den inneren Rand ziehen, das Verhältnis steht sofort darunter.
struct CenteringSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage
    let onSave: (CenteringGuides) -> Void
    @State private var guides: CenteringGuides
    @State private var dragStart: Double?

    init(image: UIImage, guides: CenteringGuides, onSave: @escaping (CenteringGuides) -> Void) {
        self.image = image
        self.onSave = onSave
        _guides = State(initialValue: guides)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    board(width: 250).padding(.vertical, 26)
                    let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 16)) : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
                    layout {
                        ratio(guides.horizontal, T("center.leftRight"))
                        ratio(guides.vertical, T("center.topBottom"))
                    }
                    Text(T("center.help"))
                        .font(KWStyle.body(15, relativeTo: .subheadline))
                        .foregroundStyle(KWStyle.mute)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(KWStyle.fg)
                .padding(20)
            }
            // Beim Ziehen einer Linie soll die Seite nicht mitrollen.
            .scrollDisabled(dragStart != nil)
            .kwScreen()
            .navigationTitle(T("cond.centering"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) {
                        Haptics.success()
                        onSave(guides)
                        dismiss()
                    }
                }
            }
            .tint(KWStyle.fg)
        }
        .interactiveDismissDisabled(dragStart != nil)
    }

    private func ratio(_ share: Int, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(CenteringGuides.text(share)).font(KWStyle.number(36)).lineLimit(1).minimumScaleFactor(0.6)
            Text(label).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func board(width: CGFloat) -> some View {
        let size = CGSize(width: width, height: width / cardAspect)
        return CardFace(image: image, name: T("choose.photo"), width: width)
            .overlay {
                ZStack {
                    ForEach(CenteringGuides.Side.allCases) { side in guideLine(side, size) }
                }
                .frame(width: size.width, height: size.height)
            }
    }

    private func guideLine(_ side: CenteringGuides.Side, _ size: CGSize) -> some View {
        let vertical = side.isVertical
        let length = (vertical ? size.height : size.width) + 44
        let span = vertical ? size.width : size.height
        let near = side == .left || side == .top
        let position = near ? guides[side] * span : span - guides[side] * span
        return ZStack {
            Color.clear
            Rectangle().fill(KWStyle.ac).frame(width: vertical ? 1.5 : length, height: vertical ? length : 1.5)
            // Griff außerhalb der Karte, damit der Finger den Rand nicht verdeckt.
            Circle().fill(KWStyle.ac).frame(width: 14, height: 14)
                .offset(x: vertical ? 0 : length / 2, y: vertical ? length / 2 : 0)
        }
        .frame(width: vertical ? 30 : length + 30, height: vertical ? length + 30 : 30)
        .contentShape(Rectangle())
        .position(x: vertical ? position : size.width / 2, y: vertical ? size.height / 2 : position)
        .gesture(
            DragGesture(minimumDistance: 1)
                .onChanged { value in
                    let start = dragStart ?? guides[side]
                    if dragStart == nil { dragStart = start }
                    let moved = vertical ? value.translation.width : value.translation.height
                    // Halbe Geschwindigkeit: So lässt sich die Linie fein genug setzen.
                    guides[side] = start + Double(moved / span) * (near ? 0.5 : -0.5)
                }
                .onEnded { _ in dragStart = nil }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("inspect.edge.\(side.rawValue)"))
        .accessibilityValue(CenteringGuides.text(vertical ? guides.horizontal : guides.vertical))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: guides[side] += 0.002
            case .decrement: guides[side] -= 0.002
            @unknown default: break
            }
        }
    }
}

/// Das Set als Lineal: ein Strich je eigener Nummer, die offene Seite in Blau.
struct SetRuler: View {
    let owned: [Int]
    let total: Int
    var page: ClosedRange<Int>?

    var body: some View {
        Canvas { context, size in
            var scale = Path()
            for index in 0...36 {
                let x = 1 + CGFloat(index) / 36 * (size.width - 2)
                scale.move(to: CGPoint(x: x, y: size.height))
                scale.addLine(to: CGPoint(x: x, y: size.height - (index % 9 == 0 ? 9 : 5)))
            }
            context.stroke(scale, with: .color(KWStyle.tick), lineWidth: 1.2)
            for number in owned where total > 0 && number <= total {
                let x = 1 + (CGFloat(number) - 0.5) / CGFloat(total) * (size.width - 2)
                var mark = Path()
                mark.move(to: CGPoint(x: x, y: size.height))
                mark.addLine(to: CGPoint(x: x, y: 2))
                let isHere = page?.contains(number) == true
                context.stroke(mark, with: .color(isHere ? KWStyle.ac : KWStyle.fg), style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
        }
        .frame(height: 22)
        .accessibilityHidden(true)
    }
}

/// Spanne einer Quelle: links der niedrigste, rechts der höchste Durchschnitt, dazwischen der heutige Wert.
struct PriceBand: View {
    let low: Double
    let high: Double
    let now: Double

    var body: some View {
        Canvas { context, size in
            let y = size.height / 2
            var scale = Path()
            for index in 0...36 {
                let x = 1 + CGFloat(index) / 36 * (size.width - 2)
                scale.move(to: CGPoint(x: x, y: y - 3))
                scale.addLine(to: CGPoint(x: x, y: y + 3))
            }
            context.stroke(scale, with: .color(KWStyle.tick), lineWidth: 1.2)
            // Die Spanne nimmt die mittleren vier Fünftel ein.
            let start = size.width * 0.1, length = size.width * 0.8
            var range = Path()
            range.move(to: CGPoint(x: start, y: y))
            range.addLine(to: CGPoint(x: start + length, y: y))
            context.stroke(range, with: .color(KWStyle.fg), style: StrokeStyle(lineWidth: 6, lineCap: .round))
            let x = start + length * CGFloat(Self.position(low: low, high: high, now: now))
            let dot = CGRect(x: x - 9, y: y - 9, width: 18, height: 18)
            context.fill(Path(ellipseIn: dot.insetBy(dx: -3, dy: -3)), with: .color(KWStyle.bg))
            context.fill(Path(ellipseIn: dot), with: .color(KWStyle.ac))
        }
        .frame(height: 26)
        .accessibilityHidden(true)
    }

    static func position(low: Double, high: Double, now: Double) -> Double {
        guard high > low else { return 0.5 }
        return min(max((now - low) / (high - low), 0), 1)
    }
}

/// Der schöne Moment: Die neue Karte rutscht in ihre Tasche, ringsum die eigenen Nachbarn und die Lücken.
struct FiledMoment: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let card: CollectedCard
    let cards: [CollectedCard]
    @State private var isIn = false

    private let pocket: CGFloat = 88

    var body: some View {
        let entries = cards.map { BinderEntry(id: $0.id, game: $0.game, set: $0.setName, number: $0.number) }
        let sheet = BinderPages.sheets(entries).first { $0.pockets.contains(.card(card.id)) }
        VStack(spacing: 20) {
            VStack(spacing: 4) {
                Text(T("result.added")).font(KWStyle.head(26, relativeTo: .title2)).accessibilityAddTraits(.isHeader)
                Text(line(sheet)).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            if let sheet {
                PocketGrid(width: pocket) { slot in pocketView(sheet.pockets[slot]) }
                    .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            if reduceMotion {
                isIn = true
            } else {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.75).delay(0.15)) { isIn = true }
            }
        }
    }

    private func line(_ sheet: BinderSheet?) -> String {
        guard let sheet, !sheet.set.isEmpty else { return card.name }
        guard let total = sheet.total else { return "\(card.name) · \(sheet.set)" }
        return "\(sheet.set) · " + T("binder.progress", sheet.owned, total)
    }

    @ViewBuilder
    private func pocketView(_ content: BinderPocket) -> some View {
        switch content {
        case .card(let id):
            if let found = cards.first(where: { $0.id == id }) {
                let isNew = id == card.id
                CardThumb(data: found.photo, name: found.name, width: pocket)
                    .opacity(isNew ? (isIn ? 1 : 0) : 0.45)
                    .scaleEffect(isNew && !isIn ? 1.7 : 1)
                    .background { PocketFrame() }
                    .zIndex(isNew ? 1 : 0)
            } else {
                PocketFrame()
            }
        case .missing(let number): PocketFrame(number: number, width: pocket)
        case .free: PocketFrame()
        }
    }
}

/// Bild oben auf der Bezahlseite: die eigenen Karten im Messrahmen; ohne eigene ein klar benanntes Beispiel.
struct PaywallCards: View {
    let photos: [Data]

    /// Eigene Karten mit Foto, sonst drei erfundene.
    static func pictures(_ own: [Data]) -> (images: [Data], isExample: Bool) {
        if !own.isEmpty { return (Array(own.prefix(3)), false) }
        return ([1, 6, 5].compactMap { ScreenshotSupport.photo("sample-\($0)") }, true)
    }

    var body: some View {
        let shown = Self.pictures(photos)
        VStack(spacing: 6) {
            ZStack {
                ForEach(Array(shown.images.enumerated()).reversed(), id: \.offset) { index, data in
                    if index == 0 {
                        MeasureFrame(pad: 10) { CardThumb(data: data, name: "", width: 104) }
                            .background(KWStyle.bg, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    } else {
                        let side: Double = index == 1 ? -1 : 1
                        CardThumb(data: data, name: "", width: 92)
                            .rotationEffect(.degrees(side * 7), anchor: .bottom)
                            .offset(x: side * 92, y: 4)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            if shown.isExample {
                Text(T("example.tag")).font(KWStyle.body(12, relativeTo: .caption)).foregroundStyle(KWStyle.mute)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

/// Liest die eigenen Karten für das Bild auf der Bezahlseite.
struct PaywallHero: View {
    @Query(sort: \CollectedCard.createdAt, order: .reverse) private var cards: [CollectedCard]

    var body: some View {
        PaywallCards(photos: Array(cards.lazy.compactMap(\.photo).prefix(3)))
    }
}

/// Bild der Begrüßung: ein echtes Ergebnis der App an einer erfundenen Karte.
struct WelcomeHero: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let condition = CardCondition(grade: "near_mint", centering: 8, corners: 9, edges: 8, surface: 9, flaws: [], summary: "")
        VStack(spacing: 16) {
            MeasureFrame(corners: 9, guides: ScreenshotSupport.demoGuides) {
                CardThumb(data: ScreenshotSupport.photo("sample-1"), name: "", width: typeSize.isAccessibilitySize ? 120 : 184)
            }
            InspectionScores(condition: condition, guides: ScreenshotSupport.demoGuides)
            Text(T("example.tag")).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
        }
        .frame(maxWidth: .infinity)
    }
}
