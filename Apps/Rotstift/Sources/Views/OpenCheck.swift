import SwiftUI
import PhotoCore

/// Leseprüfung ganz oben im Ergebnis: Solange eine Stelle unsicher gelesen ist, entscheidet zuerst ein Mensch.
/// Zeigt das ganze Blatt (die Stelle selbst trägt im Foto oben ein „?“), wie die KI gelesen hat und drei Wege:
/// richtig, falsch oder unlesbar. Erst danach gibt es Haken, Kreuz, Punkte und eine Note.
struct OpenCheckCard: View {
    @Environment(\.theme) private var theme
    @Binding var task: TaskResult
    /// Alle Seiten; die Vorschau zeigt die Seite, auf der die offene Antwort steht (sonst die erste), der Vergleich alle.
    let images: [UIImage]
    let remaining: Int
    var onChange: () -> Void
    @State private var showSource = false

    /// Was unsicher ist, groß und genau einmal („124 oder 144?“); ohne Hinweis die gelesene Antwort.
    private var readingLine: String {
        task.readingNote.isEmpty ? T("open.read", task.studentAnswer.isEmpty ? "–" : task.studentAnswer) : task.readingNote
    }

    /// Index der Seite für die kleine Vorschau: die Seite aus `mark.page` der offenen Aufgabe, wenn es sie gibt;
    /// ohne gültige Position (oder Seite fehlt) die erste.
    static func previewIndex(for task: TaskResult, pageCount: Int) -> Int {
        guard let mark = task.mark, mark.isValid, mark.pageIndex >= 0, mark.pageIndex < pageCount else { return 0 }
        return mark.pageIndex
    }

    private var previewImage: UIImage? {
        let index = OpenCheckCard.previewIndex(for: task, pageCount: images.count)
        return images.indices.contains(index) ? images[index] : images.first
    }

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 8) {
                    Circle().fill(Color.verdictOpen).frame(width: 8, height: 8)
                    Text(remaining > 1 ? T("open.title.many", remaining) : T("open.title"))
                        .font(theme.font(.subheadline, weight: .semibold))
                }
                HStack(alignment: .center, spacing: 12) {
                    // Kleines Blatt, Tippen öffnet alle Seiten groß.
                    Button { showSource = true } label: {
                        Color.clear
                            .frame(width: 54, height: 72)
                            .overlay(alignment: .top) {
                                if let preview = previewImage {
                                    Image(uiImage: preview).resizable().scaledToFill()
                                }
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Color.secondary.opacity(0.25)))
                            .overlay(alignment: .bottomTrailing) {
                                Image(systemName: "magnifyingglass").font(.caption.weight(.bold))
                                    .padding(4).background(.thinMaterial, in: Circle()).padding(3)
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("source.open"))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(task.label + " · " + task.question)
                            .font(.system(.footnote, weight: .semibold)).foregroundStyle(Color.subtleText)
                            .lineLimit(2)
                        Text(readingLine)
                            .font(.system(size: 22, weight: .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if task.unreadable {
                    Text(T("task.unreadable.body"))
                        .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Drei Wege, gleich groß: richtig, falsch, unlesbar (bzw. ohne Wertung, wenn schon unlesbar).
                // Passen sie nicht ganz (natürliche Breite) in eine Zeile – lange Sprache, große Schrift –, stehen sie
                // untereinander; nie mit „…“ abgeschnitten (Rotstift-D13).
                // Drei gleich schwere Chips (Rotstift-D5): feine Linie, dunkler Text, kein Pastellgrün/-rot.
                DecisionRowLayout(spacing: 8) { decisionButtons }
                    .buttonStyle(DecisionChipStyle())
                    .labelStyle(.titleOnly)
                    .font(.system(.subheadline, weight: .semibold))
                    .multilineTextAlignment(.center)
            }
        }
        .sheet(isPresented: $showSource) { SourceCompareSheet(images: images, lines: [(task.number, task.question, task.studentAnswer)]) }
    }

    @ViewBuilder private var decisionButtons: some View {
        Button {
            Haptics.tick(); withAnimation { task.decide(correct: true) }; onChange()
        } label: { Label(T("task.decide.correct"), systemImage: "checkmark").frame(maxWidth: .infinity) }
        Button {
            Haptics.tick(); withAnimation { task.decide(correct: false) }; onChange()
        } label: { Label(T("task.decide.wrong"), systemImage: "xmark").frame(maxWidth: .infinity) }
        if task.unreadable {
            Button {
                Haptics.tick(); withAnimation { task.exclude() }; onChange()
            } label: { Label(T("task.decide.exclude.short"), systemImage: "minus.circle").frame(maxWidth: .infinity) }
        } else {
            Button {
                Haptics.tick(); withAnimation { task.markUnreadable() }; onChange()
            } label: { Label(T("task.decide.unreadable"), systemImage: "eye.slash").frame(maxWidth: .infinity) }
        }
    }
}

