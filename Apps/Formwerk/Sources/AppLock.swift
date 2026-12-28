import LocalAuthentication
import Observation
import SwiftUI

/// Die zwei Fragen der Sperre an das iPhone. Eigener Typ mit benannten Angaben, damit Tests beide ersetzen und nie das echte System fragen.
struct LockCheck {
    /// Ist auf dem iPhone ein Code eingerichtet?
    let hasPasscode: @MainActor () -> Bool
    /// Face ID, Touch ID oder Code. `true` nur, wenn das iPhone die Person bestätigt hat.
    let confirm: @MainActor () async -> Bool

    static let iPhone = LockCheck(hasPasscode: { AppLock.systemHasPasscode() }, confirm: { await AppLock.askSystem() })
}

/// Sperre mit Face ID, Touch ID oder iPhone-Code vor den Körperfotos. Freiwillig, im Profil einschaltbar.
@MainActor
@Observable
final class AppLock {
    static let key = "formwerk.lock"

    private(set) var isOn: Bool
    private(set) var isLocked: Bool
    @ObservationIgnored private var isAsking = false
    /// Von selbst fragt die App je Sperre nur einmal; wer abbricht, tippt danach auf „Entsperren“ (sonst Endlosschleife).
    @ObservationIgnored private var mayAskByItself = true
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let check: LockCheck
    /// Der iPhone-Code wurde abgeschaltet: Entsperren geht erst wieder, wenn einer eingerichtet ist. Das steht dann auf dem Sperrbild.
    private(set) var needsPasscode = false

    init(defaults: UserDefaults = .standard, check: LockCheck = .iPhone) {
        self.defaults = defaults
        self.check = check
        let on = defaults.bool(forKey: Self.key)
        isOn = on
        isLocked = on
    }

    /// Ein- und Ausschalten verlangt beides Mal die Prüfung. `false` = nicht geändert (abgebrochen oder kein Code eingerichtet).
    func set(_ on: Bool) async -> Bool {
        guard on != isOn else { return true }
        // Ohne Code gibt es nichts zu prüfen: sofort „nicht geändert“, ohne das System zu fragen.
        guard check.hasPasscode(), await check.confirm() else { return false }
        isOn = on
        defaults.set(on, forKey: Self.key)
        return true
    }

    func lockIfNeeded() {
        guard isOn, !isAsking, !isLocked else { return }
        isLocked = true
        mayAskByItself = true
    }

    func unlock(automatic: Bool = false) async {
        guard isLocked, !isAsking, !automatic || mayAskByItself else { return }
        mayAskByItself = false
        // Ohne Code bleibt gesperrt, und der Grund steht sofort da.
        needsPasscode = !check.hasPasscode()
        guard !needsPasscode else { return }
        isAsking = true
        defer { isAsking = false }
        if await check.confirm() {
            isLocked = false
        } else {
            needsPasscode = !check.hasPasscode()
        }
    }

    /// Nach „Alle Daten löschen“.
    func reset() {
        defaults.removeObject(forKey: Self.key)
        isOn = false
        isLocked = false
        needsPasscode = false
    }

    static func systemHasPasscode() -> Bool {
        var error: NSError?
        // Nur „kein Code eingerichtet“ zählt; andere Gründe (z. B. gerade gesperrt) gehen von selbst vorbei.
        return LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) || error?.code != LAError.passcodeNotSet.rawValue
    }

    static func askSystem() async -> Bool {
        let context = LAContext()
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) else { return false }
        return (try? await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: T("lock.reason"))) ?? false
    }
}

/// Deckt den Bildschirm ab, sobald die App nicht im Vordergrund ist (sonst läge ein Körperfoto als Vorschau im
/// App-Umschalter) und solange sie gesperrt ist. Auch an Vollbild-Seiten anbringen: Sie liegen über der Hauptansicht.
struct PrivacyShield: ViewModifier {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(AppLock.self) private var lock

    func body(content: Content) -> some View {
        content
            .overlay {
                if scenePhase != .active || lock.isLocked {
                    cover
                }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .background { lock.lockIfNeeded() }
                if phase == .active { Task { await lock.unlock(automatic: true) } }
            }
            .task { if scenePhase == .active { await lock.unlock(automatic: true) } }
    }

    private var cover: some View {
        ZStack {
            Ink.ground.ignoresSafeArea()
            VStack(spacing: 20) {
                Text("Formwerk").font(.title2.weight(.semibold)).foregroundStyle(Ink.text)
                if lock.isLocked, scenePhase == .active {
                    if lock.needsPasscode {
                        Text(T("lock.noPasscode")).font(.body).foregroundStyle(Ink.text).multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Button(T("lock.open")) { Task { await lock.unlock() } }
                        .buttonStyle(.formMain)
                        .frame(maxWidth: 260)
                }
            }
            .padding(24)
        }
    }
}

extension View {
    func privacyShield() -> some View { modifier(PrivacyShield()) }
}
