import Foundation
import SwiftData
import SwiftUI

/// Nachprüfung 28.12. (N2, K9): Uhrzeit an der Wand. Wer um 19:30 Uhr in Tokio isst, hat um 19:30 Uhr gegessen, auch wenn das
/// iPhone später in Berlin steht. Reine Rechnung ohne Ansicht.
enum WallClock {
    /// Derselbe Kalendertag und dieselbe Uhrzeit in der anderen Zeitzone. Gleiche oder unbekannte Zone: unverändert.
    static func move(_ date: Date, from oldID: String?, to new: TimeZone = .current) -> Date {
        guard let oldID, oldID != new.identifier, let old = TimeZone(identifier: oldID) else { return date }
        var from = Calendar(identifier: .gregorian)
        from.timeZone = old
        var to = Calendar(identifier: .gregorian)
        to.timeZone = new
        let parts: DateComponents = from.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        return to.date(from: parts) ?? date
    }
}

/// Nachprüfung 28.12. (K9): Einträge behalten nach einer Reise Kalendertag und Uhrzeit. Frühstück am 20.12. in Tokio steht auch in
/// Berlin am 20.12. Ältere Einträge ohne Zone werden nur gestempelt, nicht verschoben.
enum MealZones {
    /// Setzt einen Eintrag auf die jetzige Zeitzone um. Gibt zurück, ob sich etwas geändert hat.
    @discardableResult
    static func adopt(_ meal: Meal, zone: TimeZone = .current) -> Bool {
        guard meal.zoneID != zone.identifier else { return false }
        if !meal.zoneID.isEmpty { meal.date = WallClock.move(meal.date, from: meal.zoneID, to: zone) }
        meal.zoneID = zone.identifier
        return true
    }

    /// Alle Einträge aus einer anderen Zeitzone; beim Öffnen der App und wenn das iPhone die Zeitzone wechselt.
    static func adoptAll(context: ModelContext, zone: TimeZone = .current) {
        let id: String = zone.identifier
        let others: [Meal] = (try? context.fetch(FetchDescriptor<Meal>(predicate: #Predicate<Meal> { $0.zoneID != id }))) ?? []
        guard !others.isEmpty else { return }
        for meal in others { adopt(meal, zone: zone) }
        try? context.save()
    }
}

private struct MealZoneAdjust: ViewModifier {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase

    func body(content: Content) -> some View {
        content
            .onChange(of: scenePhase, initial: true) { _, phase in
                guard phase == .active else { return }
                MealZones.adoptAll(context: context)
            }
            .onReceive(NotificationCenter.default.publisher(for: .NSSystemTimeZoneDidChange).receive(on: RunLoop.main)) { _ in
                MealZones.adoptAll(context: context)
            }
    }
}

extension View {
    /// K9: Einträge nach einer Reise auf Kalendertag und Uhrzeit von damals halten.
    func mealZoneAdjust() -> some View { modifier(MealZoneAdjust()) }
}
