import SwiftUI
import PhotoCore

/// „Was steht da?“ in der Elternansicht: Solange eine Stelle unsicher gelesen ist, entscheidet zuerst ein Mensch.
/// Zeigt genau die Heftzeile, die beiden Lesarten oder drei Wege (richtig, falsch, nicht lesbar). Erst danach gibt es Haken,
/// Marker, Punkte und eine Note; die richtige Lösung steht ebenfalls erst danach da.
struct OpenCheckCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var task: TaskResult
    /// Alle Seiten für den Vergleich.
    let images: [UIImage]
    let remaining: Int
    var onChange: () -> Void
    /// Foto und Stellen für die eigene Heftzeile; `index` ist die Aufgabe.
    var source = SheetSource()
    var index = 0
    /// Stellen, die auf dieser Seite gleich groß gezeigt werden.
    var fitting: [PhotoMark]?
    @State private var showSource = false

    /// Was unsicher ist, genau einmal („124 oder 144?“), der Rest des Hinweises klein darunter;
    /// ohne Hinweis die gelesene Antwort.
    static func reading(_ task: TaskResult) -> (title: String, detail: String) {
        let note = task.readingNote.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !note.isEmpty else {
            return (T("open.read", task.studentAnswer.isEmpty ? "–" : task.studentAnswer), "")
        }
        guard let mark = note.firstIndex(of: "?") else { return (note, "") }
        let title = String(note[...mark])
        let rest = note[note.index(after: mark)...].trimmingCharacters(in: .whitespacesAndNewlines)
        return (title, rest)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let mark = source.mark(for: index) {
                Button { showSource = true } label: { SheetLine(source: source, mark: mark, fitting: fitting) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("source.open") + ", " + task.question)
                MarginRow(vertical: 14) { decide }
            } else {
                MarginRow(.open, vertical: 14) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(task.question).sized(17, .semibold).wraps()
                        Button(T("source.open")) { showSource = true }.buttonStyle(QuietButtonStyle())
                        decide
                    }
                }
            }
        }
        .sheet(isPresented: $showSource) { SourceCompareSheet(images: images, lines: [(task.number, task.question, task.studentAnswer)]) }
    }

    private var decide: some View {
        let reading = OpenCheckCard.reading(task)
        let options = task.unreadable ? nil : ReadingChoice.options(for: task)
        return VStack(alignment: .leading, spacing: 0) {
            Text(remaining > 1 ? T("open.title.many", remaining) : task.label + " · " + T("open.you"))
                .sized(15).foregroundStyle(Color.subtleText).wraps()
            Text(options == nil ? reading.title : T("open.what"))
                .sized(32, .light).foregroundStyle(Color.ink).wraps()
                .padding(.top, 4)
            if !reading.detail.isEmpty {
                Text(reading.detail).sized(15).foregroundStyle(Color.subtleText).wraps().padding(.top, 2)
            }
            if task.unreadable {
                Text(T("task.unreadable.body")).sized(15).foregroundStyle(Color.subtleText).wraps().padding(.top, 8)
            }
            choices(options).padding(.top, 16)
            lastWay.padding(.top, 4)
        }
    }

    @ViewBuilder private func choices(_ options: [String]?) -> some View {
        let layout = typeSize.isLarge ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        if let options {
            layout {
                ForEach(options, id: \.self) { option in
                    Button(option) { apply { $0.decide(correct: ReadingChoice.isRight(option, for: $0)) } }
                        .buttonStyle(ChoiceButtonStyle())
                }
            }
        } else {
            DecisionRowLayout(spacing: 10) {
                Button(T("task.decide.correct")) { apply { $0.decide(correct: true) } }.buttonStyle(ChoiceButtonStyle(small: true))
                Button(T("task.decide.wrong")) { apply { $0.decide(correct: false) } }.buttonStyle(ChoiceButtonStyle(small: true))
            }
        }
    }

    @ViewBuilder private var lastWay: some View {
        if task.unreadable {
            Button(T("task.decide.exclude")) { apply { $0.exclude() } }.buttonStyle(QuietButtonStyle(wide: true))
        } else {
            Button(T("task.decide.unreadable")) { apply { $0.markUnreadable() } }.buttonStyle(QuietButtonStyle(wide: true))
        }
    }

    private func apply(_ change: (inout TaskResult) -> Void) {
        Haptics.tap()
        var copy = task
        change(&copy)
        withAnimation(.easeOut(duration: 0.25)) { task = copy }
        onChange()
    }
}

/// Drei Entscheidungs-Chips in einer Zeile, gleich breit – aber nur, wenn jeder in seiner natürlichen Breite (eine Zeile,
/// ohne Kürzen) hineinpasst; sonst untereinander über die volle Breite (Rotstift-D13). `ViewThatFits` maß die Chips mit
/// `maxWidth: .infinity` und hielt die Zeile für passend, obwohl „Ohne Wertung“ dann abgeschnitten wurde.
struct DecisionRowLayout: Layout {
    var spacing: CGFloat = 8

