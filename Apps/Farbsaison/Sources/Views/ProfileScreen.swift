import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Farbtyp selbst wählen, eigene Angaben ändern, dazu die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @State private var hints = SelfHints(answers: OnboardingStore.load())

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    if let reading = readings.first {
                        Picker(T("profile.type"), selection: typeBinding(reading)) {
                            ForEach(SeasonType.allCases) { Text($0.title).tag($0) }
                        }
                        if readings.contains(where: { $0.photo != nil }) {
                            Button(T("profile.drape.delete"), role: .destructive) {
                                readings.forEach { $0.photo = nil }
                                try? context.save()
                            }
                        }
                    } else {
                        Text(T("profile.type.none")).foregroundStyle(.secondary)
                    }
                } header: {
                    Text(T("profile.section.type"))
                } footer: {
                    Text(T("profile.type.footer"))
                }
                Section {
                    Picker(T("q.hair.title"), selection: $hints.hair) {
                        Text(T("profile.unset")).tag(HairHint?.none)
                        ForEach(HairHint.allCases) { Text($0.title).tag(HairHint?.some($0)) }
                    }
                    Picker(T("q.eyes.title"), selection: $hints.eyes) {
                        Text(T("profile.unset")).tag(EyeHint?.none)
                        ForEach(EyeHint.allCases) { Text($0.title).tag(EyeHint?.some($0)) }
                    }
                    Picker(T("q.veins.title"), selection: $hints.veins) {
                        Text(T("profile.unset")).tag(VeinHint?.none)
                        ForEach(VeinHint.allCases) { Text($0.title).tag(VeinHint?.some($0)) }
                    }
                    Picker(T("q.sun.title"), selection: $hints.sun) {
                        Text(T("profile.unset")).tag(SunHint?.none)
                        ForEach(SunHint.allCases) { Text($0.title).tag(SunHint?.some($0)) }
                    }
                    Picker(T("q.jewelry.title"), selection: $hints.jewelry) {
                        Text(T("profile.unset")).tag(JewelryHint?.none)
                        ForEach(JewelryHint.allCases) { Text($0.title).tag(JewelryHint?.some($0)) }
                    }
                } header: {
                    Text(T("profile.section.hints"))
                } footer: {
                    Text(T("profile.hints.footer"))
                }
            }
            .navigationTitle(T("tab.profile"))
            .onChange(of: hints) { _, new in
                var answers = OnboardingStore.load()
                new.apply(to: &answers)
                OnboardingStore.save(answers)
            }
        }
    }

    private func typeBinding(_ reading: TypeReading) -> Binding<SeasonType> {
        Binding(
            get: { reading.type },
            set: { type in
                reading.chosenRaw = type.rawValue == reading.detectedRaw && !reading.isManual ? "" : type.rawValue
                if reading.isManual { reading.detectedRaw = type.rawValue }
                try? context.save()
            }
        )
    }

    private func deleteAll() {
        try? context.delete(model: TypeReading.self)
        try? context.delete(model: GarmentCheck.self)
        try? context.save()
        badges.reset()
        UserDefaults.standard.removeObject(forKey: Achievements.sharedKey)
        UserDefaults.standard.removeObject(forKey: LookView.seenKey)
    }
}

extension SelfHints {
    /// Zurück in die Antworten schreiben (Änderung im Profil).
    func apply(to answers: inout OnboardingAnswers) {
        answers["hair"] = hair?.rawValue
        answers["eyes"] = eyes?.rawValue
        answers["veins"] = veins?.rawValue
        answers["sun"] = sun?.rawValue
        answers["jewelry"] = jewelry?.rawValue
    }
}
