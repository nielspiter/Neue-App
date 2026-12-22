import SwiftUI
import UIKit

/// Aufteilung einer Zeile für das Leselineal: wo jedes Druckwort steht, wie groß es ist und welche Wörter Handschrift bleiben.
/// Dicht beschriebene Zeilen werden auf zwei oder drei Reihen verteilt, damit Schrift und Druck lesbar bleiben.
struct RulerLayout {
    struct Row {
        /// Plätze (Wörter der Handschrift) in dieser Reihe.
        let slots: Range<Int>
        /// Bildpunkte der Handschrift → Punkte auf dem Bildschirm.
        let scale: CGFloat
        let fontSize: CGFloat
    }

    /// Ein Wort an seiner Stelle: gedruckt oder noch Handschrift.
    struct Place: Equatable {
        let slot: Int
        let x: CGFloat
        let width: CGFloat
        let isPrint: Bool
        var end: CGFloat { x + width }
    }

    let ink: InkLine
    /// Druckwörter je Platz.
    let printed: [String]
    /// Plätze, die Handschrift bleiben (unsicher oder unlesbar).
    let kept: Set<Int>
    /// Plätze entschiedener Wörter in der Handschrift und im Druck (feine Linie, weiter antippbar).
    var decided: Set<Int> = []
    var decidedPrint: Set<Int> = []
    let rows: [Row]
    let width: CGFloat

    static let fontSizes: [CGFloat] = [19, 18, 17, 16, 15, 14, 13]
    static let smallestFont: CGFloat = 13

    init(ink: InkLine, printed: [String], kept: Set<Int>, width: CGFloat, height: CGFloat = StyleMetrics.line) {
        self.ink = ink; self.printed = printed; self.kept = kept; self.width = width
        let count = ink.words.count
        // Jede Breite nur einmal messen.
        let sizes = Self.fontSizes.map { size in (size: size, widths: printed.map { Self.width(of: $0, size: size) }) }
        var chosen: [Row] = []
        for parts in 1...3 {
            chosen = Self.split(ink.words, into: parts).map { range in
                let length = ink.words[range.upperBound - 1].end - ink.words[range.lowerBound].start
                let full = min(width / max(1, length + 0.12 * ink.height), height / ink.height)
                var best = Row(slots: range, scale: full, fontSize: 0)
                // Braucht die Druckschrift mehr Platz, wird die Handschrift bis zu 12 % kleiner.
                for shrink in [1, 0.96, 0.92, 0.88] as [CGFloat] {
                    let scale = full * shrink
                    let size = sizes.first { item in
                        (0...range.count).allSatisfy { passed in
                            (Self.places(range, passed: passed, ink: ink, printed: item.widths, kept: kept, scale: scale, space: Self.space(item.size)).last?.end ?? 0) <= width
                        }
                    }?.size ?? 0
                    if size > best.fontSize { best = Row(slots: range, scale: scale, fontSize: size) }
                    if best.fontSize >= 16 { break }
                }
                return best
            }
            let readable = chosen.allSatisfy { $0.fontSize >= 15 && ink.height * $0.scale >= 24 }
            if readable || count < (parts + 1) * 2 { break }
        }
        rows = chosen.map { Row(slots: $0.slots, scale: $0.scale, fontSize: max(Self.smallestFont, $0.fontSize)) }
    }

    /// Wörter einer Reihe von links nach rechts: die ersten `passed` gedruckt, der Rest Handschrift. Jedes steht dort, wo es
    /// geschrieben ist; ist ein Druckwort breiter, rücken die folgenden so weit wie nötig nach.
    private static func places(_ slots: Range<Int>, passed: Int, ink: InkLine, printed widths: [CGFloat], kept: Set<Int>, scale: CGFloat, space: CGFloat) -> [Place] {
        let left = ink.words[slots.lowerBound].start
        var out: [Place] = []
        for slot in slots {
            let isPrint = slot - slots.lowerBound < passed && !kept.contains(slot)
            if isPrint && widths[slot] == 0 { continue }
            let natural = (ink.words[slot].start - left) * scale
            var x = natural
            if let last = out.last {
                // Zwischen zwei Handschrift-Wörtern bleibt die Lücke höchstens so eng, wie sie geschrieben ist.
                let written = slot > slots.lowerBound ? (ink.words[slot].start - ink.words[slot - 1].end) * scale : space
                x = max(natural, last.end + (last.isPrint || isPrint ? space : min(space, max(1, written))))
                // Gedruckte Wörter stehen nicht weiter auseinander als im Satz üblich.
                if last.isPrint && isPrint { x = min(x, last.end + 1.5 * space) }
            }
            out.append(Place(slot: slot, x: x, width: isPrint ? widths[slot] : (ink.words[slot].end - ink.words[slot].start) * scale, isPrint: isPrint))
        }
        return out
    }

