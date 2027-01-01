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
    /// Art und Mappe aus der Texterkennung, jede für sich: Eine selbst gewählte Mappe nimmt dem Papier nicht die erkannte Art.
    mutating func adopt(_ fresh: FilingDraft, touched: Set<String>) {
        if !touched.contains("kind") { kind = fresh.kind }
        guard !touched.contains("folder") else { return }
        folder = fresh.folder
        folderCertainty = fresh.folderCertainty
    }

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

/// „Ablegen“: oben das echte Papier mit der gefundenen Stelle in der Klammer, darunter groß das Datum mit der Bitte zu vergleichen,
/// dann drei Zeilen zum Ändern (Papier, Mappe und Person, Erinnerung). Danach steht hier `FiledView`. Ist der Name des Absenders unsicher gelesen, steht zuerst nur diese eine Frage da. „Ablegen“
/// bestätigt alles (Tipp 4 von 4, SOLL.md P2).
struct FilingView: View {
    /// Kennung, die das Papier in der Akte bekommt; unter ihr liegen auch die gesicherten Seiten.
    let id: UUID
    let source: PageSource
    /// Nach einem Abbruch fehlen Seiten.
    var gap: ScanInbox.Gap?
    var expected: DocKind?
    var folderHint: Folder?
    /// „Nächstes Papier scannen“ nach dem Ablegen.
    let onNext: () -> Void
    /// „Neu scannen“ bei fehlenden Seiten.
    let onRescan: () -> Void
    let onClose: () -> Void

