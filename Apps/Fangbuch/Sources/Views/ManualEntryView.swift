import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Womit der Eintrag von Hand nach einer gescheiterten Bestimmung beginnt: Foto, Fangzeit und eigene Worte. Eine Art steht nur
/// dabei, wenn der Nutzer sie selbst angetippt hat („Kein Netz“, `BoldOffline`), nie als Vorschlag: Ohne gewählte Art gibt es
/// kein Urteil und kein Speichern. Reine Logik, getestet.
struct ManualStart: Identifiable {
    let id = UUID()
    let photo: Data?
    let stamp: PhotoStamp?
    let date: Date
    /// Standort und Wetter von jetzt passen nur zu einem Foto von eben.
    let isHere: Bool
    /// Aufnahmezeit unbekannt: Die App fragt, bis dahin lässt sich nichts speichern.
    let asksWhen: Bool
    let note: String
    /// Vom Nutzer schon gewählt; `nil` = noch keine.
    let species: FishSpecies?

    init(image: UIImage, note: String, origin: PhotoOrigin, now: Date, shot: ShotClock.Time? = nil, species: FishSpecies? = nil) {
        let known = CatchMoment.known(origin, now: now, shot: shot)
        photo = ImagePrep.thumbnailJPEG(image)
        if case .library(let read) = origin { stamp = read } else { stamp = nil }
        date = known?.date ?? now
        isHere = known?.isHere ?? false
        asksWhen = known == nil
        self.note = note
        self.species = species
    }
}

/// Fang ohne Foto-Bestimmung und ohne Netz eintragen (am Wasser ohne Empfang oder nachträglich).
/// Die Regel-Tabelle liegt auf dem iPhone, deshalb steht das Urteil auch hier. Gratis, ohne Abo.
/// Nichts wird erfunden: Die Art muss gewählt sein, die Länge zählt nur, wenn sie eingetragen ist.
struct ManualEntryView: View {
    /// Nach einer gescheiterten Bestimmung; `nil` = Eintrag ohne Foto.
    private let start: ManualStart?
    private let onSaved: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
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
    @State private var releaseTouched = false
    @State private var date = FangClock.now
    /// Vom Nutzer gesetzt: Dann ändert ein Foto die Zeit nicht mehr.
    @State private var dateTouched = false
    /// Zeit und Ort aus dem gewählten Foto; `nil` = kein Foto.
    @State private var stamp: PhotoStamp?
    @State private var asksWhen = false
    /// Nur ein Fang von eben bekommt Standort und Wetter von jetzt; ein Foto aus der Mediathek erst nach „Gerade eben, hier“.
    @State private var isHere = true
    /// Seit wann das gilt. Wer erst viel später sichert, ist nicht mehr dort.
    @State private var hereSince = FangClock.now
    @State private var pickingSpecies = false
    @State private var editingEntry = false
    @State private var asksDiscard = false
    /// Köder beim Öffnen, um eine eigene Wahl zu erkennen.
    @State private var startBait: Bait = .other
    /// Datum und Foto aufgeklappt, direkt unter ihrer Zeile.
    @State private var showsExtras = false
    @State private var showsRule = false
    @State private var prepared = false
    @State private var rig = ""
    @State private var note = ""
    @State private var pickedPhoto: PhotosPickerItem?
    @State private var photo: Data?
    @State private var photoFailed = false
    /// Das gewählte Bild kommt noch, z. B. aus iCloud: So lange fehlten Foto, Zeit und Ort.
    @State private var photoLoading = false
    @State private var saveFailed = false
    @AppStorage(ClubRules.storageKey) private var clubRaw = ""

