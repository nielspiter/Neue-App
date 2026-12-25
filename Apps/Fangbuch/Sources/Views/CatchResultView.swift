import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis „Fangkarte“: der Fang an der Wasserlinie (Foto, Maßband mit Schonmaß, Fisch in seiner Länge), darunter einmal das Urteil,
/// dann Art, Regel mit Quelle und der Eintrag. Unten ein voller Knopf und ein leiser. Nach dem Speichern gehört der ganze
/// Bildschirm dem Fang (`SavedMoment`).
/// Die Einordnung rechnet das Gerät aus Tabelle, Datum und Länge. Die KI liefert nur Art und Länge.
struct CatchResultView: View {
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
    /// Eigene Messung: beginnt leer, die Schätzung steht nur daneben.
    @State private var measure = MeasureDraft()
    @State private var water = ""
    @State private var bait: Bait = .other
    @State private var released = false
    @State private var releaseTouched = false
    @State private var saved = false
    @State private var saveFailed = false
    @State private var note = ""
    @State private var rig = ""
    @State private var newRecord = false
    /// Bisheriger Rekord dieser Art, vor dem Speichern gemerkt.
    @State private var previous: SpeciesRecord?
    @State private var prepared = false
    /// Vom Nutzer bestätigte oder berichtigte Art (`nil` = Vorschlag der KI).
    @State private var chosenSpecies: FishSpecies?
    @State private var region: FishingRegion = .other
    @State private var pickingSpecies = false
    @State private var shareCard: Image?
    /// Zeitpunkt des Fangs: bleibt stehen, auch wenn die Karte über Mitternacht offen ist.
    @State private var now = Date.now

