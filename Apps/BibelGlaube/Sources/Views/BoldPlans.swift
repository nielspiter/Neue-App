import SwiftUI
import SwiftData
import UIKit
import PhotoCore

// „Pläne“ in der neuen Gestaltung (`LookVariant.bold`): die Zahlen zum Plan, das Buch mit seiner Beschriftung und die Seite „Abgeschlossen“.

/// Was am Buch steht. Reine Rechnung, getestet.
struct PlanFacts: Equatable {
    /// Der nächste offene Tag (0-basiert); bei einem fertigen Plan der letzte.
    let day: Int
    let done: Int
    /// Tage nach dem blauen Blatt, solange der heutige Tag dran ist; sonst alle, die noch kommen.
    let toCome: Int
    /// Wort am blauen Blatt: „Heute“, „Morgen“ oder „Tag 6“; `nil` = kein blaues Blatt.
    let nowTitle: String?
    /// Letzter Tag des Plans.
    let end: Date

    init(_ progress: PlanProgress, now: Date, calendar: Calendar = TextLanguage.calendar) {
        let isDue = progress.isDue(now: now, calendar: calendar)
        day = progress.currentDay ?? max(0, progress.length - 1)
        done = progress.doneCount
        toCome = isDue ? PlanStand.toCome(length: progress.length, done: progress.doneCount) : max(0, progress.length - progress.doneCount)
        nowTitle = isDue ? T("tab.today") : PlanRow.rows(progress, now: now, calendar: calendar).last?.title
        let start = calendar.startOfDay(for: progress.startDate)
        end = calendar.date(byAdding: .day, value: max(0, progress.length - 1), to: start) ?? start
    }

    /// Ein fertiger Plan: alles golden.
    init(finished length: Int) {
        day = max(0, length - 1)
        done = length
        toCome = 0
        nowTitle = nil
        end = .distantPast
    }
}

/// Umriss des Fächers im Planbuch, aus der Blattkarte gerechnet: die Spitze jedes Blatts und je Punkt Breite die Oberkante.
/// In Punkten des Bildes (393 × 256).
final class PlanBookOutline: Sendable {
    let tips: [CGPoint]
    /// Oberkante je Punkt Breite; `.infinity`, wo kein Blatt steht.
    let top: [CGFloat]

    init(tips: [CGPoint], top: [CGFloat]) {
        self.tips = tips
        self.top = top
    }

    private static let cache = NSCache<NSNumber, PlanBookOutline>()

    /// Schon einmal gerechnet?
    static func known(_ count: Int) -> PlanBookOutline? { cache.object(forKey: NSNumber(value: count)) }

    /// Liest die Karte einmal durch (im Hintergrund aufrufen).
    static func load(_ count: Int) -> PlanBookOutline? {
        if let ready = known(count) { return ready }
        guard count > 0, let map = PlanBook.map(count) else { return nil }
        let width = PlanBook.pixelWidth
        var found = [CGPoint?](repeating: nil, count: count)
        var top = [CGFloat](repeating: .infinity, count: width / 3)
        map.withUnsafeBufferPointer { numbers in
            for y in 0..<PlanBook.pixelHeight {
                let row = y * width
                for x in 0..<width {
                    let number = Int(numbers[row + x])
                    if number == 0 || number > count { continue }
                    if found[number - 1] == nil { found[number - 1] = CGPoint(x: CGFloat(x) / 3, y: CGFloat(y) / 3) }
                    let column = min(x / 3, top.count - 1)
                    if top[column] == .infinity { top[column] = CGFloat(y) / 3 }
                }
            }
        }
        // Bei ungerader Anzahl steht das mittlere Blatt auf der Kante und kann fehlen: Dann gilt sein Nachbar.
        var tips: [CGPoint] = []
        for index in 0..<count {
            let near = found[index] ?? tips.last ?? found.compactMap { $0 }.first
            guard let near else { return nil }
            tips.append(near)
        }
        let outline = PlanBookOutline(tips: tips, top: top)
        cache.setObject(outline, forKey: NSNumber(value: count))
        return outline
    }
}

/// Wo die drei Beschriftungen am Buch stehen: links, was gelesen ist, am blauen Blatt „Heute“, rechts, was noch kommt. Jede steht über
/// dem Umriss der Blätter, keine berührt eine andere. Reine Rechnung, getestet.
struct PlanBookLabels: Equatable {
    var read: CGRect?
    var now: CGRect?
    var toCome: CGRect?

    /// Seitenrand und Abstand zwischen zwei Beschriftungen.
    static let margin: CGFloat = 24
    static let gap: CGFloat = 6
    /// So weit dürfen Beschriftungen über das Bild hinausragen.
    static let lift: CGFloat = 52

