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
    /// Eingetragene Länge, 0 = nicht gemessen.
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
    private func outcome(for species: FishSpecies) -> RuleOutcome {
        RuleCheck.evaluate(species: species, region: region, date: date,
                           length: length > 0 ? .measured(length) : .unknown,
                           water: water, club: clubRaw.isEmpty ? nil : ClubRules.rule(for: species))
    }

    var body: some View {
        let current = species.map { outcome(for: $0) }
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head(current)
                    VStack(alignment: .leading, spacing: 32) {
                        if let current {
                            VerdictBanner(verdict: current.verdict, areaNote: current.areaNote, unproven: current.unproven)
                        }
                        speciesSection
                        lengthSection
                        entrySection
                        rulesSection
                    }
                    .foregroundStyle(FangStyle.ink)
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.top, 22)
                    .padding(.bottom, 24)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .fangBackground()
            .fangTopBar()
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Button(T("result.save.short"), action: save)
                    .buttonStyle(FangPrimaryButtonStyle())
                    .disabled(species == nil)
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.vertical, 10)
                    .background {
                        FangStyle.paper
                            .overlay(alignment: .top) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
                            .ignoresSafeArea(edges: .bottom)
                    }
            }
            .navigationTitle(T("manual.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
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

    /// Der Fang an der Wasserlinie wächst mit jeder Angabe: Art, Länge, Bild.
    @ViewBuilder private func head(_ current: RuleOutcome?) -> some View {
        if let species {
            CatchHero(image: FangPhoto.image(photo), photoHeight: 200, species: species, name: species.title, length: length,
                      minSize: current?.rule?.minSizeCm ?? 0, number: CatchTable.cmText(lengthCm: length, measured: true),
                      unit: length > 0 ? T("table.cm") : "",
                      details: (current?.rule?.minSizeCm).map { [T("board.min", CatchInsights.cm($0).glued)] } ?? [])
        } else {
            EmptyWater(title: T("manual.empty.title"), message: T("manual.pickSpecies"))
        }
    }

    private var speciesSection: some View {
        FangBlock(title: T("detail.species")) {
            if !profile.targets.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(profile.targets) { target in
                            targetButton(target)
                        }
                    }
                }
            }
            FangLink(title: T("result.species.edit")) { pickingSpecies = true }
        }
    }

    private func targetButton(_ target: FishSpecies) -> some View {
        let chosen = target == species
        return Button {
            Haptics.tick()
            species = target
        } label: {
            Text(target.title)
                .font(FangStyle.text(.body, bold: chosen))
                .foregroundStyle(chosen ? FangStyle.onChartreuse : FangStyle.ink)
                .padding(.horizontal, 16)
                .frame(minHeight: 48)
                .background(Capsule().fill(chosen ? FangStyle.chartreuse : FangStyle.shade))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }

    private var lengthSection: some View {
        FangBlock(title: T("result.length.measured")) {
            LengthEntry(value: $length)
            Text(length > 0 ? T("result.measure.hint") : T("manual.length.none"))
                .font(FangStyle.text(.footnote))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var entrySection: some View {
        FangBlock(title: T("log.entry")) {
            line(T("result.log.water.placeholder"), text: $water)
                .textInputAutocapitalization(.words)
            BaitPicker(selection: $bait, baits: profile.orderedBaits)
            line(T("log.rig.placeholder"), text: $rig)
            line(T("catch.note"), text: $note)
            Picker(T("result.log.fate"), selection: $released) {
                Text(T("result.log.released")).tag(true)
                Text(T("result.log.kept")).tag(false)
            }
            .pickerStyle(.segmented)
            DatePicker(T("detail.date"), selection: $date, in: ...Date.now)
                .font(FangStyle.text(.body))
                .tint(FangStyle.chartreuse)
            PhotosPicker(selection: $pickedPhoto, matching: .images) {
                Text(T("manual.photo"))
                    .font(FangStyle.text(.body, bold: true))
                    .foregroundStyle(FangStyle.chartreuse)
                    .frame(minHeight: 48)
                    .contentShape(Rectangle())
            }
            Text(T("manual.photo.hint"))
                .font(FangStyle.text(.footnote))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var rulesSection: some View {
        FangBlock(title: T("result.rules")) {
            FangStack(spacing: 8) {
                Text(T("profile.region")).font(FangStyle.text(.body)).foregroundStyle(FangStyle.sub)
                Spacer(minLength: 0)
                Picker(T("profile.region"), selection: $region) {
                    ForEach(FishingRegion.allCases) { Text($0.title).tag($0) }
                }
                .labelsHidden()
                .tint(FangStyle.chartreuse)
            }
            if let species { RulesSummary(species: species, region: region, water: water) }
            Text(T("manual.footer"))
                .font(FangStyle.text(.footnote))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Eingabezeile mit Haarlinie, wie im Fang-Detail.
    private func line(_ title: String, text: Binding<String>) -> some View {
        TextField(title, text: text, axis: .vertical)
            .font(FangStyle.text(.body))
            .padding(.vertical, 8)
            .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
    }

    private func prepare() {
        guard !prepared else { return }
        prepared = true
        region = profile.region
        water = defaultWater
        bait = Bait(rawValue: defaultBait) ?? profile.orderedBaits.first ?? .other
        if ScreenshotSupport.shotOpen == "manual" {
            species = .pike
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
