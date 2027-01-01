import SwiftData
import SwiftUI
import UIKit
import PhotoCore

/// Nur für automatische Bildschirmfotos (Startargumente, siehe screenshots.txt). `-seedDemo YES` und `-seedEmpty YES`
/// ersetzen, was da ist: gleiche Bilder, egal was vorher auf dem Gerät lag.
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    /// Unterseite in „Ich“ (`ProfileRoute`) oder im Verlauf (`compare`, `photo`).
    static var startPage: String? { UserDefaults.standard.string(forKey: "startPage") }
    nonisolated static var skipsWelcome: Bool {
        UserDefaults.standard.bool(forKey: "shotSkipWelcome") || UserDefaults.standard.integer(forKey: "shotQuestion") > 0
    }

    /// `-shotQuestion` springt in den Fragebogen, `-shotSkipWelcome` allein zeigt die Ziel-Seite.
    nonisolated static var skipsGoal: Bool { UserDefaults.standard.integer(forKey: "shotQuestion") > 0 }
    nonisolated static var showsGoal: Bool { UserDefaults.standard.bool(forKey: "shotSkipWelcome") }

    /// `-seedDemo YES -seedMinor YES -shotQuestion 3`: die Seite „Aufhellen erst ab 18“.
    nonisolated static var showsMinor: Bool {
        UserDefaults.standard.integer(forKey: "shotQuestion") >= 3 && WhiteningPlan.losesGoal(OnboardingStore.load())
    }

    private static var isSeeded = false

    nonisolated static func seedAnswersIfRequested() {
        if UserDefaults.standard.bool(forKey: "seedEmpty") {
            OnboardingStore.save(OnboardingAnswers(values: [
                "goal": "curious", "habits": "coffee,tea", "whitening": "none", "birthYear": "1992"
            ]))
        }
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        OnboardingStore.save(OnboardingAnswers(values: [
            "goal": "whitening", "habits": "coffee,tea", "whitening": "dentist_home", "birthYear": isMinor ? "\(TextLanguage.calendar.component(.year, from: .now) - 17)" : "1992"
        ]))
    }

    /// `-seedMinor YES`: dieselben Beispiele mit 17 Jahren.
    nonisolated static var isMinor: Bool { UserDefaults.standard.bool(forKey: "seedMinor") }

    /// Beispiel-Antwort nur für automatische Bildschirmfotos (`-shotScan YES`), nie im verkauften Bau. Sonst `nil`: Ohne Adresse
    /// des Auswertungs-Dienstes gäbe der Kern sie sonst als Ergebnis des eigenen Fotos aus. `-shotLamp YES` = bei Lampenlicht.
    nonisolated static func demoData(_ defaults: UserDefaults = .standard) -> Data? {
        #if DEBUG
        guard defaults.bool(forKey: "shotScan") else { return nil }
        let name = defaults.bool(forKey: "shotLamp") ? "DemoSmileLamp" : "DemoSmile"
        return Bundle.main.url(forResource: name, withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        #else
        return nil
        #endif
    }

    /// Startet die App mit Beispielen: keine Frage nach Mitteilungen über dem Bild.
    nonisolated static var isShot: Bool {
        UserDefaults.standard.bool(forKey: "seedDemo") || UserDefaults.standard.bool(forKey: "seedEmpty")
    }

    /// Kamera öffnen: nur wenn der Auswertungs-Dienst eingebaut ist oder ein Bildschirmfoto die Seite verlangt.
    nonisolated static func canScan(isConfigured: Bool, _ defaults: UserDefaults = .standard) -> Bool {
        isConfigured || defaults.bool(forKey: "shotScan") || defaults.bool(forKey: "shotCameraPreview")
    }

    /// Um so viele Tage rücken die Beispiele näher an heute. `-seedRecent YES`: Das neueste Foto ist zwei Tage alt, heute ist keines dran.
    /// `-seedOne YES -seedToday YES`: das erste Foto, gerade gemacht.
    private static func seedShift(_ defaults: UserDefaults) -> Int {
        if defaults.bool(forKey: "seedLamp") { return 14 }
        if defaults.bool(forKey: "seedOne"), defaults.bool(forKey: "seedToday") { return 28 }
        return defaults.bool(forKey: "seedRecent") ? 5 : 0
    }

    /// Beispielfoto ohne den linken Rand, auf dem das Blatt liegt.
    private nonisolated static func withoutPaper(_ data: Data) -> Data? {
        guard let image = UIImage(data: data)?.cgImage else { return nil }
        let left: Int = image.width * 3 / 10
        let rest = CGRect(x: left, y: 0, width: image.width - left, height: image.height)
        return image.cropping(to: rest).flatMap { UIImage(cgImage: $0).jpegData(compressionQuality: 0.9) }
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        let isEmpty = defaults.bool(forKey: "seedEmpty")
        guard !isSeeded, isEmpty || defaults.bool(forKey: "seedDemo") else { return }
        isSeeded = true
        AppReset.wipe(context: context, badges: badges)
        guard !isEmpty else { return }

        let calendar = Calendar.current
        func daysAgo(_ days: Int, hour: Int = 10) -> Date {
            let day = calendar.date(byAdding: .day, value: -days, to: .now) ?? .now
            let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) ?? day
            return min(date, .now)
        }

        WhiteningPlan.method = .dentistHome
        WhiteningPlan.start = daysAgo(28)
        PhotoRhythm.intervalDays = isMinor ? 28 : 7
        DentistPlan.intervalMonths = 6
        // `-seedDentistDue YES`: Die Kontrolle ist fällig.
        let monthsAgo: Int = defaults.bool(forKey: "seedDentistDue") ? -7 : -5
        DentistPlan.lastVisit = calendar.date(byAdding: DateComponents(month: monthsAgo, day: -3), to: .now)
        DentistPlan.isEstimate = defaults.bool(forKey: "seedEstimate")

        let isOne = defaults.bool(forKey: "seedOne")
        let count = isOne ? 1 : (defaults.bool(forKey: "seedToday") ? 5 : 4)
        // `-seedLamp YES`: Das neueste Foto ist von heute, bei Lampenlicht, und zählt nicht. Mit `-seedOne YES` ist es das einzige.
        let isLamplit = defaults.bool(forKey: "seedLamp")
        let shift = seedShift(defaults)
        let series: [SmileCheck] = DemoSeries.checks(DemoSeries.shown(defaults), date: { daysAgo(max(0, $0 - shift)) })
        let lamplit: [SmileCheck] = Array(series.prefix(3).suffix(isOne ? 1 : 3))
        let shown: [SmileCheck] = isLamplit ? lamplit : Array(series.prefix(count))
        for check in shown {
            // `-seedNoPaper YES`: Auf dem neuesten Foto fehlt das Blatt, auch im Bild.
            if defaults.bool(forKey: "seedNoPaper"), check === shown.last, var analysis = check.analysis {
                analysis.photo.whiteReference = "none"
                check.apply(analysis, light: nil)
                check.photo = check.photo.flatMap(withoutPaper)
            }
            context.insert(check)
        }

        // Tagebuch der letzten sieben Tage: 6 Kaffee, 2 Tee, 1 Rotwein, 1 Cola.
        let diary: [(Int, StainKind)] = [(6, .cola), (5, .coffee), (4, .tea), (3, .coffee), (2, .coffee), (2, .redWine),
                                         (1, .coffee), (1, .tea), (0, .coffee), (0, .coffee)]
        for (index, item) in diary.enumerated() {
            let date = daysAgo(item.0, hour: 9).addingTimeInterval(Double(index))
            context.insert(StainEntry(kind: item.1, date: min(date, .now)))
        }
        for days in 1...9 {
            for slot in BrushLog.Slot.allCases { BrushLog.toggle(slot, on: daysAgo(days)) }
        }
        BrushLog.toggle(.morning)

        try? context.save()
        let checks = (try? context.fetch(FetchDescriptor<SmileCheck>())) ?? []
        let entries = (try? context.fetch(FetchDescriptor<StainEntry>())) ?? []
        Achievements.evaluate(checks: checks, diary: entries, badges: badges)
        badges.justUnlocked = nil
    }
}

