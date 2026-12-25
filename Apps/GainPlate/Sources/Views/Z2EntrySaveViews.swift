import SwiftUI
import SwiftData
import PhotoCore

/// GP-0105 (D275): Zeile „Merken“ im Eintrag-Detail (nur Stufe 2), gleich sichtbar wie Löschen. Die Logik steht in `Z2EntrySave`.
struct Z2EntrySaveSection: View {
    @Environment(\.modelContext) private var context
    @Query private var favorites: [FavoriteMeal]
    let meal: Meal

    var body: some View {
        if Z2EntrySave.isOffered(for: meal) {
            let saved: Bool = Favorites.isFavorite(meal, in: favorites)
            Section {
                Button {
                    Z2EntrySave.toggle(meal, favorites: favorites, in: context)
                } label: {
                    Label(T(Z2EntrySave.labelKey(saved: saved)), systemImage: saved ? "bookmark.fill" : "bookmark")
                        .frame(minHeight: 44, alignment: .leading)
                }
                .accessibilityHint(T("z2.save.hint"))
            }
        }
    }
}
