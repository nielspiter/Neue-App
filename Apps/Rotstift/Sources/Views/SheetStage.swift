import SwiftUI
import PhotoCore

// Das Heftblatt als ein großes Bild von Rand zu Rand (neue Gestaltung von „Heute“): Die Zeichen stehen im linken Rand des Papiers,
// unten liegt eine Karte darüber. Farben, Marker und Striche sind dieselben wie in `SheetPage`.

// MARK: - Platzrechnung

/// Was auf einer Seite beschrieben ist, in Anteilen 0…1 der Seite.
struct SheetBounds: Equatable {
    /// Höhen der Antwortzeilen von oben nach unten; leer bei freiem Text ohne Stellen.
    let lines: [Double]
    let gap: Double
    let top: Double
    let bottom: Double
    /// Hier beginnt links die Handschrift, hier endet rechts die längste Zeile.
    let start: Double
    let end: Double

    /// Luft über und unter einer Zeile, in Zeilenabständen.
    static let above = 0.58
    static let below = 0.5

    init(marks: [PhotoMark], written: CGRect, solved: [Int: String] = [:]) {
        gap = SheetCrop.rowGap(marks)
        lines = SheetBounds.groups(marks).compactMap { $0.first?.y }
        start = min(max(Double(written.minX), 0), 0.4)
        let answers: Double = marks.map(\.xEnd).max() ?? 0
        let room: Double = solved.isEmpty ? 0 : answers + SheetCrop.solvedAir(solved)
        end = min(max(Double(written.maxX), answers, room, start + 0.3), 1)
        if let first = lines.first, let last = lines.last {
            top = max(first - gap * SheetBounds.above, 0)
            bottom = min(last + gap * SheetBounds.below, 1)
        } else {
            top = min(max(Double(written.minY), 0), 0.9)
            bottom = min(max(Double(written.maxY), top + 0.05), 1)
        }
    }

    /// Stellen, die auf derselben Heftzeile stehen, gehören zusammen.
    static func groups(_ marks: [PhotoMark]) -> [[PhotoMark]] {
        let sorted: [PhotoMark] = marks.sorted { $0.y < $1.y }
        var result: [[PhotoMark]] = []
        for mark in sorted {
            if let first = result.last?.first, mark.y - first.y < WordFinder.sameLine {
                result[result.count - 1].append(mark)
            } else {
                result.append([mark])
            }
        }
        return result.map { line in line.sorted { $0.x < $1.x } }
    }
}

/// Wie groß die Seite gezeigt wird und welcher Teil davon: so groß wie möglich, aber alle Zeilen ganz. Sind es dafür zu viele,
/// bleiben die Zeilen um die wartende Frage.
struct SheetFit: Equatable {
    /// Größe der ganzen Seite in Punkten.
    let page: CGSize
    /// Der Punkt der Seite, der links oben im Bild liegt.
    let origin: CGPoint
    /// Zeilen, die keinen Platz haben.
    let hidden: Int
    /// Hier endet die letzte ganze Zeile, wenn darunter noch weitere kämen; sonst `nil`.
    var cut: CGFloat?

    /// Platz für die Zeichen links vor der Handschrift.
    static let lead: CGFloat = 50
    /// Luft zwischen dem Kopf und der ersten Zeile.
    static let topAir: CGFloat = 10
    /// Luft zwischen der letzten Zeile und der Karte.
    static let bottomAir: CGFloat = 4
    /// So weit liegt die Karte über dem Blatt.
    static let cover: CGFloat = 26
    /// Platz für „Rest der Arbeit ansehen“ oder die Seitenzahl.
    static let label: CGFloat = 38
    /// Höher wird keine Zeile, sonst wirken zwei Aufgaben riesig.
    static let tallestRow: CGFloat = 64

    /// Breite der Seite: höchstens so, dass die längste Zeile ganz zu sehen ist, und mindestens (fast) von Rand zu Rand.
    static func widths(_ bounds: SheetBounds, ratio: CGFloat, width: CGFloat) -> (least: CGFloat, most: CGFloat) {
        let room: CGFloat = max(width - lead, 1)
        let whole: CGFloat = room / CGFloat(max(1 - bounds.start, 0.3))
        var most: CGFloat = room / CGFloat(max(bounds.end - bounds.start, 0.3))
        if !bounds.lines.isEmpty { most = min(most, tallestRow / max(CGFloat(bounds.gap) * ratio, 0.001)) }
        return (least: whole * 0.78, most: max(most, whole))
    }

