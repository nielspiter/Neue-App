import SwiftUI
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): oben der Stand und das ganze Blatt als ein großes Bild, darunter eine Karte mit der
// einen Aufgabe, um die es geht. Knöpfe, Hinweis und alle Entscheidungen kommen aus `HomeView`.

// MARK: - Aufbau

/// Kopf, Blatt und Karte untereinander; die Karte liegt ein Stück über dem Blatt. Kopf und Karte bekommen, was sie brauchen, das
/// Blatt den Rest: So endet die Seite genau über dem Hauptknopf.
struct TodayStack: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let viewport: CGFloat
    /// Große Schrift: Das Blatt ist so hoch wie seine Zeilen, der Rest rollt.
    let flows: Bool
    /// Umriss der beschriebenen Seite; `nil` = kein Foto.
    let sheet: SheetBounds?
    let ratio: CGFloat

    static let smallest: CGFloat = 130

    static func heights(viewport: CGFloat, head: CGFloat, card: CGFloat, tallest: CGFloat, flows: Bool) -> (photo: CGFloat, card: CGFloat) {
        let cover: CGFloat = SheetFit.cover
        guard tallest > 0 else { return (photo: cover, card: flows ? card : max(card, viewport - head)) }
        if flows { return (photo: min(tallest, max(viewport * 0.45, smallest)), card: card) }
        let free: CGFloat = viewport - head - card + cover
        let photo: CGFloat = min(max(free, smallest), max(tallest, smallest))
        return (photo: photo, card: max(card, viewport - head - photo + cover))
    }

    /// Höchste sinnvolle Höhe des Blatts; 0 = kein Foto.
    private func tallest(_ width: CGFloat) -> CGFloat {
        guard let sheet else { return 0 }
        return flows ? SheetFit.natural(sheet, ratio: ratio, width: width) : SheetFit.tallest(sheet, ratio: ratio, width: width)
    }

    private func parts(_ subviews: Subviews, width: CGFloat) -> (head: CGFloat, photo: CGFloat, card: CGFloat) {
        guard subviews.count == 3 else { return (head: 0, photo: 0, card: 0) }
        let proposal = ProposedViewSize(width: width, height: nil)
        let head: CGFloat = subviews[0].sizeThatFits(proposal).height
        let card: CGFloat = subviews[2].sizeThatFits(proposal).height
        let rest = TodayStack.heights(viewport: viewport, head: head, card: card, tallest: tallest(width), flows: flows)
        return (head: head, photo: rest.photo, card: rest.card)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width: CGFloat = proposal.width.map { $0.isFinite ? $0 : 393 } ?? 393
        let all = parts(subviews, width: width)
        return CGSize(width: width, height: max(all.head + all.photo - SheetFit.cover + all.card, 0))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 3 else { return }
        let all = parts(subviews, width: bounds.width)
        let heights: [CGFloat] = [all.head, all.photo, all.card]
        let tops: [CGFloat] = [0, all.head, all.head + all.photo - SheetFit.cover]
        for index in 0..<3 {
            subviews[index].place(at: CGPoint(x: bounds.minX, y: bounds.minY + tops[index]), anchor: .topLeading,
                                  proposal: ProposedViewSize(width: bounds.width, height: heights[index]))
        }
    }
}

