import SwiftUI
import PhotoCore

/// Prüf-Bildschirm nach dem Foto (Astra-Hybrid aus Runde 2a, Abstimmung 15.12.2026): oben „3 Termine erkannt · Noch nichts
/// eingetragen“; dann „1 Angabe prüfen“ – je unsicherer Termin eine Prüfstelle mit dem erkannten Briefausschnitt (das
/// Originalfoto ist direkt daneben erreichbar), der konkreten Frage („Stimmt die Uhrzeit mit dem Brief überein?“),
/// Zeit ändern / Bestätigen und „Wer geht hin?“ (offen, bis jemand gewählt ist). Darunter nur die geprüften Termine
/// zur Übernahme. Der Knopf zählt nur übernahmebereite, ausgewählte Termine; Unbestätigtes wird nicht eingetragen.
struct DocumentReviewView: View {
    @Environment(DataStore.self) private var store
    let image: UIImage
    let analysis: DocumentAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    let onDone: () -> Void

    @State private var drafts: [EventDraft] = []
    @State private var loaded = false
    @State private var expenseDraft: Expense?
    @State private var expenseSaved = false
    @State private var showPhoto = false

    private var uncertainCount: Int { drafts.filter(\.unsure).count }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        if isDemo { DemoPill() }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(drafts.isEmpty ? analysis.title : TN("review.found", drafts.count))
                                .font(Style.head(.title2))
                                .foregroundStyle(Style.ink)
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityAddTraits(.isHeader)
                            if !drafts.isEmpty {
                                Text(T("review.nothing.yet"))
                                    .font(Style.text(.body))
                                    .foregroundStyle(Style.mute)
                            }
                        }
                        if uncertainCount > 0 {
                            checkSection
                        }
                        if drafts.contains(where: { !$0.unsure }) {
                            takeSection
                        }
                        if let expense = analysis.proposedExpense(children: store.data.children, today: store.today,
                                                                   shares: store.data.categoryShares ?? [:]) {
                            expenseCard(expense)
                        }
                        if !analysis.note.isEmpty {
                            Text(analysis.note).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                        }
                        Text(T("review.check")).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                        Text(T("review.privacy")).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                        Button(T("review.retake"), action: onRetake)
                            .buttonStyle(LineButtonStyle())
                    }
                    .padding(.horizontal, Style.gutter)
                    .padding(.vertical, 12)
                }
                BottomBar {
                    Button(action: save) { Text(saveTitle) }
                        .buttonStyle(BlockButtonStyle.ink)
                    if let pending = pendingNote {
                        Text(pending)
                            .font(Style.text(.footnote))
                            .foregroundStyle(Style.ink)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .timecardBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("review.close"), action: onDone)
                        .foregroundStyle(Style.ink)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(T("review.original")) { showPhoto = true }
                        .foregroundStyle(Style.ink)
                }
            }
            .sheet(item: $expenseDraft) { draft in
                ExpenseEditor(expense: draft, isNew: true, receipt: image, onSaved: { expenseSaved = true })
                    .environment(store)
            }
            .sheet(isPresented: $showPhoto) {
                PhotoSheet(image: image)
            }
            .onAppear(perform: load)
        }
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
        guard !open.isEmpty else { return nil }
        if open.count == 1, let first = open.first { return T("review.pending.one", first.title) }
        return TN("review.pending.many", open.count)
    }

    // MARK: Prüfstelle

    private var checkSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(uncertainCount == 1 ? T("review.check.one") : TN("review.check.many", uncertainCount))
                .font(Style.head(.title3))
                .foregroundStyle(Style.ink)
                .padding(.bottom, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .rowRule(Style.line)
                .accessibilityAddTraits(.isHeader)
            ForEach($drafts) { $draft in
                if draft.unsure {
                    CheckCard(draft: $draft, onShowPhoto: { showPhoto = true })
                }
            }
        }
    }

    // MARK: Zur Übernahme

    private var takeSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("review.take.title"))
                .font(Style.head(.title3))
                .foregroundStyle(Style.ink)
                .padding(.bottom, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .rowRule(Style.line)
                .accessibilityAddTraits(.isHeader)
            ForEach($drafts) { $draft in
                if !draft.unsure {
                    EventDraftRow(draft: $draft, planRole: store.calculator?.caretaker(on: draft.day))
                }
            }
        }
    }

    // MARK: Ausgabe

    private func expenseCard(_ expense: Expense) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            FieldLabel(T("review.expense"))
            HStack(alignment: .firstTextBaseline) {
                Text(expense.title).font(Style.text(.body, weight: .semibold))
                Spacer()
                Text(Money2.format(expense.amountCents)).font(Style.number(.title3))
            }
            .foregroundStyle(Style.ink)
            Text("\(Fmt.day(expense.day)) · \(T("category.\(expense.category.rawValue)"))")
                .font(Style.text(.footnote)).foregroundStyle(Style.mute)
            if analysis.expense.uncertain {
                Label(analysis.expense.uncertainReason.isEmpty ? T("review.uncertain") : analysis.expense.uncertainReason,
                      systemImage: "exclamationmark.triangle")
                    .font(Style.text(.footnote, weight: .semibold))
                    .foregroundStyle(Style.uncertain)
            }
            if let code = analysis.foreignCurrency(own: Money2.currency) {
                Label(T("review.currency", code, Money2.currency), systemImage: "exclamationmark.triangle")
                    .font(Style.text(.footnote, weight: .semibold))
                    .foregroundStyle(Style.uncertain)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if isDemo {
                EmptyView()
            } else if expenseSaved {
                Label(T("review.expense.saved"), systemImage: "checkmark").font(Style.text(.footnote)).foregroundStyle(Style.ink)
            } else {
                Button(T("review.expense.check")) { expenseDraft = expense }
                    .buttonStyle(LineButtonStyle())
            }
        }
        .ticket()
    }

    // MARK: Laden und Sichern

    private func load() {
        guard !loaded else { return }
        loaded = true
        drafts = analysis.events.map { EventDraft($0, today: store.today) }
    }

    /// Sichert nur geprüfte, ausgewählte Termine. Bleiben ungeprüfte übrig, bleibt der Bildschirm offen.
    private func save() {
        guard !isDemo else {
            onDone()
            return
        }
        let chosen = drafts.filter(\.isReady)
        if !chosen.isEmpty {
            let events = chosen.map { draft -> FamilyEvent in
                var event = FamilyEvent(title: draft.title, day: draft.day, startMinutes: draft.hasTime ? draft.minutes : nil,
                                        endMinutes: draft.savedEnd, bring: draft.bringWithCost,
                                        responsible: draft.attendance.role)
                if draft.attendance == .both { event.together = true }
                return event
            }
            store.update { $0.events.append(contentsOf: events) }
            Haptics.success()
        }
        let ids = Set(chosen.map(\.id))
        drafts.removeAll { ids.contains($0.id) }
        if chosen.isEmpty || !drafts.contains(where: \.unsure) { onDone() }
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
    }

    /// Ende nur, wenn es hinter dem Beginn liegt.
    var savedEnd: Int? {
        guard hasTime, let endMinutes, endMinutes > minutes else { return nil }
        return endMinutes
    }

    /// Mitgabe samt Geldbetrag laut Brief („8,00 € mitgeben“), damit er im Termin nicht verloren geht.
    var bringWithCost: [String] { bring + (cost.map { [T("review.cost", Money2.format($0))] } ?? []) }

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

