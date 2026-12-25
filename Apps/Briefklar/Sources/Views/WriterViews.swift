import SwiftUI
import EventKit
import EventKitUI
import PhotoCore

/// Antwort als richtiger Brief: Baustein wählen, Absender einmal eintragen, Text bearbeiten, als PDF teilen oder drucken.
struct ReplyWriterView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @AppStorage(SenderProfile.nameKey) private var senderName = ""
    @AppStorage(SenderProfile.addressKey) private var senderAddress = ""
    @AppStorage("briefklar.sender.place") private var place = ""

    let analysis: LetterAnalysis
    var onUsed: (() -> Void)?

    @State private var kind: ReplyTemplates.Kind = .ai
    @State private var recipient = ""
    @State private var subject = ""
    @State private var text = ""
    @State private var pdf: URL?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("writer.template"), selection: $kind) {
                        ForEach(ReplyTemplates.kinds(for: analysis)) { Text($0.title).tag($0) }
                    }
                } footer: {
                    Text(kind == .ai ? T("writer.template.ai") : T("writer.template.fixed"))
                }
                Section(T("writer.sender")) {
                    TextField(T("writer.sender.name"), text: $senderName).textContentType(.name)
                    TextField(T("writer.sender.address"), text: $senderAddress, axis: .vertical)
                        .lineLimit(2...4).textContentType(.fullStreetAddress)
                    TextField(T("writer.place"), text: $place).textContentType(.addressCity)
                }
                Section(T("writer.recipient")) {
                    TextField(T("writer.recipient"), text: $recipient, axis: .vertical).lineLimit(2...5)
                }
                Section(T("writer.subject")) {
                    TextField(T("writer.subject"), text: $subject, axis: .vertical).lineLimit(1...4)
                }
                Section {
                    TextEditor(text: $text)
                        .font(.system(.callout, design: .serif))
                        .frame(minHeight: 260)
                } header: {
                    Text(T("writer.body"))
                } footer: {
                    Text(T("reply.placeholders"))
                }
                Section {
                    if let pdf {
                        ShareLink(item: pdf) {
                            Label(T("writer.share"), systemImage: "square.and.arrow.up")
                        }
                        .simultaneousGesture(TapGesture().onEnded { onUsed?() })
                    } else {
                        Button {
                            pdf = ReplyPDF.make(senderName: senderName, senderAddress: senderAddress, recipient: recipient,
                                                subject: subject, body: text, place: place, date: .now)
                            Haptics.success()
                        } label: {
                            Label(T("writer.make"), systemImage: "doc.richtext")
                        }
                    }
                    Button {
                        UIPasteboard.general.string = [subject, text].filter { !$0.isEmpty }.joined(separator: "\n\n")
                        Haptics.success()
                        onUsed?()
                    } label: {
                        Label(T("reply.copy"), systemImage: "doc.on.doc")
                    }
                } footer: {
                    Text(T("writer.footer"))
                }
            }
            .navigationTitle(T("writer.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
            .onAppear {
                kind = ReplyTemplates.kinds(for: analysis).first ?? .documents
                recipient = analysis.sender.name
                apply(kind)
            }
            .onChange(of: kind) { _, new in apply(new) }
            .onChange(of: text) { _, _ in pdf = nil }
            .onChange(of: subject) { _, _ in pdf = nil }
            .onChange(of: recipient) { _, _ in pdf = nil }
            .onChange(of: senderName) { _, _ in pdf = nil }
            .onChange(of: senderAddress) { _, _ in pdf = nil }
        }
    }

    private func apply(_ kind: ReplyTemplates.Kind) {
        let draft = ReplyTemplates.draft(kind, analysis: analysis)
        subject = draft.subject
        text = draft.body
        pdf = nil
    }
}

/// Frist in den Kalender eintragen. Nutzt das Eintragen-Fenster von iOS: Briefklar bekommt dafür
/// keinen Zugriff auf den Kalender und liest nichts daraus.
struct CalendarSheet: UIViewControllerRepresentable {
    let title: String
    let date: Date
    let notes: String
    let onClose: () -> Void

    func makeUIViewController(context: Context) -> EKEventEditViewController {
        let store = EKEventStore()
        let event = EKEvent(eventStore: store)
        event.title = title
        event.isAllDay = true
        event.startDate = Calendar.current.startOfDay(for: date)
        event.endDate = event.startDate
        event.notes = notes
        if let early = Calendar.current.date(byAdding: .day, value: -3, to: event.startDate) {
            event.addAlarm(EKAlarm(absoluteDate: Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: early) ?? early))
        }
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

/// "Wann kam der Brief an?" Davon hängt bei vielen Bescheiden die Frist ab. Die App rechnet daraus das Fristende.
struct ReceiptCard: View {
    @Environment(\.theme) private var theme
    @Binding var receivedAt: Date
    @Binding var confirmed: Bool
    let letterDate: Date?

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("receipt.title"), systemImage: "envelope.open.fill")
                    .font(theme.font(.subheadline, weight: .bold))
                    .foregroundStyle(theme.accent)
                Text(T("receipt.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                DatePicker(T("receipt.date"), selection: Binding(get: { receivedAt }, set: {
                    receivedAt = $0
                    confirmed = true
                }), in: min(letterDate ?? .distantPast, .now)...Date.now, displayedComponents: .date)
                .font(theme.font(.subheadline, weight: .semibold))
                .tint(theme.accent)
                if !confirmed {
                    Button(T("receipt.ok")) {
                        Haptics.tick()
                        confirmed = true
                    }
                    .font(theme.font(.footnote, weight: .semibold))
                    .tint(theme.accent)
                } else {
                    Label(T("receipt.done"), systemImage: "checkmark.circle.fill")
                        .font(theme.font(.footnote)).foregroundStyle(.green)
                }
            }
        }
    }
}
