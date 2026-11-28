import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Region, Gewässer, Angelart, Lieblingsköder und Erfahrung ändern, dazu die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @State private var profile = AnglerProfile(answers: OnboardingStore.load())

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    Picker(T("profile.region"), selection: $profile.region) {
                        ForEach(FishingRegion.allCases) { Text($0.title).tag($0) }
                    }
                    Picker(T("profile.level"), selection: $profile.level) {
                        ForEach(AnglerLevel.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
                    }
                } header: {
                    Text(T("profile.section.angler"))
                } footer: {
                    Text(T("profile.region.footer"))
                }
                Section {
                    ForEach(WaterType.allCases) { water in
                        Toggle(isOn: toggle(water, in: \.waters)) { Label(water.title, systemImage: water.symbol) }
                    }
                } header: {
                    Text(T("profile.section.waters"))
                }
                Section {
                    ForEach(FishingMethod.allCases) { method in
                        Toggle(isOn: toggle(method, in: \.methods)) { Label(method.title, systemImage: method.symbol) }
                    }
                } header: {
                    Text(T("profile.section.methods"))
                }
                Section {
                    ForEach(Bait.allCases.filter { $0 != .other }) { bait in
                        Toggle(isOn: toggle(bait, in: \.baits)) { Label(bait.title, systemImage: bait.symbol) }
                    }
                } header: {
                    Text(T("profile.section.baits"))
                } footer: {
                    Text(T("profile.baits.footer"))
                }
            }
            .navigationTitle(T("tab.profile"))
            .onChange(of: profile) { _, new in
                var answers = OnboardingStore.load()
                new.apply(to: &answers)
                OnboardingStore.save(answers)
            }
        }
    }

    private func toggle<Item: Equatable>(_ item: Item, in path: WritableKeyPath<AnglerProfile, [Item]>) -> Binding<Bool> {
        Binding(
            get: { profile[keyPath: path].contains(item) },
            set: { on in
                if on {
                    if !profile[keyPath: path].contains(item) { profile[keyPath: path].append(item) }
                } else {
                    profile[keyPath: path].removeAll { $0 == item }
                }
            }
        )
    }

    private func deleteAll() {
        try? context.delete(model: Catch.self)
        try? context.save()
        badges.reset()
        UserDefaults.standard.removeObject(forKey: WaterView.waterKey)
        UserDefaults.standard.removeObject(forKey: Bait.storageKey)
    }
}
