import PhotoCore
import SwiftUI
import UIKit

/// Neue Gestaltung: oben die eigene Skriptseite bis an den Rand des iPhones, darunter eine Karte mit Frage und Hauptknopf. Start und Lernen
/// benutzen dieselben Bausteine, damit beim Aufdecken nichts springt.

/// Lage der Seite im Foto oben und wo sie oben und unten in Papierfarbe ausläuft (alles in Punkten ab der Oberkante des Fotos).
struct StageCrop: Equatable {
    var page: CGRect
    /// Bis hier nur Papierfarbe, ab `topClear` nur Foto.
    var topSolid: CGFloat
    var topClear: CGFloat
    /// Bis hier nur Foto, ab `bottomSolid` nur Papierfarbe.
    var bottomClear: CGFloat
    var bottomSolid: CGFloat

    /// Ein Rechteck in Anteilen des Fotos, umgerechnet auf den Bildschirm.
    func box(_ rect: CGRect) -> CGRect {
        CGRect(x: page.minX + rect.minX * page.width, y: page.minY + rect.minY * page.height,
               width: rect.width * page.width, height: rect.height * page.height)
    }
}

/// Maße von Foto und Karte.
enum StageFit {
    /// So weit reicht das Foto unter die runden Ecken der Karte.
    static let overlap: CGFloat = 26
    /// Höhe der Kopfzeile beim Lernen; sie liegt auf dem Foto.
    static let header: CGFloat = 56
    /// So hoch bleibt das Foto mindestens; passt die Karte dann nicht ganz ins Bild, steht der Knopf fest am unteren Rand.
    static let least: CGFloat = 150
    /// Größte Schrift: wenige Zeilen, damit auch die Frage zu sehen ist.
    static let largeHeight: CGFloat = 180

    /// Höhe des Fotos: was die Karte vom sichtbaren Bild übrig lässt.
    static func photo(room: CGFloat, card: CGFloat) -> CGFloat {
        max(least, min(room - card, room * 0.62)).rounded(.down)
    }

    private static let side: CGFloat = 16

    /// Die Seite so groß wie möglich, ohne dass rechts oder links eine Zeile angeschnitten wird, die gefragte Stelle in der Mitte des Fotos.
    /// `view` ist der sichtbare Teil bis zur Karte, `cover` verdeckt die Kopfzeile. Liegt die Stelle nah am Rand der Seite, läuft das Papier dort aus.
    static func crop(_ place: Place, rows: PageRows?, page: CGSize, view: CGSize, cover: CGFloat = 0) -> StageCrop {
        let size = CGSize(width: max(view.width, 1), height: max(view.height, 1))
        let ratio: CGFloat = page.height / max(page.width, 1)
        let first: CGRect = place.answer.first ?? place.line
        let answer: CGRect = place.answer.dropFirst().reduce(first) { $0.union($1) }
        let asked: CGRect = place.line.union(answer)
        let boxes: [CGRect] = rows?.boxes ?? []
        var sheet: CGRect = fitted(asked: asked, answer: answer, boxes: boxes, rows: rows, ratio: ratio, view: size)
        sheet.origin.y += nudge(boxes, sheet: sheet, edge: size.height, asked: asked)
        return edges(sheet, boxes: boxes.isEmpty ? [asked] : boxes, view: size, cover: cover)
    }

    private static func fitted(asked: CGRect, answer: CGRect, boxes: [CGRect], rows: PageRows?, ratio: CGFloat, view: CGSize) -> CGRect {
        // Ohne erkannte Zeilen ist nicht bekannt, was daneben abgeschnitten würde.
        guard let rows, !boxes.isEmpty else {
            return sheet(1.18, lines: [asked], answer: answer, ratio: ratio, view: view).frame
        }
        for scale in stride(from: CGFloat(1.6), through: 1.12, by: -0.04) {
            let height: CGFloat = view.width * scale * ratio
            let y: CGFloat = top(answer, height: height, view: view.height)
            let seen: [CGRect] = boxes.filter { box in
                let middle: CGFloat = y + box.midY * height
                return middle > -20 && middle < view.height + 20
            }
            let found = sheet(scale, lines: seen + [asked], answer: answer, ratio: ratio, view: view)
            if found.fits { return found.frame }
        }
        // Sehr breite Seite: Wenigstens der Abschnitt der Frage steht ganz da.
        let block: [CGRect] = Array(boxes[rows.block(around: asked)]) + [asked]
        for scale in stride(from: CGFloat(1.27), through: 1.06, by: -0.03) {
            let found = sheet(scale, lines: block, answer: answer, ratio: ratio, view: view)
            if found.fits { return found.frame }
        }
        return sheet(1, lines: block, answer: answer, ratio: ratio, view: view).frame
    }

