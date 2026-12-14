import SwiftUI
import SwiftData
import PhotoCore

/// Befund nach dem Foto: Was ist es, wie dringend, wie groß, warum, was tue ich jetzt.
struct FindingResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let images: [UIImage]
    /// Als Zustand gehalten, damit eine nachgemessene Fläche sofort zählt und mitgespeichert wird.
    @State private var analysis: MoldAnalysis
    let isDemo: Bool
    /// Stelle, die erneut fotografiert wurde (Nachkontrolle), sonst nil.
    let target: Spot?
    /// Beim ersten Start vor dem Foto gewählter Raum: im Blatt „Stelle speichern“ vorgewählt.
    let presetRoom: Room?
    let onRetake: () -> Void
    let question: String?
    let asksLeft: Int
    let onAsk: (String) -> Void
    /// Schließen; mit der gespeicherten Stelle, wenn eine angelegt oder ergänzt wurde.
    let onDone: (Spot?) -> Void

    @State private var showSave = false
    @State private var showMeasure = false

    init(images: [UIImage], analysis: MoldAnalysis, isDemo: Bool, target: Spot?, presetRoom: Room? = nil,
         onRetake: @escaping () -> Void,
         question: String? = nil, asksLeft: Int = 0, onAsk: @escaping (String) -> Void = { _ in },
         onDone: @escaping (Spot?) -> Void) {
        self.question = question
        self.asksLeft = asksLeft
        self.onAsk = onAsk
        self.images = images
        _analysis = State(initialValue: analysis)
        self.isDemo = isDemo
        self.target = target
        self.presetRoom = presetRoom
        self.onRetake = onRetake
        self.onDone = onDone
    }

    private var sensitive: Bool { AppRecipe.isSensitive }
    private var urgency: Urgency { Rules.urgency(analysis, sensitive: sensitive) }
    private var needsPro: Bool { Rules.needsProfessional(analysis, sensitive: sensitive) }
    private var diyAllowed: Bool { Rules.diyRemovalAllowed(analysis, sensitive: sensitive) }
    private var ranked: [CauseCheck.Ranked] {
        CauseCheck.rank(ai: analysis.causes, answers: target?.causeAnswers ?? [:])
    }

    /// Offene Blöcke des Befunds. „Gesundheit und Fachbetrieb“ startet offen (Sicherheitsgrenze sofort sichtbar), die übrigen zu.
    @State private var openBlocks: Set<String> = ["health"]

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notRecognised }
            }
            .wandBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(nil) }
                }
            }
            .sheet(isPresented: $showMeasure) {
                MeasureSheet { width, height in
                    analysis.setMeasured(widthCm: width, heightCm: height)
                    Haptics.success()
                }
                .presentationDetents([.medium])
            }
            .sheet(isPresented: $showSave) {
                SaveSpotSheet(analysis: analysis, presetRoom: presetRoom) { room, label, existing in
                    showSave = false
                    save(into: existing, room: room, label: label)
                }
                .presentationDetents([.large])
            }
        }
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            if let image = images.first {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: 160, height: 160)
                    .clipShape(RoundedRectangle(cornerRadius: Style.corner))
                    .accessibilityHidden(true)
            }
            Text(T("result.none.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.chalkPrimary)
        }
        .padding(28)
    }

    /// Grundstil Kreidekreis, Entwurf „Protokollblatt mit Hauptsatz (Runde 2)“: Hauptsatz oben, Stempel mit Stufe,
    /// Sicherheit in Worten, nummerierte Schritte, gestrichelte Box „Auch möglich“, Grenzen in normaler Schrift.
    /// Einzelheiten (Ursachen, Größe, Gesundheit und Fachbetrieb) bleiben darunter aufklappbar.
    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                if let question, !analysis.answer.isEmpty {
                    AnswerCard(question: question, answer: analysis.answer)
                }
                if !analysis.missingPhoto.isEmpty && !isDemo {
                    VStack(alignment: .leading, spacing: 8) {
                        Label(analysis.missingPhoto, systemImage: "camera.badge.ellipsis")
                            .font(Style.text(15, relativeTo: .subheadline, bold: true))
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("result.missing.retake"), action: onRetake)
                            .font(Style.heading(15, relativeTo: .subheadline))
                            .tint(Style.accent)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(RoundedRectangle(cornerRadius: Style.corner).strokeBorder(Style.line, lineWidth: Style.stroke))
                }
                if !analysis.immediateSteps.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        MonoLabel(text: T("result.today"))
                        NumberedList(items: analysis.immediateSteps)
                    }
                }
                if showsAlternatives { alternativesBox }
                // Grenzen in normaler Schrift (nicht klein gedruckt).
                Text(T("result.limits"))
                    .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if !ranked.isEmpty {
                    FoldBlock(id: "see", title: T("block.see"), systemImage: "eye", open: $openBlocks) {
                        causeCard
                    }
                }
                if target?.latest != nil || analysis.areaCm2 > 0 || analysis.moldLikely {
                    FoldBlock(id: "size", title: T("block.size"), systemImage: "ruler", open: $openBlocks) {
                        if let target, let previous = target.latest {
                            CompareCard(previous: previous, nowImage: images.first, nowArea: analysis.areaCm2, nowMeasured: analysis.isMeasured)
                        }
                        if analysis.areaCm2 > 0 || analysis.moldLikely {
                            ReportCard(title: T("result.area")) {
                                if analysis.areaCm2 > 0 { AreaMeter(areaCm2: analysis.areaCm2, measured: analysis.isMeasured) }
                                Button { showMeasure = true } label: {
                                    Label(analysis.isMeasured ? T("measure.again") : T("measure.open"), systemImage: "ruler")
                                }
                                .font(theme.font(.footnote, weight: .semibold))
                                .tint(Style.accent)
                            }
                        }
                    }
                }
                FoldBlock(id: "health", title: T("block.health"), systemImage: "cross.case", open: $openBlocks) {
                    healthCard
                    decisionCard
                    if AppRecipe.isTenant && !analysis.tenantNote.isEmpty {
                        ReportCard(title: T("result.tenant")) {
                            Text(analysis.tenantNote).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                            Text(T("result.tenant.legal")).font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                    }
                }
                if !analysis.note.isEmpty {
                    Label(analysis.note, systemImage: "info.circle")
                        .font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                }
                if !isDemo {
                    AskCard(asksLeft: asksLeft, suggestions: [T("ask.suggest.1"), T("ask.suggest.2"), T("ask.suggest.3")], onAsk: onAsk)
                }
                if isDemo { DemoPill() }
                Text(T("result.rules", Rules.asOf)).font(Style.label(11, relativeTo: .caption2)).foregroundStyle(Style.mute)
            }
            .padding(.horizontal, Style.gutter)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    /// Schimmel steht im Raum (Hauptantwort oder Verdacht): dann gehört der Satz zum Geruch in die Box „Auch möglich“.
    private var moldInPlay: Bool { analysis.moldLikely || analysis.kind == .mold }
    private var showsAlternatives: Bool { !analysis.alternatives.isEmpty || moldInPlay }

    /// Ort und Datum oben wie auf einem Protokollblatt: „Bad · Fensterlaibung · 14.12.“
    private var placeLine: String {
        let place = target?.title ?? presetRoom?.title ?? T("result.lab.new")
        return T("result.lab", place, Date.now.formatted(.dateTime.day().month(.defaultDigits).locale(AppLanguage.locale)))
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            MonoLabel(text: placeLine)
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    // Hauptsatz: nie als Tatsache, und gleich dazu, dass ein Foto allein nicht reicht.
                    Text(headline)
                        .font(Style.display(24, relativeTo: .title2))
                        .foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("result.head.sub"))
                        .font(Style.text(16)).foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if let image = images.first {
                    ChalkPhoto(photo: nil, image: image, kind: analysis.kind, width: 88, height: 88)
                        .padding(.top, 4)
                }
            }
            if !analysis.finding.title.isEmpty && analysis.finding.title != headline {
                Text(analysis.finding.title)
                    .font(Style.heading(17)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            UrgencyLine(level: urgency, reason: Rules.urgencyReason(analysis, sensitive: sensitive))
                .padding(.top, 2)
            (Text(T("result.certainty.lead")) + Text(T("certainty.\(confidenceLevel)")).bold())
                .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            if !analysis.finding.summary.isEmpty {
                Text(analysis.finding.summary).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !analysis.finding.look.isEmpty {
                Label(analysis.finding.look, systemImage: "eye")
                    .font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 4)
    }

    /// Hauptsatz: bei Schimmel(-verdacht) „Die Flecken könnten Schimmel sein.“, sonst die Art mit Vorbehalt.
    private var headline: String {
        moldInPlay ? T("result.head.mold") : verdict
    }

    private var confidenceLevel: String {
        ["low", "medium", "high"].contains(analysis.confidence) ? analysis.confidence : "medium"
    }

    /// „Wahrscheinlich Schimmel“, „Feuchtefleck“ usw.: Art und Sicherheit in einem Satzteil.
    private var verdict: String {
        let kind = analysis.moldLikely ? FindingKind.mold : analysis.kind
        if kind == .other { return analysis.finding.title.isEmpty ? kind.suspectedTitle : analysis.finding.title }
        // Nie als Tatsache: „Verdacht auf Schimmel“, bei schlechtem Bild mit Bitte um genaueren Blick.
        return confidenceLevel == "low" ? T("verdict.low", kind.suspectedTitle) : kind.suspectedTitle
    }

    /// Gestrichelte Box „Auch möglich“: zweite Erklärung mit dem Merkmal, an dem man den Unterschied selbst erkennt.
    /// Bei Schimmelverdacht immer mit dem Satz, dass fehlender Geruch Schimmel nicht ausschließt.
    private var alternativesBox: some View {
        VStack(alignment: .leading, spacing: 6) {
            MonoLabel(text: T("result.alt.title"), tint: Style.ink)
            ForEach(analysis.alternatives, id: \.self) { item in
                (Text(item.findingKind.title).bold() + Text(": ") + Text(item.tellApart))
                    .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if moldInPlay {
                Text(T("result.alt.smell"))
                    .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !analysis.alternatives.isEmpty {
                Text(T("result.alternatives.note")).font(Style.text(13, relativeTo: .footnote)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(
            RoundedRectangle(cornerRadius: Style.corner)
                .strokeBorder(Style.ink, style: StrokeStyle(lineWidth: Style.stroke, dash: [4, 3]))
        )
        .accessibilityElement(children: .combine)
    }

    private var causeCard: some View {
        ReportCard(title: T("result.causes")) {
            CauseBars(ranked: ranked)
            if let top = ranked.first {
                Divider()
                Text(T("result.whatHelps")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary)
                Text(top.cause.fix).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
            }
            if let reason = analysis.causes.max(by: { $0.likelihood < $1.likelihood })?.reason, !reason.isEmpty {
                Label(reason, systemImage: "text.magnifyingglass")
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(target == nil ? T("result.causes.next") : T("result.causes.withCheck"))
                .font(theme.font(.caption)).foregroundStyle(.secondary)
        }
    }

    private var healthCard: some View {
        ReportCard(title: T("result.health"), tint: sensitive && analysis.moldLikely ? Style.bad : nil) {
            if !analysis.healthNote.isEmpty {
                Text(analysis.healthNote).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
            }
            if sensitive && analysis.moldLikely {
                Label(T("result.health.sensitive"), systemImage: "person.2.badge.gearshape.fill")
                    .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(Style.bad)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("result.health.legal")).font(theme.font(.caption)).foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var decisionCard: some View {
        if needsPro {
            ReportCard(title: T("result.pro"), tint: Style.bad) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "person.crop.circle.badge.checkmark")
                        .font(.system(size: 28)).foregroundStyle(Style.bad)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(analysis.professional.trade.isEmpty ? T("result.pro.default") : analysis.professional.trade)
                            .font(theme.heading(.headline))
                        Text(proReason).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if !analysis.removal.avoid.isEmpty {
                    Divider()
                    Text(T("result.avoid")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary)
                    BulletList(items: analysis.removal.avoid, symbol: "xmark", tint: Style.bad)
                }
            }
        } else if diyAllowed {
            ReportCard(title: T("result.remove")) {
                Text(T("result.remove.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                NumberedList(items: analysis.removal.steps)
                if !analysis.removal.materials.isEmpty {
                    Divider()
                    Text(T("result.materials")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary)
                    BulletList(items: analysis.removal.materials, symbol: "bag")
                }
                if !analysis.removal.avoid.isEmpty {
                    Divider()
                    Text(T("result.avoid")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary)
                    BulletList(items: analysis.removal.avoid, symbol: "xmark", tint: Style.bad)
                }
            }
        } else if !analysis.removal.avoid.isEmpty {
            ReportCard(title: T("result.avoid")) {
                BulletList(items: analysis.removal.avoid, symbol: "xmark", tint: Style.bad)
            }
        }
    }

    /// Begründung: zuerst die Regel der App (Fläche, Personen), sonst die der KI.
    private var proReason: String {
        if analysis.areaCm2 >= Rules.proAreaCm2 { return T("result.pro.area") }
        if analysis.mayExceedAreaLimit { return T("result.pro.areaMaybe") }
        if sensitive && analysis.moldLikely { return T("result.pro.sensitive") }
        if !analysis.professional.reason.isEmpty { return analysis.professional.reason }
        return T("result.pro.body")
    }

    private var actions: some View {
        VStack(spacing: 8) {
            if let target {
                Button { save(into: target, room: target.room, label: target.label) } label: {
                    Label(T("result.cta.addTo", target.title), systemImage: "photo.stack.fill")
                        .lineLimit(1)
                }
                .buttonStyle(.chalkPrimary)
            } else {
                Button { showSave = true } label: { Label(T("result.cta.save"), systemImage: "mappin.and.ellipse") }
                    .buttonStyle(.chalkPrimary)
                Text(T("result.cta.save.sub")).font(Style.text(13, relativeTo: .caption)).foregroundStyle(Style.mute)
            }
        }
        .padding(.horizontal, Style.gutter)
        .padding(.vertical, 10)
        .background(Style.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Hairline() }
    }

    /// Speichert das Foto als neue Stelle oder im Verlauf einer bestehenden.
    private func save(into existing: Spot?, room: Room, label: String) {
        Haptics.success()
        let spot: Spot
        if let existing {
            spot = existing
        } else {
            spot = Spot(room: room, label: label.trimmingCharacters(in: .whitespacesAndNewlines), kind: analysis.kind)
            context.insert(spot)
        }
        let check = SpotCheck(analysis: analysis, photo: images.first.flatMap(ImagePrep.thumbnailJPEG))
        context.insert(check)
        check.spot = spot
        spot.kindRaw = analysis.kind.rawValue
        spot.resolvedAt = nil
        let days = Rules.recheckDays(analysis, sensitive: sensitive)
        let due = Calendar.current.date(byAdding: .day, value: days, to: .now) ?? .now
        spot.nextCheckAt = due
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        let readings = (try? context.fetchCount(FetchDescriptor<ClimateReading>())) ?? 0
        Achievements.evaluate(spots: all, readings: readings, badges: badges)
        core.notePositiveMoment()
        let title = spot.title
        let id = "wandklar.recheck.\(spot.id.uuidString)"
        Task {
            guard await Reminders.requestPermission() else { return }
            Reminders.cancel([id])
            await Reminders.scheduleOnce(id: id, afterDays: days, hour: 18, title: "Wandklar", body: T("rem.recheck", title))
        }
        onDone(spot)
    }
}

/// Vorher und jetzt: nebeneinander und übereinander mit Schieber, dazu die Entwicklung der Fläche mit Herkunft.
struct CompareCard: View {
    @Environment(\.theme) private var theme
    let beforeTitle: String
    let beforeImage: UIImage?
    let beforeArea: Double
    let beforeMeasured: Bool
    let afterTitle: String
    let afterImage: UIImage?
    let afterArea: Double
    let afterMeasured: Bool

    /// Neues Foto beim Befund gegen das letzte Foto der Stelle.
    init(previous: SpotCheck, nowImage: UIImage?, nowArea: Double, nowMeasured: Bool = false) {
        beforeTitle = previous.date.formatted(date: .abbreviated, time: .omitted)
        beforeImage = previous.photo.flatMap(UIImage.init(data:))
        beforeArea = previous.areaCm2
        beforeMeasured = previous.isMeasured
        afterTitle = T("result.compare.now")
        afterImage = nowImage
        afterArea = nowArea
        afterMeasured = nowMeasured
    }

    /// Zwei gespeicherte Fotos einer Stelle.
    init(before: SpotCheck, after: SpotCheck) {
        beforeTitle = before.date.formatted(date: .abbreviated, time: .omitted)
        beforeImage = before.photo.flatMap(UIImage.init(data:))
        beforeArea = before.areaCm2
        beforeMeasured = before.isMeasured
        afterTitle = after.date.formatted(date: .abbreviated, time: .omitted)
        afterImage = after.photo.flatMap(UIImage.init(data:))
        afterArea = after.areaCm2
        afterMeasured = after.isMeasured
    }

    private var trend: Growth.Trend {
        Growth.trend(previous: beforeArea, latest: afterArea, previousMeasured: beforeMeasured, latestMeasured: afterMeasured)
    }

    var body: some View {
        ReportCard(title: T("result.compare")) {
            CompareSlider(before: beforeImage, after: afterImage, beforeTitle: beforeTitle, afterTitle: afterTitle)
            HStack(alignment: .top, spacing: 10) {
                column(title: beforeTitle, area: beforeArea, measured: beforeMeasured)
                Image(systemName: "arrow.right").foregroundStyle(.secondary).accessibilityHidden(true)
                column(title: afterTitle, area: afterArea, measured: afterMeasured)
            }
            HStack {
                TrendTag(trend: trend)
                Spacer()
                if let change = Growth.percentChange(previous: beforeArea, latest: afterArea,
                                                      previousMeasured: beforeMeasured, latestMeasured: afterMeasured) {
                    Text(change > 0 ? "+\(change) %" : "\(change) %")
                        .font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
                }
            }
            Text(trend == .notComparable ? T("result.compare.mixed") : T("result.compare.note"))
                .font(theme.font(.caption)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func column(title: String, area: Double, measured: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(theme.font(.caption, weight: .semibold))
            Text(AreaText.label(area, measured: measured))
                .font(theme.font(.caption)).foregroundStyle(.secondary).monospacedDigit()
            Text(measured ? T("area.source.self") : T("area.source.photo"))
                .font(theme.font(.caption2)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Altes und neues Foto übereinander; der Schieber gibt nach rechts mehr vom neuen Foto frei.
struct CompareSlider: View {
    @Environment(\.theme) private var theme
    let before: UIImage?
    let after: UIImage?
    let beforeTitle: String
    let afterTitle: String
    @State private var split: Double = 0.5

    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    picture(before, size: geo.size)
                    picture(after, size: geo.size)
                        .mask(alignment: .trailing) {
                            Rectangle().frame(width: geo.size.width * (1 - split))
                        }
                    Rectangle().fill(Style.chalk).frame(width: 2)
                        .offset(x: geo.size.width * split - 1)
                }
                .overlay(alignment: .topLeading) { tag(beforeTitle).padding(8) }
                .overlay(alignment: .topTrailing) { tag(afterTitle).padding(8) }
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                    split = min(1, max(0, value.location.x / max(1, geo.size.width)))
                })
            }
            .frame(height: 220)
            .clipShape(RoundedRectangle(cornerRadius: Style.corner))
            .accessibilityHidden(true)
            Slider(value: $split, in: 0...1)
                .tint(Style.accent)
                .accessibilityLabel(T("compare.slider"))
        }
    }

    /// Beide Fotos füllen dieselbe feste Fläche, damit der Schieber genau an derselben Stelle der Wand trennt.
    private func picture(_ image: UIImage?, size: CGSize) -> some View {
        Group {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: size.width, height: size.height)
            } else {
                theme.accent.opacity(0.12)
            }
        }
        .frame(width: size.width, height: size.height)
        .clipped()
    }

    private func tag(_ text: String) -> some View {
        Text(text).font(theme.font(.caption2, weight: .bold)).foregroundStyle(.white)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 4))
    }
}

/// Wo ist die Stelle? Raum wählen, kurz benennen oder zu einer bestehenden Stelle hinzufügen.
struct SaveSpotSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Spot> { $0.resolvedAt == nil }, sort: \Spot.createdAt, order: .reverse) private var openSpots: [Spot]

    let analysis: MoldAnalysis
    let onSave: (Room, String, Spot?) -> Void

    @State private var room: Room
    @State private var label = ""

    init(analysis: MoldAnalysis, presetRoom: Room? = nil, onSave: @escaping (Room, String, Spot?) -> Void) {
        self.analysis = analysis
        self.onSave = onSave
        _room = State(initialValue: presetRoom ?? .bedroom)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ReportLabel(text: T("save.room"))
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(Room.allCases) { item in
                            Button { room = item; Haptics.tick() } label: {
                                Label(item.title, systemImage: item.symbol)
                                    .font(theme.font(.subheadline, weight: room == item ? .bold : .regular))
                                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                    .padding(.horizontal, 12)
                                    .foregroundStyle(room == item ? Style.onAccent : Style.ink)
                                    .background(
                                        RoundedRectangle(cornerRadius: Style.corner)
                                            .fill(room == item ? Style.accent : Color.clear)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: Style.corner)
                                            .strokeBorder(room == item ? Style.accent : Style.ink, lineWidth: Style.stroke)
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(room == item ? .isSelected : [])
                        }
                    }
                    ReportLabel(text: T("save.label"))
                    TextField(T("save.label.placeholder"), text: $label)
                        .textFieldStyle(.roundedBorder)
                        .font(theme.font(.body))
                    Button { onSave(room, label, nil) } label: { Label(T("save.cta"), systemImage: "mappin.and.ellipse") }
                        .buttonStyle(.chalkPrimary)
                    if !openSpots.isEmpty {
                        ReportLabel(text: T("save.existing")).padding(.top, 8)
                        Text(T("save.existing.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        ForEach(openSpots) { spot in
                            Button { onSave(spot.room, spot.label, spot) } label: { SpotRow(spot: spot) }
                                .buttonStyle(.plain)
                        }
                    }
                }
                .padding(20)
            }
            .wandBackground()
            .navigationTitle(T("save.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
    }
}

/// Aufklappbarer Block des Befunds (Kopfzeile mit Symbol, Titel und Pfeil).
struct FoldBlock<Content: View>: View {
    @Environment(\.theme) private var theme
    let id: String
    let title: String
    let systemImage: String
    @Binding var open: Set<String>
    @ViewBuilder let content: () -> Content

    private var isOpen: Bool { open.contains(id) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    if isOpen { open.remove(id) } else { open.insert(id) }
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: systemImage).font(.system(size: 15, weight: .semibold)).frame(width: 22)
                        .foregroundStyle(Style.accent)
                        .accessibilityHidden(true)
                    Text(title).font(Style.heading(17)).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down").font(.caption.weight(.bold))
                        .rotationEffect(.degrees(isOpen ? 180 : 0)).accessibilityHidden(true)
                }
                .foregroundStyle(Style.ink)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .top) { Hairline() }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(isOpen ? T("a11y.expanded") : T("a11y.collapsed"))
            if isOpen {
                content()
            }
        }
    }
}
