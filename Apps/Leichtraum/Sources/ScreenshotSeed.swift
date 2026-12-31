import Foundation
import SwiftData
import SwiftUI
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES`, `-startTab spaces`, `-shotTimer YES`, `-shotRunning YES`,
/// `-shotSpace open|done` öffnet einen Raum, `-shotItem YES` das erste offene Ding, `-shotAfter YES` das Nachher-Ergebnis,
/// „Heute“: `-shotFresh YES` noch nichts geschafft, `-shotMany YES` viele Aufgaben und ein langer Zonenname, `-shotNoCutout YES` ohne
/// Freisteller der Zone, `-shotAllDone YES` alles abgehakt ohne Nachher-Foto, `-shotNext YES` alle Räume fertig,
/// `-shotSameRoom YES` die Frage nach demselben Raum, `-shotNoService YES` die Seite ohne Auswertung).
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
            // Für das Nachher-Ergebnis ist alles abgehakt, mit `-shotOpenTask YES` bleibt der Stuhl offen.
            task.isDone = index < 3 || (UserDefaults.standard.bool(forKey: "shotAfter") && !UserDefaults.standard.bool(forKey: "shotOpenTask"))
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
        drawer.items = drawer.items.map { var item = $0; item.decision = item.care == .battery ? .trash : item.suggestion; item.isDone = true; return item }
        drawer.changes = drawerPlan.changes
        drawer.afterPhoto = Demo.data(.drawerAfter)
        drawer.finishedAt = day(-6)
        context.insert(drawer)

        for (space, days) in [(drawer, [-8, -7, -6]), (corner, [-3, -2, -1])] {
            for (task, back) in zip(space.tasks, days) {
                context.insert(FocusSession(date: day(back), minutes: task.minutesMax, spaceName: space.name, taskTitle: task.title))
            }
        }
        // `-shotCare YES`: nur noch die Batterien warten, damit ihre Seite aufgeht.
        if UserDefaults.standard.bool(forKey: "shotCare") {
            drawer.items = drawer.items.map { var item = $0; if item.care == .battery { item.decision = nil; item.isDone = false }; return item }
            corner.items = corner.items.map { var item = $0; item.decision = item.decision ?? .keep; return item }
        }
        // `-shotNoTasks YES`: alle Aufgaben gestrichen.
        if UserDefaults.standard.bool(forKey: "shotNoTasks") { for task in corner.tasks { corner.strike(taskID: task.id) } }
        seedToday(corner)
        AppRecipe.alwaysKeep = UserDefaults.standard.bool(forKey: "shotKeep") ? drawer.items.suffix(3).map(\.name) : []
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }

    /// Zustände der Seite „Heute“.
    private static func seedToday(_ corner: Space) {
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "shotNoCutout") {
            corner.zones = corner.zones.map { var zone = $0; zone.cutout = nil; return zone }
        }
        if defaults.bool(forKey: "shotFresh") {
            corner.tasks = corner.tasks.map { var task = $0; task.isDone = false; return task }
        }
        if defaults.bool(forKey: "shotMany"), corner.zones.count > 1 {
            let short = corner.zones[1].name
            let long = "\(short), \(corner.name)"
            corner.zones = corner.zones.map { var zone = $0; if zone.name == short { zone.name = long }; return zone }
            var all = corner.tasks
            for index in all.indices {
                all[index].isDone = index < 2
                if all[index].zone == short { all[index].zone = long }
            }
            let open = all.filter { !$0.isDone }
            for number in 2...4 {
                for task in open { all.append(PlanTask(title: "\(task.title) \(number)", zone: task.zone, why: task.why)) }
            }
            corner.tasks = all
        }
        let isNext = defaults.bool(forKey: "shotNext")
        if defaults.bool(forKey: "shotAllDone") || isNext {
            corner.tasks = corner.tasks.map { var task = $0; task.isDone = true; return task }
        }
        if isNext {
            corner.afterPhoto = Demo.data(.cornerAfter)
            corner.finishedAt = .now
        }
    }

    private static func day(_ offset: Int) -> Date { Calendar.current.date(byAdding: .day, value: offset, to: .now) ?? .now }
    #endif
}

extension View {
    /// Nur für automatische Bildschirmfotos: `-shotBreite 375` zeigt die App in der Größe eines kleinen iPhones (Höhe 667).
    @ViewBuilder func shotSize() -> some View {
        #if DEBUG
        if UserDefaults.standard.double(forKey: "shotBreite") > 0 {
            frame(width: UserDefaults.standard.double(forKey: "shotBreite"), height: 667)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.gray.ignoresSafeArea())
        } else {
            self
        }
        #else
        self
        #endif
    }
}
