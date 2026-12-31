import SwiftUI
import SwiftData

/// Seiten rund um ein Teil als Schritte im Pfad ihres `NavigationStack`. Öffnete eine schon geöffnete Seite die nächste mit
/// `navigationDestination(item:)`, erzeugte SwiftUI sie unter Last endlos neu, sie blieb weiß. Darum hält die Wurzel eines Stapels den
/// Pfad (`ItemSteps`, über die Umgebung erreichbar) und kennt alle Ziele (`itemSteps()`).
enum ItemStep: Hashable {
    /// Seite des Teils.
    case item(ClosetItem)
    /// Verkaufsplan; `sell`: gleich mit dem Blatt „Für wie viel …“.
    case plan(ClosetItem, sell: Bool)
    /// Unterseite des Teils: Preis, Angaben, Versand, Fotos.
    case page(ClosetItem, DraftRoute)
    /// Sachen, die online sind, zum Eintragen eines Verkaufs.
    case sellable(newestFirst: Bool)
}

@MainActor
@Observable
final class ItemSteps {
    var path: [ItemStep] = []

    /// Legt eine Seite über die offene; ein Doppeltipp legt keine zweite gleiche darüber.
    func open(_ step: ItemStep) {
        guard path.last != step else { return }
        path.append(step)
    }
}

extension View {
    /// Gehört an den Inhalt der Wurzel eines `NavigationStack(path:)`; der Stapel gibt `ItemSteps` mit `.environment(...)` weiter.
    func itemSteps() -> some View {
        navigationDestination(for: ItemStep.self) { step in
            switch step {
            case .item(let item): StackItemView(item: item).id(item.id)
            case .plan(let item, let sell): SellPlanView(item: item, asksSold: sell)
            case .page(let item, let route): StackItemPage(item: item, route: route)
            case .sellable(let newestFirst): SellablePage(newestFirst: newestFirst)
            }
        }
    }
}

private struct SellablePage: View {
    @Query private var items: [ClosetItem]

    init(newestFirst: Bool) { _items = Query(StackReload.descriptor(token: 0, newestFirst: newestFirst)) }

    var body: some View { SellableListView(items: items) }
}

extension ClosetItem {
    /// Eigener Preis oder bewusst gewählter Vorschlag: ab jetzt festgelegt.
    func takePrice(_ value: Double, origin: PriceOrigin) {
        askingPrice = value
        priceOrigin = origin.rawValue
        if stage < .priced { stage = .priced }
    }
}
