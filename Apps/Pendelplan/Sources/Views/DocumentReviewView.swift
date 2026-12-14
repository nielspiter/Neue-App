import SwiftUI
import PhotoCore

/// Prüf-Bildschirm nach dem Foto (Entwurf foto-2 „Brief mit Markierungen“): oben der Briefausschnitt mit nummerierten
/// Markierungen, woher jeder Termin stammt; darunter die Termine zum Abhaken mit Sicherheits-Leiste und Plan-Kerbe
/// (Ideen aus foto-3). Unsicher gelesene Termine sind nicht vorab angehakt. Gespeichert wird erst, was der Nutzer bestätigt.
struct DocumentReviewView: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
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
    @State private var showLetter = true

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if isDemo { DemoPill() }
                    Text(drafts.isEmpty ? analysis.title : T("review.found", "\(drafts.count)"))
                        .font(Style.head(.title2))
                        .foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    if drafts.contains(where: { !$0.quote.isEmpty }) {
                        letter
                    }
                    if !drafts.isEmpty {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach($drafts) { $draft in
                                EventDraftRow(draft: $draft,
                                              number: (drafts.firstIndex { $0.id == draft.id } ?? 0) + 1,
                                              planRole: store.calculator?.caretaker(on: draft.day))
                            }
                        }
                    }
                    if let expense = analysis.proposedExpense(children: store.data.children, today: .today) {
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
            .safeAreaInset(edge: .bottom) {
                Button(action: save) {
                    Text(saveTitle)
                }
                .buttonStyle(BlockButtonStyle())
                .padding(.horizontal, Style.gutter)
                .padding(.vertical, 10)
                .background(Style.background)
            }
            .timecardBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("review.close"), action: onDone)
                        .foregroundStyle(Style.ink)
                }
                ToolbarItem(placement: .principal) {
                    Text(T("review.read").uppercased())
                        .font(Style.number(.footnote, weight: .regular))
                        .tracking(1.4)
                        .foregroundStyle(Style.mute)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(T("review.photo")) { showPhoto = true }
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
        let counts = EventDraft.counts(drafts)
        if counts.take > 0 && counts.check > 0 { return T("review.save.check", "\(counts.take)", "\(counts.check)") }
        if counts.take > 0 { return T("review.save", "\(counts.take)") }
        return T("review.close")
    }

    // MARK: Brief

    /// Briefausschnitt: die Stellen, aus denen die Termine stammen, markiert und nummeriert.
    private var letter: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(analysis.title)
                    .font(Style.number(.footnote, weight: .regular))
                    .foregroundStyle(Style.mute)
                    .lineLimit(2)
                Spacer(minLength: 8)
                Button(showLetter ? T("review.letter.hide") : T("review.letter.show")) {
                    withAnimation { showLetter.toggle() }
                }
                .font(Style.text(.footnote, weight: .semibold))
                .foregroundStyle(Style.action)
                .frame(minHeight: Style.tap)
            }
            if showLetter {
                Text(letterText)
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .padding(.bottom, showLetter ? 8 : 0)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Style.card, in: RoundedRectangle(cornerRadius: Style.radius))
        .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
    }

    private var letterText: AttributedString {
        var result = AttributedString()
        for (index, draft) in drafts.enumerated() where !draft.quote.isEmpty {
            if !result.characters.isEmpty { result += AttributedString(" … ") }
            var quote = AttributedString(draft.quote)
            quote.backgroundColor = draft.unsure ? Style.homeATint : Style.homeBTint
            if draft.unsure {
                quote.underlineStyle = Text.LineStyle(pattern: .dash, color: Style.uncertain)
            }
            result += quote
            result += AttributedString("\u{00A0}")
            var badge = AttributedString("\u{00A0}\(index + 1)\u{00A0}")
            badge.backgroundColor = Style.ink
            badge.foregroundColor = Style.onInk
            badge.font = Style.number(.footnote)
            result += badge
        }
        return result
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
                Text(analysis.expense.uncertainReason.isEmpty ? T("review.uncertain") : analysis.expense.uncertainReason)
                    .font(Style.text(.footnote, weight: .semibold))
                    .foregroundStyle(Style.uncertain)
            }
            if expenseSaved {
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
        showLetter = !dynamicTypeSize.isAccessibilitySize
        drafts = analysis.events.compactMap { event -> EventDraft? in
            guard let day = event.day else { return nil }
            let reason = event.uncertain ? (event.uncertainReason.isEmpty ? T("review.uncertain") : event.uncertainReason) : nil
            return EventDraft(title: event.title, day: day, hasTime: event.startMinutes != nil,
                              minutes: event.startMinutes ?? 8 * 60, endMinutes: event.endMinutes,
                              bring: event.bring, cost: event.cost > 0 ? Money2.cents(from: event.cost) : nil,
                              quote: event.quote, uncertainReason: reason)
        }
    }

    /// Sichert die abgehakten Termine. Bleiben unsichere übrig, bleibt der Bildschirm offen, damit sie geprüft werden.
    private func save() {
        let chosen = drafts.filter(\.selected)
        if !chosen.isEmpty {
            let events = chosen.map { draft -> FamilyEvent in
                var event = FamilyEvent(title: draft.title, day: draft.day, startMinutes: draft.hasTime ? draft.minutes : nil,
                                        endMinutes: draft.hasTime ? draft.endMinutes : nil, bring: draft.bring,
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

    /// Angaben bestätigt (geprüft oder geändert): gilt als sicher und wird angehakt.
    mutating func confirm() {
        unsure = false
        selected = true
    }

    /// Zahlen für den Knopf „N übernehmen · M prüfen“.
    static func counts(_ drafts: [EventDraft]) -> (take: Int, check: Int) {
        (drafts.filter(\.selected).count, drafts.filter { !$0.selected && $0.unsure }.count)
    }
}

/// Eine Zeile je Termin: Haken, Datum und Titel mit Nummer aus dem Brief, Sicherheits-Leiste, Plan-Kerbe, wer hingeht.
struct EventDraftRow: View {
    @Environment(DataStore.self) private var store
    @Binding var draft: EventDraft
    let number: Int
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
                if draft.unsure, let reason = draft.uncertainReason {
                    Text(reason)
                        .font(Style.text(.footnote, weight: .semibold))
                        .foregroundStyle(Style.uncertain)
                        .fixedSize(horizontal: false, vertical: true)
                    ButtonPair(spacing: 8) {
                        Button { editing = true } label: {
                            Text(draft.hasTime ? Fmt.time(draft.minutes) + " ›" : T("common.edit"))
                                .font(Style.number(.subheadline))
                                .foregroundStyle(Style.ink)
                                .padding(.horizontal, 10)
                                .frame(minHeight: Style.tap)
                                .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
                        }
                        .buttonStyle(.plain)
                        .fixedSize()
                    } second: {
                        Button(T("review.confirm")) { draft.confirm() }
                            .font(Style.text(.subheadline, weight: .semibold))
                            .foregroundStyle(Style.action)
                            .frame(minHeight: Style.tap)
                            .fixedSize()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                safetyBar
                facts
                attendancePicker
                if editing {
                    editor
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
            .accessibilityLabel(T("review.event.a11y", "\(number)", draft.title, Fmt.day(draft.day)))
    }

    /// „Do., 7. Jan.  Elternabend ¹“ – Nummer wie im Briefausschnitt.
    private var headlineText: AttributedString {
        var day = AttributedString(Fmt.dayShort(draft.day) + "  ")
        day.font = Style.number(.body)
        var title = AttributedString(draft.title + "\u{00A0}\u{00A0}")
        title.font = Style.text(.body, weight: .bold)
        var badge = AttributedString("\u{00A0}\(number)\u{00A0}")
        badge.font = Style.number(.footnote)
        badge.backgroundColor = Style.ink
        badge.foregroundColor = Style.onInk
        return day + title + badge
    }

    /// Sicherheits-Leiste: drei Striche, voll = sicher gelesen, einer rot = bitte prüfen.
    private var safetyBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { index in
                    Rectangle()
                        .fill(draft.unsure ? (index == 0 ? Style.uncertain : Style.hairline) : Style.ink)
                        .frame(width: 14, height: 5)
                }
            }
            .accessibilityHidden(true)
            Text(draft.unsure ? T("review.safety.unsure") : T("review.safety.sure"))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.ink)
        }
    }

    /// Uhrzeit oder ganztägig, Mitgabe, Kosten und die Kerbe „laut Plan bei …“.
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
                    Rectangle().fill(Style.home(planRole)).frame(width: 12, height: 12)
                        .accessibilityHidden(true)
                    Text(T("review.plan.at", T("at.\(planRole.rawValue)", store.name(planRole))))
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.ink)
                }
            }
        }
    }

    /// „Wer geht hin: ich · Jana · beide“ als echte Tippflächen.
    private var attendancePicker: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("review.attendance"))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.mute)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) { attendanceButtons }
                VStack(alignment: .leading, spacing: 6) { attendanceButtons }
            }
        }
    }

    @ViewBuilder private var attendanceButtons: some View {
        attendanceButton(.me, T("parent.me"))
        attendanceButton(.other, store.name(.other))
        attendanceButton(.both, T("review.attendance.both"))
    }

    private func attendanceButton(_ value: Attendance, _ title: String) -> some View {
        let on = draft.attendance == value
        return Button {
            draft.attendance = on ? .open : value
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

    private var editor: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField(T("review.field.title"), text: $draft.title)
                .font(Style.text(.body))
                .padding(10)
                .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: 1))
            DayPicker(title: T("review.field.day"), day: $draft.day)
            Toggle(T("review.field.hastime"), isOn: $draft.hasTime)
            if draft.hasTime { MinutesPicker(title: T("review.field.time"), minutes: $draft.minutes) }
            Button(T("review.edit.done")) {
                draft.confirm()
                editing = false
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
