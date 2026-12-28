import SwiftUI
import SwiftData
import PhotoCore

@main
struct FarbsaisonApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: ScreenshotSupport.scanResult))
        // Nach dem Kern: Er setzt beim Start seine eigenen Texte in der Sprache des iPhones.
        SeasonLanguage.applyToCore()
        Face.applyToNavigationBar()
    }

    var body: some Scene {
        WindowGroup {
            SeasonRoot()
                .environment(core)
                .environment(badges)
        }
        .modelContainer(for: [TypeReading.self, CheckedItem.self])
    }
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static let sharedKey = "farbsaison.shared"
    static let drapeKey = "farbsaison.drapeUsed"
    static let neighbourKey = "farbsaison.neighbourCompared"

    static func evaluate(readings: [TypeReading], badges: BadgeStore) {
        let defaults = UserDefaults.standard
        let current = readings.first?.type
        let confirmations = current.map { ColorInsights.confirmations(readings, for: $0) } ?? 0
        badges.evaluate("first_reading", when: readings.contains { !$0.isManual })
        badges.evaluate("confirmed", when: confirmations >= 2 && !ColorInsights.isContested(readings))
        badges.evaluate("steady", when: confirmations >= 3 && !ColorInsights.isContested(readings))
        badges.evaluate("drape", when: defaults.bool(forKey: drapeKey))
        badges.evaluate("neighbour", when: defaults.bool(forKey: neighbourKey))
        badges.evaluate("shared", when: defaults.bool(forKey: sharedKey))
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let readings = (try? context.fetch(FetchDescriptor<TypeReading>(sortBy: [SortDescriptor(\.date, order: .reverse)]))) ?? []
        evaluate(readings: readings, badges: badges)
    }

    static func mark(_ key: String, context: ModelContext, badges: BadgeStore) {
        UserDefaults.standard.set(true, forKey: key)
        evaluate(context: context, badges: badges)
    }
}
