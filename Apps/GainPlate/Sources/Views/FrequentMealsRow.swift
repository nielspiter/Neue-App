import SwiftUI
import SwiftData
import PhotoCore

/// „Oft gegessen“ auf „Heute“: zuerst die Favoriten (mit Stern), dann was in 30 Tagen mindestens zweimal
/// eingetragen wurde (Vorlage MacroFactor, Yazio). Ein Tipp öffnet die Portion zum Bestätigen („Alles“ vorausgewählt),
/// erst dann wird ohne KI gebucht; danach lässt sich der Eintrag einige Sekunden lang rückgängig machen.
struct FrequentMealsRow: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \FavoriteMeal.created, order: .reverse) private var favorites: [FavoriteMeal]

    /// Alle Mahlzeiten (für „oft gegessen“).
    let meals: [Meal]
    /// Kalorien und Eiweiß unter dem Namen; im Schutzfall aus (`Protection.showsQuickPickNumbers`).
    var showsNumbers: Bool = true

    @State private var showInfo = false
    @State private var booked: BookedEntry?
    @State private var dayAsk = DayAsk()
    /// Tipp auf eine Karte: erst die Portion bestätigen, dann buchen (Fassung 2, G-24: nie blind buchen).
    @State private var draft: PortionDraft?

    var body: some View {
        let keys = Set(favorites.map(\.key))
        let frequent = meals.frequent.filter { !keys.contains(Favorites.key($0.name)) }
        if !favorites.isEmpty || !frequent.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                header
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        // Reihenfolge wie in der Bibliothek („Ordnen“).
                        ForEach(FavoriteOrder.sorted(favorites)) { favorite in
                            chip(name: favorite.name,
                                 detail: "\(favorite.kcalText) · \(favorite.proteinCompact) \(T("macro.proteinShort"))",
                                 starred: true) {
                                draft = FavoriteTap.portion(for: favorite, date: .now)
                            }
                            .contextMenu {
                                Button(role: .destructive) {
                                    EntryService(context: context).removeAndSave(favorite)
                                } label: {
                                    Label(T("fav.remove"), systemImage: "star.slash")
                                }
                            }
                        }
                        ForEach(frequent) { meal in
                            chip(name: meal.name,
                                 detail: "\(meal.kcalText) · \(meal.proteinCompact) \(T("macro.proteinShort"))",
                                 starred: false) {
                                draft = PortionDraft(meal: meal.repeated())
                            }
                        }
                    }
                }
                if let booked {
                    UndoBanner(text: T("nextcard.booked", booked.name)) {
                        booked.undo(in: context)
                        Haptics.tap()
                        withAnimation(.snappy) { self.booked = nil }
                    }
                }
            }
            .sheet(item: $draft) { item in
                PortionConfirmSheet(draft: item) { meal in book(meal) }
            }
            .dayAsk(dayAsk)
            .task(id: booked?.token) {
                guard booked != nil else { return }
                try? await Task.sleep(for: .seconds(6))
                guard !Task.isCancelled else { return }
                withAnimation(.snappy) { booked = nil }
            }
        }
    }

    private var header: some View {
        HStack(spacing: 6) {
            GPSectionTitle(T("frequent.title"))
            Button { showInfo.toggle() } label: {
                Image(systemName: "info.circle").font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("frequent.info"))
            .popover(isPresented: $showInfo) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("frequent.footer"))
                    Text(T("fav.footer"))
                }
                .font(GPText.caption.font).padding()
                .frame(idealWidth: 280).fixedSize(horizontal: false, vertical: true)
                .presentationCompactAdaptation(.popover)
            }
            Spacer()
        }
    }

    private func chip(name: String, detail: String, starred: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    if starred {
                        Image(systemName: "star.fill").font(.caption).foregroundStyle(Color.surfaceSecondary)
                            .accessibilityLabel(T("fav.badge"))
                    }
                    Text(name).font(GPText.section.font)
                        .lineLimit(3).fixedSize(horizontal: false, vertical: true)
                }
                if showsNumbers {
                    Text(detail)
                        .font(GPText.caption.font.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
                }
            }
            .frame(width: 200, alignment: .topLeading)
            .padding(GPSpace.row)
            .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: GPRadius.control, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("frequent.add", name))
    }

    private func book(_ meal: Meal) {
        dayAsk.log(meal, registerUndo: false, afterSheet: true, in: context) { resolution in
            // Wurde eine Summe ersetzt, steht das „Rückgängig“ für beides in der gemeinsamen Leiste.
            guard resolution == .none else { return }
            let entry = BookedEntry(meal)
            withAnimation(.snappy) { booked = entry }
        }
    }
}

extension View {
    /// „Als Favorit merken“ oder „Favorit entfernen“ für Kontextmenü und Wischen auf einer Mahlzeit.
    func favoriteButton(for meal: Meal, favorites: [FavoriteMeal], in context: ModelContext) -> some View {
        let isFavorite = Favorites.isFavorite(meal, in: favorites)
        return Button {
            Favorites.toggle(meal, favorites: favorites, in: context)
            Haptics.success()
        } label: {
            Label(isFavorite ? T("fav.remove") : T("fav.add"), systemImage: isFavorite ? "star.slash" : "star")
        }
    }
}
