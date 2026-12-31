import SwiftUI
import EventKit
import EventKitUI
import PhotoCore

/// Antwort als richtiger Brief: Vorlage wählen, Absender einmal eintragen, Text bearbeiten, als PDF teilen oder drucken.
/// Jede Änderung wird sofort beim Brief gespeichert.
struct ReplyWriterView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.keep) private var keep
    @AppStorage(SenderProfile.nameKey) private var senderName = ""
    @AppStorage(SenderProfile.addressKey) private var senderAddress = ""
    @AppStorage(SenderProfile.placeKey) private var place = ""

    @Bindable var item: LetterCase
    let analysis: LetterAnalysis
    let onUsed: () -> Void

    @State private var kind: ReplyTemplates.Kind = .documents
    /// Gewählte Vorlage, die erst nach der Rückfrage den bearbeiteten Text ersetzt.
    @State private var wanted: ReplyTemplates.Kind?
    @State private var recipient = ""
    @State private var subject = ""
    @State private var text = ""
    @State private var pdf: URL?
    @State private var failed = false
    @State private var isLoaded = false

    private var isEdited: Bool {
        let original = template(kind)
        return subject != original.subject || text != original.body
    }

    /// Passende Vorlagen; ein früher gespeicherter Entwurf bleibt wählbar.
    private var kinds: [ReplyTemplates.Kind] {
        let fitting = ReplyTemplates.kinds(for: analysis, country: item.rulesCountry, checked: item.checkedValues)
        return isLoaded && !fitting.contains(kind) ? fitting + [kind] : fitting
    }

    private func template(_ kind: ReplyTemplates.Kind) -> ReplyTemplates.Draft {
        ReplyTemplates.draft(kind, analysis: analysis, checked: item.checkedValues, country: item.rulesCountry, now: item.createdAt)
    }

    /// Alles, was im PDF steht: Ändert es sich, ist das alte PDF überholt.
    private var content: [String] { [senderName, senderAddress, place, recipient, subject, text] }
    private var openPlaces: Int { ReplyTemplates.openPlaceholders(subject, text) }
    private var missingSender: Bool { senderName.isEmpty || senderAddress.isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                templateSection
                senderSection
                Section(T("writer.recipient")) {
                    TextField(T("writer.recipient"), text: $recipient, axis: .vertical).lineLimit(2...5)
                }
                Section(T("writer.subject")) {
                    TextField(T("writer.subject"), text: $subject, axis: .vertical).lineLimit(1...4)
                }
                Section {
                    TextField(T("writer.body"), text: $text, axis: .vertical).lineLimit(8...60)
                } header: {
                    Text(T("writer.body"))
                } footer: {
                    if openPlaces > 0 {
                        Text(T("writer.open", openPlaces)).foregroundStyle(Palette.ink).bold()
                    } else {
                        Text(T("writer.check"))
                    }
                }
                outputSection
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(T("writer.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }
                }
            }
            .confirmationDialog(T("writer.replace"), isPresented: Binding(get: { wanted != nil }, set: { if !$0 { wanted = nil } }),
                                titleVisibility: .visible, presenting: wanted) { new in
                Button(T("writer.replace.ok"), role: .destructive) { apply(new) }
            }
            .onAppear(perform: load)
            .onChange(of: content) { _, _ in changed() }
            .onDisappear {
                keep(context)
                ReplyPDF.deleteAll()
            }
        }
    }

    private var templateSection: some View {
        Section {
            Picker(T("writer.template"), selection: Binding(get: { kind }, set: { choose($0) })) {
                ForEach(kinds) { Text($0.title).tag($0) }
            }
            .tint(Palette.ink)
        } footer: {
            VStack(alignment: .leading, spacing: 6) {
                Text(kind == .ai ? T("writer.template.ai") : T("writer.template.fixed"))
                if let caution = ReplyTemplates.caution(kind, analysis: analysis, country: item.rulesCountry, checked: item.checkedValues), !caution.isEmpty {
                    Text(caution).foregroundStyle(Palette.ink).bold()
                }
            }
        }
    }

    private var senderSection: some View {
        Section {
            TextField(T("writer.sender.name"), text: $senderName).textContentType(.name)
            TextField(T("writer.sender.address"), text: $senderAddress, axis: .vertical)
                .lineLimit(2...4).textContentType(.fullStreetAddress)
            TextField(T("writer.place"), text: $place).textContentType(.addressCity)
        } header: {
            Text(T("writer.sender"))
        } footer: {
            Text(T("writer.sender.local"))
        }
    }

    private var outputSection: some View {
        Section {
            if let pdf {
                ShareLink(item: pdf) { Text(T("writer.share")) }
                    .simultaneousGesture(TapGesture().onEnded { onUsed() })
            } else {
                Button(T("writer.make")) {
                    pdf = ReplyPDF.make(senderName: senderName, senderAddress: senderAddress, recipient: recipient,
                                        subject: subject, body: text, place: place, date: .now)
                    failed = pdf == nil
                    if !failed { Haptics.success() }
                }
            }
            Button(T("writer.copy")) {
                UIPasteboard.general.string = [subject, text, senderName].filter { !$0.isEmpty }.joined(separator: "\n\n")
                Haptics.success()
                onUsed()
            }
        } footer: {
            VStack(alignment: .leading, spacing: 6) {
                if failed { Text(T("writer.failed")).foregroundStyle(Palette.ink).bold() }
                if missingSender { Text(T("writer.sender.missing")).foregroundStyle(Palette.ink).bold() }
                Text(T("writer.footer"))
            }
        }
        .tint(Palette.ink)
    }

    private func load() {
        guard !isLoaded else { return }
        if let draft = item.draft, let saved = ReplyTemplates.Kind(rawValue: draft.kind) {
            kind = saved
            recipient = draft.recipient
            subject = draft.subject
            text = draft.body
        } else {
            recipient = analysis.sender.name
            fill(kinds.first ?? .documents)
        }
        isLoaded = true
    }

    private func choose(_ new: ReplyTemplates.Kind) {
        guard new != kind else { return }
        if isEdited { wanted = new } else { apply(new) }
    }

    private func apply(_ new: ReplyTemplates.Kind) {
        wanted = nil
        fill(new)
        // Unveränderte Vorlage braucht keinen gespeicherten Entwurf.
        changed()
    }

    private func fill(_ new: ReplyTemplates.Kind) {
        let draft = template(new)
        kind = new
        subject = draft.subject
        text = draft.body
    }

    private func changed() {
        pdf = nil
        failed = false
        guard isLoaded else { return }
        let hasOwnRecipient = recipient != analysis.sender.name
        item.draft = isEdited || hasOwnRecipient
            ? ReplyDraft(kind: kind.rawValue, recipient: recipient, subject: subject, body: text) : nil
    }
}

