import SwiftUI

/// Vom Einlesen bis zum Ablegen: bei mehreren Fotos zuerst die Reihenfolge der Seiten, dann „Ablegen“.
struct FilingFlow: View {
    let pages: ScannedPages
    var expected: DocKind?
    var folderHint: Folder?
    /// Die Reihenfolge wurde geändert: neu sichern.
    let onOrdered: (PageSource) -> Void
    let onNext: () -> Void
    let onRescan: () -> Void
    let onClose: () -> Void
    @State private var ordered: PageSource?

    var body: some View {
        if pages.asksOrder, ordered == nil, case .images(let images) = pages.source {
            PageOrderView(images: images, onDone: { sorted in
                let source = PageSource.images(sorted)
                if !sorted.elementsEqual(images, by: { $0 === $1 }) { onOrdered(source) }
                ordered = source
            }, onClose: onClose)
        } else {
            FilingView(id: pages.id, source: ordered ?? pages.source, gap: pages.gap, expected: expected, folderHint: folderHint,
                       onNext: onNext, onRescan: onRescan, onClose: onClose)
        }
    }
}

/// Gewählte Fotos in ihrer Reihenfolge, umstellen am Griff rechts. Bei Scans nicht nötig, dort blättert man der Reihe nach.
struct PageOrderView: View {
    struct Page: Identifiable {
        let id: Int
        let image: UIImage
        /// Erste gelesene Zeile, für VoiceOver.
        var line = ""

        func spoken(_ number: Int) -> String { line.isEmpty ? T("order.page", number) : T("order.page", number) + ", " + line }
    }

    let onDone: ([UIImage]) -> Void
    let onClose: () -> Void
    @State private var pages: [Page]
    @Environment(\.accessibilityVoiceOverEnabled) private var isSpoken

    init(images: [UIImage], onDone: @escaping ([UIImage]) -> Void, onClose: @escaping () -> Void) {
        self.onDone = onDone
        self.onClose = onClose
        _pages = State(initialValue: Self.numbered(images))
    }

    static func numbered(_ images: [UIImage]) -> [Page] { images.enumerated().map { Page(id: $0.offset, image: $0.element) } }

    /// Eine Seite um einen Platz nach oben (-1) oder unten (1).
    static func moved(_ pages: [Page], _ id: Int, by step: Int) -> [Page] {
        guard let from = pages.firstIndex(where: { $0.id == id }), pages.indices.contains(from + step) else { return pages }
        var out = pages
        out.swapAt(from, from + step)
        return out
    }

    /// Woran eine Seite zu erkennen ist, ohne sie zu sehen: ihre erste Zeile mit einem Wort.
    static func firstLine(of image: UIImage) async -> String {
        let scale = min(1, 1200 / max(image.size.width, image.size.height, 1))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let small = await image.byPreparingThumbnail(ofSize: size) ?? image
        return await TextRecognizer.lines(in: small).map(\.text).first { $0.filter(\.isLetter).count >= 3 } ?? ""
    }

    private func readFirstLines() async {
        guard isSpoken else { return }
        for page in pages where page.line.isEmpty {
            let line = await Self.firstLine(of: page.image)
            guard !Task.isCancelled else { return }
            if let i = pages.firstIndex(where: { $0.id == page.id }) { pages[i].line = line }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Button(action: onClose) { RoundLabel(glyph: .close) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.cancel"))
                ScreenHeader(title: T("order.title")).padding(.top, 6)
                Text(T("order.body")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 20).padding(.top, 5).padding(.bottom, 10)
            List {
                ForEach(Array(pages.enumerated()), id: \.element.id) { i, page in
                    row(page, number: i + 1)
                }
                .onMove { pages.move(fromOffsets: $0, toOffset: $1) }
                .listRowBackground(Palette.paper)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .environment(\.editMode, .constant(.active))
        }
        .bottomButton(isPinned: true) {
            Button(T("common.continue")) { onDone(pages.map(\.image)) }
                .buttonStyle(.slab)
                .accessibilityIdentifier("orderDone")
        }
        .background(Palette.paper.ignoresSafeArea())
        .task(id: isSpoken) { await readFirstLines() }
    }

    private func row(_ page: Page, number: Int) -> some View {
        HStack(spacing: 16) {
            PageThumb(image: page.image)
            Text(T("order.page", number)).font(Typo.text(17, .medium)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(page.spoken(number))
        .accessibilityAction(named: T("order.up")) { pages = Self.moved(pages, page.id, by: -1) }
        .accessibilityAction(named: T("order.down")) { pages = Self.moved(pages, page.id, by: 1) }
    }
}

/// Kleines Bild einer Seite. Fotos haben oft 12 Megapixel; zehn davon in voller Größe wären zu viel Speicher.
private struct PageThumb: View {
    let image: UIImage
    @State private var small: UIImage?
    private static let box = CGSize(width: 84, height: 112)

    var body: some View {
        ZStack {
            if let small {
                Image(uiImage: small).resizable().scaledToFit()
                    .overlay(Rectangle().strokeBorder(Palette.hair, lineWidth: 1))
            }
        }
        .frame(width: Self.box.width, height: Self.box.height)
        .accessibilityHidden(true)
        .task {
            let scale = 3 * min(Self.box.width / max(image.size.width, 1), Self.box.height / max(image.size.height, 1))
            let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            small = await image.byPreparingThumbnail(ofSize: size) ?? image
        }
    }
}
