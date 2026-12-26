import Foundation
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES`, `-startTab spaces`, `-shotTimer YES`, `-shotRunning YES`,
/// `-shotSpace open|done` öffnet einen Raum, `-shotItem YES` das erste offene Ding, `-shotAfter YES` das Nachher-Ergebnis).
@MainActor
enum ScreenshotSeed {
    private static var didRun = false

    static func run(context: ModelContext, badges: BadgeStore, core: CoreServices) -> (tab: String?, timer: Space?) {
        #if DEBUG
        let defaults = UserDefaults.standard
        let tab = defaults.string(forKey: "startTab")
        guard defaults.bool(forKey: "seedDemo") else { return (tab, nil) }
        if !didRun {
            didRun = true
            seed(context: context, badges: badges)
            // Ein Gratis-Foto ist noch übrig: Zwei Räume sind schon fotografiert.
            for _ in 0..<max(0, core.gate.freeScansLeft - 1) { core.gate.recordSuccessfulScan() }
        }
        guard defaults.bool(forKey: "shotTimer") else { return (tab, nil) }
        let spaces = (try? context.fetch(FetchDescriptor<Space>())) ?? []
        return (tab, spaces.first { !$0.isFinished && $0.nextTask != nil })
        #else
        return (nil, nil)
        #endif
    }

    #if DEBUG
    /// Jeder Foto-Start beginnt mit genau denselben Beispieldaten.
    private static func seed(context: ModelContext, badges: BadgeStore) {
        try? context.deleteEach(Space.self)
        try? context.deleteEach(FocusSession.self)
        badges.reset()
        guard let plan = Demo.plan("DemoPlan"), let drawerPlan = Demo.plan("DemoDrawer") else { return }

        // Zimmerecke in Arbeit: nur noch der Stuhl.
        let corner = Space(plan: plan, photo: Demo.data(.cornerBefore))
        corner.createdAt = day(-3)
        corner.tasks = corner.tasks.enumerated().map { index, task in
            var task = task
            task.isDone = index < 3
            return task
        }
        // Der Karton ist gefaltet im Altpapier. Sein Bild zeigt ihn noch voll, darum steht er nicht unter „Losgelassen“.
        corner.items = Array(corner.items.dropFirst())
        let choices: [(Decision, Bool)] = [(.sell, false), (.donate, true), (.donate, true), (.keep, false), (.keep, false)]
        corner.items = corner.items.enumerated().map { index, item in
            var item = item
            if index < choices.count { (item.decision, item.isDone) = (choices[index].0, choices[index].1) }
            return item
        }
        context.insert(corner)

        // Küchenschublade geschafft, mit Vorher und Nachher.
        let drawer = Space(plan: drawerPlan, photo: Demo.data(.drawerBefore))
        drawer.createdAt = day(-8)
        drawer.tasks = drawer.tasks.map { var task = $0; task.isDone = true; return task }
        drawer.items = drawer.items.map { var item = $0; item.decision = item.suggestion; item.isDone = true; return item }
        drawer.changes = drawerPlan.changes
        drawer.afterPhoto = Demo.data(.drawerAfter)
        drawer.finishedAt = day(-6)
        context.insert(drawer)

        for (space, days) in [(drawer, [-8, -7, -6]), (corner, [-3, -2, -1])] {
            for (task, back) in zip(space.tasks, days) {
                context.insert(FocusSession(date: day(back), minutes: task.minutesMax, spaceName: space.name, taskTitle: task.title))
            }
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }

    private static func day(_ offset: Int) -> Date { Calendar.current.date(byAdding: .day, value: offset, to: .now) ?? .now }
    #endif
}