    /// Ob alle Chips gleich breit in eine Zeile der Breite `width` passen (jeder so breit wie der breiteste in natürlicher Breite).
    static func fitsInRow(naturalWidths: [CGFloat], spacing: CGFloat, width: CGFloat) -> Bool {
        guard !naturalWidths.isEmpty else { return true }
        let widest = naturalWidths.max() ?? 0
        let needed = widest * CGFloat(naturalWidths.count) + spacing * CGFloat(naturalWidths.count - 1)
        return needed <= width + 0.5
    }

    private func inRow(_ subviews: Subviews, width: CGFloat) -> Bool {
        DecisionRowLayout.fitsInRow(naturalWidths: subviews.map { $0.sizeThatFits(.unspecified).width },
                                    spacing: spacing, width: width)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard !subviews.isEmpty else { return .zero }
        let count = CGFloat(subviews.count)
        let natural = subviews.map { $0.sizeThatFits(.unspecified) }
        guard let width = proposal.width, width.isFinite else {
            let widest = natural.map(\.width).max() ?? 0
            return CGSize(width: widest * count + spacing * (count - 1), height: natural.map(\.height).max() ?? 0)
        }
        if inRow(subviews, width: width) {
            let cell = ProposedViewSize(width: (width - spacing * (count - 1)) / count, height: nil)
            let height = subviews.map { $0.sizeThatFits(cell).height }.max() ?? 0
            return CGSize(width: width, height: height)
        }
        let full = ProposedViewSize(width: width, height: nil)
        let heights = subviews.map { $0.sizeThatFits(full).height }
        return CGSize(width: width, height: heights.reduce(0, +) + spacing * (count - 1))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }
        let count = CGFloat(subviews.count)
        if inRow(subviews, width: bounds.width) {
            let cellWidth = (bounds.width - spacing * (count - 1)) / count
            let cell = ProposedViewSize(width: cellWidth, height: bounds.height)
            var x = bounds.minX
            for subview in subviews {
                subview.place(at: CGPoint(x: x, y: bounds.minY), anchor: .topLeading, proposal: cell)
                x += cellWidth + spacing
            }
        } else {
            let full = ProposedViewSize(width: bounds.width, height: nil)
            var y = bounds.minY
            for subview in subviews {
                let height = subview.sizeThatFits(full).height
                subview.place(at: CGPoint(x: bounds.minX, y: y), anchor: .topLeading,
                              proposal: ProposedViewSize(width: bounds.width, height: height))
                y += height + spacing
            }
        }
    }
}

/// „Foto | Abschrift“: das ganze geschwärzte Blatt zum Vergrößern und darunter, was Rotstift gelesen hat.
/// Zeigt immer die ganze Seite; die Position aus der KI dient nur den Zeichen auf dem Foto im Ergebnis.
struct SourceCompareSheet: View {
    @Environment(\.dismiss) private var dismiss
    /// Alle Seiten in der Reihenfolge des Blatts (Rotstift-P1: nicht nur Seite 1).
    let images: [UIImage]
    /// Nummer, Aufgabe, gelesene Antwort.
    let lines: [(String, String, String)]
    var text: String = ""
    /// Hinweis oben; ältere Arbeiten ohne gespeicherte Seiten sagen ehrlich, dass nur die Vorschau da ist (Rotstift-P4b).
    var hint: String = T("source.hint")
    @State private var zoom: CGFloat = 1
    /// Vergrößerung beim Beginn der Geste: Jede neue Geste rechnet von hier weiter statt wieder bei 1.
    @State private var baseZoom: CGFloat = 1

    /// Neue Vergrößerung, immer zwischen 1 und 4.
    static func zoom(base: CGFloat, gesture: CGFloat) -> CGFloat { min(max(base * gesture, 1), 4) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(hint).sized(13).foregroundStyle(Color.subtleText).wraps()
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                        if images.count > 1 {
                            Text(T("source.page", index + 1, images.count))
                                .sized(15, .semibold)
                        }
                        ScrollView([.horizontal, .vertical]) {
                            Image(uiImage: image).resizable().scaledToFit()
                                .frame(width: 340 * zoom)
                        }
                        .frame(height: 420)
                        .background(Color.surface, in: RoundedRectangle(cornerRadius: 10))
                        .gesture(MagnificationGesture()
                            .onChanged { zoom = SourceCompareSheet.zoom(base: baseZoom, gesture: $0) }
                            .onEnded { _ in baseZoom = zoom })
                    }
                    Text(T("source.transcript")).sized(20, .semibold)
                    if !text.isEmpty {
                        Text(text).textSelection(.enabled).sized(17).wraps()
                    }
                    ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("task.number", line.0).trimmingCharacters(in: .whitespaces) + " · " + line.1).sized(13, .semibold).foregroundStyle(Color.subtleText).wraps()
                            Text(line.2.isEmpty ? "–" : line.2).sized(17).monospacedDigit().wraps()
                        }
                    }
                }
                .padding(20)
            }
            .navigationTitle(T("source.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("source.done")) { dismiss() } }
            }
        }
        // Gleicher Untergrund wie die übrigen Fenster der App (Rotstift-D28).
        .presentationBackground(Color.ground)
    }
}
