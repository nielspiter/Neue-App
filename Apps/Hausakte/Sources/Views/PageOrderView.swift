import SwiftUI

/// Vom Einlesen bis zum Ablegen: bei mehreren Fotos zuerst die Reihenfolge der Seiten, dann „Ablegen“.
struct FilingFlow: View {
    let pages: ScannedPages
    var expected: DocKind?
    var folderHint: Folder?
    /// Die Reihenfolge steht fest: jetzt sichern.
    let onOrdered: (PageSource) -> Void
    let onNext: () -> Void
    let onRescan: () -> Void
    let onClose: () -> Void
    @State private var ordered: PageSource?

    var body: some View {
        if pages.asksOrder, ordered == nil, case .images(let images) = pages.source {
            PageOrderView(images: images, onDone: { images in
                let source = PageSource.images(images)
                onOrdered(source)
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
    }

    let onDone: ([UIImage]) -> Void
    let onClose: () -> Void
    @State private var pages: [Page]

    init(images: [UIImage], onDone: @escaping ([UIImage]) -> Void, onClose: @escaping () -> Void) {
        self.onDone = onDone
        self.onClose = onClose
        _pages = State(initialValue: Self.numbered(images))
    }

    static func numbered(_ images: [UIImage]) -> [Page] { images.enumerated().map { Page(id: $0.offset, image: $0.element) } }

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
    }

    private func row(_ page: Page, number: Int) -> some View {
        HStack(spacing: 16) {
            PageThumb(image: page.image)
            Text(T("order.page", number)).font(Typo.text(17, .medium)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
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