    /// `ratio`: Höhe der Seite je Breite. `focus`: Höhe der Zeile, um die es geht. `extra`: unten zusätzlich frei.
    static func make(_ bounds: SheetBounds, ratio: CGFloat, size: CGSize, focus: Double? = nil, extra: CGFloat = 0) -> SheetFit {
        let limits = widths(bounds, ratio: ratio, width: size.width)
        let room: CGFloat = max(size.height - topAir - cover - bottomAir - extra, 30)
        let span: CGFloat = max(CGFloat(bounds.bottom - bounds.top) * ratio, 0.01)
        let wanted: CGFloat = room / span
        if wanted >= limits.least || bounds.lines.count < 3 {
            let width: CGFloat = min(max(wanted, limits.least), limits.most)
            return place(top: bounds.top, width: width, bounds: bounds, ratio: ratio, hidden: 0)
        }
        let left: CGFloat = max(room - (extra > 0 ? 0 : label), 30)
        let capacity: Double = Double(left / max(limits.least * ratio, 1))
        let rows: ClosedRange<Int> = window(bounds, focus: focus, capacity: capacity)
        let shown: CGFloat = max(CGFloat(height(bounds, rows)) * ratio, 0.01)
        let width: CGFloat = min(max(left / shown, limits.least), limits.most)
        let top: Double = max(bounds.lines[rows.lowerBound] - bounds.gap * SheetBounds.above, 0)
        var fit = place(top: top, width: width, bounds: bounds, ratio: ratio, hidden: bounds.lines.count - rows.count)
        if rows.upperBound < bounds.lines.count - 1 {
            let end: Double = bounds.lines[rows.upperBound] + bounds.gap * SheetBounds.below
            fit.cut = CGFloat(end) * fit.page.height - fit.origin.y
        }
        return fit
    }

    private static func place(top: Double, width: CGFloat, bounds: SheetBounds, ratio: CGFloat, hidden: Int) -> SheetFit {
        let page = CGSize(width: width, height: width * ratio)
        let origin = CGPoint(x: CGFloat(bounds.start) * page.width - lead, y: CGFloat(top) * page.height - topAir)
        return SheetFit(page: page, origin: origin, hidden: hidden)
    }

    private static func height(_ bounds: SheetBounds, _ rows: ClosedRange<Int>) -> Double {
        bounds.lines[rows.upperBound] - bounds.lines[rows.lowerBound] + bounds.gap * (SheetBounds.above + SheetBounds.below)
    }

    /// Von oben so viele Zeilen wie passen; steht die Frage weiter unten, rückt der Ausschnitt bis eine Zeile hinter sie.
    static func window(_ bounds: SheetBounds, focus: Double?, capacity: Double) -> ClosedRange<Int> {
        let count: Int = bounds.lines.count
        guard count > 1 else { return 0...0 }
        var place: Int = 0
        if let focus, let found = bounds.lines.lastIndex(where: { $0 <= focus + 0.0001 }) { place = found }
        let last: Int = min(place + 1, count - 1)
        var from: Int = 0
        while from < place, height(bounds, from...last) > capacity { from += 1 }
        var to: Int = place
        while to + 1 < count, height(bounds, from...(to + 1)) <= capacity { to += 1 }
        return from...to
    }

    /// Höher darf das Bild nicht werden: Dort endet das Papier.
    static func tallest(_ bounds: SheetBounds, ratio: CGFloat, width: CGFloat) -> CGFloat {
        let most: CGFloat = widths(bounds, ratio: ratio, width: width).most
        return CGFloat(1 - bounds.top) * most * ratio + topAir
    }

    /// Genau so hoch wie alle Zeilen.
    static func natural(_ bounds: SheetBounds, ratio: CGFloat, width: CGFloat) -> CGFloat {
        let most: CGFloat = widths(bounds, ratio: ratio, width: width).most
        return CGFloat(bounds.bottom - bounds.top) * most * ratio + topAir + bottomAir + cover
    }

