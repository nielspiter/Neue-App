import SwiftUI
import PDFKit
import PhotoCore

/// Ein Papier im Stil „Klammer“: Titel und Angaben, die Seiten in einer grauen Fläche (Umschalter „Original“ /
/// „Text“), darunter die Frist mit großer Zahl in Amethyst und die Textstelle in der Klammer; Teilen als Pille.
/// Kein Wasserzeichen.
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
                Button(T("common.close")) { dismiss() }.foregroundStyle(Palette.tab)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func subtitle(_ doc: Doc) -> String {
        let person: String = store.person(doc.personID)?.name ?? T("person.household")
        let pages: String = T("doc.pages", doc.pageCount)
        return [doc.kind.title, pages, person].joined(separator: " · ")
    }

    private func metaLine(_ doc: Doc) -> Text {
        let folder: Text = Text(doc.folder.title).foregroundColor(Palette.tab).bold()
        let rest: String = " · " + T("doc.meta", doc.reference, doc.created.numeric)
        return folder + Text(rest).foregroundColor(Palette.sub)
    }

    private func content(_ doc: Doc) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(doc.title).font(Typo.title).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20)
                    .accessibilityAddTraits(.isHeader)
                Text(subtitle(doc))
                    .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20).padding(.top, 4)
                metaLine(doc)
                    .font(Typo.text(13, .regular, .footnote))
                    .padding(.horizontal, 20).padding(.top, 4)

                VStack(spacing: 12) {
                    switcher
                    if showText {
                        textPages(doc)
                    } else {
                        PDFKitView(url: store.pdfURL(for: doc))
                            .frame(height: 400)
                            .background(Palette.card)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 4)
                            .accessibilityLabel(T("doc.original"))
                    }
                }
                .padding(14)
                .surfaceBox()
                .padding(.horizontal, 20).padding(.top, 16)

                deadlineBlock(doc).padding(.horizontal, 20).padding(.top, 18)

                ShareLink(item: store.pdfURL(for: doc), preview: SharePreview(doc.title)) {
                    HStack(spacing: 10) {
                        GlyphView(glyph: .share, size: 20, weight: 2)
                        Text(T("doc.share"))
                    }
                }
                .buttonStyle(.slab)
                .padding(.horizontal, 20).padding(.top, 22)

                HStack(spacing: 18) {
                    UnderlineLink(title: T("doc.editDeadline")) { editDeadline = true }
                    Menu {
                        ForEach(Folder.allCases) { f in
                            Button(f.title) { var d = doc; d.folder = f; store.update(d) }
                        }
                    } label: {
                        Text(T("doc.moveFolder")).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.tab)
                    }
                    Menu {
                        Button(T("person.household")) { var d = doc; d.personID = nil; store.update(d) }
                        ForEach(store.people) { p in Button(p.name) { var d = doc; d.personID = p.id; store.update(d) } }
                    } label: {
                        Text(T("filing.person")).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.tab)
                    }
                    UnderlineLink(title: T("doc.rename")) { newTitle = doc.title; renaming = true }
                }
                .lineLimit(1).minimumScaleFactor(0.8)
                .padding(.horizontal, 20).padding(.top, 16)

                Button(T("doc.delete"), role: .destructive) { confirmDelete = true }
                    .font(Typo.text(15, .semibold))
                    .foregroundStyle(Palette.warn)
                    .padding(.horizontal, 20).padding(.top, 22)
            }
            .padding(.top, 4)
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

    /// Frist: Datum groß in Amethyst (dringend: Fristrot), Art und Erinnerung daneben, darunter die Textstelle.
    @ViewBuilder private func deadlineBlock(_ doc: Doc) -> some View {
        if let d = doc.deadline {
            let days = daysUntil(d.date)
            let urgent = days <= 7
            let kindLabel: String = d.kind.label.prefix(1).uppercased() + String(d.kind.label.dropFirst())
            VStack(alignment: .leading, spacing: 10) {
                Button { editDeadline = true } label: {
                    HStack(alignment: .center, spacing: 14) {
                        Text(d.date.dayMonth)
                            .font(Typo.hero(52))
                            .foregroundStyle(urgent ? Palette.warn : Palette.tab)
                            .lineLimit(1).minimumScaleFactor(0.5)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(kindLabel)
                                .font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                            Text(d.date.yearString + " · " + daysLeftText(days))
                                .font(Typo.text(14, .regular, .subheadline))
                                .foregroundStyle(urgent ? Palette.warn : Palette.sub)
                            Text(d.remind ? T("doc.remindOn", d.reminderDate().numeric) : T("remind.off"))
                                .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        }
                        Spacer(minLength: 4)
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.sub)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                if let q = d.quote {
                    QuoteBox(quote: q, source: sourceLine(d))
                } else {
                    Text(T("certainty.manual")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                }
            }
        } else {
            Button { editDeadline = true } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("deadline.enter")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.warn)
                        Text(T("deadline.notFound")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.sub)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .ruled(Palette.warn, dashed: true)
            }
            .buttonStyle(.plain)
        }
    }

    /// Deutlicher Umschalter „Original ansehen“ / „Text“.
    private var switcher: some View {
        HStack(spacing: 4) {
            segment(T("doc.original"), on: !showText) { showText = false }
            segment(T("doc.text"), on: showText) { showText = true }
        }
        .padding(4)
        .background(Palette.paper, in: Capsule())
    }

    private func segment(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(Typo.text(15, .semibold))
                .foregroundStyle(on ? Palette.onTab : Palette.ink)
                .frame(maxWidth: .infinity, minHeight: 38)
                .background(on ? Palette.tab : Color.clear, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func textPages(_ doc: Doc) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(doc.pageTexts.enumerated()), id: \.offset) { i, text in
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("doc.textPage", i + 1)).font(Typo.text(12.5, .regular, .caption)).foregroundStyle(Palette.sub)
                    Text(text.isEmpty ? T("doc.noText") : text).font(Typo.text(15)).foregroundStyle(Palette.ink)
                        .textSelection(.enabled)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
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
