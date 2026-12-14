import SwiftUI
import PDFKit
import PhotoCore

/// Ein Papier als „Deckblatt“ (Platz 1): Aktenzeichen, Frist mit Textstelle, deutlicher Umschalter „Original“ / „Text“,
/// Teilen als ein breiter Knopf. Kein Wasserzeichen.
struct DocumentView: View {
    let docID: UUID
    @Environment(DocStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var showText = false
    @State private var editDeadline = false
    @State private var confirmDelete = false
    @State private var renaming = false
    @State private var newTitle = ""

    private var doc: Doc? { store.docs.first { $0.id == docID } }

    var body: some View {
        Group {
            if let doc {
                content(doc)
            } else {
                Text(T("doc.gone")).font(Typo.text(16)).foregroundStyle(Palette.sub)
            }
        }
        .background(Palette.paper.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(T("common.close")) { dismiss() }.foregroundStyle(Palette.ink)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ doc: Doc) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("doc.meta", doc.reference, doc.created.numeric).uppercased())
                    .font(Typo.mono(12)).tracking(0.6).foregroundStyle(Palette.sub)
                    .padding(.horizontal, 20)
                Text(doc.title.uppercased()).font(Typo.head(36)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20).padding(.top, 2)
                    .accessibilityAddTraits(.isHeader)
                Text(doc.kind.title + " · " + (store.person(doc.personID)?.name ?? T("person.household")) + " · "
                     + T("doc.pages", doc.pageCount))
                    .font(Typo.text(15)).foregroundStyle(Palette.sub)
                    .padding(.horizontal, 20).padding(.top, 4)
                folderTag(doc)

                deadlineBlock(doc).padding(.horizontal, 20).padding(.top, 16)

                switcher.padding(.horizontal, 20).padding(.top, 18)
                if showText {
                    textPages(doc).padding(.horizontal, 20).padding(.top, 10)
                } else {
                    PDFKitView(url: store.pdfURL(for: doc))
                        .frame(height: 470)
                        .ruled(Palette.hair)
                        .padding(.horizontal, 20).padding(.top, 10)
                        .accessibilityLabel(T("doc.original"))
                }

                ShareLink(item: store.pdfURL(for: doc), preview: SharePreview(doc.title)) {
                    HStack(spacing: 10) {
                        GlyphView(glyph: .share, size: 20, weight: 2)
                        Text(T("doc.share"))
                    }
                }
                .buttonStyle(.slab)
                .padding(.horizontal, 20).padding(.top, 18)

                HStack(spacing: 18) {
                    UnderlineLink(title: T("doc.editDeadline")) { editDeadline = true }
                    Menu {
                        ForEach(Folder.allCases) { f in
                            Button(f.title) { var d = doc; d.folder = f; store.update(d) }
                        }
                    } label: {
                        Text(T("doc.moveFolder")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub).underline()
                    }
                    Menu {
                        Button(T("person.household")) { var d = doc; d.personID = nil; store.update(d) }
                        ForEach(store.people) { p in Button(p.name) { var d = doc; d.personID = p.id; store.update(d) } }
                    } label: {
                        Text(T("filing.person")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub).underline()
                    }
                    UnderlineLink(title: T("doc.rename")) { newTitle = doc.title; renaming = true }
                }
                .padding(.horizontal, 20).padding(.top, 14)

                Button(T("doc.delete"), role: .destructive) { confirmDelete = true }
                    .font(Typo.text(15, .semibold))
                    .foregroundStyle(Palette.warn)
                    .padding(.horizontal, 20).padding(.top, 22)
            }
            .padding(.bottom, 30)
        }
        .sheet(isPresented: $editDeadline) {
            DeadlineEditor(deadline: doc.deadline, suggestedKind: doc.kind.usualDeadline) { new in
                var d = doc
                d.deadline = new
                store.update(d)
                if new?.remind == true { Task { _ = await Reminders.requestPermission() } }
            }
        }
        .confirmationDialog(T("doc.deleteConfirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("doc.delete"), role: .destructive) {
                store.delete(doc)
                dismiss()
            }
        }
        .alert(T("doc.rename"), isPresented: $renaming) {
            TextField(T("filing.titlePlaceholder"), text: $newTitle)
            Button(T("common.save")) {
                var d = doc
                let clean = newTitle.trimmingCharacters(in: .whitespaces)
                if !clean.isEmpty { d.title = clean; store.update(d) }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    private func folderTag(_ doc: Doc) -> some View {
        Text(doc.folder.title).font(Typo.text(13, .bold, .caption)).foregroundStyle(Palette.ink)
            .padding(.leading, 8).padding(.vertical, 2)
            .overlay(alignment: .leading) { Rectangle().fill(Palette.tab).frame(width: 5) }
            .padding(.horizontal, 20).padding(.top, 8)
    }

    @ViewBuilder private func deadlineBlock(_ doc: Doc) -> some View {
        if let d = doc.deadline {
            let days = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: .now),
                                                       to: Calendar.current.startOfDay(for: d.date)).day ?? 0
            VStack(alignment: .leading, spacing: 6) {
                Text(d.kind.label + " " + d.date.numeric).font(Typo.text(22, .bold, .title3)).foregroundStyle(Palette.warn)
                (Text(days >= 0 ? T("doc.inDays", days) : T("doc.daysAgo", -days)).foregroundColor(Palette.ink)
                    + Text(d.remind ? " · " + T("doc.remindOn", d.reminderDate().numeric) : " · " + T("remind.off"))
                    .foregroundColor(Palette.sub))
                    .font(Typo.text(15))
                if let q = d.quote {
                    QuoteBox(quote: q, source: sourceLine(d))
                } else {
                    Text(T("certainty.manual")).font(Typo.mono(11.5)).foregroundStyle(Palette.sub)
                }
            }
        } else {
            Button { editDeadline = true } label: {
                Text(T("deadline.notFound") + " ›").font(Typo.text(15, .semibold)).foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .ruled(Palette.warn, dashed: true)
            }
            .buttonStyle(.plain)
        }
    }

    /// Deutlicher Umschalter „Original ansehen“ / „Text“.
    private var switcher: some View {
        HStack(spacing: 0) {
            segment(T("doc.original"), on: !showText) { showText = false }
            segment(T("doc.text"), on: showText) { showText = true }
        }
        .ruled()
    }

    private func segment(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(Typo.text(16, .bold))
                .foregroundStyle(on ? Palette.onInk : Palette.ink)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(on ? Palette.ink : Color.clear)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func textPages(_ doc: Doc) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(doc.pageTexts.enumerated()), id: \.offset) { i, text in
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("doc.textPage", i + 1).uppercased()).font(Typo.mono(11.5)).foregroundStyle(Palette.sub)
                    Text(text.isEmpty ? T("doc.noText") : text).font(Typo.text(15)).foregroundStyle(Palette.ink)
                        .textSelection(.enabled)
                }
            }
        }
    }
}

/// PDF-Ansicht von PDFKit (blättern, zoomen).
struct PDFKitView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.backgroundColor = .clear
        view.document = PDFDocument(url: url)
        return view
    }

    func updateUIView(_ view: PDFView, context: Context) {
        if view.document?.documentURL != url { view.document = PDFDocument(url: url) }
    }
}
