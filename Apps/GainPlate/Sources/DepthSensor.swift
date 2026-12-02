import Foundation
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

    /// Ab Werk aus: ohne gespeicherten Wert `false`.
    static func isEnabled(_ defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: storageKey)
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
