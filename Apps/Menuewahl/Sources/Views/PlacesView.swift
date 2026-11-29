import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf der Restaurants: jedes Restaurant einmal, mit Besuchen und Lieblingsgericht.
struct PlacesView: View {
    @Environment(\.theme) private var theme
    @Query(sort: \Visit.date, order: .reverse) private var visits: [Visit]
    let onScan: () -> Void

    private var places: [PlaceSummary] { MenuInsights.places(visits) }
    private var unnamed: [Visit] { visits.filter { MenuInsights.placeKey($0.restaurantName).isEmpty } }

    var body: some View {
        NavigationStack {
            Group {
                if visits.isEmpty {
                    EmptyStateView(systemImage: "mappin.and.ellipse", title: T("places.empty.title"),
                                   message: T("places.empty.body"), actionTitle: T("scan.button"), action: onScan)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(T("places.count", places.count, visits.count))
                                .font(theme.font(.subheadline))
                                .foregroundStyle(.secondary)
                            ForEach(places) { place in
                                NavigationLink {
                                    PlaceDetailView(place: place)
                                } label: { PlaceCard(place: place) }
                                .buttonStyle(.plain)
                            }
                            if !unnamed.isEmpty {
                                SectionHeader(T("places.unnamed"))
                                ForEach(unnamed) { visit in
                                    NavigationLink { VisitDetailView(visit: visit) } label: { VisitRow(visit: visit) }
                                        .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                    }
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.places"))
        }
    }
}

struct PlaceCard: View {
    @Environment(\.theme) private var theme
    let place: PlaceSummary

    var body: some View {
        Card {
            HStack(alignment: .top, spacing: 14) {
                Text(String(place.name.prefix(1)).uppercased())
                    .font(.system(.title2, design: theme.fontDesign, weight: .bold))
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 48, height: 48)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(theme.gradient))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(place.name).font(theme.font(.headline, weight: .semibold))
                    HStack(spacing: 6) {
                        if !place.cuisine.isEmpty { Text(place.cuisine) }
                        Text(T("places.visits", place.visits))
                    }
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
                    if let favourite = place.favourite {
                        Label(T("places.favourite", favourite), systemImage: "heart.fill")
                            .font(theme.font(.footnote))
                            .foregroundStyle(theme.accent)
                            .lineLimit(2)
                    }
                }
                Spacer()
                Text(place.lastVisit.formatted(.relative(presentation: .named)))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
    }
}

/// Ein Restaurant: alle Besuche, was man genommen hat.
struct PlaceDetailView: View {
    @Environment(\.theme) private var theme
    @Query(sort: \Visit.date, order: .reverse) private var allVisits: [Visit]
    let place: PlaceSummary

    private var visits: [Visit] { allVisits.filter { MenuInsights.placeKey($0.restaurantName) == place.key } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    StatTile(value: "\(visits.count)", label: T("place.stat.visits"), systemImage: "calendar")
                    StatTile(value: MenuInsights.averageFit(visits).map(MenuInsights.fitWord) ?? "–", label: T("place.stat.fit"), systemImage: "target")
                }
                if let favourite = place.favourite {
                    Card {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(T("place.again")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(theme.accent)
                            Text(favourite).font(theme.heading(.title3))
                            Text(T("place.again.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        }
                    }
                }
                SectionHeader(T("place.history"))
                ForEach(visits) { visit in
                    NavigationLink { VisitDetailView(visit: visit) } label: { VisitRow(visit: visit) }
                        .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle(place.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Ein Besuch: das damalige Ranking, nachträglich wählen oder die Bestell-Karte zeigen.
struct VisitDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    let visit: Visit

    @State private var expandedRank: Int?
    @State private var waiterDish: TopDish?
    @State private var confirmDelete = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if let data = visit.photo, let image = UIImage(data: data) {
                    Image(uiImage: image)
                        .resizable().scaledToFill()
                        .frame(height: 160).frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                        .accessibilityHidden(true)
                }
                Text(visit.date.formatted(date: .complete, time: .shortened))
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
                if let analysis = visit.analysis {
                    ForEach(analysis.top) { dish in
                        DishCard(
                            dish: dish,
                            currency: analysis.currency,
                            expanded: (expandedRank ?? visit.chosenRank ?? 1) == dish.rank,
                            isChosen: visit.chosenRank == dish.rank,
                            onExpand: { withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { expandedRank = dish.rank } },
                            onChoose: { choose(dish) },
                            onWaiter: { showWaiter(dish) }
                        )
                    }
                    if !visit.chosenDish.isEmpty { tasteCard }
                    MedicalDisclaimer(text: T("result.estimate"))
                }
                Button(T("visit.delete"), role: .destructive) { confirmDelete = true }
                    .font(theme.font(.subheadline))
                    .padding(.top, 8)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle(visit.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $waiterDish) { dish in
            WaiterCardView(dish: dish, language: visit.menuLanguage) { waiterDish = nil }
        }
        .confirmationDialog(T("visit.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("visit.delete"), role: .destructive) {
                // Erst zurück, dann löschen: so zeigt keine Ansicht mehr den gelöschten Besuch.
                let doomed = visit
                dismiss()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    context.delete(doomed)
                    try? context.save()
                }
            }
        }
    }

    /// „Hat es geschmeckt?“: ein Tipper, fließt in die nächste Empfehlung.
    private var tasteCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("taste.question", visit.chosenDish)).font(theme.font(.headline, weight: .semibold))
                HStack(spacing: 10) {
                    tasteButton("liked", title: T("taste.liked"), symbol: "hand.thumbsup.fill")
                    tasteButton("disliked", title: T("taste.disliked"), symbol: "hand.thumbsdown.fill")
                }
                Text(T("taste.footer")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func tasteButton(_ value: String, title: String, symbol: String) -> some View {
        let selected = visit.tasteRaw == value
        return Button {
            Haptics.tick()
            visit.tasteRaw = selected ? "" : value
            try? context.save()
        } label: {
            Label(title, systemImage: symbol)
                .font(theme.font(.subheadline, weight: .semibold))
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(selected ? theme.onAccent : .primary)
                .background(selected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.1)),
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func choose(_ dish: TopDish) {
        visit.choose(dish)
        try? context.save()
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges)
    }

    private func showWaiter(_ dish: TopDish) {
        waiterDish = dish
        visit.usedWaiterCard = true
        if visit.chosenRank == nil { visit.choose(dish) }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }
}
