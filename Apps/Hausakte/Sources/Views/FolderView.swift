import SwiftUI
import PhotoCore

/// Eine Mappe: Vollständigkeits-Check (SOLL.md V3) oben, darunter die Papiere mit Aktenzeichen.
struct FolderView: View {
    let folder: Folder
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let docs = store.docs(in: folder)
        let check = store.completeness(of: folder)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Button { dismiss() } label: {
                    HStack(spacing: 4) {
                        GlyphView(glyph: .back, size: 16, weight: 2)
                        Text(T("tab.archive")).font(Typo.text(15, .semibold))
                    }
                    .foregroundStyle(Palette.ink)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20).padding(.top, 8)
                .accessibilityLabel(T("common.back"))

                ScreenHeader(meta: T("folder.meta", folder.number, docs.count), title: folder.title)

                if !folder.expectedKinds.isEmpty {
                    SectionLabel(title: T("folder.check"),
                                 detail: check.isComplete ? T("folder.complete") : T("folder.gaps", check.missing.count))
                        .padding(.top, 18)
                    VStack(spacing: 0) {
                        ForEach(folder.expectedKinds) { kind in checkRow(kind, present: check.present.contains(kind)) }
                    }
                    .padding(.horizontal, 20).padding(.top, 6)
                }

                SectionLabel(title: T("folder.papers")).padding(.top, 22)
                if docs.isEmpty {
                    Text(T("folder.emptyHint")).font(Typo.text(15)).foregroundStyle(Palette.sub)
                        .padding(.horizontal, 20).padding(.top, 8)
                }
                VStack(spacing: 0) {
                    ForEach(docs) { doc in
                        Button { nav.openDoc = doc } label: { docRow(doc) }.buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20).padding(.top, 4)
            }
            .padding(.bottom, 24)
        }
        .background(Palette.paper.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func checkRow(_ kind: DocKind, present: Bool) -> some View {
        let dismissed = store.index.dismissedKinds.contains(kind)
        return HStack(spacing: 10) {
            Text(present ? "✓" : dismissed ? "–" : "!")
                .font(Typo.text(17, .bold))
                .foregroundStyle(present ? Palette.ok : dismissed ? Palette.sub : Palette.warn)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 1) {
                Text(kind.title).font(Typo.text(16, .semibold)).foregroundStyle(Palette.ink)
                Text(present ? T("check.present") : dismissed ? T("check.notNeeded") : T("check.missing"))
                    .font(Typo.text(14, .regular, .subheadline))
                    .foregroundStyle(present || dismissed ? Palette.sub : Palette.warn)
            }
            Spacer()
            if !present {
                Menu {
                    Button(T("tab.scan")) { nav.scanRequest += 1 }
                    Button(dismissed ? T("check.needAgain") : T("check.markNotNeeded")) { store.toggleDismissed(kind) }
                } label: {
                    Text(T("common.change")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub).underline()
                }
            }
        }
        .padding(.vertical, 9)
        .hairline()
        .accessibilityElement(children: .combine)
    }

    private func docRow(_ doc: Doc) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(doc.reference).font(Typo.mono(12)).foregroundStyle(Palette.sub).frame(width: 48, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(doc.title).font(Typo.text(17, .bold)).foregroundStyle(Palette.ink)
                let person = store.person(doc.personID)?.name ?? T("person.household")
                Text(doc.kind.title + " · " + person + " · " + T("doc.pages", doc.pageCount))
                    .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                if let d = doc.deadline {
                    Text(d.kind.label + " " + d.date.numeric).font(Typo.text(14, .bold, .subheadline)).foregroundStyle(Palette.warn)
                } else if doc.missingDeadline {
                    Text("! " + T("deadline.notFound")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                }
            }
            Spacer()
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .hairline()
    }
}
