import SwiftUI
import PhotoCore

/// Prüfung nach dem Foto: je unsicherer Angabe ein Schirm („Stimmt die Uhrzeit?“) mit der Stelle aus dem Brief, dann „Wer geht zum
/// Elternabend?“, zuletzt die Übersicht. Erst dort trägt der Knopf die Termine in den Plan ein; vorher ist nichts gespeichert.
struct DocumentReviewView: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage
    let analysis: DocumentAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    let onDone: () -> Void

    /// Ein Frage-Schirm.
    private struct Question: Hashable {
        enum Kind { case value, attendance }
        let draft: UUID
        let kind: Kind
    }

    @State private var drafts: [EventDraft] = []
    @State private var questions: [Question] = []
    /// Nummer der Frage; gleich der Anzahl = Übersicht.
    @State private var position = 0
    @State private var loaded = false
    @State private var editing: EventDraft?
    @State private var expenseDraft: ReceiptDraft?
    @State private var expenseSaved = false
    @State private var showPhoto = false
    @State private var confirmDiscard = false

    var body: some View {
        VStack(spacing: 0) {
            if position < questions.count { bar }
            page.id(position)
        }
        .pageBackground()
        .sheet(item: $editing) { draft in
            DraftSheet(draft: draft) { apply($0) }.environment(store)
        }
        .sheet(item: $expenseDraft) { draft in
            ExpenseEditor(expense: draft.expense, isNew: true, receipt: image, needsDay: draft.needsDay, foreign: draft.foreign,
                          onSaved: { expenseSaved = true })
                .environment(store)
        }
        .sheet(isPresented: $showPhoto) { PhotoSheet(image: image, wasSent: !isDemo, onRetake: onRetake) }
        .confirmationDialog(T("review.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
            Button(T("review.discard"), role: .destructive, action: onDone)
            Button(T("common.cancel"), role: .cancel) {}
        }
        .onAppear(perform: load)
    }

    @ViewBuilder
    private var page: some View {
        if position < questions.count, let index = drafts.firstIndex(where: { $0.id == questions[position].draft }) {
            switch questions[position].kind {
            case .value:
                ValueQuestion(draft: drafts[index], image: image, showsSample: showsSample, onPhoto: { showPhoto = true },
                              onChange: { edit(drafts[index]) }, onSkip: next) {
                    Haptics.tick()
                    drafts[index].confirm()
                    next()
                }
            case .attendance:
                AttendanceQuestion(draft: $drafts[index], onNext: next)
            }
        } else {
            overview
        }
    }

    private var bar: some View {
        FlowBar(leading: position > 0 ? .back : .close, title: T("review.step", "\(position + 1)", "\(questions.count)"),
                onLeading: { if position > 0 { position -= 1 } else { close() } })
    }

    /// Das Beispiel zeigt nur, wie es geht: Es landet nie im eigenen Plan. Bildschirmfotos zeigen den echten Ablauf.
    private var showsSample: Bool { isDemo && !UserDefaults.standard.bool(forKey: "shotScan") }

    // MARK: Ablauf

    private func load() {
        guard !loaded else { return }
        loaded = true
        let child = EventDraft.matchingChild(in: ([analysis.title] + analysis.events.map { $0.title + " " + $0.quote })
            .joined(separator: " "), children: store.data.children)
        drafts = analysis.events.map { event in
            var draft = EventDraft(event, today: store.today)
            if let child { draft.childIDs = [child] }
            return draft
        }
        questions = drafts.filter(\.unsure).map { Question(draft: $0.id, kind: .value) }
            + drafts.filter(\.isForParents).map { Question(draft: $0.id, kind: .attendance) }
        prepareScreenshot()
    }

    /// Nur für automatische Bildschirmfotos (`-shotReview 2` = zweite Frage, 3 = Übersicht), mit beantworteten Fragen davor.
    private func prepareScreenshot() {
        let shot = UserDefaults.standard.integer(forKey: "shotReview")
        guard shot > 1 else { return }
        for index in drafts.indices {
            if drafts[index].unsure { drafts[index].confirm() }
            if drafts[index].isForParents { drafts[index].attendance = .me }
        }
        position = min(shot - 1, questions.count)
    }

    /// Weiter zur nächsten Frage. Wer hingeht, wird nur zu geprüften Terminen gefragt.
    private func next() {
        var target = position + 1
        while target < questions.count, questions[target].kind == .attendance,
              drafts.first(where: { $0.id == questions[target].draft })?.unsure == true {
            target += 1
        }
        position = target
    }

    /// Wer einen ungeprüften Termin öffnet und sichert, will ihn eintragen.
    private func edit(_ draft: EventDraft) {
        var open = draft
        if open.unsure { open.selected = true }
        editing = open
    }

    /// Geänderte Angaben gelten als geprüft.
    private func apply(_ changed: EventDraft) {
        guard let index = drafts.firstIndex(where: { $0.id == changed.id }) else { return }
        drafts[index] = changed
        drafts[index].confirm()
        drafts[index].selected = changed.selected
        if position < questions.count { next() }
    }

    /// Ginge beim Schließen etwas aus dem Foto verloren? Dann erst fragen: Das Foto müsste neu ausgewertet werden.
    nonisolated static func losesResult(isDemo: Bool, events: Int, hasExpense: Bool, expenseSaved: Bool) -> Bool {
        !isDemo && (events > 0 || (hasExpense && !expenseSaved))
    }

    private func close() {
        let lost = Self.losesResult(isDemo: isDemo, events: drafts.count, hasExpense: analysis.proposedExpense(children: [], today: store.today) != nil,
                                    expenseSaved: expenseSaved)
        if lost { confirmDiscard = true } else { onDone() }
    }

    // MARK: Übersicht

    private var overview: some View {
        let proposal = analysis.receiptDraft(children: store.data.children, today: store.today, shares: store.data.categoryShares ?? [:],
                                             own: Money2.currency)
        // Bei größter Schrift steht nur der Hauptknopf fest, „Brief ansehen“ und der Hinweis rollen mit.
        let large = typeSize.isAccessibilitySize
        return FooterPage(isPinned: true) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    if showsSample { SampleTag() }
                    TitleBar(title: foundTitle, onClose: { close() })
                    Text(T("review.check"))
                        .font(Style.text(.subheadline))
                        .foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Style.gutter)
                if !drafts.isEmpty {
                    LetterEvents(drafts: drafts, letterTitle: analysis.title) { edit($0) }
                }
                VStack(alignment: .leading, spacing: 18) {
                    // Nur wo die Termine wirklich in den Plan gehen, nicht beim Beispiel.
                    if !drafts.isEmpty, !isDemo { ReminderToggle() }
                    if let proposal { expenseCard(proposal) }
                    if !analysis.note.isEmpty {
                        Text(analysis.note)
                            .font(Style.text(.footnote))
                            .foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, proposal == nil && analysis.note.isEmpty && (drafts.isEmpty || isDemo) ? 0 : 18)
                if large {
                    VStack(alignment: .leading, spacing: 10) {
                        pendingText
                        originalButton
                    }
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 18)
                }
            }
            .padding(.top, 8)
        } footer: {
            if !large { originalButton }
            Button(action: save) { Text(saveTitle) }.buttonStyle(.ink)
            if !large { pendingText.multilineTextAlignment(.center) }
        }
    }

    private var originalButton: some View {
        TextButton(T("review.original")) { showPhoto = true }.frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var pendingText: some View {
        if let pending = pendingNote {
            Text(pending)
                .font(Style.text(.footnote))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// „Drei Termine aus dem Brief“
    private var foundTitle: String {
        switch drafts.count {
        case 0: return analysis.title
        case 1: return T("review.found.single")
        default: return T("review.found" + Plural.suffix(drafts.count, language: LanguageSettings.effectiveCode),
                          Fmt.countWord(drafts.count))
        }
    }

    private var saveTitle: String {
        let take = EventDraft.counts(drafts).take
        if showsSample || take == 0 { return T("review.close") }
        return take == drafts.count ? T("review.save.all") : TN("review.save", take)
    }

    /// „Der Elternabend wird noch nicht eingetragen.“ – solange etwas ungeprüft ist.
    private var pendingNote: String? {
        let open = drafts.filter(\.unsure)
        guard let first = open.first else { return nil }
        return open.count == 1 ? T("review.pending.one", first.title) : TN("review.pending.many", open.count)
    }

    /// Sichert nur geprüfte, angehakte Termine.
    private func save() {
        guard !isDemo else {
            onDone()
            return
        }
        let events = drafts.filter(\.isReady).map(\.event)
        if !events.isEmpty {
            store.update { $0.events.append(contentsOf: events) }
            Haptics.success()
        }
        onDone()
    }

    // MARK: Ausgabe

    private func expenseCard(_ draft: ReceiptDraft) -> some View {
        let expense = draft.expense
        let category = T("category.\(expense.category.rawValue)")
        return VStack(alignment: .leading, spacing: 8) {
            FieldLabel(T("review.expense"))
            Text(expense.title).font(Style.text(.body, weight: .semibold)).foregroundStyle(Style.ink)
            Text(draft.foreign.map { Money2.format($0.cents, currency: $0.code) } ?? Money2.format(expense.amountCents))
                .font(Style.number(.title2, weight: .semibold)).foregroundStyle(Style.ink)
            Text(draft.needsDay ? category : Fmt.day(expense.day) + ", " + category)
                .font(Style.text(.subheadline)).foregroundStyle(Style.mute)
            if analysis.expense.uncertain {
                warning(analysis.expense.uncertainReason.isEmpty ? T("review.uncertain") : analysis.expense.uncertainReason)
            }
            if draft.needsDay { warning(T("review.nodate")) }
            if let foreign = draft.foreign { warning(T("review.currency", foreign.code, Money2.currency)) }
            if isDemo {
                EmptyView()
            } else if expenseSaved {
                Label(T("review.expense.saved"), systemImage: "checkmark").font(Style.text(.subheadline)).foregroundStyle(Style.ink)
            } else {
                Button(T("review.expense.check")) { expenseDraft = draft }.buttonStyle(.smallInk)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .softBox()
    }

    private func warning(_ text: String) -> some View {
        Label(text, systemImage: "exclamationmark.triangle")
            .font(Style.text(.subheadline, weight: .semibold))
            .foregroundStyle(Style.alert)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// „Stimmt die Uhrzeit?“: oben die Stelle aus dem Brief, darunter der gelesene Wert groß.
private struct ValueQuestion: View {
    let draft: EventDraft
    let image: UIImage
    let showsSample: Bool
    let onPhoto: () -> Void
    let onChange: () -> Void
    let onSkip: () -> Void
    let onConfirm: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var scaledValue: CGFloat = 118

    /// Suche nach der Stelle auf dem Foto.
    private enum Search: Equatable {
        case running, missing
        case found(LetterCut)
    }

    @State private var search = Search.running
    /// Die Suche dauert: Bis sie fertig ist, steht das Foto mit dem gelesenen Satz da, nie eine leere Fläche.
    @State private var isSlow = false
    /// Höhe der Seite; 0 = noch nicht gemessen.
    @State private var room: CGFloat = 0

    private var large: Bool { typeSize.isAccessibilitySize }
    /// Breite des Ausschnitts in Zeilenhöhen: Bei großer Schrift nur die Wörter um die Angabe, dafür doppelt so groß.
    private var reach: Int { large ? 12 : 25 }
    /// Zeilen über und unter der Angabe: Wo unter der Frage viel frei bliebe, ist mehr vom Brief zu sehen.
    private var lines: Int { room >= 640 && typeSize <= .xLarge ? 2 : 1 }
    /// Die Stelle noch einmal groß darunter; bei großer Schrift ist der Ausschnitt selbst schon groß.
    private var closeReach: Int? { large ? nil : 10 }
    private var valueSize: CGFloat { min(scaledValue, 128) }

    var body: some View {
        FooterPage(isPinned: true) {
            VStack(alignment: .leading, spacing: 0) {
                if showsSample { SampleTag().padding(.horizontal, Style.gutter).padding(.bottom, 8) }
                letter
                ScreenTitle(title)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 24)
                value
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Style.gutter)
            }
            .padding(.top, 8)
        } footer: {
            if draft.missingDay {
                Button(T("review.enter.day"), action: onChange).buttonStyle(.ink)
                Button(T("review.skip"), action: onSkip).buttonStyle(.soft)
            } else {
                ButtonPair {
                    Button(T("common.edit"), action: onChange).buttonStyle(.soft)
                } second: {
                    Button(T("review.right"), action: onConfirm).buttonStyle(.ink)
                }
            }
        }
        .background {
            GeometryReader { proxy in
                Color.clear.onChange(of: proxy.size.height, initial: true) { _, height in
                    // Nur einmal: Sonst spränge der Ausschnitt.
                    if room == 0 { room = height }
                }
            }
        }
    }

    private var title: String {
        if draft.missingDay { return T("review.question.noday") }
        return draft.hasTime ? T("review.question.time") : T("review.question.day")
    }

    /// Die markierte Stelle aus dem Brief; Antippen zeigt das ganze Foto. Nicht gefunden: kleines Foto mit dem gelesenen Satz.
    private var letter: some View {
        Button(action: onPhoto) {
            switch search {
            case .running:
                quoteBox
                    .opacity(isSlow ? 1 : 0)
                    .frame(minHeight: large ? 88 : lines > 1 ? 280 : 150, alignment: .top)
            case .found(let cut): LetterCutout(cut: cut)
            case .missing: quoteBox
            }
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .accessibilityLabel(draft.quote.isEmpty ? T("review.original") : T("review.quote.label") + ": " + draft.quote)
        .accessibilityHint(T("review.original"))
        .task {
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.2)) { isSlow = true }
        }
        .task(id: room) {
            guard room > 0 else { return }
            let cut = await LetterFinder.find(in: image, quote: draft.quote, pattern: LetterFinder.pattern(draft),
                                              language: LanguageSettings.effectiveCode, reach: reach, lines: lines,
                                              closeReach: closeReach)
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.2)) { search = cut.map(Search.found) ?? .missing }
        }
    }

    private var quoteBox: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 72, height: 96)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            VStack(alignment: .leading, spacing: 6) {
                if !draft.quote.isEmpty {
                    Text(Self.marked(draft)).font(Style.text(.body)).foregroundStyle(Style.ink)
                }
                Text(T("review.original")).font(Style.text(.subheadline, weight: .semibold)).foregroundStyle(Style.ink).underline()
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Style.gutter)
        .background(Style.soft)
    }

    /// Der gelesene Wert, der Termin, der Tag und der Grund; jede Angabe ist eine eigene Zeile.
    private var value: some View {
        Group {
            if !draft.missingDay {
                Text(draft.hasTime ? Fmt.time(draft.minutes) : Fmt.dayMonth(draft.day))
                    // Eine einzelne Zahl, die nicht zählt: echte Ziffernbreiten, sonst klafft „1 9“.
                    .font(.system(size: valueSize, weight: .light))
                    .tracking(-valueSize * 0.03)
                    .padding(.leading, -6)
                    .lineLimit(1)
                    .minimumScaleFactor(0.35)
            }
            Text(draft.title).font(Style.text(.body, weight: .semibold)).padding(.top, draft.missingDay ? 14 : 6)
            if !draft.missingDay {
                Text(Fmt.dayLong(draft.day)).font(Style.text(.body)).foregroundStyle(Style.mute).padding(.top, 2)
            }
            if let reason = draft.uncertainReason, reason != T("review.uncertain") {
                Text(reason)
                    .font(Style.text(.subheadline))
                    .foregroundStyle(Style.mute)
                    .padding(.top, 10)
            }
        }
        .foregroundStyle(Style.ink)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Zitat mit hervorgehobener Uhrzeit, falls sie darin vorkommt.
    static func marked(_ draft: EventDraft) -> AttributedString {
        var quote = AttributedString(T("review.quote", draft.quote))
        guard draft.hasTime else { return quote }
        for candidate in [Fmt.time(draft.minutes), "\(draft.minutes / 60)"] {
            if let range = quote.range(of: candidate) {
                quote[range].underlineStyle = Text.LineStyle(pattern: .solid, color: Style.ink)
                quote[range].font = Style.text(.body, weight: .semibold)
                break
            }
        }
        return quote
    }
}

