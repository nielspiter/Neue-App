import Foundation
import AVFoundation
import PhotoCore

/// Tiefensensor (Test), Entscheidung des Inhabers vom 2.12.2026: eingebaut, aber ab Werk aus, bis gewogene Testfotos
/// zeigen, dass die Messung die Portion wirklich verbessert. Eingeschaltet misst der Kern beim Teller-Foto die
/// Entfernung (LiDAR der Rückkamera, `DepthReading`). Die Tiefenkarte bleibt auf dem iPhone; zur Auswertung geht nur ein
/// kurzer Text zu Bildgröße und Entfernung unter dem Schlüssel `scene_size` (Vermittler: `sceneSizeText` in
/// `proxy/src/recipes/gainplate.ts`). Nur beim Teller, nicht bei Speisekarte, Packungen, Rezept oder Text.
enum DepthSetting {
    /// Schalter unter Plan › App und Daten › Eintragen. Beginnt mit „gain.“ und kommt so in die Sicherung.
    static let storageKey = "gain.depth.enabled"
    /// Schlüssel im Zusammenhang an den Vermittler (Datenblatt in APP.md).
    static let contextKey = "scene_size"
    /// Zeile in der Einstellungssuche und Anker auf der Seite „Eintragen“.
    static let routeKey = "depthSensor"

    /// Einstellung „ab Werk an für Geräte mit Tiefensensor“ (Entscheidung des Inhabers 2.12.2026, 16:16 UTC): Zeigen
    /// seine gewogenen Testfotos, dass die Schätzung mit Tiefe besser ist, wird dieser Wert auf `true` gesetzt; dann
    /// nutzen alle iPhones mit LiDAR den Sensor, solange der Nutzer den Schalter nicht selbst umlegt. Bis dahin aus.
    static let defaultOnForDepthDevices = false

    /// Hat das iPhone einen Tiefensensor an der Rückkamera (LiDAR, Pro-Modelle)?
    static var deviceHasDepth: Bool {
        AVCaptureDevice.default(.builtInLiDARDepthCamera, for: .video, position: .back) != nil
    }

    /// Wert ab Werk für dieses Gerät.
    static func factoryDefault(defaultOn: Bool = defaultOnForDepthDevices, hasDepth: Bool) -> Bool {
        defaultOn && hasDepth
    }

    /// Eigene Wahl des Nutzers zählt immer; ohne gespeicherten Wert gilt der Wert ab Werk (heute: aus).
    static func isEnabled(_ defaults: UserDefaults = .standard, defaultOn: Bool = defaultOnForDepthDevices,
                          hasDepth: Bool? = nil) -> Bool {
        if defaults.object(forKey: storageKey) != nil { return defaults.bool(forKey: storageKey) }
        guard defaultOn else { return false }
        return factoryDefault(defaultOn: defaultOn, hasDepth: hasDepth ?? deviceHasDepth)
    }

    /// Satz unter dem Schalter zum Wert ab Werk.
    static var factoryNote: String {
        defaultOnForDepthDevices ? T("depth6.default.on") : T("depth6.default.off")
    }

    /// Kurzer Text für die Auswertung, z. B. „Bild zeigt ca. 38 × 29 cm, Kamera 41 cm entfernt“. Ganze Zentimeter,
    /// mindestens 1. Fester Wortlaut (kein Anzeigetext), damit der Vermittler immer dasselbe Format bekommt.
    static func sceneText(longMeters: Double, shortMeters: Double, distanceMeters: Double) -> String {
        let long: Int = centimeters(longMeters)
        let short: Int = centimeters(shortMeters)
        let distance: Int = centimeters(distanceMeters)
        return "Bild zeigt ca. \(long) × \(short) cm, Kamera \(distance) cm entfernt"
    }

    /// Was aus einer Messung übertragen wird: nur bei verlässlicher Messung der kurze Text, sonst nichts.
    /// Die Tiefenkarte selbst (`meters`) wird nie übertragen.
    static func context(for reading: DepthReading) -> [String: String] {
        let result: [String: String] = measuredContext(for: reading)
        DepthTestLog.noteReading(sent: result[contextKey], reliable: reading.isReliable)
        return result
    }

    private static func measuredContext(for reading: DepthReading) -> [String: String] {
        guard reading.isReliable else { return [:] }
        guard let distance = reading.centerDistance else { return [:] }
        guard let size = reading.sceneSize else { return [:] }
        let text: String = sceneText(longMeters: size.long, shortMeters: size.short, distanceMeters: distance)
        return [contextKey: text]
    }

    private static func centimeters(_ meters: Double) -> Int {
        guard meters.isFinite else { return 1 }
        let value: Double = (meters * 100).rounded()
        return max(1, Int(min(value, 10_000)))
    }
}
