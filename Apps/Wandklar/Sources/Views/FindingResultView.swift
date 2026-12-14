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
    let onRetake: () -> Void
    let question: String?
    let asksLeft: Int
    let onAsk: (String) -> Void
    /// Schließen; mit der gespeicherten Stelle, wenn eine angelegt oder ergänzt wurde.
    let onDone: (Spot?) -> Void

    @State private var showSave = false
    @State private var showMeasure = false

    init(images: [UIImage], analysis: MoldAnalysis, isDemo: Bool, target: Spot?,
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

    /// Offene Blöcke des Befunds; „Größe“ startet zu, der Rest offen (Sicherheit und nächste Schritte sofort sichtbar).
    @State private var openBlocks: Set<String> = ["see", "urgency", "todo"]

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notRecognised }
            }
            .screenBackground()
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
                SaveSpotSheet(analysis: analysis) { room, label, existing in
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
                    .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                    .accessibilityHidden(true)
            }
            Text(T("result.none.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                if let question, !analysis.answer.isEmpty {
                    AnswerCard(question: question, answer: analysis.answer)
                }
                if !analysis.missingPhoto.isEmpty && !isDemo {
                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            Label(analysis.missingPhoto, systemImage: "camera.badge.ellipsis")
                                .font(theme.font(.subheadline, weight: .semibold))
                                .fixedSize(horizontal: false, vertical: true)
                            Button(T("result.missing.retake"), action: onRetake)
                                .font(theme.font(.footnote, weight: .semibold))
                                .tint(theme.accent)
                        }
                    }
                }
                // Gewählter Entwurf Befund B1 (Annahme Platz 1): vier aufklappbare Blöcke wie beim Leitbild.
                FoldBlock(id: "see", title: T("block.see"), systemImage: "eye", open: $openBlocks) {
                    if !analysis.alternatives.isEmpty { alternativesCard }
                    if !ranked.isEmpty { causeCard }
                }
                FoldBlock(id: "urgency", title: T("block.urgency"), systemImage: "exclamationmark.circle", open: $openBlocks) {
                    UrgencyLine(level: urgency, reason: Rules.urgencyReason(analysis, sensitive: sensitive))
                    healthCard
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
                                .tint(theme.accent)
                            }
                        }
                    }
                }
                FoldBlock(id: "todo", title: T("block.todo"), systemImage: "checklist", open: $openBlocks) {
                    if !analysis.immediateSteps.isEmpty {
                        ReportCard(title: T("result.today")) { NumberedList(items: analysis.immediateSteps) }
                    }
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
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                if !isDemo {
                    AskCard(asksLeft: asksLeft, suggestions: [T("ask.suggest.1"), T("ask.suggest.2"), T("ask.suggest.3")], onAsk: onAsk)
                }
                if isDemo { DemoPill() }
                Text(T("result.disclaimer")).font(theme.font(.caption)).foregroundStyle(.secondary)
                Text(T("result.rules", Rules.asOf)).font(theme.font(.caption2)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let image = images.first {
                Image(uiImage: image)
                    .resizable().scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                    .overlay(alignment: .bottomLeading) {
                        Label(analysis.moldLikely ? FindingKind.mold.suspectedTitle : analysis.kind.suspectedTitle, systemImage: analysis.kind.symbol)
                            .font(theme.font(.caption, weight: .bold))
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .foregroundStyle(.white)
                            .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 4))
                            .padding(10)
                    }
                    .accessibilityHidden(true)
            }
            ReportLabel(text: T("result.finding", Date.now.formatted(date: .abbreviated, time: .omitted)))
                .padding(.top, 4)
            // Ergebnis groß in der Überschrift, die Beschreibung der Stelle darunter.
            Text(verdict)
                .font(theme.heading(.title))
                .fixedSize(horizontal: false, vertical: true)
            if !analysis.finding.title.isEmpty && analysis.finding.title != verdict {
                Text(analysis.finding.title)
                    .font(theme.font(.headline))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !analysis.finding.summary.isEmpty {
                Text(analysis.finding.summary).font(theme.font(.body)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !analysis.finding.look.isEmpty {
                Label(analysis.finding.look, systemImage: "eye")
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Label(T("result.quality", T("quality.\(confidenceLevel)")), systemImage: "camera.metering.center.weighted")
                .font(theme.font(.caption)).foregroundStyle(.secondary)
        }
        .padding(.top, 4)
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

    /// „Das könnte es auch sein“ mit dem Merkmal, an dem man den Unterschied selbst erkennt.
    private var alternativesCard: some View {
        ReportCard(title: T("result.alternatives")) {
            ForEach(analysis.alternatives, id: \.self) { item in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: item.findingKind.symbol).foregroundStyle(theme.accentSecondary)
                        .frame(width: 22).accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.findingKind.title).font(theme.font(.subheadline, weight: .semibold))
                        Text(item.tellApart).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityElement(children: .combine)
            }
            Text(T("result.alternatives.note")).font(theme.font(.caption)).foregroundStyle(.secondary)
        }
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
        ReportCard(title: T("result.health"), tint: sensitive && analysis.moldLikely ? .red : nil) {
            if !analysis.healthNote.isEmpty {
                Text(analysis.healthNote).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
            }
            if sensitive && analysis.moldLikely {
                Label(T("result.health.sensitive"), systemImage: "person.2.badge.gearshape.fill")
                    .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("result.health.legal")).font(theme.font(.caption)).foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var decisionCard: some View {
        if needsPro {
            ReportCard(title: T("result.pro"), tint: .red) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "person.crop.circle.badge.checkmark")
                        .font(.system(size: 28)).foregroundStyle(.red)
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
                    BulletList(items: analysis.removal.avoid, symbol: "xmark", tint: .red)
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
                    BulletList(items: analysis.removal.avoid, symbol: "xmark", tint: .red)
                }
            }
        } else if !analysis.removal.avoid.isEmpty {
            ReportCard(title: T("result.avoid")) {
                BulletList(items: analysis.removal.avoid, symbol: "xmark", tint: .red)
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
                .buttonStyle(.primary)
            } else {
                Button { showSave = true } label: { Label(T("result.cta.save"), systemImage: "mappin.and.ellipse") }
                    .buttonStyle(.primary)
                Text(T("result.cta.save.sub")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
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
                    Rectangle().fill(.white).frame(width: 2)
                        .shadow(radius: 2)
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
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .accessibilityHidden(true)
            Slider(value: $split, in: 0...1)
                .tint(theme.accent)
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

    @State private var room: Room = .bedroom
    @State private var label = ""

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
                                    .foregroundStyle(room == item ? theme.onAccent : Color.primary)
                                    .background(
                                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                                            .fill(room == item ? theme.accent : Color.secondary.opacity(0.1))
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
                        .buttonStyle(.primary)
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
            .screenBackground()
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
                    Image(systemName: systemImage).font(.system(size: 16, weight: .bold)).frame(width: 24)
                        .accessibilityHidden(true)
                    Text(title).font(theme.heading(.headline)).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down").font(.caption.weight(.bold))
                        .rotationEffect(.degrees(isOpen ? 180 : 0)).accessibilityHidden(true)
                }
                .foregroundStyle(theme.accent)
                .padding(.vertical, 12).padding(.horizontal, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 6).fill(theme.accent.opacity(0.08)))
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