    /// `image`: Lage des Bilds auf der Seite, `slot`: Nummer des blauen Blatts (0-basiert). Maße der Texte, `nil` = steht nicht da.
    static func place(_ outline: PlanBookOutline, image: CGRect, width: CGFloat, slot: Int?, read: CGSize?, now: CGSize?,
                      toCome: CGSize?) -> PlanBookLabels {
        let scale = image.width / PlanBook.size.width
        /// Höchste Stelle der Blätter zwischen zwei Stellen der Seite.
        func roof(_ from: CGFloat, _ to: CGFloat) -> CGFloat {
            let first = max(0, Int(((from - image.minX) / scale).rounded(.down)))
            let last = min(outline.top.count - 1, Int(((to - image.minX) / scale).rounded(.up)))
            guard first <= last else { return .infinity }
            let highest = outline.top[first...last].min() ?? .infinity
            return image.minY + highest * scale
        }
        func side(_ size: CGSize, x: CGFloat, tip: CGPoint?) -> CGRect {
            let edge = image.minY + (tip?.y ?? 0) * scale
            let bottom = min(roof(x, x + size.width), edge) - 4
            return CGRect(x: x, y: bottom - size.height, width: size.width, height: size.height)
        }
        var made = PlanBookLabels()
        made.read = read.map { side($0, x: margin, tip: outline.tips.first) }
        made.toCome = toCome.map { side($0, x: width - margin - $0.width, tip: outline.tips.last) }
        guard let now, let slot, outline.tips.indices.contains(slot) else { return made }

        let tip = outline.tips[slot]
        let x = image.minX + tip.x * scale
        // −1 am linken Rand des Fächers, 1 am rechten: Außen steht das Wort neben seinem Blatt, in der Mitte darüber.
        let half = PlanBook.size.width / 2
        let place = max(-1, min(1, (tip.x - half) / (half * 0.52)))
        func spot(_ shift: CGFloat) -> CGRect {
            let left = min(max(margin, x + shift * now.width - now.width / 2), width - margin - now.width)
            let above = min(roof(left, left + now.width), image.minY + tip.y * scale)
            return CGRect(x: left, y: above - 3 - now.height, width: now.width, height: now.height)
        }
        func touches(_ rect: CGRect, _ other: CGRect?) -> Bool { other.map { rect.insetBy(dx: -gap, dy: -2).intersects($0) } ?? false }
        // Sonst knapp neben die äußere Beschriftung gerückt, solange das Wort noch über seinem Blatt steht.
        func beside(_ left: CGFloat) -> CGRect? {
            guard left >= margin, left + now.width <= width - margin, left <= x - 6, left + now.width >= x + 6 else { return nil }
            return spot((left + now.width / 2 - x) / now.width)
        }
        let afterRead = made.read.flatMap { beside($0.maxX + gap + 0.5) }
        let beforeToCome = made.toCome.flatMap { beside($0.minX - gap - 0.5 - now.width) }
        let spots = [spot(place / 2), spot(0), spot(-place * 0.2)] + [afterRead, beforeToCome].compactMap { $0 }
        let free = spots.first { !touches($0, made.read) && !touches($0, made.toCome) }
        let chosen = free ?? spots[0]
        made.now = chosen
        // Kein Platz daneben: Die äußere Beschriftung rückt über das Wort.
        if touches(chosen, made.read) { made.read?.origin.y = chosen.minY - 2 - (read?.height ?? 0) }
        if touches(chosen, made.toCome) { made.toCome?.origin.y = chosen.minY - 2 - (toCome?.height ?? 0) }
        return made
    }
}

/// Eine Beschriftung aus zwei Zeilen („noch“, „25 Tage“): Die Zeile mit der Zahl ist groß.
struct PlanBookText: Equatable {
    struct Line: Equatable, Hashable {
        let text: String
        let isBig: Bool
    }
    let lines: [Line]
    /// Lange Wörter („Aujourd’hui“) stehen etwas kleiner, damit links und rechts Platz bleibt.
    var widest: CGFloat = .infinity

    init(_ text: String) {
        lines = text.split(separator: "\n").map { Line(text: String($0), isBig: $0.contains(where: \.isNumber)) }
    }

    init(word: String) {
        lines = [Line(text: word, isBig: true)]
        widest = 86
    }

    private static func width(_ line: Line, size: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: line.isBig ? .semibold : .regular)
        return (line.text as NSString).size(withAttributes: [.font: font]).width
    }

    func fontSize(_ line: Line, isLow: Bool) -> CGFloat {
        guard line.isBig else { return isLow ? 14 : 15 }
        let size: CGFloat = isLow ? 19 : 22
        let width = Self.width(line, size: size)
        return width > widest ? max(16, (size * widest / width).rounded(.down)) : size
    }

    static func height(isBig: Bool, isLow: Bool) -> CGFloat { isBig ? (isLow ? 23 : 26) : (isLow ? 17 : 19) }

    func size(isLow: Bool) -> CGSize {
        var width: CGFloat = 0
        var height: CGFloat = 0
        for line in lines {
            width = max(width, Self.width(line, size: fontSize(line, isLow: isLow)))
            height += Self.height(isBig: line.isBig, isLow: isLow)
        }
        return CGSize(width: width.rounded(.up) + 2, height: height)
    }
}

