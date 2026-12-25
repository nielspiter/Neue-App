import SwiftUI
import PhotoCore

/// Prüfung nach dem Foto: je unsicherer Angabe ein Schirm („Stimmt die Uhrzeit?“), dann „Wer geht zum Elternabend?“, zuletzt
/// die Übersicht. Erst dort trägt der Knopf die angehakten Termine in den Plan ein; vorher ist nichts gespeichert.
struct DocumentReviewView: View {
    @Environment(DataStore.self) private var store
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
    @State private var expenseDraft: Expense?
    @State private var expenseSaved = false
    @State private var showPhoto = false

    var body: some View {
        VStack(spacing: 0) {
            bar
            page.id(position)
        }
        .pageBackground()
        .sheet(item: $editing) { draft in
            DraftSheet(draft: draft) { apply($0) }.environment(store)
        }
        .sheet(item: $expenseDraft) { draft in
            ExpenseEditor(expense: draft, isNew: true, receipt: image, onSaved: { expenseSaved = true })
                .environment(store)
        }
        .sheet(isPresented: $showPhoto) { PhotoSheet(image: image) }
        .onAppear(perform: load)
    }

    @ViewBuilder
    private var page: some View {
        if position < questions.count, let index = drafts.firstIndex(where: { $0.id == questions[position].draft }) {
            switch questions[position].kind {
            case .value:
                ValueQuestion(draft: drafts[index], image: image, isDemo: isDemo, onPhoto: { showPhoto = true },
                              onChange: { editing = drafts[index] }, onSkip: next) {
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
        let asking = position < questions.count
        return FlowBar(leading: asking && position > 0 ? .back : .close,
                       title: asking ? T("review.step", "\(position + 1)", "\(questions.count)") : "",
                       trailing: asking ? nil : T("review.original"),
                       onLeading: { if asking, position > 0 { position -= 1 } else { onDone() } },
                       onTrailing: { showPhoto = true })
    }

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

    /// Geänderte Angaben gelten als geprüft.
    private func apply(_ changed: EventDraft) {
        guard let index = drafts.firstIndex(where: { $0.id == changed.id }) else { return }
        drafts[index] = changed
        drafts[index].confirm()
        if position < questions.count { next() }
    }

    // MARK: Übersicht

    private var overview: some View {
        FooterPage {
            VStack(alignment: .leading, spacing: 0) {
                if isDemo { DemoPill().padding(.bottom, 8) }
                ScreenTitle(drafts.isEmpty ? analysis.title : TN("review.found", drafts.count))
                if !drafts.isEmpty {
                    Text(T("review.nothing.yet"))
                        .font(Style.text(.body))
                        .foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 6)
                        .padding(.bottom, 14)
                    ForEach($drafts) { $draft in
                        DraftRow(draft: $draft) { editing = draft }
                    }
                    weekPreview
                }
                if let expense = analysis.proposedExpense(children: store.data.children, today: store.today,
                                                          shares: store.data.categoryShares ?? [:]) {
                    expenseCard(expense).padding(.top, 18)
                }
                smallPrint
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 8)
        } footer: {
            Button(action: save) { Text(saveTitle) }.buttonStyle(.ink)
            if let pending = pendingNote {
                Text(pending)
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Nur die Wochen mit angehakten Terminen; die Termine sind Punkte.
    @ViewBuilder
    private var weekPreview: some View {
        let days = drafts.filter(\.isReady).map(\.day)
        let mondays = MonthGrid.mondays(of: days)
        if let calculator = store.calculator, let first = mondays.first, let last = mondays.last {
            VStack(alignment: .leading, spacing: 8) {
                FieldLabel(Fmt.range(DayRange(first, last.adding(days: 6))))
                MonthGrid(month: first.firstOfMonth, calculator: calculator, store: store, extraEvents: days, weeks: mondays,
                          isCompact: true)
            }
            .padding(.top, 18)
        }
    }

    private var smallPrint: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !analysis.note.isEmpty { Text(analysis.note) }
            Text(T("review.check"))
            Text(T("review.privacy"))
            TextButton(T("review.retake"), action: onRetake)
        }
        .font(Style.text(.footnote))
        .foregroundStyle(Style.mute)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 18)
    }

    private var saveTitle: String {
        let take = EventDraft.counts(drafts).take
        // Das Beispiel zeigt nur, wie es geht: Es landet nie im eigenen Plan.
        if isDemo && !UserDefaults.standard.bool(forKey: "shotScan") { return T("review.close") }
        return take > 0 ? TN("review.save", take) : T("review.close")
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

    private func expenseCard(_ expense: Expense) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            FieldLabel(T("review.expense"))
            Text(expense.title).font(Style.text(.body, weight: .semibold)).foregroundStyle(Style.ink)
            Text(Money2.format(expense.amountCents)).font(Style.number(.title2, weight: .semibold)).foregroundStyle(Style.ink)
            Text(Fmt.day(expense.day) + ", " + T("category.\(expense.category.rawValue)"))
                .font(Style.text(.subheadline)).foregroundStyle(Style.mute)
            if analysis.expense.uncertain {
                warning(analysis.expense.uncertainReason.isEmpty ? T("review.uncertain") : analysis.expense.uncertainReason)
            }
            if let code = analysis.foreignCurrency(own: Money2.currency) {
                warning(T("review.currency", code, Money2.currency))
            }
            if isDemo {
                EmptyView()
            } else if expenseSaved {
                Label(T("review.expense.saved"), systemImage: "checkmark").font(Style.text(.subheadline)).foregroundStyle(Style.ink)
            } else {
                Button(T("review.expense.check")) { expenseDraft = expense }.buttonStyle(.smallInk)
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

/// „Stimmt die Uhrzeit?“: der gelesene Wert groß, dazu die Stelle aus dem Brief und das Foto.
private struct ValueQuestion: View {
    let draft: EventDraft
    let image: UIImage
    let isDemo: Bool
    let onPhoto: () -> Void
    let onChange: () -> Void
    let onSkip: () -> Void
    let onConfirm: () -> Void
    @ScaledMetric(relativeTo: .largeTitle) private var valueSize: CGFloat = 104

    var body: some View {
        FooterPage {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    if isDemo { DemoPill() }
                    ScreenTitle(title)
                }
                .padding(.horizontal, Style.gutter)
                letter
                value
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 20)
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
    }

    private var title: String {
        if draft.missingDay { return T("review.question.noday") }
        return draft.hasTime ? T("review.question.time") : T("review.question.day")
    }

    /// Erkannter Text mit markierter Stelle, daneben das Foto; Antippen zeigt den ganzen Brief.
    private var letter: some View {
        Button(action: onPhoto) {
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
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(draft.quote.isEmpty ? T("review.original") : T("review.quote.label") + ": " + draft.quote)
        .accessibilityHint(T("review.original"))
    }

    private var value: some View {
        VStack(spacing: 2) {
            if !draft.missingDay {
                Text(draft.hasTime ? Fmt.time(draft.minutes) : Fmt.dayMonth(draft.day))
                    .font(Style.number(size: min(valueSize, 120), weight: .light))
                    .lineLimit(1)
                    .minimumScaleFactor(0.35)
            }
            Text(draft.title).font(Style.head(.title3)).multilineTextAlignment(.center)
            if !draft.missingDay {
                Text(Fmt.dayLong(draft.day)).font(Style.text(.body)).foregroundStyle(Style.mute)
            }
            if let reason = draft.uncertainReason, reason != T("review.uncertain") {
                Text(reason)
                    .font(Style.text(.subheadline))
                    .foregroundStyle(Style.mute)
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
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
            HStack(spacing: 8) {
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
            HouseBody(role: role, roof: height * 0.34, fill: on ? Style.home(role) : Style.homeTint(role))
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

/// Termin in der Übersicht: Haken, Titel, Tag, um wen es geht, wo die Kinder sind; das Haus zeigt, wer hingeht.
private struct DraftRow: View {
    @Environment(DataStore.self) private var store
    @Binding var draft: EventDraft
    let onEdit: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 6) {
            Button {
                if draft.unsure { onEdit() } else { draft.selected.toggle() }
            } label: {
                CheckMark(isOn: draft.isReady)
                    .frame(width: Style.tap, height: Style.tap, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(draft.isReady ? T("review.selected") : T("review.notselected"))
            .accessibilityValue(draft.title)
            Button(action: onEdit) {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(headline).font(Style.text(.body, weight: .semibold)).foregroundStyle(Style.ink)
                        Text(detail).font(Style.text(.subheadline)).foregroundStyle(draft.unsure ? Style.alert : Style.mute)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    ForEach(draft.event.attending, id: \.self) { HouseMark($0) }
                    RowArrow()
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(T("common.edit"))
        }
        .padding(.vertical, 8)
        .rowRule()
    }

    private var headline: String { draft.hasTime ? draft.title + ", " + Fmt.time(draft.minutes) : draft.title }

    /// „Do., 18. März, Leo, du gehst hin, Kinder bei Jana“
    private var detail: String {
        guard !draft.missingDay else { return T("review.nodate") }
        if draft.unsure { return Fmt.dayShort(draft.day) + ", " + T("review.unsure.tag") }
        var parts = [Fmt.dayShort(draft.day)]
        let kids = store.data.childNames(of: draft.event)
        if !kids.isEmpty { parts.append(Fmt.list(kids)) }
        parts += draft.bringWithCost
        if let going = EventText.attending(draft.event, other: store.name(.other)) { parts.append(going) }
        if let calculator = store.calculator, draft.day >= calculator.firstDay {
            parts.append(T("review.kids.at", store.place(calculator.caretaker(on: draft.day))))
        }
        return parts.joined(separator: ", ")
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
                    DayPicker(title: T("review.field.day"), day: $draft.day)
                    Toggle(T("review.field.hastime"), isOn: $draft.hasTime).tint(Style.toggleOn)
                    if draft.hasTime { MinutesPicker(title: T("review.field.time"), minutes: $draft.minutes) }
                } footer: {
                    if !draft.quote.isEmpty { Text(T("review.quote", draft.quote)) }
                }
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
        isForParents = event.kind == "parents_evening"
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

    /// Der Termin, wie er in den Plan kommt.
    var event: FamilyEvent {
        var event = FamilyEvent(title: title, day: day, startMinutes: hasTime ? minutes : nil, endMinutes: savedEnd,
                                bring: bringWithCost, responsible: attendance.role)
        if attendance == .both { event.together = true }
        if !childIDs.isEmpty { event.childIDs = childIDs }
        return event
    }

    /// Ende nur, wenn es hinter dem Beginn liegt.
    var savedEnd: Int? {
        guard hasTime, let endMinutes, endMinutes > minutes else { return nil }
        return endMinutes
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

/// Das Foto in voller Größe (nur ansehen).
struct PhotoSheet: View {
    @Environment(\.dismiss) private var dismiss
    let image: UIImage

    var body: some View {
        NavigationStack {
            ScrollView([.horizontal, .vertical]) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 600)
                    .accessibilityLabel(T("review.photo"))
            }
            .pageBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
    }
}
