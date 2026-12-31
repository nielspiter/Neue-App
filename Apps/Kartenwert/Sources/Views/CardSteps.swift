import SwiftUI
import SwiftData
import PhotoCore

// Unterseiten als Schritte im Pfad ihres `NavigationStack`. Öffnete die Kartenseite ihre Nahansicht mit `navigationDestination(item:)`,
// erzeugte SwiftUI die Seite unter Last endlos neu, sie blieb weiß. Darum hält die Wurzel jedes Stapels den Pfad (`CardSteps`) und kennt
// alle Ziele (`cardSteps()`).

enum CardStep: Hashable {
    case card(CollectedCard)
    case coin(CollectedCoin)
    /// Nahansicht einer Karte, liegt über ihrer Seite.
    case inspect(CollectedCard, InspectionPart)
    case pieces(PieceListPage.Kind)
    case value(ValuePages.Page)
}

/// Pfad eines Stapels. Die Ansicht mit dem Stapel hält ihn als Zustand und gibt ihn mit `.environment(...)` weiter.
@MainActor
@Observable
final class CardSteps {
    /// Was im Menü der Nahansicht gewählt wurde. Blätter und Entfernen gehören zur Kartenseite darunter, sie führt es aus.
    struct Wish: Equatable {
        enum Action { case edit, remove, refresh }
        let card: UUID
        let action: Action
    }

    var path: [CardStep] = []
    var wish: Wish?

    /// Legt eine Seite über die offene; ein Doppeltipp legt keine zweite gleiche darüber.
    func open(_ step: CardStep) {
        guard path.last != step else { return }
        path.append(step)
    }

    func back() {
        if !path.isEmpty { path.removeLast() }
    }

    /// Erst die Nahansicht schließen, dann handelt die Kartenseite.
    func closeAndAsk(_ wish: Wish) {
        back()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            self.wish = wish
        }
    }
}

extension View {
    /// Ziele aller Schritte; gehört an den Inhalt der Wurzel eines `NavigationStack(path:)`. `onDeleted`: eine Karte wurde auf ihrer Seite entfernt.
    func cardSteps(onDeleted: @escaping () -> Void = {}) -> some View {
        navigationDestination(for: CardStep.self) { step in CardStepView(step: step, onDeleted: onDeleted) }
    }
}

private struct CardStepView: View {
    let step: CardStep
    let onDeleted: () -> Void

    var body: some View {
        switch step {
        case .card(let card): CardDetailView(card: card, onDeleted: onDeleted)
        case .coin(let coin): CoinDetailView(coin: coin)
        case .inspect(let card, let part): CardInspection(card: card, part: part)
        case .pieces(let kind): PieceListPage(kind: kind)
        case .value(let page): ValuePages(page: page)
        }
    }
}

/// Nahansicht einer Karte aus der Sammlung.
private struct CardInspection: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CardSteps.self) private var steps: CardSteps?
    let card: CollectedCard
    let part: InspectionPart
    @State private var image: UIImage?
    @State private var corners: [UIImage]?

    var body: some View {
        if let analysis = card.analysis {
            InspectionPage(image: image ?? card.pageImage, name: card.name, isCut: card.largePhoto != nil, corners: corners ?? card.cornerImages, condition: analysis.condition,
                           guides: card.centering, part: part, onMeasure: { measured in
                card.centering = measured
                card.saveChange(in: context, badges: badges)
            }, analysis: analysis, onEdit: { changed in
                card.update(to: changed)
                card.saveChange(in: context, badges: badges)
                steps?.wish = wish(.refresh)
            }) { menu }
            // Einmal laden statt bei jedem Zeichnen.
            .onAppear {
                guard image == nil else { return }
                image = card.pageImage
                corners = card.cornerImages
            }
        }
    }

    private func wish(_ action: CardSteps.Wish.Action) -> CardSteps.Wish { CardSteps.Wish(card: card.id, action: action) }

    /// Der Stern steht hier im Menü, damit der Titel mittig sitzt.
    private var menu: some View {
        Menu {
            Button {
                Haptics.tick()
                card.isFavorite.toggle()
                card.saveChange(in: context, badges: badges)
            } label: { Label(card.starLabel, systemImage: card.starSymbol) }
            if card.identityConfirmed {
                Button { steps?.closeAndAsk(wish(.edit)) } label: { Label(T("fix.title"), systemImage: "pencil") }
            }
            Button(role: .destructive) { steps?.closeAndAsk(wish(.remove)) } label: { Label(T("detail.delete"), systemImage: "trash") }
        } label: {
            KWBarSymbol(name: "ellipsis")
        }
        .accessibilityLabel(T("detail.more"))
    }
}

/// Gemeinsames von Kartenseite und Nahansicht.
@MainActor
extension CollectedCard {
    var pageImage: UIImage? { (largePhoto ?? photo).flatMap { UIImage(data: $0) } }
    var cornerImages: [UIImage] { cornerPhotos.compactMap { UIImage(data: $0) } }
    var starSymbol: String { isFavorite ? "star.fill" : "star" }
    var starLabel: String { T(isFavorite ? "detail.unfavorite" : "detail.favorite") }

    func saveChange(in context: ModelContext, badges: BadgeStore) {
        SaveTrouble.save(context)
        let all = (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? []
        Achievements.evaluate(cards: all, badges: badges)
    }
}
