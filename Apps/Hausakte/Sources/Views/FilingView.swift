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

    /// Alles aus den Seiten ableiten (ohne Oberfläche, testbar). `hint`: Mappe aus der Begrüßung; gilt nur, wenn der Text
    /// nichts verrät. `expected`: das Papier, das in einer Mappe fehlte und dafür gescannt wurde; auch das nur ohne Hinweis im
    /// Text und mit „bitte prüfen“.
    static func make(pageTexts: [String], unsure: Set<String> = [], pdf: Data, pageCount: Int, now: Date = AppClock.now, hint: Folder? = nil,
                     expected: DocKind? = nil) -> FilingDraft {
        let text = pageTexts.joined(separator: "\n")
        var suggestion = Classifier.suggest(text: text)
        if suggestion.kind == .other, let expected, let folder = expected.folder {
            suggestion = Classifier.Suggestion(kind: expected, folder: folder, certainty: .likely, matched: [])
        }
        let hit = DeadlineFinder.find(pages: pageTexts, now: now)
        return FilingDraft(title: pageTexts.isEmpty ? "" : Classifier.title(for: text, kind: suggestion.kind, unsure: unsure), kind: suggestion.kind,
                           folder: suggestion.kind == .other ? hint ?? suggestion.folder : suggestion.folder, folderCertainty: suggestion.certainty, personID: nil,
                           deadline: hit?.deadline, pageTexts: pageTexts, pdf: pdf, pageCount: pageCount)
    }
}

extension FilingDraft {
    /// Titel mit dem geprüften Namen. Besteht er nur aus den Bausteinen, kommt der Name an seinen Platz; einen selbst
    /// geschriebenen Titel ändert das nicht, der Name steht dann dahinter.
    static func title(_ title: String, adding name: String, parts: [String]) -> String {
        let separator = ", "
        let used = title.components(separatedBy: separator).filter { !$0.isEmpty }
        if used.contains(name) { return title }
        guard used.allSatisfy({ parts.contains($0) }) else { return title + separator + name }
        return parts.filter { $0 == name || used.contains($0) }.joined(separator: separator)
    }

    /// Person, deren Vorname als Einziger im Text steht. Zwei Namen („Jana und Tobias Berger“) heißen: ganzer Haushalt.
    static func person(in text: String, people: [Person]) -> UUID? {
        let words = Set(text.lowercased().split { !$0.isLetter }.map(String.init))
        let named = people.filter { words.contains($0.name.lowercased()) }
        return named.count == 1 ? named.first?.id : nil
    }
}

/// „Ablegen“: oben das echte Papier mit der gefundenen Stelle in der Klammer, darunter groß das Datum und wie es gerechnet wurde,
/// dann vier Zeilen zum Ändern. Ist der Name des Absenders unsicher gelesen, steht zuerst nur diese eine Frage da. „Ablegen“
/// bestätigt alles (Tipp 4 von 4, SOLL.md P2).
struct FilingView: View {
    let source: PageSource
    var expected: DocKind?
    var folderHint: Folder?
    let onClose: () -> Void

