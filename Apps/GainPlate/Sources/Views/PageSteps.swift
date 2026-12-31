import SwiftUI

// Unterseiten als eigene Schritte im Pfad ihres `NavigationStack`. Öffnete eine schon geöffnete Seite ihre Unterseite mit
// `navigationDestination(isPresented:)` oder `(item:)`, erzeugte SwiftUI die Seite unter Last endlos neu: Sie blieb weiß.
// Darum hält die Wurzel eines Stapels den Pfad (`PageSteps`, über die Umgebung erreichbar) und kennt alle Ziele (`pageSteps()`).

/// Unterseite, die Tasten, Menüs und Startargumente öffnen.
enum PageStep: Hashable {
    /// Einstellungs- oder Planseite (`SettingsDestination`).
    case settings(SettingsRoute)
    case appData
    case moreSettings
    /// „Was Premium enthält“.
    case premiumOverview
    case recipe(RecipeRoute)
    /// „Eigene Lebensmittel und Gerichte“ mit diesem Filter.
    case ownLibrary(OwnLibrary.Filter)
    case editFood(OwnFood)
    /// Neues Lebensmittel, leer oder mit übernommenen Werten.
    case newFood(OwnFoodDraft?)
    case editDish(OwnDish)
    case newDish
    /// Gericht aus Foto oder Text.
    case importDish
}

/// Pfad eines `NavigationStack`. Die Ansicht mit dem Stapel hält ihn als Zustand und gibt ihn mit `.environment(...)` weiter.
@MainActor
@Observable
final class PageSteps {
    var path = NavigationPath() {
        didSet {
            if path.count < topCount { top = nil }
        }
    }
    /// Zuletzt hier geöffneter Schritt und seine Tiefe, damit ein Doppeltipp keine zweite gleiche Seite darüberlegt.
    @ObservationIgnored private var top: AnyHashable?
    @ObservationIgnored private var topCount = 0

    /// Legt eine Seite über die offene.
    func open(_ step: PageStep) { push(step) }

    /// Wie `open`, für Ziele, die nur eine Wurzel kennt (z. B. die Zeilen des Profils).
    func push<Step: Hashable>(_ step: Step) {
        let next = AnyHashable(step)
        if top == next, topCount == path.count { return }
        path.append(step)
        top = next
        topCount = path.count
    }
}

extension View {
    /// Ziele aller Schritte aus `PageStep`; gehört an den Inhalt der Wurzel eines `NavigationStack(path:)`.
    func pageSteps() -> some View {
        navigationDestination(for: PageStep.self) { step in PageStepView(step: step) }
    }
}

private struct PageStepView: View {
    let step: PageStep

    var body: some View {
        switch step {
        case .settings(let route): SettingsDestination(page: route.page, anchor: route.anchor)
        case .appData: AppDataScreen()
        case .moreSettings: Z2MoreSettingsView()
        case .premiumOverview: PremiumOverviewView()
        case .recipe(let route): RecipeDetailView(route: route)
        case .ownLibrary(let filter): OwnFoodsScreen(filter: filter)
        case .editFood(let food): OwnFoodEditor(food: food)
        case .newFood(let draft): OwnFoodEditor(food: nil, draft: draft)
        case .editDish(let dish): OwnDishEditor(dish: dish)
        case .newDish: OwnDishEditor()
        case .importDish: RecipeImportView()
        }
    }
}
