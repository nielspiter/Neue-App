import Foundation
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES`, `-startTab spaces`, `-shotTimer YES`,
/// `-shotSpace open|done` öffnet einen Raum, `-shotPiles YES` dort die Stapel).
@MainActor
enum ScreenshotSeed {
    static func run(context: ModelContext, badges: BadgeStore) -> (tab: String?, timer: Space?) {
        let defaults = UserDefaults.standard
        let tab = defaults.string(forKey: "startTab")
        guard defaults.bool(forKey: "seedDemo") else { return (tab, nil) }
        // Jeder Foto-Start beginnt mit genau denselben Beispieldaten (ältere Läufe können sonst doppelte Räume hinterlassen).
        try? context.delete(model: Space.self)
        try? context.delete(model: FocusSession.self)
        if let plan = load("DemoPlan"), let after = load("DemoAfter") {
            // Raum in Arbeit: zwei Aufgaben und einige Dinge erledigt.
            let wardrobe = Space(plan: plan, photo: image("SeedWardrobe"))
            var tasks = wardrobe.tasks
            for index in tasks.indices where index < 2 { tasks[index].isDone = true }
            wardrobe.tasks = tasks
            var items = wardrobe.items
            // Einige Dinge schon entschieden (wie vorgeschlagen), ein paar davon erledigt.
            for index in items.indices where index < 5 {
                items[index].decision = items[index].suggestion
                if index % 2 == 0 { items[index].isDone = true }
            }
            wardrobe.items = items
            context.insert(wardrobe)

            // Fertiger Raum mit Vorher/Nachher.
            var deskPlan = plan
            deskPlan.space = SpaceFacts(name: T("seed.desk"), kind: "desk", summary: "")
            let desk = Space(plan: deskPlan, photo: nil)
            desk.createdAt = Calendar.current.date(byAdding: .day, value: -9, to: .now) ?? .now
            desk.tasks = desk.tasks.map { var task = $0; task.isDone = true; return task }
            desk.items = desk.items.map { var item = $0; item.decision = item.suggestion; item.isDone = true; return item }
            desk.changes = after.changes
            desk.beforePhoto = image("SeedBefore")
            desk.afterPhoto = image("SeedAfter")
            desk.finishedAt = Calendar.current.date(byAdding: .day, value: -6, to: .now)
            context.insert(desk)

            // Blöcke an den letzten Tagen (Serie).
            for back in [0, 1, 2, 3, 5, 6, 8] {
                let date = Calendar.current.date(byAdding: .day, value: -back, to: .now) ?? .now
                context.insert(FocusSession(date: date, minutes: back == 0 ? 15 : 12 + back % 4, spaceName: plan.space.name,
                                          taskTitle: plan.tasks.isEmpty ? "" : plan.tasks[back % plan.tasks.count].title))
            }
            try? context.save()
            Achievements.evaluate(context: context, badges: badges)
            badges.justUnlocked = nil
        }
        var timer: Space?
        if defaults.bool(forKey: "shotTimer") {
            timer = ((try? context.fetch(FetchDescriptor<Space>())) ?? []).first { !$0.isFinished && $0.nextTask != nil }
        }
        return (tab, timer)
    }

    private static func image(_ name: String) -> Data? {
        Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }
    }

    private static func load(_ name: String) -> DeclutterPlan? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(DeclutterPlan.self, from: data)
    }
}
