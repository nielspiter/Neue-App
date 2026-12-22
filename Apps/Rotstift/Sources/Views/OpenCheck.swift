import SwiftUI
import PhotoCore

/// Leseprüfung ganz oben im Ergebnis: Solange eine Stelle unsicher gelesen ist, entscheidet zuerst ein Mensch.
/// Zeigt das ganze Blatt (die Stelle selbst trägt im Foto oben ein „?“), wie die KI gelesen hat und drei Wege:
/// richtig, falsch oder unlesbar. Erst danach gibt es Haken, Kreuz, Punkte und eine Note.
struct OpenCheckCard: View {
    @Environment(\.theme) private var theme
    @Binding var task: TaskResult
    /// Alle Seiten; die Vorschau zeigt die erste, der Vergleich alle.
    let images: [UIImage]
    let remaining: Int
    var onChange: () -> Void
    @State private var showSource = false

    /// Was unsicher ist, groß und genau einmal („124 oder 144?“); ohne Hinweis die gelesene Antwort.
    private var readingLine: String {
        task.readingNote.isEmpty ? T("open.read", task.studentAnswer.isEmpty ? "–" : task.studentAnswer) : task.readingNote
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
                                if let first = images.first {
                                    Image(uiImage: first).resizable().scaledToFill()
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
                        Text(T("task.number", task.number) + " · " + task.question)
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
                // Passen sie nicht in eine Zeile (lange Sprache, große Schrift), stehen sie untereinander.
                // Drei gleich schwere Chips (Rotstift-D5): feine Linie, dunkler Text, kein Pastellgrün/-rot.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) { decisionButtons }
                    VStack(spacing: 8) { decisionButtons }
                }
                .buttonStyle(DecisionChipStyle())
                .labelStyle(.titleOnly)
                .font(.system(.subheadline, weight: .semibold))
                .lineLimit(1)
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

    /// Gezeigte Höhe: ohne `minHeight` fest, sonst bis knapp unter das tiefste Zeichen (ohne Zeichen `minHeight`).
    private var shownHeight: CGFloat {
        guard let minHeight else { return height }
        guard width > 0, let first = images.first, first.size.width > 0, !marks.isEmpty else { return min(height, minHeight) }
        let fullHeight = width * first.size.height / first.size.width
        let bottom = CGFloat(marks.map(\.y).max() ?? 0) * fullHeight + PhotoMarkLayout.size + 16
        return min(height, max(minHeight, bottom))
    }

    var body: some View {
        let height = shownHeight
        Group {
            if images.count > 1 {
                TabView {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                        page(image, index: index)
                            .overlay(alignment: .topLeading) {
                                Text(T("source.page", index + 1, images.count))
                                    .font(.system(.caption, weight: .semibold))
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .background(.thinMaterial, in: Capsule())
                                    .padding(8)
                            }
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
struct PhotoMark: Identifiable, Equatable {
    enum Kind: Equatable { case check, half, cross, question }
    let task: Int
    let page: Int
    let x: Double
    let y: Double
    let kind: Kind
    /// Reihenfolge beim Zeichnen (Reihenfolge des Blatts).
    let order: Int
    var id: Int { task }

    /// Zeichen aus dem Ergebnis: nur Aufgaben mit gültiger Position auf einer vorhandenen Seite, ohne nicht gewertete.
    static func from(_ tasks: [TaskResult], pageCount: Int) -> [PhotoMark] {
        var result: [PhotoMark] = []
        for (index, task) in tasks.enumerated() {
            guard !task.excluded, let mark = task.mark, mark.isValid, mark.pageIndex < pageCount else { continue }
            let kind: Kind
            if task.needsCheck { kind = .question }
            else {
                switch task.verdict {
                case .correct: kind = .check
                case .partly: kind = .half
                case .wrong, .unanswered: kind = .cross
                }
            }
            result.append(PhotoMark(task: index, page: mark.pageIndex, x: mark.x, y: mark.y, kind: kind, order: result.count))
        }
        return result
    }
}

/// Wo die Zeichen auf einer Seite stehen (Rotstift-D7): in einer eigenen Randspalte neben der längsten Antwort,
/// nie auf einer Antwort, und mit mindestens `minGap` pt senkrechtem Abstand zueinander.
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

    /// Position jedes sichtbaren Zeichens in der Ansicht (`view` groß), wenn das Bild füllend, oben bündig und waagerecht
    /// mittig gezeigt wird. Zeichen, die unterhalb oder oberhalb des sichtbaren Ausschnitts lägen, fehlen im Ergebnis.
    static func positions(_ marks: [PhotoMark], imageSize: CGSize, view: CGSize) -> [Placed] {
        guard !marks.isEmpty, imageSize.width > 0, imageSize.height > 0, view.width > 0, view.height > 0 else { return [] }
        let scale = max(view.width / imageSize.width, view.height / imageSize.height)
        let shownWidth = imageSize.width * scale
        let shownHeight = imageSize.height * scale
        let left = (view.width - shownWidth) / 2
        let half = size / 2
        let minX = half + 4
        let maxX = view.width - half - 4
        let step = size + 6

        // Randspalte rechts der längsten Antwort; passt sie dort nicht hin, links vor der am weitesten links stehenden.
        let rightmost = marks.map(\.x).max() ?? 0
        let leftmost = marks.map(\.x).min() ?? 0
        var column = left + CGFloat(rightmost + 0.06) * shownWidth + half
        var direction: CGFloat = 1
        if column > maxX {
            let leftColumn = left + CGFloat(leftmost - 0.06) * shownWidth - half
            if leftColumn >= minX {
                column = leftColumn
                direction = -1
            } else {
                column = maxX
                direction = -1
            }
        }
        column = min(max(column, minX), maxX)

        var placed: [Placed] = []
        func free(_ point: CGPoint) -> Bool {
            placed.allSatisfy { abs($0.point.x - point.x) >= size + 2 || abs($0.point.y - point.y) >= minGap }
        }
        for mark in marks.sorted(by: { $0.y == $1.y ? $0.order < $1.order : $0.y < $1.y }) {
            let wanted = CGFloat(mark.y) * shownHeight
            // Erst in der Spalte, dann eine Spalte weiter nach außen; geht beides nicht, rutscht das Zeichen nach unten.
            let options = [column, column + direction * step].filter { $0 >= minX && $0 <= maxX }
            var point = CGPoint(x: column, y: wanted)
            if let x = options.first(where: { free(CGPoint(x: $0, y: wanted)) }) {
                point.x = x
            } else {
                var y = wanted
                while !free(CGPoint(x: column, y: y)) { y += minGap / 2 }
                point.y = y
            }
            guard point.y > half && point.y < view.height - half else { continue }
            placed.append(Placed(mark: mark, point: point))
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
                        HandMark(kind: item.mark.kind, variant: item.mark.task % 3)
                            .trim(from: 0, to: drawn ? 1 : 0)
                            .stroke(AppRecipe.coral, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                            .frame(width: PhotoMarkLayout.size, height: PhotoMarkLayout.size)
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

/// Entscheidungs-Chip (Rotstift-D5): 36 pt hoch, feine Linie, dunkler Text; gedrückt leicht gefüllt.
struct DecisionChipStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(Color.primary)
            .padding(.horizontal, 12)
            .frame(minHeight: 36)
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
                        .gesture(MagnificationGesture().onChanged { zoom = min(max($0, 1), 4) })
                    }
                    Text(T("source.transcript")).font(.system(.headline))
                    if !text.isEmpty {
                        Text(text).font(.system(.body, design: .default)).textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("task.number", line.0) + " · " + line.1).font(.system(.caption, weight: .semibold)).foregroundStyle(Color.subtleText)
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
    }
}