/// Blatt über die volle Breite (Rotstift-D1): alle Seiten zum Wischen, Tippen öffnet den Vergleich.
/// Darüber die Korrekturzeichen in Koralle an der Stelle, an der die KI die Antwort gefunden hat (Markenzeichen „Rotstift“).
struct SheetPhotoStrip: View {
    let images: [UIImage]
    var height: CGFloat = 300
    /// Gesetzt: das Blatt wird unten auf den Inhalt zugeschnitten (bis zum letzten Zeichen), höchstens `height`,
    /// mindestens dieser Wert (Rotstift-D11: leere Heftlinien kosten sonst Platz über dem Hauptknopf).
    var minHeight: CGFloat? = nil
    /// Zeichen je Aufgabe; leer = keine (ältere Arbeiten, Beispiel-Modus mit eigenem Foto).
    var marks: [PhotoMark] = []
    /// Tippen auf ein Zeichen: Index der Aufgabe.
    var onMarkTap: (Int) -> Void = { _ in }
    let onTap: () -> Void
    @State private var width: CGFloat = 0
    /// Angezeigte Seite (0 = erste); Höhe und Seitenverhältnis gelten je Seite.
    @State private var selection = 0

    /// Gezeigte Höhe der angezeigten Seite.
    private var shownHeight: CGFloat {
        SheetPhotoStrip.pageHeight(forPage: selection, images: images.map(\.size), marks: marks, width: width,
                               height: height, minHeight: minHeight)
    }

    /// Gezeigte Höhe einer Seite: ohne `minHeight` fest, sonst bis knapp unter das tiefste Zeichen dieser Seite
    /// (ohne Zeichen auf dieser Seite `minHeight`). Seitenverhältnis und Zeichen nur dieser Seite, nie über alle Seiten.
    static func pageHeight(forPage index: Int, images: [CGSize], marks: [PhotoMark], width: CGFloat,
                       height: CGFloat, minHeight: CGFloat?) -> CGFloat {
        guard let minHeight else { return height }
        let onPage = marks.filter { $0.page == index }
        guard width > 0, images.indices.contains(index), images[index].width > 0, images[index].height > 0, !onPage.isEmpty else {
            return min(height, minHeight)
        }
        let size = images[index]
        let fullHeight = width * size.height / size.width
        let placed = PhotoMarkLayout.positions(onPage, imageSize: size, view: CGSize(width: width, height: fullHeight))
        let lowest = placed.map { $0.point.y }.max() ?? 0
        let bottom = lowest + PhotoMarkLayout.size + 16
        return min(height, max(minHeight, bottom))
    }