/// Die Fotoreihe der Bildschirmfotos: fünf Samstage, einer davon bei Lampenlicht. Nachgestellte Bilder, siehe BILDNACHWEISE.md.
/// Die Stufen sind an den mittleren Schneidezähnen der Bilder gemessen (Farbe im Verhältnis zum Blatt, gegen die Farbleiste der App):
/// 11, 11, 9 (Lampe), 8, 8. Nie an die Regel anpassen: Die App nennt das „Kein sicherer Unterschied“, und genau das zeigen die Bilder.
/// `testDemoStagesAreMeasured` misst nach.
enum DemoSeries {
    struct Item {
        let days: Int
        let nearest: String
        let low: String
        let high: String
        let isLamplit: Bool
        let sample: Sample

        func on(day: Int) -> Item { Item(days: day, nearest: nearest, low: low, high: high, isLamplit: isLamplit, sample: sample) }
    }

    static let items = [
        Item(days: 28, nearest: "B3", low: "D3", high: "A3.5", isLamplit: false, sample: .first),
        Item(days: 21, nearest: "B3", low: "D3", high: "A3.5", isLamplit: false, sample: .second),
        Item(days: 14, nearest: "A3", low: "C2", high: "B3", isLamplit: true, sample: .lamplit),
        Item(days: 7, nearest: "D4", low: "C2", high: "A3", isLamplit: false, sample: .fourth),
        Item(days: 0, nearest: "D4", low: "C2", high: "A3", isLamplit: false, sample: .today)
    ]

