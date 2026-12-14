import SwiftUI
import PhotoCore

/// Vorschlag zum Ablegen, auf dem Gerät erzeugt (Texterkennung, Mappen-Vorschlag, Fristen-Erkennung).
struct FilingDraft {
    var title: String
    var kind: DocKind
    var folder: Folder
    var folderCertainty: Certainty
    var personID: UUID?
    var deadline: Deadline?
    var pageTexts: [String]
    var pdf: Data
    var pageCount: Int

    /// Alles aus den Seiten ableiten (ohne Oberfläche, testbar).
    static func make(pageTexts: [String], pdf: Data, pageCount: Int, now: Date = .now) -> FilingDraft {
        let text = pageTexts.joined(separator: "\n")
        let suggestion = Classifier.suggest(text: text)
        let hit = DeadlineFinder.find(pages: pageTexts, now: now)
        return FilingDraft(title: pageTexts.isEmpty ? "" : Classifier.title(for: text, kind: suggestion.kind), kind: suggestion.kind,
                           folder: suggestion.folder, folderCertainty: suggestion.certainty, personID: nil,
                           deadline: hit?.deadline, pageTexts: pageTexts, pdf: pdf, pageCount: pageCount)
    }
}

/// „Ablegen“ als Laufzettel (Platz 1): Art, Mappe, Person, Frist mit Textstelle, Erinnerung; ein Tipp auf „So ablegen“
/// bestätigt alles (Tipp 4 von 4, SOLL.md P2).
struct FilingView: View {
    let pages: [UIImage]
    let onClose: () -> Void

