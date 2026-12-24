import SwiftUI
import PDFKit
import PhotoCore

/// Ein Papier im Stil „Klammer“: Titel und Angaben, die Seiten in einer grauen Fläche (Umschalter „Original“ /
/// „Text“), darunter die Frist mit großer Zahl und die Textstelle in der Klammer; Teilen als Pille; Angaben zum Ändern.
/// Kein Wasserzeichen.
struct DocumentView: View {
    let docID: UUID
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.dismiss) private var dismiss
    @State private var showText = false
    @State private var editDeadline = false
    @State private var confirmDelete = false
    @State private var renaming = false
    @State private var newTitle = ""
    @State private var reading = false
    @State private var status: ReminderStatus = .off
    @Environment(\.scenePhase) private var scenePhase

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
        .task(id: scenePhase) { status = await ReminderStatus.current() }
    }

    private func subtitle(_ doc: Doc) -> String {
        let person: String = store.person(doc.personID)?.name ?? T("person.household")
        let pages: String = T("doc.pages", doc.pageCount)
        return [doc.kind.title, pages, person].joined(separator: " · ")
    }

    private func metaLine(_ doc: Doc) -> Text {
        let folder: Text = Text(doc.folder.title).font(Typo.text(13, .semibold, .footnote)).foregroundColor(Palette.quiet)
        let rest: String = " · " + T("doc.meta", doc.reference, doc.created.numeric)
        return folder + Text(rest).foregroundColor(Palette.sub)
    }

    private func content(_ doc: Doc) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(doc.title).font(Typo.title(for: doc.title)).foregroundStyle(Palette.ink)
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
                            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Palette.hair, lineWidth: 1))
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

                details(doc).padding(.horizontal, 20).padding(.top, 18)

                Button(role: .destructive) { confirmDelete = true } label: {
                    Text(T("doc.delete")).font(Typo.text(15, .semibold)).foregroundStyle(Palette.warn).tapArea()
                }
                .buttonStyle(.plain)
                    .padding(.horizontal, 20).padding(.top, 22)
            }
            .padding(.top, 4)
            .padding(.bottom, 30)
        }
        .sheet(isPresented: $editDeadline) {
            DeadlineEditor(deadline: doc.deadline, suggestedKind: doc.kind.usualDeadline) { new in
                var d = doc
                d.setDeadline(new)
                store.update(d)
                if new?.remind == true { Task { await ReminderPlanner.askAndPlan(store: store); status = await ReminderStatus.current() } }
            }
        }
        .alert(T("doc.deleteConfirm"), isPresented: $confirmDelete) {
            Button(T("doc.delete"), role: .destructive) {
                store.delete(doc)
                dismiss()
            }
            Button(T("common.cancel"), role: .cancel) {}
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

    /// Angaben zum Ändern: Art, Mappe, Person, Titel und Text neu lesen.
    private func details(_ doc: Doc) -> some View {
        VStack(spacing: 0) {
            Menu {
                ForEach(DocKind.allCases) { kind in
                    Button(kind.title) { change(doc, to: kind) }
                }
            } label: { detailRow(T("filing.kind"), doc.kind.title, divider: false) }
            Menu {
                ForEach(Folder.allCases) { f in
                    Button(f.title) { var d = doc; d.folder = f; store.update(d) }
                }
            } label: { detailRow(T("filing.folder"), doc.folder.title) }
            Menu {
                Button(T("person.household")) { var d = doc; d.personID = nil; store.update(d) }
                ForEach(store.people) { p in Button(p.name) { var d = doc; d.personID = p.id; store.update(d) } }
            } label: { detailRow(T("filing.person"), store.person(doc.personID)?.name ?? T("person.household")) }
            Button { newTitle = doc.title; renaming = true } label: { detailRow(T("doc.rename"), "") }
            Button {
                reading = true
                Task {
                    await store.readText(of: doc.id)
                    reading = false
                }
            } label: { detailRow(reading ? T("doc.rereading") : T("doc.reread"), "") }
                .disabled(reading)
        }
        .buttonStyle(.plain)
        .surfaceBox()
    }

    private func detailRow(_ label: String, _ value: String, divider: Bool = true) -> some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return HStack(spacing: 12) {
            layout {
                Text(label).font(Typo.fitting(label, 16, .regular, inset: 100))
                    .foregroundStyle(value.isEmpty ? Palette.ink : Palette.sub)
                if !stacked { Spacer(minLength: 8) }
                if !value.isEmpty {
                    Text(value).font(Typo.fitting(value, 16, .medium, inset: stacked ? 100 : 180)).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(stacked ? .leading : .trailing)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.sub)
        }
        .padding(.horizontal, 16).padding(.vertical, 14)
        .contentShape(Rectangle())
        .overlay(alignment: .top) {
            if divider { Rectangle().fill(Palette.hair).frame(height: 1).padding(.horizontal, 16) }
        }
        .accessibilityElement(children: .combine)
    }

    /// Andere Art: Die Mappe folgt, und ein Titel, der nur die alte Art nannte, auch.
    private func change(_ doc: Doc, to kind: DocKind) {
        var d = doc
        if d.title == d.kind.title { d.title = kind.title }
        d.kind = kind
        if let folder = kind.folder { d.folder = folder }
        store.update(d)
    }

    /// Frist: Datum groß (dringend: rot), Art und Erinnerung daneben, darunter die Textstelle.
    @ViewBuilder private func deadlineBlock(_ doc: Doc) -> some View {
        if let d = doc.deadline {
            let days = daysUntil(d.date, from: nav.today)
            let stacked = typeSize.isAccessibilitySize
            let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
                : AnyLayout(HStackLayout(alignment: .center, spacing: 14))
            let urgent = days <= 7
            let kindLabel: String = d.kind.label.prefix(1).uppercased() + String(d.kind.label.dropFirst())
            VStack(alignment: .leading, spacing: 10) {
                Button { editDeadline = true } label: {
                    layout {
                        Text(d.date.dayMonth)
                            .font(Typo.hero(46))
                            .foregroundStyle(urgent ? Palette.warn : Palette.ink)
                            .lineLimit(1).minimumScaleFactor(0.5)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(kindLabel)
                                .font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                            Text(d.date.yearString + " · " + daysLeftText(days))
                                .font(Typo.text(14, .regular, .subheadline))
                                .foregroundStyle(urgent ? Palette.warn : Palette.sub)
                            Text(reminderText(d, docID: doc.id, status: status, "deadlines.reminds").capitalizedFirst)
                                .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        }
                        if !stacked {
                            Spacer(minLength: 4)
                            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.sub)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                if let q = d.quote {
                    QuoteBox(quote: q, source: sourceLine(d))
                } else {
                    Text(T("certainty.manual")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                }
                if d.certainty == .likely { confirmButton(doc) }
            }
        } else if doc.missingDeadline {
            askForDeadline(doc)
        } else {
            offerDeadline(doc)
        }
    }

    private func confirmButton(_ doc: Doc) -> some View {
        // Ein Tipp genügt, wenn das gelesene Datum stimmt. Ist es falsch, führt der Tipp auf das Datum zum Ändern.
        Button(T("deadline.confirm")) {
            var checked = doc
            checked.deadline?.certainty = .checked
            store.update(checked)
        }
        .buttonStyle(.slabOutline)
        .accessibilityIdentifier("confirmDeadline")
    }

    /// Diese Art Papier hat meist eine Frist: eintragen oder „Hat keine Frist“.
    @ViewBuilder private func askForDeadline(_ doc: Doc) -> some View {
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
            .dashedBox(Palette.warn)
        }
        .buttonStyle(.plain)
        Button {
            var none = doc
            none.setDeadline(nil)
            store.update(none)
        } label: {
            Text(T("deadline.none")).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.quiet)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func offerDeadline(_ doc: Doc) -> some View {
        // Hier wird keine Frist erwartet: anbieten, nicht mahnen.
        Button { editDeadline = true } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("deadline.add")).font(Typo.fitting(T("deadline.add"), 16, .medium, inset: 100))
                        .foregroundStyle(Palette.ink)
                    if doc.noDeadline == true {
                        Text(T("deadline.noneSet")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.sub)
            }
            .padding(.horizontal, 16).padding(.vertical, 14)
            .contentShape(Rectangle())
            .surfaceBox()
        }
        .buttonStyle(.plain)
    }

    /// Deutlicher Umschalter „Original ansehen“ / „Text“.
    private var switcher: some View {
        HStack(spacing: 4) {
            segment(T("doc.original"), on: !showText) { showText = false }
            segment(T("doc.text"), on: showText) { showText = true }
        }
        .padding(4)
        .background(Palette.surface, in: Capsule())
    }

    private func segment(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(Typo.text(15, .semibold))
                .foregroundStyle(on ? Palette.onInk : Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(on ? Palette.ink : Color.clear, in: Capsule())
                .contentShape(Capsule())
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
