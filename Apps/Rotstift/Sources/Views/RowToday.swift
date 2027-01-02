import SwiftUI
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): zuerst der Stand, dann die eine Zeile, um die es geht, groß aus dem Foto, darunter
// die übrigen Zeilen. Kopf, Hauptknopf und alle Entscheidungen kommen aus `HomeView`.

// MARK: - Zeilen des Blatts

/// Welche Zeilen des Fotos gezeigt werden. Ausgeschnitten wird nur, wenn jede Aufgabe eine sichere Stelle hat; sonst gibt es keinen
/// Plan, und „Heute“ zeigt das Foto wie bisher.
struct RowPlan: Equatable {
    /// Bis hierhin stehen alle Zeilen da.
    static let most = 7
    /// Bei mehr Aufgaben nur noch so viele, mit einem Weg zum Rest.
    static let shortened = 6
    /// Enger stehende Zeilen lassen sich nicht sauber trennen (Anteil der Seitenhöhe).
    static let smallestGap = 0.035

    /// Die Zeile, um die es gerade geht.
    let focus: PhotoMark
    /// Alle Zeilen der Seite von oben nach unten.
    let all: [PhotoMark]
    /// Die gezeigten Zeilen, immer mit `focus`.
    let shown: Range<Int>

    var hidden: Int { all.count - shown.count }
    var rows: [PhotoMark] { Array(all[shown]) }

    /// Die übrigen Zeilen in Blöcken, die auf dem Blatt zusammenhängen: was über der einen Zeile steht und was darunter.
    var rest: [[PhotoMark]] {
        let above = rows.filter { $0.y < focus.y }
        let below = rows.filter { $0.y > focus.y }
        return [above, below].filter { !$0.isEmpty }
    }

    static func make(_ analysis: CorrectionAnalysis, source: SheetSource, focus index: Int) -> RowPlan? {
        guard !analysis.isOpenWork, source.images.count == 1 else { return nil }
        let expected: Int = analysis.tasks.filter { !$0.excluded }.count
        return make(source.marks, expected: expected, focus: index)
    }

    /// `expected`: so viele Aufgaben müssen eine Stelle haben, sonst fehlte eine Zeile, ohne dass es jemand merkt.
    static func make(_ marks: [PhotoMark], expected: Int, focus index: Int) -> RowPlan? {
        let all: [PhotoMark] = marks.sorted { $0.y < $1.y }
        guard all.count == expected, all.count >= 2, all.allSatisfy({ $0.page == 0 && $0.xEnd > $0.x }) else { return nil }
        guard let place = all.firstIndex(where: { $0.task == index }) else { return nil }
        let gaps: [Double] = zip(all.dropFirst(), all).map { $0.y - $1.y }
        let sorted: [Double] = gaps.sorted()
        let middle: Double = sorted[sorted.count / 2]
        // Zwei Aufgaben nebeneinander oder eine verrutschte Stelle: Der Abstand fällt aus der Reihe.
        guard let least = sorted.first, least >= smallestGap, least >= middle * 0.6 else { return nil }
        return RowPlan(focus: all[place], all: all, shown: window(count: all.count, focus: place))
    }

    static func window(count: Int, focus: Int) -> Range<Int> {
        guard count > most else { return 0..<count }
        let start: Int = max(0, min(focus, count - shortened))
        return start..<(start + shortened)
    }

    /// Zum Vergleichen der Ziffern genügen die Zeilen rund um die fragliche; so viele, dass keine vom Knopf angeschnitten wird.
    static func near(_ rows: [PhotoMark], focus: PhotoMark, most: Int) -> [PhotoMark] {
        guard rows.count > most, most > 0, let place = rows.firstIndex(where: { $0.task == focus.task }) else { return rows }
        let start: Int = max(0, min(place - most / 2, rows.count - most))
        return Array(rows[start..<(start + most)])
    }

    static func rowsToCompare(screenHeight: CGFloat) -> Int {
        if screenHeight < 700 { return 4 }
        return screenHeight < 880 ? 5 : most
    }

