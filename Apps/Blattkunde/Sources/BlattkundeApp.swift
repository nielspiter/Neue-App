import SwiftUI
import SwiftData
import PhotoCore

@main
struct BlattkundeApp: App {
    @State private var core = BlattkundeApp.services()
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Offener Reiter: liegt hier oben, damit ein Sprachwechsel im Profil nicht auf den Start zurückwirft.
    @State private var tab = "start"
    /// Gewählte Sprache: Ein Wechsel zeichnet alles sofort neu, auch Bezahlseite, Zustimmung und Einstellungen des Kerns.
    @AppStorage(PlantLanguage.key) private var language = ""

    /// Dienste des Kerns mit allen Texten in der gewählten Sprache (Blattkunde-P6).
    @MainActor private static func services() -> CoreServices {
        CoreText.apply(language: PlantLanguage.effective, overrides: AppRecipe.coreTexts)
        // Ein Beispiel für beide Abläufe (Bestimmen und Doktor): die Datei enthält die Felder beider Antworten.
        let demo = Bundle.main.url(forResource: "DemoPlant", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        return CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo)
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                // Einstieg direkt mit Foto: keine Plan-Seite, nach der Begrüßung öffnet sich die Kamera.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView(tab: $tab).id(ObjectIdentifier(core)) }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, PlantLanguage.locale)
            .environment(\.onboardingHero, AnyView(WelcomeHero()))
            // Schrift wächst bis gut zur doppelten Größe mit; darüber zerfielen auch kurze Wörter in Bruchstücke.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .tint(Herb.violet)
            .onChange(of: language) { _, _ in
                core = Self.services()
                badges = BadgeStore(badges: AppRecipe.badges)
            }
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