    @Environment(DocStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(Intake.self) private var intake
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var draft: FilingDraft?
    @State private var preview: UIImage?
    /// So hoch ist die Vorschau; endet zwischen zwei Zeilen.
    @State private var previewHeight: CGFloat?
    /// Steht die Fundstelle schon in der Klammer?
    @State private var proof: Proof = .searching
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
    @State private var showGap = false
    /// Schon abgelegt: Ein zweiter Tipp, während sich die Seite schließt, legt das Papier nicht doppelt ab.
    @State private var isFiled = false
    /// Das abgelegte Papier; dann zeigt die Seite das Ergebnis.
    @State private var filedID: UUID?

    private enum Proof { case searching, found, missing }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Höhe des Papiers. Sein Platz (mit `FoundLayout.slack`) steht von Anfang an fest: Wird aus dem Lesen das Ergebnis, springt nichts.
    private static let paperHeight: CGFloat = 290
    private static let rowHeight: CGFloat = 50
    private static let labelWidth: CGFloat = 104

    /// Bis die PDF da ist, dieselbe Seite mit leeren Angaben.
    private var blankDraft: FilingDraft {
        FilingDraft.make(pageTexts: [], pdf: Data(), pageCount: source.pageCount, hint: folderHint, expected: expected)
    }

    var body: some View {
        if let filedID {
            FiledView(docID: filedID, paper: preview, onNext: onNext, onDone: onClose).transition(.opacity)
        } else {
            filing
        }
    }

    private var filing: some View {
        VStack(spacing: 0) {
            bar
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if intake.unsaved.contains(id) { unsavedNote.padding(.bottom, 14) }
                    if let draft, let question {
                        NameQuestionView(question: question, pdf: draft.pdf, preview: preview, onAnswer: answer).transition(.opacity)
                    } else {
                        form(draft ?? blankDraft).allowsHitTesting(draft != nil).transition(.opacity)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20).padding(.top, 4).padding(.bottom, 12)
            }
        }
        // Auch bei sehr großer Schrift fest: Der eine Schritt ist immer zu sehen, der Rest rollt darüber.
        .bottomButton(isPinned: question == nil) { fileButton }
        .background(Palette.paper.ignoresSafeArea())
        .task { await ShotSignal.during { await process() } }
        .task { await nav.refreshReminders() }
        .task {
            // Liegt nach dem Ablegen unter dem neuen Papier (`FiledView`): Dann ist es schon gezeichnet.
            if let below = store.newest(except: id) { _ = await PageThumbs.page(for: .file(store.pdfURL(for: below)), pixels: 760) }
        }
        .onAppear { showGap = gap != nil && UserDefaults.standard.string(forKey: "shotScreen") != "luecketext" }
        .alert(gap?.text ?? "", isPresented: $showGap) {
            Button(T("inbox.rescan"), action: onRescan)
            Button(T("inbox.keep"), role: .cancel) {}
        } message: {
            Text(gap?.body ?? "")
        }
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
                    return true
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
            Button { confirmDiscard = true } label: { RoundLabel(glyph: .close) }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.discard"))
            Spacer()
        }
        .padding(.horizontal, 20).padding(.top, 5).padding(.bottom, 4)
        .background(Palette.paper)
    }

    /// Fehlt, solange die Namensfrage offen ist: Dann sind die Antworten der nächste Schritt.
    private var fileButton: some View {
        Button(T("filing.file"), action: file)
            .buttonStyle(.slab)
            .disabled(isFiled)
            .accessibilityIdentifier("fileButton")
    }

    // MARK: Vorschlag

    @ViewBuilder private func form(_ d: FilingDraft) -> some View {
        if let gap { gapNote(gap).padding(.bottom, 14) }
        paper(d)
        deadlineBlock(d).padding(.top, 14)
        rows(d).padding(.top, 14)
        if [.idCard, .passport, .driverLicense].contains(d.kind) { note(T("filing.idNote")) }
        // Einmal beim ersten Papier: wo es liegt.
        if store.docs.isEmpty { note(T("filing.storedHere")) }
    }

    /// Bleibt stehen, solange Seiten fehlen, auch nach „Mit diesen Seiten weiter“.
    private func gapNote(_ gap: ScanInbox.Gap) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(gap.text).font(Typo.text(17, .medium)).foregroundStyle(Palette.warn)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("inbox.rescan"), action: onRescan).buttonStyle(.pill).accessibilityIdentifier("rescan")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Speicher voll: Die Seiten liegen nur im Arbeitsspeicher, bis das Papier abgelegt ist.
    private var unsavedNote: some View {
        Text(T("inbox.unsaved")).font(Typo.text(17, .medium)).foregroundStyle(Palette.warn)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityIdentifier("unsaved")
    }

    private func note(_ text: String) -> some View {
        Text(text).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 14)
    }

    /// Oben immer derselbe Platz: erst das Papier, über das eine Leselinie gleitet, dann dasselbe Papier, an der Fundstelle geöffnet.
    @ViewBuilder private func paper(_ d: FilingDraft) -> some View {
        let quote = d.deadline?.quote
        if isLarge {
            if let quote { QuoteText(text: quote) } else if recognizing { note(T("filing.reading", count: source.pageCount)) }
        } else {
            ZStack(alignment: .top) {
                if let quote, proof == .missing {
                    // Im Bild nicht zu finden: die Stelle als Text unter dem Papier.
                    VStack(spacing: 14) {
                        if let preview { PageTop(image: preview, height: 210) }
                        QuoteText(text: quote)
                    }
                } else {
                    if quote == nil || proof != .found {
                        ReadingSheet(image: preview, height: previewHeight ?? Self.paperHeight, isReading: recognizing || quote != nil)
                            .transition(.opacity)
                    }
                    if let quote {
                        FoundLine(source: .draft(d.pdf), quote: quote, page: d.deadline?.page ?? 1, frame: .top(Self.paperHeight),
                                  width: Typo.contentWidth, fades: true, waiting: preview, onLocated: located)
                            .opacity(proof == .found ? 1 : 0)
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: Self.paperHeight + FoundLayout.slack, alignment: .top)
        }
    }

    private func located(_ isThere: Bool) {
        // Der Signaturmoment: Die Klammer schließt sich um die Fundstelle, einmal spürbar.
        if isThere, proof != .found { Haptics.tick() }
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { proof = isThere ? .found : .missing }
    }

    /// Die eine große Zahl: das gefundene Datum. Ein Tipp ändert es. Während des Lesens steht an derselben Stelle der Stand, gleich hoch.
    @ViewBuilder private func deadlineBlock(_ d: FilingDraft) -> some View {
        if let dl = d.deadline {
            let isUnsure = dl.certainty == .likely
            VStack(alignment: .leading, spacing: 0) {
                Button { editDeadline = true } label: {
                    DateSlot(label: dl.kind.label.capitalizedFirst, date: dl.date.shortDate,
                             note: dl.certainty == .manual ? T("certainty.manual").capitalizedFirst : isUnsure ? "" : T("name.compare"),
                             color: isUnsure ? Palette.warn : Palette.ink)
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
        } else if recognizing, !touched.contains("deadline") {
            // Bei sehr großer Schrift steht der Satz schon oben in der Klammer.
            DateSlot(label: isLarge ? T("filing.deadline") : T("filing.reading", count: source.pageCount), date: nil, note: T("filing.recognizing"))
                .accessibilityElement(children: .combine)
        } else {
            ZStack(alignment: .leading) {
                if !isLarge { DateSlot(label: " ", date: nil, note: "").hidden() }
                noDeadline(d)
            }
        }
    }

    @ViewBuilder private func noDeadline(_ d: FilingDraft) -> some View {
        if touched.contains("deadline") || !(d.kind.expectsDeadline || d.kind == .other) {
            VStack(alignment: .leading, spacing: 10) {
                if touched.contains("deadline") {
                    Text(T("deadline.noneSet")).font(Typo.text(17)).foregroundStyle(Palette.quiet)
                }
                Button(T("deadline.add")) { editDeadline = true }.buttonStyle(.pill)
            }
        } else {
            MissingDeadline(onEnter: { editDeadline = true }, onNone: { touched.insert("deadline") })
        }
    }

    // MARK: Zeilen

    /// Was die Erkennung noch füllt, ist bis dahin offen; die Zeile steht schon.
    private func rows(_ d: FilingDraft) -> some View {
        let isOpen = recognizing && d.kind == .other
        let title = isOpen && !touched.contains("title") ? "…" : d.title.isEmpty ? d.kind.title : d.title
        let folder = isOpen && !touched.contains("folder") ? "…" : place(d)
        return VStack(spacing: 0) {
            Button { editTitle = true } label: {
                ValueRow(label: T("filing.paper"), value: title, minHeight: Self.rowHeight, labelWidth: Self.labelWidth, hasLine: false)
            }
            .accessibilityHint(T("filing.editTitle"))
            .accessibilityIdentifier("filingTitle")
            Menu {
                Section(T("filing.folder")) {
                    ForEach(Folder.allCases) { folder in
                        choice(folder.title, on: d.folder == folder) {
                            draft?.folder = folder
                            draft?.folderCertainty = .manual
                            touched.insert("folder")
                        }
                    }
                }
                if !store.people.isEmpty {
                    Section(T("filing.person")) {
                        choice(T("person.household"), on: d.personID == nil) { setPerson(nil) }
                        ForEach(store.people) { p in choice(p.name, on: d.personID == p.id) { setPerson(p.id) } }
                    }
                }
            } label: {
                ValueRow(label: T("filing.folder"), value: folder, hint: d.folderCertainty == .likely && !recognizing ? T("certainty.check") : nil,
                         minHeight: Self.rowHeight, labelWidth: Self.labelWidth)
            }
            .accessibilityIdentifier("filingFolder")
            if let dl = d.deadline {
                remindRow(dl)
            } else if recognizing, !touched.contains("deadline") {
                ValueRow(label: T("filing.remind"), value: "…", minHeight: Self.rowHeight, labelWidth: Self.labelWidth).accessibilityHidden(true)
            }
        }
        .buttonStyle(.plain)
    }

    /// „Versicherung, Jana“. Die Person steht nur da, wenn es im Haushalt mehrere geben kann, und erst nach dem Lesen.
    private func place(_ d: FilingDraft) -> String {
        guard !store.people.isEmpty, !recognizing || touched.contains("person") else { return d.folder.title }
        return d.folder.title + ", " + (store.person(d.personID)?.name ?? T("person.household"))
    }

    private func choice(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            if on { Label(title, systemImage: "checkmark") } else { Text(title) }
        }
    }

    @ViewBuilder private func remindRow(_ d: Deadline) -> some View {
        if nav.reminders == .off || nav.reminders == .denied {
            ReminderLine(text: "")
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: Self.rowHeight, alignment: .leading)
                .overlay(alignment: .top) { Hairline() }
        } else {
            Menu {
                ForEach(Deadline.leadChoices(including: d.leadDays), id: \.self) { days in
                    Button(leadText(days)) { draft?.deadline?.leadDays = days; draft?.deadline?.remind = true }
                }
                Button(T("remind.off").capitalizedFirst) { draft?.deadline?.remind = false }
            } label: {
                ValueRow(label: T("filing.remind"), value: remindValue(d), hint: d.remind && nav.reminders == .notAsked ? T("remind.asks") : nil,
                         minHeight: Self.rowHeight, labelWidth: Self.labelWidth)
            }
        }
    }

    /// Wann erinnert wird. Reicht der Vorlauf nicht mehr, steht hier der Tag, an dem es wirklich geschieht.
    private func remindValue(_ d: Deadline) -> String {
        guard d.remind else { return T("remind.off") }
        return ReminderPlanner.date(for: d, docID: UUID())?.longDate ?? T("remind.tooLate")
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
        let limit = Self.paperHeight, width = Typo.contentWidth
        let first = await Task.detached(priority: .userInitiated) { () -> (image: UIImage, height: CGFloat)? in
            guard let image = source.previews().first else { return nil }
            return (image: image, height: PageTop.settled(image, height: limit, width: width))
        }.value
        previewHeight = first?.height
        preview = first?.image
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
        d.adopt(fresh, touched: touched)
        if !touched.contains("deadline") { d.deadline = fresh.deadline }
        if !touched.contains("person") { d.personID = FilingDraft.person(in: whole, people: store.people) }
        var ask: NameQuestion?
        titleParts = Classifier.titleParts(text: whole, kind: d.kind, unsure: reading.unsure)
        if !touched.contains("title") {
            d.title = titleParts.prefix(2).joined(separator: ", ")
            if d.title.isEmpty { d.title = fresh.title }
            if let name = Classifier.unsureIssuer(in: whole, unsure: reading.unsure) {
                ask = NameQuestion(read: name, other: NameReadings.other(for: name, others: reading.others),
                                   page: (reading.texts.firstIndex { $0.contains(name) } ?? 0) + 1)
            }
        }
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) {
            question = ask
            draft = d
            recognizing = false
        }
        #if DEBUG
        // Nur für Bildschirmfotos der CI: `-shotScreen abgelegt` legt das gelesene Papier gleich ab.
        if UserDefaults.standard.string(forKey: "shotScreen") == "abgelegt" {
            question = nil
            file()
        }
        #endif
    }

    private func file() {
        guard let d = draft, !isFiled, question == nil else { return }
        // Was der Nutzer nicht selbst gesetzt hat, darf die Erkennung nach dem Ablegen noch füllen.
        let open = Doc.OpenField.allCases.filter { !touched.contains($0.rawValue) }
        var doc = Doc(id: id, title: d.title.isEmpty ? d.kind.title : d.title, kind: d.kind, folder: d.folder, personID: d.personID,
                      created: AppClock.now, pageCount: d.pageCount, pageTexts: d.pageTexts, deadline: d.deadline,
                      openFields: recognizing ? open : nil)
        // Frist selbst entfernt oder „Hat keine Frist“: später nicht danach fragen.
        if d.deadline == nil, touched.contains("deadline") { doc.noDeadline = true }
        let hadDeadline = d.deadline != nil
        let saved: Doc
        do {
            saved = try intake.file(doc, pdf: d.pdf, isRest: gap != nil, store: store)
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
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.25)) { filedID = saved.id }
    }
}

