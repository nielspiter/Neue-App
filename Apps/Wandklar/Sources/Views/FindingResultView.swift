import SwiftUI
import SwiftData
import PhotoCore

/// Was der Nutzer zu den aktuellen Fotos schon eingetragen hat. Eine Rückfrage bringt einen neuen Befund zu denselben Fotos;
/// Kringel und nachgemessene Größe gelten dann weiter.
@MainActor
final class FindingDraft {
    private var captureID: UUID?
    private var outline: Outline?
    private var measuredArea: Double?

    func outline(for id: UUID) -> Outline? { id == captureID ? outline : nil }

    /// Befund mit der eigenen Messung, falls es zu diesen Fotos eine gibt.
    func applied(to analysis: MoldAnalysis, for id: UUID) -> MoldAnalysis {
        guard id == captureID, let measuredArea else { return analysis }
        var changed = analysis
        changed.areaCm2 = measuredArea
        changed.measuredRaw = true
        return changed
    }

    func keep(outline: Outline?, analysis: MoldAnalysis, for id: UUID) {
        captureID = id
        self.outline = outline
        measuredArea = analysis.isMeasured ? analysis.areaCm2 : nil
    }
}

/// Befund nach dem Foto: Was ist es, wie dringend, wie groß, warum, was tue ich jetzt.
struct FindingResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(ReminderCenter.self) private var reminders

    let images: [UIImage]
    /// Als Zustand gehalten, damit eine nachgemessene Fläche sofort zählt und mitgespeichert wird.
    @State private var analysis: MoldAnalysis
    let isDemo: Bool
    /// Stelle, die erneut fotografiert wurde (Nachkontrolle), sonst nil.
    let target: Spot?
    /// Beim ersten Start vor dem Foto gewählter Raum: im Blatt „Stelle speichern“ vorgewählt.
    let presetRoom: Room?
    let draft: FindingDraft
    let captureID: UUID
    let onRetake: () -> Void
    let question: String?
    let asksLeft: Int
    let onAsk: (String) -> Void
    /// Schließen; mit der gespeicherten Stelle, wenn eine angelegt oder ergänzt wurde.
    let onDone: (Spot?) -> Void

    @State private var showSave = false
    @State private var showMeasure = false
    @State private var showOutline = false
    @State private var confirmDiscard = false
    /// Umriss auf dem neuen Foto, vom Nutzer gezogen.
    @State private var outline: Outline?
    /// Wird nach dem Schließen des Blatts gespeichert (sonst schließen zwei Seiten gleichzeitig).
    @State private var pending: PendingSave?

    private struct PendingSave {
        var spot: Spot?
        var room: Room
        var label: String
        var remind: Bool
    }

    init(images: [UIImage], analysis: MoldAnalysis, isDemo: Bool, target: Spot?, presetRoom: Room? = nil,
         draft: FindingDraft, captureID: UUID, onRetake: @escaping () -> Void,
         question: String? = nil, asksLeft: Int = 0, onAsk: @escaping (String) -> Void = { _ in },
         onDone: @escaping (Spot?) -> Void) {
        self.question = question
        self.asksLeft = asksLeft
        self.onAsk = onAsk
        self.images = images
        self.draft = draft
        self.captureID = captureID
        _analysis = State(initialValue: draft.applied(to: analysis, for: captureID))
        self.isDemo = isDemo
        self.target = target
        self.presetRoom = presetRoom
        self.onRetake = onRetake
        self.onDone = onDone
        // Nur für Bildschirmfotos: Umriss auf dem Beispielfoto.
        _outline = State(initialValue: UserDefaults.standard.bool(forKey: "shotScan") && isDemo ? DemoOutline.corner : draft.outline(for: captureID))
    }

    /// Befunde der früheren Fotos derselben Stelle.
    private var earlier: [MoldAnalysis] { target?.allAnalyses ?? [] }

    private var sensitive: Bool { AppRecipe.isSensitive }
    private var urgency: Urgency { Rules.urgency(analysis, sensitive: sensitive) }
    private var needsProNow: Bool { Rules.needsProfessional(analysis, sensitive: sensitive) }
    private var needsPro: Bool { needsProNow || Rules.earlierNeedsProfessional(earlier, now: analysis, sensitive: sensitive) }
    private var diyAllowed: Bool { AppRecipe.mayRemoveSelf(analysis, earlier: earlier) }
    private var ranked: [CauseCheck.Ranked] {
        CauseCheck.rank(ai: analysis.causes, answers: target?.causeAnswers ?? [:])
    }

    @State private var openBlocks: Set<String> = ScreenshotSupport.openBlocks

    var body: some View {
        Group {
            if analysis.isUsable { content } else { notRecognised }
        }
        .wandBackground()
        .overlay(alignment: .topTrailing) { closeButton }
        .onChange(of: outline) { _, new in draft.keep(outline: new, analysis: analysis, for: captureID) }
        .onChange(of: analysis) { _, new in draft.keep(outline: outline, analysis: new, for: captureID) }
        .confirmationDialog(T("result.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
            Button(T("result.discard"), role: .destructive) { onDone(nil) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { Text(T("result.discard.message")) }
        .sheet(isPresented: $showMeasure) {
            MeasureSheet { width, height in
                analysis.setMeasured(widthCm: width, heightCm: height)
                Haptics.success()
            }
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showSave, onDismiss: savePending) {
            SaveSpotSheet(image: images.first, outline: $outline, presetRoom: presetRoom, due: nextCheck) { room, label, existing, remind in
                pending = PendingSave(spot: existing, room: room, label: label, remind: remind)
                showSave = false
            }
            .presentationDetents([.large])
        }
        .fullScreenCover(isPresented: $showOutline, onDismiss: savePending) {
            if let image = images.first {
                OutlineSheet(image: image, earlier: target?.latest?.outline, current: outline,
                             onCancel: { pending = nil }) { outline = $0 }
            }
        }
        .onAppear { if ScreenshotSupport.openSheet == "outline" { showOutline = true } }
    }

    private var closeButton: some View {
        Button { if analysis.isUsable && !isDemo { confirmDiscard = true } else { onDone(nil) } } label: {
            Image(systemName: "xmark")
                .font(.system(size: 15, weight: .bold)).foregroundStyle(Style.ink)
                .frame(width: 44, height: 44)
                .background(.regularMaterial, in: Circle())
        }
        .accessibilityLabel(T("common.close"))
        .padding(.trailing, 16)
        .padding(.top, 6)
    }

    private var nextCheck: Date {
        Calendar.current.date(byAdding: .day, value: Rules.recheckDays(analysis, sensitive: sensitive), to: .now) ?? .now
    }

    private func savePending() {
        guard let pending else { return }
        self.pending = nil
        save(into: pending.spot, room: pending.room, label: pending.label, remind: pending.remind)
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            if let image = images.first {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: 160, height: 160)
                    .clipShape(RoundedRectangle(cornerRadius: Style.corner, style: .continuous))
                    .accessibilityHidden(true)
            }
            Text(T("result.none.title")).font(Style.display(24, relativeTo: .title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(Style.mute).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(Style.mute)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.chalkPrimary)
        }
        .padding(28)
        .frame(maxWidth: .infinity)
    }

    /// Foto, ein Satz, eine Zeile zur Dringlichkeit, dann sofort „Heute tun“. Alles Weitere liegt hinter „Warum?“.
    /// Offen stehen bleibt nur, was die Sicherheit verlangt: Fachleute nötig, empfindliche Menschen, Grenzen der Einschätzung.
    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                photo
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        PageTitle(text: headline)
                        UrgencyLine(level: urgency)
                    }
                    if let question, !analysis.answer.isEmpty { AnswerCard(question: question, answer: analysis.answer) }
                    if !analysis.immediateSteps.isEmpty {
                        VStack(alignment: .leading, spacing: 2) {
                            SmallHeading(text: T("result.today"))
                            NumberedList(items: Array(analysis.immediateSteps.prefix(3)))
                        }
                    }
                    if needsPro { proCard }
                    if sensitive && Rules.moldSuspected(analysis) { sensitiveNote }
                    if !analysis.missingPhoto.isEmpty && !isDemo { missingPhotoCard }
                    Text(T("result.limits"))
                        .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    if let target, let previous = target.latest {
                        CompareCard(before: .init(check: previous), after: .init(image: images.first, sample: currentSample, date: .now))
                    }
                    FoldBlock(id: "why", title: T("block.why"), open: $openBlocks) { why }
                    FoldBlock(id: "remove", title: T("block.remove"), open: $openBlocks) { removal }
                    if !isDemo {
                        AskCard(asksLeft: asksLeft, suggestions: [T("ask.suggest.1"), T("ask.suggest.2"), T("ask.suggest.3")], onAsk: onAsk)
                    }
                    Text(T("result.rules", Rules.asOf)).font(Style.label(12, relativeTo: .caption)).foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 18)
                .padding(.bottom, 24)
            }
        }
        .statusBarShield()
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var photo: some View {
        KringelPhoto(image: images.first, outline: outline, kind: analysis.kind)
            .frame(maxWidth: .infinity)
            .frame(height: 240)
            .overlay(alignment: .bottomTrailing) {
                Button { showOutline = true } label: {
                    Label(outline == nil ? T("outline.open") : T("outline.change"), systemImage: "scribble")
                        .font(Style.text(14, relativeTo: .footnote, bold: true)).foregroundStyle(Style.ink)
                        .padding(.horizontal, 14).frame(minHeight: 44)
                        .background(.regularMaterial, in: Capsule())
                }
                .padding(12)
            }
            .overlay(alignment: .bottomLeading) { if isDemo { DemoPill().padding(12) } }
    }

    private var currentSample: Growth.Sample {
        Growth.Sample(areaCm2: analysis.areaCm2, measured: analysis.isMeasured, outline: outline)
    }

    private var missingPhotoCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(analysis.missingPhoto)
                .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("result.missing.retake"), action: onRetake)
                .font(Style.heading(15, relativeTo: .subheadline)).tint(Style.accentText)
                .frame(minHeight: 44)
        }
        .softCard()
    }

    @ViewBuilder private var why: some View {
        VStack(alignment: .leading, spacing: 10) {
            paragraph(Rules.urgencyReason(analysis, sensitive: sensitive))
            if !analysis.finding.summary.isEmpty { paragraph(analysis.finding.summary) }
            if !analysis.finding.look.isEmpty { paragraph(analysis.finding.look) }
            paragraph(T("quality.\(confidenceLevel)"))
            if !analysis.note.isEmpty { paragraph(analysis.note) }
        }
        if showsAlternatives { alternativesBox }
        if !ranked.isEmpty { causeCard }
        if analysis.areaCm2 > 0 || moldInPlay {
            ReportCard(title: T("result.area")) {
                if analysis.areaCm2 > 0 { AreaMeter(areaCm2: analysis.areaCm2, measured: analysis.isMeasured) }
                Button(analysis.isMeasured ? T("measure.again") : T("measure.open")) { showMeasure = true }
                    .font(Style.text(15, relativeTo: .subheadline, bold: true))
                    .tint(Style.accentText)
                    .frame(minHeight: 44)
            }
        }
    }

    @ViewBuilder private var removal: some View {
        if diyAllowed {
            RemovalSteps(removal: analysis.removal)
        } else {
            paragraph(AppRecipe.householdKnown ? T("guide.none") : T("guide.unknownHousehold"))
            if !analysis.removal.avoid.isEmpty {
                ReportCard(title: T("result.avoid")) { BulletList(items: analysis.removal.avoid, symbol: "xmark", tint: Style.bad) }
            }
        }
        VStack(alignment: .leading, spacing: 8) {
            SmallHeading(text: T("result.health"))
            if !analysis.healthNote.isEmpty { paragraph(analysis.healthNote) }
            Text(T("result.health.legal")).font(Style.text(13, relativeTo: .footnote)).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        if AppRecipe.isTenant && !analysis.tenantNote.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                SmallHeading(text: T("result.tenant"))
                paragraph(analysis.tenantNote)
                Text(T("result.tenant.legal")).font(Style.text(13, relativeTo: .footnote)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func paragraph(_ text: String) -> some View {
        Text(text).font(Style.text(16)).foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Schimmel steht im Raum (Hauptantwort oder Verdacht): dann gehört der Satz zum Geruch in die Box „Auch möglich“.
    private var moldInPlay: Bool { Rules.moldSuspected(analysis) }
    private var showsAlternatives: Bool { !analysis.alternatives.isEmpty || moldInPlay }

    /// Hauptsatz, nie als Tatsache: bei Schimmel(-verdacht) „Könnte Schimmel sein“, sonst die Art mit Vorbehalt.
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

    /// Hellgraue Fläche „Auch möglich“: zweite Erklärung mit dem Merkmal, an dem man den Unterschied selbst erkennt.
    /// Bei Schimmelverdacht immer mit dem Satz, dass fehlender Geruch Schimmel nicht ausschließt.
    private var alternativesBox: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("result.alt.title")).font(Style.heading(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                .accessibilityAddTraits(.isHeader)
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
        .softArea()
        .accessibilityElement(children: .combine)
    }

    private var causeCard: some View {
        ReportCard(title: T("result.causes")) {
            CauseBars(ranked: ranked)
            if let top = ranked.first {
                Divider()
                SmallHeading(text: T("result.whatHelps"))
                Text(top.cause.fix).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
            }
            if let reason = analysis.causes.max(by: { $0.likelihood < $1.likelihood })?.reason, !reason.isEmpty {
                Text(reason)
                    .font(theme.font(.footnote)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(target == nil ? T("result.causes.next") : T("result.causes.withCheck"))
                .font(theme.font(.caption)).foregroundStyle(Style.mute)
        }
    }

    private var sensitiveNote: some View {
        Text(T("result.health.sensitive"))
            .font(Style.text(16, bold: true)).foregroundStyle(Style.bad)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var proCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(analysis.professional.trade.isEmpty ? T("result.pro.default") : T("result.pro.trade", analysis.professional.trade))
                .font(Style.heading(17)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(proReason).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .softCard()
        .accessibilityElement(children: .combine)
    }

    /// Begründung: zuerst die Regel der App (Fläche, Personen), sonst die der KI.
    private var proReason: String {
        if analysis.areaCm2 >= Rules.proAreaCm2 { return T("result.pro.area") }
        if analysis.mayExceedAreaLimit { return T("result.pro.areaMaybe") }
        if sensitive && moldInPlay { return T("result.pro.sensitive") }
        if !needsProNow { return T("result.pro.earlier") }
        if !analysis.professional.reason.isEmpty { return analysis.professional.reason }
        return T("result.pro.body")
    }

    private var actions: some View {
        Group {
            if let target {
                Button(T("result.cta.addTo")) {
                    pending = PendingSave(spot: target, room: target.room, label: target.label, remind: target.remindsMe)
                    // Hat das letzte Foto einen Umriss, gehört zum Vergleich auch einer auf dem neuen.
                    if outline == nil, target.latest?.outline != nil, images.first != nil { showOutline = true } else { savePending() }
                }
                .accessibilityHint(target.title)
            } else {
                Button(T("result.cta.save")) { showSave = true }
            }
        }
        .buttonStyle(.chalkPrimary)
        .padding(.horizontal, Style.gutter)
        .padding(.vertical, 10)
        .background(Style.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Hairline() }
    }

    /// Speichert das Foto als neue Stelle oder im Verlauf einer bestehenden und plant das nächste Kontrollfoto.
    private func save(into existing: Spot?, room: Room, label: String, remind: Bool) {
        Haptics.success()
        let spot: Spot
        if let existing {
            spot = existing
        } else {
            spot = Spot(room: room, label: label.trimmingCharacters(in: .whitespacesAndNewlines), kind: analysis.kind)
            context.insert(spot)
        }
        let check = SpotCheck(analysis: analysis, photo: images.first.flatMap(ImagePrep.thumbnailJPEG), outline: outline)
        context.insert(check)
        check.spot = spot
        spot.kindRaw = analysis.kind.rawValue
        spot.reopen()
        spot.nextCheckAt = nextCheck
        spot.remindsMe = remind
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        let readings = (try? context.fetchCount(FetchDescriptor<ClimateReading>())) ?? 0
        Achievements.evaluate(spots: all, readings: readings, badges: badges)
        core.notePositiveMoment()
        let center = reminders
        Task { if remind { _ = await center.enable(spots: all) } else { await center.sync(spots: all) } }
        onDone(spot)
    }
}

/// Anleitung zum Selbst-Entfernen. Die Sicherheitssätze der App stehen immer zuerst, unabhängig von der KI.
struct RemovalSteps: View {
    let removal: Removal

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("result.remove.sub")).font(Style.text(16)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            ReportCard(title: T("guide.safety")) { BulletList(items: Rules.removalSafetyNotes, symbol: "exclamationmark", tint: Style.warn) }
            ReportCard(title: T("result.remove")) { NumberedList(items: removal.steps) }
            if !removal.materials.isEmpty {
                ReportCard(title: T("result.materials")) { BulletList(items: removal.materials, symbol: "checkmark") }
            }
            if !removal.avoid.isEmpty {
                ReportCard(title: T("result.avoid")) { BulletList(items: removal.avoid, symbol: "xmark", tint: Style.bad) }
            }
        }
    }
}

/// Ein Foto im Vergleich: gespeichert oder gerade aufgenommen.
struct ComparePhoto {
    var image: UIImage?
    var sample: Growth.Sample
    var date: Date

    init(image: UIImage?, sample: Growth.Sample, date: Date) {
        self.image = image
        self.sample = sample
        self.date = date
    }

    init(check: SpotCheck) {
        self.init(image: check.photo.flatMap(UIImage.init(data:)), sample: check.sample, date: check.date)
    }

    var dayText: String { Calendar.current.isDateInToday(date) ? T("spots.today") : date.dayAndMonth }
}

/// Ein großes Foto mit zwei Umrissen: damals gestrichelt, heute durchgezogen, dazwischen die Differenzfläche.
/// Der Schieber blendet vom früheren zum neueren Foto und lässt den Umriss mitwachsen.
struct KringelCompare: View {
    let before: ComparePhoto
    let after: ComparePhoto
    var height: CGFloat = 340
    /// 0 = früheres Foto, 1 = neuestes.
    @State private var moment: Double = 1

    private var outlines: (Outline, Outline)? {
        guard let old = before.sample.outline, let new = after.sample.outline, old.isComparable(to: new) else { return nil }
        return (old, new)
    }

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                let focus = after.sample.outline?.center ?? before.sample.outline?.center ?? CGPoint(x: 0.5, y: 0.5)
                ZStack(alignment: .topLeading) {
                    picture(before.image, size: geo.size, focus: focus)
                    picture(after.image, size: geo.size, focus: focus).opacity(moment)
                    if let image = after.image, let pair = outlines {
                        let rect = PhotoFit.fill(image: image.size, frame: geo.size, focus: focus)
                        let old = pair.0.path(in: rect), now = pair.0.blended(to: pair.1, amount: moment).path(in: rect)
                        Path { path in path.addPath(old); path.addPath(now) }
                            .fill(Style.kringel.opacity(0.2), style: FillStyle(eoFill: true))
                        KringelLine(path: old, lineWidth: 2, dashed: true)
                        KringelLine(path: now, lineWidth: 3)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                .clipped()
            }
            .frame(height: height)
            .clipShape(RoundedRectangle(cornerRadius: Style.corner, style: .continuous))
            .accessibilityHidden(true)
            Slider(value: $moment, in: 0...1)
                .tint(Style.ink)
                .accessibilityLabel(T("compare.slider"))
            HStack(alignment: .top) {
                Text(before.dayText)
                Spacer(minLength: 12)
                Text(after.dayText)
            }
            .font(Style.text(14, relativeTo: .footnote, bold: true)).foregroundStyle(Style.ink)
        }
        .onAppear {
            if let shot = UserDefaults.standard.string(forKey: "shotMoment"), let value = Double(shot) { moment = value }
        }
    }

    /// Beide Fotos füllen dieselbe Fläche mit demselben Ausschnitt, damit die Umrisse an derselben Stelle der Wand liegen.
    @ViewBuilder private func picture(_ image: UIImage?, size: CGSize, focus: CGPoint) -> some View {
        if let image {
            let rect = PhotoFit.fill(image: image.size, frame: size, focus: focus)
            Image(uiImage: image).resizable()
                .frame(width: rect.width, height: rect.height)
                .offset(x: rect.minX, y: rect.minY)
        } else {
            Rectangle().fill(Style.soft).frame(width: size.width, height: size.height)
        }
    }
}

/// Vergleich mit Urteil in Worten und dem Satz, worauf es beruht.
struct CompareCard: View {
    let before: ComparePhoto
    let after: ComparePhoto
    var height: CGFloat = 340

    private var comparison: Growth.Comparison { Growth.compare(before.sample, after.sample) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            KringelCompare(before: before, after: after, height: height)
            VerdictText(comparison: comparison, since: before.date, change: Growth.percentChange(before.sample, after.sample))
        }
    }
}

/// „Wirkt größer als am 8. Dezember“ und darunter die Grundlage des Urteils.
struct VerdictText: View {
    let comparison: Growth.Comparison
    let since: Date
    var change: Int? = nil

    private var headline: String {
        let date = since.dayAndMonth
        switch comparison.trend {
        case .growing: return T("spots.trend.growing", date)
        case .shrinking: return T("spots.trend.shrinking", date)
        case .stable: return T("spots.trend.stable", date)
        case .gone: return T("spots.trend.gone", date)
        case .unclear: return T("spots.trend.unclear", date)
        case .notComparable, .unknown: return T("spots.trend.none")
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(headline + (change.map { $0 > 0 ? " (+\($0) %)" : " (\($0) %)" } ?? ""))
                .font(Style.heading(20, relativeTo: .title3))
                .foregroundStyle(comparison.trend == .growing ? Style.warn : Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            if comparison.trend == .gone {
                Text(T("spots.gone.note")).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(comparison.basis.note)
                .font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Räume zum Antippen, zwei nebeneinander, bei sehr großer Schrift einer je Zeile.
struct RoomGrid: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var room: Room

    var body: some View {
        let columns = Array(repeating: GridItem(.flexible()), count: typeSize.isAccessibilitySize ? 1 : 2)
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(Room.allCases) { item in
                Button { room = item; Haptics.tick() } label: {
                    Label(item.title, systemImage: item.symbol)
                        .font(Style.text(15, relativeTo: .subheadline, bold: room == item))
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .padding(.horizontal, 12)
                        .foregroundStyle(room == item ? Style.card : Style.ink)
                        .background(Capsule().fill(room == item ? Style.ink : Style.soft))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(room == item ? .isSelected : [])
            }
        }
    }
}

/// Wo ist die Stelle? Raum wählen, kurz benennen oder zu einer bestehenden Stelle hinzufügen.
struct SaveSpotSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Spot> { $0.resolvedAt == nil }, sort: \Spot.createdAt, order: .reverse) private var openSpots: [Spot]

    let image: UIImage?
    @Binding var outline: Outline?
    /// Tag des nächsten Kontrollfotos.
    let due: Date
    let onSave: (Room, String, Spot?, Bool) -> Void

    @State private var room: Room
    @State private var label = ""
    @State private var remind = true
    @State private var showOutline = false

    init(image: UIImage?, outline: Binding<Outline?>, presetRoom: Room? = nil, due: Date, onSave: @escaping (Room, String, Spot?, Bool) -> Void) {
        self.image = image
        _outline = outline
        self.due = due
        self.onSave = onSave
        _room = State(initialValue: presetRoom ?? .bedroom)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let image {
                        Button { showOutline = true } label: {
                            HStack(spacing: 14) {
                                KringelPhoto(image: image, outline: outline, lineWidth: 2)
                                    .frame(width: 72, height: 72)
                                    .clipShape(RoundedRectangle(cornerRadius: Style.smallCorner, style: .continuous))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(outline == nil ? T("outline.open") : T("outline.change"))
                                        .font(Style.heading(17)).foregroundStyle(Style.ink)
                                    Text(T("outline.why")).font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                                        .multilineTextAlignment(.leading)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                Spacer(minLength: 0)
                                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Style.mute)
                                    .accessibilityHidden(true)
                            }
                            .softCard(padding: 12)
                        }
                        .buttonStyle(.plain)
                    }
                    ReportLabel(text: T("save.room"))
                    RoomGrid(room: $room)
                    ReportLabel(text: T("save.label"))
                    TextField(T("save.label.placeholder"), text: $label)
                        .font(Style.text())
                        .softCard(padding: 14)
                    Toggle(isOn: $remind) {
                        Text(T("save.remind", due.dayAndMonth))
                            .font(Style.text()).foregroundStyle(Style.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .tint(Style.kringel)
                    .softCard(padding: 14)
                    Button(T("save.cta")) { onSave(room, label, nil, remind) }
                        .buttonStyle(.chalkPrimary)
                    if !openSpots.isEmpty {
                        ReportLabel(text: T("save.existing")).padding(.top, 8)
                        Text(T("save.existing.sub")).font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                        VStack(spacing: 0) {
                            ForEach(openSpots) { spot in
                                Button { onSave(spot.room, spot.label, spot, remind) } label: {
                                    SpotRow(spot: spot, last: spot.id == openSpots.last?.id)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                        .softCard(padding: 0)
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
            .fullScreenCover(isPresented: $showOutline) {
                if let image { OutlineSheet(image: image, current: outline) { outline = $0 } }
            }
        }
    }
}

/// Aufklappbarer Block des Befunds (Kopfzeile mit Symbol, Titel und Pfeil).
struct FoldBlock<Content: View>: View {
    @Environment(\.theme) private var theme
    let id: String
    let title: String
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
                    Text(title).font(Style.heading(17)).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down").font(.caption.weight(.bold))
                        .rotationEffect(.degrees(isOpen ? 180 : 0)).accessibilityHidden(true)
                }
                .foregroundStyle(Style.ink)
                .padding(.vertical, 14).padding(.horizontal, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Style.card, in: RoundedRectangle(cornerRadius: Style.corner, style: .continuous))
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