/// Das Planbuch über die ganze Breite mit „4 Tage gelesen“, „Heute“ und „noch 25 Tage“ an seinen Blättern. Reine Zierde für VoiceOver:
/// Der Knopf darum nennt den Stand.
struct PlanBookStage: View {
    let leaves: [PlanBook.Leaf]
    let facts: PlanFacts
    let isLow: Bool
    var showsLabels = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var outline: PlanBookOutline?

    nonisolated static func readText(_ done: Int) -> PlanBookText? {
        done > 0 ? PlanBookText(done == 1 ? T("plans.book.read1") : T("plans.book.read", done)) : nil
    }

    nonisolated static func toComeText(_ days: Int) -> PlanBookText? {
        days > 0 ? PlanBookText(days == 1 ? T("plans.book.toCome1") : T("plans.book.toCome", days)) : nil
    }

    nonisolated static func imageWidth(page: CGFloat, isLow: Bool) -> CGFloat { min(page, isLow ? 320 : 420) }

    var body: some View {
        let lift: CGFloat = showsLabels ? PlanBookLabels.lift : 0
        let page = UIScreen.main.bounds.width
        let imageWidth = Self.imageWidth(page: page, isLow: isLow)
        let imageHeight = imageWidth * PlanBook.size.height / PlanBook.size.width
        Color.clear
            .frame(height: imageHeight + lift)
            .overlay {
                GeometryReader { geo in
                    let image = CGRect(x: (geo.size.width - imageWidth) / 2, y: lift, width: imageWidth, height: imageHeight)
                    ZStack(alignment: .topLeading) {
                        PlanBookPicture(leaves: leaves)
                            .frame(width: imageWidth, height: imageHeight)
                            .position(x: image.midX, y: image.midY)
                        if showsLabels, let shape = outline ?? PlanBookOutline.known(leaves.count) {
                            labels(shape, image: image, width: geo.size.width)
                        }
                    }
                }
            }
            .accessibilityHidden(true)
            .task(id: leaves.count) {
                let count = leaves.count
                let made = await Task.detached(priority: .userInitiated) { PlanBookOutline.load(count) }.value
                guard !Task.isCancelled else { return }
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) { outline = made }
            }
    }

    private func labels(_ shape: PlanBookOutline, image: CGRect, width: CGFloat) -> some View {
        let read = Self.readText(facts.done)
        let toCome = Self.toComeText(facts.toCome)
        let slot = leaves.firstIndex(of: .now)
        let now: PlanBookText? = slot == nil ? nil : facts.nowTitle.map { PlanBookText(word: $0) }
        let placed = PlanBookLabels.place(shape, image: image, width: width, slot: slot, read: read?.size(isLow: isLow),
                                          now: now?.size(isLow: isLow), toCome: toCome?.size(isLow: isLow))
        return ZStack(alignment: .topLeading) {
            label(read, at: placed.read, alignment: .leading, color: Palette.ink)
            label(now, at: placed.now, alignment: .center, color: Palette.accent)
            label(toCome, at: placed.toCome, alignment: .trailing, color: Palette.ink)
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func label(_ text: PlanBookText?, at rect: CGRect?, alignment: HorizontalAlignment, color: Color) -> some View {
        if let text, let rect {
            VStack(alignment: alignment, spacing: 0) {
                ForEach(text.lines, id: \.self) { line in
                    Text(line.text)
                        .font(.system(size: text.fontSize(line, isLow: isLow), weight: line.isBig ? .semibold : .regular))
                        .foregroundStyle(line.isBig ? color : Palette.muted)
                        .lineLimit(1)
                        .frame(height: PlanBookText.height(isBig: line.isBig, isLow: isLow))
                }
            }
            .fixedSize()
            .frame(width: rect.width, height: rect.height, alignment: Alignment(horizontal: alignment, vertical: .center))
            .position(x: rect.midX, y: rect.midY)
        }
    }
}

/// „Abgeschlossen“: alle fertigen Pläne, der neueste zuerst. Tippen öffnet den Durchgang: ansehen, letzten Tag zurücknehmen oder noch
/// einmal beginnen.
struct FinishedPlansPage: View {
    let plans: [PlanEnrollment]
    let onOpen: (String) -> Void

    var body: some View {
        let sorted = plans.sorted { ($0.finishedAt ?? .distantPast) > ($1.finishedAt ?? .distantPast) }
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(sorted) { e in
                    Button { onOpen(e.planID) } label: {
                        LineRow(title: e.plan?.title ?? e.planID,
                                detail: e.finishedAt?.text(Date.FormatStyle(date: .abbreviated, time: .omitted)))
                    }
                    .buttonStyle(.plain)
                    .hairlineBelow()
                }
            }
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .subPage(T("plans.finished"))
    }
}