    /// Neue Gestaltung mit Vergleich auf „Heute“: erstes und viertes Bild tauschen den Tag. So stehen dort zwei Bilder untereinander, die auch
    /// ähnlich aussehen. Jedes Bild behält seine gemessene Stufe (8, 11, Lampe, 11, 8).
    static func shown(_ defaults: UserDefaults) -> [Item] {
        let look = LookVariant.shown(defaults.string(forKey: LookVariant.storageKey) ?? "")
        guard look == .bold, defaults.bool(forKey: "seedToday"), !defaults.bool(forKey: "seedOne") else { return items }
        return swapped
    }

    static var swapped: [Item] {
        var out: [Item] = items
        out[0] = items[3].on(day: items[0].days)
        out[3] = items[0].on(day: items[3].days)
        return out
    }

    @MainActor
    static func checks(_ items: [Item] = DemoSeries.items, date: (Int) -> Date) -> [SmileCheck] {
        guard let url = Bundle.main.url(forResource: "DemoSmile", withExtension: "json"), let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(SmileAnalysis.self, from: data) else { return [] }
        return items.map { item in
            var analysis = demo
            analysis.shade.nearest = item.nearest
            analysis.shade.lighterBound = item.low
            analysis.shade.darkerBound = item.high
            if item.isLamplit { analysis.photo.lighting = "too_warm" }
            return SmileCheck(analysis: analysis, photo: item.sample.data, date: date(item.days), whitening: .dentistHome,
                              // Wirklich am Blatt im Bild gemessen, wie bei einem eigenen Foto.
                              light: item.sample.picture?.light(fallback: (item.sample.lips ?? Sample.today.lips)?.box))
        }
    }
}

/// Alles löschen, was die App selbst gespeichert hat.
@MainActor
enum AppReset {
    /// `false`: Das Löschen ließ sich nicht sichern. Dann ist noch alles da, und die App sagt es.
    @discardableResult
    static func wipe(context: ModelContext, badges: BadgeStore, by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        // Einzeln statt `delete(model:)`: Offene Listen (`@Query`) sehen die Löschung so sofort.
        // Lassen sich die Einträge nicht lesen, ist auch nichts gelöscht: Das gilt dann als Fehler, nicht als „leer“.
        let isGone = context.sichern { store in
            for check in try store.fetch(FetchDescriptor<SmileCheck>()) { store.delete(check) }
            for entry in try store.fetch(FetchDescriptor<StainEntry>()) { store.delete(entry) }
            if let write { try write(store) } else { try store.save() }
        }
        guard isGone else {
            if write == nil { Sicherungsfehler.zeigen() }
            return false
        }
        badges.reset()
        BrushLog.reset()
        DentistPlan.reset()
        WhiteningPlan.reset()
        PhotoRhythm.reset()
        WindowReminder.cancel()
        Restorations.reset()
        Reminders.cancel(BrushLog.reminderIDs)
        UserDefaults.standard.set(false, forKey: BrushLog.remindersKey)
        UserDefaults.standard.removeObject(forKey: LookVariant.storageKey)
        SmileAlbum.clear()
        // Auch eine gerade laufende Planung findet danach keinen Bestand mehr.
        PhotoRhythm.replan(context)
        return true
    }
}
