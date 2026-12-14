import SwiftUI
import SwiftData
import PhotoCore

@main
struct BlattkundeApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Gewählte Sprache: Wechsel zeichnet die App-Bildschirme sofort neu.
    @AppStorage(PlantLanguage.key) private var language = ""

    init() {
        // Ein Beispiel für beide Abläufe (Bestimmen und Doktor): die Datei enthält die Felder beider Antworten.
        let demo = Bundle.main.url(forResource: "DemoPlant", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                // Einstieg direkt mit Foto: keine Plan-Seite, nach der Begrüßung öffnet sich die Kamera.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView().id(language) }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, PlantLanguage.locale)
            .tint(Herb.violet)
        }
        .modelContainer(for: [Specimen.self, DoctorCase.self])
    }
}

/// Abzeichen nach jeder Änderung prüfen.
@MainActor
enum Achievements {
    static func evaluate(specimens: [Specimen], cases: [DoctorCase], badges: BadgeStore) {
        badges.evaluate("first_specimen", when: !specimens.isEmpty)
        badges.evaluate("herbar_10", when: specimens.count >= 10)
        let families = Set(specimens.compactMap { $0.analysis?.family }.filter { !$0.isEmpty })
        badges.evaluate("families_5", when: families.count >= 5)
        badges.evaluate("garden_5", when: specimens.filter(\.inGarden).count >= 5)
        badges.evaluate("doctor_closed", when: cases.contains { $0.closedAt != nil })
    }
}
