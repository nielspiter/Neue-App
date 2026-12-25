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
    static func make(pageTexts: [String], unsure: Set<String> = [], pdf: Data, pageCount: Int, now: Date = .now, hint: Folder? = nil,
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
        let separator = " · "
        let used = title.components(separatedBy: separator).filter { !$0.isEmpty }
        if used.contains(name) { return title }
        guard used.allSatisfy({ parts.contains($0) }) else { return title + separator + name }
        return parts.filter { $0 == name || used.contains($0) }.joined(separator: separator)
    }
}

/// „Ablegen“: oben der Ausschnitt des Papiers mit der gefundenen Stelle in der Klammer, darunter groß das Datum, dann
/// Titel und Angaben als Zeilen (Art, Mappe, Person, Frist mit Sicherheit, Erinnerung). Ein Tipp auf „In „Wohnen“ ablegen“
/// bestätigt alles (Tipp 4 von 4, SOLL.md P2).
struct FilingView: View {
    let source: PageSource
    var expected: DocKind?
    let onClose: () -> Void

    @Environment(DocStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.scenePhase) private var scenePhase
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
    /// Unsicher gelesener Name eines Ausstellers.
    @State private var doubtful: String?
    @State private var checkName = false
    @State private var nameDone = false
    @Environment(\.openURL) private var openURL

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
        .task(id: scenePhase) { status = await ReminderStatus.current() }
        .sheet(isPresented: $checkName) {
            if let draft, let doubtful {
                NameSheet(name: doubtful, pdf: draft.pdf, page: page(of: doubtful, in: draft), onDone: useName)
                    .dynamicTypeSize(...Typo.largest)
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
                paper(d)
                hero(d)
                header(d)
                nameRow
                titleChips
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

    /// Oben das Papier selbst: der Ausschnitt mit der Fundstelle in der Klammer, sonst der Kopf der ersten Seite.
    @ViewBuilder private func paper(_ d: FilingDraft) -> some View {
        if let dl = d.deadline, let quote = dl.quote {
            VStack(alignment: .leading, spacing: 9) {
                QuoteSnippet(source: .draft(d.pdf), quote: quote, page: dl.page ?? 1, height: 150)
                Text(sourceLine(dl)).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20).padding(.top, 10)
        } else if let first = previews.first {
            Color.clear.frame(height: 190)
                .overlay(alignment: .top) { Image(uiImage: first).resizable().scaledToFill() }
                .background(Palette.sheet)
                .paperSheet()
                .padding(.horizontal, 20).padding(.top, 10)
                .accessibilityHidden(true)
        }
    }

    /// Titel (änderbar), Seitenzahl und Stand der Erkennung.
    private func header(_ d: FilingDraft) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            TextField(T("filing.titlePlaceholder"), text: Binding(
                get: { draft?.title ?? "" }, set: { draft?.title = $0.replacingOccurrences(of: "\n", with: " "); touched.insert("title") }), axis: .vertical)
                .font(Typo.fitting(d.title.isEmpty ? T("filing.titlePlaceholder") : d.title, 24, .semibold, .title2, inset: 40))
                .lineLimit(1...4)
                .textInputAutocapitalization(.words)
                .foregroundStyle(Palette.ink)
            HStack(spacing: 6) {
                if recognizing { ProgressView().controlSize(.small).tint(Palette.quiet) }
                Text(recognizing ? T("filing.recognizing") : T("filing.pages", d.pageCount) + " · " + T("filing.recognizedHere"))
                    .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 20).padding(.top, 22)
    }

    /// Ein Name, den die Erkennung nicht sicher gelesen hat: nicht angehakt, sondern zum Prüfen.
    @ViewBuilder private var nameRow: some View {
        if let doubtful, !nameDone {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("name.check")).font(Typo.text(14, .semibold, .subheadline)).foregroundStyle(Palette.warn)
                    Text(doubtful).font(Typo.text(17)).foregroundStyle(Palette.ink)
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Button { checkName = true } label: {
                    Text(T("name.open")).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
                        .lineLimit(1).fixedSize()
                        .padding(.horizontal, 16).frame(minHeight: 44)
                        .background(Palette.card, in: Capsule())
                        .overlay(Capsule().stroke(Palette.hair, lineWidth: 1))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("checkName")
            }
            .padding(.horizontal, 20).padding(.top, 12)
        }
    }

