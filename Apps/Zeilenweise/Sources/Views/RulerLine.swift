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

    let ink: InkLine
    /// Druckwörter je Platz.
    let printed: [String]
    /// Plätze, die Handschrift bleiben (unsicher oder unlesbar).
    let kept: Set<Int>
    let rows: [Row]
    let width: CGFloat

    static let fontSizes: [CGFloat] = [19, 18, 17, 16, 15, 14, 13]
    static let smallestFont: CGFloat = 13

    init(ink: InkLine, printed: [String], kept: Set<Int>, width: CGFloat, height: CGFloat = StyleMetrics.line) {
        self.ink = ink; self.printed = printed; self.kept = kept; self.width = width
        let count = ink.words.count
        var chosen: [Row] = []
        for parts in 1...3 {
            let ranges = Self.split(ink.words, into: parts)
            chosen = ranges.map { range in
                let left = ink.words[range.lowerBound].start, right = ink.words[range.upperBound - 1].end
                let scale = min(width / max(1, right - left + 0.12 * ink.height), height / ink.height)
                let size = Self.fontSizes.first { Self.fits(range, ink: ink, printed: printed, kept: kept, scale: scale, width: width, size: $0) } ?? 0
                return Row(slots: range, scale: scale, fontSize: size)
            }
            let readable = chosen.allSatisfy { $0.fontSize >= 15 && ink.height * $0.scale >= 24 }
            if readable || count < parts * 4 { break }
        }
        rows = chosen.map { Row(slots: $0.slots, scale: $0.scale, fontSize: max(Self.smallestFont, $0.fontSize)) }
    }

    /// Passt die Druckschrift in dieser Größe bei jedem Stand des Lineals neben die Handschrift, die noch steht?
    private static func fits(_ slots: Range<Int>, ink: InkLine, printed: [String], kept: Set<Int>, scale: CGFloat, width: CGFloat, size: CGFloat) -> Bool {
        let left = ink.words[slots.lowerBound].start, gap = space(size)
        let widths = slots.map { kept.contains($0) || printed[$0].isEmpty ? 0 : Self.width(of: printed[$0], size: size) }
        // Vom letzten stehen gebliebenen Wort (oder Zeilenanfang) bis zum nächsten Wort der Handschrift.
        var from: CGFloat = 0
        var used: CGFloat = 0
        for (offset, slot) in slots.enumerated() {
            let next = (ink.words[slot].start - left) * scale - gap
            if used > 0, used - gap > next - from { return false }
            if kept.contains(slot) {
                from = (ink.words[slot].end - left) * scale + gap
                used = 0
            } else if widths[offset] > 0 {
                used += widths[offset] + gap
            }
        }
        return used <= 0 || used - gap <= width - from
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
    func slot(at point: CGPoint) -> Int? {
        guard !rows.isEmpty else { return nil }
        let row = rows[min(rows.count - 1, max(0, Int(point.y / StyleMetrics.line)))]
        let x = point.x / row.scale + ink.words[row.slots.lowerBound].start
        let reach = 6 / row.scale
        return row.slots.first { ink.words[$0].start - reach <= x && x <= ink.words[$0].end + reach }
    }

    /// Lage der Druckwörter einer Reihe in Punkten, wenn `passed` Plätze überquert sind. Plätze, die Handschrift bleiben, fehlen.
    func print(row index: Int, passed: Int) -> [(slot: Int, x: CGFloat)] {
        let row = rows[index]
        let left = ink.words[row.slots.lowerBound].start
        func x(_ value: CGFloat) -> CGFloat { (value - left) * row.scale }
        let space = Self.space(row.fontSize)
        var out: [(slot: Int, x: CGFloat)] = []
        var run: [Int] = []
        var from: CGFloat = 0
        func flush(limit: CGFloat) {
            let places = PrintLayout.positions(starts: run.map { x(ink.words[$0].start) }, widths: run.map { Self.width(of: printed[$0], size: row.fontSize) },
                                               space: space, from: from, limit: limit)
            for (slot, place) in zip(run, places) { out.append((slot: slot, x: place)) }
            run = []
        }
        for slot in row.slots {
            let isPrinted = slot - row.slots.lowerBound < passed && !kept.contains(slot)
            if isPrinted {
                if !printed[slot].isEmpty { run.append(slot) }
            } else {
                flush(limit: x(ink.words[slot].start) - space)
                from = x(ink.words[slot].end) + space
            }
        }
        flush(limit: width)
        return out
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
        let top = (size.height - ink.height * row.scale) / 2
        func x(_ value: CGFloat) -> CGFloat { (value - left) * row.scale }

        // Handschrift: alles rechts vom Lineal und die Wörter, die Handschrift bleiben. Schräg entlang der Schrift geschnitten.
        var visible = Path()
        let lean = ink.slant * size.height / 2
        for (offset, slot) in row.slots.enumerated() where offset >= passed || layout.kept.contains(slot) {
            let from = slot == 0 ? -size.width : x((ink.words[slot - 1].end + ink.words[slot].start) / 2)
            let to = slot == ink.words.count - 1 ? 2 * size.width : x((ink.words[slot].end + ink.words[slot + 1].start) / 2)
            visible.move(to: CGPoint(x: from + lean, y: 0))
            visible.addLine(to: CGPoint(x: to + lean, y: 0))
            visible.addLine(to: CGPoint(x: to - lean, y: size.height))
            visible.addLine(to: CGPoint(x: from - lean, y: size.height))
            visible.closeSubpath()
        }
        if !visible.isEmpty {
            var writing = context
            writing.clip(to: visible)
            var image = writing.resolve(Image(uiImage: ink.image).renderingMode(.template))
            image.shading = .color(Ink.text)
            writing.draw(image, in: CGRect(x: -left * row.scale, y: top, width: ink.width * row.scale, height: ink.height * row.scale))
        }

        // Druckschrift an den Stellen der Handschrift.
        for item in layout.print(row: index, passed: passed) {
            let text = Text(layout.printed[item.slot]).font(.system(size: row.fontSize)).foregroundColor(Ink.text)
            context.draw(text, at: CGPoint(x: item.x, y: size.height / 2), anchor: .leading)
        }

        // Unsicher: gepunktete Linie unter dem Wort.
        for slot in row.slots where layout.kept.contains(slot) {
            var line = Path()
            line.move(to: CGPoint(x: x(ink.words[slot].start) + 1, y: size.height - 4))
            line.addLine(to: CGPoint(x: x(ink.words[slot].end), y: size.height - 4))
            context.stroke(line, with: .color(Ink.unsure), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [0.01, 5.5]))
        }

        // Das Lineal selbst: schmale Kante mit Griff.
        let edge = layout.edge(row: index, progress: progress)
        if showsRuler && edge.isHere {
            let at = x(edge.x)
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
