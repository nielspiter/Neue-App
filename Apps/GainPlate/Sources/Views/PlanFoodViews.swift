import SwiftUI
import SwiftData
import PhotoCore

/// Plan › Mein Essen › „Das esse ich nicht“ (E-12, G-A19): einmal wählen, gilt überall, wo GainPlate etwas vorschlägt
/// (Wochenplan, Auffüll-Idee, Teller aufwerten). Vorher ein Abschnitt im Profil; der Wochenplan verknüpft hierher.
struct FoodExclusionView: View {
    @Environment(\.theme) private var theme
    @AppStorage(FoodExclusion.storageKey) private var exclusionsRaw = ""

    var body: some View {
        List {
            Section {
                PurposeHeader(text: T("plan3.page.exclusions.d"))
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
            }
            Section {
                ForEach(FoodExclusion.allCases) { item in
                    Toggle(item.title, isOn: Binding(
                        get: { FoodExclusion.decode(exclusionsRaw).contains(item) },
                        set: { on in
                            var chosen = FoodExclusion.decode(exclusionsRaw)
                            if on { chosen.insert(item) } else { chosen.remove(item) }
                            exclusionsRaw = FoodExclusion.encode(chosen)
                        }
                    ))
                }
            } footer: {
                Text(T("exclude.footer"))
            }
        }
        .tint(theme.accent)
        .navigationTitle(T("exclude.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Plan › Mein Essen › „Feineinstellungen zum Essen“: Essens-Ideen auf „Heute“ (an, aus) und Plan-Vorlieben
/// (Kochaufwand, Budget, Abwechslung). Die Ideen fehlen im Schutzfall ganz (dort schlägt GainPlate nichts vor).
struct FoodFineTuneView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    /// Ideen auf „Heute“ pausiert (G-19); hier wieder einschalten.
    @AppStorage(TodayIdeas.pausedKey) private var ideasPaused = false
    @State private var showSetup = false

    var body: some View {
        List {
            Section {
                PurposeHeader(text: T("plan3.page.foodFine.d"))
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
            }
            if Protection.allowsFoodSuggestions(plan: planStore.plan) {
                Section {
                    Toggle(T("ideas.profile.toggle"), isOn: Binding(
                        get: { !ideasPaused },
                        set: { ideasPaused = !$0 }
                    ))
                } footer: {
                    Text(T("ideas.profile.footer"))
                }
            }
            Section {
                Button {
                    showSetup = true
                } label: {
                    PurposeRow(title: T("setup.title"), purpose: T("plan3.food.prefs.d"), systemImage: "slider.horizontal.3")
                }
                .buttonStyle(.plain)
            }
        }
        .tint(theme.accent)
        .navigationTitle(T("plan3.foodFine.title"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showSetup) { PlanSetupSheet() }
    }
}

// Plan › Mein Essen › „Eigene Lebensmittel und Gerichte“ (`PL-EIG`) steht seit F8 in `OwnFoodsScreen.swift`:
// dort wird gepflegt, beim Eintragen (`EI#Meine`) nur ausgewählt.
