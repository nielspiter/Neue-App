import SwiftUI
import UIKit

extension EnvironmentValues {
    /// Ist die Hauptseite gerade gewählt? Verdeckte Seiten bleiben stehen (`RootView.main`).
    var isPageShown: Bool {
        get { self[PageShownKey.self] }
        set { self[PageShownKey.self] = newValue }
    }
}

private struct PageShownKey: EnvironmentKey {
    static let defaultValue = true
}

extension View {
    /// Nimmt die ganze Navigation einer verdeckten Hauptseite aus den Bedienhilfen. `accessibilityHidden` außen um einen `NavigationStack`
    /// reicht nicht: Dessen Inhalt liegt in einem eigenen `UINavigationController`. VoiceOver las sonst Knöpfe vor, die niemand sieht und
    /// die sich nicht antippen lassen (Prüflauf 28.12.2026).
    func hiddenWithItsPage() -> some View { background { PageShownProbe().allowsHitTesting(false).accessibilityHidden(true) } }
}

private struct PageShownProbe: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Probe { Probe() }
    func updateUIViewController(_ probe: Probe, context: Context) { probe.isPageShown = context.environment.isPageShown }

    final class Probe: UIViewController {
        var isPageShown = true { didSet { apply() } }

        override func didMove(toParent parent: UIViewController?) {
            super.didMove(toParent: parent)
            apply()
        }

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            apply()
        }

        private func apply() { navigationController?.view.accessibilityElementsHidden = !isPageShown }
    }
}