    func places(row index: Int, passed: Int) -> [Place] {
        let row = rows[index]
        let widths = printed.indices.map { row.slots.contains($0) ? Self.width(of: printed[$0], size: row.fontSize) : 0 }
        return Self.places(row.slots, passed: passed, ink: ink, printed: widths, kept: kept, scale: row.scale, space: Self.space(row.fontSize))
    }

    /// Nur Handschrift, auf eine feste Zahl Reihen verteilt (große Zeile auf dem Start).
    init(ink: InkLine, parts: Int, width: CGFloat, height: CGFloat) {
        self.ink = ink; self.width = width
        printed = [String](repeating: "", count: ink.words.count)
        kept = []
        rows = Self.split(ink.words, into: parts).map { range in
            let length = ink.words[range.upperBound - 1].end - ink.words[range.lowerBound].start + 0.12 * ink.height
            return Row(slots: range, scale: min(width / max(1, length), height / ink.height), fontSize: Self.smallestFont)
        }
    }

    static func space(_ size: CGFloat) -> CGFloat { size * 0.27 }

    static func width(of word: String, size: CGFloat) -> CGFloat {
        guard !word.isEmpty else { return 0 }
        return ceil((word as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size)]).width)
    }

    /// Teilt die Wörter in etwa gleich breite Reihen.
    static func split(_ words: [InkWord], into parts: Int) -> [Range<Int>] {
        guard let first = words.first, let last = words.last else { return [] }
        guard parts > 1, words.count >= parts else { return [0..<words.count] }
        var cuts = [0]
        for part in 1..<parts {
            let goal = first.start + (last.end - first.start) * CGFloat(part) / CGFloat(parts)
            let range = (cuts[cuts.count - 1] + 1)...(words.count - parts + part)
            cuts.append(range.min { abs(words[$0].start - goal) < abs(words[$1].start - goal) } ?? range.lowerBound)
        }
        cuts.append(words.count)
        return zip(cuts, cuts.dropFirst()).map { $0..<$1 }
    }

    /// Bildpunkt-Lage des Lineals in einer Reihe bei Gesamtfortschritt 0…1 (`nil` = Lineal steht in einer anderen Reihe).
    func edge(row index: Int, progress: Double) -> (x: CGFloat, isHere: Bool) {
        let local = min(1, max(0, progress * Double(rows.count) - Double(index)))
        let slots = rows[index].slots
        let left = ink.words[slots.lowerBound].start, right = ink.words[slots.upperBound - 1].end
        return (left + (right - left) * CGFloat(local), local > 0 && local < 1)
    }

    /// So viele Plätze einer Reihe hat das Lineal überquert (Mitte des Worts zählt).
    func passed(row index: Int, progress: Double) -> Int {
        if progress >= 1 { return rows[index].slots.count }
        let x = edge(row: index, progress: progress).x
        return progress <= 0 ? 0 : rows[index].slots.prefix { ink.words[$0].center < x }.count
    }

    /// Fortschritt genau in einer Wortlücke mitten in der Zeile (bei zwei Reihen: mitten in der oberen), damit links vom
    /// Lineal Druckschrift und rechts davon Handschrift steht.
    var half: Double {
        guard !rows.isEmpty else { return 0 }
        let middle = (rows.count - 1) / 2
        let slots = rows[middle].slots
        guard slots.count > 1 else { return 0.5 }
        let left = ink.words[slots.lowerBound].start, right = ink.words[slots.upperBound - 1].end
        let gaps = slots.dropFirst().map { (ink.words[$0 - 1].end + ink.words[$0].start) / 2 }
        let center = (left + right) / 2
        let x = gaps.min { abs($0 - center) < abs($1 - center) } ?? center
        return (Double(middle) + Double((x - left) / max(1, right - left))) / Double(rows.count)
    }

    /// Fortschritt zu einer Fingerstelle.
    func progress(at point: CGPoint) -> Double {
        guard !rows.isEmpty else { return 0 }
        let index = min(rows.count - 1, max(0, Int(point.y / StyleMetrics.line)))
        let row = rows[index]
        let length = (ink.words[row.slots.upperBound - 1].end - ink.words[row.slots.lowerBound].start) * row.scale
        return (Double(index) + Double(min(1, max(0, point.x / max(1, length))))) / Double(rows.count)
    }

    /// Welches Wort liegt unter dem Finger?
    func place(at point: CGPoint, progress: Double) -> Place? {
        guard !rows.isEmpty else { return nil }
        let index = min(rows.count - 1, max(0, Int(point.y / StyleMetrics.line)))
        let reach: CGFloat = 6
        return places(row: index, passed: passed(row: index, progress: progress)).first { $0.x - reach <= point.x && point.x <= $0.end + reach }
    }
}

