import SwiftUI
import PhotoCore

/// Eine Mappe im Stil „Klammer“: Vollständigkeits-Check (SOLL.md V3) als graue Fläche, darunter die Papiere mit
/// Seitenvorschau und Frist.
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
                Button { dismiss() } label: {
                    HStack(spacing: 4) {
                        GlyphView(glyph: .back, size: 16, weight: 2)
                        Text(T("tab.archive")).font(Typo.text(16))
                    }
                    .foregroundStyle(Palette.quiet)
                    .tapArea()
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20).padding(.top, 8)
                .accessibilityLabel(T("common.back"))

                ScreenHeader(meta: T("folder.meta", folder.number, docs.count), title: folder.title)

                if !folder.expectedKinds.isEmpty {
                    SectionLabel(title: T("folder.check"),
                                 detail: check.isComplete ? nil : T("folder.gaps", check.missing.count))
                        .padding(.top, 22)
                    VStack(spacing: 0) {
                        ForEach(Array(folder.expectedKinds.enumerated()), id: \.element.id) { i, kind in
                            checkRow(kind, present: check.present.contains(kind), divider: i > 0)
                        }
                    }
                    .surfaceBox()
                    .padding(.horizontal, 20).padding(.top, 10)
                }

                SectionLabel(title: T("folder.papers")).padding(.top, 24)
                if docs.isEmpty {
                    Text(T("folder.emptyHint")).font(Typo.text(15)).foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 20).padding(.top, 8)
                }
                if !docs.isEmpty {
                    VStack(spacing: 0) {
                        ForEach(Array(docs.enumerated()), id: \.element.id) { i, doc in
                            Button { nav.openDoc = doc } label: { docRow(doc, divider: i > 0) }.buttonStyle(.plain)
                        }
                    }
                    .surfaceBox()
                    .padding(.horizontal, 20).padding(.top, 10)
                }
            }
            .padding(.bottom, 24)
        }
        .background(Palette.paper.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func checkRow(_ kind: DocKind, present: Bool, divider: Bool) -> some View {
        let dismissed = store.index.dismissedKinds.contains(kind)
        return HStack(spacing: 12) {
            Image(systemName: present ? "checkmark" : dismissed ? "minus" : "exclamationmark")
                .font(.body.weight(.semibold))
                .accessibilityHidden(true)
                .foregroundStyle(present ? Palette.ok : dismissed ? Palette.sub : Palette.missing)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 1) {
                Text(kind.title).font(Typo.fitting(kind.title, 16, inset: 190)).foregroundStyle(Palette.ink)
                Text(present ? T("check.present") : dismissed ? T("check.notNeeded") : T("check.missing"))
                    .font(Typo.text(14, .regular, .subheadline))
                    .foregroundStyle(present || dismissed ? Palette.sub : Palette.missing)
            }
            Spacer()
            if !present {
                Menu {
                    Button(T("tab.scan")) { nav.request = .scan }
                    Button(dismissed ? T("check.needAgain") : T("check.markNotNeeded")) { store.toggleDismissed(kind) }
                } label: {
                    Text(T("common.change")).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.quiet)
                        .lineLimit(1).fixedSize()
                        .tapArea()
                }
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .overlay(alignment: .top) {
            if divider { Rectangle().fill(Palette.hair).frame(height: 1).padding(.horizontal, 16) }
        }
        .accessibilityElement(children: .combine)
    }

    private func docRow(_ doc: Doc, divider: Bool) -> some View {
        HStack(alignment: .top, spacing: 14) {
            if !typeSize.isAccessibilitySize { PageThumb(url: store.pdfURL(for: doc)) }
            VStack(alignment: .leading, spacing: 2) {
                Text(doc.title).font(Typo.fitting(doc.title, 17, inset: typeSize.isAccessibilitySize ? 72 : 150)).foregroundStyle(Palette.ink)
                let person = store.person(doc.personID)?.name ?? T("person.household")
                let kind = doc.kind.title == doc.title ? [] : [doc.kind.title]
                Text((kind + [person, T("doc.pages", doc.pageCount)]).joined(separator: " · "))
                    .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                if let d = doc.deadline {
                    Text(d.kind.label + " " + d.date.numeric).font(Typo.text(14, .semibold, .subheadline))
                        .foregroundStyle(daysUntil(d.date, from: nav.today) <= 30 ? Palette.warn : Palette.quiet)
                } else if doc.missingDeadline {
                    Text(T("deadline.enterRow")).font(Typo.text(14, .semibold, .subheadline)).foregroundStyle(Palette.warn)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .contentShape(Rectangle())
        .overlay(alignment: .top) {
            if divider { Rectangle().fill(Palette.hair).frame(height: 1).padding(.horizontal, 16) }
        }
    }
}
