import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Fang ohne Foto-Bestimmung und ohne Netz eintragen (am Wasser ohne Empfang oder nachträglich).
/// Die Regel-Tabelle liegt auf dem iPhone, deshalb gibt es die Ampel auch hier. Gratis, ohne Abo.
/// Nichts wird erfunden: Die Art muss gewählt sein, die Länge zählt nur, wenn sie eingetragen ist.
struct ManualEntryView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Query private var catches: [Catch]
    @AppStorage(WaterView.waterKey) private var defaultWater = ""
    @AppStorage(Bait.storageKey) private var defaultBait = Bait.other.rawValue

    @State private var species: FishSpecies?
    @State private var region: FishingRegion = .other
    @State private var hasLength = false
    @State private var length: Double = 0
    @State private var bait: Bait = .other
    @State private var water = ""
    @State private var released = true
    @State private var date = Date.now
    @State private var pickingSpecies = false
    @State private var prepared = false
    @State private var rig = ""
    @State private var note = ""
    @State private var pickedPhoto: PhotosPickerItem?
    @State private var photo: Data?
    @State private var photoFailed = false
    @State private var saveFailed = false
    @AppStorage(ClubRules.storageKey) private var clubRaw = ""

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }
    /// Eingetragene Länge, 0 = nicht gemessen.
    private var measuredLength: Double { hasLength ? length : 0 }

    private func outcome(for species: FishSpecies) -> RuleOutcome {
        RuleCheck.evaluate(species: species, region: region, date: date,
                           length: measuredLength > 0 ? .measured(measuredLength) : .unknown,
                           water: water, club: clubRaw.isEmpty ? nil : ClubRules.rule(for: species))
    }

    var body: some View {
        let current = species.map { outcome(for: $0) }
        return NavigationStack {
            Form {
                Section {
                    if let current {
                        VerdictBanner(verdict: current.verdict, areaNote: current.areaNote, unproven: current.unproven)
                            .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                            .listRowBackground(Color.clear)
                    } else {
                        Text(T("manual.pickSpecies"))
                            .font(FangStyle.text(.body, bold: true))
                            .foregroundStyle(FangStyle.ink)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
                }
                speciesSection
                lengthSection
                entrySection
                Section {
                    Picker(T("profile.region"), selection: $region) {
                        ForEach(FishingRegion.allCases) { Text($0.title).tag($0) }
                    }
                    if let species { RulesSummary(species: species, region: region, water: water) }
                } header: {
                    Text(T("result.rules"))
                } footer: {
                    Text(T("manual.footer"))
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollContentBackground(.hidden)
            .fangBackground()
            .navigationTitle(T("manual.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save).disabled(species == nil)
                }
            }
            .sheet(isPresented: $pickingSpecies) {
                SpeciesPicker(selection: Binding(get: { species ?? .other }, set: { species = $0 }))
            }
            .alert(T("save.failed.title"), isPresented: $saveFailed) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("save.failed.body"))
            }
            .alert(T("save.failed.title"), isPresented: $photoFailed) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("manual.photo.failed"))
            }
            .onAppear(perform: prepare)
            .onChange(of: current?.verdict) { _, new in
                if let new { released = !new.isGreen }
            }
            .onChange(of: pickedPhoto) { _, item in load(item) }
        }
    }

    private var speciesSection: some View {
        Section {
            if !profile.targets.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(profile.targets) { target in
                            Button { species = target } label: {
                                Text(target.title)
                                    .font(FangStyle.text(.subheadline, bold: target == species))
                                    .foregroundStyle(target == species ? FangStyle.onChartreuse : FangStyle.ink)
                                    .padding(.horizontal, 14)
                                    .frame(minHeight: 44)
                                    .background(Capsule().fill(target == species ? FangStyle.chartreuse : FangStyle.shade))
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(target == species ? .isSelected : [])
                        }
                    }
                }
            }
            Button { pickingSpecies = true } label: {
                HStack {
                    Text(species?.title ?? T("result.species.edit")).foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                }
            }
        } header: {
            Text(T("detail.species"))
        }
    }

    private var lengthSection: some View {
        Section {
            Toggle(T("result.measure.toggle"), isOn: $hasLength.animation())
                .tint(FangStyle.chartreuse)
            if hasLength { LengthEntry(value: $length) }
        } footer: {
            Text(hasLength ? T("result.measure.hint") : T("manual.length.none"))
        }
    }

    private var entrySection: some View {
        Section {
            BaitPicker(selection: $bait, baits: profile.orderedBaits)
            TextField(T("log.rig.placeholder"), text: $rig)
            TextField(T("result.log.water.placeholder"), text: $water)
                .textInputAutocapitalization(.words)
            TextField(T("catch.note"), text: $note, axis: .vertical)
            Picker(T("result.log.fate"), selection: $released) {
                Text(T("result.log.released")).tag(true)
                Text(T("result.log.kept")).tag(false)
            }
            .pickerStyle(.segmented)
            DatePicker(T("detail.date"), selection: $date, in: ...Date.now)
            PhotosPicker(selection: $pickedPhoto, matching: .images) {
                HStack(spacing: 12) {
                    Label(T("manual.photo"), systemImage: "photo")
                    Spacer(minLength: 0)
                    if let image = photo.flatMap(UIImage.init(data:)) {
                        Image(uiImage: image).resizable().scaledToFill()
                            .frame(width: 44, height: 44)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .accessibilityHidden(true)
                    }
                }
            }
        } header: {
            Text(T("result.step.log"))
        } footer: {
            Text(T("manual.photo.hint"))
        }
    }

    private func prepare() {
        guard !prepared else { return }
        prepared = true
        region = profile.region
        water = defaultWater
        bait = Bait(rawValue: defaultBait) ?? profile.orderedBaits.first ?? .other
        if ScreenshotSupport.shotOpen == "manual" {
            species = .pike
            hasLength = true
            length = 63.5
        }
    }

    /// Bild aus der Mediathek: wird verkleinert und ohne Kameradaten gespeichert, geht nirgendwohin.
    private func load(_ item: PhotosPickerItem?) {
        guard let item else { return }
        Task { @MainActor in
            guard let data = try? await item.loadTransferable(type: Data.self), let stored = Self.storedPhoto(from: data) else {
                photoFailed = true
                return
            }
            photo = stored
        }
    }

    /// Verkleinertes Bild ohne Kameradaten; keine lesbare Bilddatei ergibt `nil` (getestet).
    static func storedPhoto(from data: Data) -> Data? {
        UIImage(data: data).flatMap { ImagePrep.thumbnailJPEG($0) }
    }

    private func save() {
        guard let species else { return }
        let length = measuredLength
        let record = length > 0 && CatchInsights.isNewRecord(species: species.title, lengthCm: length, among: catches)
        let item = Self.makeCatch(species: species, region: region, lengthCm: length, bait: bait, rig: rig, water: water, note: note,
                                  released: released, photo: photo, date: date)
        do {
            try CatchStore.add(item, to: context)
        } catch {
            saveFailed = true
            return
        }
        Task { @MainActor in
            await CatchWeather.attach(to: item, in: context)
            try? context.save()
        }
        let trimmed = water.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { defaultWater = trimmed }
        defaultBait = bait.rawValue
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, newRecord: record)
        dismiss()
    }

    /// Eintrag ohne KI. Ohne Länge (0) gilt sie als unbekannt und nie als gemessen (getestet).
    static func makeCatch(species: FishSpecies, region: FishingRegion, lengthCm: Double, bait: Bait, rig: String, water: String,
                          note: String, released: Bool, photo: Data?, date: Date) -> Catch {
        let item = Catch(analysis: .manual(species: species, name: species.title, lengthCm: lengthCm), region: region,
                         lengthCm: lengthCm, measured: lengthCm > 0, bait: bait, water: water, released: released, photo: photo,
                         date: date)
        item.rig = rig.trimmingCharacters(in: .whitespacesAndNewlines)
        item.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        return item
    }
}
