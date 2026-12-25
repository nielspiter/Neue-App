import SwiftUI
import PhotoCore

/// Eine aufgeschlagene Mappe: Die Papiere liegen als echte Seiten nebeneinander. Was üblicherweise dazugehört und noch
/// fehlt (SOLL.md V3), ist ein leerer Platz in derselben Reihe, mit „Scannen“ gleich darin.
struct FolderView: View {
    let folder: Folder
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let docs = store.docs(in: folder)
        let check = store.completeness(of: folder)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                head(docs.count)
                VStack(alignment: .leading, spacing: 0) {
                    LazyVGrid(columns: grid, alignment: .leading, spacing: 26) {
                        ForEach(docs) { doc in
                            Button { nav.openDoc = doc } label: { SheetTile(doc: doc, columns: columns) }.buttonStyle(.plain)
                        }
                        ForEach(check.missing) { kind in gap(kind) }
                    }
                    .padding(.horizontal, 20)
                    if docs.isEmpty, check.missing.isEmpty {
                        Text(T("folder.emptyHint")).font(Typo.text(16)).foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 20).padding(.top, 52)
                    }
                    notes(check)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.paper.padding(.top, Self.overlap))
                .padding(.top, -Self.overlap)
            }
            .padding(.bottom, 28)
        }
        .background(alignment: .top) {
            // Beim Ziehen nach unten bleibt der Karton zu sehen.
            Palette.folderFront.frame(height: 120)
        }
        .background(Palette.paper.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    /// So weit liegen die Papiere auf dem Kopf der Mappe.
    private static let overlap: CGFloat = 26
    private var columns: Int { typeSize.isAccessibilitySize ? 1 : 2 }
    private var grid: [GridItem] { Array(repeating: GridItem(.flexible(), spacing: 17, alignment: .top), count: columns) }

    private func head(_ count: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Button { dismiss() } label: {
                HStack(spacing: 4) {
                    GlyphView(glyph: .back, size: 16, weight: 2)
                    Text(T("tab.archive")).font(Typo.text(16))
                }
                .foregroundStyle(Palette.folderSub)
                .tapArea()
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.back"))
            Text(folder.title).font(Typo.title(for: folder.title)).foregroundStyle(Palette.folderInk)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 14)
            Text(T("folder.meta", folder.number, count)).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.folderSub)
        }
        .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 20 + Self.overlap)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.folderFront)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.folderEdge).frame(height: 1) }
    }

    /// Leerer Platz für ein Papier, das hier üblicherweise liegt.
    private func gap(_ kind: DocKind) -> some View {
        let shape = RoundedRectangle(cornerRadius: 4, style: .continuous)
        return VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(kind.title).font(Typo.inColumn(kind.title, 17, columns: columns, pad: 32)).foregroundStyle(Palette.ink)
                Text(T("check.missing")).font(Typo.text(14, .medium, .subheadline)).foregroundStyle(Palette.missing)
                Spacer(minLength: 16)
                Button { nav.scanMissing(kind) } label: {
                    HStack(spacing: 7) {
                        GlyphView(glyph: .scan, size: 18, weight: 2)
                        Text(T("tab.scan")).font(Typo.text(15, .semibold, .subheadline)).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(Palette.ink)
                    .padding(.horizontal, 14).frame(minHeight: 44)
                    .background(Palette.card, in: Capsule())
                    .overlay(Capsule().stroke(Palette.hair, lineWidth: 1))
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("tab.scan") + ": " + kind.title)
                .accessibilityIdentifier("scanMissing")
            }
            .fixedSize(horizontal: false, vertical: columns == 1)
            .padding(14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .modifier(SheetFormat(isOn: columns > 1))
            .background(Palette.paper, in: shape)
            .overlay(shape.stroke(Palette.sub.opacity(0.55), style: StrokeStyle(lineWidth: 1.3, dash: [5, 4])))

            Button { store.toggleDismissed(kind) } label: {
                Text(T("check.markNotNeeded")).font(Typo.text(14, .medium, .subheadline)).foregroundStyle(Palette.quiet)
                    .multilineTextAlignment(.leading)
                    .tapArea()
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("check.markNotNeeded") + ": " + kind.title)
        }
    }

    /// Unter den Papieren: was in einer anderen Mappe liegt und was bewusst fehlt.
    @ViewBuilder private func notes(_ check: DocStore.Completeness) -> some View {
        let elsewhere = folder.expectedKinds.filter { check.elsewhere[$0] != nil }
        let dismissed = folder.expectedKinds.filter { store.index.dismissedKinds.contains($0) }
        if !(elsewhere.isEmpty && dismissed.isEmpty) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(elsewhere) { kind in
                    Text(T("check.elsewhere", kind.title, check.elsewhere[kind]?.title ?? ""))
                        .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: 44, alignment: .leading)
                }
                ForEach(dismissed) { kind in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(kind.title + ": " + T("check.notNeeded"))
                            .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        Button { store.toggleDismissed(kind) } label: {
                            Text(T("check.needAgain")).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.quiet)
                                .lineLimit(1).fixedSize().tapArea()
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(minHeight: 44)
                }
            }
            .padding(.horizontal, 20).padding(.top, 30)
        }
    }
}

/// Blattformat A4 für den leeren Platz; bei sehr großer Schrift so hoch wie der Text.
private struct SheetFormat: ViewModifier {
    let isOn: Bool

    @ViewBuilder func body(content: Content) -> some View {
        if isOn {
            Color.clear.aspectRatio(595.0 / 842.0, contentMode: .fit).overlay { content }
        } else {
            content
        }
    }
}
