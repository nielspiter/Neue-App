import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis "Fangkarte": oben eine klare Ampel-Zeile, darunter Art (mit Verwechslungsarten), digitales Messbrett,
/// Regel aus der geprüften Tabelle mit Quelle und Stand, und unten der Eintrag ins Fangbuch.
/// Die Einordnung rechnet das Gerät aus Tabelle, Datum und Länge. Die KI liefert nur Art und Länge.
struct CatchResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @AppStorage(WaterView.waterKey) private var defaultWater = ""
    @AppStorage(Bait.storageKey) private var defaultBait = Bait.other.rawValue

    let image: UIImage
    let analysis: CatchAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; `true`, wenn der Fang gespeichert wurde.
    let onDone: (Bool) -> Void

    @AppStorage(ClubRules.storageKey) private var clubRaw = ""
    @State private var measuredOn = false
    @State private var measuredLength: Double = 30
    @State private var water = ""
    @State private var bait: Bait = .other
    @State private var released = false
    @State private var releaseTouched = false
    @State private var saved = false
    @State private var newRecord = false
    @State private var prepared = false
    /// Vom Nutzer bestätigte oder berichtigte Art (`nil` = Vorschlag der KI).
    @State private var chosenSpecies: FishSpecies?
    @State private var region: FishingRegion = .other
    @State private var pickingSpecies = false
    @State private var shareCard: Image?
    private let now = Date.now

    private var species: FishSpecies { chosenSpecies ?? analysis.fishSpecies }
    private var speciesName: String {
        if let chosenSpecies { return chosenSpecies == analysis.fishSpecies ? analysis.species.commonName : chosenSpecies.title }
        return analysis.species.commonName
    }
    private var lengthInfo: LengthInfo { measuredOn ? .measured(measuredLength) : analysis.lengthInfo }
    private var outcome: RuleOutcome {
        if chosenSpecies != nil {
            return RuleCheck.evaluate(species: species, region: region, date: now, length: lengthInfo, club: club)
        }
        return RuleCheck.evaluate(species: species, confidence: analysis.species.confidence,
                                  alternatives: analysis.alternativeSpecies, region: region, date: now, length: lengthInfo, club: club)
    }
    /// Eigene Vereinsregel; `clubRaw` sorgt dafür, dass die Ansicht nach einer Änderung neu rechnet.
    private var club: ClubRule? {
        clubRaw.isEmpty ? nil : ClubRules.rule(for: species)
    }
    private var verdict: Verdict { outcome.verdict }
    private var table: RegionTable? { RulesTables.table(for: region) }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable {
                    content
                } else {
                    EmptyStateView(systemImage: "fish", title: T("result.none.title"),
                                   message: analysis.tip.isEmpty ? T("result.none.body") : analysis.tip,
                                   actionTitle: T("result.none.retake"), action: onRetake)
                }
            }
            .screenBackground()
            .navigationTitle(T("result.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(saved) }
                }
            }
        }
        .overlay {
            if newRecord { ConfettiView().allowsHitTesting(false) }
        }
        .onAppear(perform: prepare)
        .sheet(isPresented: $pickingSpecies) {
            SpeciesPicker(selection: Binding(get: { species }, set: { setSpecies($0) }))
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Entwurf Fang-B2 (Platz 1): das Urteil ganz oben, dann nummeriert Art, Länge, Eintrag auf einer Seite.
                VerdictBanner(verdict: verdict, areaNote: outcome.areaNote, lookalike: outcome.lookalike)
                    .animation(.easeInOut, value: verdict)
                header
                SectionHeader(T("result.step.species"))
                speciesCard
                SectionHeader(T("result.step.length"))
                boardCard
                measureCard
                SectionHeader(T("result.step.log"))
                logCard
                rulesCard
                extras
                if isDemo { DemoPill() }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { bottomBar }
    }

    // MARK: Kopf

    private var header: some View {
        ZStack(alignment: .bottomLeading) {
            Image(uiImage: image)
                .resizable().scaledToFill()
                .frame(height: 150)
                .frame(maxWidth: .infinity)
                .clipped()
                .accessibilityHidden(true)
            LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 4) {
                Text(chosenSpecies == nil ? T("confidence.\(analysis.species.confidence)") : T("confidence.confirmed"))
                    .font(theme.font(.caption, weight: .semibold))
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(.ultraThinMaterial, in: Capsule())
                Text(speciesName).font(theme.heading(.largeTitle))
                if chosenSpecies == nil, !analysis.species.latinName.isEmpty {
                    Text(analysis.species.latinName).font(theme.font(.subheadline)).italic().opacity(0.85)
                }
            }
            .foregroundStyle(.white)
            .padding(16)
        }
        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    // MARK: Art

    private var speciesCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("result.features")).font(theme.heading(.headline))
                if !analysis.features.isEmpty {
                    FlowLayout(spacing: 6) { ForEach(analysis.features, id: \.self) { Chip($0, systemImage: "eye") } }
                }
                if !analysis.alternatives.isEmpty {
                    Text(T("result.alternatives.title")).font(theme.font(.footnote, weight: .semibold)).foregroundStyle(.secondary)
                    ForEach(analysis.alternatives, id: \.self) { alternative in
                        let alt = FishSpecies(rawValue: alternative.speciesID) ?? .other
                        Button { setSpecies(alt) } label: {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: chosenSpecies == alt ? "checkmark.circle.fill" : "arrow.triangle.swap")
                                    .foregroundStyle(theme.accent)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(alternative.name).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.primary)
                                    if !alternative.difference.isEmpty {
                                        Text(alternative.difference).font(theme.font(.caption)).foregroundStyle(.secondary)
                                    }
                                }
                                Spacer(minLength: 0)
                            }
                        }
                        .buttonStyle(.plain)
                        .disabled(saved || alt == .other)
                    }
                }
                HStack(spacing: 10) {
                    Button { setSpecies(analysis.fishSpecies) } label: {
                        Label(T("result.species.confirm"), systemImage: chosenSpecies == analysis.fishSpecies ? "checkmark.circle.fill" : "checkmark.circle")
                    }
                    .buttonStyle(.bordered)
                    .disabled(saved || analysis.fishSpecies == .other)
                    Button { pickingSpecies = true } label: { Label(T("result.species.edit"), systemImage: "pencil") }
                        .buttonStyle(.bordered)
                        .disabled(saved)
                }
                .font(theme.font(.footnote, weight: .semibold))
            }
        }
    }

    // MARK: Messbrett

    private var boardCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(measuredOn ? T("result.length.measured") : T("result.length.estimated"))
                            .font(theme.font(.caption, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Text(lengthHeadline)
                            .font(.system(size: 32, weight: .bold, design: theme.fontDesign))
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .contentTransition(.numericText())
                    }
                    Spacer()
                    // Schonmaß gut sichtbar neben der Länge, nicht nur am Rand des Maßbands.
                    if let min = outcome.rule?.minSizeCm {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(T("result.rules.min")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                            Text(outcome.rule?.maxSizeCm.map { T("rules.window", min.whole, CatchInsights.cm($0)) } ?? CatchInsights.cm(min))
                                .font(theme.font(.title3, weight: .semibold))
                                .foregroundStyle(.red)
                                .multilineTextAlignment(.trailing)
                        }
                    }
                }
                if let best = lengthInfo.best {
                    MeasureBoard(length: best, range: boardRange, minSize: outcome.rule?.minSizeCm ?? 0)
                } else {
                    Label(T("result.length.noReference"), systemImage: "ruler")
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(.orange)
                }
                if !measuredOn, !analysis.sizeBasis.isEmpty {
                    Text(analysis.sizeBasis).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
            // Platz unter dem Maßband, damit die Schonmaß-Marke nie am Kartenrand klebt.
            .padding(.bottom, 8)
        }
    }

    /// Direkt unter der Ampel: die gemessene Länge eintragen (der eine Schritt zu Grün).
    private var measureCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Toggle(isOn: $measuredOn.animation()) {
                    Label(T("result.measure.toggle"), systemImage: "ruler.fill")
                        .font(theme.font(.subheadline, weight: .semibold))
                }
                .tint(theme.accent)
                .disabled(saved)
                if measuredOn {
                    Stepper(value: $measuredLength, in: 1...250, step: 0.5) {
                        Text(T("result.measure.value", CatchInsights.cm(measuredLength)))
                            .font(theme.font(.title3, weight: .bold))
                            .monospacedDigit()
                    }
                    .disabled(saved)
                    Text(T("result.measure.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var lengthHeadline: String {
        switch lengthInfo {
        case .measured(let value): return CatchInsights.cm(value)
        case .estimated(let low, _, let high):
            return low == high ? CatchInsights.cm(low)
                : T("result.range.short", low.formatted(.number.precision(.fractionLength(0...1))), CatchInsights.cm(high))
        case .unknown: return "–"
        }
    }

    private var boardRange: ClosedRange<Double>? {
        if case .estimated(let low, _, let high) = lengthInfo { return low...high }
        return nil
    }

    // MARK: Regeln aus der Tabelle

    private var rulesCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(T("result.rules")).font(theme.heading(.headline))
                    Spacer()
                    Menu {
                        Picker(T("profile.region"), selection: $region) {
                            ForEach(FishingRegion.allCases) { Text($0.title).tag($0) }
                        }
                    } label: {
                        Label(region.title, systemImage: "mappin").font(theme.font(.caption, weight: .semibold))
                    }
                    .disabled(saved)
                }
                RulesSummary(species: species, region: region)
                Label(T("rules.stricter"), systemImage: "exclamationmark.triangle.fill")
                    .font(theme.font(.footnote, weight: .semibold))
                    .foregroundStyle(.orange)
            }
        }
    }

    // MARK: Eintrag ins Fangbuch

    private var logCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("result.log")).font(theme.heading(.headline))
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("result.log.water")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    TextField(T("result.log.water.placeholder"), text: $water)
                        .textInputAutocapitalization(.words)
                        .padding(10)
                        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .disabled(saved)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("result.log.bait")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    BaitPicker(selection: $bait, baits: AnglerProfile(answers: OnboardingStore.load()).orderedBaits)
                        .disabled(saved)
                }
                Picker(T("result.log.fate"), selection: Binding(get: { released }, set: { released = $0; releaseTouched = true })) {
                    Text(T("result.log.released")).tag(true)
                    Text(T("result.log.kept")).tag(false)
                }
                .pickerStyle(.segmented)
                .disabled(saved)
                if !released && !verdict.isGreen {
                    Label(T("result.log.keepWarning"), systemImage: "exclamationmark.octagon.fill")
                        .font(theme.font(.footnote, weight: .semibold))
                        .foregroundStyle(.red)
                }
            }
        }
        .onChange(of: verdict) { _, new in
            if !releaseTouched { released = !new.isGreen }
        }
    }

    private var extras: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !analysis.handling.isEmpty {
                Label(analysis.handling, systemImage: "hand.raised.fill").font(theme.font(.footnote))
            }
            if !analysis.funFact.isEmpty {
                Label(analysis.funFact, systemImage: "sparkles").font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            if !analysis.tip.isEmpty {
                Label(analysis.tip, systemImage: "lightbulb.fill").font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            MedicalDisclaimer(text: T("result.estimate"))
        }
    }

    private var bottomBar: some View {
        VStack(spacing: 6) {
            if saved {
                Label(newRecord ? T("result.saved.record") : T("result.saved"), systemImage: newRecord ? "trophy.fill" : "checkmark.circle.fill")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(theme.accent)
                Button(action: onRetake) { Label(T("result.next"), systemImage: "camera.fill") }
                    .buttonStyle(.primary)
                HStack(spacing: 10) {
                    if let card = shareCard {
                        ShareLink(item: card, preview: SharePreview(speciesName, image: card)) {
                            Label(T("result.shareCard"), systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(.secondary)
                    }
                    Button(T("result.done")) { onDone(true) }
                        .buttonStyle(.secondary)
                }
            } else {
                Button(action: save) { Label(T("result.save"), systemImage: "book.closed.fill") }
                    .buttonStyle(.primary)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        // Deckend, damit keine Zeile halb hinter dem Knopf verschwindet.
        .background {
            Color(uiColor: .systemGroupedBackground)
                .overlay(alignment: .top) { Divider() }
                .ignoresSafeArea(edges: .bottom)
        }
    }

    // MARK: Fangkarte zum Teilen (Bild mit Foto, Art, Länge und Ampel, ohne Ort)

    @MainActor
    private func renderShareCard(_ item: Catch) -> Image? {
        let renderer = ImageRenderer(content: ShareCardView(photo: image, species: item.displaySpecies,
                                                            length: item.displayLength, verdict: item.verdict,
                                                            date: item.date, theme: theme))
        renderer.scale = 3
        guard let picture = renderer.uiImage else { return nil }
        return Image(uiImage: picture)
    }

    // MARK: Aktionen

    private func prepare() {
        guard !prepared else { return }
        prepared = true
        let profile = AnglerProfile(answers: OnboardingStore.load())
        region = profile.region
        measuredLength = max((max(analysis.lengthCm, 30) * 2).rounded() / 2, 1)
        if analysis.lengthCm > 0 { measuredLength = max((analysis.lengthCm * 2).rounded() / 2, 1) }
        water = defaultWater
        bait = Bait(rawValue: defaultBait) ?? profile.orderedBaits.first ?? .other
        released = !verdict.isGreen
    }

    private func setSpecies(_ new: FishSpecies) {
        guard !saved, new != .other else { return }
        Haptics.tick()
        withAnimation { chosenSpecies = new }
    }

    private func save() {
        guard !saved, analysis.isUsable else { return }
        let existing = (try? context.fetch(FetchDescriptor<Catch>())) ?? []
        let length = measuredOn ? measuredLength : (analysis.hasReference ? analysis.lengthCm : 0)
        let record = length > 0 && measuredOn && chosenSpecies != nil && CatchInsights.isNewRecord(species: speciesName, lengthCm: length, among: existing)
        let item = Catch(analysis: analysis, species: chosenSpecies, name: chosenSpecies == nil ? nil : speciesName,
                         region: region, lengthCm: length, measured: measuredOn, bait: bait, water: water,
                         released: released, photo: ImagePrep.thumbnailJPEG(image), date: now)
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
        withAnimation(.spring) {
            saved = true
            newRecord = record
        }
        shareCard = renderShareCard(item)
        core.notePositiveMoment()
        Achievements.evaluate(context: context, badges: badges, newRecord: record)
    }
}

/// Regel einer Art in einer Region: Schonmaß, Schonzeit, Quelle und Stand, oder ehrlich "nicht geprüft".
struct RulesSummary: View {
    @Environment(\.theme) private var theme
    let species: FishSpecies
    let region: FishingRegion
    @AppStorage(ClubRules.storageKey) private var clubRaw = ""
    @State private var editingClub = false

    private var club: ClubRule? { clubRaw.isEmpty ? nil : ClubRules.rule(for: species) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            tableRules
            if species != .other {
                if let club {
                    KeyValueRow(T("club.title"), value: club.summary, systemImage: "person.3")
                }
                Button { editingClub = true } label: {
                    Label(club == nil ? T("club.add") : T("club.edit"), systemImage: "square.and.pencil")
                        .font(theme.font(.caption, weight: .semibold))
                }
                .sheet(isPresented: $editingClub) { ClubRuleEditor(species: species) }
            }
        }
    }

    @ViewBuilder private var tableRules: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let table = RulesTables.table(for: region) {
                if let rule = table.rule(for: species) {
                    KeyValueRow(T("result.rules.min"), value: minText(rule), systemImage: "ruler")
                    KeyValueRow(T("result.rules.season"), value: seasonText(rule), systemImage: "calendar")
                    ForEach(notes(rule), id: \.self) { key in
                        Text(T(key)).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                } else {
                    Text(T("rules.speciesNotListed")).font(theme.font(.subheadline))
                }
                Link(destination: table.sourceURL) {
                    Label(T("rules.source", table.source, table.version, table.checked, table.reviewBy), systemImage: "doc.text")
                        .font(theme.font(.caption))
                }
            } else {
                Label(T("rules.notVerified", region.phrase), systemImage: "doc.text.magnifyingglass")
                    .font(theme.font(.subheadline))
            }
        }
    }

    private func minText(_ rule: FishRule) -> String {
        guard let min = rule.minSizeCm else { return T("result.rules.none") }
        if let max = rule.maxSizeCm { return T("rules.window", min.whole, CatchInsights.cm(max)) }
        return CatchInsights.cm(min)
    }

    private func seasonText(_ rule: FishRule) -> String {
        guard !rule.seasons.isEmpty else { return T("result.rules.none") }
        return rule.seasons.map(\.text).joined(separator: " · ")
    }

    private func notes(_ rule: FishRule) -> [String] {
        var keys = rule.seasons.compactMap(\.area)
        if let area = rule.minSizeArea { keys.append(area) }
        var seen = Set<String>()
        return keys.filter { seen.insert($0).inserted }
    }
}

/// Eigene Vereins- oder Gewässerregel für eine Art eintragen (bleibt auf dem iPhone).
struct ClubRuleEditor: View {
    @Environment(\.dismiss) private var dismiss
    let species: FishSpecies
    @State private var hasMin = false
    @State private var minSize: Double = 30
    @State private var hasSeason = false
    @State private var from = Date.now
    @State private var to = Date.now
    @State private var loaded = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(T("club.min"), isOn: $hasMin)
                    if hasMin {
                        Stepper(value: $minSize, in: 5...150, step: 1) { Text(CatchInsights.cm(minSize)).monospacedDigit() }
                    }
                }
                Section {
                    Toggle(T("club.season"), isOn: $hasSeason)
                    if hasSeason {
                        DatePicker(T("club.from"), selection: $from, displayedComponents: .date)
                        DatePicker(T("club.to"), selection: $to, displayedComponents: .date)
                    }
                } footer: {
                    Text(T("club.footer"))
                }
                if ClubRules.rule(for: species) != nil {
                    Section {
                        Button(T("club.delete"), role: .destructive) {
                            ClubRules.set(nil, for: species)
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(species.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save")) { save() } }
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let rule = ClubRules.rule(for: species) else { return }
        let calendar = Calendar.current
        let year = calendar.component(.year, from: .now)
        if let min = rule.minSize { hasMin = true; minSize = min }
        if rule.season != nil {
            hasSeason = true
            from = calendar.date(from: DateComponents(year: year, month: rule.fromMonth, day: rule.fromDay)) ?? .now
            to = calendar.date(from: DateComponents(year: year, month: rule.toMonth, day: rule.toDay)) ?? .now
        }
    }

    private func save() {
        let calendar = Calendar.current
        var rule = ClubRule()
        if hasMin { rule.minSizeCm = minSize }
        if hasSeason {
            rule.fromDay = calendar.component(.day, from: from)
            rule.fromMonth = calendar.component(.month, from: from)
            rule.toDay = calendar.component(.day, from: to)
            rule.toMonth = calendar.component(.month, from: to)
        }
        ClubRules.set(rule, for: species)
        dismiss()
    }
}

/// Liste zum Berichtigen der Art.
struct SpeciesPicker: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selection: FishSpecies
    @State private var search = ""

    private var list: [FishSpecies] {
        let all = FishSpecies.selectable
        guard !search.isEmpty else { return all }
        return all.filter { $0.title.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        NavigationStack {
            List(list) { species in
                Button {
                    selection = species
                    dismiss()
                } label: {
                    HStack {
                        Text(species.title).foregroundStyle(.primary)
                        Spacer()
                        if species == selection { Image(systemName: "checkmark") }
                    }
                }
            }
            .searchable(text: $search)
            .navigationTitle(T("result.species.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } } }
        }
    }
}

/// Köder-Auswahl als waagerechte Reihe von Kacheln.
struct BaitPicker: View {
    @Environment(\.theme) private var theme
    @Binding var selection: Bait
    let baits: [Bait]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(baits) { bait in
                    let selected = bait == selection
                    Button {
                        Haptics.tick()
                        selection = bait
                    } label: {
                        VStack(spacing: 5) {
                            Image(systemName: bait.symbol).font(.body)
                            Text(bait.title).font(theme.font(.caption2, weight: .semibold)).lineLimit(1)
                        }
                        .frame(width: 74, height: 56)
                        .foregroundStyle(selected ? theme.onAccent : .primary)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(selected ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.secondary.opacity(0.08)))
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
    }
}

/// Bild der Fangkarte zum Teilen: Foto, Art, Länge, Ampel und Datum. Gewässer und Ort stehen bewusst nicht darauf.
struct ShareCardView: View {
    let photo: UIImage
    let species: String
    let length: String
    let verdict: Verdict
    let date: Date
    let theme: Theme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(uiImage: photo)
                .resizable().scaledToFill()
                .frame(width: 360, height: 270)
                .clipped()
            VStack(alignment: .leading, spacing: 6) {
                Text(species).font(.system(size: 26, weight: .bold, design: theme.fontDesign))
                HStack {
                    Text(length).font(.system(size: 20, weight: .semibold, design: theme.fontDesign)).monospacedDigit()
                    Spacer()
                    Label(verdict.decision, systemImage: verdict.symbol)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(VerdictBanner.tint(verdict, theme: theme))
                }
                Text(date.formatted(date: .long, time: .omitted) + " · " + T("share.footer"))
                    .font(.system(size: 12)).foregroundStyle(.secondary)
            }
            .padding(16)
        }
        .frame(width: 360)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }
}