/// Frist in den Kalender eintragen. Nutzt das Eintragen-Fenster von iOS: Briefklar bekommt dafür
/// keinen Zugriff auf den Kalender und liest nichts daraus.
struct CalendarSheet: UIViewControllerRepresentable {
    let title: String
    let date: Date
    /// Uhrzeit eines Termins; ohne sie wird es ein ganztägiger Eintrag.
    var time: ClockTime? = nil
    let notes: String
    let onClose: () -> Void

    /// Hinweise des Kalenders: 3 Tage vorher und am Vortag um 9 Uhr, nur wenn das noch in der Zukunft liegt.
    static func alarms(for date: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Date] {
        [3, 1].compactMap { offset in
            calendar.date(byAdding: .day, value: -offset, to: date)
                .flatMap { calendar.date(bySettingHour: ReminderPlan.hour, minute: 0, second: 0, of: $0) }
        }.filter { $0 > now }
    }

    /// Termin mit Uhrzeit: eine Stunde, weil der Brief das Ende nicht nennt. Frist: der ganze Tag.
    static func span(date: Date, time: ClockTime?, calendar: Calendar = TextLanguage.calendar) -> (start: Date, end: Date, isAllDay: Bool) {
        if let time, let start = time.on(date, calendar: calendar) { return (start, start.addingTimeInterval(3600), false) }
        let day = calendar.startOfDay(for: date)
        return (day, day, true)
    }

    func makeUIViewController(context: Context) -> EKEventEditViewController {
        let store = EKEventStore()
        let event = EKEvent(eventStore: store)
        event.title = title
        let span = Self.span(date: date, time: time)
        event.isAllDay = span.isAllDay
        event.startDate = span.start
        event.endDate = span.end
        event.notes = notes
        for alarm in Self.alarms(for: date) { event.addAlarm(EKAlarm(absoluteDate: alarm)) }
        let controller = EKEventEditViewController()
        controller.eventStore = store
        controller.event = event
        controller.editViewDelegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: EKEventEditViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onClose: onClose) }

    final class Coordinator: NSObject, EKEventEditViewDelegate {
        let onClose: () -> Void
        init(onClose: @escaping () -> Void) { self.onClose = onClose }

        func eventEditViewController(_ controller: EKEventEditViewController, didCompleteWith action: EKEventEditViewAction) {
            onClose()
        }
    }
}