    /// Oberkante der Seite: die Antwort in der Mitte. Über und unter der Seite bleibt höchstens knapp ein Drittel leeres Papier.
    private static func top(_ answer: CGRect, height: CGFloat, view: CGFloat) -> CGFloat {
        let blank: CGFloat = view * 0.3
        let lowest: CGFloat = view - height - blank
        guard lowest < blank else { return (view - height) / 2 }
        return min(blank, max(lowest, view / 2 - answer.midY * height))
    }

    private static func sheet(_ scale: CGFloat, lines: [CGRect], answer: CGRect, ratio: CGFloat, view: CGSize) -> (frame: CGRect, fits: Bool) {
        let width: CGFloat = view.width * scale
        let height: CGFloat = width * ratio
        let left: CGFloat = lines.map(\.minX).min() ?? 0
        let right: CGFloat = lines.map(\.maxX).max() ?? 1
        let span: CGFloat = (right - left) * width
        let inset: CGFloat = min(Palette.margin, (view.width - span) / 2)
        let x: CGFloat = min(0, max(view.width - width, inset - left * width))
        let frame = CGRect(x: x, y: top(answer, height: height, view: view.height), width: width, height: height)
        return (frame, span <= view.width - 2 * side)
    }

    /// Kleine Verschiebung, damit die Kante der Karte zwischen zwei Zeilen liegt und keine anschneidet.
    private static func nudge(_ boxes: [CGRect], sheet: CGRect, edge: CGFloat, asked: CGRect) -> CGFloat {
        let air: CGFloat = 4
        for box in boxes where box.midY > asked.maxY {
            let upper: CGFloat = sheet.minY + box.minY * sheet.height - air
            let lower: CGFloat = sheet.minY + box.maxY * sheet.height + air
            guard upper < edge, lower > edge else { continue }
            let up: CGFloat = edge - lower
            let down: CGFloat = edge - upper
            return -up < down ? up : down
        }
        return 0
    }

    private static func edges(_ sheet: CGRect, boxes: [CGRect], view: CGSize, cover: CGFloat) -> StageCrop {
        var topSolid: CGFloat = cover
        var topClear: CGFloat = cover + 14
        // Eine Zeile, die oben nur halb zu sehen wäre, verschwindet ganz.
        if let cut = boxes.last(where: { box in
            let upper: CGFloat = sheet.minY + box.minY * sheet.height
            let lower: CGFloat = sheet.minY + box.maxY * sheet.height
            return upper < cover + 10 && lower > cover
        }) {
            topSolid = sheet.minY + cut.maxY * sheet.height + 1
            let next: CGFloat? = boxes.map(\.minY).filter { $0 > cut.midY }.min()
            let start: CGFloat = next.map { sheet.minY + $0 * sheet.height - 1 } ?? topSolid + 14
            topClear = min(topSolid + 14, max(topSolid + 1, start))
        }
        // Rand des Blatts: Der Tisch ringsum gehört nicht ins Bild.
        let firstLine: CGFloat = boxes.map(\.minY).min() ?? 1
        let lastLine: CGFloat = boxes.map(\.maxY).max() ?? 0
        let paperTop: CGFloat = sheet.minY + max(0, min(0.055, firstLine - 0.03)) * sheet.height
        if paperTop > topSolid {
            topSolid = paperTop
            topClear = max(topClear, paperTop + 1, sheet.minY + max(0, min(0.072, firstLine - 0.008)) * sheet.height)
        }
        let bottomClear: CGFloat = sheet.minY + min(1, max(0.925, lastLine + 0.008)) * sheet.height
        let bottomSolid: CGFloat = sheet.minY + min(1, max(0.945, lastLine + 0.03)) * sheet.height
        return StageCrop(page: sheet, topSolid: topSolid, topClear: topClear, bottomClear: bottomClear, bottomSolid: max(bottomSolid, bottomClear + 1))
    }
}