    /// Ausschnitt eines Blocks: die Breite gilt für alle Zeilen der Seite, damit jede gleich groß geschrieben ist.
    /// `start`: hier beginnt die Handschrift; dann stehen die Zeichen direkt vor ihrer Zeile, gleich groß geschrieben.
    static func area(of rows: [PhotoMark], among all: [PhotoMark], left: Double, start: Double? = nil) -> CGRect {
        var page: CGRect = SheetCrop.area(of: all, left: left)
        if let start, start > Double(page.minX) {
            page.origin.x = CGFloat(min(start, 0.4))
            page.size.width = min(page.width, 1 - page.minX)
        }
        guard let first = rows.first, let last = rows.last else { return page }
        let top: CGFloat = SheetCrop.line(of: first, among: all).minY
        let bottom: CGFloat = SheetCrop.line(of: last, among: all).maxY
        return CGRect(x: page.minX, y: top, width: page.width, height: bottom - top)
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

// MARK: - Seite

struct RowToday: View {
    let analysis: CorrectionAnalysis
    let understood: Bool
    let source: SheetSource
    let plan: RowPlan
    let onThink: () -> Void
    let onRead: () -> Void
    let onOpen: () -> Void
    let onChoose: (String) -> Void

    private var screenHeight: CGFloat { UIScreen.main.bounds.height }
    private var isSmall: Bool { screenHeight < 700 }
    /// Kleinere iPhones: das Blatt etwas schmaler, damit alle Zeilen über dem Knopf stehen.
    private var sheetInset: CGFloat { screenHeight < 880 ? 50 : 30 }
    @State private var isTyping = false
    private var task: TaskResult { analysis.tasks[plan.focus.task] }
    private var isReading: Bool { task.needsCheck }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isReading { readingPart } else { questionPart }
            if plan.hidden > 0 {
                Button { Haptics.tick(); onOpen() } label: { MarginLinkLabel(title: T("result.rest")) }
                    .buttonStyle(.plain)
                    .padding(.horizontal, Raster.side)
            }
        }
    }

