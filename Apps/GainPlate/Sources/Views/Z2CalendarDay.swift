import SwiftUI

/// GP-0381: der angetippte Tag unter dem aufgeklappten Monat: Datum, Summe und seine Mahlzeiten als kleine Teller.
/// Der Monat bleibt offen, bis „OK“ getippt wird. Zahlen nur, wo „Heute“ sie in den Zeilen zeigt.
struct Z2CalendarDay: View {
    let title: String
    /// „1.840 kcal“; `nil` = keine Zahl (Schutz, zahlenarm, leerer Tag).
    var energy: String? = nil
    let meals: [Meal]
    let showsNumbers: Bool
    let onOpen: (Meal) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Z2XxlStack(spacing: style.spacing.s) {
                Text(title)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                if let energy {
                    Text(energy)
                        .font(.body)
                        .monospacedDigit()
                        .foregroundColor(style.secondaryText.color)
                }
            }
            if meals.isEmpty {
                Text(T("prot4.food.none"))
                    .font(.body)
                    .foregroundColor(style.secondaryText.color)
            } else if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: style.spacing.s) {
                    ForEach(meals) { meal in mealButton(meal) { wideLabel(meal) } }
                }
            } else {
                let columns = Array(repeating: GridItem(.flexible(), spacing: style.spacing.xs, alignment: .top), count: 4)
                LazyVGrid(columns: columns, alignment: .leading, spacing: style.spacing.m) {
                    ForEach(meals) { meal in mealButton(meal) { smallLabel(meal) } }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, style.spacing.s)
    }

    private func shownName(_ meal: Meal) -> String { NewTodayRows.displayName(meal.name, date: meal.date) }

    /// Eigene Knopf-Form je Mahlzeit: In einer Listenzeile lösten Standard-Knöpfe sonst gemeinsam aus.
    private func mealButton<Label: View>(_ meal: Meal, @ViewBuilder label: () -> Label) -> some View {
        Button { onOpen(meal) } label: { label().contentShape(Rectangle()) }
            .buttonStyle(.borderless)
            .accessibilityLabel(showsNumbers ? shownName(meal) + ", " + meal.kcalText : shownName(meal))
    }

    private func smallLabel(_ meal: Meal) -> some View {
        VStack(spacing: style.spacing.xs) {
            Z2FoodImage(data: meal.photo, name: shownName(meal), side: 60)
            // Eine Stufe kleiner: „Kichererbsen-“ passt mit seinem Strich in eine Zeile.
            Text(shownName(meal))
                .font(.caption)
                .foregroundColor(style.primaryText.color)
                .lineLimit(2)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, alignment: .top)
    }

    private func wideLabel(_ meal: Meal) -> some View {
        HStack(spacing: style.spacing.m) {
            Z2FoodImage(data: meal.photo, name: shownName(meal))
            Text(shownName(meal))
                .font(.body)
                .foregroundColor(style.primaryText.color)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
    }
}
