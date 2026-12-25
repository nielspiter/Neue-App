import SwiftUI
import LocalAuthentication
import Observation
import PhotoCore

/// Sperre mit Face ID oder Gerätecode. Die Liste zeigt, was wo an Wertsachen steht, deshalb auf Wunsch gesperrt.
/// Der Sperrbildschirm liegt in einem eigenen Fenster über allem, auch über Kamera, Bezahlseite und offenen Blättern.
@MainActor
@Observable
final class AppLock {
    static let key = "habgut.lockEnabled"

    private(set) var isEnabled: Bool
    private(set) var isLocked: Bool
    /// Verdeckt, solange die App nicht vorn ist (sonst zeigt die App-Übersicht des iPhones die Liste).
    private(set) var isCovered = false
    @ObservationIgnored private var askedSinceLock = false
    @ObservationIgnored private var window: UIWindow?

    init() {
        let enabled = UserDefaults.standard.bool(forKey: Self.key)
        isEnabled = enabled
        isLocked = enabled && !UserDefaults.standard.bool(forKey: "seedDemo")
    }

    /// Einschalten nur nach erfolgreicher Prüfung, damit sich niemand aussperrt; Ausschalten ebenso, damit es kein Fremder tut.
    func setEnabled(_ on: Bool) async {
        guard on != isEnabled, await authenticate() else { return }
        isEnabled = on
        UserDefaults.standard.set(on, forKey: Self.key)
    }

    /// Beim Löschen aller Daten: Es gibt nichts mehr zu schützen.
    func reset() {
        isEnabled = false
        isLocked = false
        UserDefaults.standard.removeObject(forKey: Self.key)
        updateWindow()
    }

    func phaseChanged(_ phase: ScenePhase) {
        switch phase {
        case .background:
            if isEnabled {
                isLocked = true
                askedSinceLock = false
            }
            isCovered = isEnabled
        case .inactive:
            isCovered = isEnabled
        case .active:
            isCovered = false
            // Einmal von selbst fragen; bricht der Nutzer ab, wartet der Knopf (sonst käme die Frage endlos wieder).
            if isLocked, !askedSinceLock { Task { await unlock() } }
        @unknown default:
            break
        }
        updateWindow()
    }

    func unlock() async {
        askedSinceLock = true
        if await authenticate() { isLocked = false }
        updateWindow()
    }

    private func updateWindow() {
        guard isLocked || isCovered else {
            window?.isHidden = true
            window = nil
            return
        }
        guard window == nil else { return }
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let scene = scenes.first else { return }
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        let cover = UIWindow(windowScene: scene)
        cover.windowLevel = .alert + 1
        cover.rootViewController = UIHostingController(rootView: LockScreen(lock: self))
        cover.isHidden = false
        window = cover
    }

    private func authenticate() async -> Bool {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            // Nur wenn das iPhone gar keinen Code mehr hat, gibt es nichts zu prüfen; sonst bleibt es zu.
            return error?.code == LAError.Code.passcodeNotSet.rawValue
        }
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

/// Bildschirm vor der gesperrten Liste: die Wohnungstür, ohne Namen und Beträge.
struct LockScreen: View {
    let lock: AppLock

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer(minLength: 24)
            Image("m-tuer").resizable().interpolation(.high).scaledToFit().frame(maxHeight: 220).accessibilityHidden(true)
            if lock.isLocked {
                Text(T("lock.title")).font(.title2.weight(.semibold)).foregroundStyle(Tone.ink).padding(.top, 28)
                Text(T("lock.body")).font(.body).foregroundStyle(Tone.mute).padding(.top, 6)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 24)
            if lock.isLocked {
                Button(T("lock.button")) { Task { await lock.unlock() } }.buttonStyle(MainButton())
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Tone.page.ignoresSafeArea())
        .environment(\.locale, AppLang.locale)
    }
}