/// Label, großes Datum mit Pfeil und eine Zeile dazu. Ohne Datum derselbe Platz mit einem leeren Feld, damit beim Ergebnis nichts rückt.
struct DateSlot: View {
    let label: String
    let date: String?
    let note: String
    var color: Color = Palette.ink

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label).font(Typo.section).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                BigText(text: date ?? AppClock.now.shortDate, size: 60, limit: 66, width: Typo.contentWidth - 32, color: color)
                    .opacity(date == nil ? 0 : 1)
                    .accessibilityHidden(date == nil)
                    .overlay(alignment: .leading) {
                        if date == nil { RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Palette.surface).padding(.vertical, 7) }
                    }
                Spacer(minLength: 0)
                if date != nil { Chevron() }
            }
            .padding(.top, 4)
            Text(note.isEmpty ? " " : note).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(note.isEmpty)
                .padding(.top, 7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Oberer Teil der ersten Seite, endet zwischen zwei Zeilen.
struct PageTop: View {
    let image: UIImage
    let height: CGFloat
    /// Ohne Angabe die ganze Inhaltsbreite.
    var width: CGFloat?
    /// Die Höhe ist schon gemessen (`settled`).
    var isSettled = false
    @State private var shown: CGFloat?

    var body: some View {
        let width = self.width ?? Typo.contentWidth
        let whole = width * image.size.height / max(image.size.width, 1)
        Image(uiImage: image).resizable().interpolation(.high)
            .frame(width: width, height: whole)
            .frame(width: width, height: min(whole, shown ?? height), alignment: .top)
            .paperSheet(8)
            .accessibilityHidden(true)
            .task {
                guard !isSettled else { return }
                let picture = image, limit = height
                shown = await Task.detached(priority: .userInitiated) { PageTop.settled(picture, height: limit, width: width) }.value
            }
    }

    /// Höhe nahe `height`, bei der die Kante zwischen zwei Zeilen liegt. Rechnet am Bild, nicht auf dem Hauptfaden aufrufen.
    nonisolated static func settled(_ image: UIImage, height: CGFloat, width: CGFloat) -> CGFloat {
        let scale = width / SheetGeometry.width
        let blank = QuoteLocator.blankRows(image)
        let sheet = SheetGeometry(height: CGFloat(blank.count), line: .zero, blank: blank)
        return sheet.airy(height / scale, within: 30) * scale
    }
}

/// Das Papier auf der Ablegen-Seite, solange noch keine Fundstelle zu sehen ist. Beim Lesen gleitet die leere Klammer darüber.
struct ReadingSheet: View {
    let image: UIImage?
    let height: CGFloat
    let isReading: Bool

    var body: some View {
        Group {
            if let image {
                PageTop(image: image, height: height, isSettled: true)
            } else {
                Color.white.frame(width: Typo.contentWidth, height: height).paperSheet(8)
            }
        }
        .fadesOut(38)
        .overlay(alignment: .top) { if isReading { GlidingLine(height: height) } }
        .accessibilityHidden(true)
    }
}

/// Beim Lesen gleitet eine feine Linie langsam nach unten und zurück. Die Klammer kommt erst mit der Fundstelle.
private struct GlidingLine: View {
    let height: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isDown = false

    var body: some View {
        Capsule().fill(Palette.mark).frame(width: Typo.contentWidth, height: 2.5)
            .offset(y: isDown ? height - 44 : 40)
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

/// „Heißt der Absender so?“: oben die Stelle im Papier, darunter beide Lesarten als volle Antwortzeilen mit Pfeil. Antippen führt gleich weiter.
struct NameQuestionView: View {
    let question: NameQuestion
    let pdf: Data
    let preview: UIImage?
    /// `nil` = ohne Namen ablegen.
    let onAnswer: (String?) -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    /// Ein zweiter Tipp während des Wechsels zählt nicht.
    @State private var isAnswered = false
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
                      readings: readings, minLens: 60, keepsImage: true, waiting: preview)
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
            HStack(spacing: 12) {
                MarkedName(name: name, mark: mark, size: 22, weight: .semibold, inset: typeSize.isAccessibilitySize ? 110 : 100)
                Spacer(minLength: 0)
                Chevron()
            }
            .padding(.horizontal, 16).padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
        }
        .buttonStyle(.choice)
        .accessibilityLabel(name)
        .accessibilityValue(spelled(name, mark))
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

    private func pick(_ name: String) {
        guard !isAnswered else { return }
        isAnswered = true
        Haptics.tick()
        onAnswer(name)
    }
}

/// Titel und Art eines Papiers vor dem Ablegen.
struct TitleSheet: View {
    let onSave: (String, DocKind) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var kind: DocKind
    private let start: (title: String, kind: DocKind)

    init(title: String, kind: DocKind, onSave: @escaping (String, DocKind) -> Void) {
        self.onSave = onSave
        start = (title, kind)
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
            .keepsDraft(title != start.title || kind != start.kind)
            .toolbar {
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

    /// Wurde im Fristen-Blatt etwas geändert? Die Uhrzeit zählt nicht, eine Frist ist ein Kalendertag.
    static func isDraftChanged(from start: Deadline, kind: Kind, date: Date, leadDays: Int, remind: Bool) -> Bool {
        start.kind != kind || !DateScan.calendar.isDate(start.date, inSameDayAs: date) || start.leadDays != leadDays || start.remind != remind
    }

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
    /// `false`: Es ließ sich nicht sichern. Dann bleibt das Blatt mit der Eingabe offen.
    let onSave: (Deadline?) -> Bool

    @State private var saveFailed = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @State private var kind: Deadline.Kind
    @State private var date: Date
    @State private var leadDays: Int
    @State private var remind: Bool
    /// Der Stand beim Öffnen: Nur eine Änderung daran gilt als begonnene Eingabe.
    @State private var start: Deadline

    init(deadline: Deadline?, suggestedKind: Deadline.Kind, onSave: @escaping (Deadline?) -> Bool) {
        self.deadline = deadline
        self.onSave = onSave
        let kind = deadline?.kind ?? suggestedKind
        let date = deadline?.date ?? DateScan.calendar.date(byAdding: .year, value: 1, to: AppClock.now) ?? AppClock.now
        let leadDays = deadline?.leadDays ?? kind.defaultLeadDays
        let remind = deadline?.remind ?? true
        _kind = State(initialValue: kind)
        _date = State(initialValue: date)
        _leadDays = State(initialValue: leadDays)
        _remind = State(initialValue: remind)
        _start = State(initialValue: Deadline(kind: kind, date: date, certainty: .manual, leadDays: leadDays, remind: remind))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("deadline.kind"), selection: $kind) {
                        ForEach(Deadline.Kind.allCases, id: \.self) { Text($0.label.capitalizedFirst).tag($0) }
                    }
                    DatePicker(T("deadline.date"), selection: $date, displayedComponents: .date)
                        .environment(\.calendar, AppLang.calendar())
                }
                reminderSection
                if deadline != nil {
                    Button(T("deadline.remove"), role: .destructive) {
                        finish(nil)
                    }
                }
            }
            .font(Typo.text(17))
            .tint(Palette.ink)
            .scrollContentBackground(.hidden)
            .background(Palette.paper.ignoresSafeArea())
            .navigationTitle(T("deadline.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .keepsDraft(Deadline.isDraftChanged(from: start, kind: kind, date: date, leadDays: leadDays, remind: remind))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        finish(Deadline.edited(from: deadline, kind: kind, date: date, leadDays: leadDays, remind: remind))
                    }
                }
            }
        }
        // Andere Art, anderer üblicher Vorlauf (nur solange der alte Wert der übliche war).
        .onChange(of: kind) { old, new in
            if leadDays == old.defaultLeadDays { leadDays = new.defaultLeadDays }
        }
        .alert(T("store.saveFailed"), isPresented: $saveFailed) { Button(T("common.close"), role: .cancel) {} }
        .presentationDetents([.medium, .large])
    }

    private func finish(_ new: Deadline?) {
        if onSave(new) { dismiss() } else { saveFailed = true }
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
