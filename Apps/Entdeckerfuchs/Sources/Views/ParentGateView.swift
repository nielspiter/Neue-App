import SwiftUI
import PhotoCore

/// Elternsperre: eine Rechenaufgabe, deren Zahl als Wort dasteht. Kleine Kinder können sie nicht lösen.
/// Schützt Bezahlseite, Zustimmung, Einstellungen und alle Links nach außen.
struct ParentGateView: View {
    @Environment(\.theme) private var theme
    let reason: String
    let onPass: () -> Void
    let onCancel: () -> Void

    @State private var task = ParentGateTask.random()
    @State private var input = ""
    @State private var wrong = false
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Spacer()
                Button(action: onCancel) {
                    Image(systemName: "xmark.circle.fill").font(.title).foregroundStyle(.secondary)
                }
                .accessibilityLabel(T("common.close"))
            }
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 44))
                .foregroundStyle(theme.gradient)
            Text(T("gate.title")).font(theme.heading(.title))
            Text(reason).font(theme.font(.body)).foregroundStyle(.secondary)
            Text(task.prompt)
                .font(theme.font(.title3, weight: .semibold))
                .padding(.top, 6)
            TextField(T("gate.placeholder"), text: $input)
                .keyboardType(.numberPad)
                .font(theme.font(.title2, weight: .bold))
                .padding(14)
                .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 12))
                .focused($focused)
                .accessibilityLabel(T("gate.placeholder"))
            if wrong {
                Label(T("gate.wrong"), systemImage: "arrow.counterclockwise")
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.orange)
            }
            Spacer()
            Button(T("gate.confirm")) { check() }
                .buttonStyle(.primary)
                .disabled(input.isEmpty)
        }
        .padding(24)
        .screenBackground()
        .onAppear { focused = true }
    }

    private func check() {
        if task.isCorrect(input) {
            Haptics.success()
            onPass()
        } else {
            Haptics.warning()
            wrong = true
            input = ""
            task = ParentGateTask.random()
        }
    }
}

/// Aufgabe "Was ist dreizehn mal sieben?" mit Zahlwörtern, Antwort als Ziffern (für Grundschulkinder zu schwer).
struct ParentGateTask: Equatable {
    let a: Int
    let b: Int

    var answer: Int { a * b }
    var prompt: String { T("gate.prompt", Self.word(a), Self.word(b)) }

    func isCorrect(_ text: String) -> Bool {
        Int(text.trimmingCharacters(in: .whitespaces)) == answer
    }

    static func random() -> ParentGateTask {
        ParentGateTask(a: Int.random(in: 12...19), b: Int.random(in: 3...8))
    }

    static func word(_ n: Int) -> String { T("num.\(n)") }
}

/// Bildschirm hinter der Elternsperre zeigen: erst die Sperre, dann der Inhalt.
struct ParentGated<Content: View>: View {
    let reason: String
    let onCancel: () -> Void
    @ViewBuilder var content: () -> Content
    /// Für das Bildschirmfoto der Zustimmung (`-shotConsent YES`) ist die Sperre schon gelöst.
    @State private var passed = UserDefaults.standard.bool(forKey: "shotConsent")

    var body: some View {
        if passed {
            content()
        } else {
            ParentGateView(reason: reason, onPass: { withAnimation { passed = true } }, onCancel: onCancel)
        }
    }
}