    /// Geprüfter Name kommt als Baustein nach der Art in den Titel; `nil` = ohne Namen ablegen.
    private func useName(_ name: String?) {
        nameDone = true
        guard var d = draft, let name, !name.isEmpty else { return }
        let at = titleParts.first == d.kind.title ? 1 : 0
        if !titleParts.contains(name) { titleParts.insert(name, at: min(at, titleParts.count)) }
        d.title = FilingDraft.title(d.title, adding: name, parts: titleParts)
        draft = d
        touched.insert("title")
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
            .padding(.horizontal, 20).padding(.top, 8)
            .accessibilityElement(children: .combine)
        }
    }

    private func page(of name: String, in d: FilingDraft) -> Int {
        (d.pageTexts.firstIndex { $0.contains(name) } ?? 0) + 1
    }

    private func slip(_ d: FilingDraft) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            row(T("filing.kind")) {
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
                    VStack(alignment: .leading, spacing: 3) {
                        Text(remindLine(dl))
                        if dl.remind, let hint = remindHint {
                            Text(hint).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                } change: {
                    if status == .off || status == .denied {
                        Button {
                            Task {
                                status = await ReminderPlanner.enable(status, store: store) {
                                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                                }
                            }
                        } label: {
                            Text(status == .off ? T("deadlines.turnOn") : T("deadlines.allow"))
                                .font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.quiet)
                                .lineLimit(1).fixedSize().tapArea()
                        }
                        .buttonStyle(.plain)
                    } else { Menu {
                        ForEach(Deadline.leadChoices(including: dl.leadDays), id: \.self) { days in
                            Button(leadText(days)) { draft?.deadline?.leadDays = days; draft?.deadline?.remind = true }
                        }
                        Button(T("remind.off")) { draft?.deadline?.remind = false }
                    } label: { changeLabel } }
                }
            }
        }
        .openRows()
        .padding(.top, 14)
    }

    /// Warum (noch) keine Erinnerung kommt.
    private var remindHint: String? {
        switch status {
        case .on, .off: return nil
        case .notAsked: return T("remind.asks")
        case .denied: return T("deadlines.notifDenied")
        }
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
        draft = FilingDraft.make(pageTexts: [], pdf: pdf, pageCount: count, hint: hint, expected: expected)
        let reading = await source.read()
        let texts = reading.texts
        let fresh = FilingDraft.make(pageTexts: texts, unsure: reading.unsure, pdf: pdf, pageCount: count, hint: hint, expected: expected)
        guard var d = draft else { return }
        d.pageTexts = texts
        if !touched.contains("kind") && !touched.contains("folder") {
            d.kind = fresh.kind
            d.folder = fresh.folder
            d.folderCertainty = fresh.folderCertainty
        }
        if !touched.contains("deadline") { d.deadline = fresh.deadline }
        let whole = texts.joined(separator: "\n")
        titleParts = Classifier.titleParts(text: whole, kind: d.kind, unsure: reading.unsure)
        doubtful = Classifier.unsureIssuer(in: whole, unsure: reading.unsure)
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

/// Unsicher gelesenen Namen prüfen: oben die Stelle im Papier, darunter, was gelesen wurde, zum Verbessern.
struct NameSheet: View {
    let name: String
    let pdf: Data
    let page: Int
    let onDone: (String?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var text: String

    init(name: String, pdf: Data, page: Int, onDone: @escaping (String?) -> Void) {
        self.name = name
        self.pdf = pdf
        self.page = page
        self.onDone = onDone
        _text = State(initialValue: name)
    }

    private var clean: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("name.title")).font(Typo.fitting(T("name.title"), 24, .semibold, .title2, inset: 40)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                QuoteSnippet(source: .draft(pdf), quote: name, page: page).padding(.top, 18)
                TextField(T("name.title"), text: $text)
                    .font(Typo.text(20, .medium)).foregroundStyle(Palette.ink)
                    .textInputAutocapitalization(.words).autocorrectionDisabled()
                    .submitLabel(.done)
                    .padding(.vertical, 12)
                    .overlay(alignment: .bottom) { Rectangle().fill(Palette.ink).frame(height: 1.5) }
                    .padding(.top, 20)
                    .accessibilityIdentifier("nameField")
                Button(T("name.use")) { finish(clean) }
                    .buttonStyle(.slab).disabled(clean.isEmpty)
                    .padding(.top, 24)
                Button { finish(nil) } label: {
                    Text(T("name.skip")).font(Typo.text(16, .medium)).foregroundStyle(Palette.quiet)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
            .padding(.horizontal, 20).padding(.top, 30).padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Palette.paper.ignoresSafeArea())
        .presentationDetents([.height(440), .large])
        .presentationBackground(Palette.paper)
        .presentationDragIndicator(.visible)
    }

    private func finish(_ name: String?) {
        onDone(name)
        dismiss()
    }
}

/// Frist eintragen, prüfen oder ändern.
struct DeadlineEditor: View {
    let deadline: Deadline?
    let onSave: (Deadline?) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(DocStore.self) private var store
    /// `nil` = noch nicht bekannt.
    @State private var status: ReminderStatus?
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
                reminderSection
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
        .task(id: scenePhase) { status = await ReminderStatus.current() }
    }

    /// Ein Schalter steht hier nur, wenn Erinnerungen auch kommen dürfen; sonst der eine Schritt dorthin.
    @ViewBuilder private var reminderSection: some View {
        if let status, status == .off || status == .denied {
            Section {
                Text(T("deadlines.off"))
                Button(status == .off ? T("deadlines.turnOn") : T("camera.settings")) {
                    Task {
                        self.status = await ReminderPlanner.enable(status, store: store) {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                    }
                }
            } footer: {
                if status == .denied { Text(T("deadlines.notifDenied")) }
            }
        } else {
            Section {
                Toggle(T("filing.remind"), isOn: $remind)
                if remind {
                    Picker(T("filing.remindLead"), selection: $leadDays) {
                        ForEach(Deadline.leadChoices(including: leadDays), id: \.self) { Text(leadText($0)).tag($0) }
                    }
                }
            } footer: {
                if remind, status == .notAsked { Text(T("remind.asks")) }
            }
        }
    }
}