/// Farbe des Papiers am oberen Rand des Fotos: Sie setzt sich hinter der Uhr fort.
struct PaperShade: Equatable {
    let color: Color
    let isDark: Bool

    static let plain = Palette.dynamic(0xEBECEE, 0x282A2F)

    /// Schon gelesene Farben: Beim Wechsel vom Start ins Lernen ändert sich der Ton nicht für einen Augenblick.
    @MainActor private static var memory: [String: PaperShade] = [:]

    @MainActor
    static func known(_ page: PageRef?, isDark: Bool) -> PaperShade? { page.flatMap { memory[name($0, isDark)] } }

    @MainActor
    static func keep(_ shade: PaperShade?, for page: PageRef, isDark: Bool) { memory[name(page, isDark)] = shade }

    private static func name(_ page: PageRef, _ isDark: Bool) -> String { page.key + (isDark ? "-dark" : "") }

    /// Nur die Farbe des jetzigen Aussehens, sonst stünde nach dem Umschalten die Uhr dunkel auf dunkel.
    static func shown(_ shade: PaperShade?, isDark: Bool) -> Color {
        guard let shade, shade.isDark == isDark else { return plain }
        return shade.color
    }

    /// `nil`, wenn Uhr und Schrift darauf nicht gut zu lesen wären (dunkles Foto im hellen Aussehen).
    static func of(_ tones: [[Double]], isDark: Bool) -> PaperShade? {
        guard !tones.isEmpty, tones.allSatisfy({ $0.count == 3 }) else { return nil }
        let count = Double(tones.count)
        let red: Double = tones.map { $0[0] }.reduce(0, +) / count
        let green: Double = tones.map { $0[1] }.reduce(0, +) / count
        let blue: Double = tones.map { $0[2] }.reduce(0, +) / count
        let light: Double = (red + green + blue) / 3
        guard isDark ? light < 0.3 : light > 0.72 else { return nil }
        return PaperShade(color: Color(.sRGB, red: red, green: green, blue: blue, opacity: 1), isDark: isDark)
    }
}

/// Wo die verdeckten Wörter auf derselben Seite noch einmal stehen: Das große Foto zeigt mehr als den eigenen Abschnitt, und dort stünde die
/// Antwort sonst offen. Diese Stellen sind stille Lücken, bis aufgedeckt wird.
@MainActor
enum AnswerRepeats {
    private static var memory: [String: [CGRect]] = [:]

    /// Mit Frage und Lage: Nach einer geänderten Karte wird neu gesucht.
    static func key(_ page: PageRef, question: String, place: Place) -> String {
        let corner: CGPoint = place.answer.first?.origin ?? .zero
        return page.key + "|" + question + "|\(corner.x)|\(corner.y)"
    }

    static func known(_ key: String) -> [CGRect]? { memory[key] }

    static func find(_ page: PageRef, place: Place, question: String, key: String) async -> [CGRect] {
        if let known = memory[key] { return known }
        let lines = await PageLines.of(page)
        let found: [CGRect] = of(place, question: question, in: lines)
        if !lines.isEmpty { memory[key] = found }
        return found
    }

    nonisolated static func of(_ place: Place, question: String, in lines: [SourceFinder.Line]) -> [CGRect] {
        let words = lines.flatMap(\.words).filter { word in
            let middle = CGPoint(x: word.box.midX, y: word.box.midY)
            return place.answer.contains { $0.contains(middle) }
        }
        let hidden: String = words.map(\.text).joined(separator: " ")
        return SourceFinder.traces(of: hidden, known: question, in: lines, besides: place.answer)
    }
}

