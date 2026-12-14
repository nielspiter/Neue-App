import SwiftUI
import LocalAuthentication

/// App-Sperre mit Face ID, Touch ID oder Gerätecode (Einstellung unter „Ich“). Nichts verlässt das iPhone.
enum AppSperre {
    static let key = "appLockEnabled"

    /// Ob das Gerät überhaupt eine Sperre anbietet (Code gesetzt).
    static var verfuegbar: Bool {
        LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: nil)
    }

    static func entsperren() async -> Bool {
        let kontext = LAContext()
        guard kontext.canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) else { return true }
        return (try? await kontext.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: T("lock.reason"))) ?? false
    }
}

/// Deckt die App ab, solange sie gesperrt ist; sperrt beim Wechsel in den Hintergrund.
struct SperrSchicht: ViewModifier {
    @AppStorage(AppSperre.key) private var aktiv = false
    @Environment(\.scenePhase) private var phase
    @State private var gesperrt = true
    @State private var pruefe = false

    func body(content: Content) -> some View {
        ZStack {
            content
            if aktiv && gesperrt {
                VStack(spacing: 20) {
                    Image(systemName: "lock")
                        .font(.system(size: 40, weight: .regular))
                        .foregroundStyle(stil.tinte)
                    Text(T("lock.title"))
                        .font(stil.text)
                        .foregroundStyle(stil.tinte)
                    Button(T("lock.unlock")) { Task { await entsperren() } }
                        .buttonStyle(.borderedProminent)
                        .tint(stil.tinte)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(stil.papier.ignoresSafeArea())
            }
        }
        .task { if aktiv { await entsperren() } }
        .onChange(of: phase) { _, neu in
            if neu == .background { gesperrt = true }
            if neu == .active, aktiv, gesperrt { Task { await entsperren() } }
        }
    }

    @MainActor
    private func entsperren() async {
        guard !pruefe else { return }
        pruefe = true
        defer { pruefe = false }
        if await AppSperre.entsperren() { gesperrt = false }
    }
}

extension View {
    func appSperre() -> some View { modifier(SperrSchicht()) }
}