/// Prüfstelle für einen unsicher gelesenen Termin: Titel und Tag, erkannter Briefausschnitt mit markierter Stelle (das
/// Originalfoto direkt daneben), die unsichere Angabe mit „unsicher“, eine konkrete Frage, Zeit ändern / Bestätigen,
/// „Wer geht hin?“. Erst nach Bestätigen oder Ändern rückt der Termin zu „Zur Übernahme ausgewählt“.
struct CheckCard: View {
    @Binding var draft: EventDraft
    let onShowPhoto: () -> Void
    @State private var editing = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(draft.missingDay ? draft.title : Fmt.dayShort(draft.day) + " · " + draft.title)
                .font(Style.text(.body, weight: .bold))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            if !draft.quote.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("review.quote.label"))
                            .font(Style.text(.footnote))
                            .foregroundStyle(Style.mute)
                        Spacer(minLength: 8)
                        Button(T("review.original"), action: onShowPhoto)
                            .font(Style.text(.footnote, weight: .semibold))
                            .foregroundStyle(Style.action)
                            .frame(minHeight: Style.tap)
                    }
                    Text(markedQuote)
                        .font(Style.text(.body))
                        .foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Style.homeATint)
                        .overlay(alignment: .leading) { Rectangle().fill(Style.uncertain).frame(width: 3) }
                }
            }
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(draft.missingDay ? "–" : draft.hasTime ? Fmt.time(draft.minutes) : Fmt.day(draft.day))
                    .font(Style.number(.title3))
                    .foregroundStyle(Style.ink)
                Label(T("review.unsure.tag"), systemImage: "exclamationmark.triangle")
                    .font(Style.text(.subheadline, weight: .semibold))
                    .foregroundStyle(Style.uncertain)
            }
            if let reason = draft.uncertainReason, reason != T("review.uncertain") {
                Text(reason)
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !draft.missingDay {
                Text(draft.hasTime ? T("review.question.time") : T("review.question.day"))
                    .font(Style.text(.body, weight: .semibold))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if editing {
                DraftEditor(draft: $draft) { editing = false }
            } else if draft.missingDay {
                Button(T("review.change.day")) { editing = true }
                    .buttonStyle(BlockButtonStyle.ink)
            } else {
                ButtonPair {
                    Button(draft.hasTime ? T("review.change.time") : T("review.change.day")) { editing = true }
                        .buttonStyle(LineButtonStyle())
                } second: {
                    Button(T("review.confirm")) {
                        Haptics.tick()
                        draft.confirm()
                    }
                    .buttonStyle(BlockButtonStyle.ink)
                }
            }
            AttendancePicker(attendance: $draft.attendance)
        }
        .padding(.vertical, 12)
        .rowRule(Style.line.opacity(0.4))
    }

    /// Briefausschnitt mit unterstrichener Uhrzeit (falls sie im Text vorkommt).
    private var markedQuote: AttributedString {
        var quote = AttributedString(T("review.quote", draft.quote))
        let candidates = draft.hasTime ? [Fmt.time(draft.minutes), "\(draft.minutes / 60)"] : []
        for candidate in candidates where !candidate.isEmpty {
            if let range = quote.range(of: candidate) {
                quote[range].underlineStyle = Text.LineStyle(pattern: .solid, color: Style.uncertain)
                quote[range].font = Style.text(.body, weight: .bold)
                break
            }
        }
        return quote
    }
}

