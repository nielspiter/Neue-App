import SwiftUI
import PDFKit
import PhotoCore

/// Ein Papier: Titel, die ganze Seite mit der Fundstelle in der Klammer, darunter die Frist mit Rechenweg und Erinnerung, dann die
/// Angaben zum Ändern. Hauptknopf ist, was als Nächstes zu tun ist: „Als gekündigt markieren“ oder „Als erledigt markieren“, ohne offene Frist
/// „Als PDF teilen“. Kein Wasserzeichen.
struct DocumentView: View {
    let docID: UUID
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.dismiss) private var dismiss
    /// Erkannter Text statt der Seite.
    @State private var showText = false
    @State private var editing: Doc?
    @State private var confirmDelete = false
    @State private var renaming = false
    @State private var newTitle = ""
    @State private var reading = false
    @State private var showPDF = false
    @State private var shared: SharedFile?
    @State private var shareFailed = false
    @State private var editPages = false
    @State private var showPrevious = false
    @State private var restoreFailed = false
    @State private var cardFailed = false
    /// Die PDF dieses Papiers lässt sich nicht öffnen.
    @State private var isDamaged = false
    /// Gemessen: der sichtbare Raum über dem Hauptknopf, der Titel und der Block mit der Frist.
    @State private var room: CGFloat = 0
    @State private var headHeight: CGFloat = 0
    @State private var blockHeight: CGFloat = 0

    private var doc: Doc? { store.docs.first { $0.id == docID } }
    /// Hier wird gerade etwas eingegeben, geteilt oder gefragt.
    private var isBusy: Bool {
        editing != nil || renaming || editPages || shared != nil || confirmDelete || showPrevious || shareFailed || restoreFailed || cardFailed
    }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            if let doc {
                bar(doc)
                page(doc)
            } else {
                HStack { closeButton; Spacer() }.padding(.horizontal, 20)
                Spacer()
                Text(T("doc.gone")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                    .multilineTextAlignment(.center).padding(20)
                Spacer()
            }
        }
        .background(Palette.paper.ignoresSafeArea())
        .holdsIncoming(when: isBusy)
        .deadlineEditor($editing)
        .tellsSaveFailed()
        .sheet(isPresented: $showPDF) {
            if let doc { OriginalView(title: doc.title, url: store.pdfURL(for: doc)).dynamicTypeSize(...Typo.largest) }
        }
        .sheet(item: $shared, onDismiss: PaperShare.clear) { file in ActivitySheet(items: [file.url]).ignoresSafeArea() }
        .alert(T("me.export.failed"), isPresented: $shareFailed) { Button(T("common.close"), role: .cancel) {} }
        .modifier(PageVersions(docID: docID, editPages: $editPages, showPrevious: $showPrevious, restoreFailed: $restoreFailed, cardFailed: $cardFailed))
        .alert(T("doc.deleteConfirm"), isPresented: $confirmDelete) {
            Button(T("doc.delete"), role: .destructive) {
                // Ließ es sich nicht löschen, bleibt das Papier offen, mit dem Hinweis.
                if let doc, !store.delete(doc) { return }
                dismiss()
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .alert(T("doc.rename"), isPresented: $renaming) {
            TextField(T("filing.titlePlaceholder"), text: $newTitle)
            Button(T("common.save")) {
                let clean = newTitle.trimmingCharacters(in: .whitespaces)
                if var d = doc, !clean.isEmpty { d.title = clean; store.update(d) }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    // MARK: Kopf

    private var closeButton: some View {
        Button { dismiss() } label: {
            RoundLabel(glyph: .close)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }

    private func bar(_ doc: Doc) -> some View {
        HStack(spacing: 10) {
            closeButton
            Spacer(minLength: 8)
            if !isLarge { textToggle }
            // Ohne offene Frist ist Teilen der Hauptknopf unten, hier oben stünde es doppelt.
            if isOpen(doc) {
                Button { share(doc) } label: { RoundLabel(glyph: .share) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("doc.share"))
            }
        }
        .padding(.horizontal, 20).padding(.top, 14).padding(.bottom, 6)
        .background(Palette.paper)
    }

    private func share(_ doc: Doc) {
        do {
            shared = SharedFile(url: try PaperShare.copy(doc, from: store.pdfURL(for: doc)))
        } catch {
            shareFailed = true
        }
    }

    /// Vorder- und Rückseite in Originalgröße auf einem Blatt teilen. Das Papier selbst bleibt, wie es ist.
    private func shareCard(_ doc: Doc) {
        let url = store.pdfURL(for: doc), title = doc.title
        Task {
            let pdf = await Task.detached(priority: .userInitiated) { PDFDocument(url: url).flatMap { CardSheet.pdf(from: $0) } }.value
            guard let pdf else {
                cardFailed = true
                return
            }
            do { shared = SharedFile(url: try PaperShare.write(pdf, title: title)) } catch { shareFailed = true }
        }
    }

    private var textToggle: some View {
        Button(showText ? T("doc.showOriginal") : T("doc.showText")) { showText.toggle() }
            .buttonStyle(.pill)
            .lineLimit(1)
            .accessibilityIdentifier("textToggle")
    }

    private func isOpen(_ doc: Doc) -> Bool { doc.deadline.map { !$0.isDone } ?? false }

    // MARK: Seite

    private func page(_ doc: Doc) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(doc.title).font(Typo.title(for: doc.title)).tracking(-0.5).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .readHeight { headHeight = $0 }
                if isLarge { textToggle.padding(.top, 14) }
                if isDamaged {
                    Text(T("doc.damaged")).font(Typo.text(17)).foregroundStyle(Palette.warn)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 14)
                        .accessibilityIdentifier("damagedPaper")
                }
                Group {
                    if showText { textPages(doc) } else { original(doc) }
                }
                .padding(.top, 14)
                deadlineBlock(doc).readHeight { blockHeight = $0 }.padding(.top, 18)
                if isLarge { mainButton(doc).padding(.top, 24) }
                details(doc).padding(.top, 26)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20).padding(.top, 4).padding(.bottom, 24)
        }
        .readHeight { room = $0 }
        .task(id: doc.fileName) {
            let url = store.pdfURL(for: doc)
            isDamaged = await Task.detached(priority: .userInitiated) { !DocStore.opens(url) }.value
        }
        .bottomButton(isPinned: !isLarge) { mainButton(doc) }
    }

    /// Die ganze Seite; ein Tipp öffnet sie groß zum Zoomen und Blättern.
    private func original(_ doc: Doc) -> some View {
        Button { showPDF = true } label: {
            VStack(spacing: 10) {
                if let d = doc.deadline, let quote = d.quote {
                    FoundLine(source: .file(store.pdfURL(for: doc)), quote: quote, page: d.page ?? 1,
                              frame: .page(lens: Typo.contentWidth), width: pageWidth(doc))
                } else {
                    PageMini(url: store.pdfURL(for: doc), width: pageWidth(doc), radius: 6)
                }
                if doc.pageCount > 1 {
                    Text(T("doc.pages", count: doc.pageCount)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                }
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("doc.openOriginal"))
        .accessibilityValue(doc.deadline?.quote.map { T("found.spoken", $0) } ?? "")
        .accessibilityIdentifier("openOriginal")
    }

    /// So groß, dass die Frist mit Rechenweg und Erinnerung darunter ganz über dem Hauptknopf steht. Reicht der Platz dafür nicht
    /// (kleine iPhones, große Schrift), bleibt die Seite groß und alles rollt.
    private func pageWidth(_ doc: Doc) -> CGFloat {
        let widest = (Typo.contentWidth * 246 / 353).rounded()
        guard !isLarge, room > 0, headHeight > 0, blockHeight > 0 else { return widest }
        // Abstände der Seite, unten 20 Luft, dazu der Platz für die Klammer und die Seitenzahl.
        let other = 4 + headHeight + 14 + 18 + blockHeight + 20 + (doc.deadline?.quote == nil ? 0 : 64) + (doc.pageCount > 1 ? 30 : 0)
        let fit = ((room - other) / Paper.ratio).rounded(.down)
        return fit < 176 ? widest : min(fit, widest)
    }

    /// Was als Nächstes zu tun ist.
    @ViewBuilder private func mainButton(_ doc: Doc) -> some View {
        if let d = doc.deadline, !d.isDone {
            Button(d.kind.doneTitle) { store.finish(doc) }
                .buttonStyle(.slab)
                .accessibilityIdentifier("markDone")
        } else {
            Button { share(doc) } label: {
                HStack(spacing: 9) {
                    GlyphView(glyph: .share, size: 20, weight: 2)
                    Text(T("doc.share"))
                }
            }
            .buttonStyle(.slab)
        }
    }

    // MARK: Frist

    @ViewBuilder private func deadlineBlock(_ doc: Doc) -> some View {
        if let d = doc.deadline {
            if d.isDone { done(doc, d) } else { open(doc, d) }
        } else if doc.missingDeadline {
            ask(doc)
        } else {
            // Hier wird keine Frist erwartet: anbieten, nicht mahnen.
            VStack(alignment: .leading, spacing: 10) {
                if doc.noDeadline == true {
                    Text(T("deadline.noneSet")).font(Typo.text(17)).foregroundStyle(Palette.quiet)
                }
                Button(T("deadline.add")) { editing = doc }.buttonStyle(.pill)
            }
        }
    }

    private func open(_ doc: Doc, _ d: Deadline) -> some View {
        let isUnsure = d.certainty == .likely
        let days = daysUntil(d.date, from: nav.today)
        let isWarning = isUnsure || isUrgent(days)
        return VStack(alignment: .leading, spacing: 0) {
            Button { editing = doc } label: {
                VStack(alignment: .leading, spacing: 0) {
                    Text(d.kind.label.capitalizedFirst).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
                    HStack(alignment: .bottom, spacing: 8) {
                        BigText(text: d.date.shortDate, size: 46, limit: 62, width: isLarge ? nil : Typo.contentWidth - 84,
                                color: isWarning ? Palette.warn : Palette.ink)
                        Spacer(minLength: 0)
                        if !isLarge {
                            Text(T("common.change")).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.quiet)
                                .lineLimit(1).fixedSize().padding(.bottom, 5)
                        }
                    }
                    .padding(.top, 4)
                    Text(timeLeftText(days).capitalizedFirst).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(isUrgent(days) ? Palette.warn : Palette.sub)
                        .padding(.top, 8)
                    if let reckoning = d.reckoning?.text { note(reckoning).padding(.top, 2) }
                    if d.quote == nil { note(T("certainty.manual").capitalizedFirst).padding(.top, 2) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(T("doc.editDeadline"))
            if isUnsure { confirm(doc).padding(.top, 10) }
            ReminderLine(text: reminderText(d, docID: doc.id, status: .on)).padding(.top, 6)
        }
    }

    private func note(_ text: String) -> some View {
        Text(text).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Ein Tipp genügt, wenn das gelesene Datum stimmt. Ist es falsch, führt der Tipp auf das Datum zum Ändern.
    private func confirm(_ doc: Doc) -> some View {
        UnsureDate {
            var checked = doc
            checked.deadline?.certainty = .checked
            store.update(checked)
        }
    }

    /// Erledigt: ehrlich mit Tag, und der Weg zurück.
    private func done(_ doc: Doc, _ d: Deadline) -> some View {
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 10))
        return layout {
            VStack(alignment: .leading, spacing: 2) {
                Text(d.doneText).font(Typo.text(17, .medium)).foregroundStyle(Palette.ink)
                note(d.kind.label.capitalizedFirst + " " + d.date.numeric)
            }
            .fixedSize(horizontal: false, vertical: true)
            if !isLarge { Spacer(minLength: 0) }
            Button(T("deadline.undoDone")) { withAnimation(.easeOut(duration: 0.25)) { store.setDone(doc, false) } }
                .buttonStyle(.pill)
                .accessibilityIdentifier("undoDone")
        }
    }

    /// Diese Art Papier hat meist eine Frist: eintragen oder „Hat keine Frist“.
    private func ask(_ doc: Doc) -> some View {
        MissingDeadline(onEnter: { editing = doc }, onNone: {
            var none = doc
            none.setDeadline(nil)
            store.update(none)
        })
    }

    // MARK: Angaben

    private func details(_ doc: Doc) -> some View {
        VStack(spacing: 0) {
            Menu {
                ForEach(DocKind.allCases) { kind in Button(kind.title) { change(doc, to: kind) } }
            } label: { ValueRow(label: T("filing.kind"), value: doc.kind.title) }
            Menu {
                ForEach(Folder.allCases) { f in Button(f.title) { var d = doc; d.folder = f; store.update(d) } }
            } label: { ValueRow(label: T("filing.folder"), value: doc.folder.title) }
            Menu {
                Button(T("person.household")) { var d = doc; d.personID = nil; store.update(d) }
                ForEach(store.people) { p in Button(p.name) { var d = doc; d.personID = p.id; store.update(d) } }
            } label: { ValueRow(label: T("filing.person"), value: store.person(doc.personID)?.name ?? T("person.household")) }
            ValueRow(label: T("doc.reference"), value: doc.reference, isLink: false)
            ValueRow(label: T("export.filed"), value: doc.created.numeric, isLink: false)
            if [.idCard, .driverLicense].contains(doc.kind), doc.pageCount == 2 {
                Button { shareCard(doc) } label: { ValueRow(title: T("doc.oneSheet")) }.accessibilityIdentifier("oneSheet")
            }
            Button { editPages = true } label: { ValueRow(title: T("pages.edit")) }.accessibilityIdentifier("editPages")
            if doc.previous != nil {
                Button { showPrevious = true } label: { ValueRow(title: T("pages.previous")) }.accessibilityIdentifier("previousPages")
            }
            Button { newTitle = doc.title; renaming = true } label: { ValueRow(title: T("doc.rename")) }
            Button {
                reading = true
                Task {
                    await store.readText(of: doc.id)
                    reading = false
                }
            } label: { ValueRow(title: reading ? T("doc.rereading") : T("doc.reread")) }
                .disabled(reading)
            Button { confirmDelete = true } label: { ValueRow(title: T("doc.delete"), color: Palette.warn, isLink: false) }
        }
        .buttonStyle(.plain)
    }

    /// Andere Art: Die Mappe folgt, und ein Titel, der nur die alte Art nannte, auch.
    private func change(_ doc: Doc, to kind: DocKind) {
        var d = doc
        if d.title == d.kind.title { d.title = kind.title }
        d.kind = kind
        if let folder = kind.folder { d.folder = folder }
        store.update(d)
    }

    private func textPages(_ doc: Doc) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(Array(doc.pageTexts.enumerated()), id: \.offset) { i, text in
                VStack(alignment: .leading, spacing: 6) {
                    if doc.pageTexts.count > 1 {
                        Text(T("doc.textPage", i + 1)).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
                    }
                    Text(text.isEmpty ? T("doc.noText") : text).font(Typo.text(16)).foregroundStyle(Palette.ink).lineSpacing(3)
                        .textSelection(.enabled)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Seiten bearbeiten und die Fassung davor zurückholen oder löschen.
private struct PageVersions: ViewModifier {
    let docID: UUID
    @Binding var editPages: Bool
    @Binding var showPrevious: Bool
    @Binding var restoreFailed: Bool
    @Binding var cardFailed: Bool
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav

    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: $editPages) {
                PageEditView(docID: docID).environment(store).environment(nav).dynamicTypeSize(...Typo.largest)
            }
            .alert(T("pages.previous"), isPresented: $showPrevious) {
                Button(T("pages.restore")) {
                    do {
                        let back = try store.restorePrevious(of: docID)
                        if back.needsText { Task { [store, docID] in await store.readText(of: docID) } }
                    } catch {
                        restoreFailed = true
                    }
                }
                Button(T("pages.previous.delete"), role: .destructive) { store.dropPrevious(of: docID) }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("pages.previous.body"))
            }
            .alert(T("pages.failed"), isPresented: $restoreFailed) { Button(T("common.close"), role: .cancel) {} }
            .alert(T("doc.oneSheet.failed"), isPresented: $cardFailed) { Button(T("common.close"), role: .cancel) {} }
            .onAppear {
                // Nur für Bildschirmfotos der CI.
                if AppClock.isDemo, UserDefaults.standard.string(forKey: "shotScreen") == "seiten" { editPages = true }
            }
    }
}

/// „Bitte prüfen“ mit dem einen Tipp, wenn das gelesene Datum stimmt.
struct UnsureDate: View {
    let onConfirm: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            Text(T("certainty.check").capitalizedFirst).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.warn)
            if !isLarge { Spacer(minLength: 0) }
            Button(T("deadline.confirm"), action: onConfirm).buttonStyle(.pill).accessibilityIdentifier("confirmDeadline")
        }
    }
}