/// Das Foto oben, so hoch wie angeboten; die untersten `StageFit.overlap` Punkte liegen unter der Karte.
struct StagePhoto: View {
    let page: PageRef
    let marks: [PageMark]
    let place: Place
    /// Der Streifen, um den es geht: Alles andere auf der Seite ist leicht gedämpft. Ohne ihn bleibt die Seite, wie sie ist.
    var askedID: String?
    /// Solange die Antwort verdeckt ist, der Text der Frage: Dann sind auch Wiederholungen der Antwort auf der Seite verdeckt.
    var question: String?
    var cover: CGFloat = 0
    var pullID: String?
    var onShade: (PaperShade?) -> Void = { _ in }
    var onPull: (CGFloat) -> Void = { _ in }
    var onPullEnd: (CGFloat) -> Void = { _ in }
    var onPullTap: () -> Void = {}
    @Environment(\.colorScheme) private var scheme
    @State private var shade: PaperShade?
    @State private var found: PageRows?
    @State private var repeats: [String: [CGRect]] = [:]

    private var isDark: Bool { scheme == .dark }
    private var tone: Color { PaperShade.shown(shade ?? PaperShade.known(page, isDark: isDark), isDark: isDark) }

    var body: some View {
        GeometryReader { geo in
            PageLoader(page: page, height: geo.size.height, isEvened: true) { image in
                let view = CGSize(width: geo.size.width, height: max(1, geo.size.height - StageFit.overlap))
                let crop: StageCrop = StageFit.crop(place, rows: found ?? PageRows.known(page.key), page: image.size, view: view, cover: cover)
                sheet(image, crop: crop, size: geo.size)
                    .modifier(ShadeReader(image: image, crop: crop) { new in
                        PaperShade.keep(new, for: page, isDark: isDark)
                        shade = new
                        onShade(new)
                    })
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .background(tone)
            .clipped()
        }
        .task(id: page.key) {
            let rows = await PageRows.find(page)
            if !Task.isCancelled { found = rows }
        }
        .task(id: repeatKey) {
            guard let question, let key = repeatKey else { return }
            let rects = await AnswerRepeats.find(page, place: place, question: question, key: key)
            if !Task.isCancelled { withAnimation(.easeOut(duration: 0.2)) { repeats[key] = rects } }
        }
    }

    private var repeatKey: String? {
        guard let question, askedID != nil else { return nil }
        return AnswerRepeats.key(page, question: question, place: place)
    }

    /// `nil`, solange die Seite noch gelesen wird.
    private var hidden: [CGRect]? {
        guard let key = repeatKey else { return [] }
        return repeats[key] ?? AnswerRepeats.known(key)
    }

    private var shownMarks: [PageMark] {
        guard let hidden, !hidden.isEmpty else { return marks }
        let covered: [CGRect] = marks.filter { $0.look != .known }.flatMap(\.rects)
        let parts: [CGRect] = hidden.flatMap { Place.outside($0, of: covered) }
        return marks + parts.enumerated().map { PageMark(id: "repeat-\($0.offset)", rects: [$0.element], look: .blank) }
    }

    private func sheet(_ image: UIImage, crop: StageCrop, size: CGSize) -> some View {
        ScriptPage(image: image, marks: shownMarks, width: crop.page.width, pullID: pullID, onPull: onPull, onPullEnd: onPullEnd, onPullTap: onPullTap,
                   focus: focus)
            .offset(x: crop.page.minX, y: crop.page.minY)
            .frame(width: size.width, height: size.height, alignment: .topLeading)
            .overlay { fade(crop, height: size.height).allowsHitTesting(false) }
    }

    private var focus: ScriptPage.Focus? {
        guard let askedID else { return nil }
        // Bis feststeht, ob die Antwort noch einmal dasteht, ist der übrige Text nicht zu sehen.
        return ScriptPage.Focus(id: askedID, line: place.answer.reduce(place.line) { $0.union($1) }, veil: tone,
                                strength: hidden == nil ? 1 : 0.42)
    }

    private func fade(_ crop: StageCrop, height: CGFloat) -> some View {
        let full: CGFloat = max(height, 1)
        func share(_ y: CGFloat) -> CGFloat { min(1, max(0, y / full)) }
        let none: Color = tone.opacity(0)
        var stops: [Gradient.Stop] = [
            Gradient.Stop(color: tone, location: 0), Gradient.Stop(color: tone, location: share(crop.topSolid)),
            Gradient.Stop(color: none, location: share(crop.topClear))
        ]
        if crop.bottomClear < full, crop.bottomClear > crop.topClear {
            stops.append(Gradient.Stop(color: none, location: share(crop.bottomClear)))
            stops.append(Gradient.Stop(color: tone, location: share(crop.bottomSolid)))
        }
        return LinearGradient(stops: stops, startPoint: .top, endPoint: .bottom)
    }
}

/// Liest die Farbe des Papiers am oberen Rand, sobald das fertige Foto da ist.
private struct ShadeReader: ViewModifier {
    let image: UIImage
    let crop: StageCrop
    let onRead: (PaperShade?) -> Void
    @Environment(\.colorScheme) private var scheme
    @Environment(\.photoTone) private var photoTone