    init(start: ManualStart? = nil, onSaved: @escaping () -> Void = {}) {
        self.start = start
        self.onSaved = onSaved
    }

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }
    private var clock: Calendar { WaterTime.calendar(stamp: stamp, date: date, region: region) }
    private var lengthInfo: LengthInfo { length > 0 ? .measured(length) : .unknown }
    /// Foto und Worte aus einer gescheiterten Bestimmung stehen auf der Seite dahinter noch da, sie zählen nicht.
    private var hasInput: Bool {
        let hasPhoto: Bool = pickedPhoto != nil || (photo != nil && start == nil)
        let chose: Bool = dateTouched || releaseTouched || bait != startBait
        let typed: [String] = [rig, note == start?.note ? "" : note, water == defaultWater ? "" : water]
        // Die eben angetippte Art lässt sich auf der Seite dahinter mit einem Tipp wieder wählen.
        let chosen: FishSpecies? = species == start?.species ? nil : species
        return Self.hasInput(species: chosen, lengthCm: length, hasPhoto: hasPhoto, dateTouched: chose, texts: typed)
    }
    private func outcome(for species: FishSpecies) -> RuleOutcome {
        RuleCheck.evaluate(species: species, region: region, date: date, length: lengthInfo,
                           water: water, club: clubRaw.isEmpty ? nil : ClubRules.rule(for: species))
    }

    var body: some View {
        let current = species.map { outcome(for: $0) }
        let clear = current.map { VerdictText.isClear($0, length: lengthInfo) } ?? false
        return VStack(spacing: 0) {
            FangHeader(closing: start == nil ? T("manual.title") : T("manual.fromPhoto")) {
                if hasInput { asksDiscard = true } else { dismiss() }
            }
            FangActionPage {
                page(current, clear: clear)
            } actions: {
                if photoLoading { PhotoLoading().padding(.bottom, 4) }
                Button(T("result.save.short"), action: save)
                    .buttonStyle(FangPrimaryButtonStyle())
                    .disabled(!Self.canSave(species, photoLoading: photoLoading, asksWhen: asksWhen))
            } more: {
                EmptyView()
            }
        }
        .padding(.top, 10)
        .background(FangStyle.paper.ignoresSafeArea())
        // Ein Wisch nach unten (beim Rollen oder am Lineal) wirft nichts Eingetragenes weg, und das Kreuz fragt vorher.
        .guardsInput(hasInput, asking: $asksDiscard) { dismiss() }
        .sheet(isPresented: $pickingSpecies) {
            SpeciesPicker(selection: Binding(get: { species ?? .other }, set: { species = $0 }), targets: profile.targets)
        }
        .sheet(isPresented: $asksWhen) {
            WhenSheet { answer in
                date = answer.date
                dateTouched = true
                isHere = answer.isHere
                hereSince = answer.date
                if answer.isHere, water.isEmpty { water = defaultWater }
            }
        }
        .sheet(isPresented: $editingEntry) { EntrySheet(water: $water, bait: $bait, rig: $rig, note: $note) }
        .sheet(isPresented: $showsRule) {
            if let species { RuleSheet(species: species, region: $region, water: water) }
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
        .onChange(of: clear) { _, new in
            if !releaseTouched { released = !new }
        }
        .onChange(of: pickedPhoto) { _, item in load(item) }
    }

    // MARK: Seite

    private func page(_ current: RuleOutcome?, clear: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let species {
                speciesRow(species).padding(.horizontal, FangStyle.gutter)
                LyingStage(picture: .drawing(.of(species)), value: $length, minSize: current?.rule?.minSizeCm ?? 0)
                    .padding(.top, 8)
            } else {
                HangingFish(picture: .drawing(.of(.other)), info: .unknown, top: 40, height: typeSize.isAccessibilitySize ? 120 : 180)
                Text(T("manual.empty.title"))
                    .font(FangStyle.font(28, .semibold))
                    .foregroundStyle(FangStyle.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.top, HangMath.air)
                    .padding(.bottom, 8)
            }
            LengthEntry(value: $length)
                .padding(.horizontal, FangStyle.gutter)
                .padding(.top, 4)
            Text(length > 0 ? T("measure.tap") : T("manual.length.none"))
                .font(FangStyle.font(length > 0 ? 13 : 15))
                .foregroundStyle(FangStyle.sub)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, FangStyle.gutter)
            VStack(alignment: .leading, spacing: 0) {
                if let current, let species {
                    VerdictBlock(text: VerdictText(outcome: current, species: species, region: region, length: lengthInfo, date: date),
                                 hidesSize: (current.rule?.minSizeCm ?? 0) > 0 && current.rule?.maxSizeCm == nil) {
                        showsRule = true
                    }
                    .padding(.vertical, 10)
                }
                Rectangle().fill(FangStyle.hairline).frame(height: 1)
                rows
                FateSwitch(released: Binding(get: { released }, set: { released = $0; releaseTouched = true }))
                    .padding(.top, 8)
                if !released, species != nil, !clear {
                    Text(T("result.log.keepWarning"))
                        .font(FangStyle.font(15, .semibold))
                        .foregroundStyle(FangStyle.bad)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }
            }
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 8)
        }
    }

    /// Die gewählte Art steht über ihrem Fisch.
    private func speciesRow(_ species: FishSpecies) -> some View {
        Button { pickingSpecies = true } label: {
            FangStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(species.title)
                    .font(FangStyle.font(22, .semibold))
                    .foregroundStyle(FangStyle.ink)
                    .wholeWords(species.title)
                Spacer(minLength: 0)
                FangChange(word: T("result.species.other"))
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("result.species.change"))
    }

    @ViewBuilder private var rows: some View {
        if species == nil {
            Button { pickingSpecies = true } label: {
                FangRow(title: T("detail.species")) {
                    Text(T("manual.pick")).font(FangStyle.font(15, .semibold)).foregroundStyle(FangStyle.chartreuse)
                }
            }
            .buttonStyle(.plain)
        }
        Button { editingEntry = true } label: {
            let place = CatchTable.list(water, bait == .other ? "" : bait.title)
            FangRow(title: place.isEmpty ? T("entry.empty") : place, minHeight: 48) { FangChange(word: T("water.at.change")) }
        }
        .buttonStyle(.plain)
        if start != nil, !isHere, !asksWhen, stamp?.place == nil {
            Text(T("when.placeUnknown"))
                .font(FangStyle.font(13))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 6)
        }
        Button { withAnimation(FangMotion.quick) { showsExtras.toggle() } } label: {
            FangRow(title: CatchTable.whenText(date, calendar: clock), minHeight: 48, ruled: false) {
                HStack(spacing: 6) {
                    FangChange(word: T("manual.more"))
                    FangChevron(symbol: showsExtras ? "chevron.up" : "chevron.down")
                }
            }
        }
        .buttonStyle(.plain)
        if showsExtras { extras.padding(.bottom, 8) }
    }

    private var extras: some View {
        VStack(alignment: .leading, spacing: 12) {
            DatePicker(T("detail.date"), selection: Binding(get: { date }, set: { date = $0; dateTouched = true }), in: ...max(FangClock.now, date))
                .localTime(clock)
                .font(FangStyle.font(17))
                .tint(FangStyle.chartreuse)
            HStack(spacing: 12) {
                if let image = FangPhoto.image(photo) {
                    Color.clear
                        .overlay { Image(uiImage: image).resizable().scaledToFill() }
                        .frame(width: 64, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: FangStyle.cornerSmall, style: .continuous))
                        .accessibilityHidden(true)
                }
                PhotosPicker(selection: $pickedPhoto, matching: .images) {
                    Text(T("manual.photo"))
                        .font(FangStyle.font(15, .semibold))
                        .foregroundStyle(FangStyle.chartreuse)
                        .frame(minHeight: 48)
                        .contentShape(Rectangle())
                }
            }
            // Das Foto aus der Kamera kann schon unterwegs zur Auswertung gewesen sein: Der Satz „bleibt auf deinem iPhone“ gilt nur für ein hier gewähltes.
            Text((start != nil && pickedPhoto == nil ? T("manual.fromPhoto.hint") : T("manual.photo.hint")) + "\n" + T("manual.footer"))
                .font(FangStyle.font(15))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(FangStyle.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func prepare() {
        guard !prepared else { return }
        prepared = true
        region = profile.region
        water = defaultWater
        let usual: Bait = Bait(rawValue: defaultBait) ?? profile.orderedBaits.first ?? .other
        bait = usual
        startBait = usual
        if let start {
            photo = start.photo
            stamp = start.stamp
            date = start.date
            isHere = start.isHere
            hereSince = start.date
            // Das zuletzt benutzte Gewässer passt nur zu einem Fang von eben.
            if !start.isHere { water = "" }
            asksWhen = start.asksWhen
            note = start.note
            species = start.species
            // Mit gewählter Art steht das Urteil im Bild, Datum und Foto bleiben unter „Datum und Foto“.
            showsExtras = start.species == nil
        }
        let shot: String = ScreenshotSupport.shotOpen ?? ""
        if shot == "manual" || shot == "discard" {
            species = .pike
            length = 46
        }
        // Die Frage kommt erst, wenn das Blatt ganz offen ist.
        if shot == "discard" { DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { asksDiscard = true } }
    }

    /// Bild aus der Mediathek: wird verkleinert und ohne Kameradaten gespeichert, geht nirgendwohin.
    private func load(_ item: PhotosPickerItem?) {
        guard let item else { return }
        photoLoading = true
        Task { @MainActor in
            let data = try? await item.loadTransferable(type: Data.self)
            // Inzwischen ein anderes Bild gewählt: Nur das letzte zählt.
            guard item == pickedPhoto else { return }
            photoLoading = false
            guard let data, let stored = Self.storedPhoto(from: data) else {
                photoFailed = true
                // Sonst ließe sich dasselbe Bild nicht noch einmal wählen.
                pickedPhoto = nil
                return
            }
            photo = stored
            let read = PhotoStamp.read(from: data)
            stamp = read
            isHere = false
            if dateTouched { return }
            if let taken = read.date { date = taken } else { asksWhen = true }
        }
    }

    /// Verkleinertes Bild ohne Kameradaten; keine lesbare Bilddatei ergibt `nil` (getestet).
    static func storedPhoto(from data: Data) -> Data? {
        UIImage(data: data).flatMap { ImagePrep.thumbnailJPEG($0) }
    }

    /// Erst mit Art, fertig geladenem Bild und bekannter Fangzeit (reine Logik, getestet).
    static func canSave(_ species: FishSpecies?, photoLoading: Bool, asksWhen: Bool) -> Bool {
        species != nil && !photoLoading && !asksWhen
    }

    /// Steht schon etwas da, das beim Schließen verloren ginge? Vorbelegte Angaben zählen nicht (reine Logik, getestet).
    static func hasInput(species: FishSpecies?, lengthCm: Double, hasPhoto: Bool, dateTouched: Bool, texts: [String]) -> Bool {
        if species != nil || lengthCm > 0 || hasPhoto || dateTouched { return true }
        return texts.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    private func save() {
        guard let species, Self.canSave(species, photoLoading: photoLoading, asksWhen: asksWhen) else { return }
        let record = length > 0 && CatchInsights.isNewRecord(species: species.title, lengthCm: length, among: catches)
        let item = Self.makeCatch(species: species, region: region, lengthCm: length, bait: bait, rig: rig, water: water, note: note,
                                  released: released, photo: photo, date: date)
        if let stamp { item.store(photoPlace: CatchMoment.place(from: stamp, for: date), zone: stamp.zone) }
        do {
            try CatchStore.add(item, to: context)
        } catch {
            saveFailed = true
            return
        }
        if isHere, CatchMoment.isNow(hereSince, FangClock.now) {
            Task { @MainActor in
                await CatchWeather.attach(to: item, in: context)
                CatchStore.keepChanges(in: context)
            }
        }
        let trimmed = water.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty, isHere { defaultWater = trimmed }
        defaultBait = bait.rawValue
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, newRecord: record)
        onSaved()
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
