import LocalAuthentication
import SwiftUI
import UIKit

/// Wann die App verdeckt und wann sie gesperrt ist. Nur die Regel, ohne Oberfläche (getestet in NachpruefungTests).
struct LockRule: Equatable {
    /// Schalter „Mit Face ID oder Code öffnen“.
    var isEnabled: Bool
    private(set) var isLocked: Bool
    /// Die App ist nicht im Vordergrund: Auch ohne Sperre zeigt die Übersicht der offenen Apps nichts.
    private(set) var isAway = false
    /// Beim nächsten Öffnen von selbst fragen. Nur einmal: Wer abbricht, bekommt den Knopf statt immer neuer Abfragen.
    private(set) var shouldAsk: Bool

    init(isEnabled: Bool) {
        self.isEnabled = isEnabled
        isLocked = isEnabled
        shouldAsk = isEnabled
    }

    var isCovered: Bool { isAway || isLocked }

    /// Verdeckt schon beim Wechseln der Apps. Gesperrt wird hier noch nicht: Auch die Abfrage von iOS löst das aus.
    mutating func resign() { isAway = true }
    mutating func enterBackground() {
        isAway = true
        isLocked = isEnabled
        shouldAsk = isEnabled
    }
    /// Rückgabe: jetzt abfragen?
    mutating func activate() -> Bool {
        isAway = false
        defer { shouldAsk = false }
        return isLocked && shouldAsk
    }
    mutating func unlock() { isLocked = false }
}

/// Sperre mit der Abfrage von iOS (Face ID, Touch ID oder Code des iPhones). Die App sieht davon nur Ja oder Nein und
/// speichert keinen eigenen Code. Ein eigenes Fenster liegt über allem, auch über offenen Blättern.
@MainActor
@Observable
final class AppLock {
    static let key = "appLock"

    private(set) var rule: LockRule
    /// Das iPhone hat keinen Code: Dann kann iOS nichts abfragen.
    var hasNoPasscode = false
    @ObservationIgnored private var window: UIWindow?
    @ObservationIgnored private var isAsking = false
    /// Bildschirmfotos und Tests laufen ohne Abdeckung.
    @ObservationIgnored private let isOff: Bool

    init() {
        isOff = DemoData.isRequested || NSClassFromString("XCTestCase") != nil
        rule = LockRule(isEnabled: !isOff && UserDefaults.standard.bool(forKey: Self.key))
    }

    /// Beide Richtungen nur nach der Abfrage: Niemand sperrt sich aus, und niemand sonst schaltet sie ab.
    func setEnabled(_ isOn: Bool) async {
        hasNoPasscode = isOn && !Self.isAvailable
        guard !hasNoPasscode, await ask() else { return }
        rule.isEnabled = isOn
        UserDefaults.standard.set(isOn, forKey: Self.key)
    }

    /// Beim Löschen aller Daten.
    func reset() {
        rule = LockRule(isEnabled: false)
        UserDefaults.standard.removeObject(forKey: Self.key)
        update()
    }

    func phaseChanged(_ phase: ScenePhase) {
        guard !isOff else { return }
        var asks = false
        switch phase {
        case .background:
            rule.enterBackground()
            // Die Tastatur läge sonst über der Abdeckung.
            if rule.isLocked {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }
        case .inactive: rule.resign()
        case .active: asks = rule.activate()
        @unknown default: return
        }
        update()
        if asks { Task { await unlock() } }
    }

    func unlock() async {
        guard rule.isLocked, await ask() else { return }
        rule.unlock()
        update()
    }

    static var isAvailable: Bool { LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) }

    private func ask() async -> Bool {
        // Ohne Code am iPhone gibt es nichts abzufragen; sonst käme niemand mehr an die eigenen Einträge.
        guard Self.isAvailable else { return true }
        guard !isAsking else { return false }
        isAsking = true
        defer { isAsking = false }
        return (try? await LAContext().evaluatePolicy(.deviceOwnerAuthentication, localizedReason: T("lock.reason"))) ?? false
    }

    private func update() {
        guard rule.isCovered else {
            window?.isHidden = true
            window = nil
            return
        }
        guard window == nil, let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else { return }
        let cover = UIWindow(windowScene: scene)
        cover.windowLevel = .alert + 1
        cover.rootViewController = UIHostingController(rootView: LockCover(lock: self))
        cover.isHidden = false
        window = cover
    }
}

/// Was über der App liegt: beim Wechseln der Apps nur der Grund, gesperrt dazu der Knopf.
private struct LockCover: View {
    let lock: AppLock

    var body: some View {
        VStack(spacing: 20) {
            BloomView(radius: 44)
            if lock.rule.isLocked, !lock.rule.isAway {
                Button { Task { await lock.unlock() } } label: { Text(T("lock.open")) }
                    .buttonStyle(PillStyle())
                    .padding(.horizontal, Metrics.gutter)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .appBackground()
        .limitsLargestType()
    }
}
