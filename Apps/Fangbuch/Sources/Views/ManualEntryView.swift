import SwiftUI
import SwiftData
import PhotoCore

/// Fang ohne Foto und ohne Netz eintragen (z. B. am Wasser ohne Empfang oder nachträglich).
/// Ohne Auswertung gibt es kein Schonmaß; die App sagt das ehrlich.
struct ManualEntryView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Query private var catches: [Catch]
    @AppStorage(WaterView.waterKey) private var defaultWater = ""
    @AppStorage(Bait.storageKey) private var defaultBait = Bait.other.rawValue

    @State private var species = ""
    @State private var length: Double = 30
    @State private var bait: Bait = .other
    @State private var water = ""
    @State private var released = true
    @State private var date = Date.now

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }
    /// Schon gefangene Arten als schnelle Auswahl.
    private var knownSpecies: [String] { CatchInsights.records(catches).map(\.name) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("result.species.placeholder"), text: $species)
                        .textInputAutocapitalization(.words)
                    if !knownSpecies.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(knownSpecies, id: \.self) { name in
                                    Button(name) { species = name }
                                        .buttonStyle(.bordered)
                                        .font(theme.font(.footnote))
                                }
                            }
                        }
                    }
                } header: {
                    Text(T("detail.species"))
                }
                Section {
                    Stepper(value: $length, in: 1...250, step: 0.5) {
                        Text(T("result.measure.value", CatchInsights.cm(length))).monospacedDigit()
                    }
                    BaitPicker(selection: $bait, baits: profile.orderedBaits)
                    TextField(T("result.log.water.placeholder"), text: $water)
                        .textInputAutocapitalization(.words)
                    Picker(T("result.log.fate"), selection: $released) {
                        Text(T("result.log.released")).tag(true)
                        Text(T("result.log.kept")).tag(false)
                    }
                    .pickerStyle(.segmented)
                    DatePicker(T("detail.date"), selection: $date, in: ...Date.now)
                } footer: {
                    Text(T("manual.footer"))
                }
            }
            .navigationTitle(T("manual.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save)
                        .disabled(species.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                water = defaultWater
                bait = Bait(rawValue: defaultBait) ?? profile.orderedBaits.first ?? .other
            }
        }
    }

    private func save() {
        let name = species.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        let record = CatchInsights.isNewRecord(species: name, lengthCm: length, among: catches)
        let item = Catch(analysis: .manual(species: name, lengthCm: length), lengthCm: length, measured: true,
                         bait: bait, water: water, released: released, photo: nil, date: date)
        context.insert(item)
        try? context.save()
        let trimmed = water.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { defaultWater = trimmed }
        defaultBait = bait.rawValue
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, newRecord: record)
        dismiss()
    }
}

extension CatchAnalysis {
    /// Eintrag ohne Foto: keine KI-Auswertung, daher auch kein Schonmaß.
    static func manual(species: String, lengthCm: Double) -> CatchAnalysis {
        CatchAnalysis(
            isFish: true,
            species: SpeciesInfo(commonName: species, latinName: "", family: "", confidence: "medium", alternatives: []),
            features: [], lengthCm: lengthCm, lengthLowCm: lengthCm, lengthHighCm: lengthCm, weightG: 0,
            sizeBasis: "", rules: CatchRules.unknown(region: ""), handling: "", funFact: "", tip: ""
        )
    }
}