/// Eine Zeile unter dem Leselineal: links vom Lineal Druckschrift, rechts noch Handschrift. Unsichere Wörter bleiben immer
/// Handschrift mit gepunkteter Linie. `progress` ist animierbar (das Lineal läuft).
struct RulerLineCanvas: View, Animatable {
    let layout: RulerLayout
    var progress: Double
    var showsRuler: Bool

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(layout.rows.indices, id: \.self) { index in
                Canvas { context, size in draw(row: index, in: &context, size: size) }
                    .frame(height: StyleMetrics.line)
            }
        }
        .frame(width: layout.width)
        .accessibilityHidden(true)
    }

    private func draw(row index: Int, in context: inout GraphicsContext, size: CGSize) {
        let row = layout.rows[index]
        let ink = layout.ink
        let left = ink.words[row.slots.lowerBound].start
        let passed = layout.passed(row: index, progress: progress)
        let places = layout.places(row: index, passed: passed)
        let lean = ink.slant * size.height / 2
        func natural(_ value: CGFloat) -> CGFloat { (value - left) * row.scale }

        var image = context.resolve(Image(uiImage: ink.image).renderingMode(.template))
        image.shading = .color(Ink.text)
        for place in places {
            if (place.isPrint ? layout.decidedPrint : layout.decided).contains(place.slot) {
                var line = Path()
                line.move(to: CGPoint(x: place.x, y: size.height - 3)); line.addLine(to: CGPoint(x: place.end, y: size.height - 3))
                context.stroke(line, with: .color(Ink.muted), lineWidth: 1)
            }
            if place.isPrint {
                // Druckschrift an der Stelle der Handschrift.
                let text = Text(layout.printed[place.slot]).font(.system(size: row.fontSize)).foregroundColor(Ink.text)
                context.draw(text, at: CGPoint(x: place.x, y: size.height / 2), anchor: .leading)
                continue
            }
            // Handschrift: das Wort schräg entlang der Schrift ausgeschnitten, bis zur Mitte der Lücken links und rechts.
            let slot = place.slot
            let shift = place.x - natural(ink.words[slot].start)
            let from = slot == 0 ? -size.width : natural((ink.words[slot - 1].end + ink.words[slot].start) / 2) + shift
            let to = slot == ink.words.count - 1 ? 2 * size.width : natural((ink.words[slot].end + ink.words[slot + 1].start) / 2) + shift
            var shape = Path()
            shape.move(to: CGPoint(x: from + lean, y: 0))
            shape.addLine(to: CGPoint(x: to + lean, y: 0))
            shape.addLine(to: CGPoint(x: to - lean, y: size.height))
            shape.addLine(to: CGPoint(x: from - lean, y: size.height))
            shape.closeSubpath()
            // Die Schrift auf dem Foto steigt oft leicht an: jedes Wort auf die Mitte der Zeile setzen, wie die Druckschrift.
            let top = size.height / 2 + 1.5 - ink.middle(at: ink.words[slot].center) * row.scale
            var writing = context
            writing.clip(to: shape)
            writing.draw(image, in: CGRect(x: shift - left * row.scale, y: top, width: ink.width * row.scale, height: ink.height * row.scale))
            if layout.kept.contains(slot) {
                // Unsicher: gepunktete Linie unter dem Wort.
                var line = Path()
                line.move(to: CGPoint(x: place.x + 1, y: size.height - 3))
                line.addLine(to: CGPoint(x: place.end, y: size.height - 3))
                context.stroke(line, with: .color(Ink.unsure), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [0.01, 5.5]))
            }
        }

        // Das Lineal selbst: schmale Kante mit Griff, immer rechts vom letzten gedruckten Wort.
        let edge = layout.edge(row: index, progress: progress)
        if showsRuler && edge.isHere {
            let next = places.first { $0.slot >= row.slots.lowerBound + passed }
            let shift = next.map { $0.isPrint ? 0 : $0.x - natural(ink.words[$0.slot].start) } ?? 0
            let done = places.last { $0.slot < row.slots.lowerBound + passed }?.end ?? -1
            var at = max(natural(edge.x) + shift, done + 2)
            if let next, natural(edge.x) <= natural(ink.words[next.slot].start) { at = min(at, (done + next.x) / 2 + 1) }
            context.fill(Path(roundedRect: CGRect(x: at - 1, y: 2, width: 2, height: size.height - 4), cornerRadius: 1), with: .color(Ink.accent))
            context.fill(Path(ellipseIn: CGRect(x: at - 4, y: size.height - 10, width: 8, height: 8)), with: .color(Ink.accent))
        }
    }
}

