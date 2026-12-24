import SwiftUI
import SwiftData
import PhotoCore

@main
struct FundwertApp: App {
    @State private var core = AppRecipe.makeCore()
    @State private var badges = FundwertApp.makeBadges()
    @State private var tab = "discover"
    /// Gewählte Sprache. Ein Wechsel erzeugt Dienste, Bezahlseite und Auszeichnungen neu, damit alles sofort die neue Sprache spricht.
    @AppStorage(FundLanguage.key) private var language = ""
    /// Sprache, für die `core` und `badges` gebaut sind; zeichnet die Bildschirme nach dem Wechsel neu.
    @State private var builtFor = FundLanguage.selected

    static func makeBadges() -> BadgeStore { BadgeStore(badges: AppRecipe.badges + FurnitureRecipe.badges) }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                // Einstieg direkt mit Foto: keine Plan-Seite, nach der Begrüßung öffnet sich die Kamera.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView(tab: $tab).id(builtFor) }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, FundLanguage.locale)
            .onChange(of: language) { _, new in
                core = AppRecipe.makeCore()
                badges = Self.makeBadges()
                builtFor = new
                let purchases = core.purchases
                Task { await purchases.refreshEntitlements() }
            }
        }
        .modelContainer(for: [Find.self, Piece.self, Heir.self])
    }
}
