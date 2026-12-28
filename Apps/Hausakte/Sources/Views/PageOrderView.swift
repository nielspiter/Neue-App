import SwiftUI
import UIKit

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
        /// Vierteldrehungen im Uhrzeigersinn („Seiten bearbeiten“); `image` ist schon so gedreht.
        var turns = 0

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

    /// Die Seiten in der Folge dieser Kennungen (nach dem Ziehen). Keine geht verloren, auch wenn eine Kennung fehlt.
    static func ordered(_ pages: [Page], by ids: [Int]) -> [Page] {
        let known = ids.compactMap { id in pages.first { $0.id == id } }
        return known + pages.filter { !ids.contains($0.id) }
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
            PageOrderList(pages: $pages)
        }
        .bottomButton(isPinned: true) {
            Button(T("common.continue")) { onDone(pages.map(\.image)) }
                .buttonStyle(.slab)
                .accessibilityIdentifier("orderDone")
        }
        .background(Palette.paper.ignoresSafeArea())
        .task(id: isSpoken) { await readFirstLines() }
    }
}

/// Eine Seite in der Liste: Bild und Nummer. VoiceOver stellt ohne Ziehen um.
private struct PageOrderRow: View {
    let page: PageOrderView.Page
    let number: Int
    let onMove: (Int) -> Void
    /// Drehen und Entfernen gibt es nur bei „Seiten bearbeiten“.
    var onTurn: (() -> Void)?
    var onRemove: (() -> Void)?

