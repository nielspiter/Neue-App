import XCTest
import PhotoCore
@testable import GainPlate

/// Tiefensensor (Test), Entscheidung des Inhabers vom 2.12.2026: ab Werk aus, nur ein kurzer Größen-Text geht mit.
final class DepthSensorTests: XCTestCase {
    private let suite = "DepthSensorTests"
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    private func reading(meters value: Float, coverage filled: Bool = true) -> DepthReading {
        let width: Int = 8
        let height: Int = 6
        let fill: Float = filled ? value : 0
        let meters: [Float] = [Float](repeating: fill, count: width * height)
        return DepthReading(source: .lidar, width: width, height: height, meters: meters, fieldOfView: 60)
    }

    func testDepthSensorIsOffByDefault() {
        XCTAssertFalse(DepthSetting.isEnabled(defaults))
        defaults.set(true, forKey: DepthSetting.storageKey)
        XCTAssertTrue(DepthSetting.isEnabled(defaults))
    }

    func testSettingIsPartOfTheBackup() {
        // Alles unter „gain.“ kommt in die Sicherung (`BackupSettings`).
        XCTAssertTrue(BackupSettings.includes(DepthSetting.storageKey))
    }

    func testSceneTextFormat() {
        let text: String = DepthSetting.sceneText(longMeters: 0.384, shortMeters: 0.286, distanceMeters: 0.41)
        XCTAssertEqual(text, "Bild zeigt ca. 38 × 29 cm, Kamera 41 cm entfernt")
        // Unsinnige Werte werden nie 0 oder negativ.
        let odd: String = DepthSetting.sceneText(longMeters: -1, shortMeters: .nan, distanceMeters: 0.001)
        XCTAssertEqual(odd, "Bild zeigt ca. 1 × 1 cm, Kamera 1 cm entfernt")
    }

    func testContextOnlyForReliableReadings() throws {
        let good: DepthReading = reading(meters: 0.4)
        XCTAssertTrue(good.isReliable)
        let context: [String: String] = DepthSetting.context(for: good)
        XCTAssertEqual(Array(context.keys), ["scene_size"])
        let text: String = try XCTUnwrap(context["scene_size"])
        XCTAssertTrue(text.hasPrefix("Bild zeigt ca. "), text)
        XCTAssertTrue(text.hasSuffix("Kamera 40 cm entfernt"), text)
        // Zu weit weg oder ohne Messpunkte: nichts.
        XCTAssertEqual(DepthSetting.context(for: reading(meters: 3)), [:])
        XCTAssertEqual(DepthSetting.context(for: reading(meters: 0.4, coverage: false)), [:])
    }

    func testPlateConfigFollowsTheSwitch() {
        let off: ScanFlowConfig = Recipe.scanConfig(remainingKcal: 800, remainingProtein: 40, measuresDepth: false)
        XCTAssertFalse(off.measuresDepth)
        XCTAssertEqual(off.depthContext(reading(meters: 0.4)), [:])
        let on: ScanFlowConfig = Recipe.scanConfig(remainingKcal: 800, remainingProtein: 40, measuresDepth: true)
        XCTAssertTrue(on.measuresDepth)
        XCTAssertEqual(Array(on.depthContext(reading(meters: 0.4)).keys), ["scene_size"])
        // Die übrigen Foto-Arten messen nie.
        for mode in PhotoMode.allCases {
            XCTAssertFalse(Recipe.scanConfig(mode: mode).measuresDepth)
        }
    }

    func testDataStatementsNameTheDepthSensor() {
        for key in GainPrivacy.keysNamingDepth {
            let text: String = T(key).lowercased()
            XCTAssertTrue(text.contains("tiefensensor") || text.contains("depth sensor"), key)
            XCTAssertTrue(text.contains("tiefendaten") || text.contains("depth map") || text.contains("depth data"), key)
        }
    }

    func testDepthSensorIsFoundInSettingsSearch() {
        let route: FunctionRoute? = FunctionRoute.all.first { $0.key == DepthSetting.routeKey }
        XCTAssertEqual(route?.editor, .logSettings)
        XCTAssertFalse(route?.title.hasPrefix("depth6.") ?? true)
    }
}
