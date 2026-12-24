import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis "Fangkarte": oben eine klare Ampel-Zeile, darunter Art (mit Verwechslungsarten), digitales Messbrett,
/// Regel aus der Regel-Tabelle mit Quelle und Stand, und unten der Eintrag ins Fangbuch.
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
                if analysis.isUsable {
                    content
                } else {
                    EmptyStateView(systemImage: "fish", title: T("result.none.title"),
                                   message: analysis.tip.isEmpty ? T("result.none.body") : analysis.tip,
                                   actionTitle: T("result.none.retake"), action: onRetake)
                }
            }
            .fangBackground()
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
        ScrollView {
            // Entwurf v3 Fang (Platz 1): Foto oben, darauf das Stempel-Urteil; Art groß mit Sicherheit, Merkmale als Satz,
            // die Spanne groß und das Messbrett mit Schonmaß-Linie; dann Nachmessen / Art ändern, Regel mit Quelle, Eintrag.
            VStack(alignment: .leading, spacing: 0) {
                CatchTapeHeader(image: image, verdict: verdict, species: species, length: lengthInfo.best, range: boardRange,
                                minSize: outcome.rule?.minSizeCm ?? 0)
                VStack(alignment: .leading, spacing: 16) {
                    titleBlock
                    lengthBlock
                    VerdictBanner(verdict: verdict, areaNote: outcome.areaNote, lookalike: outcome.lookalike,
                                  unproven: outcome.unproven)
                        .animation(.easeInOut, value: verdict)
                    actionRow
                    if measure.isOn { measureBlock }
                    speciesBlock
                    rulesBlock
                    logBlock
                    extras
                    if isDemo { DemoPill() }
                }
                .padding(.horizontal, FangStyle.gutter)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .fangBackground()
        .fangTopBar()
        .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar }
    }

    // MARK: Art, Sicherheit, Merkmale

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Passt der Name mit der Sicherheit in eine Zeile, stehen sie nebeneinander, sonst untereinander.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 10) {
                    speciesTitle.lineLimit(1)
                    confidenceMark
                }
                VStack(alignment: .leading, spacing: 6) {
                    speciesTitle.wholeWords(speciesName)
                    confidenceMark
                }
            }
            if chosenSpecies == nil, !analysis.species.latinName.isEmpty {
                Text(analysis.species.latinName).font(FangStyle.text(.subheadline)).italic().foregroundStyle(FangStyle.sub)
            }
            if !analysis.features.isEmpty {
                Text(analysis.features.joined(separator: ", "))
                    .font(FangStyle.text(.body))
            }
        }
        .foregroundStyle(FangStyle.ink)
    }

    private var speciesTitle: some View {
        Text(speciesName)
            .font(FangStyle.display(54, relativeTo: .largeTitle))
            .accessibilityAddTraits(.isHeader)
    }

    private var confidenceMark: some View {
        Text(chosenSpecies == nil ? T("confidence.\(analysis.species.confidence)") : T("confidence.confirmed"))
            .font(FangStyle.label(13))
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .overlay(
                RoundedRectangle(cornerRadius: FangStyle.cornerSmall, style: .continuous)
                    .strokeBorder(FangStyle.hairline, lineWidth: 1)
            )
    }

    // MARK: Länge und Messbrett

    private var lengthBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            FangStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(lengthNumbers)
                    .font(FangStyle.display(54, relativeTo: .largeTitle))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.numericText())
                if lengthInfo.best != nil {
                    Text(measure.isMeasured ? T("result.unit.measured") : T("result.unit.estimated"))
                        .font(FangStyle.text(.subheadline, bold: true))
                }
            }
            .foregroundStyle(FangStyle.ink)
            .accessibilityElement(children: .combine)
            if let best = lengthInfo.best {
                // Knapp am Schonmaß: derselbe Ausschnitt größer, sonst reicht das Maßband im Kopf.
                if MeasureBoard.isClose(length: best, range: boardRange, minSize: outcome.rule?.minSizeCm ?? 0) {
                    MeasureBoard(length: best, range: boardRange, minSize: outcome.rule?.minSizeCm ?? 0)
                }
            } else {
                Text(T("result.length.noReference"))
                    .font(FangStyle.text(.subheadline, bold: true))
                    .foregroundStyle(FangStyle.warn)
            }
            if let max = outcome.rule?.maxSizeCm, let min = outcome.rule?.minSizeCm {
                Text(T("result.rules.min") + ": " + T("rules.window", min.whole, CatchInsights.cm(max)))
                    .font(FangStyle.text(.footnote, bold: true))
                    .foregroundStyle(FangStyle.bad)
            }
            if !measure.isMeasured, !analysis.sizeBasis.isEmpty {
                Text(analysis.sizeBasis).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
            }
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

    // MARK: Nachmessen / Art ändern

    private var actionRow: some View {
        FangStack(spacing: 12) {
            Button {
                withAnimation { measure.isOn.toggle() }
            } label: {
                Label(measure.isOn ? T("result.measure.off") : T("result.measure.action"), systemImage: "ruler")
            }
            .buttonStyle(FangOutlineButtonStyle())
            .accessibilityAddTraits(measure.isOn ? .isSelected : [])
            Button { pickingSpecies = true } label: { Label(T("result.species.change"), systemImage: "fish") }
                .buttonStyle(FangOutlineButtonStyle())
        }
        .disabled(saved)
    }

    /// Eigene Messung eintragen (der eine Schritt zu Grün).
    private var measureBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            FangLabel(T("result.measure.toggle"), ruled: true)
            LengthEntry(value: $measure.typed)
                .disabled(saved)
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
            FangLabel(T("result.step.species"), ruled: true)
            if !analysis.alternatives.isEmpty {
                Text(T("result.alternatives.title")).font(FangStyle.text(.footnote, bold: true)).foregroundStyle(FangStyle.sub)
                ForEach(analysis.alternatives, id: \.self) { alternative in
                    let alt = FishSpecies(rawValue: alternative.speciesID) ?? .other
                    Button { setSpecies(alt) } label: {
                        HStack(alignment: .top, spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(alternative.name).font(FangStyle.text(.subheadline, bold: true))
                                if !alternative.difference.isEmpty {
                                    Text(alternative.difference).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
                                }
                            }
                            Spacer(minLength: 0)
                            Image(systemName: chosenSpecies == alt ? "checkmark" : "arrow.left.arrow.right")
                                .font(.footnote.weight(.semibold))
                        }
                        .foregroundStyle(FangStyle.ink)
                        .padding(.vertical, 8)
                        .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(saved || alt == .other)
                }
            }
            Button { setSpecies(analysis.fishSpecies) } label: {
                Label(T("result.species.confirm"), systemImage: chosenSpecies == analysis.fishSpecies ? "checkmark.square" : "square")
            }
            .buttonStyle(FangOutlineButtonStyle())
            .disabled(saved)
        }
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
                    Text(region.title).underline()
                        .font(FangStyle.text(.footnote, bold: true))
                        .foregroundStyle(FangStyle.ink)
                }
                .disabled(saved)
            }
            Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair)
            RulesSummary(species: species, region: region, water: water)
            Text(T("rules.stricter"))
                .font(FangStyle.text(.footnote, bold: true))
                .foregroundStyle(FangStyle.warn)
        }
    }

    // MARK: Eintrag ins Fangbuch

    private var logBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            FangLabel(T("result.step.log"), ruled: true)
            VStack(alignment: .leading, spacing: 4) {
                Text(T("result.log.water")).font(FangStyle.text(.caption, bold: true)).foregroundStyle(FangStyle.sub)
                TextField(T("result.log.water.placeholder"), text: $water)
                    .font(FangStyle.text(.body))
                    .textInputAutocapitalization(.words)
                    .padding(.vertical, 8)
                    .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
                    .disabled(saved)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(T("result.log.bait")).font(FangStyle.text(.caption, bold: true)).foregroundStyle(FangStyle.sub)
                BaitPicker(selection: $bait, baits: AnglerProfile(answers: OnboardingStore.load()).orderedBaits)
                    .disabled(saved)
            }
            entryField(T("log.rig.placeholder"), text: $rig)
            entryField(T("catch.note"), text: $note)
            Picker(T("result.log.fate"), selection: Binding(get: { released }, set: { released = $0; releaseTouched = true })) {
                Text(T("result.log.released")).tag(true)
                Text(T("result.log.kept")).tag(false)
            }
            .pickerStyle(.segmented)
            .disabled(saved)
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
            .disabled(saved)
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

    private var bottomBar: some View {
        VStack(spacing: 8) {
            if saved {
                Text(newRecord ? T("result.saved.record") : T("result.saved"))
                    .font(FangStyle.text(.subheadline, bold: true))
                    .foregroundStyle(FangStyle.ink)
                Button(action: onRetake) { Label(T("result.next"), systemImage: "camera") }
                    .buttonStyle(FangPrimaryButtonStyle())
                FangStack(spacing: 10) {
                    if let card = shareCard {
                        ShareLink(item: card, preview: SharePreview(speciesName, image: card)) {
                            Label(T("result.shareCard"), systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(FangOutlineButtonStyle())
                    }
                    Button(T("result.done")) { onDone(true) }
                        .buttonStyle(FangOutlineButtonStyle())
                }
            } else {
                if Self.asksForMeasure(outcome, length: lengthInfo) && !measure.isOn {
                    // Knapp oder Länge unklar: der nächste Schritt ist das Nachmessen (Prüfer v4).
                    Button { withAnimation { measure.isOn = true } } label: {
                        Label(T("result.measure.primary"), systemImage: "ruler")
                    }
                    .buttonStyle(FangPrimaryButtonStyle())
                    Button(action: save) { Label(T("result.save.short"), systemImage: "list.bullet.rectangle") }
                        .buttonStyle(FangOutlineButtonStyle())
                } else {
                    Button(action: save) { Label(T("result.save.short"), systemImage: "list.bullet.rectangle") }
                        .buttonStyle(FangPrimaryButtonStyle())
                }
                Text(logLine)
                    .font(FangStyle.text(.footnote, bold: true))
                    .foregroundStyle(FangStyle.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.vertical, 10)
        // Deckend, damit keine Zeile halb hinter dem Knopf verschwindet.
        .background {
            FangStyle.paper
                .overlay(alignment: .top) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
                .ignoresSafeArea(edges: .bottom)
        }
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

    /// „Ammersee · Wobbler · Zurückgesetzt“ unter dem Knopf: wohin der Fang eingetragen wird und was mit ihm geschieht.
    private var logLine: String {
        let place = water.trimmingCharacters(in: .whitespaces)
        return [place.isEmpty ? T("water.unknown") : place, bait == .other ? "" : bait.title,
                released ? T("result.log.released") : T("result.log.kept")]
            .filter { !$0.isEmpty }
            .joined(separator: " · ")
    }

    // MARK: Fangkarte zum Teilen (Bild mit Foto, Art, Länge und Ampel, ohne Ort)

    @MainActor
    private func renderShareCard(_ item: Catch) -> Image? {
        let renderer = ImageRenderer(content: ShareCardView(photo: image, species: item.displaySpecies,
                                                            length: item.displayLength, verdict: item.verdict,
                                                            date: item.date))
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
    }

    private func setSpecies(_ new: FishSpecies) {
        // „Art stimmt“ gilt auch für Arten außerhalb unserer Liste (z. B. Dorsch): Der Name bleibt, eine Regel gibt es dann nicht.
        guard !saved, new != .other || analysis.fishSpecies == .other else { return }
        Haptics.tick()
        withAnimation { chosenSpecies = new }
    }

    private func save() {
        guard !saved, analysis.isUsable else { return }
        let existing = (try? context.fetch(FetchDescriptor<Catch>())) ?? []
        let item = Self.makeCatch(analysis: analysis, chosen: chosenSpecies, name: speciesName, region: region, measure: measure,
                                  bait: bait, rig: rig, water: water, note: note, released: released,
                                  photo: ImagePrep.thumbnailJPEG(image), date: now)
        let record = item.countsAsRecord && chosenSpecies != nil
            && CatchInsights.isNewRecord(species: speciesName, lengthCm: item.lengthCm, among: existing)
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
        withAnimation(.spring) {
            saved = true
            newRecord = record
        }
        shareCard = renderShareCard(item)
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
                    KeyValueRow(T("club.title"), value: club.summary, systemImage: "person.3")
                }
                Button { editingClub = true } label: {
                    Label(club == nil ? T("club.add") : T("club.edit"), systemImage: "square.and.pencil")
                        .font(FangStyle.text(.caption, bold: true))
                }
                .sheet(isPresented: $editingClub) { ClubRuleEditor(species: species) }
            }
        }
    }

    @ViewBuilder private var tableRules: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let excluded = WaterScope.exclusion(water: water, region: region) {
                Label(T(excluded), systemImage: "map").font(FangStyle.text(.subheadline))
            } else if let table = RulesTables.table(for: region) {
                if let rule = table.rule(for: species) {
                    KeyValueRow(T("result.rules.min"), value: minText(rule), systemImage: "ruler")
                    KeyValueRow(T("result.rules.season"), value: seasonText(rule), systemImage: "calendar")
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
                    Label(proof.map { T("rules.proof", table.source, table.version, $0.checked) }
                          ?? T("rules.official", table.source, table.version), systemImage: "doc.text")
                        .font(FangStyle.text(.footnote))
                }
            } else {
                Label(T("rules.notVerified", region.phrase), systemImage: "doc.text.magnifyingglass")
                    .font(FangStyle.text(.subheadline))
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
                            ClubRules.set(nil, for: species, context: context)
                            dismiss()
                        }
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

/// Köder-Auswahl als waagerechte Reihe von Feldern: gewählt Chartreuse mit Tusche-Schrift und -Rahmen.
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
                            .padding(.horizontal, 14)
                            .frame(minHeight: 44)
                            .background(selected ? FangStyle.chartreuse : FangStyle.paper)
                            .overlay(
                                RoundedRectangle(cornerRadius: FangStyle.corner, style: .continuous)
                                    .strokeBorder(selected ? FangStyle.onChartreuse : FangStyle.hairline,
                                                  lineWidth: selected ? FangStyle.rule : FangStyle.hair)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: FangStyle.corner, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(.vertical, 2)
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

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(uiImage: photo)
                .resizable().scaledToFill()
                .frame(width: 360, height: 270)
                .clipped()
            VStack(alignment: .leading, spacing: 6) {
                Text(species).font(.system(size: 30, weight: .semibold)).foregroundStyle(FangStyle.ink)
                HStack {
                    Text(length).font(.system(size: 24, weight: .semibold)).monospacedDigit().foregroundStyle(FangStyle.ink)
                    Spacer()
                    Label(verdict.decision, systemImage: verdict.symbol)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(VerdictBanner.color(verdict))
                }
                Text(date.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: FangLanguage.locale)) + " · " + T("share.footer"))
                    .font(.system(size: 12)).foregroundStyle(.secondary)
            }
            .padding(16)
        }
        .frame(width: 360)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }
}
