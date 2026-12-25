import SwiftUI
import XCTest
@testable import PhotoCore

/// Die Höhe der Menüleiste muss auch in Seiten mit eigenem `NavigationStack` ankommen, und zwar genau einmal.
@MainActor
final class ShellInsetTests: XCTestCase {
    private final class Probe {
        /// Unterkante eines Knopfs im inneren `safeAreaInset`, in Fensterkoordinaten.
        var buttonBottom: CGFloat = 0
    }

    private struct Page: View {
        let probe: Probe

        var body: some View {
            ScrollView { Color.blue.frame(height: 2000) }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    Color.red.frame(height: 50)
                        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { probe.buttonBottom = $0 }
                }
        }
    }

    private struct Shell: View {
        let probe: Probe
        let stacked: Bool
        let pushed: Bool
        let reserves: Bool

        private var theme: Theme {
            var theme = Theme.default
            theme.layout.shell = .classic
            return theme
        }

        var body: some View {
            TabShell(tabs: [
                ShellTab(id: "a", title: "A", systemImage: "house") {
                    if pushed {
                        NavigationStack(path: .constant([1])) {
                            Color.green.navigationDestination(for: Int.self) { _ in Page(probe: probe) }
                        }
                    } else if stacked { NavigationStack { Page(probe: probe) } } else { Page(probe: probe) }
                },
                ShellTab(id: "b", title: "B", systemImage: "person") { Color.gray },
            ], selection: .constant("a"), scanLabel: "Foto", hidesScanButtonOn: ["a", "b"], reservesBarInStacks: reserves, onScan: {})
            .environment(\.theme, theme)
        }
    }

    private func bottom(stacked: Bool, pushed: Bool = false, reserves: Bool = true) async throws -> CGFloat {
        let probe = Probe()
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 393, height: 852))
        window.rootViewController = UIHostingController(rootView: Shell(probe: probe, stacked: stacked, pushed: pushed, reserves: reserves))
        window.isHidden = false
        window.layoutIfNeeded()
        try await Task.sleep(nanoseconds: 1_200_000_000)
        window.isHidden = true
        return probe.buttonBottom
    }

    func testBarHeightReachesPagesInsideNavigationStack() async throws {
        let plain = try await bottom(stacked: false)
        let stacked = try await bottom(stacked: true)
        let pushed = try await bottom(stacked: true, pushed: true)
        let before = try await bottom(stacked: false, reserves: false)
        XCTAssertGreaterThan(plain, 0)
        XCTAssertEqual(plain, before, accuracy: 1, "Ohne NavigationStack bleibt der Platz wie bisher")
        XCTAssertLessThan(plain, 852 - 50, "Platz der Leiste fehlt schon ohne NavigationStack")
        XCTAssertEqual(stacked, plain, accuracy: 1, "Im NavigationStack fehlt der Platz der Leiste oder er zählt doppelt")
        XCTAssertEqual(pushed, plain, accuracy: 1, "Auf der Unterseite fehlt der Platz der Leiste oder er zählt doppelt")
    }
}