    private struct Key: Equatable {
        let image: ObjectIdentifier
        let isReady: Bool
        let isDark: Bool
        let top: CGFloat
    }

    func body(content: Content) -> some View {
        let isReady: Bool = photoTone == .none
        content.task(id: Key(image: ObjectIdentifier(image), isReady: isReady, isDark: scheme == .dark, top: crop.topClear)) {
            // Solange das Foto nur vorläufig getönt ist, passt seine eigene Farbe nicht.
            guard isReady, crop.page.height > 0, crop.page.width > 0 else { return }
            let y: CGFloat = min(0.95, max(0, (crop.topClear - crop.page.minY) / crop.page.height))
            let tones = PaperTone.read(image, CGRect(x: 0.15, y: y, width: 0.7, height: 0.04))
            onRead(PaperShade.of(tones, isDark: scheme == .dark))
        }
    }
}

/// Die Karte unter dem Foto.
struct StageCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: StageFit.overlap, topTrailingRadius: StageFit.overlap, style: .continuous)
        content()
            .padding(.horizontal, Palette.margin)
            .padding(.top, QuestionFit.cardTop)
            .padding(.bottom, QuestionFit.cardBottom)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background { shape.fill(Palette.card).shadow(color: Color(hex: 0x141822, opacity: 0.12), radius: 12, y: -4) }
    }
}

/// Hinter Foto und Karte: oben Papier, unten Karte, damit auch beim Überziehen keine fremde Fläche erscheint.
struct StageBackdrop: View {
    let tone: Color

    var body: some View {
        VStack(spacing: 0) {
            tone
            Palette.card
        }
        .ignoresSafeArea()
    }
}

/// Hauptknopf in der Karte, etwas höher als sonst.
struct StageButton: View {
    let title: String
    var isMain = true
    let action: () -> Void

    var body: some View {
        if isMain {
            Button(action: action) { label }.buttonStyle(.ink)
        } else {
            Button(action: action) { label }.buttonStyle(.pill)
        }
    }

    private var label: some View { Text(title).frame(minHeight: QuestionFit.buttonHeight - 16) }
}

/// Foto und Karte füllen zusammen genau das sichtbare Bild: Die Karte nimmt sich, was sie braucht, das Foto den Rest.
struct StageStack: Layout {
    /// Sichtbare Höhe ohne Rollen.
    let fold: CGFloat
    /// Feste Höhe des Fotos (größte Schrift).
    var fixed: CGFloat?

    private func measure(_ width: CGFloat, _ subviews: Subviews) -> (photo: CGFloat, card: CGFloat) {
        let card: CGFloat = subviews.last?.sizeThatFits(ProposedViewSize(width: width, height: nil)).height ?? 0
        let photo: CGFloat = fixed ?? StageFit.photo(room: fold, card: card)
        return (photo, max(card, fold - photo))
    }

    private func usable(_ width: CGFloat?) -> CGFloat {
        guard let width, width.isFinite else { return 353 }
        return width
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width: CGFloat = usable(proposal.width)
        let sizes = measure(width, subviews)
        return CGSize(width: width, height: sizes.photo + sizes.card)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let sizes = measure(bounds.width, subviews)
        subviews[0].place(at: bounds.origin, proposal: ProposedViewSize(width: bounds.width, height: sizes.photo + StageFit.overlap))
        subviews[1].place(at: CGPoint(x: bounds.minX, y: bounds.minY + sizes.photo), proposal: ProposedViewSize(width: bounds.width, height: sizes.card))
    }
}
