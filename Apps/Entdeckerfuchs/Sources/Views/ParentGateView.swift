import SwiftUI
import PhotoCore

/// Elternsperre: eine Rechenaufgabe, deren Zahlen als Wörter dastehen. Kleine Kinder können sie nicht lösen.
/// Schützt Bezahlseite, Zustimmung, Einstellungen, Löschen und alle Links nach außen.
struct ParentGateView: View {
    let reason: String
    let onPass: () -> Void
    let onCancel: () -> Void

    /// Nach so vielen falschen Antworten schließt sich die Sperre.
    static let maxTries = 3

    @State private var task = ParentGateTask.random()
    @State private var input = ""
    @State private var misses = 0
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                CloseButton(action: onCancel)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("gate.title"))
                        .font(.fox(.largeTitle, .heavy))
                        .accessibilityAddTraits(.isHeader)
                    Text(reason).font(.fox(.body)).foregroundStyle(Color.foxQuiet)
                    Text(task.prompt).font(.fox(.title2, .bold)).padding(.top, 12)
                    TextField(T("gate.placeholder"), text: $input)
                        .keyboardType(.numberPad)
                        .font(.fox(.title2, .bold))
                        .padding(.horizontal, 16)
                        .frame(minHeight: 56)
                        .background(Color.foxPaper, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color.foxLine, lineWidth: 1.5))
                        .focused($focused)
                    if misses > 0 {
                        Text(T("gate.wrong")).font(.fox(.subheadline, .semibold)).foregroundStyle(Color.foxAccentText)
                    }
                }
                .foregroundStyle(Color.foxInk)
                .padding(.horizontal, 24)
                .padding(.top, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            Button(T("gate.confirm")) { check() }
                .buttonStyle(FoxButtonStyle(height: 56))
                .disabled(input.trimmingCharacters(in: .whitespaces).isEmpty)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
        }
        .foxBackground()
        .onAppear { focused = true }
    }

    private func check() {
        if task.isCorrect(input) {
            Haptics.success()
            onPass()
            return
        }
        Haptics.warning()
        misses += 1
        input = ""
        task = ParentGateTask.random()
        if misses >= Self.maxTries { onCancel() }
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
/// Geht die App in den Hintergrund, ist die Sperre wieder zu.
struct ParentGated<Content: View>: View {
    let reason: String
    let onCancel: () -> Void
    let content: () -> Content
    @State private var passed: Bool
    @Environment(\.scenePhase) private var scenePhase

    init(reason: String, onCancel: @escaping () -> Void, passedAtStart: Bool = false, @ViewBuilder content: @escaping () -> Content) {
        self.reason = reason
        self.onCancel = onCancel
        self.content = content
        // Für Bildschirmfotos ist die Sperre schon gelöst (nur in Test-Fassungen, siehe `ShotArgs`).
        let shot = ShotArgs.flag("shotConsent") || ShotArgs.flag("showPaywall") || ShotArgs.flag("seedDemo")
        _passed = State(initialValue: passedAtStart || shot)
    }

    var body: some View {
        Group {
            if passed {
                content()
            } else {
                ParentGateView(reason: reason, onPass: {
                    withAnimation { passed = true }
                }, onCancel: onCancel)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { passed = false }
        }
    }
}