/// Fingerführung über einer Zeile: waagerecht = Leselineal, Tippen, langes Drücken. Senkrechtes Rollen bleibt ungestört,
/// darum als UIKit-Geste, die nur bei klar waagerechter Bewegung beginnt.
struct RulerTouch: UIViewRepresentable {
    /// Lage des Fingers als Anteil 0…1 der Breite und Reihe.
    let onDrag: (CGPoint, CGSize) -> Void
    let onDragEnd: () -> Void
    let onTap: (CGPoint, CGSize) -> Void
    let onHold: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .clear
        view.isAccessibilityElement = false
        let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.pan(_:)))
        pan.delegate = context.coordinator
        pan.maximumNumberOfTouches = 1
        let hold = UILongPressGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.hold(_:)))
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.tap(_:)))
        [pan, hold, tap].forEach(view.addGestureRecognizer)
        return view
    }

    func updateUIView(_ view: UIView, context: Context) { context.coordinator.parent = self }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var parent: RulerTouch
        init(_ parent: RulerTouch) { self.parent = parent }

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer, let view = pan.view else { return true }
            // Am linken Bildschirmrand gehört die Bewegung dem „Zurück“ von iOS.
            guard pan.location(in: nil).x > 24 else { return false }
            let speed = pan.velocity(in: view)
            return abs(speed.x) > abs(speed.y) * 1.2
        }

        /// Rollen und „Zurück“-Wischen warten, bis feststeht, dass die Bewegung nicht dem Lineal gilt. Das entscheidet sich
        /// sofort beim Losfahren, darum bleibt das Rollen flüssig.
        func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldBeRequiredToFailBy other: UIGestureRecognizer) -> Bool {
            recognizer is UIPanGestureRecognizer && other is UIPanGestureRecognizer
        }

        @objc func pan(_ recognizer: UIPanGestureRecognizer) {
            guard let view = recognizer.view else { return }
            switch recognizer.state {
            case .began, .changed: parent.onDrag(recognizer.location(in: view), view.bounds.size)
            case .ended, .cancelled, .failed: parent.onDragEnd()
            default: break
            }
        }

        @objc func hold(_ recognizer: UILongPressGestureRecognizer) {
            if recognizer.state == .began { parent.onHold() }
        }

        @objc func tap(_ recognizer: UITapGestureRecognizer) {
            guard let view = recognizer.view else { return }
            parent.onTap(recognizer.location(in: view), view.bounds.size)
        }
    }
}
