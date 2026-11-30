import Foundation
import HealthKit

/// Liest einzelne Werte aus Apple Health. Es wird nur gelesen, nie geschrieben, und der Wert bleibt auf dem iPhone.
///
/// Eigenes Modul: Nur Apps, die Health wirklich nutzen, binden es ein (`product: PhotoCoreHealth`). Apple lehnt Apps ab,
/// die HealthKit enthalten, aber nicht erklären. Die App braucht dazu die Fähigkeit „HealthKit", den Text
/// `NSHealthShareUsageDescription` und einen Eintrag im Datenblatt.
public enum HealthReader {
    /// Ein gelesener Messwert.
    public struct Reading: Equatable, Sendable {
        public let value: Double
        public let date: Date

        public init(value: Double, date: Date) {
            self.value = value
            self.date = date
        }
    }

    /// `false` auf Geräten ohne Health (z. B. manche iPads).
    public static var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    /// Letztes Körpergewicht in Kilogramm. Fragt beim ersten Gebrauch nach der Lese-Erlaubnis.
    /// `nil`, wenn Health fehlt, die Erlaubnis nicht gegeben wurde oder kein Gewicht eingetragen ist.
    /// (Apple verrät aus Datenschutz nicht, ob die Erlaubnis verweigert wurde; es kommt dann einfach nichts zurück.)
    public static func latestBodyMass() async -> Reading? {
        guard isAvailable, let type = HKObjectType.quantityType(forIdentifier: .bodyMass) else { return nil }
        let store = HKHealthStore()
        do {
            try await store.requestAuthorization(toShare: [], read: [type])
        } catch {
            return nil
        }
        return await withCheckedContinuation { (continuation: CheckedContinuation<Reading?, Never>) in
            let newestFirst = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
            let query = HKSampleQuery(sampleType: type, predicate: nil, limit: 1, sortDescriptors: [newestFirst]) { _, samples, _ in
                guard let sample = samples?.first as? HKQuantitySample else {
                    continuation.resume(returning: nil)
                    return
                }
                let kilograms = sample.quantity.doubleValue(for: .gramUnit(with: .kilo))
                continuation.resume(returning: Reading(value: kilograms, date: sample.endDate))
            }
            store.execute(query)
        }
    }
}
