import Observation
import SwiftUI
import UIKit

/// Nur für Bildschirmfotos mit Beispieldaten: Bis die verlangte Ansicht wirklich steht, ist alles davor einfarbig. Der Foto-Lauf nimmt
/// einfarbige Bilder nicht an und wartet weiter. So löst der fertige Zustand das Foto aus und keine Wartezeit; acht Fotos kamen sonst zu früh
/// (28.12.2026). Ohne Startargumente gibt es kein Ziel und keinen Vorhang.
@MainActor @Observable
final class ShotCurtain {
    enum Goal: Equatable {
        /// Seite hinter `-startTab`
        case page(String)
        /// Ende einer langen Seite, nach dem Rollen
        case bottom
        case dialog, balance, limit, viewer
    }

    static let shared = ShotCurtain()

    @ObservationIgnored let goal: Goal?
    private(set) var isDown: Bool

    private init() {
        let wanted = DemoLibrary.isOn ? Self.goal { UserDefaults.standard.string(forKey: $0) } : nil
        goal = wanted
        isDown = wanted != nil
    }

    /// Was auf dem Foto zu sehen sein soll. Was am weitesten vorn liegt, zählt. nil = der Start selbst oder die Bezahlseite, die der Kern öffnet.
    nonisolated static func goal(_ argument: (String) -> String?) -> Goal? {
        func has(_ name: String) -> Bool { argument(name) == "YES" }
        guard argument("shotStage") == "2", !has("showPaywall") else { return nil }
        if has("shotBottom") { return .bottom }
        let dialog = argument("shotDialog") ?? "", state = argument("shotState") ?? ""
        if has("shotWipe") || has("shotDeleteAsk") || ["failed", "changed"].contains(state) { return .dialog }
        if ["info", "help", "why", "kept", "restore", "shrink"].contains(dialog) { return .dialog }
        if ["viewer", "marked"].contains(dialog) { return .viewer }
        if has("shotBalance") { return .balance }
        if has("shotLimit") || has("shotPart") { return .limit }
        return argument("startTab").map { .page($0) }
    }

    /// Die Ansicht `shown` steht ganz da.
    func arrived(_ shown: Goal) {
        guard isDown, shown == goal else { return }
        // Erst nach diesem Durchlauf ist auch die gemessene Höhe eines Blatts übernommen.
        DispatchQueue.main.async { self.isDown = false }
    }

    /// Sicherheitsnetz: Meldet sich die Ansicht nie, soll das Foto zeigen, was da ist.
    func giveUp() async {
        guard isDown else { return }
        try? await Task.sleep(nanoseconds: 12_000_000_000)
        isDown = false
    }
}

extension View {
    /// Verdeckt diese Ebene, bis das Ziel des Fotos steht.
    func shotCurtain() -> some View {
        overlay { if ShotCurtain.shared.isDown { LStyle.bg.ignoresSafeArea() } }
    }

    /// Meldet, dass diese Ansicht samt Übergang ganz da ist.
    func shotReady(_ goal: ShotCurtain.Goal) -> some View {
        onceShown(if: ShotCurtain.shared.goal == goal) { ShotCurtain.shared.arrived(goal) }
    }

    /// Führt `action` einmal aus, sobald die Ansicht samt Übergang steht. Anders als `onAppear`, das schon zu Beginn des Übergangs kommt.
    func onceShown(if condition: Bool, _ action: @escaping () -> Void) -> some View {
        background { if condition { ShownProbe(action: action).allowsHitTesting(false).accessibilityHidden(true) } }
    }
}

private struct ShownProbe: UIViewControllerRepresentable {
    let action: () -> Void

    func makeUIViewController(context: Context) -> Probe { Probe(action) }
    func updateUIViewController(_ controller: Probe, context: Context) {}

    final class Probe: UIViewController {
        private var action: (() -> Void)?

        init(_ action: @escaping () -> Void) {
            self.action = action
            super.init(nibName: nil, bundle: nil)
        }

        required init?(coder: NSCoder) { nil }

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            action?()
            action = nil
        }
    }
}
