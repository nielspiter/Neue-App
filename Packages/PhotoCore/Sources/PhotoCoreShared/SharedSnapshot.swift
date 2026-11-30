import Foundation
#if canImport(WidgetKit)
import WidgetKit
#endif

/// Kleine Ablage, die App und Startbildschirm-Widget teilen (z. B. „Noch 420 kcal bis zum Ziel").
/// Die App schreibt Schlüssel und Wert, das Widget liest. Alles liegt in der App-Gruppe auf dem iPhone, nichts verlässt das Gerät.
///
/// Voraussetzung: App und Widget haben dieselbe App-Gruppe (Fähigkeit „App Groups", z. B. `group.com.nielspiter.gainplate`).
/// Ohne die Fähigkeit bleibt die Ablage leer und `isAvailable` ist `false`; nichts stürzt ab.
///
/// Dieser Baustein ist bewusst ein eigenes kleines Modul ohne Kamera, Kauf und Oberfläche, damit ein Widget ihn einbinden kann.
public struct SharedSnapshot: Sendable {
    public let appGroup: String

    public init(appGroup: String) {
        self.appGroup = appGroup
    }

    private var defaults: UserDefaults? { UserDefaults(suiteName: appGroup) }

    /// `true`, wenn die App-Gruppe eingerichtet ist und das Widget die Werte wirklich sehen kann.
    public var isAvailable: Bool {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup) != nil
    }

    // MARK: Schreiben (App)

    public func set(_ value: String?, for key: String) { write(value, key) }
    public func set(_ value: Double?, for key: String) { write(value, key) }
    public func set(_ value: Int?, for key: String) { write(value, key) }
    public func set(_ value: Date?, for key: String) { write(value, key) }

    /// Mehrere Werte auf einmal schreiben und das Widget neu zeichnen lassen.
    public func update(_ changes: (SharedSnapshot) -> Void) {
        changes(self)
        reloadWidgets()
    }

    private func write(_ value: Any?, _ key: String) {
        guard let defaults else { return }
        if let value { defaults.set(value, forKey: key) } else { defaults.removeObject(forKey: key) }
        defaults.set(Date(), forKey: Self.updatedKey)
    }

    // MARK: Lesen (Widget)

    public func string(_ key: String) -> String? { defaults?.string(forKey: key) }
    public func double(_ key: String) -> Double? { defaults?.object(forKey: key) as? Double }
    public func int(_ key: String) -> Int? { defaults?.object(forKey: key) as? Int }
    public func date(_ key: String) -> Date? { defaults?.object(forKey: key) as? Date }

    /// Wann die App zuletzt etwas geschrieben hat. Das Widget zeigt damit keine Zahl von gestern als heutige
    /// (siehe `isFromToday`).
    public var updatedAt: Date? { defaults?.object(forKey: Self.updatedKey) as? Date }

    /// `true`, wenn die Werte von heute stammen. Sonst sollte das Widget „App öffnen" statt einer alten Zahl zeigen.
    public func isFromToday(now: Date = Date(), calendar: Calendar = .current) -> Bool {
        guard let updatedAt else { return false }
        return calendar.isDate(updatedAt, inSameDayAs: now)
    }

    /// Alle Widgets der App neu zeichnen lassen.
    public func reloadWidgets() {
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
    }

    static let updatedKey = "core.snapshot.updatedAt"
}