    private func heading(_ title: String, detail: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).sized(isSmall ? 28 : 34, .bold).foregroundStyle(Color.ink).wraps()
                .accessibilityAddTraits(.isHeader)
            if let detail { Text(detail).sized(15).foregroundStyle(Color.subtleText).wraps() }
        }
        .padding(.horizontal, Raster.side)
        .padding(.top, isSmall ? 0 : 10)
        .padding(.bottom, isSmall ? 4 : 14)
    }

    // MARK: Eine Frage wartet

    @ViewBuilder private var questionPart: some View {
        let question: String = HomeView.question(task)
        heading(HomeView.headline(analysis, understood: understood), detail: HomeView.legend(analysis, understood: understood))
        Button { Haptics.tick(); onThink() } label: {
            VStack(alignment: .leading, spacing: 0) {
                SheetLine(source: source, mark: plan.focus)
                Text(question.keepingSums).sized(isSmall ? 18 : 21, .semibold).foregroundStyle(Color.ink)
                    .multilineTextAlignment(.leading).wraps()
                    .padding(.horizontal, Raster.side)
                    .padding(.top, isSmall ? 4 : 8)
                // Auf dem kleinen iPhone steht die Rechnung nur in der Zeile darüber, sonst passte das Blatt nicht darunter.
                if !isSmall, AnswerCheck.expected(for: task) != nil {
                    EmptyAnswer(sum: task.question)
                        .padding(.horizontal, Raster.side)
                        .padding(.top, 10)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(task.label + ". " + question)
        Text(T("home.rest")).sized(15, .semibold).foregroundStyle(Color.ink).wraps()
            .accessibilityAddTraits(.isHeader)
            .padding(.horizontal, Raster.side)
            .padding(.top, isSmall ? 10 : 14)
        VStack(spacing: 0) {
            ForEach(plan.rest, id: \.first?.task) { block in sheet(block, marks: block) }
        }
        .padding(.top, 2)
    }

    // MARK: Eine Stelle ist nicht sicher gelesen

    @ViewBuilder private var readingPart: some View {
        let read: String? = ReadingChoice.read(for: task)
        let state: String = HomeView.headline(analysis, understood: understood)
        heading(OpenCheckCard.neutral(task).title.keepingSums, detail: task.label + " · " + state)
        Button { Haptics.tick(); onRead() } label: { unclear }
            .buttonStyle(.plain)
            .accessibilityLabel([task.label, hint].filter { !$0.isEmpty }.joined(separator: ". "))
        if let read {
            HStack(spacing: 12) {
                Button(T("open.is.yes")) { onChoose(read) }.buttonStyle(AnswerButtonStyle())
                Button(T("open.is.no")) { isTyping = true }.buttonStyle(AnswerButtonStyle())
            }
            .modifier(WrittenEntry(isShown: $isTyping, isNumber: comparesDigits, onDone: onChoose))
            .padding(.horizontal, Raster.side)
            .padding(.top, isSmall ? 10 : 14)
        }
        // Nur die fragliche Stelle ist umrahmt, wie in `ReadingFlow`: Alle anderen Zeichen würden ablenken.
        sheet(RowPlan.near(plan.rows, focus: plan.focus, most: RowPlan.rowsToCompare(screenHeight: screenHeight)), marks: [plan.focus],
              showsSigns: false)
            .padding(.top, isSmall ? 6 : 12)
    }

    private var comparesDigits: Bool { OpenCheckCard.comparesDigits(ReadingChoice.options(for: task)) }

    /// Neben der Nahaufnahme: was beim Entscheiden hilft, nie die andere Lesart.
    private var hint: String { comparesDigits ? T("open.compare.sheet") : OpenCheckCard.neutral(task).detail }

    @ViewBuilder private var unclear: some View {
        let detail: String = hint
        if let area = RowPlan.closeUp(plan.focus, among: plan.all) {
            HStack(spacing: 18) {
                AnswerPhoto(image: source.images[plan.focus.page], area: area)
                    .frame(width: isSmall ? 140 : 172)
                Text(detail).sized(17, .semibold).foregroundStyle(Color.ink)
                    .multilineTextAlignment(.leading).wraps()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, Raster.side)
            .contentShape(Rectangle())
        } else {
            VStack(alignment: .leading, spacing: 6) {
                SheetLine(source: source, mark: plan.focus)
                if !detail.isEmpty {
                    Text(detail).sized(17, .semibold).foregroundStyle(Color.ink)
                        .multilineTextAlignment(.leading).wraps()
                        .padding(.horizontal, Raster.side)
                }
            }
            .contentShape(Rectangle())
        }
    }

    // MARK: Zeilen aus dem Foto

    private func sheet(_ rows: [PhotoMark], marks: [PhotoMark], showsSigns: Bool = true) -> some View {
        let image: UIImage = source.images[plan.focus.page]
        let left: Double = SheetImages.sheetLeft(image, marks: plan.all)
        let start: Double = SheetImages.leftEdge(image, marks: plan.all)
        return SheetPage(image: image, marks: marks, area: RowPlan.area(of: rows, among: plan.all, left: left, start: start),
                         showsSigns: showsSigns)
            .padding(.trailing, sheetInset)
            .contentShape(Rectangle())
            .onTapGesture(perform: onOpen)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("source.open"))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { onOpen() }
    }
}

/// „7 · 8 =“ und das leere Feld dahinter. Antippen öffnet die Denkfrage; eine Lösung steht hier nie.
private struct EmptyAnswer: View {
    let sum: String

    var body: some View {
        HStack(spacing: 12) {
            Text(sum.keepingSums).sized(28, .light).foregroundStyle(Color.ink).lineLimit(1).minimumScaleFactor(0.5)
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.ink, lineWidth: 2)
                .frame(width: 88, height: 50)
        }
    }
}

/// Die unsichere Antwort ganz nah, gestrichelt umrahmt wie auf dem Blatt.
private struct AnswerPhoto: View {
    let image: UIImage
    let area: CGRect

    var body: some View {
        // `SheetPage` lässt links Platz für die Zeichen; hier gibt es keine.
        SheetPage(image: image, marks: [], area: area, showsSigns: false, bleeds: true)
            .padding(.leading, -Raster.margin)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color.ink, style: StrokeStyle(lineWidth: 3, dash: [11, 7]))
            }
    }
}

/// „Ja“ oder „Nein, anders“: umrandet wie das leere Feld, damit klar ist, dass man sie antippen kann.
private struct AnswerButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .sized(20, .semibold)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .foregroundStyle(Color.ink)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(configuration.isPressed ? Color.boxRight : Color.ground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Color.ink, lineWidth: 2))
            .contentShape(Rectangle())
    }
}