    /// Nahaufnahme nur der Antwort; `nil`, wenn sie dafür zu lang ist.
    static func closeUp(_ mark: PhotoMark, among all: [PhotoMark]) -> CGRect? {
        guard let marker = SheetCrop.marker(for: mark, among: all), marker.width <= 0.3 else { return nil }
        let width: CGFloat = max(marker.width + 0.012, 0.12)
        let height: CGFloat = marker.height + 0.01
        let x: CGFloat = max(0, min(marker.minX - 0.006, 1 - width))
        let y: CGFloat = max(0, min(marker.minY - 0.005, 1 - height))
        return CGRect(x: x, y: y, width: width, height: height)
    }
}

extension UIImage {
    /// Höhe je Breite; ohne Bild wie eine Heftseite.
    var sheetRatio: CGFloat { size.width > 0 && size.height > 0 ? size.height / size.width : 4.0 / 3.0 }
}

// MARK: - Blatt

/// Eine Seite des Blatts von Rand zu Rand mit Zeichen und Markern.
struct SheetStage: View {
    let image: UIImage
    /// Alle bekannten Stellen der Seite: Sie bestimmen den Ausschnitt.
    let marks: [PhotoMark]
    /// Im Foto gefundene Fehlerwörter eines freien Textes; sie verschieben den Ausschnitt nicht.
    var words: [PhotoMark] = []
    /// Nur diese Stelle bekommt ein Zeichen (eine unsichere Lesung).
    var only: Int?
    /// Aufgabe, deren Zeile immer zu sehen ist.
    var focus: Int?
    var solved: [Int: String] = [:]
    /// „Seite 1 von 2“.
    var pageLabel: String?
    /// „Beispiel“: dunkles Schild auf dem Blatt. Das Blatt gehört dann niemandem, „Rest der Arbeit ansehen“ entfällt.
    var exampleLabel: String?
    var onMarkTap: ((Int) -> Void)?

    static func bounds(_ image: UIImage, marks: [PhotoMark], solved: [Int: String] = [:]) -> SheetBounds {
        SheetBounds(marks: marks, written: SheetImages.written(image, marks: marks), solved: solved)
    }

    private var drawn: [PhotoMark] {
        let all: [PhotoMark] = words.isEmpty ? marks : words
        guard let only else { return all }
        return all.filter { $0.task == only }
    }

    var body: some View {
        GeometryReader { geo in
            if geo.size.width > SheetFit.lead, geo.size.height > 1 { layers(geo.size, fit: fit(geo.size)) }
        }
    }

    private func fit(_ size: CGSize) -> SheetFit {
        let line: Double? = marks.first { $0.task == focus }?.y
        return SheetFit.make(SheetStage.bounds(image, marks: marks, solved: solved), ratio: image.sheetRatio, size: size, focus: line,
                             extra: pageLabel == nil && exampleLabel == nil ? 0 : SheetFit.label)
    }