/// „Frist fehlt“ mit den beiden Antworten.
struct MissingDeadline: View {
    let onEnter: () -> Void
    let onNone: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("deadline.missing")).font(Typo.text(19, .semibold, .title3)).foregroundStyle(Palette.warn)
                Text(T("deadline.notFound")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            FlowRow(spacing: 10) {
                Button(T("deadline.add"), action: onEnter).buttonStyle(.pill)
                Button(T("deadline.none"), action: onNone).buttonStyle(.pill)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Offene Zeile mit Haarlinie: Beschriftung und Wert, oder nur ein Titel. Bei sehr großer Schrift untereinander.
struct ValueRow: View {
    var label: String?
    var value: String
    var color: Color = Palette.ink
    var isLink = true
    /// Kleiner Hinweis unter dem Wert.
    var hint: String?
    /// Höchstens so viele Zeilen hat der Hinweis; bei sehr großer Schrift eine mehr.
    var hintLines: Int?
    var minHeight: CGFloat = 50
    /// Breite der Beschriftung; dann steht der Wert links daneben statt am rechten Rand.
    var labelWidth: CGFloat?
    /// Linie darüber.
    var hasLine = true
    @Environment(\.dynamicTypeSize) private var typeSize

    init(label: String, value: String, hint: String? = nil, isLink: Bool = true, minHeight: CGFloat = 50, labelWidth: CGFloat? = nil,
         hasLine: Bool = true) {
        self.label = label
        self.value = value
        self.hint = hint
        self.isLink = isLink
        self.minHeight = minHeight
        self.labelWidth = labelWidth
        self.hasLine = hasLine
    }

    init(title: String, hint: String? = nil, hintLines: Int? = nil, color: Color = Palette.ink, isLink: Bool = true, minHeight: CGFloat = 50) {
        value = title
        self.hint = hint
        self.hintLines = hintLines
        self.color = color
        self.isLink = isLink
        self.minHeight = minHeight
    }

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        HStack(spacing: 8) {
            if let label, let labelWidth, !isLarge {
                Text(label).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                    .lineLimit(1).minimumScaleFactor(0.75)
                    .frame(width: labelWidth, alignment: .leading)
                texts(.leading)
                Spacer(minLength: 8)
            } else if let label, !isLarge {
                Text(label).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub).fixedSize()
                Spacer(minLength: 8)
                texts(.trailing)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    if let label { Text(label).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.quiet) }
                    texts(.leading)
                }
                Spacer(minLength: 8)
            }
            if isLink { Chevron() }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, isLarge ? 14 : 8)
        .frame(maxWidth: .infinity, minHeight: minHeight)
        .overlay(alignment: .top) { if hasLine { Hairline() } }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func texts(_ side: HorizontalAlignment) -> some View {
        VStack(alignment: side, spacing: 1) {
            Text(value).font(Typo.fitting(value, 17, label == nil || labelWidth != nil ? .medium : .regular, inset: label == nil || typeSize.isAccessibilitySize ? 90 : 190))
                .foregroundStyle(color)
            if let hint {
                Text(hint).font(label == nil ? Typo.text(15, .regular, .subheadline) : Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.sub)
                    .lineLimit(hintLines.map { typeSize.isAccessibilitySize ? $0 + 1 : $0 })
            }
        }
        .multilineTextAlignment(side == .trailing ? .trailing : .leading)
    }
}

/// Das Original groß: zoomen und blättern.
struct OriginalView: View {
    let title: String
    let url: URL
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            PDFKitView(url: url)
                .background(Palette.surface.ignoresSafeArea())
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(T("common.close")) { dismiss() }.foregroundStyle(Palette.ink)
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
