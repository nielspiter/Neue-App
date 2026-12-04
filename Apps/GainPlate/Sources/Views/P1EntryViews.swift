import SwiftUI
import SwiftData
import PhotoCore

// Paket P1 „Eintragen“: Ansichten, die in bestehende Blätter mit je einer Zeile eingehängt sind.

/// Nr. 5: Dasselbe Gericht mit anderer Menge als weiteren Favoriten merken. Steht in „Portion bestätigen“, sobald eine
/// andere Menge gewählt ist; der neue Favorit trägt die Menge im Namen („Haferflocken (60 g)“ oder „Müsli × 1,5“).
struct P1FavoriteAmountButton: View {
    @Environment(\.modelContext) private var context
    @Query private var favorites: [FavoriteMeal]
    /// Vorschau des Eintrags mit der gewählten Menge (`PortionConfirm.meal`).
    let meal: Meal
    let factor: Double
    @State private var savedKey: String?

    private var keys: Set<String> { Set(favorites.map(\.key)) }
    private var isSaved: Bool { savedKey == Favorites.key(meal.name) || keys.contains(Favorites.key(meal.name)) }

    var body: some View {
        if abs(factor - 1) > 0.001 {
            Section {
                if isSaved {
                    Label(T("p1.fav.saved", meal.name), systemImage: "star.fill")
                        .font(GPText.body.font)
                        .foregroundStyle(.secondary)
                } else if FavoriteAmounts.canAdd(meal, factor: factor, favoriteKeys: keys) {
                    Button {
                        context.insert(FavoriteMeal(from: meal))
                        try? context.save()
                        savedKey = Favorites.key(meal.name)
                        Haptics.success()
                    } label: {
                        Label(T("p1.fav.add"), systemImage: "star")
                    }
                }
            } footer: {
                Text(T("p1.fav.footer"))
            }
        }
    }
}

/// Nr. 1, 3, 7, 8, 9: Abschnitte unter Plan › App und Daten › Eintragen (`AD-EIN`).
struct P1EntrySettingsSections: View {
    @AppStorage(EntryPrefs.extraPhotosKey) private var extraPhotos = false
    @AppStorage(EntryPrefs.micKey) private var showsMic = true
    @AppStorage(EntryPrefs.plateFirstKey) private var plateFirst = false
    @AppStorage(EntryPrefs.pinnedUnitsKey) private var pinnedRaw = ""
    @AppStorage(EntryPrefs.barStyleKey) private var barStyleRaw = EntryBarStyle.full.rawValue

    private var pinned: [HouseholdUnit] { HouseholdUnit.pinned(from: pinnedRaw) }

    private func pinnedBinding(_ slot: Int) -> Binding<HouseholdUnit> {
        Binding<HouseholdUnit>(
            get: { pinned[slot] },
            set: { unit in
                var list: [HouseholdUnit] = pinned
                if slot == 0 {
                    list = [unit] + list.filter { $0 != unit }
                } else {
                    list = list.filter { $0 != unit }
                    list = [list.first ?? HouseholdUnit.defaultPinned[0], unit]
                }
                pinnedRaw = HouseholdUnit.storage(list)
            }
        )
    }

    var body: some View {
        Section {
            Toggle(T("p1.set.plateFirst"), isOn: $plateFirst)
            Picker(T("p1.set.bar"), selection: $barStyleRaw) {
                ForEach(EntryBarStyle.allCases) { style in Text(T(style.titleKey)).tag(style.rawValue) }
            }
        } header: {
            Text(T("p1.set.flow"))
        } footer: {
            Text(T("p1.set.flow.d"))
        }
        Section {
            Picker(T("p1.set.unit1"), selection: pinnedBinding(0)) {
                ForEach(HouseholdUnit.allCases) { unit in Text(T(unit.titleKey)).tag(unit) }
            }
            Picker(T("p1.set.unit2"), selection: pinnedBinding(1)) {
                ForEach(HouseholdUnit.allCases) { unit in Text(T(unit.titleKey)).tag(unit) }
            }
        } header: {
            Text(T("p1.set.units"))
        } footer: {
            Text(T("p1.set.units.d"))
        }
        Section {
            Toggle(T("p1.set.mic"), isOn: $showsMic)
        } footer: {
            Text(T("p1.set.mic.d"))
        }
        Section {
            Toggle(T("p1.set.photos"), isOn: $extraPhotos)
        } header: {
            Text(T("p1.set.photos.h"))
        } footer: {
            Text(T("p1.set.photos.d"))
        }
    }
}

/// Nr. 9: schmale Eingabeleiste, nur Symbole (Suchen, Strichcode, Anders eintragen); Namen für VoiceOver.
struct P1CompactEntryBar: View {
    let showsOther: Bool
    let onStart: (QuickAddView.Start) -> Void

    var body: some View {
        HStack(spacing: 10) {
            icon("magnifyingglass", label: T("g25.search"), start: .search)
            icon("barcode.viewfinder", label: T("entry.barcode"), start: .barcode)
            if showsOther { icon("square.and.pencil", label: T("casc3.entry.other"), start: .all) }
            Spacer(minLength: 0)
        }
    }

    private func icon(_ symbol: String, label: String, start: QuickAddView.Start) -> some View {
        Button {
            onStart(start)
        } label: {
            Image(systemName: symbol)
                .font(GPText.section.font)
                .foregroundStyle(.primary)
                .frame(width: 44, height: 44)
                .background(Color.cardBackground, in: Circle())
                .overlay { Circle().strokeBorder(Color.secondary.opacity(0.2), lineWidth: 1) }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