/// Kopf, Blatt und die Karte mit ihren runden oberen Ecken.
struct TodayFrame<Head: View, Photo: View, Card: View>: View {
    @Environment(\.marginViewport) private var viewport
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.colorScheme) private var scheme
    /// Umriss der beschriebenen Seite; `nil` = kein Foto.
    let bounds: SheetBounds?
    let ratio: CGFloat
    @ViewBuilder let head: Head
    @ViewBuilder let photo: Photo
    @ViewBuilder let card: Card

    var body: some View {
        TodayStack(viewport: viewport, flows: typeSize.isLarge, sheet: bounds, ratio: ratio) {
            VStack(alignment: .leading, spacing: 0) { head }.frame(maxWidth: .infinity, alignment: .leading)
            ZStack { photo }.frame(maxWidth: .infinity, maxHeight: .infinity)
            VStack(alignment: .leading, spacing: 0) { card }
                .padding(.top, UIScreen.main.bounds.height < 700 ? 14 : 18)
                .padding(.bottom, 8)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background { ground }
        }
    }

    private var shape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(topLeadingRadius: 26, topTrailingRadius: 26, style: .continuous)
    }

    /// Im Dunkeln hat das Papier dieselbe Farbe wie die Karte; dort zeigt eine feine Kante, wo sie beginnt.
    private var ground: some View {
        shape.fill(Color.ground)
            .shadow(color: Color.black.opacity(0.12), radius: 12, y: -5)
            .overlay(alignment: .top) {
                if scheme == .dark {
                    shape.stroke(Color.ringOff, lineWidth: 1)
                        .padding(.horizontal, -1)
                        .mask(alignment: .top) { Rectangle().padding(.horizontal, -2).frame(height: 30) }
                }
            }
    }
}

// MARK: - Seite