    private var species: FishSpecies { chosenSpecies ?? analysis.fishSpecies }
    private var speciesName: String {
        if let chosenSpecies { return chosenSpecies == analysis.fishSpecies ? analysis.species.commonName : chosenSpecies.title }
        return analysis.species.commonName
    }
    private var lengthInfo: LengthInfo {
        measure.info(for: analysis)
    }
    private var outcome: RuleOutcome {
        if chosenSpecies != nil {
            return RuleCheck.evaluate(species: species, region: region, date: now, length: lengthInfo, water: water, club: club)
        }
        return RuleCheck.evaluate(species: species, confidence: analysis.species.confidence,
                                  alternatives: analysis.alternativeSpecies, region: region, date: now, length: lengthInfo, water: water, club: club)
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
                if saved {
                    savedMoment
                } else if analysis.isUsable {
                    content
                } else {
                    ScrollView {
                        EmptyWater(title: T("result.none.title"), message: analysis.tip.isEmpty ? T("result.none.body") : analysis.tip,
                                   actionTitle: T("result.none.retake"), action: onRetake)
                    }
                    .fangTopBar()
                }
            }
            .fangBackground()
            .navigationTitle(T("result.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(saved ? .hidden : .visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(saved) }
                }
            }
        }
        .onAppear(perform: prepare)
        .alert(T("save.failed.title"), isPresented: $saveFailed) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("save.failed.body"))
        }
        .sheet(isPresented: $pickingSpecies) {
            SpeciesPicker(selection: Binding(get: { species }, set: { setSpecies($0) }))
        }
    }

    private var content: some View {
        ScrollViewReader { proxy in
            page
                .onChange(of: measure.isOn) { _, on in
                    if on { withAnimation { proxy.scrollTo("measure", anchor: .top) } }
                }
        }
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                CatchHero(image: image, photoHeight: 250, species: species, name: speciesName, length: lengthInfo.best, range: boardRange,
                          measured: measure.isMeasured, minSize: outcome.rule?.minSizeCm ?? 0, number: lengthNumbers,
                          unit: lengthInfo.best == nil ? "" : T("table.cm"), details: heroDetails, animates: true)
                VStack(alignment: .leading, spacing: 28) {
                    if measure.isOn { measureBlock.id("measure") }
                    VerdictBanner(verdict: verdict, areaNote: outcome.areaNote, lookalike: outcome.lookalike,
                                  unproven: outcome.unproven)
                        .animation(.easeInOut, value: verdict)
                    lengthNotes
                    speciesBlock
                    rulesBlock
                    logBlock
                    extras
                    if isDemo { DemoPill() }
                }
                .padding(.horizontal, FangStyle.gutter)
                .padding(.top, 22)
                .padding(.bottom, 24)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .fangBackground()
        .fangTopBar()
        .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar }
    }

    /// Der Moment nach dem Speichern: nur der Fang, beim Rekord mit dem bisherigen darunter.
    private var savedMoment: some View {
        SavedMoment(image: image, species: species, name: speciesName, length: lengthInfo.best ?? 0, measured: measure.isMeasured,
                    number: lengthNumbers, entry: logLine, isRecord: newRecord, previous: previous, shareCard: shareCard,
                    onNext: onRetake, onDone: { onDone(true) })
    }

    // MARK: Länge

    /// Unter dem Namen im Wasser: ob gemessen oder geschätzt, und das Schonmaß aus der Tabelle.
    private var heroDetails: [String] {
        var parts: [String] = []
        if lengthInfo.best != nil { parts.append(measure.isMeasured ? T("records.measured") : T("length.estimated.word")) }
        if let min = outcome.rule?.minSizeCm {
            if let max = outcome.rule?.maxSizeCm {
                parts.append(T("result.rules.min") + " " + T("rules.window", min.whole, CatchInsights.cm(max)).glued)
            } else {
                parts.append(T("board.min", CatchInsights.cm(min).glued))
            }
        }
        return parts.isEmpty ? [] : [parts.joined(separator: " · ")]
    }

    @ViewBuilder private var lengthNotes: some View {
        let minimum = outcome.rule?.minSizeCm ?? 0
        if let best = lengthInfo.best {
            let close = MeasureBoard.isClose(length: best, range: boardRange, minSize: minimum)
            let basis = measure.isMeasured ? "" : analysis.sizeBasis
            if close || !basis.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    // Knapp am Schonmaß: derselbe Ausschnitt größer, sonst reicht das Maßband im Kopf.
                    if close { MeasureBoard(length: best, range: boardRange, minSize: minimum) }
                    if !basis.isEmpty {
                        Text(basis).font(FangStyle.text(.subheadline)).foregroundStyle(FangStyle.sub)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        } else {
            Text(T("result.length.noReference"))
                .font(FangStyle.text(.subheadline))
                .foregroundStyle(FangStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Zahl ohne Einheit: „47–53“ (geschätzt) oder „52“ (gemessen).
    private var lengthNumbers: String {
        func number(_ value: Double) -> String { value.formatted(.number.precision(.fractionLength(0...1)).locale(FangLanguage.locale)) }
        switch lengthInfo {
        case .measured(let value): return number(value)
        case .estimated(let low, _, let high):
            return low == high ? number(low) : T("result.range.short", number(low), number(high))
        case .unknown: return "–"
        }
    }

    // MARK: Nachmessen

    /// Eigene Messung eintragen (der eine Schritt zu Grün).
    private var measureBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                FangLabel(T("result.measure.toggle"))
                FangLink(title: T("result.measure.off")) { withAnimation { measure.isOn = false } }
            }
            LengthEntry(value: $measure.typed)
            if !measure.isMeasured, let estimate = MeasureDraft.estimateText(analysis.lengthInfo) {
                Text(T("measure.estimate", estimate)).font(FangStyle.text(.footnote, bold: true))
            }
            Text(T("result.measure.hint")).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
        }
        .foregroundStyle(FangStyle.ink)
    }

    // MARK: Art bestätigen, Verwechslungsarten

    private var speciesBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            FangLabel(T("detail.species"), trailing: chosenSpecies == nil ? T("confidence.\(analysis.species.confidence)") : T("confidence.confirmed"),
                      ruled: true)
            if !analysis.features.isEmpty {
                Text(analysis.features.joined(separator: ", "))
                    .font(FangStyle.text(.body))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if chosenSpecies == nil, !analysis.species.latinName.isEmpty {
                Text(analysis.species.latinName).font(FangStyle.text(.subheadline)).italic().foregroundStyle(FangStyle.sub)
            }
            FangStack(spacing: 20) {
                if chosenSpecies == nil {
                    FangLink(title: T("result.species.confirm")) { setSpecies(analysis.fishSpecies) }
                }
                FangLink(title: T("result.species.change")) { pickingSpecies = true }
            }
            if chosenSpecies == nil, !analysis.alternatives.isEmpty {
                Text(T("result.alternatives.title")).font(FangStyle.text(.subheadline, bold: true))
                ForEach(analysis.alternatives, id: \.self) { alternative in
                    alternativeRow(alternative)
                }
            }
        }
        .foregroundStyle(FangStyle.ink)
    }

    private func alternativeRow(_ alternative: AlternativeSpecies) -> some View {
        let alt = FishSpecies(rawValue: alternative.speciesID) ?? .other
        return Button { setSpecies(alt) } label: {
            HStack(alignment: .center, spacing: 14) {
                FishThumb(species: alt)
                VStack(alignment: .leading, spacing: 2) {
                    Text(alternative.name).font(FangStyle.text(.body, bold: true))
                    if !alternative.difference.isEmpty {
                        Text(alternative.difference).font(FangStyle.text(.subheadline)).foregroundStyle(FangStyle.sub)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .foregroundStyle(FangStyle.ink)
            .padding(.vertical, 10)
            .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(alt == .other)
    }

    private var boardRange: ClosedRange<Double>? {
        if case .estimated(let low, _, let high) = lengthInfo { return low...high }
        return nil
    }

    // MARK: Regeln aus der Tabelle

    private var rulesBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                FangLabel(T("result.rules"))
                Menu {
                    Picker(T("profile.region"), selection: $region) {
                        ForEach(FishingRegion.allCases) { Text($0.title).tag($0) }
                    }
                } label: {
                    Text(region.title)
                        .font(FangStyle.text(.subheadline, bold: true))
                        .foregroundStyle(FangStyle.chartreuse)
                        .frame(minHeight: 44)
                }
            }
            Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair)
            RulesSummary(species: species, region: region, water: water)
            Text(T("rules.stricter"))
                .font(FangStyle.text(.subheadline))
                .foregroundStyle(FangStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Eintrag ins Fangbuch

    private var logBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            FangLabel(T("log.entry"), ruled: true)
            VStack(alignment: .leading, spacing: 4) {
                Text(T("result.log.water")).font(FangStyle.text(.subheadline)).foregroundStyle(FangStyle.sub)
                TextField(T("result.log.water.placeholder"), text: $water)
                    .font(FangStyle.text(.body))
                    .textInputAutocapitalization(.words)
                    .padding(.vertical, 8)
                    .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(T("result.log.bait")).font(FangStyle.text(.subheadline)).foregroundStyle(FangStyle.sub)
                BaitPicker(selection: $bait, baits: AnglerProfile(answers: OnboardingStore.load()).orderedBaits)
            }
            entryField(T("log.rig.placeholder"), text: $rig)
            entryField(T("catch.note"), text: $note)
            Picker(T("result.log.fate"), selection: Binding(get: { released }, set: { released = $0; releaseTouched = true })) {
                Text(T("result.log.released")).tag(true)
                Text(T("result.log.kept")).tag(false)
            }
            .pickerStyle(.segmented)
            if !released && !verdict.isGreen {
                Text(T("result.log.keepWarning"))
                    .font(FangStyle.text(.footnote, bold: true))
                    .foregroundStyle(FangStyle.bad)
            }
        }
        .foregroundStyle(FangStyle.ink)
        .onChange(of: verdict) { _, new in
            if !releaseTouched { released = !new.isGreen }
        }
    }

    private func entryField(_ title: String, text: Binding<String>) -> some View {
        TextField(title, text: text, axis: .vertical)
            .font(FangStyle.text(.body))
            .padding(.vertical, 8)
            .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
    }

    private var extras: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !analysis.handling.isEmpty {
                Text(analysis.handling).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.ink)
            }
            if !analysis.funFact.isEmpty {
                Text(analysis.funFact).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
            }
            if !analysis.tip.isEmpty {
                Text(analysis.tip).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
            }
            MedicalDisclaimer(text: T("result.estimate"))
        }
    }

    /// Ein voller Knopf für den nächsten Schritt, darunter der zweite Weg als Text.
    private var bottomBar: some View {
        let asks = Self.asksForMeasure(outcome, length: lengthInfo) && !measure.isOn
        return VStack(spacing: 2) {
            if asks {
                // Knapp oder Länge unklar: der nächste Schritt ist das Nachmessen (Prüfer v4).
                Button(T("result.measure.primary")) { withAnimation { measure.isOn = true } }
                    .buttonStyle(FangPrimaryButtonStyle())
                quietButton(T("result.save.short"), action: save)
            } else {
                Button(T("result.save.short"), action: save)
                    .buttonStyle(FangPrimaryButtonStyle())
                if !measure.isOn {
                    quietButton(T("result.measure.action")) { withAnimation { measure.isOn = true } }
                }
            }
        }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.top, 10)
        .padding(.bottom, 6)
        // Deckend, damit keine Zeile halb hinter dem Knopf verschwindet.
        .background {
            FangStyle.paper
                .overlay(alignment: .top) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
                .ignoresSafeArea(edges: .bottom)
        }
    }

    private func quietButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(FangStyle.text(.body, bold: true))
                .foregroundStyle(FangStyle.chartreuse)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Bei „knapp“ und „Länge unklar“ ist Nachmessen der Hauptknopf (reine Logik, getestet).
    static func asksForMeasure(_ verdict: Verdict) -> Bool {
        verdict == .measure || verdict == .borderline
    }

    /// Dazu ein unbelegter Tabellenwert mit Schonmaß: Ohne eigene Messung lässt sich auch amtlich nichts vergleichen.
    static func asksForMeasure(_ outcome: RuleOutcome, length: LengthInfo) -> Bool {
        if asksForMeasure(outcome.verdict) { return true }
        if case .measured = length { return false }
        return outcome.unproven && outcome.verdict == .notVerified && outcome.rule?.minSizeCm != nil
    }

    /// „Ammersee · Wobbler · Zurückgesetzt“ nach dem Speichern: was im Fangbuch steht.
    private var logLine: String {
        let place = water.trimmingCharacters(in: .whitespaces)
        return [place.isEmpty ? T("water.unknown") : place, bait == .other ? "" : bait.title,
                released ? T("result.log.released") : T("result.log.kept")]
            .filter { !$0.isEmpty }
            .joined(separator: " · ")
    }

    // MARK: Fangkarte zum Teilen (Foto, Maßband, Fisch und Länge, ohne Ort)

    @MainActor
    private func renderShareCard(_ item: Catch) -> Image? {
        let renderer = ImageRenderer(content: ShareCardView(photo: image, species: item.fishSpecies, name: item.displaySpecies,
                                                            lengthCm: item.lengthCm, measured: item.measured, date: item.date))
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
        water = defaultWater
        bait = Bait(rawValue: defaultBait) ?? profile.orderedBaits.first ?? .other
        released = !verdict.isGreen
        // Bildschirmfoto des leeren Messfelds (`-shotOpen measure`).
        if ScreenshotSupport.shotOpen == "measure" { measure.isOn = true }
        // Bildschirmfoto nach dem Speichern eines neuen Rekords (`-shotOpen saved`), ohne Frage nach dem Standort.
        if ScreenshotSupport.shotOpen == "saved" {
            measure.isOn = true
            measure.typed = 83
            chosenSpecies = analysis.fishSpecies
            save(withWeather: false)
        }
    }

    private func setSpecies(_ new: FishSpecies) {
        // „Art stimmt“ gilt auch für Arten außerhalb unserer Liste (z. B. Dorsch): Der Name bleibt, eine Regel gibt es dann nicht.
        guard !saved, new != .other || analysis.fishSpecies == .other else { return }
        Haptics.tick()
        withAnimation { chosenSpecies = new }
    }

    private func save() { save(withWeather: true) }

    private func save(withWeather: Bool) {
        guard !saved, analysis.isUsable else { return }
        let existing = (try? context.fetch(FetchDescriptor<Catch>())) ?? []
        let item = Self.makeCatch(analysis: analysis, chosen: chosenSpecies, name: speciesName, region: region, measure: measure,
                                  bait: bait, rig: rig, water: water, note: note, released: released,
                                  photo: ImagePrep.thumbnailJPEG(image), date: now)
        let record = item.countsAsRecord && chosenSpecies != nil
            && CatchInsights.isNewRecord(species: speciesName, lengthCm: item.lengthCm, among: existing)
        previous = SavedMoment.previousRecord(of: speciesName, in: existing)
        do {
            try CatchStore.add(item, to: context)
        } catch {
            saveFailed = true
            return
        }
        if withWeather {
            Task { @MainActor in
                await CatchWeather.attach(to: item, in: context)
                try? context.save()
            }
        }
        let trimmed = water.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { defaultWater = trimmed }
        defaultBait = bait.rawValue
        Haptics.success()
        shareCard = renderShareCard(item)
        withAnimation(.easeInOut(duration: 0.35)) {
            saved = true
            newRecord = record
        }
        core.notePositiveMoment()
        Achievements.evaluate(context: context, badges: badges, newRecord: record)
    }

    /// Fang aus dem Ergebnis: Als gemessen gilt nur eine selbst eingegebene Zahl (`MeasureDraft`), nie die Schätzung (getestet).
    static func makeCatch(analysis: CatchAnalysis, chosen: FishSpecies?, name: String, region: FishingRegion, measure: MeasureDraft,
                          bait: Bait, rig: String, water: String, note: String, released: Bool, photo: Data?, date: Date) -> Catch {
        let length = measure.stored(for: analysis)
        let item = Catch(analysis: analysis, species: chosen, name: chosen == nil ? nil : name, region: region, lengthCm: length.cm,
                         measured: length.measured, bait: bait, water: water, released: released, photo: photo, date: date)
        item.rig = rig.trimmingCharacters(in: .whitespacesAndNewlines)
        item.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        return item
    }
}