    @Environment(DocStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var draft: FilingDraft?
    @State private var preview: UIImage?
    /// Texterkennung läuft noch; Ablegen geht trotzdem (die Erkennung läuft dann im Hintergrund weiter).
    @State private var recognizing = true
    /// Felder, die der Nutzer selbst geändert hat; die Erkennung überschreibt sie nicht.
    @State private var touched: Set<String> = []
    @State private var titleParts: [String] = []
    @State private var question: NameQuestion?
    @State private var editDeadline = false
    @State private var editTitle = false
    @State private var saveFailed = false
    @State private var confirmDiscard = false
    /// Schon abgelegt: Ein zweiter Tipp, während sich die Seite schließt, legt das Papier nicht doppelt ab.
    @State private var isFiled = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            bar
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let draft {
                        if let question {
                            NameQuestionView(question: question, pdf: draft.pdf, onAnswer: answer).transition(.opacity)
                        } else {
                            form(draft).transition(.opacity)
                        }
                    } else {
                        ReadingSheet(image: preview, pageCount: source.pageCount)
                    }
                    if isLarge, draft != nil { fileButton.padding(.top, 24) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20).padding(.top, 6).padding(.bottom, 20)
            }
        }
        .bottomButton(isPinned: !isLarge && draft != nil) { fileButton }
        .background(Palette.paper.ignoresSafeArea())
        .task { await process() }
        .task { await nav.refreshReminders() }
        .sheet(isPresented: $editTitle) {
            if let draft {
                TitleSheet(title: draft.title, kind: draft.kind, onSave: setTitle).dynamicTypeSize(...Typo.largest)
            }
        }
        .sheet(isPresented: $editDeadline) {
            if let draft {
                DeadlineEditor(deadline: draft.deadline, suggestedKind: draft.kind.usualDeadline) { new in
                    self.draft?.deadline = new
                    touched.insert("deadline")
                }
            }
        }
        .alert(T("filing.saveFailed"), isPresented: $saveFailed) { Button(T("common.close"), role: .cancel) {} }
        .alert(T("filing.discard.title"), isPresented: $confirmDiscard) {
            Button(T("common.discard"), role: .destructive, action: onClose)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("filing.discard.body"))
        }
    }

    private var bar: some View {
        HStack {
            Button { confirmDiscard = true } label: {
                Text(T("common.discard")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Spacer()
        }
        .padding(.horizontal, 20).padding(.top, 5)
        .background(Palette.paper)
    }

    /// Solange die Namensfrage offen ist, gesperrt, mit dem Grund darüber.
    private var fileButton: some View {
        VStack(spacing: 8) {
            if question != nil {
                Text(T("name.first")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(T("filing.file"), action: file)
                .buttonStyle(.slab)
                .disabled(question != nil || isFiled)
                .accessibilityIdentifier("fileButton")
        }
    }

    // MARK: Vorschlag

    @ViewBuilder private func form(_ d: FilingDraft) -> some View {
        paper(d)
        if recognizing {
            Text(T("filing.reading", count: source.pageCount)).font(Typo.text(17, .medium)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 18)
            Text(T("filing.recognizing")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
        }
        deadlineBlock(d).padding(.top, d.deadline == nil && recognizing ? 0 : 18)
        rows(d).padding(.top, 12)
        if [.idCard, .passport, .driverLicense].contains(d.kind) { note(T("filing.idNote")) }
        // Einmal beim ersten Papier: wo es liegt.
        if store.docs.isEmpty { note(T("filing.storedHere")) }
    }

    private func note(_ text: String) -> some View {
        Text(text).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 14)
    }

    @ViewBuilder private func paper(_ d: FilingDraft) -> some View {
        if let dl = d.deadline, let quote = dl.quote {
            FoundLine(source: .draft(d.pdf), quote: quote, page: dl.page ?? 1, frame: .top(292), width: Typo.contentWidth)
        } else if recognizing {
            ReadingSheet(image: preview, pageCount: nil)
        } else if let preview, !isLarge {
            PageTop(image: preview, height: 292)
        }
    }

    /// Die eine große Zahl: das gefundene Datum mit seinem Rechenweg. Ein Tipp ändert es.
    @ViewBuilder private func deadlineBlock(_ d: FilingDraft) -> some View {
        if let dl = d.deadline {
            let isUnsure = dl.certainty == .likely
            VStack(alignment: .leading, spacing: 0) {
                Button { editDeadline = true } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(dl.kind.label.capitalizedFirst).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
                        BigText(text: dl.date.shortDate, size: 54, limit: 62, color: isUnsure ? Palette.warn : Palette.ink)
                            .padding(.top, 4)
                        if let reckoning = dl.reckoning?.text {
                            Text(reckoning).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.top, 7)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityHint(T("doc.editDeadline"))
                .accessibilityIdentifier("filingDate")
                if isUnsure {
                    UnsureDate {
                        draft?.deadline?.certainty = .checked
                        touched.insert("deadline")
                    }
                    .padding(.top, 10)
                }
            }
        } else if touched.contains("deadline") || !(d.kind.expectsDeadline || d.kind == .other) {
            if !recognizing {
                VStack(alignment: .leading, spacing: 10) {
                    if touched.contains("deadline") {
                        Text(T("deadline.noneSet")).font(Typo.text(17)).foregroundStyle(Palette.quiet)
                    }
                    Button(T("deadline.add")) { editDeadline = true }.buttonStyle(.pill)
                }
            }
        } else if !recognizing {
            MissingDeadline(onEnter: { editDeadline = true }, onNone: { touched.insert("deadline") })
        }
    }

    // MARK: Zeilen

    private func rows(_ d: FilingDraft) -> some View {
        VStack(spacing: 0) {
            Button { editTitle = true } label: { ValueRow(title: d.title.isEmpty ? d.kind.title : d.title) }
                .accessibilityHint(T("filing.editTitle"))
                .accessibilityIdentifier("filingTitle")
            Menu {
                ForEach(Folder.allCases) { folder in
                    Button(folder.title) { draft?.folder = folder; draft?.folderCertainty = .manual; touched.insert("folder") }
                }
            } label: {
                ValueRow(label: T("filing.folder"), value: d.folder.title, hint: d.folderCertainty == .likely && !recognizing ? T("certainty.check") : nil)
            }
            Menu {
                Button(T("person.household")) { setPerson(nil) }
                ForEach(store.people) { p in Button(p.name) { setPerson(p.id) } }
            } label: { ValueRow(label: T("filing.person"), value: store.person(d.personID)?.name ?? T("person.household")) }
            if let dl = d.deadline { remindRow(dl) }
            Hairline()
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder private func remindRow(_ d: Deadline) -> some View {
        if nav.reminders == .off || nav.reminders == .denied {
            ReminderLine(text: "")
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                .overlay(alignment: .top) { Hairline() }
        } else {
            Menu {
                ForEach(Deadline.leadChoices(including: d.leadDays), id: \.self) { days in
                    Button(leadText(days)) { draft?.deadline?.leadDays = days; draft?.deadline?.remind = true }
                }
                Button(T("remind.off").capitalizedFirst) { draft?.deadline?.remind = false }
            } label: {
                ValueRow(label: T("filing.remind"), value: remindValue(d), hint: d.remind && nav.reminders == .notAsked ? T("remind.asks") : nil)
            }
        }
    }

    /// Wann erinnert wird. Reicht der Vorlauf nicht mehr, steht hier der Tag, an dem es wirklich geschieht.
    private func remindValue(_ d: Deadline) -> String {
        guard d.remind else { return T("remind.off") }
        return ReminderPlanner.date(for: d, docID: UUID())?.numeric ?? T("remind.tooLate")
    }

    private func setPerson(_ id: UUID?) {
        draft?.personID = id
        touched.insert("person")
    }

    /// Titel und Art aus dem Blatt. Eine andere Art nimmt ihre Mappe mit.
    private func setTitle(_ title: String, _ kind: DocKind) {
        guard var d = draft else { return }
        if title != d.title { touched.insert("title") }
        if kind != d.kind {
            touched.formUnion(["kind", "folder"])
            if title == d.title {
                // Der Titel nannte noch die alte Art.
                d.title = d.title.isEmpty || d.title == d.kind.title ? kind.title : d.title.replacingOccurrences(of: d.kind.title, with: kind.title)
                touched.insert("title")
            }
            if let folder = kind.folder {
                d.folder = folder
                d.folderCertainty = .manual
            }
            d.kind = kind
        }
        if title != draft?.title { d.title = title }
        draft = d
    }

    /// Geprüfter Name kommt nach der Art in den Titel; `nil` = ohne Namen ablegen.
    private func answer(_ name: String?) {
        if let name, !name.isEmpty, var d = draft {
            let at = titleParts.first == d.kind.title ? 1 : 0
            if !titleParts.contains(name) { titleParts.insert(name, at: min(at, titleParts.count)) }
            d.title = FilingDraft.title(d.title, adding: name, parts: titleParts)
            draft = d
            touched.insert("title")
        }
        if reduceMotion { question = nil } else { withAnimation(.easeInOut(duration: 0.25)) { question = nil } }
    }

    // MARK: Lesen und ablegen

    /// Erst die PDF (sofort ansehbar und ablegbar), dann die Texterkennung; ihr Ergebnis füllt nur Felder,
    /// die der Nutzer nicht selbst geändert hat.
    private func process() async {
        guard draft == nil else { return }
        let source = self.source
        preview = await Task.detached(priority: .userInitiated) { source.previews().first }.value
        let pdf = await Task.detached(priority: .userInitiated) { source.pdfData() }.value
        guard draft == nil else { return }
        let count = source.pageCount
        let hint = folderHint ?? (store.docs.isEmpty ? Prefs.firstFolder() : nil)
        draft = FilingDraft.make(pageTexts: [], pdf: pdf, pageCount: count, hint: hint, expected: expected)
        var reading = await source.read()
        let whole = reading.texts.joined(separator: "\n")
        #if DEBUG
        // Nur für das Foto der Namensfrage: Der Absender gilt als unsicher gelesen, auch wenn die Erkennung ihn richtig liest.
        if UserDefaults.standard.string(forKey: "shotScreen") == "name", let name = Classifier.issuer(in: whole) { reading.unsure.insert(name) }
        #endif
        let fresh = FilingDraft.make(pageTexts: reading.texts, unsure: reading.unsure, pdf: pdf, pageCount: count, hint: hint, expected: expected)
        guard var d = draft, !isFiled else { return }
        d.pageTexts = reading.texts
        if !touched.contains("kind") && !touched.contains("folder") {
            d.kind = fresh.kind
            d.folder = fresh.folder
            d.folderCertainty = fresh.folderCertainty
        }
        if !touched.contains("deadline") { d.deadline = fresh.deadline }
        if !touched.contains("person") { d.personID = FilingDraft.person(in: whole, people: store.people) }
        titleParts = Classifier.titleParts(text: whole, kind: d.kind, unsure: reading.unsure)
        if !touched.contains("title") {
            d.title = titleParts.prefix(2).joined(separator: ", ")
            if d.title.isEmpty { d.title = fresh.title }
            if let name = Classifier.unsureIssuer(in: whole, unsure: reading.unsure) {
                question = NameQuestion(read: name, other: NameReadings.other(for: name, others: reading.others),
                                        page: (reading.texts.firstIndex { $0.contains(name) } ?? 0) + 1)
            }
        }
        draft = d
        recognizing = false
    }

    private func file() {
        guard let d = draft, !isFiled, question == nil else { return }
        // Was der Nutzer nicht selbst gesetzt hat, darf die Erkennung nach dem Ablegen noch füllen.
        let open = Doc.OpenField.allCases.filter { !touched.contains($0.rawValue) }
        var doc = Doc(title: d.title.isEmpty ? d.kind.title : d.title, kind: d.kind, folder: d.folder, personID: d.personID,
                      created: AppClock.now, pageCount: d.pageCount, pageTexts: d.pageTexts, deadline: d.deadline,
                      openFields: recognizing ? open : nil)
        // Frist selbst entfernt oder „Hat keine Frist“: später nicht danach fragen.
        if d.deadline == nil, touched.contains("deadline") { doc.noDeadline = true }
        let hadDeadline = d.deadline != nil
        let saved: Doc
        do {
            saved = try store.add(doc, pdf: d.pdf)
        } catch {
            saveFailed = true
            return
        }
        isFiled = true
        // Erkennung noch nicht fertig: im Hintergrund zu Ende führen, das Papier ist schon abgelegt.
        if recognizing {
            Task { [store, nav] in
                await store.readText(of: saved.id)
                // Erst jetzt eine Frist gefunden: jetzt um Erlaubnis bitten, sonst bliebe die Erinnerung aus.
                if !hadDeadline, store.docs.first(where: { $0.id == saved.id })?.deadline?.remind == true {
                    await nav.askForReminders(store: store)
                }
            }
        }
        Haptics.success()
        core.notePositiveMoment()
        if d.deadline?.remind == true {
            Task { [store, nav] in await nav.askForReminders(store: store) }
        }
        onClose()
    }
}

/// Oberer Teil der ersten Seite, endet zwischen zwei Zeilen.
struct PageTop: View {
    let image: UIImage
    let height: CGFloat
    @State private var shown: CGFloat?

    var body: some View {
        let width = Typo.contentWidth
        let whole = width * image.size.height / max(image.size.width, 1)
        Image(uiImage: image).resizable().interpolation(.high)
            .frame(width: width, height: whole)
            .frame(width: width, height: min(whole, shown ?? height), alignment: .top)
            .paperSheet(14)
            .accessibilityHidden(true)
            .task {
                let scale = width / SheetGeometry.width
                let picture = image, limit = height
                shown = await Task.detached(priority: .userInitiated) { () -> CGFloat in
                    let blank = QuoteLocator.blankRows(picture)
                    let sheet = SheetGeometry(height: CGFloat(blank.count), line: .zero, blank: blank)
                    return sheet.airy(limit / scale, within: 30) * scale
                }.value
            }
    }
}

/// Während des Lesens: das Papier sofort, darüber gleitet die leere Klammer langsam nach unten.
struct ReadingSheet: View {
    let image: UIImage?
    /// Mit Seitenzahl steht der Satz dazu darunter.
    let pageCount: Int?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isDown = false
    private let height: CGFloat = 292

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Group {
                if let image {
                    PageTop(image: image, height: height).frame(height: height, alignment: .top)
                } else {
                    Color.white.frame(height: height).paperSheet(14)
                }
            }
            .overlay(alignment: .top) {
                Color.clear.frame(width: Typo.contentWidth + 16, height: 34)
                    .lensCard(ground: .clear, hasShadow: false)
                    .offset(y: isDown ? height - 60 : 24)
            }
            .accessibilityHidden(true)
            if let pageCount {
                Text(T("filing.reading", count: pageCount)).font(Typo.text(17, .medium)).foregroundStyle(Palette.ink)
            }
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) { isDown = true }
        }
    }
}

/// Unsicher gelesener Absender mit der zweiten Lesart.
struct NameQuestion: Equatable {
    let read: String
    let other: String?
    let page: Int
}

/// „Heißt der Absender so?“: oben die Stelle im Papier, darunter beide Lesarten als volle Antwortzeilen. Antippen wählt und führt
/// weiter.
struct NameQuestionView: View {
    let question: NameQuestion
    let pdf: Data
    /// `nil` = ohne Namen ablegen.
    let onAnswer: (String?) -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var picked: String?
    @State private var isWriting = false
    @State private var text = ""
    @FocusState private var isFocused: Bool

    private var clean: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var difference: (first: Range<Int>, second: Range<Int>)? {
        question.other.map { NameReadings.difference(question.read, $0) }
    }

    private var readings: [LineInk.Reading] {
        guard let other = question.other, let difference else { return [] }
        return [LineInk.Reading(name: question.read, letters: difference.first), LineInk.Reading(name: other, letters: difference.second)]
    }

    /// Was verwechselt sein kann, mit genau den Buchstaben; sonst nur die Bitte zu vergleichen.
    private var hint: String {
        guard let other = question.other, let difference else { return T("name.compare") }
        return T("name.mixup", NameReadings.letters(difference.second, of: other), NameReadings.letters(difference.first, of: question.read))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            FoundLine(source: .draft(pdf), quote: question.read, page: question.page, frame: .top(214), width: Typo.contentWidth,
                      readings: readings, minLens: 60, keepsImage: true)
                .padding(.top, 8)
            Text(T("name.title")).font(Typo.fitting(T("name.title"), 28, .semibold, .title, inset: 40)).tracking(-0.4)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 30)
            Text(hint).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
            VStack(spacing: 10) {
                option(question.read, difference?.first).accessibilityIdentifier("checkName")
                if let other = question.other { option(other, difference?.second) }
            }
            .padding(.top, 18)
            if isWriting { field.padding(.top, 14) } else {
                Button {
                    text = question.read
                    isWriting = true
                    isFocused = true
                } label: { QuietLabel(title: T("name.write")) }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
            }
            Button { onAnswer(nil) } label: { QuietLabel(title: T("name.skip")) }
                .buttonStyle(.plain)
        }
    }

    private func option(_ name: String, _ mark: Range<Int>?) -> some View {
        Button { pick(name) } label: {
            HStack(spacing: 14) {
                RadioMark(on: picked == name)
                MarkedName(name: name, mark: mark)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16).padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? 66 : 56, alignment: .leading)
            .surfaceBox(16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(name)
        .accessibilityValue(spelled(name, mark))
        .accessibilityAddTraits(picked == name ? .isSelected : [])
    }

    /// VoiceOver spricht „Komau“ und „Kornau“ fast gleich: die unsicheren Buchstaben einzeln dazu.
    private func spelled(_ name: String, _ mark: Range<Int>?) -> String {
        mark.map { NameReadings.letters($0, of: name).map(String.init).joined(separator: " ") } ?? ""
    }

    private var field: some View {
        VStack(spacing: 10) {
            TextField(T("name.title"), text: $text)
                .font(Typo.text(19, .medium)).foregroundStyle(Palette.ink)
                .textInputAutocapitalization(.words).autocorrectionDisabled()
                .submitLabel(.done)
                .focused($isFocused)
                .onSubmit { if !clean.isEmpty { onAnswer(clean) } }
                .padding(.horizontal, 16)
                .frame(minHeight: 56)
                .surfaceBox(16)
                .accessibilityIdentifier("nameField")
            Button(T("name.use")) { onAnswer(clean) }
                .buttonStyle(.slab)
                .disabled(clean.isEmpty)
        }
    }

    /// Der Punkt füllt sich kurz, dann geht es weiter.
    private func pick(_ name: String) {
        guard picked == nil else { return }
        Haptics.tick()
        picked = name
        Task {
            try? await Task.sleep(for: .milliseconds(220))
            onAnswer(name)
        }
    }
}

/// Titel und Art eines Papiers vor dem Ablegen.
struct TitleSheet: View {
    let onSave: (String, DocKind) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var kind: DocKind

    init(title: String, kind: DocKind, onSave: @escaping (String, DocKind) -> Void) {
        self.onSave = onSave
        _title = State(initialValue: title)
        _kind = State(initialValue: kind)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField(T("filing.titlePlaceholder"), text: $title, axis: .vertical)
                    .lineLimit(1...4)
                    .textInputAutocapitalization(.words)
                    .accessibilityIdentifier("titleField")
                Picker(T("filing.kind"), selection: $kind) {
                    ForEach(DocKind.allCases) { Text($0.title).tag($0) }
                }
            }
            .font(Typo.text(17))
            .tint(Palette.ink)
            .scrollContentBackground(.hidden)
            .background(Palette.paper.ignoresSafeArea())
            .navigationTitle(T("filing.titlePlaceholder"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        onSave(title.replacingOccurrences(of: "\n", with: " ").trimmingCharacters(in: .whitespaces), kind)
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Wie lange vorher erinnert wird, z. B. „4 Wochen vorher“.
func leadText(_ days: Int) -> String {
    if days >= 60, days % 30 == 0 { return T("lead.months", count: days / 30) }
    return days % 7 == 0 ? T("lead.weeks", count: days / 7) : T("lead.days", count: days)
}

extension Deadline {
    /// Auswahl für den Vorlauf; der jetzige Wert ist immer dabei.
    static func leadChoices(including current: Int) -> [Int] { Set([7, 14, 28, 60, 90, current]).sorted() }

    /// Ergebnis des Fristen-Blatts. Bleiben Art und Datum gleich, bleibt die Textstelle; ein unklarer Fund gilt damit als
    /// geprüft. Ein anderes Datum hat keinen Beleg im Papier mehr und heißt „von Ihnen eingetragen“.
    static func edited(from old: Deadline?, kind: Kind, date: Date, leadDays: Int, remind: Bool) -> Deadline {
        guard var new = old, new.kind == kind, DateScan.calendar.isDate(new.date, inSameDayAs: date) else {
            return Deadline(kind: kind, date: date, certainty: .manual, leadDays: leadDays, remind: remind)
        }
        if new.certainty == .likely { new.certainty = .checked }
        new.leadDays = leadDays
        new.remind = remind
        return new
    }
}

/// Frist eintragen, prüfen oder ändern.
struct DeadlineEditor: View {
    let deadline: Deadline?
    let onSave: (Deadline?) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @State private var kind: Deadline.Kind
    @State private var date: Date
    @State private var leadDays: Int
    @State private var remind: Bool

    init(deadline: Deadline?, suggestedKind: Deadline.Kind, onSave: @escaping (Deadline?) -> Void) {
        self.deadline = deadline
        self.onSave = onSave
        let kind = deadline?.kind ?? suggestedKind
        _kind = State(initialValue: kind)
        _date = State(initialValue: deadline?.date ?? Calendar.current.date(byAdding: .year, value: 1, to: AppClock.now) ?? AppClock.now)
        _leadDays = State(initialValue: deadline?.leadDays ?? kind.defaultLeadDays)
        _remind = State(initialValue: deadline?.remind ?? true)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("deadline.kind"), selection: $kind) {
                        ForEach(Deadline.Kind.allCases, id: \.self) { Text($0.label.capitalizedFirst).tag($0) }
                    }
                    DatePicker(T("deadline.date"), selection: $date, displayedComponents: .date)
                }
                reminderSection
                if deadline != nil {
                    Button(T("deadline.remove"), role: .destructive) {
                        onSave(nil)
                        dismiss()
                    }
                }
            }
            .font(Typo.text(17))
            .tint(Palette.ink)
            .scrollContentBackground(.hidden)
            .background(Palette.paper.ignoresSafeArea())
            .navigationTitle(T("deadline.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        onSave(Deadline.edited(from: deadline, kind: kind, date: date, leadDays: leadDays, remind: remind))
                        dismiss()
                    }
                }
            }
        }
        // Andere Art, anderer üblicher Vorlauf (nur solange der alte Wert der übliche war).
        .onChange(of: kind) { old, new in
            if leadDays == old.defaultLeadDays { leadDays = new.defaultLeadDays }
        }
        .presentationDetents([.medium, .large])
    }

    /// Ein Schalter steht hier nur, wenn Erinnerungen auch kommen dürfen; sonst der eine Schritt dorthin.
    @ViewBuilder private var reminderSection: some View {
        if let status = nav.reminders, status == .off || status == .denied {
            Section {
                Text(T("deadlines.off"))
                Button(status == .off ? T("deadlines.turnOn") : T("camera.settings")) {
                    Task {
                        await nav.enableReminders(store: store) {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                    }
                }
            } footer: {
                if status == .denied { Text(T("deadlines.notifDenied")) }
            }
        } else {
            Section {
                Toggle(T("filing.remind"), isOn: $remind).toggleStyle(.ink)
                if remind {
                    Picker(T("filing.remindLead"), selection: $leadDays) {
                        ForEach(Deadline.leadChoices(including: leadDays), id: \.self) { Text(leadText($0)).tag($0) }
                    }
                }
            } footer: {
                if remind, nav.reminders == .notAsked { Text(T("remind.asks")) }
            }
        }
    }
}