/// `buttons` und `note` stehen sonst fest unter der Karte; bei großer Schrift rollen sie in ihr mit, der Hauptknopf zuerst.
/// `next`: was an älteren Arbeiten oder zum Üben ansteht, wenn hier nichts mehr wartet.
struct TodayPage<Buttons: View, Note: View, Next: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let work: Correction
    let analysis: CorrectionAnalysis
    let source: SheetSource
    let job: HomeView.Job?
    let onThink: () -> Void
    let onRead: () -> Void
    let onOpen: () -> Void
    let onMarkTap: (Int) -> Void
    let onChoose: (String) -> Void
    @ViewBuilder let buttons: Buttons
    @ViewBuilder let note: Note
    @ViewBuilder let next: Next
    @State private var isTyping = false

    private var understood: Bool { work.understoodAt != nil }
    private var isLarge: Bool { typeSize.isLarge }
    private var isSmall: Bool { UIScreen.main.bounds.height < 700 }
    private var focus: Int? { job.map { HomeView.index(of: $0) } }
    private var solved: [Int: String] { Solved.shown(analysis, understood: understood) }

    private var firstImage: UIImage? { source.images[safe: TodayPhoto.startPage(source, focus: focus)] }

    private var bounds: SheetBounds? {
        guard let firstImage else { return nil }
        let marks: [PhotoMark] = source.marks(onPage: TodayPhoto.startPage(source, focus: focus))
        return SheetStage.bounds(firstImage, marks: marks, solved: solved)
    }

    /// Nur die unsichere Stelle bekommt ein Zeichen, wie in `ReadingFlow`: Alle anderen würden ablenken.
    private var only: Int? {
        if case .decide(let index)? = job { return index }
        return nil
    }

    var body: some View {
        TodayFrame(bounds: bounds, ratio: firstImage?.sheetRatio ?? 1) {
            heading
        } photo: {
            TodayPhoto(source: source, only: only, focus: focus, solved: solved, review: analysis.shownTextReview, onMarkTap: onMarkTap,
                       onOpen: onOpen)
        } card: {
            if isLarge { buttons.padding(.horizontal, Raster.side).padding(.bottom, 24) }
            content
            if isLarge {
                VStack(alignment: .leading, spacing: 16) { topic; note }
                    .padding(.horizontal, Raster.side)
                    .padding(.top, 24)
                    .padding(.bottom, 16)
            }
        }
    }

    // MARK: Kopf

    private var heading: some View {
        Button { Haptics.tick(); onOpen() } label: {
            VStack(alignment: .leading, spacing: 2) {
                // Ohne offene Frage steht das Thema groß in der Karte.
                if !isLarge, job != nil { topic }
                StateHeadline(HomeView.headline(analysis, understood: understood))
                if !isLarge, let legend = HomeView.legend(analysis, understood: understood) {
                    Text(legend).sized(15).foregroundStyle(Color.subtleText).wraps()
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("home.work.a11y"))
        .padding(.horizontal, Raster.side)
        .padding(.top, isSmall ? 4 : 8)
        .padding(.bottom, 4)
    }

    /// „Einmaleins und Plus/Minus · Mathe, heute“ in einer Zeile, lieber etwas kleiner als ohne den Tag; passt auch das nicht, nur das Thema.
    private var topic: some View {
        let title: String = work.displayTitle.keepingSlashTogether
        return ViewThatFits(in: .horizontal) {
            Text(title + " · " + HomeView.dayLine(work)).sized(15, .semibold).lineLimit(1)
            Text(title + " · " + HomeView.dayLine(work)).sized(14, .semibold).lineLimit(1)
            Text(title).sized(15, .semibold).lineLimit(1)
            Text(title).sized(15, .semibold).wraps()
        }
        .foregroundStyle(Color.ink)
    }

    // MARK: Karte

    @ViewBuilder private var content: some View {
        switch job {
        case .clarify(let index)?:
            if let task = analysis.tasks[safe: index] { question(task) }
        case .decide(let index)?:
            if let task = analysis.tasks[safe: index] { reading(task, index: index) }
        case nil:
            NavigationLink(value: work) {
                MarginLinkLabel(title: work.displayTitle, detail: HomeView.dayLine(work))
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("home.work.a11y"))
            .padding(.horizontal, Raster.side)
            next
        }
    }

    private func label(_ task: TaskResult) -> some View {
        Text(task.label).sized(15, .semibold).foregroundStyle(Color.subtleText).wraps()
    }

    /// Erst die Hilfefrage, direkt darunter die Rechnung mit dem leeren Feld: Dort gehört die Antwort hin. Antippen öffnet die Denkfrage.
    private func question(_ task: TaskResult) -> some View {
        let text: String = HomeView.question(task)
        return Button { Haptics.tick(); onThink() } label: {
            VStack(alignment: .leading, spacing: 0) {
                label(task).padding(.bottom, 4)
                Text(text.keepingSums).sized(19, .medium).foregroundStyle(Color.ink).wraps()
                if AnswerCheck.expected(for: task) != nil {
                    EmptyAnswer(sum: task.question).padding(.top, isSmall ? 10 : 14)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(task.label + ". " + text)
        .padding(.horizontal, Raster.side)
    }

    // MARK: Eine Stelle ist nicht sicher gelesen

    private func reading(_ task: TaskResult, index: Int) -> some View {
        let digits: Bool = OpenCheckCard.comparesDigits(ReadingChoice.options(for: task))
        let neutral = OpenCheckCard.neutral(task)
        // Was beim Entscheiden hilft, nie die andere Lesart.
        let hint: String = digits ? T("open.compare.sheet") : neutral.detail
        return VStack(alignment: .leading, spacing: isSmall ? 10 : 16) {
            Button { Haptics.tick(); onRead() } label: { unclear(task, index: index, title: neutral.title, hint: hint) }
                .buttonStyle(.plain)
                .accessibilityLabel([task.label, neutral.title, hint].filter { !$0.isEmpty }.joined(separator: ". "))
            if let read = ReadingChoice.read(for: task) { answers(read, digits: digits) }
        }
        .padding(.horizontal, Raster.side)
    }

    private func unclear(_ task: TaskResult, index: Int, title: String, hint: String) -> some View {
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(alignment: .center, spacing: 16))
        return layout {
            closeUp(index)
            VStack(alignment: .leading, spacing: 4) {
                label(task)
                Text(title.keepingSums).sized(22, .bold).foregroundStyle(Color.ink).wraps()
                if !hint.isEmpty { Text(hint).sized(15).foregroundStyle(Color.subtleText).wraps() }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contentShape(Rectangle())
    }

    /// Die Handschrift ganz nah. Fehlt die Stelle oder ist sie zu lang, genügt das Blatt darüber.
    @ViewBuilder private func closeUp(_ index: Int) -> some View {
        if let mark = source.mark(for: index), let image = source.images[safe: mark.page],
           let area = SheetFit.closeUp(mark, among: source.marks(onPage: mark.page)) {
            AnswerPhoto(image: image, area: area).frame(width: isLarge ? 220 : isSmall ? 124 : 150)
        }
    }

    private func answers(_ read: String, digits: Bool) -> some View {
        let layout = isLarge ? AnyLayout(VStackLayout(spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            Button(T("open.is.yes")) { onChoose(read) }.buttonStyle(AnswerButtonStyle())
            Button(T("open.is.no")) { isTyping = true }.buttonStyle(AnswerButtonStyle())
        }
        .modifier(WrittenEntry(isShown: $isTyping, isNumber: digits, onDone: onChoose))
    }
}

// MARK: - Noch kein Blatt

/// Vor dem ersten Foto derselbe Aufbau mit dem Beispielblatt: So sieht es nachher aus. In der Karte steht nur eine Aussage; was mit dem
/// Foto geschieht, steht unter dem Knopf (`PhotoGoesTo`).
struct TodayFirst<Title: View>: View {
    @ViewBuilder let title: Title

    private var bounds: SheetBounds? { ExampleWork.image.map { SheetStage.bounds($0, marks: ExampleWork.marks) } }

    var body: some View {
        TodayFrame(bounds: bounds, ratio: ExampleWork.image?.sheetRatio ?? 1) {
            title
        } photo: {
            if let image = ExampleWork.image {
                SheetStage(image: image, marks: ExampleWork.marks, exampleLabel: T("example.caption"))
                    .allowsHitTesting(false)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(T("example.a11y"))
            }
        } card: {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("home.first.title")).sized(26, .bold).foregroundStyle(Color.ink).wraps()
                    .accessibilityAddTraits(.isHeader)
                Text(T("home.first.yellow")).sized(17).foregroundStyle(Color.ink).wraps()
            }
            .padding(.horizontal, Raster.side)
        }
    }
}

/// Unter dem Hauptknopf, solange es noch kein Blatt gibt: wohin das Foto geht und dass Namen vorher abgedeckt werden. Antippen zeigt den
/// vollen Wortlaut.
struct PhotoGoesTo: View {
    let service: String
    @State private var showsAll = false

    var body: some View {
        Button { Haptics.tick(); showsAll = true } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("home.privacy.short", service)).sized(15).wraps()
                HStack(spacing: 6) {
                    Text(T("privacy.leaves")).sized(15, .semibold).wraps()
                    RowChevron()
                }
            }
            .foregroundStyle(Color.ink)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showsAll) { PhotoGoesToSheet(service: service) }
    }
}

private struct PhotoGoesToSheet: View {
    @Environment(\.dismiss) private var dismiss
    let service: String

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                BlockTitle(T("privacy.leaves"))
                Text(T("home.privacy", service)).sized(17).foregroundStyle(Color.ink).wraps()
                Text(T("consent.note")).sized(15).foregroundStyle(Color.subtleText).wraps()
                Button(T("common.close")) { dismiss() }.buttonStyle(QuietButtonStyle(wide: true)).padding(.top, 8)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Raster.side)
            .padding(.top, 28)
            .padding(.bottom, 20)
        }
        .background(Color.ground.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Bausteine

/// „7 · 8 =“ und das leere Feld dahinter. Eine Lösung steht hier nie.
private struct EmptyAnswer: View {
    let sum: String

    var body: some View {
        HStack(spacing: 12) {
            Text(sum.keepingSums).sized(36, .semibold).foregroundStyle(Color.ink).lineLimit(1).minimumScaleFactor(0.4)
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.ink, lineWidth: 2)
                .frame(width: 96, height: 56)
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
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(configuration.isPressed ? Color.boxRight : Color.ground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Color.ink, lineWidth: 2))
            .contentShape(Rectangle())
    }
}
