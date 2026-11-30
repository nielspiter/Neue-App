import SwiftUI
import SwiftData
import PhotoCore

/// Fang ohne Foto und ohne Netz eintragen (am Wasser ohne Empfang oder nachträglich).
/// Die Regel-Tabelle liegt auf dem iPhone, deshalb gibt es die Ampel auch hier. Gratis, ohne Abo.
struct ManualEntryView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Query private var catches: [Catch]
    @AppStorage(WaterView.waterKey) private var defaultWater = ""
    @AppStorage(Bait.storageKey) private var defaultBait = Bait.other.rawValue

    @State private var species: FishSpecies = .pike
    @State private var length: Double = 30
    @State private var bait: Bait = .other
    @State private var water = ""
    @State private var released = true
    @State private var date = Date.now
    @State private var pickingSpecies = false
    @State private var prepared = false
    @State private var rig = ""
    @AppStorage(ClubRules.storageKey) private var clubRaw = ""

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }
    private var outcome: RuleOutcome {
        RuleCheck.evaluate(species: species, region: profile.region, date: date, length: .measured(length),
                           club: clubRaw.isEmpty ? nil : ClubRules.rule(for: species))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VerdictBanner(verdict: outcome.verdict, areaNote: outcome.areaNote)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
                Section {
                    if !profile.targets.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(profile.targets) { target in
                                    Button(target.title) { species = target }
                                        .buttonStyle(.bordered)
                                        .tint(target == species ? theme.accent : .secondary)
                                        .font(theme.font(.footnote))
                                }
                            }
                        }
                    }
                    Button { pickingSpecies = true } label: {
                        HStack {
                            Text(species.title).foregroundStyle(.primary)
                            Spacer()
                            Text(T("result.species.edit")).font(theme.font(.caption)).foregroundStyle(.secondary)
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
                    TextField(T("log.rig.placeholder"), text: $rig)
                    TextField(T("result.log.water.placeholder"), text: $water)
                        .textInputAutocapitalization(.words)
                    Picker(T("result.log.fate"), selection: $released) {
                        Text(T("result.log.released")).tag(true)
                        Text(T("result.log.kept")).tag(false)
                    }
                    .pickerStyle(.segmented)
                    DatePicker(T("detail.date"), selection: $date, in: ...Date.now)
                }
                Section {
                    RulesSummary(species: species, region: profile.region)
                } footer: {
                    Text(T("manual.footer"))
                }
            }
            .navigationTitle(T("manual.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save"), action: save) }
            }
            .sheet(isPresented: $pickingSpecies) { SpeciesPicker(selection: $species) }
            .onAppear {
                guard !prepared else { return }
                prepared = true
                water = defaultWater
                bait = Bait(rawValue: defaultBait) ?? profile.orderedBaits.first ?? .other
                species = profile.targets.first ?? .pike
            }
            .onChange(of: outcome.verdict) { _, new in released = !new.isGreen }
        }
    }

    private func save() {
        let record = CatchInsights.isNewRecord(species: species.title, lengthCm: length, among: catches)
        let item = Catch(analysis: .manual(species: species, name: species.title, lengthCm: length), region: profile.region,
                         lengthCm: length, measured: true, bait: bait, water: water, released: released, photo: nil, date: date)
        item.rig = rig.trimmingCharacters(in: .whitespacesAndNewlines)
        context.insert(item)
        try? context.save()
        Task { @MainActor in
            await CatchWeather.attach(to: item)
            try? context.save()
        }
        let trimmed = water.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { defaultWater = trimmed }
        defaultBait = bait.rawValue
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, newRecord: record)
        dismiss()
    }
}