    var body: some View {
        HStack(spacing: PageOrderList.gap) {
            PageThumb(image: page.image)
            Text(T("order.page", number)).font(Typo.text(17, .medium)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if let onTurn { tool("rotate.right", T("pages.turn"), onTurn) }
            if let onRemove { tool("trash", T("pages.remove"), onRemove) }
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(page.spoken(number))
        .accessibilityAction(named: T("order.up")) { onMove(-1) }
        .accessibilityAction(named: T("order.down")) { onMove(1) }
        .accessibilityActions {
            if let onTurn { Button(T("pages.turn"), action: onTurn) }
            if let onRemove { Button(T("pages.remove"), action: onRemove) }
        }
    }

    private func tool(_ symbol: String, _ label: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 19, weight: .medium)).foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Die Seiten mit den Griffen von iOS. Als Liste aus UIKit, weil sich nur dort die Farbe der Griffe setzen lässt: In einer `List` sind sie so
/// blass, dass man sie übersieht. Ziehen, Weiterrollen am Rand und VoiceOver kommen von iOS. Linien und Griffe enden bündig mit dem Knopf darunter.
struct PageOrderList: UIViewRepresentable {
    static let gap: CGFloat = 16
    /// Breite des kleinen Bilds; die Linien beginnen unter dem Text.
    static let thumb = CGSize(width: 60, height: 85)

    @Binding var pages: [PageOrderView.Page]
    var onTurn: ((Int) -> Void)?
    var onRemove: ((Int) -> Void)?

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UICollectionView {
        let coordinator = context.coordinator
        var config = UICollectionLayoutListConfiguration(appearance: .plain)
        config.backgroundColor = .clear
        config.itemSeparatorHandler = { [weak coordinator] path, standard in
            var line = standard
            line.topSeparatorVisibility = .hidden
            line.bottomSeparatorVisibility = path.item + 1 == coordinator?.parent.pages.count ? .hidden : .visible
            line.bottomSeparatorInsets = NSDirectionalEdgeInsets(top: 0, leading: Self.thumb.width + Self.gap, bottom: 0, trailing: 0)
            line.color = UIColor(Palette.hair)
            return line
        }
        let layout = UICollectionViewCompositionalLayout { _, environment in
            let section = NSCollectionLayoutSection.list(using: config, layoutEnvironment: environment)
            section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20)
            return section
        }
        let view = UICollectionView(frame: .zero, collectionViewLayout: layout)
        view.backgroundColor = .clear
        view.allowsSelection = false
        coordinator.connect(view)
        return view
    }

    func updateUIView(_ view: UICollectionView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.show()
    }

    @MainActor
    final class Coordinator {
        var parent: PageOrderList
        private var source: UICollectionViewDiffableDataSource<Int, Int>?

        init(_ parent: PageOrderList) { self.parent = parent }

        func connect(_ view: UICollectionView) {
            let cell = UICollectionView.CellRegistration<UICollectionViewListCell, Int> { [weak self] cell, _, id in
                self?.fill(cell, id)
            }
            let source = UICollectionViewDiffableDataSource<Int, Int>(collectionView: view) { view, path, id in
                view.dequeueConfiguredReusableCell(using: cell, for: path, item: id)
            }
            source.reorderingHandlers.canReorderItem = { _ in true }
            source.reorderingHandlers.didReorder = { [weak self] change in self?.reorder(change.finalSnapshot.itemIdentifiers) }
            self.source = source
        }

        /// Reihenfolge und Nummern wie in `pages`.
        func show() {
            guard let source else { return }
            let ids = parent.pages.map(\.id), shown = Set(source.snapshot().itemIdentifiers), isNew = shown.isEmpty
            var snapshot = NSDiffableDataSourceSnapshot<Int, Int>()
            snapshot.appendSections([0])
            snapshot.appendItems(ids)
            snapshot.reconfigureItems(ids.filter(shown.contains))
            source.apply(snapshot, animatingDifferences: !isNew)
        }

        func reorder(_ ids: [Int]) {
            parent.pages = PageOrderView.ordered(parent.pages, by: ids)
        }

        private func fill(_ cell: UICollectionViewListCell, _ id: Int) {
            guard let i = parent.pages.firstIndex(where: { $0.id == id }) else { return }
            let onMove: (Int) -> Void = { [weak self] step in
                guard let self else { return }
                self.parent.pages = PageOrderView.moved(self.parent.pages, id, by: step)
            }
            let turn: (() -> Void)? = parent.onTurn.map { action in { action(id) } }
            // Eine Seite bleibt immer: Ein Papier ohne Seiten gibt es nicht.
            let remove: (() -> Void)? = parent.pages.count > 1 ? parent.onRemove.map { action in { action(id) } } : nil
            let row = PageOrderRow(page: parent.pages[i], number: i + 1, onMove: onMove, onTurn: turn, onRemove: remove)
            cell.contentConfiguration = UIHostingConfiguration { row.dynamicTypeSize(...Typo.largest) }.margins(.all, 0)
            var ground = UIBackgroundConfiguration.clear()
            ground.backgroundColor = UIColor(Palette.paper)
            cell.backgroundConfiguration = ground
            cell.preservesSuperviewLayoutMargins = false
            cell.directionalLayoutMargins = .zero
            let handle = UICellAccessory.ReorderOptions(reservedLayoutWidth: .actual, tintColor: UIColor(Palette.sub), showsVerticalSeparator: false)
            cell.accessories = [.reorder(displayed: .always, options: handle)]
        }
    }
}

/// Kleines Bild einer Seite. Fotos haben oft 12 Megapixel; zehn davon in voller Größe wären zu viel Speicher.
private struct PageThumb: View {
    let image: UIImage
    @State private var small: UIImage?
    private static let box = PageOrderList.thumb

    var body: some View {
        ZStack {
            if let small {
                Image(uiImage: small).resizable().scaledToFit()
                    .overlay(Rectangle().strokeBorder(Palette.hair, lineWidth: 1))
            }
        }
        .frame(width: Self.box.width, height: Self.box.height)
        .accessibilityHidden(true)
        .task(id: ObjectIdentifier(image)) {
            let scale = 3 * min(Self.box.width / max(image.size.width, 1), Self.box.height / max(image.size.height, 1))
            let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            small = await image.byPreparingThumbnail(ofSize: size) ?? image
        }
    }
}
