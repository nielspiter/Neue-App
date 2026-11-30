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

/// Plan › Mein Essen › „Meine Lebensmittel und Gerichte“: Favoriten, eigene Lebensmittel und eigene Gerichte pflegen
/// (Urteil zur Karte, Punkt 8: Pflege über Plan, Auswahl über Eintragen, dieselben Objekte und Editoren).
/// Ein „+“ öffnet wie im Blatt „Eintragen“ zuerst die Menge; gebucht wird nach derselben Regel (G-24).
struct MyFoodsView: View {
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @State private var toast: String?

    var body: some View {
        VStack(spacing: 0) {
            Text(T("plan3.page.myFoods.d"))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
            LogLibraryTab(date: .now) { meal, _ in book(meal) }
        }
        .overlay(alignment: .bottom) {
            if let toast {
                Text(toast)
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(.regularMaterial, in: Capsule())
                    .padding(.bottom, 16)
                    .transition(.opacity)
            }
        }
        .task(id: toast) {
            guard toast != nil else { return }
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            withAnimation { toast = nil }
        }
        .navigationTitle(T("plan3.page.myFoods"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Gleiche Buchungsregel wie im Blatt „Eintragen“: ein Tipp bucht genau einmal, danach „Rückgängig“.
    private func book(_ meal: Meal) {
        guard BookingGuard.shared.claimTap(meal.bookingTapKey) else { return }
        context.insert(meal)
        try? context.save()
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        MealUndo.shared.registerSaved([meal])
        withAnimation { toast = T("plan3.food.booked", meal.name) }
    }
}