    @Environment(DocStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var draft: FilingDraft?
    /// Texterkennung läuft noch; Ablegen geht trotzdem (die Erkennung läuft dann im Hintergrund weiter).
    @State private var recognizing = true
    /// Felder, die der Nutzer selbst geändert hat; die Erkennung überschreibt sie nicht.
    @State private var touched: Set<String> = []
    @State private var titleParts: [String] = []
    @State private var editDeadline = false
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
            Group {
                if let draft {
                    form(draft)
                } else {
                    working
                }
            }
            .background(Palette.paper.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.discard"), action: onClose).foregroundStyle(Palette.ink)
                }
            }
        }
        .task { await process() }
        .sheet(isPresented: $editDeadline) {
            if let draft {
                DeadlineEditor(deadline: draft.deadline, suggestedKind: draft.kind.usualDeadline) { new in
                    self.draft?.deadline = new
                    touched.insert("deadline")
                }
            }
        }
        .alert(T("filing.saveFailed"), isPresented: $saveFailed) { Button("OK", role: .cancel) {} }
    }

    private var working: some View {
        VStack(spacing: 14) {
            Spacer()
            ProgressView().tint(Palette.ink)
            Text(T("filing.reading", pages.count)).font(Typo.text(16)).foregroundStyle(Palette.sub)
            Text(T("filing.onDevice")).font(Typo.mono(12)).foregroundStyle(Palette.sub)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private func form(_ d: FilingDraft) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header(d)
                titleChips
                slip(d)
                if [.idCard, .passport, .driverLicense].contains(d.kind) {
                    Text(T("filing.idNote")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.sub)
                        .padding(.horizontal, 20).padding(.top, 10)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.bottom, 20)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                Button(action: file) {
                    HStack(spacing: 10) {
                        GlyphView(glyph: .check, size: 22, weight: 2.4)
                        Text(T("filing.file"))
                    }
                }
                .buttonStyle(.slab)
                .accessibilityIdentifier("fileButton")
                Text(T("filing.storedHere")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
            }
            .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 8)
            .background(Palette.paper)
        }
    }

    private func header(_ d: FilingDraft) -> some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack(alignment: .topLeading) {
                ForEach(Array(pages.prefix(3).enumerated().reversed()), id: \.offset) { i, image in
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(width: 56, height: 74).clipped()
                        .overlay(Rectangle().stroke(Palette.hair, lineWidth: 1))
                        .offset(x: CGFloat(i) * 4, y: CGFloat(i) * 4)
                }
            }
            .frame(width: 66, height: 84, alignment: .topLeading)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                TextField(T("filing.titlePlaceholder"), text: Binding(
                    get: { draft?.title ?? "" }, set: { draft?.title = $0; touched.insert("title") }))
                    .font(Typo.head(30, .title))
                    .textInputAutocapitalization(.words)
                    .foregroundStyle(Palette.ink)
                Text(T("filing.pages", d.pageCount)).font(Typo.text(15)).foregroundStyle(Palette.sub)
                if recognizing {
                    HStack(spacing: 6) {
                        ProgressView().controlSize(.small).tint(Palette.ink)
                        Text(T("filing.recognizing")).font(Typo.text(15)).foregroundStyle(Palette.sub)
                    }
                } else {
                    Text(T("filing.recognizedHere")).font(Typo.text(15)).foregroundStyle(Palette.sub)
                }
            }
        }
        .padding(.horizontal, 20).padding(.top, 8)
    }

    /// Titel-Bausteine aus dem erkannten Text (Art, Aussteller, Datum) zum Antippen.
    @ViewBuilder private var titleChips: some View {
        if !titleParts.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(titleParts, id: \.self) { part in
                        let on = (draft?.title ?? "").contains(part)
                        Button {
                            toggleTitlePart(part)
                        } label: {
                            Text(on ? "✓ " + part : "+ " + part).font(Typo.text(14, .semibold, .subheadline))
                                .foregroundStyle(on ? Palette.onInk : Palette.ink)
                                .padding(.horizontal, 9).padding(.vertical, 5)
                                .background(on ? Palette.ink : Color.clear)
                                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.top, 10)
            .accessibilityLabel(T("filing.titleParts"))
        }
    }

    private func toggleTitlePart(_ part: String) {
        guard var d = draft else { return }
        var parts = titleParts.filter { d.title.contains($0) }
        if let i = parts.firstIndex(of: part) { parts.remove(at: i) } else { parts.append(part) }
        let ordered = titleParts.filter { parts.contains($0) }
        d.title = ordered.joined(separator: " · ")
        draft = d
        touched.insert("title")
    }

    private func slip(_ d: FilingDraft) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("filing.slip")).font(Typo.text(13, .semibold, .footnote))
                .foregroundStyle(Palette.tab)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.tint)

            row(T("filing.kind")) {
                Text(d.kind.title)
            } change: {
                Menu {
                    ForEach(DocKind.allCases) { kind in
                        Button(kind.title) {
                            touched.insert("kind")
                            draft?.kind = kind
                            if let f = kind.folder { draft?.folder = f; draft?.folderCertainty = .manual }
                            if draft?.title.isEmpty ?? true || DocKind.allCases.map(\.title).contains(draft?.title ?? "") {
                                draft?.title = kind.title
                            }
                        }
                    }
                } label: { changeLabel }
            }

            row(T("filing.folder")) {
                HStack(spacing: 6) {
                    Text(d.folder.title).font(Typo.text(17, .bold))
                        .padding(.leading, 7)
                        .overlay(alignment: .leading) { Rectangle().fill(Palette.tab).frame(width: 6).offset(x: -6) }
                    if d.folderCertainty == .likely {
                        Text(T("certainty.check")).font(Typo.mono(11)).foregroundStyle(Palette.sub)
                    }
                }
            } change: {
                Menu {
                    ForEach(Folder.allCases) { folder in
                        Button(folder.title) { draft?.folder = folder; draft?.folderCertainty = .manual; touched.insert("folder") }
                    }
                } label: { changeLabel }
            }

            row(T("filing.person")) {
                Text(store.person(d.personID)?.name ?? T("person.household"))
            } change: {
                Menu {
                    Button(T("person.household")) { draft?.personID = nil }
                    ForEach(store.people) { p in Button(p.name) { draft?.personID = p.id } }
                } label: { changeLabel }
            }

            row(T("filing.deadline")) {
                if let dl = d.deadline {
                    Text(dl.kind.label + " " + dl.date.numeric).font(Typo.text(17, .bold)).foregroundStyle(Palette.warn)
                } else {
                    Text(T("deadline.notFound")).font(Typo.text(15)).foregroundStyle(Palette.sub)
                }
            } change: {
                Button { editDeadline = true } label: { changeLabel }.buttonStyle(.plain)
            }

            if let dl = d.deadline, let quote = dl.quote {
                QuoteBox(quote: quote, source: sourceLine(dl)).padding(.horizontal, 10).padding(.bottom, 10)
            }

            if let dl = d.deadline {
                row(T("filing.remind")) {
                    Text(dl.remind ? T("remind.when", dl.reminderDate().numeric, leadText(dl.leadDays)) : T("remind.off"))
                } change: {
                    Menu {
                        ForEach([7, 14, 28, 60, 90], id: \.self) { days in
                            Button(leadText(days)) { draft?.deadline?.leadDays = days; draft?.deadline?.remind = true }
                        }
                        Button(T("remind.off")) { draft?.deadline?.remind = false }
                    } label: { changeLabel }
                }
            }
        }
        .ruled()
        .padding(.horizontal, 20).padding(.top, 14)
    }

    private var changeLabel: some View {
        Text(T("common.change")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub).underline()
    }

    /// Zeile des Laufzettels; bei großer Schrift steht die Beschriftung über dem Wert.
    private func row<V: View, C: View>(_ label: String, @ViewBuilder value: () -> V, @ViewBuilder change: () -> C) -> some View {
        let stacked = typeSize >= .xxLarge
        let labelText = Text(label).font(Typo.text(12.5, .bold, .caption)).tracking(0.6)
            .foregroundStyle(Palette.sub)
        return Group {
            if stacked {
                VStack(alignment: .leading, spacing: 4) {
                    labelText
                    HStack(alignment: .firstTextBaseline) {
                        value().font(Typo.text(17)).foregroundStyle(Palette.ink)
                        Spacer(minLength: 8)
                        change()
                    }
                }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    labelText.frame(width: 84, alignment: .leading)
                    value().font(Typo.text(17)).foregroundStyle(Palette.ink)
                    Spacer(minLength: 8)
                    change()
                }
            }
        }
        .padding(.horizontal, 10).padding(.vertical, 10)
        .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
    }

    private func leadText(_ days: Int) -> String {
        days % 30 == 0 && days >= 60 ? T("lead.months", days / 30) : days % 7 == 0 ? T("lead.weeks", days / 7) : T("lead.days", days)
    }

    /// Erst die PDF (sofort ansehbar und ablegbar), dann die Texterkennung; ihr Ergebnis füllt nur Felder,
    /// die der Nutzer nicht selbst geändert hat.
    private func process() async {
        guard draft == nil else { return }
        let pdf = PDFMaker.pdf(from: pages)
        draft = FilingDraft.make(pageTexts: [], pdf: pdf, pageCount: pages.count)
        let texts = await TextRecognizer.recognize(pages: pages)
        let fresh = FilingDraft.make(pageTexts: texts, pdf: pdf, pageCount: pages.count)
        guard var d = draft else { return }
        d.pageTexts = texts
        if !touched.contains("kind") && !touched.contains("folder") {
            d.kind = fresh.kind
            d.folder = fresh.folder
            d.folderCertainty = fresh.folderCertainty
        }
        if !touched.contains("deadline") { d.deadline = fresh.deadline }
        titleParts = Classifier.titleParts(text: texts.joined(separator: "\n"), kind: d.kind)
        if !touched.contains("title") {
            d.title = titleParts.prefix(2).joined(separator: " · ")
            if d.title.isEmpty { d.title = fresh.title }
        }
        draft = d
        recognizing = false
    }

    private func file() {
        guard let d = draft else { return }
        let doc = Doc(title: d.title.isEmpty ? d.kind.title : d.title, kind: d.kind, folder: d.folder, personID: d.personID,
                      pageCount: d.pageCount, pageTexts: d.pageTexts, deadline: d.deadline)
        let saved: Doc
        do {
            saved = try store.add(doc, pdf: d.pdf)
        } catch {
            saveFailed = true
            return
        }
        // Erkennung noch nicht fertig: im Hintergrund zu Ende führen, das Papier ist schon abgelegt.
        if recognizing { store.recognizeLater(saved.id, pages: pages) }
        Haptics.success()
        core.notePositiveMoment()
        if doc.deadline?.remind == true {
            Task { _ = await Reminders.requestPermission() }
        }
        onClose()
    }
}

