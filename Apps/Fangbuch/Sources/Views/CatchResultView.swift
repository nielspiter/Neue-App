import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis „Fangkarte“: oben das eigene Foto, darunter die Zeichnung der Art am Lineal, daneben Art, Länge und woher beides kommt, das
/// Urteil nach der Tabelle, Gewässer und Verbleib, ein voller Knopf. Darunter rollt weiter, woran die Art zu erkennen ist.
/// „Nachmessen“ ist eine eigene Seite, nach dem Speichern gehört der ganze Bildschirm dem Fang (`SavedMoment`).
/// Die Einordnung rechnet das Gerät aus Tabelle, Datum und Länge. Die KI liefert nur Art und Länge.
struct CatchResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
    @State private var measure = MeasureDraft()
    /// Seite „Nachmessen“ offen.
    @State private var measuring = false
    @State private var water = ""
    @State private var bait: Bait = .other
    @State private var released = true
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
    @State private var editingEntry = false
    @State private var showsRule = false
    @State private var shareCard: Image?
    /// Zeitpunkt des Fangs: bleibt stehen, auch wenn die Karte über Mitternacht offen ist.
    @State private var now = FangClock.now

    private var species: FishSpecies { chosenSpecies ?? analysis.fishSpecies }
    private var speciesName: String {
        if let chosenSpecies { return chosenSpecies == analysis.fishSpecies ? analysis.species.commonName : chosenSpecies.title }
        return analysis.species.commonName
    }
    private var lengthInfo: LengthInfo { measure.info(for: analysis) }
    private var outcome: RuleOutcome {
        if chosenSpecies != nil {
            return RuleCheck.evaluate(species: species, region: region, date: now, length: lengthInfo, water: water, club: club)
        }
        return RuleCheck.evaluate(species: species, confidence: analysis.species.confidence,
                                  alternatives: analysis.alternativeSpecies, region: region, date: now, length: lengthInfo, water: water, club: club)
    }
    /// Eigene Vereinsregel; `clubRaw` sorgt dafür, dass die Ansicht nach einer Änderung neu rechnet.
    private var club: ClubRule? { clubRaw.isEmpty ? nil : ClubRules.rule(for: species) }
    private var clear: Bool { VerdictText.isClear(outcome, length: lengthInfo) }

    var body: some View {
        Group {
            if saved {
                savedMoment
            } else if !analysis.isUsable {
                nothingFound
            } else if measuring {
                measurePage
            } else {
                card
            }
        }
        .background(FangStyle.paper.ignoresSafeArea())
        .onAppear(perform: prepare)
        .alert(T("save.failed.title"), isPresented: $saveFailed) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("save.failed.body"))
        }
        .sheet(isPresented: $pickingSpecies) {
            SpeciesPicker(selection: Binding(get: { species }, set: { setSpecies($0) }),
                          suggestion: suggestion)
        }
        .sheet(isPresented: $editingEntry) { EntrySheet(water: $water, bait: $bait, rig: $rig, note: $note) }
        .sheet(isPresented: $showsRule) { RuleSheet(species: outcome.lookalike ?? species, region: $region, water: water) }
    }

    private var nothingFound: some View {
        VStack(spacing: 0) {
            FangHeader(title: T("result.title"), symbol: "xmark", label: T("common.close")) { onDone(false) }
            ScrollView {
                EmptyTape(title: T("result.none.title"), message: analysis.tip.isEmpty ? T("result.none.body") : analysis.tip)
                    .padding(.top, 24)
                Button(T("result.none.retake"), action: onRetake)
                    .buttonStyle(FangPrimaryButtonStyle())
                    .padding(FangStyle.gutter)
            }
        }
    }

    /// Solange die Art nicht bestätigt ist, steht der Vorschlag aus dem Foto oben in der Auswahl.
    private var suggestion: (name: String, confirm: () -> Void)? {
        guard chosenSpecies == nil else { return nil }
        return (name: analysis.species.commonName, confirm: { setSpecies(analysis.fishSpecies) })
    }

    private var measurePage: some View {
        MeasurePage(picture: figure, estimate: analysis.lengthInfo,
                    start: measure.typed > 0 ? measure.typed : (analysis.lengthInfo.best ?? 0),
                    minSize: outcome.rule?.minSizeCm ?? 0,
                    secondTitle: analysis.lengthInfo.best == nil ? T("measure.none") : T("measure.asEstimate"),
                    onApply: { value in
                        Haptics.success()
                        withAnimation {
                            measure.typed = value
                            measure.isOn = true
                            measuring = false
                        }
                    },
                    onSecond: {
                        measure.isOn = false
                        save()
                    },
                    onBack: { withAnimation { measuring = false } })
    }

    /// Der Moment nach dem Speichern: nur der Fang, beim Rekord mit dem bisherigen darunter.
    private var savedMoment: some View {
        SavedMoment(photo: image, species: species, name: speciesName, info: lengthInfo,
                    isRecord: newRecord, isFirst: measure.isMeasured && chosenSpecies != nil && previous == nil,
                    previous: previous, shareCard: shareCard, onDone: { onDone(true) })
    }

    // MARK: Karte

    /// Das Foto reicht bis unter die Uhr, das Kreuz liegt darauf. Bei sehr großer Schrift ist das Foto niedriger, dort verdeckte es den
    /// Kopf des Fischs: Dann steht es in der Kopfzeile darüber.
    private var floats: Bool { !typeSize.isAccessibilitySize }

    private var card: some View {
        FangActionPage(bleeds: floats, moreTitle: T("result.more")) {
            VStack(alignment: .leading, spacing: 0) {
                top
                facts.padding(.horizontal, FangStyle.gutter)
            }
        } actions: {
            actions
        } more: {
            extras
                .padding(.horizontal, FangStyle.gutter)
        }
        .overlay(alignment: .topLeading) {
            if floats {
                FangCircleButton(symbol: "xmark", label: T("common.close"), onPhoto: true) { onDone(false) }
                    .padding(.leading, 14)
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            if !floats {
                FangHeader(title: T("result.title"), symbol: "xmark", label: T("common.close")) { onDone(false) }
                    .background(FangStyle.paper.ignoresSafeArea(edges: .top))
            }
        }
    }

    /// Am Lineal liegt immer die Zeichnung der Art, das Foto bleibt ein Foto.
    private var figure: FishPicture { .drawing(.of(species)) }
    private var minSize: Double { outcome.rule?.minSizeCm ?? 0 }

    /// Das Schonmaß steht mit Worten am Lineal, dann braucht das Urteil es nicht zu wiederholen. Ein Entnahmefenster steht immer dabei.
    private var showsMinimum: Bool {
        guard minSize > 0, outcome.rule?.maxSizeCm == nil else { return false }
        return CardLayout(picture: figure, info: lengthInfo, minSize: minSize, height: tapeHeight).plan.label != .none
    }

    private var photoHeight: CGFloat {
        if typeSize.isAccessibilitySize { return 156 }
        return lengthInfo.best == nil ? 264 : (isTight ? 158 : 190)
    }

    /// Auf üblichen iPhones Foto und Lineal etwas niedriger, damit „Ins Fangbuch“ ohne Rollen ganz zu sehen ist.
    private var isTight: Bool { UIScreen.main.bounds.height < 900 }
    /// Geschätzt stehen zwei Zeilen mehr auf der Karte.
    private var tapeHeight: CGFloat { isTight && lengthInfo.span != nil ? CardLayout.standard - 34 : CardLayout.standard }

    @ViewBuilder private var top: some View {
        Color.clear
            .frame(height: photoHeight)
            .frame(maxWidth: .infinity)
            .overlay { Image(uiImage: image).resizable().scaledToFill() }
            .clipped()
            .overlay(alignment: .top) {
                // Uhr und Netzanzeige bleiben über dem Foto lesbar, hell wie dunkel.
                if floats {
                    LinearGradient(colors: [FangStyle.paper.opacity(0.85), FangStyle.paper.opacity(0)], startPoint: .top, endPoint: .bottom)
                        .frame(height: 90)
                }
            }
            .accessibilityHidden(true)
            .overlay(alignment: .bottomTrailing) {
                if isDemo, floats { demoNote.padding(.trailing, 12).padding(.bottom, 8) }
            }
        if isDemo, !floats { demoNote.padding(.horizontal, FangStyle.gutter - 10).padding(.vertical, 6) }
        if lengthInfo.best != nil {
            if typeSize.isAccessibilitySize {
                HangingHero(picture: figure, info: lengthInfo, minSize: minSize, height: 210, numberSize: lengthInfo.span == nil ? 72 : 44)
            } else {
                HangingCard(picture: figure, info: lengthInfo, minSize: minSize, height: tapeHeight,
                            note: LengthLabel(lengthInfo).word,
                            action: offersMeasure ? { openMeasure() } : nil) { speciesHead }
            }
        }
    }

    /// Auf eigenem Grund: direkt über einem Foto war der Hinweis kaum zu lesen.
    private var demoNote: some View {
        Text(CoreText.current("demo.pill"))
            .font(FangStyle.font(13, .semibold))
            .foregroundStyle(FangStyle.warn)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Capsule().fill(FangStyle.paper))
    }

    private var facts: some View {
        let large = typeSize.isAccessibilitySize
        let text = VerdictText(outcome: outcome, species: species, region: region, length: lengthInfo, date: now)
        return VStack(alignment: .leading, spacing: 0) {
            if large || lengthInfo.best == nil { speciesAndLength.padding(.top, 10) }
            VerdictBlock(text: text, hidesSize: lengthInfo.best != nil && !large && showsMinimum) { showsRule = true }
                .padding(.top, isTight ? 8 : 14)
                .animation(reduceMotion ? nil : .easeInOut, value: outcome.verdict)
            Rectangle().fill(FangStyle.hairline).frame(height: 1).padding(.top, 12)
            entryRow
            FateSwitch(released: Binding(get: { released }, set: { released = $0; releaseTouched = true }))
                .padding(.top, large ? 14 : 8)
            if !released, !clear {
                Text(T("result.log.keepWarning"))
                    .font(FangStyle.font(15, .semibold))
                    .foregroundStyle(FangStyle.bad)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
        }
        .onChange(of: clear) { _, new in
            if !releaseTouched { released = !new }
        }
    }

    /// Art und woher sie kommt, mit dem Weg zur Berichtigung.
    private var speciesHead: some View {
        Button { pickingSpecies = true } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(speciesName)
                    .font(FangStyle.font(26, .semibold))
                    .foregroundStyle(FangStyle.ink)
                    // Neben dem Fisch ist nur eine Zeile Platz, dort wird ein langer Name kleiner.
                    .wholeWords(speciesName, lines: typeSize.isAccessibilitySize || lengthInfo.best == nil ? 2 : 1)
                quiet(chosenSpecies == nil ? T("confidence.\(analysis.species.confidence)") : T("confidence.confirmed"), 13)
                Text(T("result.species.other"))
                    .font(FangStyle.font(15, .semibold))
                    .foregroundStyle(FangStyle.chartreuse)
                    .padding(.vertical, 8)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("result.species.change"))
    }

    /// Bei großer Schrift und ohne Länge stehen Art und Länge untereinander statt neben dem Fisch.
    private var speciesAndLength: some View {
        VStack(alignment: .leading, spacing: 0) {
            speciesHead
            if lengthInfo.best == nil {
                quiet(T("length.none") + ". " + T("length.noReference"), 15).padding(.top, 2)
            } else {
                quiet(LengthLabel(lengthInfo).word, 15)
            }
            if offersMeasure { FangLink(title: T("result.measure.action")) { openMeasure() } }
        }
    }

    private func quiet(_ text: String, _ size: CGFloat) -> some View {
        Text(text)
            .font(FangStyle.font(size))
            .foregroundStyle(FangStyle.sub)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Ist „Nachmessen“ schon der volle Knopf unten, steht es am Fisch nicht noch einmal.
    private var offersMeasure: Bool { !Self.asksForMeasure(outcome, length: lengthInfo) }

    private var entryRow: some View {
        let place = CatchTable.list(water, bait == .other ? "" : bait.title)
        return Button { editingEntry = true } label: {
            FangRow(title: place.isEmpty ? T("entry.empty") : place, ruled: false) {
                FangChange(word: T("water.at.change"))
            }
        }
        .buttonStyle(.plain)
    }

    /// Ein voller Knopf für den nächsten Schritt; ist Nachmessen dran, bleibt Speichern der leise Weg.
    @ViewBuilder private var actions: some View {
        if Self.asksForMeasure(outcome, length: lengthInfo) {
            Button(T("result.measure.action"), action: openMeasure).buttonStyle(FangPrimaryButtonStyle())
            Button(T("result.save.short"), action: save).buttonStyle(FangTextButtonStyle())
        } else {
            Button(T("result.save.short"), action: save).buttonStyle(FangPrimaryButtonStyle())
        }
    }

    // MARK: Unter dem Knopf: Merkmale, Verwechslungsarten, Umgang

    private var extras: some View {
        VStack(alignment: .leading, spacing: 24) {
            if chosenSpecies == nil {
                VStack(alignment: .leading, spacing: 8) {
                    FangLabel(T("result.features"), ruled: true)
                    if !analysis.features.isEmpty {
                        Text(analysis.features.joined(separator: ", ")).font(FangStyle.font(17))
                    }
                    if !analysis.species.latinName.isEmpty {
                        Text(analysis.species.latinName).font(FangStyle.font(15)).italic().foregroundStyle(FangStyle.sub)
                    }
                    FangLink(title: T("result.species.confirm")) { setSpecies(analysis.fishSpecies) }
                }
                if !analysis.alternatives.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        FangLabel(T("result.alternatives.title"), ruled: true)
                        ForEach(analysis.alternatives, id: \.self) { alternativeRow($0) }
                    }
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                if !measure.isMeasured, !analysis.sizeBasis.isEmpty {
                    Text(analysis.sizeBasis).foregroundStyle(FangStyle.sub)
                }
                if !analysis.handling.isEmpty { Text(analysis.handling) }
                if !analysis.funFact.isEmpty { Text(analysis.funFact).foregroundStyle(FangStyle.sub) }
                if !analysis.tip.isEmpty { Text(analysis.tip).foregroundStyle(FangStyle.sub) }
                Text(T("result.estimate")).foregroundStyle(FangStyle.sub)
            }
            .font(FangStyle.font(15))
        }
        .foregroundStyle(FangStyle.ink)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func alternativeRow(_ alternative: AlternativeSpecies) -> some View {
        let alt = FishSpecies(rawValue: alternative.speciesID) ?? .other
        return Button { setSpecies(alt) } label: {
            HStack(alignment: .center, spacing: 12) {
                if !typeSize.isAccessibilitySize { FishThumb(picture: .drawing(.of(alt))) }
                VStack(alignment: .leading, spacing: 0) {
                    Text(alternative.name).font(FangStyle.font(17))
                    if !alternative.difference.isEmpty {
                        Text(alternative.difference).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .foregroundStyle(FangStyle.ink)
            .padding(.vertical, 10)
            .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(alt == .other)
    }

    /// Bei „knapp“ und „Länge unklar“ ist Nachmessen der Hauptknopf (reine Logik, getestet).
    static func asksForMeasure(_ verdict: Verdict) -> Bool {
        verdict == .measure || verdict == .borderline
    }

    /// Dazu ein unbelegter Tabellenwert mit Schonmaß: Ohne eigene Messung lässt sich auch amtlich nichts vergleichen. Wer schon
    /// gemessen hat, wird nicht noch einmal darum gebeten, und liegt die ganze Spanne über dem Schonmaß, drängt nichts mehr.
    static func asksForMeasure(_ outcome: RuleOutcome, length: LengthInfo) -> Bool {
        if case .measured = length { return false }
        if VerdictText.isAboveByGuess(outcome, length: length) { return false }
        if asksForMeasure(outcome.verdict) { return true }
        return outcome.unproven && outcome.verdict == .notVerified && outcome.rule?.minSizeCm != nil
    }

    // MARK: Fangkarte zum Teilen (Foto, Länge und Tag, ohne Ort)

    @MainActor
    private func renderShareCard(_ item: Catch) -> Image? {
        let renderer = ImageRenderer(content: ShareCardView(photo: image, name: item.displaySpecies,
                                                            info: item.shownLength, date: item.date))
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
        released = !clear
        prepareShot()
    }

    /// Bildschirmfotos: `-shotOpen measured` (selbst gemessen), `short` (gemessen, unter dem Schonmaß), `measure` (Seite „Nachmessen“), `saved` (neuer Rekord, ohne Frage nach
    /// dem Standort).
    private func prepareShot() {
        #if DEBUG
        switch ScreenshotSupport.shotOpen {
        case "measured":
            bait = .spinner
            measure = MeasureDraft(isOn: true, typed: analysis.lengthCm)
            released = !clear
        case "short":
            measure = MeasureDraft(isOn: true, typed: 23)
            chosenSpecies = analysis.fishSpecies
            released = !clear
        case "measure":
            measuring = true
        case "saved":
            measure = MeasureDraft(isOn: true, typed: analysis.lengthCm)
            chosenSpecies = analysis.fishSpecies
            released = true
            save(withWeather: false)
        default:
            break
        }
        #endif
    }

    private func openMeasure() {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { measuring = true }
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
        // Beim Rekord kommt das Signal am Ende der Bewegung (`SavedMoment`).
        if !record { Haptics.success() }
        shareCard = renderShareCard(item)
        withAnimation(.easeInOut(duration: 0.35)) {
            saved = true
            newRecord = record
        }
        core.notePositiveMoment()
        Achievements.evaluate(context: context, badges: badges, newRecord: record)
    }

    /// Fang aus dem Ergebnis: Als gemessen gilt nur eine selbst bestätigte Zahl (`MeasureDraft`), nie die Schätzung (getestet).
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

/// Bild der Fangkarte zum Teilen: das eigene Foto, Länge, Name Zahl und Datum.
/// Gewässer und Ort stehen bewusst nicht darauf.
struct ShareCardView: View {
    let photo: UIImage
    let name: String
    let info: LengthInfo
    let date: Date

    var body: some View {
        let day = date.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: FangLanguage.locale))
        VStack(alignment: .leading, spacing: 0) {
            Color.clear.frame(width: 360, height: 270)
                .overlay { Image(uiImage: photo).resizable().scaledToFill() }
                .clipped()
            VStack(alignment: .leading, spacing: 2) {
                if info.best != nil {
                    BigNumber(number: LengthLabel(info).number, unit: T("table.cm"))
                    Text(LengthLabel(info).word).font(.system(size: 15)).foregroundStyle(FangStyle.sub)
                }
                Text(name).font(.system(size: 22, weight: .semibold)).foregroundStyle(FangStyle.ink)
                Text(day + ". " + T("share.footer")).font(.system(size: 13)).foregroundStyle(FangStyle.sub)
            }
            .padding(20)
        }
        .frame(width: 360, alignment: .leading)
        .background(Color.white)
        .environment(\.colorScheme, .light)
        .environment(\.dynamicTypeSize, .large)
    }
}
