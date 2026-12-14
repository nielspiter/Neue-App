import XCTest
import PhotoCore
@testable import Zutatenklar

/// Paket ZK-0005: Der Schalter wählt die Menüleiste (Kamera-Knopf in der Mitte statt schwebendem Knopf).
final class ShellChoiceTests: XCTestCase {
    private func freshDefaults(_ name: String) throws -> UserDefaults {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    /// Ab Werk die Leiste mit Kamera-Knopf in der Mitte (Platz 1, 14.12.2026).
    func testDockWithoutSwitch() throws {
        XCTAssertEqual(AppRecipe.shell(defaults: try freshDefaults("zk.shell.off")), .dock)
        XCTAssertEqual(AppRecipe.makeTheme(shell: .classic).layout.shell, .classic)
    }

    func testDockWithSwitch() throws {
        let defaults = try freshDefaults("zk.shell.on")
        defaults.set("YES", forKey: NewSurface.defaultsKey)
        XCTAssertEqual(AppRecipe.shell(defaults: defaults), .dock)
        XCTAssertEqual(AppRecipe.makeTheme(shell: AppRecipe.shell(defaults: defaults)).layout.shell, .dock)
    }

    func testSwitchOffExplicitlyStaysClassic() throws {
        let defaults = try freshDefaults("zk.shell.no")
        defaults.set("NO", forKey: NewSurface.defaultsKey)
        XCTAssertEqual(AppRecipe.shell(defaults: defaults), .classic)
    }
}
