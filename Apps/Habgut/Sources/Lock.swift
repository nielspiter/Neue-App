import SwiftUI
import LocalAuthentication
import Observation

/// Sperre mit Face ID oder Gerätecode. Die Liste zeigt, was wo an Wertsachen steht, deshalb auf Wunsch gesperrt.
@MainActor
@Observable
final class AppLock {
    static let key = "habgut.lockEnabled"

    private(set) var isEnabled: Bool
    private(set) var isLocked: Bool

    init() {
        let enabled = UserDefaults.standard.bool(forKey: Self.key)
        isEnabled = enabled
        isLocked = enabled && !UserDefaults.standard.bool(forKey: "seedDemo")
    }

    /// Einschalten nur nach erfolgreicher Prüfung, damit sich niemand aussperrt.
    func setEnabled(_ on: Bool) async {
        if on {
            guard await authenticate() else { return }
        }
        isEnabled = on
        UserDefaults.standard.set(on, forKey: Self.key)
    }

    func lockIfEnabled() {
        if isEnabled { isLocked = true }
    }

    func unlock() async {
        if await authenticate() { isLocked = false }
    }

    private func authenticate() async -> Bool {
        let context = LAContext()
        var error: NSError?
        // Ohne Gerätecode gibt es keine Sperre; dann nicht aussperren.
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else { return true }
        do {
            return try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: T("lock.reason"))
        } catch {
            return false
        }
    }

    static var isAvailable: Bool {
        LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: nil)
    }
}

/// Bildschirm vor der gesperrten Liste.
struct LockScreen: View {
    @Environment(\.theme) private var theme
    let onUnlock: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 64))
                .foregroundStyle(theme.accent)
                .accessibilityHidden(true)
            Text(T("lock.title")).font(theme.heading(.title2))
            Text(T("lock.body")).font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Spacer()
            Button(T("lock.button"), action: onUnlock).buttonStyle(.primary)
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemBackground).ignoresSafeArea())
    }
}
