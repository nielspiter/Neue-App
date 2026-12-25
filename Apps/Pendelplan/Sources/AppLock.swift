import SwiftUI
import UIKit
import LocalAuthentication
import Observation

/// App-Sperre mit Face ID (oder Code des iPhones). Sperrt beim Start und wenn die App in den Hintergrund geht.
/// Der Sperrbildschirm liegt in einem eigenen Fenster über allem, also auch über offenen Blättern.
@MainActor
@Observable
final class AppLock {
    static let storageKey = "app.lock.enabled"

    private(set) var isEnabled: Bool
    private(set) var isLocked: Bool
    private(set) var isChecking = false
    /// Nach dem Sperren einmal von selbst fragen. Nach einem Abbruch wartet der Knopf, sonst käme Face ID immer wieder.
    private var asksByItself = true
    private var window: UIWindow?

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

    /// Auf den Wechsel zwischen Vordergrund und Hintergrund reagieren.
    func phaseChanged(_ phase: ScenePhase) {
        switch phase {
        case .background:
            if isEnabled {
                isLocked = true
                asksByItself = true
            }
            showWindow()
        case .inactive:
            // Abdecken, bevor iOS das Vorschaubild für den App-Umschalter macht. Nicht während Face ID fragt.
            if isEnabled && !isChecking { showWindow() }
        case .active:
            showWindow()
            if isLocked && asksByItself { Task { await unlock() } }
        @unknown default:
            break
        }
        if phase == .active && !isLocked { hideWindow() }
    }

    func unlock() async {
        guard isLocked, !isChecking else { return }
        asksByItself = false
        isChecking = true
        defer { isChecking = false }
        do {
            let ok = try await LAContext().evaluatePolicy(.deviceOwnerAuthentication, localizedReason: T("lock.reason"))
            if ok { open() }
        } catch let error as LAError where error.code == .passcodeNotSet {
            // Der Code wurde am iPhone abgeschaltet (dafür braucht man ihn). Ohne Code gäbe es keinen Weg mehr hinein.
            disable()
        } catch {
            // Abgebrochen oder fehlgeschlagen: bleibt gesperrt, der Knopf bleibt sichtbar.
        }
    }

    /// Einschalten nur nach erfolgreicher Prüfung, damit sich niemand aus Versehen aussperrt.
    func enable() async -> Bool {
        guard !isChecking else { return false }
        isChecking = true
        defer { isChecking = false }
        let ok = (try? await LAContext().evaluatePolicy(.deviceOwnerAuthentication, localizedReason: T("lock.reason"))) ?? false
        if ok { setEnabled(true) }
        return ok
    }

    func disable() {
        setEnabled(false)
        open()
    }

    private func open() {
        isLocked = false
        hideWindow()
    }

    private func setEnabled(_ on: Bool) {
        isEnabled = on
        UserDefaults.standard.set(on, forKey: Self.storageKey)
    }

    // MARK: Fenster

    private func showWindow() {
        guard isEnabled, window == nil else { return }
        guard UserDefaults.standard.string(forKey: "shotStage") == nil else { return }
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let scene = scenes.first else { return }
        scene.windows.forEach { $0.endEditing(true) }
        let window = UIWindow(windowScene: scene)
        window.windowLevel = .alert + 1
        window.rootViewController = UIHostingController(rootView: LockScreen().environment(self))
        window.isHidden = false
        self.window = window
    }

    private func hideWindow() {
        window?.isHidden = true
        window = nil
    }
}

/// Sperrbildschirm der App-Sperre; dient auch als Abdeckung im App-Umschalter. Die Häuser stehen im Dunkeln: Wo die
/// Kinder sind, bleibt verdeckt.
struct LockScreen: View {
    @Environment(AppLock.self) private var lock

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(Brand.name)
                        .font(Style.hero)
                        .accessibilityAddTraits(.isHeader)
                    if lock.isLocked {
                        Text(T("lock.locked"))
                            .font(Style.text(.body))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .foregroundStyle(Style.ink)
                .padding(.horizontal, Style.gutter)
                .padding(.top, 120)
                .padding(.bottom, 32)
                .frame(maxWidth: .infinity, alignment: .leading)
                .sky(Style.hairline)
                SampleStreet(lit: nil, sky: Style.hairline)
                if lock.isLocked {
                    Button(T("lock.unlock", T(AppLock.biometryKey))) {
                        Task { await lock.unlock() }
                    }
                    .buttonStyle(BlockButtonStyle.ink)
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 28)
                }
            }
            .padding(.bottom, 40)
        }
        .scrollBounceBehavior(.basedOnSize)
        .timecardBackground()
        .statusBarCover(Style.hairline)
    }
}