/// Regel einer Art in einer Region: Schonmaß, Schonzeit, Quelle und Stand, oder ehrlich "nicht geprüft".
struct RulesSummary: View {
    let species: FishSpecies
    let region: FishingRegion
    /// Gewässer des Fangs: Am Bodensee und an der Küste zeigen wir keine Zahlen aus der Landestabelle.
    var water = ""
    @AppStorage(ClubRules.storageKey) private var clubRaw = ""
    @State private var editingClub = false

    private var club: ClubRule? { clubRaw.isEmpty ? nil : ClubRules.rule(for: species) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            tableRules
            if species != .other {
                if let club {
                    FangFact(title: T("club.title"), value: club.summary)
                }
                FangLink(title: club == nil ? T("club.add") : T("club.edit")) { editingClub = true }
                .sheet(isPresented: $editingClub) { ClubRuleEditor(species: species) }
            }
        }
    }

    @ViewBuilder private var tableRules: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let excluded = WaterScope.exclusion(water: water, region: region) {
                Text(T(excluded)).font(FangStyle.text(.subheadline)).fixedSize(horizontal: false, vertical: true)
            } else if let table = RulesTables.table(for: region) {
                if let rule = table.rule(for: species) {
                    FangFact(title: T("result.rules.min"), value: minText(rule).glued)
                    FangFact(title: T("result.rules.season"), value: seasonText(rule))
                    ForEach(notes(rule), id: \.self) { key in
                        Text(T(key)).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
                    }
                } else {
                    Text(T("rules.speciesNotListed")).font(FangStyle.text(.subheadline))
                }
                let proof = table.proof(for: species)
                if proof == nil, table.rule(for: species) != nil {
                    Text(T("rules.unproven"))
                        .font(FangStyle.text(.footnote))
                        .foregroundStyle(FangStyle.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let scope = table.scopeNote {
                    Text(T(scope))
                        .font(FangStyle.text(.footnote, bold: true))
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Prüftag nur bei belegten Einträgen, sonst nur der Weg zur amtlichen Stelle.
                Link(destination: table.sourceURL) {
                    Text(proof.map { T("rules.proof", table.source, table.version, $0.checked) }
                         ?? T("rules.official", table.source, table.version))
                        .font(FangStyle.text(.subheadline, bold: true))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .tint(FangStyle.chartreuse)
            } else {
                Text(T("rules.notVerified", region.phrase))
                    .font(FangStyle.text(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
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
    @Environment(\.modelContext) private var context
    let species: FishSpecies
    @State private var hasMin = false
    @State private var minSize: Double = 30
    @State private var hasSeason = false
    @State private var from = Date.now
    @State private var to = Date.now
    @State private var loaded = false
    @State private var asksDelete = false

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
                        Button(T("club.delete"), role: .destructive) { asksDelete = true }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .fangBackground()
            .navigationTitle(species.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save")) { save() } }
            }
            .onAppear(perform: load)
            .alert(T("club.delete.ask", species.title), isPresented: $asksDelete) {
                Button(T("club.delete"), role: .destructive) {
                    ClubRules.set(nil, for: species, context: context)
                    dismiss()
                }
                Button(T("common.cancel"), role: .cancel) {}
            }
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
        ClubRules.set(rule, for: species, context: context)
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
                    HStack(spacing: 14) {
                        FishThumb(species: species)
                        Text(species.title)
                            .font(FangStyle.text(.body, bold: species == selection))
                            .foregroundStyle(FangStyle.ink)
                            .wholeWords(species.title)
                        Spacer(minLength: 0)
                        if species == selection {
                            Image(systemName: "checkmark").fontWeight(.semibold).foregroundStyle(FangStyle.chartreuse)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(species == selection ? .isSelected : [])
                .listRowInsets(EdgeInsets(top: 8, leading: FangStyle.gutter, bottom: 8, trailing: FangStyle.gutter))
                .listRowSeparatorTint(FangStyle.hairline)
                .listRowBackground(FangStyle.paper)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .fangBackground()
            .searchable(text: $search)
            .navigationTitle(T("result.species.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } } }
        }
    }
}

/// Köder-Auswahl als waagerechte Reihe von Pillen, 48 pt hoch für nasse Hände.
struct BaitPicker: View {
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
                        Text(bait.title)
                            .font(FangStyle.text(.subheadline, bold: selected))
                            .lineLimit(1)
                            .foregroundStyle(selected ? FangStyle.onChartreuse : FangStyle.ink)
                            .padding(.horizontal, 16)
                            .frame(minHeight: 48)
                            .background(Capsule().fill(selected ? FangStyle.chartreuse : FangStyle.shade))
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(.vertical, 2)
        }
    }
}

/// Bild der Fangkarte zum Teilen: Foto, Maßband, der Fisch in seiner Länge, Name, Zahl und Datum.
/// Gewässer und Ort stehen bewusst nicht darauf.
struct ShareCardView: View {
    let photo: UIImage
    let species: FishSpecies
    let name: String
    let lengthCm: Double
    let measured: Bool
    let date: Date

    var body: some View {
        let day = date.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: FangLanguage.locale))
        CatchHero(image: photo, photoHeight: 280, species: species, name: name, length: lengthCm, measured: measured,
                  number: CatchTable.cmText(lengthCm: lengthCm, measured: measured), unit: lengthCm > 0 ? T("table.cm") : "",
                  details: [day + " · " + T("share.footer")])
            .frame(width: 360)
            .background(FangStyle.waterDeep)
            .environment(\.colorScheme, .light)
            .environment(\.dynamicTypeSize, .large)
    }
}