    private func layers(_ size: CGSize, fit: SheetFit) -> some View {
        ZStack(alignment: .topLeading) {
            paper(size, fit: fit)
            signs(size, fit: fit)
            labels(hidden: fit.hidden)
                .padding(.horizontal, Raster.side)
                .padding(.bottom, SheetFit.cover + 6)
                .frame(width: size.width, height: size.height, alignment: .bottom)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .clipped()
    }

    // MARK: Papier

    private func paper(_ size: CGSize, fit: SheetFit) -> some View {
        let page: CGSize = fit.page
        let area = CGRect(x: fit.origin.x / page.width, y: fit.origin.y / page.height,
                          width: size.width / page.width, height: size.height / page.height)
        return ZStack(alignment: .topLeading) {
            Color.ground
            SheetPicture(image: image, area: area, page: page)
            edges(size, fit: fit)
            ForEach(drawn.filter { isShown($0, fit: fit) }) { mark in marker(mark, area: area, page: page, size: size) }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .compositingGroup()
        .clipped()
    }

    /// Keine harte Fotokante: Oben und dort, wo die Seite schmaler ist als das Bild, läuft das Papier weich aus.
    private func edges(_ size: CGSize, fit: SheetFit) -> some View {
        let clear: Color = Color.ground.opacity(0)
        let left: CGFloat = -fit.origin.x
        let right: CGFloat = fit.page.width - fit.origin.x
        let bottom: CGFloat = fit.page.height - fit.origin.y
        let soft: CGFloat = 14
        return ZStack(alignment: .topLeading) {
            VStack(spacing: 0) {
                Color.ground.frame(height: 4)
                LinearGradient(colors: [Color.ground, clear], startPoint: .top, endPoint: .bottom).frame(height: 6)
            }
            if left > 0 {
                LinearGradient(colors: [Color.ground, clear], startPoint: .leading, endPoint: .trailing)
                    .frame(width: soft, height: size.height).offset(x: left)
            }
            if right < size.width {
                LinearGradient(colors: [clear, Color.ground], startPoint: .leading, endPoint: .trailing)
                    .frame(width: soft, height: size.height).offset(x: right - soft)
            }
            if bottom < size.height {
                LinearGradient(colors: [clear, Color.ground], startPoint: .top, endPoint: .bottom)
                    .frame(width: size.width, height: soft).offset(y: bottom - soft)
            }
            if let cut = fit.cut, cut < size.height { afterLastRow(size, cut: cut) }
        }
    }

    /// Unter der letzten ganzen Zeile läuft das Papier aus: Keine Aufgabe steht halb hinter der Karte.
    private func afterLastRow(_ size: CGSize, cut: CGFloat) -> some View {
        let soft: CGFloat = 8
        return VStack(spacing: 0) {
            LinearGradient(colors: [Color.ground.opacity(0), Color.ground], startPoint: .top, endPoint: .bottom).frame(height: soft)
            Color.ground.frame(height: max(size.height - cut, 0))
        }
        .frame(width: size.width)
        .offset(y: cut - soft / 2)
    }

    private func isShown(_ mark: PhotoMark, fit: SheetFit) -> Bool {
        guard let cut = fit.cut else { return true }
        // Stellen derselben Zeile liegen oft etwas versetzt: Ist die erste zu sehen, sind es alle.
        let row: [PhotoMark] = marks.filter { abs($0.y - mark.y) <= 0.022 } + [mark]
        let top: CGFloat = CGFloat(row.map(\.y).min() ?? mark.y)
        return top * fit.page.height - fit.origin.y < cut
    }

    /// Diese Stelle gehört zur Frage in der Karte.
    private func isAsked(_ mark: PhotoMark) -> Bool {
        mark.task == focus && solved[mark.task] == nil && (mark.kind == .cross || mark.kind == .half)
    }

    @ViewBuilder private func marker(_ mark: PhotoMark, area: CGRect, page: CGSize, size: CGSize) -> some View {
        if let part = SheetCrop.marker(for: mark, among: words.isEmpty ? marks : words) {
            let rect = CGRect(x: (part.minX - area.minX) * page.width, y: (part.minY - area.minY) * page.height,
                              width: part.width * page.width, height: part.height * page.height)
            if let answer = solved[mark.task] {
                StrikeLine(rect: rect)
                SolvedAnswer(text: answer, rect: rect)
            } else if mark.kind == .question {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .strokeBorder(Color.ink, style: StrokeStyle(lineWidth: 2, dash: [5, 3.6]))
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
            } else {
                MarkerPatch(image: image, area: area, page: page, size: size, rect: rect, radius: min(rect.height * 0.14, 8))
                if isAsked(mark) {
                    // Derselbe kräftige Rand wie am leeren Feld in der Karte.
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .strokeBorder(Color.ink, lineWidth: 2.5)
                        .frame(width: rect.width + 8, height: rect.height + 4)
                        .offset(x: rect.minX - 4, y: rect.minY - 2)
                }
            }
        }
    }

    // MARK: Zeichen

    private func signs(_ size: CGSize, fit: SheetFit) -> some View {
        let lines: [[PhotoMark]] = SheetBounds.groups(drawn)
        let all: [CGFloat] = lines.map { CGFloat($0.first?.y ?? 0) * fit.page.height - fit.origin.y }
        let gap: CGFloat = PhotoMarkLayout.spacing(all)
        let glyph: CGFloat = PhotoMarkLayout.size(spacing: gap, wanted: 28)
        let row: CGFloat = min(max(gap, 44), 64)
        return ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
            if all[index] > 0, all[index] < (fit.cut ?? size.height) {
                group(line, glyph: glyph).position(x: SheetFit.lead / 2, y: all[index])
                if let onMarkTap, let target = SheetStage.target(line) {
                    Button { Haptics.tick(); onMarkTap(target) } label: {
                        Color.clear.frame(width: size.width, height: row).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .position(x: size.width / 2, y: all[index])
                }
            }
        }
        .accessibilityHidden(true)
    }

    /// Mehrere Aufgaben in einer Zeile: Antippen führt zur ersten, bei der noch etwas offen ist.
    static func target(_ line: [PhotoMark]) -> Int? {
        (line.first { $0.kind != .check } ?? line.first)?.task
    }

    private func group(_ line: [PhotoMark], glyph: CGFloat) -> some View {
        let size: CGFloat = SheetPage.groupSize(count: line.count, wanted: glyph)
        return HStack(spacing: 2) {
            ForEach(line) { mark in
                MarginGlyph(sign: solved[mark.task] == nil ? MarginSign(mark.kind) : .right, size: size)
                    .overlay {
                        if isAsked(mark), size > PhotoMarkLayout.dot { Circle().strokeBorder(Color.ink, lineWidth: 2.5).padding(-3) }
                    }
            }
        }
    }

    // MARK: Beschriftung

    @ViewBuilder private func labels(hidden: Int) -> some View {
        HStack(spacing: 8) {
            if let exampleLabel { exampleSign(exampleLabel) } else if let pageLabel { capsule(pageLabel, chevron: false) }
            Spacer(minLength: 0)
            if hidden > 0, exampleLabel == nil { capsule(T("result.rest"), chevron: true) }
        }
        .allowsHitTesting(false)
    }

    private func exampleSign(_ text: String) -> some View {
        Text(text).font(.system(size: 15, weight: .semibold)).lineLimit(1)
            .foregroundStyle(Color.onInk)
            .padding(.horizontal, 12)
            .frame(height: 30)
            .background(Color.ink, in: Capsule())
    }

    private func capsule(_ text: String, chevron: Bool) -> some View {
        HStack(spacing: 6) {
            Text(text).font(.system(size: 13, weight: .semibold)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
            if chevron { Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)) }
        }
        .foregroundStyle(Color.ink)
        .padding(.horizontal, 12)
        .frame(height: 30)
        .background(Color.surface, in: Capsule())
        .overlay { Capsule().strokeBorder(Color.hairline, lineWidth: 1) }
    }
}

// MARK: - Alle Seiten

/// Das Blatt auf „Heute“: eine Seite, bei mehreren zum Wischen. Antippen öffnet die Arbeit, eine Zeile mit Zeichen gleich ihre Frage.
struct TodayPhoto: View {
    let source: SheetSource
    var only: Int?
    var focus: Int?
    var solved: [Int: String] = [:]
    /// Freier Text: Die Fehlerwörter sucht das iPhone im Foto.
    var review: TextReview?
    var onMarkTap: ((Int) -> Void)?
    let onOpen: () -> Void
    @State private var found: [Int: [PhotoMark]] = [:]
    @State private var selection = 0

