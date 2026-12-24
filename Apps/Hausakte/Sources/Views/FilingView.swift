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
    /// nichts verrät.
    static func make(pageTexts: [String], pdf: Data, pageCount: Int, now: Date = .now, hint: Folder? = nil) -> FilingDraft {
        let text = pageTexts.joined(separator: "\n")
        let suggestion = Classifier.suggest(text: text)
        let hit = DeadlineFinder.find(pages: pageTexts, now: now)
        return FilingDraft(title: pageTexts.isEmpty ? "" : Classifier.title(for: text, kind: suggestion.kind), kind: suggestion.kind,
                           folder: suggestion.kind == .other ? hint ?? suggestion.folder : suggestion.folder, folderCertainty: suggestion.certainty, personID: nil,
                           deadline: hit?.deadline, pageTexts: pageTexts, pdf: pdf, pageCount: pageCount)
    }
}

/// „Ablegen“ im Stil „Klammer“: oben Titel und Seiten, darunter groß das gefundene Datum (z. B. „18.12.2026“,
/// leicht) und der Textauszug mit der gefundenen Stelle in der Klammer; dann die Angaben als Zeilen (Art,
/// Mappe, Person, Frist mit Sicherheit, Erinnerung als eigene Zeile). Ein Tipp auf „In „Wohnen“ ablegen“
/// bestätigt alles (Tipp 4 von 4, SOLL.md P2).
struct FilingView: View {
    let source: PageSource
    let onClose: () -> Void