/// Frist selbst eintragen oder ändern. Selbst eingetragene Fristen heißen „von Ihnen eingetragen“ (keine Textstelle).
struct DeadlineEditor: View {
    let deadline: Deadline?
    let suggestedKind: Deadline.Kind
    let onSave: (Deadline?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var kind: Deadline.Kind = .expires
    @State private var date = Date()
    @State private var remind = true

    var body: some View {
        NavigationStack {
            Form {
                Picker(T("deadline.kind"), selection: $kind) {
                    ForEach(Deadline.Kind.allCases, id: \.self) { Text($0.label).tag($0) }
                }
                DatePicker(T("deadline.date"), selection: $date, displayedComponents: .date)
                Toggle(T("filing.remind"), isOn: $remind)
                if deadline != nil {
                    Button(T("deadline.remove"), role: .destructive) {
                        onSave(nil)
                        dismiss()
                    }
                }
            }
            .navigationTitle(T("deadline.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        var new = Deadline(kind: kind, date: date, certainty: .manual, remind: remind)
                        // Gleiche Frist, nur anderes Datum: Textstelle bleibt sichtbar, gilt aber als von Hand geändert.
                        if let old = deadline, old.kind == kind, Calendar.current.isDate(old.date, inSameDayAs: date) {
                            new = old
                            new.remind = remind
                        }
                        onSave(new)
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            kind = deadline?.kind ?? suggestedKind
            date = deadline?.date ?? Calendar.current.date(byAdding: .year, value: 1, to: .now) ?? .now
            remind = deadline?.remind ?? true
        }
        .presentationDetents([.medium, .large])
    }
}