/// Geprüfter Termin zur Übernahme: Haken, Tag und Titel, Uhrzeit oder ganztägig, Mitgabe, „laut Plan bei …“, Quelle,
/// „Wer geht hin?“ (bleibt offen, bis jemand gewählt ist).
struct EventDraftRow: View {
    @Environment(DataStore.self) private var store
    @Binding var draft: EventDraft
    let planRole: ParentRole?
    @State private var editing = false

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Button { draft.selected.toggle() } label: {
                Image(systemName: draft.selected ? "checkmark.square.fill" : "square")
                    .font(.system(size: 28, weight: .regular))
                    .foregroundStyle(Style.ink)
                    .frame(width: Style.tap, height: Style.tap)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(draft.selected ? T("review.selected") : T("review.notselected"))
            .accessibilityValue(draft.title)
            VStack(alignment: .leading, spacing: 6) {
                headline
                facts
                if !draft.quote.isEmpty {
                    Text(T("review.quote", draft.quote))
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.mute)
                        .lineLimit(3)
                        .accessibilityLabel(T("review.quote.label") + ": " + draft.quote)
                }
                AttendancePicker(attendance: $draft.attendance)
                if editing {
                    DraftEditor(draft: $draft) { editing = false }
                } else {
                    Button(T("review.change")) { editing = true }
                        .font(Style.text(.footnote, weight: .semibold))
                        .foregroundStyle(Style.action)
                        .frame(minHeight: Style.tap)
                }
            }
        }
        .padding(.vertical, 10)
        .rowRule(Style.line.opacity(0.4))
    }

    private var headline: some View {
        Text(headlineText)
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(T("review.event.a11y.short", draft.title, Fmt.day(draft.day)))
    }

    /// „Fr., 22. Jan.  Schulfrei“
    private var headlineText: AttributedString {
        var day = AttributedString(Fmt.dayShort(draft.day) + "  ")
        day.font = Style.number(.body)
        var title = AttributedString(draft.title)
        title.font = Style.text(.body, weight: .bold)
        return day + title
    }

    /// Uhrzeit oder ganztägig, Mitgabe, Kosten und „laut Plan bei …“ (Plan ist keine Zusage, wer hingeht).
    private var facts: some View {
        var parts: [String] = []
        parts.append(draft.hasTime ? Fmt.time(draft.minutes) : T("review.allday"))
        if let cost = draft.cost { parts.append(T("review.cost", Money2.format(cost))) }
        if !draft.bring.isEmpty { parts.append(draft.bring.joined(separator: ", ")) }
        return VStack(alignment: .leading, spacing: 4) {
            Text(parts.joined(separator: " · "))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let planRole {
                HStack(spacing: 6) {
                    HomeSwatch(role: planRole)
                    Text(T("review.plan.at", planRole == .me ? T("at.you") : T("at.other", store.name(.other))))
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.ink)
                }
            }
        }
    }
}