    @Environment(DocStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var draft: FilingDraft?
    @State private var previews: [UIImage] = []
    /// Texterkennung läuft noch; Ablegen geht trotzdem (die Erkennung läuft dann im Hintergrund weiter).
    @State private var recognizing = true
    /// Felder, die der Nutzer selbst geändert hat; die Erkennung überschreibt sie nicht.
    @State private var touched: Set<String> = []
    @State private var titleParts: [String] = []
    @State private var editDeadline = false
    @State private var saveFailed = false
    @State private var confirmDiscard = false
    /// Schon abgelegt: Ein zweiter Tipp, während sich die Seite schließt, legt das Papier nicht doppelt ab.
    @State private var isFiled = false
    @State private var status: ReminderStatus = .notAsked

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
                    Button(T("common.discard")) { confirmDiscard = true }.foregroundStyle(Palette.ink)
                }
            }
        }
        .task { await process() }
        .task { status = await ReminderStatus.current() }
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

    private var working: some View {
        VStack(spacing: 14) {
            Spacer()
            ProgressView().tint(Palette.quiet)
            Text(T("filing.reading", source.pageCount)).font(Typo.text(16)).foregroundStyle(Palette.sub)
            Text(T("filing.onDevice")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private func form(_ d: FilingDraft) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header(d)
                titleChips
                hero(d)
                excerpt(d)
                slip(d)
                if [.idCard, .passport, .driverLicense].contains(d.kind) {
                    Text(T("filing.idNote")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.sub)
                        .padding(.horizontal, 20).padding(.top, 10)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(T("filing.storedHere")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20).padding(.top, 10)
            }
            .padding(.bottom, 20)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(action: file) {
                Text(T("filing.fileInto", d.folder.title)).lineLimit(1).minimumScaleFactor(0.7)
            }
            .buttonStyle(.slab)
            .accessibilityIdentifier("fileButton")
            .footerBar()
        }
    }

    /// Titel (änderbar), Seitenzahl und Stand der Erkennung; links die echten Seiten als kleiner Stapel.
    private func header(_ d: FilingDraft) -> some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack(alignment: .topLeading) {
                ForEach(Array(previews.enumerated().reversed()), id: \.offset) { i, image in
                    PageThumb(image: image, width: 52, height: 70)
                        .offset(x: CGFloat(i) * 5, y: CGFloat(i) * 5)
                }
            }
            .frame(width: 52 + CGFloat(max(previews.count, 1) - 1) * 5, height: 82, alignment: .topLeading)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                TextField(T("filing.titlePlaceholder"), text: Binding(
                    get: { draft?.title ?? "" }, set: { draft?.title = $0.replacingOccurrences(of: "\n", with: " "); touched.insert("title") }), axis: .vertical)
                    .font(Typo.fitting(d.title.isEmpty ? T("filing.titlePlaceholder") : d.title, 24, .semibold, .title2, inset: 118))
                    .lineLimit(1...4)
                    .textInputAutocapitalization(.words)
                    .foregroundStyle(Palette.ink)
                if recognizing {
                    HStack(spacing: 6) {
                        ProgressView().controlSize(.small).tint(Palette.quiet)
                        Text(T("filing.recognizing")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    Text(T("filing.pages", d.pageCount) + " · " + T("filing.recognizedHere"))
                        .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.horizontal, 20).padding(.top, 8)
    }

    /// Titel-Bausteine aus dem erkannten Text (Art, Aussteller, Datum) zum Antippen.
    @ViewBuilder private var titleChips: some View {
        if !titleParts.isEmpty {
            FlowRow(spacing: 6) {
                ForEach(titleParts, id: \.self) { part in
                    let on = (draft?.title ?? "").contains(part)
                    Button {
                        toggleTitlePart(part)
                    } label: {
                        Text(on ? "✓ " + part : "+ " + part).font(Typo.text(14, .medium, .subheadline))
                            .foregroundStyle(on ? Palette.onInk : Palette.ink)
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(on ? Palette.ink : Palette.surface, in: Capsule())
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20).padding(.top, 6)
            .accessibilityElement(children: .contain)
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

    /// Die eine große Zahl: das gefundene Datum, darunter die Art der Frist (unsicher: in Rot).
    @ViewBuilder private func hero(_ d: FilingDraft) -> some View {
        if let dl = d.deadline {
            let unsure = dl.certainty == .likely
            VStack(alignment: .leading, spacing: 0) {
                Text(dl.date.numeric)
                    .font(Typo.hero(56))
                    .foregroundStyle(unsure ? Palette.warn : Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.4)
                Text(capitalized(dl.kind.label) + (unsure ? " · " + T("certainty.check") : ""))
                    .font(Typo.text(16, .semibold))
                    .foregroundStyle(unsure ? Palette.warn : Palette.quiet)
            }
            .padding(.horizontal, 20).padding(.top, 18)
            .accessibilityElement(children: .combine)
        }
    }

    /// Textauszug: Ort der Stelle, Zeilen davor, die gefundene Stelle in der Klammer, Zeile danach.
    @ViewBuilder private func excerpt(_ d: FilingDraft) -> some View {
        if let dl = d.deadline, let quote = dl.quote {
            let ctx = context(d, dl)
            VStack(alignment: .leading, spacing: 6) {
                Text(sourceLine(dl)).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                ForEach(Array(ctx.before.enumerated()), id: \.offset) { _, line in
                    Text(line).font(Typo.text(15)).foregroundStyle(Palette.sub).lineLimit(1)
                }
                QuoteBracket(text: quote, quoted: false, emphasized: true, accent: true)
                ForEach(Array(ctx.after.enumerated()), id: \.offset) { _, line in
                    Text(line).font(Typo.text(15)).foregroundStyle(Palette.sub).lineLimit(1)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .surfaceBox()
            .padding(.horizontal, 20).padding(.top, 14)
            .accessibilityElement(children: .combine)
        }
    }

    /// Bis zu zwei Zeilen vor und eine Zeile nach der Stelle (aus dem erkannten Text derselben Seite).
    private func context(_ d: FilingDraft, _ dl: Deadline) -> (before: [String], after: [String]) {
        guard let page = dl.page, let line = dl.line, page >= 1, page <= d.pageTexts.count else { return ([], []) }
        let lines = d.pageTexts[page - 1].components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
        let i = line - 1
        guard i >= 0, i < lines.count else { return ([], []) }
        let before = Array(lines[max(0, i - 2)..<i]).filter { !$0.isEmpty }
        let quote = dl.quote ?? ""
        var j = i + 1
        if j < lines.count, !lines[j].isEmpty, quote.contains(lines[j]) { j += 1 }
        let after: [String] = j < lines.count && !lines[j].isEmpty ? [lines[j]] : []
        return (before, after)
    }

    private func slip(_ d: FilingDraft) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            row(T("filing.kind"), divider: false) {
                Text(d.kind.title).lineLimit(1).minimumScaleFactor(0.7)
            } change: {
                Menu {
                    ForEach(DocKind.allCases) { kind in
                        Button(kind.title) {
                            touched.formUnion(["kind", "folder"])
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
                VStack(alignment: .leading, spacing: 3) {
                    Text(d.folder.title).font(Typo.fitting(d.folder.title, 17, inset: 160))
                    if d.folderCertainty == .likely {
                        TagChip(text: T("certainty.check"), color: Palette.warn)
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

            // Jede Fristart unter ihrem eigenen Namen (z. B. „Kündbar bis“), mit Sicherheit der Erkennung.
            row(d.deadline.map { capitalized($0.kind.label) } ?? T("filing.deadline")) {
                if let dl = d.deadline {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(dl.date.numeric).font(Typo.text(17, .semibold))
                            .foregroundStyle(dl.certainty == .likely ? Palette.warn : Palette.ink)
                        TagChip(text: certaintyShort(dl.certainty), color: dl.certainty == .likely ? Palette.warn : Palette.sub)
                    }
                } else if recognizing {
                    Text("…").foregroundStyle(Palette.sub)
                } else {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(T("deadline.enter")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.warn)
                        TagChip(text: T("deadlines.notFound"))
                    }
                }
            } change: {
                Button { editDeadline = true } label: { changeLabel }.buttonStyle(.plain)
            }

            // Erinnerung als eigene Zeile.
            if let dl = d.deadline {
                row(T("filing.remind")) {
                    Text(remindLine(dl))
                } change: {
                    Menu {
                        ForEach(Deadline.leadChoices(including: dl.leadDays), id: \.self) { days in
                            Button(leadText(days)) { draft?.deadline?.leadDays = days; draft?.deadline?.remind = true }
                        }
                        Button(T("remind.off")) { draft?.deadline?.remind = false }
                    } label: { changeLabel }
                }
            }
        }
        .surfaceBox()
        .padding(.horizontal, 20).padding(.top, 14)
    }

    private var changeLabel: some View {
        Text(T("common.change")).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.quiet)
            .lineLimit(1).fixedSize()
            .tapArea()
    }

    private func capitalized(_ s: String) -> String {
        s.prefix(1).uppercased() + String(s.dropFirst())
    }

    private func certaintyShort(_ c: Certainty) -> String {
        switch c {
        case .sure: return T("certainty.sureShort")
        case .likely: return T("certainty.check")
        case .manual: return T("certainty.manual")
        case .checked: return T("certainty.checked")
        }
    }

    /// Zeile der Angaben; bei großer Schrift steht die Beschriftung über dem Wert.
    private func row<V: View, C: View>(_ label: String, divider: Bool = true, @ViewBuilder value: () -> V,
                                       @ViewBuilder change: () -> C) -> some View {
        let stacked = typeSize >= .xxLarge
        let labelText = Text(label).font(Typo.text(15, .regular, .subheadline))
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
                    labelText.frame(width: 96, alignment: .leading)
                    value().font(Typo.text(17)).foregroundStyle(Palette.ink)
                    Spacer(minLength: 8)
                    change()
                }
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 13)
        .overlay(alignment: .top) {
            if divider { Rectangle().fill(Palette.hair).frame(height: 1).padding(.horizontal, 16) }
        }
    }

    /// Wann erinnert wird. Reicht der Vorlauf nicht mehr, steht hier der Tag, an dem es wirklich geschieht.
    private func remindLine(_ d: Deadline) -> String {
        guard d.remind, status != .off, status != .denied else { return T("remind.off") }
        guard let at = ReminderPlanner.date(for: d, docID: UUID()) else { return T("remind.tooLate") }
        let onTime = Calendar.current.isDate(at, inSameDayAs: d.reminderDate())
        return onTime ? T("remind.when", at.numeric, leadText(d.leadDays)) : at.numeric
    }

    /// Erst die PDF (sofort ansehbar und ablegbar), dann die Texterkennung; ihr Ergebnis füllt nur Felder,
    /// die der Nutzer nicht selbst geändert hat.
    private func process() async {
        guard draft == nil else { return }
        let source = self.source
        let made = await Task.detached(priority: .userInitiated) {
            (previews: source.previews(), pdf: source.pdfData(), count: source.pageCount)
        }.value
        guard draft == nil else { return }
        previews = made.previews
        let pdf = made.pdf, count = made.count
        let hint = store.docs.isEmpty ? Prefs.firstFolder() : nil
        draft = FilingDraft.make(pageTexts: [], pdf: pdf, pageCount: count, hint: hint)
        let texts = await source.texts()
        let fresh = FilingDraft.make(pageTexts: texts, pdf: pdf, pageCount: count, hint: hint)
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
        guard let d = draft, !isFiled else { return }
        // Was der Nutzer nicht selbst gesetzt hat, darf die Erkennung nach dem Ablegen noch füllen.
        let open = Doc.OpenField.allCases.filter { !touched.contains($0.rawValue) }
        var doc = Doc(title: d.title.isEmpty ? d.kind.title : d.title, kind: d.kind, folder: d.folder, personID: d.personID,
                      pageCount: d.pageCount, pageTexts: d.pageTexts, deadline: d.deadline, openFields: recognizing ? open : nil)
        // Frist selbst entfernt: Dieses Papier hat keine, also später nicht danach fragen.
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
            Task { [store] in
                await store.readText(of: saved.id)
                // Erst jetzt eine Frist gefunden: jetzt um Erlaubnis bitten, sonst bliebe die Erinnerung aus.
                if !hadDeadline, store.docs.first(where: { $0.id == saved.id })?.deadline?.remind == true {
                    await ReminderPlanner.askAndPlan(store: store)
                }
            }
        }
        Haptics.success()
        core.notePositiveMoment()
        if d.deadline?.remind == true {
            Task { [store] in await ReminderPlanner.askAndPlan(store: store) }
        }
        onClose()
    }
}

/// Wie lange vorher erinnert wird, z. B. „4 Wochen vorher“.
func leadText(_ days: Int) -> String {
    if days >= 60, days % 30 == 0 { return T("lead.months", days / 30) }
    return days % 7 == 0 ? T("lead.weeks", days / 7) : T("lead.days", days)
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
    @State private var kind: Deadline.Kind
    @State private var date: Date
    @State private var leadDays: Int
    @State private var remind: Bool

    init(deadline: Deadline?, suggestedKind: Deadline.Kind, onSave: @escaping (Deadline?) -> Void) {
        self.deadline = deadline
        self.onSave = onSave
        let kind = deadline?.kind ?? suggestedKind
        _kind = State(initialValue: kind)
        _date = State(initialValue: deadline?.date ?? Calendar.current.date(byAdding: .year, value: 1, to: .now) ?? .now)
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
                Section {
                    Toggle(T("filing.remind"), isOn: $remind)
                    if remind {
                        Picker(T("filing.remindLead"), selection: $leadDays) {
                            ForEach(Deadline.leadChoices(including: leadDays), id: \.self) { Text(leadText($0)).tag($0) }
                        }
                    }
                }
                if deadline != nil {
                    Button(T("deadline.remove"), role: .destructive) {
                        onSave(nil)
                        dismiss()
                    }
                }
            }
            .font(Typo.text(17))
            .tint(Palette.tab)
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
}
