import SwiftUI
import UIKit

/// Sperre der App als eigenes, oberstes Fenster: Sie liegt damit auch über offenen Papieren, Blättern und dem
/// Teilen-Menü. Bricht jemand Face ID ab, bleibt nur das Sperrbild zu sehen (SOLL.md P8).
@MainActor
@Observable
final class LockGuard {
    static let shared = LockGuard()

    private(set) var isLocked = false
    /// Geöffnet: Die Klammer auf dem Sperrbild fährt auseinander, danach verschwindet es.
    private(set) var isOpening = false
    @ObservationIgnored private(set) var window: UIWindow?
    @ObservationIgnored private var asking = false
    @ObservationIgnored private var started = false
    /// Prüfung mit Face ID oder iPhone-Code (in Tests ersetzt).
    @ObservationIgnored var authenticate: () async -> Bool = { await AppLock.unlock() }

    /// Beim Start der App einmal sperren (nicht erneut, wenn nur die Sprache wechselt).
    func start(enabled: Bool) {
        guard !started else { return }
        started = true
        if enabled {
            lock()
            unlock()
        }
    }

    /// Sofort sperren (beim Wechsel in den Hintergrund, noch bevor iOS das Vorschaubild der App macht).
    func lock() {
        isLocked = true
        isOpening = false
        showWindow()
    }

    func unlock() {
        guard isLocked, !asking else { return }
        asking = true
        Task {
            let ok = await authenticate()
            asking = false
            guard ok else { return }
            if !UIAccessibility.isReduceMotionEnabled {
                isOpening = true
                try? await Task.sleep(for: .milliseconds(240))
                // Inzwischen wieder gesperrt (App ging in den Hintergrund): bleibt zu.
                guard isOpening else { return }
            }
            release()
        }
    }

    static func style(_ appearance: Int) -> UIUserInterfaceStyle {
        appearance == 1 ? .light : appearance == 2 ? .dark : .unspecified
    }

    func release() {
        isLocked = false
        isOpening = false
        window?.isHidden = true
        window = nil
    }

    private func showWindow() {
        guard window == nil else {
            window?.isHidden = false
            return
        }
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let scene = scenes.first(where: { $0.activationState == .foregroundActive }) ?? scenes.first else { return }
        // Tastatur schließen: Sie läge sonst über dem Sperrbild.
        scene.windows.forEach { $0.endEditing(true) }
        let w = UIWindow(windowScene: scene)
        w.windowLevel = .alert + 1
        // Das eigene Fenster kennt die Wahl unter „Ich“ (hell/dunkel) sonst nicht.
        w.overrideUserInterfaceStyle = Self.style(UserDefaults.standard.integer(forKey: Prefs.appearanceKey))
        w.rootViewController = UIHostingController(rootView: LockView { [weak self] in self?.unlock() })
        w.isHidden = false
        window = w
    }
}
