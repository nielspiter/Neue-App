import SwiftUI
import PhotoCore

/// Elternsperre: eine Rechenaufgabe, deren Zahlen als Wörter dastehen. Kleine Kinder können sie nicht lösen.
/// Schützt Bezahlseite, Zustimmung, Einstellungen, Löschen und alle Links nach außen.
struct ParentGateView: View {
    let reason: String
    let onPass: () -> Void
    let onCancel: () -> Void
    /// Bei der Einrichtung sitzen die Eltern schon da, sonst sagt der Fuchs Kindern, die nicht lesen, dass jetzt ein Erwachsener dran ist.
    var speaks = true

    /// Nach so vielen falschen Antworten schließt sich die Sperre.
    static let maxTries = ParentGatePause.tries

    @State private var reader = ReadAloud()
    @State private var paused = ParentGatePause.isActive()

    @State private var task = ParentGateTask.random()
    @State private var input = ""
    /// Gespeichert: Schließen und neu öffnen gibt keine frischen Versuche.
    @State private var misses = ParentGatePause.misses()
    @FocusState private var focused: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    entrance
                    room
                }
                .padding(.bottom, 24)
                .background(alignment: .top) { Color.burrowSky.frame(height: 400).offset(y: -399) }
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .background(Color.earth)
            EarthFooter {
                Button(T("gate.confirm")) { check() }
                    .buttonStyle(FoxButtonStyle())
                    .disabled(paused || input.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .topBar(.burrowSky)
        .overlay(alignment: .topTrailing) {
            CloseButton(action: onCancel).padding(.trailing, 20).padding(.top, 2)
        }
        .background { SkyAndEarth() }
        .onAppear {
            focused = !paused
            if speaks, FamilyProfile(answers: OnboardingStore.load()).autoRead {
                reader.speak([.init(T("gate.title") + "."), .init(T("gate.voice"))])
            }
        }
        .onDisappear { reader.stop() }
        .task(id: paused) {
            guard paused else { return }
            while ParentGatePause.isActive(), !Task.isCancelled { try? await Task.sleep(nanoseconds: 500_000_000) }
            guard !Task.isCancelled else { return }
            paused = false
            focused = true
        }
    }

    /// Der Fuchs sitzt vor dem Bau und passt auf. Bei sehr großer Schrift bleibt nur die Wiese, damit die Aufgabe zu sehen ist.
    private var entrance: some View {
        let big = typeSize.isAccessibilitySize
        return VStack(spacing: 0) {
            Text(T("gate.title"))
                .font(.fox(.largeTitle, .heavy))
                .foregroundStyle(Color.foxInk)
                .minimumScaleFactor(0.6)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 20)
                .padding(.trailing, 76)
                .padding(.top, 4)
                .background(Color.burrowSky)
            HillStage(height: big ? 56 : 112) {
                if !big {
                    FoxView(pose: .sit, width: 74, look: CGPoint(x: -0.6, y: 0.4), mood: misses > 0 ? .unsure : .calm)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.trailing, 44)
                }
            }
        }
    }

    /// Die Kammer mit der Rechenaufgabe.
    private var room: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(reason).font(.fox(.body)).foregroundStyle(Color.foxQuiet)
            if paused {
                Text(T("gate.pause")).font(.fox(.title2, .bold))
            } else {
                Text(task.prompt).font(.fox(.title2, .bold)).fixedSize(horizontal: false, vertical: true)
                TextField(T("gate.placeholder"), text: $input)
                    .keyboardType(.numberPad)
                    .font(.fox(.title2, .bold))
                    .padding(.horizontal, 16)
                    .frame(minHeight: 56)
                    .background(Color.burrowSky, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.foxOutline, lineWidth: 1.5))
                    .focused($focused)
                if misses > 0 {
                    Text(T("gate.wrong")).font(.fox(.subheadline, .semibold)).foregroundStyle(Color.foxAccentText)
                }
            }
        }
        .foregroundStyle(Color.foxInk)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 30)
        .padding(.top, 26)
        .padding(.bottom, 24)
        .chamber(seed: 3)
        .padding(.horizontal, 12)
    }

    private func check() {
        if task.isCorrect(input) {
            Haptics.success()
            ParentGatePause.clearMisses()
            onPass()
            return
        }
        Haptics.warning()
        misses = ParentGatePause.miss()
        input = ""
        task = ParentGateTask.random()
        if ParentGatePause.isActive() { onCancel() }
    }
}

/// Nach drei falschen Antworten ist die Sperre eine Minute zu: Durchprobieren lohnt sich nicht.
enum ParentGatePause {
    static let seconds: TimeInterval = 60
    static let tries = 3
    private static let key = "kids.gatePauseStart"

    private static let missKey = "kids.gateMisses"

    static func misses(defaults: UserDefaults = .standard) -> Int { defaults.integer(forKey: missKey) }
    static func clearMisses(defaults: UserDefaults = .standard) { defaults.removeObject(forKey: missKey) }

    /// Zählt eine falsche Antwort. Die dritte schließt die Sperre für eine Minute, danach wird neu gezählt.
    @discardableResult
    static func miss(now: Date = .now, defaults: UserDefaults = .standard) -> Int {
        let count = misses(defaults: defaults) + 1
        if count >= tries {
            start(now: now, defaults: defaults)
            clearMisses(defaults: defaults)
        } else {
            defaults.set(count, forKey: missKey)
        }
        return count
    }

    static func start(now: Date = .now, defaults: UserDefaults = .standard) { defaults.set(now.timeIntervalSince1970, forKey: key) }

    /// Eine verstellte Uhr sperrt niemanden länger aus.
    static func isActive(now: Date = .now, defaults: UserDefaults = .standard) -> Bool {
        let passed = now.timeIntervalSince1970 - defaults.double(forKey: key)
        return passed >= 0 && passed < seconds
    }

    static func clear(defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: key)
        clearMisses(defaults: defaults)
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
        ParentGateTask(a: Int.random(in: 12...19), b: Int.random(in: 6...8))
    }

    static func word(_ n: Int) -> String { T("num.\(n)") }
}

/// Bildschirm hinter der Elternsperre zeigen: erst die Sperre, dann der Inhalt.
/// Geht die App in den Hintergrund, ist die Sperre wieder zu.
struct ParentGated<Content: View>: View {
    let reason: String
    let onCancel: () -> Void
    let content: () -> Content
    private let speaks: Bool
    @State private var passed: Bool
    @Environment(\.scenePhase) private var scenePhase

    init(reason: String, onCancel: @escaping () -> Void, passedAtStart: Bool = false, speaks: Bool = true, @ViewBuilder content: @escaping () -> Content) {
        self.reason = reason
        self.speaks = speaks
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
                }, onCancel: onCancel, speaks: speaks)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { passed = false }
        }
    }
}