/// „Wer geht zum Elternabend?“: zwei Häuser als Tasten, darunter „Beide“ und „Noch offen“.
private struct AttendanceQuestion: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var draft: EventDraft
    let onNext: () -> Void

    var body: some View {
        let height: CGFloat = typeSize.isAccessibilitySize ? 170 : 226
        FooterPage {
            VStack(alignment: .leading, spacing: 8) {
                ScreenTitle(T("review.attend.title"))
                Text(detail)
                    .font(Style.text(.body))
                    .foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 8)
            HStack(spacing: 12) {
                house(.me, name: T("bar.me"), height: height)
                house(.other, name: store.name(.other), height: height)
            }
            .frame(height: height)
            .padding(.horizontal, Style.gutter)
            .padding(.top, 36)
            GroundLine()
            ButtonPair {
                choice(.both, T("review.attend.both"))
            } second: {
                choice(.open, T("review.attend.open"))
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 24)
        } footer: {
            Button(T("common.next"), action: onNext).buttonStyle(.ink)
        }
    }

    /// „Donnerstag, 18. März, 19:00. Leo und Mia sind an dem Abend bei Jana.“
    private var detail: String {
        var when = Fmt.dayLong(draft.day)
        if draft.hasTime { when += ", " + Fmt.time(draft.minutes) }
        guard let calculator = store.calculator, draft.day >= calculator.firstDay else { return Fmt.sentence(when) }
        let kids = store.childNames
        let place = store.place(calculator.caretaker(on: draft.day))
        let key = kids.count == 1 ? "review.attend.where.one" : "review.attend.where.many"
        return Fmt.sentence(when) + " " + Fmt.capitalized(T(key, kids.isEmpty ? T("today.kids") : Fmt.list(kids), place))
    }

    private func isOn(_ role: ParentRole) -> Bool {
        draft.attendance == .both || draft.attendance.role == role
    }

    private func house(_ role: ParentRole, name: String, height: CGFloat) -> some View {
        let on = isOn(role)
        return Button {
            Haptics.tick()
            draft.attendance = role == .me ? .me : .other
        } label: {
            HouseBody(role: role, roof: height * 0.34, edge: 11, isPlanned: !on)
                .overlay(alignment: .top) {
                    VStack(spacing: 14) {
                        Text(name).font(.system(size: 24, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.6)
                            .foregroundStyle(on ? Style.onHome(role) : Style.ink)
                        Image(systemName: on ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 42, weight: on ? .regular : .light))
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(on ? Style.onInk : Style.ink, Style.ink)
                    }
                    .padding(.horizontal, 10)
                    .padding(.top, height * 0.38)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(name)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func choice(_ value: Attendance, _ title: String) -> some View {
        let on = draft.attendance == value
        return Button(title) {
            Haptics.tick()
            draft.attendance = value
        }
        .buttonStyle(.soft)
        .overlay {
            if on { RoundedRectangle(cornerRadius: Style.buttonHeight / 2, style: .continuous).strokeBorder(Style.ink, lineWidth: 2) }
        }
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// Die gefundenen Termine. Liegen sie nah genug beisammen, steht jeder mit einer Linie auf dem Dach des Zuhauses, in dem die Kinder
/// an dem Tag schlafen. Sonst, und immer bei großer Schrift, sind es Zeilen; die Straße darunter gibt es, wenn sie passt.
private struct LetterEvents: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .body) private var rowHeight: CGFloat = 78
    let drafts: [EventDraft]
    let letterTitle: String
    let onEdit: (EventDraft) -> Void
    /// Die Linien wachsen einmal, wenn die Seite erscheint.
    @State private var isGrown = false

    private let look = StreetLook.letter

    var body: some View {
        let dated = drafts.filter { !$0.missingDay }.sorted { $0.day < $1.day }
        let range = store.calculator.flatMap { LetterStreet.range(of: dated.map(\.day), calculator: $0) }
        VStack(alignment: .leading, spacing: 0) {
            if let calculator = store.calculator, let range, dated.count == drafts.count, typeSize < .xxxLarge,
               LetterStreet.hasRoom(for: dated.map(\.day), in: range) {
                flags(dated, range: range, calculator: calculator)
            } else {
                VStack(spacing: 0) {
                    ForEach(drafts) { row($0) }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 14)
                if let calculator = store.calculator, let range, !typeSize.isAccessibilitySize {
                    street(range, calculator: calculator, days: dated.map(\.day), top: 28) { _, _ in EmptyView() }
                }
            }
        }
        .onAppear { isGrown = true }
    }

    // MARK: Auf dem Dach

    private func flags(_ dated: [EventDraft], range: DayRange, calculator: PlanCalculator) -> some View {
        let top = rowHeight * CGFloat(dated.count) - 14
        return street(range, calculator: calculator, days: dated.map(\.day), top: top) { layout, width in
            ZStack(alignment: .topLeading) {
                ForEach(dated.indices, id: \.self) { index in
                    flag(dated[index], index: index, night: range.start.days(until: dated[index].day), layout: layout, width: width, top: top)
                }
            }
        }
        .padding(.top, 22)
    }

    private func flag(_ draft: EventDraft, index: Int, night: Int, layout: StreetLayout, width: CGFloat, top: CGFloat) -> some View {
        let x = layout.centers[night]
        let y = rowHeight * CGFloat(index)
        let length = max(top + look.height - (layout.roofLine(at: night, look: look) ?? 0) - y, 0)
        let delay = reduceMotion ? 0 : 0.12 * Double(index)
        return ZStack(alignment: .topLeading) {
            FlagLine(isDashed: draft.unsure)
                .scaleEffect(x: 1, y: isGrown || reduceMotion ? 1 : 0, anchor: .bottom)
                .frame(width: 9, height: length)
                .offset(x: x - 4.5, y: y)
                .opacity(draft.isReady || draft.unsure ? 1 : 0.35)
                .accessibilityHidden(true)
            Button { onEdit(draft) } label: {
                HStack(spacing: 6) {
                    EventWords(draft: draft, letterTitle: letterTitle, isShort: true)
                    RowArrow()
                }
                .frame(width: max(width - x - 14, 0), alignment: .topLeading)
                .frame(minHeight: Style.tap, alignment: .topLeading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("common.edit"))
            .offset(x: x + 14, y: y - 3)
        }
        .opacity(isGrown ? 1 : 0)
        .animation(.easeOut(duration: 0.35).delay(delay), value: isGrown)
    }

    // MARK: Als Zeilen

    private func row(_ draft: EventDraft) -> some View {
        Button { onEdit(draft) } label: {
            HStack(spacing: 10) {
                EventWords(draft: draft, letterTitle: letterTitle, isShort: false)
                RowArrow()
            }
            .padding(.vertical, 10)
            .frame(minHeight: Style.rowHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("common.edit"))
        .rowRule()
    }

    // MARK: Straße

    /// Straße mit `top` Platz darüber und den Tagen darunter; Tage mit Termin im schwarzen Kreis.
    private func street<Above: View>(_ range: DayRange, calculator: PlanCalculator, days: [CivilDay], top: CGFloat,
                                     @ViewBuilder above: @escaping (StreetLayout, CGFloat) -> Above) -> some View {
        let names = store.houseNames
        return VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .top) {
                GroundLine().padding(.top, top + look.height)
                GeometryReader { proxy in
                    let layout = StreetLayout(runs: RangeBand.runs(calculator, range), width: proxy.size.width, look: look)
                    ZStack(alignment: .topLeading) {
                        Street(layout: layout, look: look, names: names, lit: lit(range, calculator: calculator)).padding(.top, top)
                        above(layout, proxy.size.width)
                    }
                }
                .padding(.horizontal, Style.gutter)
            }
            .frame(height: top + look.height + Style.ground)
            Text(months(range))
                .font(Style.text(.subheadline, weight: .semibold))
                .foregroundStyle(Style.ink)
                .padding(.horizontal, Style.gutter)
                .padding(.top, 10)
            GeometryReader { proxy in
                DayRow(days: range.days, layout: StreetLayout(runs: RangeBand.runs(calculator, range), width: proxy.size.width, look: look),
                       marked: days)
            }
            .frame(height: DayRow.height)
            .padding(.horizontal, Style.gutter)
        }
    }

    private func lit(_ range: DayRange, calculator: PlanCalculator) -> Int? {
        LitNight.day(calculator, today: store.today).flatMap { range.contains($0) ? range.start.days(until: $0) : nil }
    }

    /// „März“ oder „März, April“
    private func months(_ range: DayRange) -> String {
        let first = Fmt.capitalized(Fmt.monthName(range.start))
        return range.start.month == range.end.month ? first : first + ", " + Fmt.capitalized(Fmt.monthName(range.end))
    }
}

/// Welche Tage die Straße unter den Terminen zeigt.
enum LetterStreet {
    /// Die ganzen Aufenthalte vom ersten bis zum letzten Termin, höchstens 14 Nächte; sonst nil.
    static func range(of days: [CivilDay], calculator: PlanCalculator) -> DayRange? {
        guard let first = days.min(), let last = days.max(), first >= calculator.firstDay else { return nil }
        let start = RangeBand.stay(calculator, around: first, limit: 14).start
        let end = RangeBand.stay(calculator, around: last, limit: 14).end
        guard start.days(until: end) < 14 else { return nil }
        // Rechts vom letzten Termin braucht sein Name Platz: Der nächste Aufenthalt kommt dazu, wenn er noch passt.
        guard !hasRoom(for: days, in: DayRange(start, end)) else { return DayRange(start, end) }
        let next = RangeBand.stay(calculator, around: end.adding(days: 1), limit: 14).end
        return DayRange(start, start.days(until: next) < 14 ? next : end)
    }

    /// Höchstens drei Termine an verschiedenen Tagen, der letzte nicht zu weit rechts.
    static func hasRoom(for days: [CivilDay], in range: DayRange) -> Bool {
        guard let last = days.max(), days.count <= 3, Set(days).count == days.count else { return false }
        return (CGFloat(range.start.days(until: last)) + 0.5) / CGFloat(range.count) <= 0.58
    }
}

/// Senkrechte Linie mit Punkt am Dach; gestrichelt = noch nicht geprüft.
private struct FlagLine: View {
    let isDashed: Bool

    var body: some View {
        GeometryReader { proxy in
            Path { path in
                path.move(to: CGPoint(x: proxy.size.width / 2, y: 0))
                path.addLine(to: CGPoint(x: proxy.size.width / 2, y: proxy.size.height))
            }
            .stroke(Style.ink, style: StrokeStyle(lineWidth: 1.8, dash: isDashed ? [5, 4] : []))
        }
        .overlay(alignment: .bottom) { Circle().fill(Style.ink).frame(width: 9, height: 9).offset(y: 4.5) }
    }
}

/// Titel mit Uhrzeit, darunter alles Weitere aus dem Brief. `isShort`: ohne die Angaben, die schon die Straße zeigt.
private struct EventWords: View {
    @Environment(DataStore.self) private var store
    let draft: EventDraft
    let letterTitle: String
    let isShort: Bool

    var body: some View {
        let isOff = !draft.isReady && !draft.unsure
        VStack(alignment: .leading, spacing: 2) {
            Text(headline)
                .font(Style.text(isShort ? .title3 : .body, weight: .semibold))
                .foregroundStyle(isOff ? Style.mute : Style.ink)
                .strikethrough(isOff)
            if !detail.isEmpty {
                Text(detail).font(Style.text(.subheadline)).foregroundStyle(draft.unsure ? Style.alert : Style.mute)
            }
        }
        .lineLimit(isShort ? 2 : nil)
        .minimumScaleFactor(isShort ? 0.75 : 1)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: !isShort)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([Fmt.dayLong(draft.day), headline, detail].filter { !$0.isEmpty }.joined(separator: ", "))
    }

    private var parts: (title: String, extra: String) { EventDraft.split(draft.title, letter: letterTitle) }

    private var headline: String {
        let title = isShort ? parts.title : draft.title
        return draft.hasTime ? title + ", " + Fmt.time(draft.minutes) : title
    }

    /// Kurz: „8 € Eintritt, Brotzeit, Regenjacke“. Als Zeile auch Tag, Kinder und wo sie an dem Tag sind.
    private var detail: String {
        guard !draft.missingDay else { return T("review.nodate") }
        // Die Straße zeigt nur den ersten Tag, mehrere Tage stehen darum immer dabei.
        var result = isShort && draft.range.count == 1 ? [] : [Fmt.daysBrief(draft.range)]
        if draft.unsure { return (result + [T("review.unsure.tag")]).joined(separator: ", ") }
        if !draft.selected { return (result + [T("review.notselected")]).joined(separator: ", ") }
        if !isShort {
            let kids = store.data.childNames(of: draft.event)
            if !kids.isEmpty { result.append(Fmt.list(kids)) }
        }
        result += draft.bringWithCost
        if let going = EventText.attending(draft.event, other: store.name(.other)) {
            result.append(result.isEmpty ? Fmt.capitalized(going) : going)
        }
        if isShort, !parts.extra.isEmpty { result.append(parts.extra) }
        if !isShort, let calculator = store.calculator, draft.day >= calculator.firstDay {
            result.append(T("review.kids.at", store.place(calculator.caretaker(on: draft.day))))
        }
        return result.joined(separator: ", ")
    }
}

/// Termin aus dem Brief ändern. Sichern bestätigt die Angaben.
private struct DraftSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var draft: EventDraft
    let onSave: (EventDraft) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("review.field.title"), text: $draft.title, axis: .vertical)
                    DayPicker(title: T("review.field.day"), day: Binding(get: { draft.day }, set: { new in
                        // Der letzte Tag wandert mit, wenn der erste dahinter gelegt wird.
                        if draft.range.end <= new { draft.endDay = nil }
                        draft.day = new
                    }))
                    DayPicker(title: T("swap.end"), day: Binding(get: { draft.range.end }, set: { new in
                        draft.endDay = new > draft.day ? new : nil
                    }))
                    Toggle(T("review.field.hastime"), isOn: $draft.hasTime).tint(Style.toggleOn)
                    if draft.hasTime { MinutesPicker(title: T("review.field.time"), minutes: $draft.minutes) }
                } footer: {
                    if !draft.quote.isEmpty { Text(T("review.quote", draft.quote)) }
                }
                Section { Toggle(T("review.take"), isOn: $draft.selected).tint(Style.toggleOn) }
                Section {
                    Picker(T("review.attendance"), selection: $draft.attendance) {
                        ForEach(Attendance.allCases, id: \.self) { Text(label($0)).tag($0) }
                    }
                    ChildToggles(selection: Binding(
                        get: { draft.childIDs.isEmpty ? nil : draft.childIDs },
                        set: { draft.childIDs = $0 ?? [] }
                    ))
                }
            }
            .navigationTitle(T("today.stamp.event"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) {
                        onSave(draft)
                        dismiss()
                    }
                    .disabled(draft.title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func label(_ value: Attendance) -> String {
        switch value {
        case .open: return T("review.attend.open")
        case .me: return T("bar.me")
        case .other: return store.name(.other)
        case .both: return T("review.attend.both")
        }
    }
}

/// Wer zu einem Termin geht.
enum Attendance: String, CaseIterable, Sendable {
    case open, me, other, both

    var role: ParentRole? {
        switch self {
        case .me: return .me
        case .other: return .other
        case .open, .both: return nil
        }
    }
}

/// Bearbeitbarer Vorschlag für einen Termin.
struct EventDraft: Identifiable {
    let id = UUID()
    var title: String
    var day: CivilDay
    /// Letzter Tag bei mehreren Tagen; nil = nur `day`.
    var endDay: CivilDay?
    var hasTime: Bool
    var minutes: Int
    var endMinutes: Int?
    var bring: [String]
    /// Kosten laut Brief (z. B. 8 € mitgeben), in Cent.
    var cost: Int?
    var quote: String
    /// Grund, falls Datum, Uhrzeit oder Betrag unsicher gelesen wurde.
    var uncertainReason: String?
    var attendance: Attendance = .open
    /// Termin nur für Eltern (Elternabend): Dann fragt die App, wer hingeht.
    var isForParents = false
    /// Um welche Kinder es geht; leer = alle.
    var childIDs: [UUID] = []
    /// Noch unsicher und nicht bestätigt.
    var unsure: Bool
    /// Unsichere Termine sind nicht vorab angehakt.
    var selected: Bool
    /// Im Brief stand kein lesbares Datum: Es muss eingetragen werden, Bestätigen allein reicht nicht.
    var missingDay = false

    init(title: String, day: CivilDay, hasTime: Bool, minutes: Int, endMinutes: Int?, bring: [String], cost: Int? = nil,
         quote: String, uncertainReason: String?) {
        self.title = title
        self.day = day
        self.hasTime = hasTime
        self.minutes = minutes
        self.endMinutes = endMinutes
        self.bring = bring
        self.cost = cost
        self.quote = quote
        self.uncertainReason = uncertainReason
        unsure = uncertainReason != nil
        selected = uncertainReason == nil
    }

    /// Vorschlag aus der Auswertung. Ohne lesbares Datum bleibt der Termin als ungeprüft stehen, statt still zu fehlen.
    init(_ event: DocumentAnalysis.Event, today: CivilDay) {
        var reason = event.uncertain ? (event.uncertainReason.isEmpty ? T("review.uncertain") : event.uncertainReason) : nil
        if event.day == nil { reason = T("review.nodate") }
        self.init(title: event.title, day: event.day ?? today, hasTime: event.startMinutes != nil,
                  minutes: event.startMinutes ?? 8 * 60, endMinutes: event.endMinutes, bring: event.bring,
                  cost: event.cost > 0 ? Money2.cents(from: event.cost) : nil, quote: event.quote, uncertainReason: reason)
        missingDay = event.day == nil
        // Mehrere freie Tage: Der letzte steht nur im Titel („Schulfrei bis 5.2.“). Eine Frist („bis 5.2.“) ist ein einzelner Tag.
        if let first = event.day, event.startMinutes == nil, event.kind != "deadline" {
            endDay = EventDays.last(in: event.title, from: first)
        }
        isForParents = event.kind == "parents_evening"
    }

    /// Kurzer Titel neben der Linie: „Schulfrei (Lehrerfortbildung)“ wird zu „Schulfrei“ und „Lehrerfortbildung“, und am Ende fällt weg,
    /// was schon der Brief heißt („Elternabend Klasse 2b“ im „Elternbrief Klasse 2b“).
    static func split(_ title: String, letter: String) -> (title: String, extra: String) {
        var name = title
        var extra = ""
        if title.hasSuffix(")"), let open = title.lastIndex(of: "("), open > title.startIndex {
            name = title[..<open].trimmingCharacters(in: .whitespaces)
            extra = String(title[title.index(after: open)...].dropLast())
        }
        var words = name.split(separator: " ")
        var heading = letter.split(separator: " ")
        while words.count > 1, let last = words.last, last == heading.last {
            words.removeLast()
            heading.removeLast()
        }
        return (words.joined(separator: " "), extra)
    }

    /// Kinder, deren Klasse oder Gruppe im Brief steht („2b“ in „Grundschule am Park, 2b“). Nur, wenn es genau eins ist.
    static func matchingChild(in text: String, children: [Child]) -> UUID? {
        func words(_ source: String) -> Set<String> {
            Set(source.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init))
        }
        let found = words(text)
        let hits = children.filter { child in
            words(child.school).contains { $0.contains(where: \.isNumber) && $0.contains(where: \.isLetter) && found.contains($0) }
        }
        return hits.count == 1 ? hits[0].id : nil
    }

    /// Alle Tage des Termins.
    var range: DayRange { DayRange(day, max(day, endDay ?? day)) }

    /// Der Termin, wie er in den Plan kommt.
    var event: FamilyEvent {
        var event = FamilyEvent(title: title, day: day, startMinutes: hasTime ? minutes : nil, endMinutes: savedEnd,
                                bring: bringWithCost, responsible: attendance.role)
        if let endDay, endDay > day { event.endDay = endDay }
        if attendance == .both { event.together = true }
        if !childIDs.isEmpty { event.childIDs = childIDs }
        return event
    }

    /// Ende nur, wenn es hinter dem Beginn liegt, bei mehreren Tagen also auch früher am Tag.
    var savedEnd: Int? {
        FamilyEvent.validEnd(endMinutes, start: hasTime ? minutes : nil, isLong: range.count > 1)
    }

    /// Mitgabe samt Geldbetrag laut Brief („8 € mitgeben“), damit er im Termin nicht verloren geht. Steht er schon in der
    /// Mitgabe („8 € Eintritt“), kommt er nicht ein zweites Mal.
    var bringWithCost: [String] {
        guard let cost, !bring.contains(where: { Self.names($0, amount: cost) }) else { return bring }
        return bring + [T("review.cost", Money2.short(cost))]
    }

    /// Nennt der Text genau diesen Geldbetrag? Nur mit Währung und ohne weitere Zahl: „8 Stifte“ ist kein Betrag.
    static func names(_ text: String, amount cents: Int) -> Bool {
        let lower = text.lowercased()
        guard ["€", "eur", "chf", "£", "gbp", "$", "usd", "zł", "pln"].contains(where: { lower.contains($0) }) else { return false }
        let numbers = text.split { !($0.isNumber || $0 == "," || $0 == ".") }
            .map { $0.trimmingCharacters(in: .punctuationCharacters) }.filter { !$0.isEmpty }
        return numbers.count == 1 && Money2.parse(numbers[0]) == cents
    }

    /// Angaben bestätigt (geprüft oder geändert): gilt als sicher und wird angehakt.
    mutating func confirm() {
        unsure = false
        selected = true
        missingDay = false
    }

    /// Übernahmebereit: geprüft (nicht mehr unsicher) und ausgewählt.
    var isReady: Bool { selected && !unsure }

    /// Zahlen für den Knopf: übernahmebereite Termine und noch zu prüfende.
    static func counts(_ drafts: [EventDraft]) -> (take: Int, check: Int) {
        (drafts.filter(\.isReady).count, drafts.filter(\.unsure).count)
    }
}

/// Das Foto in voller Größe, dazu, was damit geschehen ist, und der Weg zu einem neuen Foto.
struct PhotoSheet: View {
    @Environment(\.dismiss) private var dismiss
    let image: UIImage
    /// Das Foto ging wirklich an den Auswertungsdienst; nur dann steht das da.
    let wasSent: Bool
    var onRetake: (() -> Void)?

    /// Satz zur Übertragung; nil = es wurde nichts übertragen.
    static func transferNote(wasSent: Bool) -> String? { wasSent ? T("review.privacy") : nil }

    var body: some View {
        NavigationStack {
            ScrollView([.horizontal, .vertical]) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 600)
                    .accessibilityLabel(T("review.photo"))
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if let onRetake {
                    VStack(alignment: .leading, spacing: 0) {
                        if let note = Self.transferNote(wasSent: wasSent) {
                            Text(note)
                                .font(Style.text(.footnote))
                                .foregroundStyle(Style.mute)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        TextButton(T("review.retake")) {
                            dismiss()
                            onRetake()
                        }
                    }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Style.background)
                }
            }
            .pageBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
    }
}
