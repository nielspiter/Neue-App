import SwiftUI
import PhotoCore

/// Eine aufgeschlagene Mappe: Die Papiere liegen als echte ganze Seiten nebeneinander, die Fundstelle ihrer Frist in der Klammer. Was
/// üblicherweise dazugehört und noch fehlt (SOLL.md V3), ist ein leerer Platz in derselben Reihe, mit „Scannen“ gleich darin.
struct FolderView: View {
    let folder: Folder
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var columns: Int { isLarge ? 1 : 2 }
    /// Breite eines Papiers: zwei Spalten mit 17 Abstand.
    private var tile: CGFloat { isLarge ? Typo.contentWidth : ((Typo.contentWidth - 17) / 2).rounded(.down) }

    var body: some View {
        let docs = store.docs(in: folder)
        let check = store.completeness(of: folder)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                head
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(tile), spacing: 17, alignment: .top), count: columns),
                          alignment: .leading, spacing: isLarge ? 0 : 26) {
                    ForEach(docs) { doc in
                        Button { nav.openDoc = doc } label: { paper(doc) }.buttonStyle(.plain)
                    }
                    // Nur der erste leere Platz trägt den dunklen Knopf: eine Haupttaste je Seite.
                    ForEach(check.missing) { kind in gap(kind, isFirst: kind == check.missing.first) }
                }
                .padding(.top, isLarge ? 14 : 26)
                if docs.isEmpty, check.missing.isEmpty {
                    Text(T("folder.emptyHint")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                        .fixedSize(horizontal: false, vertical: true)
                }
                more.padding(.top, 24)
                notes(check)
            }
            .padding(.horizontal, 20).padding(.bottom, 28)
        }
        .background(Palette.paper.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private var head: some View {
        let state = store.state(of: folder)
        return VStack(alignment: .leading, spacing: 3) {
            Button { dismiss() } label: {
                HStack(spacing: 4) {
                    GlyphView(glyph: .back, size: 20, weight: 2)
                    Text(T("tab.archive")).font(Typo.text(17))
                }
                .foregroundStyle(Palette.quiet)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.back"))
            .padding(.leading, -5).padding(.top, 5)
            Text(folder.title).font(Typo.title(for: folder.title)).tracking(-0.5).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 7)
            Text(state.text).font(Typo.text(15, state.isWarning ? .medium : .regular, .subheadline))
                .foregroundStyle(state.isWarning ? Palette.warn : Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Höhe des Papiers samt geöffneter Stelle; danach richten sich alle Plätze, damit die Titel auf einer Höhe stehen.
    /// Ohne Fundstelle in der Mappe entfällt der Platz für die Klammer.
    private var sheetHeight: CGFloat {
        let hasFound = store.docs(in: folder).contains(where: showsFound)
        return (tile * Paper.ratio + (hasFound ? 25 : 0)).rounded()
    }

    private func showsFound(_ doc: Doc) -> Bool {
        guard let d = doc.deadline else { return false }
        return !d.isDone && d.quote != nil && (d.page ?? 1) == 1
    }

    private func paper(_ doc: Doc) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if !isLarge {
                Group {
                    if let d = doc.deadline, !d.isDone, let quote = d.quote, (d.page ?? 1) == 1 {
                        FoundLine(source: .file(store.pdfURL(for: doc)), quote: quote, frame: .page(lens: tile + 12), width: tile)
                    } else {
                        PageMini(url: store.pdfURL(for: doc), width: tile, radius: 5)
                    }
                }
                .frame(height: sheetHeight, alignment: .top)
                .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(doc.title).font(Typo.inColumn(doc.title, 17, .medium, columns: columns)).foregroundStyle(Palette.ink)
                detail(doc)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, isLarge ? 16 : 0).padding(.top, isLarge ? 0 : 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { if isLarge { Hairline() } }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private func detail(_ doc: Doc) -> some View {
        let person = store.person(doc.personID)?.name
        if let d = doc.deadline, !d.isDone {
            let isOver = daysUntil(d.date, from: nav.today) < 0
            Text(d.kind.shortLabel + " " + d.date.numeric)
                .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(isOver ? Palette.warn : Palette.sub)
        } else if doc.missingDeadline {
            Text(T("deadline.missing")).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.warn)
        } else if let person, !doc.title.contains(person) {
            Text(person).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
        }
    }

    /// Leerer Platz für ein Papier, das hier üblicherweise liegt.
    private func gap(_ kind: DocKind, isFirst: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 14) {
                Text(kind.title).font(Typo.inColumn(kind.title, 17, .medium, columns: columns, pad: 28)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Button { nav.scanMissing(kind) } label: {
                    HStack(spacing: 7) {
                        GlyphView(glyph: .scan, size: 18, weight: 2)
                        Text(T("tab.scan"))
                    }
                }
                .buttonStyle(PillButtonStyle(isMain: isFirst))
                .accessibilityLabel(T("tab.scan") + ": " + kind.title)
                .accessibilityIdentifier("scanMissing")
            }
            .padding(14)
            .frame(maxWidth: .infinity)
            .frame(height: isLarge ? nil : sheetHeight)
            .overlay {
                RoundedRectangle(cornerRadius: isLarge ? 16 : 5, style: .continuous)
                    .strokeBorder(Palette.empty, style: StrokeStyle(lineWidth: 1.25, dash: [3.5, 3]))
            }
            Button { store.toggleDismissed(kind) } label: {
                Text(T("check.markNotNeeded")).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.quiet)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("check.markNotNeeded") + ": " + kind.title)
        }
        .padding(.top, isLarge ? 16 : 0)
    }

    private var more: some View {
        Button { nav.scan(into: folder) } label: {
            HStack(spacing: 12) {
                Text(T("folder.addMore")).font(Typo.text(17, .medium)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Chevron()
            }
            .padding(.vertical, 8)
            .frame(minHeight: 52)
            .overlay(alignment: .top) { Hairline() }
            .overlay(alignment: .bottom) { Hairline() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("addToFolder")
    }

    /// Unter den Papieren: was in einer anderen Mappe liegt und was bewusst fehlt.
    @ViewBuilder private func notes(_ check: DocStore.Completeness) -> some View {
        let elsewhere = folder.expectedKinds.filter { check.elsewhere[$0] != nil }
        let dismissed = folder.expectedKinds.filter { store.index.dismissedKinds.contains($0) }
        if !(elsewhere.isEmpty && dismissed.isEmpty) {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(elsewhere) { kind in
                    note(T("check.elsewhere", kind.title, check.elsewhere[kind]?.title ?? ""))
                }
                ForEach(dismissed) { kind in
                    let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
                    layout {
                        note(kind.title + ": " + T("check.notNeeded"))
                        if !isLarge { Spacer(minLength: 0) }
                        Button { store.toggleDismissed(kind) } label: {
                            Text(T("check.needAgain")).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.ink)
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.top, 16)
        }
    }

    private func note(_ text: String) -> some View {
        Text(text).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            .fixedSize(horizontal: false, vertical: true)
            .frame(minHeight: 44, alignment: .leading)
    }
}