    private var startPage: Int { TodayPhoto.startPage(source, focus: focus) }

    /// Seite, auf der die wartende Frage steht; sonst die erste.
    static func startPage(_ source: SheetSource, focus: Int?) -> Int {
        guard let focus, let mark = source.mark(for: focus) else { return 0 }
        return mark.page
    }

    var body: some View {
        pages
            .onAppear { selection = startPage }
            .onChange(of: startPage) { _, page in selection = page }
            .task(id: source.images.count) { await findWords() }
            .contentShape(Rectangle())
            .onTapGesture(perform: onOpen)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("source.open"))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { onOpen() }
    }

    @ViewBuilder private var pages: some View {
        if source.images.count > 1 {
            TabView(selection: $selection) {
                ForEach(source.images.indices, id: \.self) { index in page(index).tag(index) }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        } else if !source.images.isEmpty {
            page(0)
        }
    }

    private func page(_ index: Int) -> some View {
        let count: Int = source.images.count
        return SheetStage(image: source.images[index], marks: source.marks(onPage: index), words: found[index] ?? [], only: only,
                          focus: focus, solved: solved, pageLabel: count > 1 ? T("source.page", index + 1, count) : nil,
                          onMarkTap: review == nil ? onMarkTap : nil)
    }

    private func findWords() async {
        guard let review, source.marks.isEmpty else { return }
        for (index, image) in source.images.enumerated() where found[index] == nil {
            let marks: [PhotoMark] = await WordFinder.marks(in: image, review: review, page: index)
            guard !Task.isCancelled else { return }
            found[index] = marks
        }
    }
}
