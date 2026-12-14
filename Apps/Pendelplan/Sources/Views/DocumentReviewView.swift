import SwiftUI
import PhotoCore

/// Prüf-Bildschirm nach dem Foto: erkannte Termine abhaken oder ändern, Unsicherheit sichtbar,
/// Ausgabe vorausgefüllt. Gespeichert wird erst, was der Nutzer bestätigt.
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

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    if !drafts.isEmpty {
                        FieldLabel(T("review.events", "\(drafts.count)"))
                        ForEach($drafts) { $draft in
                            EventDraftCard(draft: $draft)
                        }
                    }
                    if let expense = analysis.proposedExpense(children: store.data.children, today: .today) {
                        expenseCard(expense)
                    }
                    if !analysis.note.isEmpty {
                        Text(analysis.note).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                    }
                    Text(T("review.check")).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                    Button(action: save) {
                        Text(selectedCount > 0 ? T("review.save", "\(selectedCount)") : T("review.close"))
                    }
                    .buttonStyle(BlockButtonStyle())
                    Button(T("review.retake"), action: onRetake)
                        .buttonStyle(LineButtonStyle())
                }
                .padding(16)
            }
            .timecardBackground()
            .navigationTitle(T("review.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel"), action: onDone) }
            }
            .sheet(item: $expenseDraft) { draft in
                ExpenseEditor(expense: draft, isNew: true, receipt: image, onSaved: { expenseSaved = true })
                    .environment(store)
            }
            .onAppear(perform: load)
        }
    }

    private var selectedCount: Int { drafts.filter(\.selected).count }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 64, height: 84)
                .clipped()
                .overlay(Rectangle().stroke(Style.line, lineWidth: 1))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                if isDemo { DemoPill() }
                Text(analysis.title).font(Style.head(.title3)).foregroundStyle(Style.ink)
                Text(T("doc.\(analysis.documentKind)")).font(Style.text(.footnote)).foregroundStyle(Style.mute)
            }
        }
    }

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
                    .foregroundStyle(Style.warning)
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

    private func load() {
        guard !loaded else { return }
        loaded = true
        drafts = analysis.events.compactMap { (event) -> EventDraft? in
            guard let day = event.day else { return nil }
            return EventDraft(title: event.title, day: day, hasTime: event.startMinutes != nil,
                              minutes: event.startMinutes ?? 8 * 60, endMinutes: event.endMinutes,
                              bring: event.bring, quote: event.quote,
                              uncertainReason: event.uncertain ? (event.uncertainReason.isEmpty ? T("review.uncertain") : event.uncertainReason) : nil,
                              responsible: store.calculator?.caretaker(on: day))
        }
    }

    private func save() {
        let chosen = drafts.filter(\.selected).map { draft in
            FamilyEvent(title: draft.title, day: draft.day, startMinutes: draft.hasTime ? draft.minutes : nil,
                        endMinutes: draft.hasTime ? draft.endMinutes : nil, bring: draft.bring, responsible: draft.responsible)
        }
        if !chosen.isEmpty {
            store.update { $0.events.append(contentsOf: chosen) }
            Haptics.success()
        }
        onDone()
    }
}

/// Bearbeitbarer Vorschlag für einen Termin.
struct EventDraft: Identifiable {
    let id = UUID()
    var selected = true
    var title: String
    var day: CivilDay
    var hasTime: Bool
    var minutes: Int
    var endMinutes: Int?
    var bring: [String]
    var quote: String
    /// Grund, falls Datum, Uhrzeit oder Betrag unsicher gelesen wurde.
    var uncertainReason: String?
    var responsible: ParentRole?
}

struct EventDraftCard: View {
    @Environment(DataStore.self) private var store
    @Binding var draft: EventDraft
    @State private var editing = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                Button { draft.selected.toggle() } label: {
                    Image(systemName: draft.selected ? "checkmark.square.fill" : "square")
                        .font(.system(size: 22))
                        .foregroundStyle(draft.selected ? Style.action : Style.mute)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(draft.selected ? T("review.selected") : T("review.notselected"))
                VStack(alignment: .leading, spacing: 3) {
                    Text(draft.title).font(Style.text(.body, weight: .semibold)).foregroundStyle(Style.ink)
                    Text(Fmt.day(draft.day) + (draft.hasTime ? " · " + Fmt.time(draft.minutes) : " · " + T("review.allday")))
                        .font(Style.number(.subheadline, weight: .regular))
                        .foregroundStyle(Style.ink)
                    if !draft.bring.isEmpty {
                        Label(draft.bring.joined(separator: ", "), systemImage: "bag")
                            .font(Style.text(.footnote)).foregroundStyle(Style.mute)
                    }
                }
                Spacer()
                Button(T("common.edit")) { editing.toggle() }
                    .font(Style.text(.subheadline, weight: .semibold))
                    .frame(minHeight: 44)
            }
            if let reason = draft.uncertainReason {
                Label(reason, systemImage: "exclamationmark.triangle")
                    .font(Style.text(.footnote, weight: .semibold))
                    .foregroundStyle(Style.warning)
            }
            if !draft.quote.isEmpty {
                Text("„\(draft.quote)“").font(Style.text(.footnote)).italic().foregroundStyle(Style.mute)
            }
            if editing {
                TextField(T("review.field.title"), text: $draft.title)
                    .padding(10)
                    .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: 1))
                DayPicker(title: T("review.field.day"), day: $draft.day)
                Toggle(T("review.field.hastime"), isOn: $draft.hasTime)
                if draft.hasTime { MinutesPicker(title: T("review.field.time"), minutes: $draft.minutes) }
            }
            Picker(T("review.responsible"), selection: $draft.responsible) {
                Text(T("review.responsible.open")).tag(ParentRole?.none)
                ForEach(ParentRole.allCases, id: \.self) { role in
                    Text(store.name(role)).tag(ParentRole?.some(role))
                }
            }
            .font(Style.text(.subheadline))
        }
        .ticket(punched: false)
        .opacity(draft.selected ? 1 : 0.6)
    }
}