/// „Wer geht hin? ich · Jana · beide“ als echte Tippflächen; ohne Wahl steht „noch offen“.
struct AttendancePicker: View {
    @Environment(DataStore.self) private var store
    @Binding var attendance: Attendance

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Text(T("review.attendance"))
                    .font(Style.text(.footnote, weight: .semibold))
                    .foregroundStyle(Style.ink)
                if attendance == .open {
                    Text(T("review.attendance.open"))
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.mute)
                }
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) { buttons }
                VStack(alignment: .leading, spacing: 6) { buttons }
            }
        }
    }

    @ViewBuilder private var buttons: some View {
        button(.me, T("parent.me"))
        button(.other, store.name(.other))
        button(.both, T("review.attendance.both"))
    }

    private func button(_ value: Attendance, _ title: String) -> some View {
        let on = attendance == value
        return Button {
            attendance = on ? .open : value
        } label: {
            Text(title)
                .font(Style.text(.subheadline, weight: .semibold))
                .foregroundStyle(on ? Style.onInk : Style.ink)
                .lineLimit(1)
                .padding(.horizontal, 14)
                .frame(minHeight: Style.tap)
                .background(on ? Style.inkFill : Color.clear, in: RoundedRectangle(cornerRadius: Style.radius))
                .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
                .fixedSize()
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// Termin ändern: Titel, Tag, Uhrzeit. „Fertig geprüft“ bestätigt die Angaben.
struct DraftEditor: View {
    @Binding var draft: EventDraft
    let onDone: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField(T("review.field.title"), text: $draft.title)
                .font(Style.text(.body))
                .fieldFrame()
            DayPicker(title: T("review.field.day"), day: $draft.day)
            Toggle(T("review.field.hastime"), isOn: $draft.hasTime)
            if draft.hasTime { MinutesPicker(title: T("review.field.time"), minutes: $draft.minutes) }
            Button(T("review.edit.done")) {
                draft.confirm()
                onDone()
            }
            .buttonStyle(LineButtonStyle())
        }
        .font(Style.text(.subheadline))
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
            .timecardBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
    }
}
