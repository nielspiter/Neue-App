import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis „Fangkarte“: oben die Antwort, darunter das eigene Foto als Hauptbild, mit Strichen an Maul und Schwanzende und dem Schonmaß als
/// Linie darin, dann Art und Länge. Nur wo im Foto nichts abzulesen ist, liegt stattdessen die Zeichnung am Lineal (`HangingCard`).
/// Unter der Antwort steht genau eine Zeile. Unter Foto und Name folgt immer sichtbar der Vorbehalt der Quelle mit „Beim Amt prüfen“, dann
/// Gewässer und Köder und der Verbleib, direkt umschaltbar.
/// Antippen des Namens ändert die Art (`SpeciesSheet`), Antippen der Zahl misst nach; bei einer Schätzung steht „Nachmessen“ als Knopf da.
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
    /// Kamera oder Mediathek: Nur bei der Kamera sind Zeit, Ort und Wetter von jetzt richtig.
    var origin: PhotoOrigin = .camera
    /// Aufnahmezeit eines Kamerafotos; `nil` = eben.
    var shotTime: ShotClock.Time?
    let onRetake: () -> Void
    /// Kein Fisch erkannt: mit genau diesem Foto von Hand eintragen.
    let onManual: () -> Void
    /// Schließen; `true`, wenn der Fang gespeichert wurde.
    let onDone: (Bool) -> Void

    /// Bisherige oder neue Gestaltung (nur in Testversionen wählbar).
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @AppStorage(ClubRules.storageKey) private var clubRaw = ""
    @State private var measure = MeasureDraft()
    /// Auf „Nachmessen“ eingetippt, dann zurück, ohne zu bestätigen: steht dort wieder, zählt aber nie als Messung.
    @State private var openLength: Double?
    /// Köder beim Öffnen der Karte, um eine eigene Wahl zu erkennen.
    @State private var startBait: Bait = .other
    @State private var asksDiscard = false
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
    /// Blatt zur Art offen: Foto, Bestätigen, Merkmale, Verwechslung, Umgang.
    @State private var checksSpecies = false
    @State private var editingEntry = false
    /// Große Schrift: Höhe von Zahl und Antwort unter dem Foto.
    @State private var answerHeight: CGFloat = 0
    @State private var showsRule = false
    @State private var shareCard: Image?
    /// Zeitpunkt des Fangs: bleibt stehen, auch wenn die Karte über Mitternacht offen ist. Bei einem Foto aus der Mediathek die
    /// Aufnahmezeit oder die Antwort des Nutzers.
    @State private var moment = CatchMoment.open(FangClock.now)
    /// Zeit eines Mediathek-Fotos noch unbekannt: Blatt `WhenSheet`.
    @State private var asksWhen = false
    @State private var editsWhen = false
    private var now: Date { moment.date }

    private var species: FishSpecies { chosenSpecies ?? analysis.fishSpecies }
    private var speciesName: String {
        guard let chosenSpecies, chosenSpecies != analysis.fishSpecies else { return analysis.speciesName }
        return chosenSpecies.title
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
            } else if isBold {
                boldCard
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
        .guardsInput(hasInput && !saved, asking: $asksDiscard) { onDone(false) }
        .sheet(isPresented: $checksSpecies) {
            SpeciesSheet(image: image, analysis: analysis, name: speciesName, isConfirmed: chosenSpecies != nil,
                         showsBasis: !measure.isMeasured, selection: Binding(get: { species }, set: { setSpecies($0) }))
        }
        .sheet(isPresented: $editingEntry) {
            EntrySheet(water: $water, bait: $bait, rig: $rig, note: $note, released: isBold ? fate : nil,
                       warning: !released && !clear ? T("result.log.keepWarning") : nil)
        }
        .sheet(isPresented: $asksWhen) { WhenSheet(onDone: setMoment) }
        .sheet(isPresented: $showsRule) { RuleSheet(species: outcome.lookalike ?? species, region: $region, water: water) }
    }

    @ViewBuilder private var nothingFound: some View {
        if isBold {
            BoldNoFish(image: image, tip: analysis.tip, region: region, onRetake: onRetake, onManual: onManual) { onDone(false) }
        } else {
            classicNothingFound
        }
    }

    private var classicNothingFound: some View {
        VStack(spacing: 0) {
            FangHeader(title: T("result.title"), symbol: "xmark", label: T("common.close")) { onDone(false) }
            ScrollView {
                EmptyTape(title: T("result.none.title"), message: analysis.tip.isEmpty ? T("result.none.body") : analysis.tip)
                    .padding(.top, 24)
                VStack(spacing: 4) {
                    Button(T("result.none.retake"), action: onRetake).buttonStyle(FangPrimaryButtonStyle())
                    // Der Fisch liegt da, auch wenn die Auswertung ihn nicht sieht: Schonmaß und Schonzeit gibt es auch so.
                    Button(T("manual.fromPhoto"), action: onManual).buttonStyle(FangTextButtonStyle())
                }
                .padding(FangStyle.gutter)
            }
        }
    }

    private var measurePage: some View {
        MeasurePage(picture: figure, estimate: analysis.lengthInfo,
                    // Leer, bis jemand selbst gemessen hat: Die Schätzung steht nur daneben, sonst würde ein Fingertipp sie zum Messwert machen.
                    start: Self.measureStart(measure, open: openLength),
                    minSize: outcome.rule?.minSizeCm ?? 0,
                    secondTitle: analysis.lengthInfo.best == nil ? T("measure.none") : T("measure.asEstimate"),
                    onApply: { value in
                        Haptics.success()
                        withAnimation(FangMotion.quick) {
                            measure.typed = value
                            measure.isOn = true
                            openLength = nil
                            measuring = false
                        }
                    },
                    onSecond: {
                        measure.isOn = false
                        save()
                    },
                    onBack: { value in
                        openLength = value > 0 ? value : nil
                        withAnimation(FangMotion.quick) { measuring = false }
                    })
    }

    /// Der Moment nach dem Speichern: nur der Fang, beim Rekord mit dem bisherigen darunter.
    private var savedMoment: some View {
        SavedMoment(photo: image, species: species, name: isDoubtful ? T("species.unconfirmed", speciesName) : speciesName, info: lengthInfo,
                    isRecord: newRecord, isFirst: measure.isMeasured && chosenSpecies != nil && previous == nil,
                    previous: previous, shareCard: shareCard, onDone: { onDone(true) })
    }

    // MARK: Neue Gestaltung

    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    private var isSmall: Bool { FangScreen.bounds.height < 700 }

    /// Foto mit Balken, darunter Länge, Art und Regel (`BoldCatchPage`). Das Urteil rechnet weiter nur `RuleCheck`.
    private var boldCard: some View {
        let outcome = self.outcome
        let text = verdictText
        let judged: FishSpecies = outcome.lookalike ?? species
        return BoldCatchPage(image: image, ends: analysis.ends?.checked, info: lengthInfo,
                             gauge: CatchGauge(outcome: outcome, club: club, length: lengthInfo),
                             species: judged == .other ? speciesName : judged.title,
                             isSettled: text.mark == .passes, isArea: outcome.verdict == .checkArea,
                             onClose: { if hasInput { asksDiscard = true } else { onDone(false) } }) {
            boldWords(outcome, text)
        } more: {
            if outcome.needsSpecies {
                Text(T("species.notAll"))
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                    .padding(.bottom, 20)
            }
        } actions: {
            boldActions(outcome)
        }
        .onChange(of: clear) { _, new in
            if !releaseTouched { released = !new }
        }
    }

    /// Ist nur die Art offen, fragt die Seite danach, statt ein Urteil zu zeigen. Jedes andere Urteil steht zuerst da.
    private func boldWords(_ outcome: RuleOutcome, _ text: VerdictText) -> some View {
        let showsAnswer: Bool = outcome.verdict != .confirmSpecies
        let notes: [String] = text.notes.filter { !showsAnswer || $0 != text.under }
        return VStack(alignment: .leading, spacing: 0) {
            if showsAnswer {
                VerdictBlock(text: text, part: .answer) { showsRule = true }
                    .padding(.top, isSmall ? 10 : 16)
                    .animation(reduceMotion ? nil : .easeInOut, value: outcome.verdict)
            }
            BoldLength(info: lengthInfo, onMeasure: offersMeasure ? { openMeasure() } : nil)
                .padding(.top, showsAnswer || isSmall ? 6 : 12)
            boldSpecies(asks: Self.asksForSpecies(outcome))
                .padding(.top, isSmall ? 8 : 14)
            ForEach(notes, id: \.self) { BoldNotice(text: $0).padding(.top, isSmall ? 4 : 8) }
            boldFacts(outcome, text, showsAnswer: showsAnswer)
                .padding(.top, isSmall ? 10 : 16)
        }
    }

    /// „Bachforelle, stimmt das?“, bei Zweifel zwei bis drei Arten zur Wahl, danach die Art selbst.
    @ViewBuilder private func boldSpecies(asks: Bool) -> some View {
        if isDoubtful {
            boldQuestion(T("species.choice.title"), isOpen: asks)
            ForEach(SpeciesChoice.list(for: analysis)) { choiceRow($0) }
            FangLink(title: T("result.species.edit")) { checksSpecies = true }
        } else if asks {
            boldQuestion(T("result.ask", speciesName), isOpen: true)
        } else {
            speciesHead
        }
    }

    /// `isOpen`: Die Regel hängt an der Antwort. Ein Verbot gilt auch ohne sie, dann steht der Satz nicht da.
    private func boldQuestion(_ title: String, isOpen: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(FangStyle.font(isSmall ? 20 : 24, .semibold))
                .foregroundStyle(FangStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if isOpen {
                Text(T("verdict.confirmSpecies.short"))
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if isDemo { demoNote }
        }
    }

    /// Schonzeit, Gewässer mit Verbleib und die Quelle mit dem Weg zum Amt.
    @ViewBuilder private func boldFacts(_ outcome: RuleOutcome, _ text: VerdictText, showsAnswer: Bool) -> some View {
        let season = CatchSeasonLine(outcome: outcome, text: text)
        // Auf dem kleinsten iPhone steht die Schonzeit vor der Quelle im selben Absatz; läuft sie gerade, immer in eigener Zeile.
        let joins: Bool = isSmall && !large && season?.isRunning == false
        let lead: [String?] = [text.today, joins ? season?.sentence : nil]
        VStack(alignment: .leading, spacing: 0) {
            if let season, !joins { boldSeason(season) }
            Button { editingEntry = true } label: {
                BoldFactRow(title: place.isEmpty ? T("entry.empty") : place,
                            value: T(released ? "result.log.released" : "result.log.kept"), hasChevron: true)
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("water.at.change"))
            keepWarning.padding(.bottom, released || clear ? 0 : 8)
            if origin != .camera || !moment.isHere {
                Rectangle().fill(FangStyle.hairline).frame(height: 1)
                whenRow
            }
            Rectangle().fill(FangStyle.hairline).frame(height: 1)
            // Bei sehr großer Schrift steht die Quelle schon bei der Antwort, dann folgt nur der Weg zum Amt.
            boldSource(lead: lead.compactMap { $0 }, source: large && showsAnswer ? nil : text.source)
                .padding(.top, isSmall ? 8 : 12)
        }
    }

    @ViewBuilder private func boldSeason(_ season: CatchSeasonLine) -> some View {
        if let dates = season.dates {
            BoldFactRow(title: T("result.rules.season"), value: dates, valueTint: season.isRunning ? FangStyle.bad : FangStyle.sub,
                        isStrong: season.isRunning)
                .accessibilityElement(children: .combine)
        } else {
            Text(season.sentence)
                .font(FangStyle.font(17))
                .foregroundStyle(FangStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .overlay(alignment: .top) { Rectangle().fill(FangStyle.hairline).frame(height: 1) }
        }
    }

    /// „… verglichen am …, ohne Gewähr. Beim Amt prüfen“. Der ganze Absatz öffnet die Regel.
    private func boldSource(lead: [String], source: String?) -> some View {
        let first: Text = Text(verbatim: lead.map { $0 + ". " }.joined()).foregroundColor(FangStyle.ink)
        let ended: String = source.map { $0.hasSuffix(".") ? $0 + " " : $0 + ". " } ?? ""
        let origin: Text = Text(verbatim: ended).foregroundColor(FangStyle.sub)
        let link: Text = Text(verbatim: T("verdict.rule").glued).foregroundColor(FangStyle.chartreuse).fontWeight(.semibold)
        let whole: Text = first + origin + link
        return Button { showsRule = true } label: {
            whole
                .font(FangStyle.font(15))
                .lineSpacing(1)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("verdict.rule"))
    }

    /// Ein voller Knopf für den nächsten Schritt, darunter „Andere Art“ und „Ins Fangbuch“.
    @ViewBuilder private func boldActions(_ outcome: RuleOutcome) -> some View {
        let asksSpecies: Bool = Self.asksForSpecies(outcome)
        let asksMeasure: Bool = Self.asksForMeasure(outcome, length: lengthInfo)
        if asksSpecies {
            // Immer über das Art-Blatt: Dort steht vor dem Bestätigen, dass die App nicht alle geschützten Arten kennt.
            Button(T("verdict.confirmSpecies")) { checksSpecies = true }.buttonStyle(FangPrimaryButtonStyle())
        } else if asksMeasure {
            Button(T("result.measure.action"), action: openMeasure).buttonStyle(FangPrimaryButtonStyle())
        } else {
            Button(T("result.save.short"), action: save).buttonStyle(FangPrimaryButtonStyle())
        }
        if asksSpecies || asksMeasure {
            FangStack(spacing: large ? 0 : 12) {
                Button(T("result.species.other")) { checksSpecies = true }.buttonStyle(FangTextButtonStyle())
                Button(T("result.save.short"), action: save).buttonStyle(FangTextButtonStyle())
            }
        }
    }

    // MARK: Karte

    private var large: Bool { typeSize.isAccessibilitySize }

    /// Zuerst die Antwort, daneben das Kreuz; beides bleibt beim Rollen stehen. Darunter liegt das Foto frei, nichts verdeckt den Fisch
    /// oder das Maßband. Bei großer Schrift steht oben die Art, die Antwort folgt unter der Zahl.
    private var card: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                if large { nameButton.padding(.trailing, 56) } else { answer(inset: 56).padding(.top, 12).padding(.bottom, 16) }
            }
            .overlay(alignment: .topTrailing) {
                FangCircleButton(symbol: "xmark", label: T("common.close")) { if hasInput { asksDiscard = true } else { onDone(false) } }
                    .padding(.trailing, FangStyle.gutter)
                    .padding(.top, 4)
            }
            FangActionPage(holds: true) {
                VStack(alignment: .leading, spacing: 0) {
                    picture
                    if large { largeTop } else { top }
                    facts.padding(.horizontal, FangStyle.gutter)
                }
            } actions: {
                actions
            } more: {
                EmptyView()
            }
        }
    }

    /// Maul und Schwanzende, wenn das Foto selbst misst: beide bekannt, beide im Ausschnitt, und eine Länge steht fest.
    private var measuredEnds: FishEnds? {
        guard lengthInfo.best != nil, let ends = analysis.ends else { return nil }
        let box = CGSize(width: FangScreen.bounds.width, height: heroHeight)
        return PhotoFrame.shows(ends, image: image.size, box: box) ? ends : nil
    }

    /// Das Foto über den Worten. Misst es selbst, steht es bei üblicher Schrift schon in `top`.
    @ViewBuilder private var picture: some View {
        if let ends = measuredEnds {
            if large {
                FoldPhoto(image: image, ends: ends, usual: heroHeight, least: 110, below: answerHeight,
                          minimum: PhotoMinimum(info: lengthInfo, minSize: minSize), span: PhotoFrame.spanShares(lengthInfo))
            }
        } else if large {
            FoldPhoto(image: image, ends: analysis.ends, usual: photoHeight, least: 72, below: answerHeight)
        } else {
            MeasuredPhoto(image: image, ends: analysis.ends, height: photoHeight)
        }
    }

    /// So hoch, dass Fisch und Maßband eines Querformats ganz zu sehen sind und „Ins Fangbuch“ ohne Rollen dasteht.
    private var heroHeight: CGFloat {
        if large { return 230 }
        let screen = FangScreen.bounds.height
        let usual: CGFloat = lengthInfo.span == nil ? 244 : 218
        // Bei einer Schätzung höchstens 220: Darunter bleiben Art, Länge und der Umschalter ganz sichtbar. Fisch und Maßband sind auch so
        // ganz im Bild, es fällt nur Rand weg.
        if screen >= 855 { return lengthInfo.span == nil ? usual + min(screen - 855, 60) : 220 }
        return max(usual - max(852 - screen, 0), 170)
    }

    /// Am Lineal liegt immer die Zeichnung der Art, das Foto bleibt ein Foto.
    private var figure: FishPicture { .drawing(.of(species)) }
    private var minSize: Double { outcome.rule?.minSizeCm ?? 0 }

    /// Das Schonmaß steht mit Worten am Lineal, dann braucht das Urteil es nicht zu wiederholen. Ein Entnahmefenster steht immer dabei.
    private var showsMinimum: Bool {
        guard !large, lengthInfo.best != nil, minSize > 0, outcome.rule?.maxSizeCm == nil else { return false }
        if let ends = measuredEnds { return showsMinimumLine(ends) }
        return CardLayout(picture: figure, info: lengthInfo, minSize: minSize, height: tapeHeight).plan.label != .none
    }

    /// Steht die Linie des Schonmaßes im Foto? Nicht, wenn die Schätzung es berührt oder sie neben dem Bild läge.
    private func showsMinimumLine(_ ends: FishEnds) -> Bool {
        guard let minimum = PhotoMinimum(info: lengthInfo, minSize: minSize) else { return false }
        let box = CGSize(width: FangScreen.bounds.width, height: heroHeight)
        let frame = PhotoFrame.rect(image: image.size, box: box, ends: ends)
        return PhotoFrame.minimumLine(ends, share: minimum.share, in: frame, box: box) != nil
    }

    /// Unter dem Schonmaß steht die Zahl unter dem Lineal: Foto und Lineal sind dann etwas niedriger, damit „Ins Fangbuch“ ohne Rollen
    /// ganz zu sehen ist.
    private var isBelow: Bool { TapeMath.isBelow(lengthInfo, minSize: minSize) }
    private var tapeHeight: CGFloat {
        if FangScreen.bounds.height < 700 { return 200 }
        return isBelow ? 184 : (lengthInfo.span == nil ? 240 : 220)
    }

    private var photoHeight: CGFloat {
        if large { return 144 }
        // Ohne Länge gibt es nichts zu messen, dann ist das Foto das Bild.
        if lengthInfo.best == nil { return 262 }
        // So hoch, dass Fisch und Maßband ganz zu sehen sind und „Ins Fangbuch“ ohne Rollen dasteht.
        let usual: CGFloat = isBelow ? 133 : (lengthInfo.span == nil ? 152 : 130)
        let screen = FangScreen.bounds.height
        if screen >= 855 { return usual + min(screen - 855, 60) }
        // Auf kleinen iPhones gibt das Foto nach, damit „Ins Fangbuch“ seinen festen Platz behält.
        return max(usual - max(852 - screen, 0), 110)
    }

    private var verdictText: VerdictText {
        VerdictText(outcome: outcome, species: species, region: region, length: lengthInfo, date: now)
    }

    /// Das Foto mit dem Schonmaß darin, darunter Art und Länge; sonst der Fisch am Lineal.
    @ViewBuilder private var top: some View {
        if lengthInfo.best == nil {
            Rectangle().fill(FangStyle.hairline).frame(height: 1).padding(.horizontal, FangStyle.gutter)
            VStack(alignment: .leading, spacing: 0) {
                speciesHead
                noLength
            }
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 12)
            .padding(.bottom, 8)
        } else if let ends = measuredEnds {
            MeasuredHero(image: image, ends: ends, info: lengthInfo, minSize: minSize, height: heroHeight, note: lengthNote,
                         action: { openMeasure() }, tapsNumber: tapsNumber, noteTint: FangStyle.ink) { speciesHead }
        } else {
            HangingCard(picture: figure, info: lengthInfo, minSize: minSize, height: tapeHeight, note: lengthNote,
                        action: { openMeasure() }, tapsNumber: tapsNumber, noteTint: FangStyle.ink) { speciesHead }
        }
    }

    /// Große Schrift: die Art neben dem Kreuz.
    private var nameButton: some View {
        Button { checksSpecies = true } label: {
            Text(speciesName)
                .font(FangStyle.font(26, .semibold))
                .foregroundStyle(FangStyle.ink)
                .wholeWords(speciesName, lines: 1)
                .padding(.leading, FangStyle.gutter)
                .padding(.vertical, 4)
                .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("result.species.change"))
    }

    /// Große Schrift: Foto, Messung und Antwort stehen im ersten Bild, der Rest folgt beim Rollen.
    @ViewBuilder private var largeTop: some View {
        VStack(alignment: .leading, spacing: 0) {
            largeNumber
            // Knapp, damit „Selbst gemessen“ noch ganz über der festen Leiste steht; halbe Zeilen blendet sie aus. Bis hierher, samt der
            // Quelle, steht alles im ersten Bild: Reicht der Platz nicht, gibt das Foto nach (`FoldPhoto`).
            answer().padding(.top, 6).padding(.bottom, 4)
        }
        .readsHeight($answerHeight)
        VStack(alignment: .leading, spacing: 0) {
            if lengthInfo.best == nil { noLength } else {
                quiet(LengthLabel(lengthInfo).word, 15)
                if offersMeasure { FangLink(title: T("result.measure.action")) { openMeasure() } }
            }
            quiet(originLine, 15).padding(.top, 10)
            FangLink(title: T("result.species.other")) { checksSpecies = true }
            if isDemo { demoNote.padding(.top, 6) }
        }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.bottom, 10)
    }

    @ViewBuilder private var largeNumber: some View {
        if measuredEnds != nil {
            BigNumber(number: LengthLabel(lengthInfo).number, unit: T("table.cm"), size: lengthInfo.span == nil ? 72 : 52)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(HangingFish.spoken(lengthInfo, minSize: minSize))
                .padding(.horizontal, FangStyle.gutter)
                .padding(.top, 6)
        } else if lengthInfo.best != nil {
            HangingHero(picture: figure, info: lengthInfo, minSize: minSize, height: 250, numberSize: lengthInfo.span == nil ? 60 : 44)
        }
    }

    /// `inset`: Platz, den die erste Zeile rechts für das Kreuz lässt.
    private func answer(inset: CGFloat = 0) -> some View {
        VerdictBlock(text: verdictText, part: .answer, inset: inset) { showsRule = true }
            .padding(.horizontal, FangStyle.gutter)
            .animation(reduceMotion ? nil : .easeInOut, value: outcome.verdict)
    }

    /// Nachmessen durch Tippen auf die Zahl. Nur eine Schätzung ohne vollen Knopf unten hat den Knopf unter der Zahl.
    private var tapsNumber: Bool { lengthInfo.span == nil || !offersMeasure }

    @ViewBuilder private var noLength: some View {
        quiet(T("length.none") + ". " + T("length.noReference"), 15)
        if offersMeasure { FangLink(title: T("result.measure.action")) { openMeasure() } }
    }

    /// Woher die Länge kommt. Dass die Art aus dem Foto stammt, steht schon darüber, darum genügt „Geschätzt“.
    private var lengthNote: String {
        guard LengthLabel(lengthInfo).origin == .estimated else { return LengthLabel(lengthInfo).word }
        let word = T("length.estimated.word")
        return word.prefix(1).localizedUppercase + word.dropFirst()
    }

    private var speciesOrigin: String {
        chosenSpecies == nil ? T("confidence.\(analysis.species.confidence)") : T("confidence.confirmed")
    }

    private var isDoubtful: Bool { SpeciesChoice.isDoubtful(analysis, chosen: chosenSpecies) }

    /// Unter dem Namen: woher die Art kommt, bei Zweifel gleich mit der zweiten Möglichkeit.
    private var originLine: String {
        guard isDoubtful, let other = SpeciesChoice.list(for: analysis).dropFirst().first else { return speciesOrigin }
        return T("species.choice.maybe", other.name)
    }

    /// Bei Zweifel: zwei bis drei Arten mit Merkmal zur Wahl; Antippen bestätigt die Art.
    private var speciesChoices: some View {
        VStack(alignment: .leading, spacing: 0) {
            FangLabel(T("species.choice.title"), ruled: true)
            ForEach(SpeciesChoice.list(for: analysis)) { choiceRow($0) }
            FangLink(title: T("result.species.edit")) { checksSpecies = true }
        }
        .padding(.top, 12)
    }

    private func choiceRow(_ choice: SpeciesChoice) -> some View {
        Button {
            // Eine Art außerhalb der Liste lässt sich nicht wählen; dafür das Blatt zur Art.
            if choice.species == .other, choice.name != analysis.speciesName { checksSpecies = true } else { setSpecies(choice.species) }
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(choice.name).font(FangStyle.font(17, .semibold)).foregroundStyle(FangStyle.ink)
                if !choice.trait.isEmpty {
                    Text(choice.trait).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var demoNote: some View {
        Text(CoreText.current("demo.pill"))
            .font(FangStyle.font(15, .semibold))
            .foregroundStyle(FangStyle.warn)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Schonzeit mit Datum und der Weg zum Amt, darunter Gewässer, Köder und der Verbleib.
    private var facts: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isDoubtful { speciesChoices }
            VerdictBlock(text: verdictText, hidesSize: showsMinimum, part: .facts) { showsRule = true }
                .padding(.top, large ? 0 : 8)
            Rectangle().fill(FangStyle.hairline).frame(height: 1).padding(.top, 4)
            entryRow
            if origin != .camera || !moment.isHere { whenRow }
            FateSwitch(released: fate).padding(.top, 12)
            keepWarning
        }
        .onChange(of: clear) { _, new in
            if !releaseTouched { released = !new }
        }
    }

    private var fate: Binding<Bool> { Binding(get: { released }, set: { released = $0; releaseTouched = true }) }

    /// „Entnommen“, obwohl nach der Tabelle etwas dagegen spricht.
    @ViewBuilder private var keepWarning: some View {
        if !released, !clear {
            Text(T("result.log.keepWarning"))
                .font(FangStyle.font(15, .semibold))
                .foregroundStyle(FangStyle.bad)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        }
    }

    /// Nur bei einem Foto aus der Mediathek oder einem später ausgewerteten: Tag und Uhrzeit des Fangs, änderbar, und woher sie stammen.
    private var whenRow: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { withAnimation(FangMotion.quick) { editsWhen.toggle() } } label: {
                FangRow(title: CatchTable.whenText(now, calendar: clock), minHeight: 44, ruled: false) {
                    if large { FangChange(word: T("water.at.change")) } else { FangChevron(symbol: editsWhen ? "chevron.up" : "chevron.down") }
                }
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("water.at.change"))
            if moment.source == .photo { quiet(photoPlace == nil ? T("when.photo") : T("when.photo.place"), 15, FangStyle.ink) }
            if origin == .camera, !moment.isOpen { quiet(T("when.placeUnknown"), 15, FangStyle.ink) }
            if editsWhen {
                DatePicker(T("detail.date"), selection: Binding(get: { now }, set: { moment = CatchMoment(date: $0, source: .user) }),
                           in: ...max(FangClock.now, now))
                    .localTime(clock)
                    .font(FangStyle.font(17))
                    .tint(FangStyle.chartreuse)
                    .padding(.vertical, 4)
            }
        }
        .padding(.bottom, 6)
    }

    private var photoPlace: PhotoStamp.Place? {
        guard case .library(let stamp) = origin else { return nil }
        return CatchMoment.place(from: stamp, for: now)
    }

    private var stamp: PhotoStamp? {
        guard case .library(let stamp) = origin else { return nil }
        return stamp
    }
    private var clock: Calendar { WaterTime.calendar(stamp: stamp, date: now, region: region) }

    private func setMoment(_ new: CatchMoment) {
        moment = new
        if new.isHere, water.isEmpty { water = defaultWater }
        if !releaseTouched { released = !clear }
    }

    private var place: String { CatchTable.list(water, bait == .other ? "" : bait.title) }

    /// Die Art; Antippen öffnet alles zu ihr, der kleine Stift zeigt es. Woher sie kommt, steht nur da, solange die Bestimmung nicht sicher
    /// ist; sonst auf dem Blatt.
    private var speciesHead: some View {
        Button { checksSpecies = true } label: {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(speciesName)
                        .font(FangStyle.font(28, .semibold))
                        .foregroundStyle(FangStyle.ink)
                        // Neben dem Fisch ist nur eine Zeile Platz, dort wird ein langer Name kleiner.
                        .wholeWords(speciesName, lines: lengthInfo.best == nil ? 2 : 1)
                    EditMark()
                }
                if isDoubtful { quiet(originLine, 15, FangStyle.ink) }
                if isDemo { demoNote }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .topLeading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(CatchTable.list(T("result.species.change"), speciesName, originLine))
    }

    private func quiet(_ text: String, _ size: CGFloat, _ tint: Color = FangStyle.sub) -> some View {
        Text(text)
            .font(FangStyle.font(size))
            .foregroundStyle(tint)
            .fixedSize(horizontal: false, vertical: true)
            .wholeLines(size)
    }

    /// Ist „Nachmessen“ schon der volle Knopf unten, steht es am Fisch nicht noch einmal.
    private var offersMeasure: Bool { !Self.asksForMeasure(outcome, length: lengthInfo) }

    private var entryRow: some View {
        Button { editingEntry = true } label: {
            FangRow(title: place.isEmpty ? T("entry.empty") : place, minHeight: 44, ruled: false) {
                // Ein leiser Pfeil wie in der Zeile darüber; bei großer Schrift, wo es keinen Pfeil gibt, das Wort.
                if large { FangChange(word: T("water.at.change")) } else { FangChevron() }
            }
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("water.at.change"))
    }

    /// Ein voller Knopf für den nächsten Schritt; ist Nachmessen dran, bleibt Speichern der leise Weg.
    @ViewBuilder private var actions: some View {
        if Self.asksForSpecies(outcome) {
            Button(T("verdict.confirmSpecies")) { checksSpecies = true }.buttonStyle(FangPrimaryButtonStyle())
            Button(T("result.save.short"), action: save).buttonStyle(FangTextButtonStyle())
        } else if Self.asksForMeasure(outcome, length: lengthInfo) {
            Button(T("result.measure.action"), action: openMeasure).buttonStyle(FangPrimaryButtonStyle())
            Button(T("result.save.short"), action: save).buttonStyle(FangTextButtonStyle())
        } else {
            Button(T("result.save.short"), action: save).buttonStyle(FangPrimaryButtonStyle())
        }
    }

    /// Hängt das Urteil an der unbestätigten Art, ist „Art bestätigen“ der Hauptknopf (reine Logik, getestet).
    static func asksForSpecies(_ outcome: RuleOutcome) -> Bool {
        outcome.needsSpecies && (outcome.verdict == .confirmSpecies || outcome.verdict == .notVerified || outcome.lookalike != nil)
    }

    /// Startwert der Seite „Nachmessen“: die zuletzt eingetippte Zahl, die eigene Messung oder nichts, nie die Schätzung (reine Logik, getestet).
    static func measureStart(_ measure: MeasureDraft, open: Double? = nil) -> Double { max(open ?? measure.typed, 0) }

    /// Hat jemand an der Karte schon etwas eingetragen? Dann fragt das Kreuz. Wer nur nachsieht, ob der Fisch mit darf, schließt ohne Frage.
    private var hasInput: Bool {
        let typed: [String] = [water == defaultWater ? "" : water, rig, note]
        let chose: Bool = releaseTouched || bait != startBait || moment.source == .user
        return Self.hasInput(species: chosenSpecies != nil, lengthCm: max(measure.typed, openLength ?? 0), chose: chose, texts: typed)
    }

    /// Vorbelegtes und die Bestimmung selbst zählen nicht (reine Logik, getestet).
    static func hasInput(species: Bool, lengthCm: Double, chose: Bool, texts: [String]) -> Bool {
        if species || lengthCm > 0 || chose { return true }
        return texts.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    /// Ein Beispiel ist kein eigener Fang und kommt nie ins Fangbuch, außer in den gestellten Bildschirmfotos (reine Logik, getestet).
    /// Ohne bekannte Fangzeit auch nicht: Sonst rechnete die Schonzeit mit heute.
    static func canSave(_ analysis: CatchAnalysis, isDemo: Bool, isShot: Bool, moment: CatchMoment? = nil) -> Bool {
        analysis.isUsable && (!isDemo || isShot) && moment?.isOpen != true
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
                                                            info: item.shownLength, date: item.date, clock: item.clock))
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
        if let known = CatchMoment.known(origin, now: FangClock.now, shot: shotTime) { moment = known } else if analysis.isUsable { asksWhen = true }
        // Das zuletzt benutzte Gewässer passt nur zu einem Fang von eben.
        if moment.isHere { water = defaultWater }
        let usual: Bait = Bait(rawValue: defaultBait) ?? profile.orderedBaits.first ?? .other
        bait = usual
        startBait = usual
        released = !clear
        prepareShot()
    }

    /// Bildschirmfotos: `-shotOpen measured` (selbst gemessen), `short` (gemessen, unter dem Schonmaß), `measure` (Seite „Nachmessen“), `species` (Blatt zur Art), `saved` (neuer Rekord, ohne Frage nach
    /// dem Standort).
    private func prepareShot() {
        #if DEBUG
        switch ScreenshotSupport.shotOpen {
        case "measured":
            bait = .spinner
            measure = MeasureDraft(isOn: true, typed: analysis.lengthCm)
            chosenSpecies = analysis.fishSpecies
            released = !clear
        case "short":
            measure = MeasureDraft(isOn: true, typed: analysis.lengthCm)
            chosenSpecies = analysis.fishSpecies
            released = !clear
        case "measure":
            measuring = true
        case "species":
            checksSpecies = true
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
        withAnimation(FangMotion.quick) { chosenSpecies = new }
    }

    private func save() { save(withWeather: true) }

    private func save(withWeather: Bool) {
        guard !saved else { return }
        guard Self.canSave(analysis, isDemo: isDemo, isShot: ScreenshotSupport.showsExample, moment: moment) else {
            if moment.isOpen { asksWhen = true }
            return
        }
        let existing = (try? context.fetch(FetchDescriptor<Catch>())) ?? []
        let item = Self.makeCatch(analysis: analysis, chosen: chosenSpecies, name: speciesName, region: region, measure: measure,
                                  bait: bait, rig: rig, water: water, note: note, released: released,
                                  photo: ImagePrep.thumbnailJPEG(image), date: now)
        item.store(photoPlace: photoPlace, zone: stamp?.zone)
        let record = item.countsAsRecord && chosenSpecies != nil
            && CatchInsights.isNewRecord(species: item.speciesName, lengthCm: item.lengthCm, among: existing)
        previous = SavedMoment.previousRecord(of: item.speciesName, in: existing)
        do {
            try CatchStore.add(item, to: context)
        } catch {
            saveFailed = true
            return
        }
        if withWeather, moment.isHere(at: FangClock.now) {
            Task { @MainActor in
                await CatchWeather.attach(to: item, in: context)
                CatchStore.keepChanges(in: context)
            }
        }
        let trimmed = water.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty, moment.isHere { defaultWater = trimmed }
        defaultBait = bait.rawValue
        // Beim Rekord kommt das Signal am Ende der Bewegung (`SavedMoment`).
        if !record { Haptics.success() }
        shareCard = renderShareCard(item)
        withAnimation(FangMotion.quick) {
            saved = true
            newRecord = record
        }
        core.notePositiveMoment()
        Achievements.evaluate(context: context, badges: badges, newRecord: record)
        // Der Rekord hat hier schon seinen Moment am Lineal, das Abzeichen dafür feiert ihn nicht ein zweites Mal.
        if badges.justUnlocked?.id == "record" { badges.justUnlocked = nil }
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

/// Alles zur Art auf einem Blatt, eine Stufe unter der Fangkarte: das Foto groß, bestätigen oder ändern, Verwechslungsarten, Merkmale und Umgang.
struct SpeciesSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage
    let analysis: CatchAnalysis
    let name: String
    let isConfirmed: Bool
    /// Woran die Länge geschätzt ist; nach eigener Messung nicht mehr wichtig.
    let showsBasis: Bool
    @Binding var selection: FishSpecies
    @State private var picking = false

    var body: some View {
        VStack(spacing: 0) {
            FangHeader(closing: name) { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .overlay { if let ends = analysis.ends { EndMarks(ends: ends).clipped() } }
                        .frame(maxWidth: .infinity, maxHeight: 280)
                        .accessibilityLabel(name)
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(spacing: 10) {
                            if !isConfirmed {
                                Button(T("result.species.confirm.named", analysis.speciesName)) { choose(analysis.fishSpecies) }
                                    .buttonStyle(FangPrimaryButtonStyle())
                            }
                            Button(T("result.species.edit")) { picking = true }.buttonStyle(FangOutlineButtonStyle())
                        }
                        if !isConfirmed { suggestion }
                        Text(T("species.notAll"))
                            .font(FangStyle.font(15))
                            .fixedSize(horizontal: false, vertical: true)
                        handling
                    }
                    .padding(.horizontal, FangStyle.gutter)
                }
                .padding(.top, 8)
                .padding(.bottom, 24)
                .foregroundStyle(FangStyle.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.top, 10)
        .fangBackground()
        .sheet(isPresented: $picking) { SpeciesPicker(selection: Binding(get: { selection }, set: { choose($0) })) }
    }

    private func choose(_ species: FishSpecies) {
        selection = species
        dismiss()
    }

    /// Woran die Art erkannt ist und womit sie zu verwechseln wäre.
    @ViewBuilder private var suggestion: some View {
        Text(T("confidence.\(analysis.species.confidence)"))
            .font(FangStyle.font(15))
            .foregroundStyle(FangStyle.sub)
            .fixedSize(horizontal: false, vertical: true)
        if !analysis.alternatives.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                FangLabel(T("result.alternatives.title"), ruled: true)
                ForEach(analysis.alternatives, id: \.self) { alternativeRow($0) }
            }
        }
        if !analysis.features.isEmpty || !analysis.species.latinName.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                FangLabel(T("result.features"), ruled: true)
                if !analysis.features.isEmpty {
                    Text(analysis.features.joined(separator: ", ")).font(FangStyle.font(17))
                }
                if !analysis.species.latinName.isEmpty {
                    Text(analysis.species.latinName).font(FangStyle.font(15)).italic().foregroundStyle(FangStyle.sub)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var handling: some View {
        VStack(alignment: .leading, spacing: 8) {
            if showsBasis, !analysis.sizeBasis.isEmpty {
                Text(analysis.sizeBasis).foregroundStyle(FangStyle.sub)
            }
            if !analysis.handling.isEmpty { Text(analysis.handling) }
            if !analysis.funFact.isEmpty { Text(analysis.funFact).foregroundStyle(FangStyle.sub) }
            if !analysis.tip.isEmpty { Text(analysis.tip).foregroundStyle(FangStyle.sub) }
            Text(T("result.estimate")).foregroundStyle(FangStyle.sub)
        }
        .font(FangStyle.font(15))
        .fixedSize(horizontal: false, vertical: true)
    }

    private func alternativeRow(_ alternative: AlternativeSpecies) -> some View {
        let alt = alternative.fish
        return Button { choose(alt) } label: {
            HStack(alignment: .center, spacing: 12) {
                if !typeSize.isAccessibilitySize { FishThumb(picture: .drawing(.of(alt))) }
                VStack(alignment: .leading, spacing: 0) {
                    Text(alt == .other ? alternative.name : alt.title).font(FangStyle.font(17))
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
}

/// Bild der Fangkarte zum Teilen: das eigene Foto, Länge, Name Zahl und Datum.
/// Gewässer und Ort stehen bewusst nicht darauf.
struct ShareCardView: View {
    let photo: UIImage
    let name: String
    let info: LengthInfo
    let date: Date
    var clock: Calendar = WaterTime.central

    var body: some View {
        let day = date.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: FangLanguage.locale).local(clock))
        VStack(alignment: .leading, spacing: 0) {
            // Drei zu zwei wie ein Querformat: Maul und Schwanz bleiben im Bild.
            Color.clear.frame(width: 360, height: 240)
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