    var body: some View {
        let height = shownHeight
        Group {
            if images.count > 1 {
                TabView(selection: $selection) {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                        page(image, index: index)
                            .overlay(alignment: .topLeading) {
                                Text(T("source.page", index + 1, images.count))
                                    .font(.system(.caption, weight: .semibold))
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .background(.thinMaterial, in: Capsule())
                                    .padding(8)
                            }
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))
            } else if let first = images.first {
                page(first, index: 0)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .animation(.easeInOut(duration: 0.2), value: selection)
        .onChange(of: images.count) { _, count in
            if selection >= count { selection = 0 }
        }
        .background {
            GeometryReader { geo in
                Color.clear
                    .onAppear { width = geo.size.width }
                    .onChange(of: geo.size.width) { _, newWidth in width = newWidth }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.secondary.opacity(0.2)))
        .overlay(alignment: .bottomTrailing) {
            Image(systemName: "arrow.up.left.and.arrow.down.right")
                .font(.footnote.weight(.bold))
                .padding(8).background(.thinMaterial, in: Circle()).padding(10)
                .allowsHitTesting(false)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("source.open"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onTap() }
    }

    /// Eine Seite, oben bündig zugeschnitten; das Bild bestimmt nie die Breite der Ansicht.
    private func page(_ image: UIImage, index: Int) -> some View {
        Color.white
            .frame(maxWidth: .infinity)
            .frame(height: shownHeight)
            .overlay(alignment: .top) {
                Image(uiImage: image).resizable().scaledToFill()
            }
            .overlay {
                let onPage = marks.filter { $0.page == index }
                if !onPage.isEmpty {
                    PhotoMarksOverlay(marks: onPage, imageSize: image.size, onTap: onMarkTap)
                }
            }
            .clipped()
    }
}

/// Ein Korrekturzeichen auf dem Foto: welche Aufgabe, welche Seite (0 = erste), wo (Anteil 0…1), welches Zeichen.
/// `x` ist die Mitte der Antwort, `xEnd` ihr rechter Rand (fehlt oder ungültig → wie `x`).
struct PhotoMark: Identifiable, Equatable {
    enum Kind: Equatable { case check, half, cross, question }
    let task: Int
    let page: Int
    let x: Double
    let xEnd: Double
    let y: Double
    let kind: Kind
    /// Reihenfolge beim Zeichnen (Reihenfolge des Blatts).
    let order: Int
    var id: Int { task }

    init(task: Int, page: Int, x: Double, xEnd: Double? = nil, y: Double, kind: Kind, order: Int) {
        self.task = task
        self.page = page
        self.x = x
        self.xEnd = TaskMark.cleanEnd(xEnd, x: x)
        self.y = y
        self.kind = kind
        self.order = order
    }

    /// Zeichen aus dem Ergebnis: nur Aufgaben mit gültiger Position auf einer vorhandenen Seite, ohne nicht gewertete.
    static func from(_ tasks: [TaskResult], pageCount: Int) -> [PhotoMark] {
        var result: [PhotoMark] = []
        for (index, task) in tasks.enumerated() {
            guard !task.excluded, let mark = task.mark, mark.isValid, mark.pageIndex < pageCount else { continue }
            let kind = Kind.of(verdict: task.verdict, open: task.needsCheck)
            result.append(PhotoMark(task: index, page: mark.pageIndex, x: mark.x, xEnd: mark.xEnd, y: mark.y, kind: kind, order: result.count))
        }
        return result
    }
}

/// Wo die Zeichen auf einer Seite stehen (Rotstift-D7): in einer eigenen Spalte rechts neben dem rechten Rand der
/// breitesten Antwort (`xEnd`), nie auf einer Antwort, und mit mindestens `minGap` pt senkrechtem Abstand zwischen
/// allen Zeichen. Kein Zeichen fällt weg: was außerhalb des sichtbaren Ausschnitts läge, wird hineingeklemmt.
enum PhotoMarkLayout {
    /// Ein gesetztes Zeichen und sein Mittelpunkt in der Ansicht.
    struct Placed: Identifiable {
        let mark: PhotoMark
        let point: CGPoint
        var id: Int { mark.id }
    }

    /// Zeichengröße und Mindestabstand (Mitte zu Mitte, senkrecht) in pt.
    static let size: CGFloat = 18
    static let minGap: CGFloat = 20
    /// Abstand zwischen dem rechten Rand der breitesten Antwort und dem Zeichenrahmen, in pt.
    static let columnGap: CGFloat = 8
    /// Abstand des Zeichenrahmens zum Rand der Ansicht, in pt.
    static let edge: CGFloat = 4

    /// Mitte der Zeichen-Spalte in der Ansicht: rechts neben dem rechten Rand der breitesten Antwort; ist dort kein Platz,
    /// am äußeren rechten Rand (nie nach innen auf den Text).
    static func column(_ marks: [PhotoMark], imageSize: CGSize, view: CGSize) -> CGFloat {
        guard imageSize.width > 0, imageSize.height > 0, view.width > 0, view.height > 0 else { return 0 }
        let scale = max(view.width / imageSize.width, view.height / imageSize.height)
        let shownWidth = imageSize.width * scale
        let left = (view.width - shownWidth) / 2
        let half = size / 2
        let minX = half + edge
        let maxX = view.width - half - edge
        guard maxX >= minX else { return view.width / 2 }
        let rightEnd = CGFloat(marks.map { $0.xEnd }.max() ?? 0)
        let wanted = left + rightEnd * shownWidth + columnGap + half
        return min(max(wanted, minX), maxX)
    }

    /// Position jedes Zeichens in der Ansicht (`view` groß), wenn das Bild füllend, oben bündig und waagerecht mittig
    /// gezeigt wird. Alle Zeichen stehen in derselben Spalte, von oben nach unten in der Reihenfolge des Blatts, jedes
    /// höchstens so weit nach unten geschoben wie für den Mindestabstand nötig. Zeichen unterhalb oder oberhalb des
    /// sichtbaren Ausschnitts werden an dessen Rand geklemmt. Nur wenn der Ausschnitt für alle Zeichen mit vollem
    /// Abstand zu klein ist, werden sie gleichmäßig über den Ausschnitt verteilt (dann enger als `minGap`).
    static func positions(_ marks: [PhotoMark], imageSize: CGSize, view: CGSize) -> [Placed] {
        guard !marks.isEmpty, imageSize.width > 0, imageSize.height > 0, view.width > 0, view.height > 0 else { return [] }
        let scale = max(view.width / imageSize.width, view.height / imageSize.height)
        let shownHeight = imageSize.height * scale
        let half = size / 2
        let x = column(marks, imageSize: imageSize, view: view)
        let top = half
        let bottom = max(top, min(view.height, shownHeight) - half)

        let sorted = marks.sorted { $0.y == $1.y ? $0.order < $1.order : $0.y < $1.y }
        var ys: [CGFloat] = sorted.map { min(max(CGFloat($0.y) * shownHeight, top), bottom) }
        // Von oben nach unten: jedes Zeichen mindestens `minGap` unter dem vorigen.
        for index in ys.indices where index > 0 {
            ys[index] = max(ys[index], ys[index - 1] + minGap)
        }
        // Ragt die Spalte unten hinaus: von unten her in den Ausschnitt zurückschieben, Abstände bleiben.
        if let last = ys.last, last > bottom {
            ys[ys.count - 1] = bottom
            for index in stride(from: ys.count - 2, through: 0, by: -1) {
                ys[index] = min(ys[index], ys[index + 1] - minGap)
            }
        }
        // Passen nicht alle mit vollem Abstand hinein: gleichmäßig verteilen, keins fällt weg.
        if let first = ys.first, first < top {
            let step = ys.count > 1 ? (bottom - top) / CGFloat(ys.count - 1) : 0
            for index in ys.indices {
                ys[index] = top + CGFloat(index) * step
            }
        }
        var placed: [Placed] = []
        for (index, mark) in sorted.enumerated() {
            placed.append(Placed(mark: mark, point: CGPoint(x: x, y: ys[index])))
        }
        return placed
    }
}

/// Legt die Zeichen über das Foto, wie `page` es zeigt (füllend, oben bündig, waagerecht mittig), Lage aus `PhotoMarkLayout`.
struct PhotoMarksOverlay: View {
    let marks: [PhotoMark]
    let imageSize: CGSize
    let onTap: (Int) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Bildschirmfotos zeigen die Zeichen gleich fertig (sonst hielte das Foto einen halben Strich fest).
    @State private var drawn = UserDefaults.standard.bool(forKey: "shotScan")

    var body: some View {
        GeometryReader { geo in
            let placed = PhotoMarkLayout.positions(marks, imageSize: imageSize, view: geo.size)
            ZStack(alignment: .topLeading) {
                ForEach(placed) { item in
                    Button { Haptics.tick(); onTap(item.mark.task) } label: {
                        // Derselbe Handstrich in derselben Farbe je Urteil wie in der Aufgabenliste (Rotstift-D24).
                        MarkGlyph(kind: item.mark.kind, variant: item.mark.task % 3, size: PhotoMarkLayout.size,
                                  onPaper: true, progress: drawn ? 1 : 0)
                            .animation(reduceMotion ? nil : Animation.easeOut(duration: 0.3).delay(0.2 + Double(item.mark.order) * 0.25), value: drawn)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .position(x: item.point.x, y: item.point.y)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
        .onAppear { drawn = true }
    }
}

/// Handgezogene Einkreisung wie vom Lehrer um die Note (Markenzeichen „Rotstift-Note“, Rotstift-D8):
/// leicht schief, offen mit kleinem Überstand. Strich in Koralle, 2 pt.
struct HandCircle: Shape {
    var variant = 0

    func path(in rect: CGRect) -> Path {
        let offsets: [CGFloat] = [0, 0.03, -0.025]
        let j = offsets[abs(variant) % 3]
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
        }
        var path = Path()
        path.move(to: p(0.7, 0.06 + j))
        path.addCurve(to: p(0.03, 0.52), control1: p(0.36, -0.04), control2: p(0.02, 0.18 + j))
        path.addCurve(to: p(0.54, 0.98), control1: p(0.04, 0.86), control2: p(0.28, 1.0))
        path.addCurve(to: p(0.98, 0.46 - j), control1: p(0.84, 0.96), control2: p(1.0, 0.72))
        path.addCurve(to: p(0.42, 0.04), control1: p(0.96, 0.18), control2: p(0.7, 0.0 + j))
        return path
    }
}

/// Handgezeichnet wirkende Korrekturzeichen (Rotstift-D1): Haken, halber Haken, Kreuz, Kreis mit Fragezeichen.
/// Drei leicht verschiedene Fassungen je Zeichen, damit sie nicht gestempelt aussehen.
struct HandMark: Shape {
    let kind: PhotoMark.Kind
    var variant = 0

    func path(in rect: CGRect) -> Path {
        let offsets: [CGFloat] = [0, 0.04, -0.035]
        let j = offsets[abs(variant) % 3]
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
        }
        var path = Path()
        switch kind {
        case .check:
            path.move(to: p(0.06, 0.52 + j))
            path.addQuadCurve(to: p(0.38, 0.9), control: p(0.24, 0.66 - j))
            path.addQuadCurve(to: p(0.96, 0.06 + j), control: p(0.56 + j, 0.42))
        case .half:
            path.move(to: p(0.06, 0.6 + j))
            path.addQuadCurve(to: p(0.38, 0.92), control: p(0.24, 0.72 - j))
            path.addQuadCurve(to: p(0.7, 0.42 + j), control: p(0.5, 0.62))
        case .cross:
            path.move(to: p(0.12, 0.1 + j))
            path.addQuadCurve(to: p(0.9, 0.9), control: p(0.52 - j, 0.46))
            path.move(to: p(0.88 + j, 0.08))
            path.addQuadCurve(to: p(0.1, 0.92 - j), control: p(0.46, 0.54 + j))
        case .question:
            // Offener, etwas schiefer Kreis mit Überstand, darin das Fragezeichen.
            path.move(to: p(0.62, 0.04 + j))
            path.addCurve(to: p(0.04, 0.5), control1: p(0.28, -0.02), control2: p(0.02, 0.2 + j))
            path.addCurve(to: p(0.56, 0.97), control1: p(0.06, 0.82), control2: p(0.3, 0.98))
            path.addCurve(to: p(0.96, 0.44 - j), control1: p(0.84, 0.95), control2: p(0.98, 0.7))
            path.addCurve(to: p(0.48, 0.06), control1: p(0.94, 0.2), control2: p(0.74, 0.04 + j))
            path.move(to: p(0.36, 0.36))
            path.addQuadCurve(to: p(0.52, 0.24), control: p(0.38, 0.24))
            path.addQuadCurve(to: p(0.64, 0.38), control: p(0.65, 0.25))
            path.addQuadCurve(to: p(0.5, 0.56), control: p(0.63, 0.48 + j))
            path.addLine(to: p(0.5, 0.62))
            path.move(to: p(0.5, 0.75))
            path.addLine(to: p(0.5, 0.77))
        }
        return path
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

/// Entscheidungs-Chip (Rotstift-D5): 36 pt hoch, feine Linie, dunkler Text; gedrückt leicht gefüllt.
struct DecisionChipStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(Color.primary)
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .background(Capsule().fill(Color.primary.opacity(configuration.isPressed ? 0.1 : 0)))
            .overlay(Capsule().strokeBorder(Color(UIColor { $0.userInterfaceStyle == .dark
                ? UIColor(white: 1, alpha: 0.22)
                : UIColor(red: 0xD9 / 255, green: 0xDB / 255, blue: 0xE0 / 255, alpha: 1) }), lineWidth: 1))
            .contentShape(Capsule())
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
                    Text(hint).font(.system(.footnote)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                        if images.count > 1 {
                            Text(T("source.page", index + 1, images.count))
                                .font(.system(.subheadline, weight: .semibold))
                        }
                        ScrollView([.horizontal, .vertical]) {
                            Image(uiImage: image).resizable().scaledToFit()
                                .frame(width: 340 * zoom)
                        }
                        .frame(height: 420)
                        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                        .gesture(MagnificationGesture()
                            .onChanged { zoom = SourceCompareSheet.zoom(base: baseZoom, gesture: $0) }
                            .onEnded { _ in baseZoom = zoom })
                    }
                    Text(T("source.transcript")).font(.system(.headline))
                    if !text.isEmpty {
                        Text(text).font(.system(.body, design: .default)).textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("task.number", line.0).trimmingCharacters(in: .whitespaces) + " · " + line.1).font(.system(.caption, weight: .semibold)).foregroundStyle(Color.subtleText)
                            Text(line.2.isEmpty ? "–" : line.2).font(.system(.body, design: .monospaced))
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
        .presentationBackground(Color(uiColor: .systemBackground))
    }
}
