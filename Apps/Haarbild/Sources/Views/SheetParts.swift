import SwiftUI

/// Rahmen aller Blätter: Titel in eigener Zeile, Kreuz rechts, Inhalt zum Scrollen, ein Knopf unten.
struct SheetFrame<Content: View>: View {
    let title: String
    let button: String
    var disabled = false
    let onClose: () -> Void
    let onButton: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 8) {
                Text(title).sectionTitle().padding(.top, 10)
                Spacer(minLength: 0)
                CloseButton(action: onClose)
            }
            .padding(.horizontal, Ink.margin)
            .padding(.top, 14)
            ScrollView {
                VStack(alignment: .leading, spacing: 22) { content() }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Ink.margin)
                    .padding(.top, 24)
                    .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            Button(button, action: onButton)
                .buttonStyle(InkButton())
                .disabled(disabled)
                .padding(.horizontal, Ink.margin)
                .padding(.vertical, 12)
                .accessibilityIdentifier("sheet.confirm")
        }
        .background(Ink.page.ignoresSafeArea())
    }
}

/// Eingabefeld mit Namen darüber und sichtbarem Rand.
struct InkField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    /// Höchstens so viele Zeichen; der Stand steht dann neben dem Namen.
    var limit: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(label).font(.subheadline.weight(.semibold)).foregroundStyle(Ink.text)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if let limit {
                    Text(verbatim: "\(text.count)/\(limit)").font(.subheadline).monospacedDigit()
                        .foregroundStyle(text.count >= limit ? Ink.text : Ink.muted)
                        .lineLimit(1)
                }
            }
            .accessibilityHidden(true)
            TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(Ink.placeholder), axis: .vertical)
                .font(.body)
                .foregroundStyle(Ink.text)
                .lineLimit(1...4)
                .padding(.horizontal, 14)
                .padding(.vertical, 14)
                .frame(minHeight: 52)
                .background(Ink.sheet, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay { RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Ink.line, lineWidth: 1) }
                .accessibilityLabel(label)
                .onChange(of: text) { _, new in
                    if let limit, new.count > limit { text = String(new.prefix(limit)) }
                }
        }
    }
}

/// Nachfragen oder etwas ergänzen. Dieselben Fotos werden mit den Angaben noch einmal ausgewertet.
struct AskSheet: View {
    @Environment(\.dismiss) private var dismiss
    /// Der Schalter gilt sofort, auch ohne neue Auswertung.
    @Binding var hasLoss: Bool
    let onAsk: ([String: String]) -> Void
    @State private var question = ScreenshotSupport.askText
    @State private var fact = ""

    /// Der Kern schickt höchstens so viele Zeichen für beide Felder zusammen, mit ihren Namen, und schneidet den Rest still ab.
    private static let total = 280

    /// Platz je Feld, damit beide immer ganz ankommen: „Name: Text; Name: Text“.
    static var limit: Int { (total - T("ask.question").count - T("ask.fact").count - 6) / 2 }

    /// Nur gefragt und nichts ergänzt: Dann gibt es keinen Grund, die Dichte neu zu schätzen.
    static func isOnlyQuestion(_ additions: [String: String]) -> Bool { additions[T("ask.fact")] == nil }

    /// Schlüssel sind die Feldnamen in der Sprache der App, wie im gemeinsamen Korrektur-Blatt.
    static func additions(question: String, fact: String) -> [String: String] {
        var out: [String: String] = [:]
        let asked = String(question.trimmingCharacters(in: .whitespacesAndNewlines).prefix(limit))
        let known = String(fact.trimmingCharacters(in: .whitespacesAndNewlines).prefix(limit))
        if !asked.isEmpty { out[T("ask.question")] = asked }
        if !known.isEmpty { out[T("ask.fact")] = known }
        return out
    }

    private var symptoms: [Symptom] {
        let typed = Symptom.found(in: question) + Symptom.found(in: fact)
        return Symptom.allCases.filter(typed.contains) + (asksLoss ? [.lossAsked] : []) + (hasLoss ? [.loss] : [])
    }

    private var asksLoss: Bool { Symptom.mentionsLoss(question) || Symptom.mentionsLoss(fact) }

    private var additions: [String: String] { Self.additions(question: question, fact: fact) }

    /// Nichts geschrieben, nur geschaltet: Dafür braucht es keine neue Auswertung.
    private var isOnlySwitch: Bool { additions.isEmpty && hasLoss }

    var body: some View {
        SheetFrame(title: T("ask.button"), button: isOnlySwitch ? T("ask.done") : T("ask.send"),
                   disabled: additions.isEmpty && !hasLoss, onClose: { dismiss() }, onButton: {
            let values = additions
            dismiss()
            if !values.isEmpty { onAsk(values) }
        }) {
            InkField(label: T("ask.question"), placeholder: T("ask.question.p"), text: $question, limit: Self.limit)
            InkField(label: T("ask.fact"), placeholder: T("ask.fact.p"), text: $fact, limit: Self.limit)
            // Der Rat zur Praxis steht sofort da, ohne auf eine Antwort zu warten.
            DoctorSection(hint: DoctorHint(nil, symptoms: symptoms), loss: $hasLoss, showsSwitch: true)
            Text(T("ask.foot")).font(.subheadline).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
        }
        .interactiveDismissDisabled(!additions.isEmpty)
        .presentationDetents([.large])
        .presentationBackground(Ink.page)
    }
}

/// „Haare fallen plötzlich oder stark aus“: freiwillig, und die einzige Art, das anzugeben. Aus getipptem Text wird es nie abgeleitet.
struct LossSwitch: View {
    @Binding var isOn: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(T("symptom.loss"), isOn: $isOn)
                .font(.body).foregroundStyle(Ink.text)
                .tint(Ink.toggle)
                .padding(.trailing, 2)
                .accessibilityIdentifier("loss.switch")
            Text(T("loss.sub")).font(.subheadline).foregroundStyle(Ink.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Hinweis oder Frage zur Hautarztpraxis, dazu die Antworten: der Schalter und „Trifft nicht zu“.
struct DoctorSection: View {
    let hint: DoctorHint?
    @Binding var loss: Bool
    let showsSwitch: Bool
    /// Fehlt beim Tippen: Dort ist noch nichts gefragt.
    var onDecline: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let hint { DoctorNote(hint: hint) }
            if showsSwitch { LossSwitch(isOn: $loss) }
            if let onDecline, hint?.question != nil {
                Button(T("doctor.no"), action: onDecline)
                    .buttonStyle(InkTextButton())
                    .accessibilityIdentifier("doctor.no")
            }
        }
    }
}
