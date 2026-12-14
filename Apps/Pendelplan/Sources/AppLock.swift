import Foundation
import LocalAuthentication
import Observation

/// App-Sperre mit Face ID (oder Code des iPhones). Sperrt beim Start und wenn die App in den Hintergrund geht.
@MainActor
@Observable
final class AppLock {
    static let storageKey = "app.lock.enabled"

    private(set) var isEnabled: Bool
    private(set) var isLocked: Bool
    private(set) var isChecking = false

    init() {
        let enabled = UserDefaults.standard.bool(forKey: Self.storageKey)
        // Automatische Bildschirmfotos laufen nie gesperrt.
        let shot = UserDefaults.standard.string(forKey: "shotStage") != nil
        isEnabled = enabled
        isLocked = enabled && !shot
    }

    /// Kann dieses iPhone die Sperre überhaupt (Face ID, Touch ID oder Code eingerichtet)?
    static var isAvailable: Bool {
        LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: nil)
    }

    /// Name der Methode für Texte: Face ID, Touch ID oder Code.
    static var biometryKey: String {
        let context = LAContext()
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        switch context.biometryType {
        case .faceID: return "lock.faceid"
        case .touchID: return "lock.touchid"
        default: return "lock.passcode"
        }
    }

    func lockIfEnabled() {
        if isEnabled { isLocked = true }
    }

    func unlock() async {
        guard isLocked, !isChecking else { return }
        isChecking = true
        defer { isChecking = false }
        let context = LAContext()
        do {
            let ok = try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: T("lock.reason"))
            if ok { isLocked = false }
        } catch {
            // Abgebrochen oder fehlgeschlagen: bleibt gesperrt, der Knopf bleibt sichtbar.
        }
    }

    /// Einschalten nur nach erfolgreicher Prüfung, damit sich niemand aus Versehen aussperrt.
    func enable() async -> Bool {
        let context = LAContext()
        do {
            let ok = try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: T("lock.reason"))
            if ok { setEnabled(true) }
            return ok
        } catch {
            return false
        }
    }

    func disable() {
        setEnabled(false)
        isLocked = false
    }

    private func setEnabled(_ on: Bool) {
        isEnabled = on
        UserDefaults.standard.set(on, forKey: Self.storageKey)
    }
}
