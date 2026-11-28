import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis "Fangkarte": Art, digitales Messbrett mit Schonmaß, Einordnung, Regeln (ohne Gewähr),
/// Umgang mit dem Fisch und unten der Eintrag ins Fangbuch (Gewässer, Köder, zurückgesetzt oder entnommen).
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

    @State private var measuredOn = false
    @State private var measuredLength: Double = 0
    @State private var water = ""
    @State private var bait: Bait = .other
    @State private var released = false
    @State private var releaseTouched = false
    @State private var saved = false
    @State private var newRecord = false
    @State private var prepared = false
    /// Vom Nutzer berichtigte Art (`nil` = KI-Vorschlag).
    @State private var speciesOverride: String?
    @State private var editingSpecies = false
    @State private var speciesDraft = ""

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }

    private var length: Double { measuredOn ? measuredLength : analysis.lengthCm }
    private var range: ClosedRange<Double>? { measuredOn ? nil : analysis.lengthLowCm...analysis.lengthHighCm }
    private var speciesName: String { speciesOverride ?? analysis.species.commonName }
    /// Nach einer Berichtigung der Art gelten die Regeln der KI nicht mehr: dann "kein Schonmaß bekannt".
    private var rules: CatchRules { speciesOverride == nil ? analysis.rules : CatchRules.unknown(region: analysis.rules.region) }
    private var verdict: Verdict { Verdict.evaluate(length: length, range: range, rules: rules) }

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
        .alert(T("result.species.edit"), isPresented: $editingSpecies) {
            TextField(T("result.species.placeholder"), text: $speciesDraft)
            Button(T("common.save")) { setSpecies(speciesDraft) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("result.species.edit.d"))
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                boardCard
                VerdictBanner(verdict: verdict)
                    .animation(.easeInOut, value: verdict)
                rulesCard
                if !analysis.handling.isEmpty { handlingCard }
                if !analysis.features.isEmpty || !analysis.species.alternatives.isEmpty { featuresCard }
                logCard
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
                .frame(height: 210)
                .frame(maxWidth: .infinity)
                .clipped()
                .accessibilityHidden(true)
            LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 4) {
                Text(T("confidence.\(analysis.species.confidence)"))
                    .font(theme.font(.caption, weight: .semibold))
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(.ultraThinMaterial, in: Capsule())
                Button {
                    speciesDraft = speciesName
                    editingSpecies = true
                } label: {
                    HStack(spacing: 8) {
                        Text(speciesName).font(theme.heading(.largeTitle)).multilineTextAlignment(.leading)
                        Image(systemName: "pencil").font(.footnote)
                    }
                }
                .foregroundStyle(.white)
                .accessibilityHint(T("result.species.edit"))
                if speciesOverride == nil, !analysis.species.latinName.isEmpty {
                    Text(analysis.species.latinName).font(theme.font(.subheadline)).italic().opacity(0.85)
                }
            }
            .foregroundStyle(.white)
            .padding(16)
        }
        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .accessibilityElement(children: .combine)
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
                        Text(CatchInsights.cm(length))
                            .font(.system(size: 40, weight: .bold, design: theme.fontDesign))
                            .monospacedDigit()
                            .contentTransition(.numericText())
                    }
                    Spacer()
                    if let weight = CatchInsights.weight(analysis.weightG) {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(T("result.weight")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                            Text(T("result.weight.value", weight)).font(theme.font(.title3, weight: .semibold))
                        }
                    }
                }
                MeasureBoard(length: length, range: range, minSize: rules.minSizeCm)
                if !measuredOn {
                    Text(T("result.range", CatchInsights.cm(analysis.lengthLowCm), CatchInsights.cm(analysis.lengthHighCm)))
                        .font(theme.font(.footnote, weight: .semibold))
                    if !analysis.sizeBasis.isEmpty {
                        Text(analysis.sizeBasis).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                }
                Divider()
                Toggle(isOn: $measuredOn.animation()) {
                    Label(T("result.measure.toggle"), systemImage: "ruler.fill")
                        .font(theme.font(.subheadline, weight: .semibold))
                }
                .tint(theme.accent)
                if measuredOn {
                    Stepper(value: $measuredLength, in: 1...250, step: 0.5) {
                        Text(T("result.measure.value", CatchInsights.cm(measuredLength)))
                            .font(theme.font(.body, weight: .semibold))
                            .monospacedDigit()
                    }
                    Text(T("result.measure.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: Regeln

    private var rulesCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                if speciesOverride != nil {
                    Label(T("result.species.changed"), systemImage: "arrow.triangle.2.circlepath")
                        .font(theme.font(.footnote, weight: .semibold))
                        .foregroundStyle(.orange)
                }
                HStack {
                    Text(T("result.rules")).font(theme.heading(.headline))
                    Spacer()
                    if !analysis.rules.region.isEmpty {
                        InfoPill(analysis.rules.region, systemImage: "mappin", tint: .secondary)
                    }
                }
                KeyValueRow(T("result.rules.min"),
                            value: rules.minSizeCm > 0 ? CatchInsights.cm(rules.minSizeCm) : T("result.rules.none"),
                            systemImage: "ruler")
                KeyValueRow(T("result.rules.season"),
                            value: rules.closedSeason.isEmpty ? T("result.rules.none") : rules.closedSeason,
                            systemImage: "calendar")
                if rules.protected {
                    KeyValueRow(T("result.rules.protected"), value: T("common.yes"), systemImage: "nosign")
                }
                if !rules.note.isEmpty {
                    Text(rules.note).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                Text(T("result.rules.source", Date.now.formatted(date: .abbreviated, time: .omitted)))
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
                Label(T("result.rules.check"), systemImage: "exclamationmark.triangle.fill")
                    .font(theme.font(.footnote, weight: .semibold))
                    .foregroundStyle(.orange)
            }
        }
    }

    private var handlingCard: some View {
        Card {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: verdict.suggestsRelease ? "arrow.uturn.backward.circle.fill" : "hand.raised.fill")
                    .font(.title3)
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 38, height: 38)
                    .background(theme.gradient, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("result.handling")).font(theme.font(.headline, weight: .semibold))
                    Text(analysis.handling).font(theme.font(.subheadline))
                }
            }
        }
    }

    private var featuresCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("result.features")).font(theme.heading(.headline))
                if !analysis.features.isEmpty {
                    FlowLayout(spacing: 6) { ForEach(analysis.features, id: \.self) { Chip($0, systemImage: "eye") } }
                }
                if !analysis.species.alternatives.isEmpty {
                    Text(T("result.alternatives.title")).font(theme.font(.footnote, weight: .semibold)).foregroundStyle(.secondary)
                    FlowLayout(spacing: 6) {
                        ForEach(analysis.species.alternatives, id: \.self) { name in
                            Button { setSpecies(name) } label: {
                                Label(name, systemImage: speciesOverride == name ? "checkmark.circle.fill" : "arrow.triangle.swap")
                                    .font(theme.font(.footnote, weight: .semibold))
                            }
                            .buttonStyle(.bordered)
                            .disabled(saved)
                        }
                        if speciesOverride != nil {
                            Button { setSpecies(analysis.species.commonName) } label: {
                                Text(T("result.species.reset")).font(theme.font(.footnote))
                            }
                            .buttonStyle(.borderless)
                            .disabled(saved)
                        }
                    }
                }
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
                    BaitPicker(selection: $bait, baits: profile.orderedBaits)
                        .disabled(saved)
                }
                Picker(T("result.log.fate"), selection: Binding(get: { released }, set: { released = $0; releaseTouched = true })) {
                    Text(T("result.log.released")).tag(true)
                    Text(T("result.log.kept")).tag(false)
                }
                .pickerStyle(.segmented)
                .disabled(saved)
                if !released && verdict.suggestsRelease {
                    Label(T("result.log.keepWarning"), systemImage: "exclamationmark.octagon.fill")
                        .font(theme.font(.footnote, weight: .semibold))
                        .foregroundStyle(.red)
                }
            }
        }
        .onChange(of: verdict) { _, new in
            if !releaseTouched { released = new.suggestsRelease }
        }
    }

    private var extras: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !analysis.funFact.isEmpty {
                Label(analysis.funFact, systemImage: "sparkles").font(theme.font(.footnote))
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
                Button(T("result.done")) { onDone(true) }
                    .buttonStyle(.primary)
            } else {
                Button(action: save) { Label(T("result.save"), systemImage: "book.closed.fill") }
                    .buttonStyle(.primary)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(.bar)
    }

    // MARK: Aktionen

    private func prepare() {
        guard !prepared else { return }
        prepared = true
        measuredLength = max((analysis.lengthCm * 2).rounded() / 2, 1)
        water = defaultWater
        bait = Bait(rawValue: defaultBait) ?? profile.orderedBaits.first ?? .other
        released = verdict.suggestsRelease
    }

    private func save() {
        guard !saved, analysis.isUsable else { return }
        let existing = (try? context.fetch(FetchDescriptor<Catch>())) ?? []
        var stored = analysis
        if let speciesOverride {
            stored.species = SpeciesInfo(commonName: speciesOverride, latinName: "", family: "", confidence: "medium", alternatives: [])
            stored.rules = rules
        }
        let record = CatchInsights.isNewRecord(species: speciesName, lengthCm: length, among: existing)
        let item = Catch(analysis: stored, lengthCm: length, measured: measuredOn, bait: bait, water: water,
                         released: released, photo: ImagePrep.thumbnailJPEG(image))
        context.insert(item)
        try? context.save()
        let trimmed = water.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { defaultWater = trimmed }
        defaultBait = bait.rawValue
        Haptics.success()
        withAnimation(.spring) {
            saved = true
            newRecord = record
        }
        core.notePositiveMoment()
        Achievements.evaluate(context: context, badges: badges, newRecord: record)
    }
}

extension CatchResultView {
    fileprivate func setSpecies(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !saved, !trimmed.isEmpty else { return }
        Haptics.tick()
        withAnimation {
            speciesOverride = trimmed.caseInsensitiveCompare(analysis.species.commonName) == .orderedSame ? nil : trimmed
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
