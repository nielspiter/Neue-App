import SwiftUI
import SwiftData
import PhotoCore

/// Was der Nutzer zu den aktuellen Fotos schon eingetragen hat. Eine Rückfrage bringt einen neuen Befund zu denselben Fotos;
/// Kringel und nachgemessene Größe gelten dann weiter.
@MainActor
final class FindingDraft {
    private var captureID: UUID?
    private var outline: Outline?
    /// Letzter Befund zu diesen Fotos, samt eigener Messung.
    private var last: MoldAnalysis?
    /// Entscheidung der App, die mit der nächsten Rückfrage mitgeht.
    let note = AskNote()

    func outline(for id: UUID) -> Outline? { id == captureID ? outline : nil }

    func analysis(for id: UUID) -> MoldAnalysis? { id == captureID ? last : nil }

    /// Befund nach einer Rückfrage: mit der eigenen Messung und nie milder als der vorige zu denselben Fotos.
    func applied(to analysis: MoldAnalysis, for id: UUID, answers: [String: CauseCheck.Answer] = [:]) -> MoldAnalysis {
        guard id == captureID, let last else { return analysis }
        return analysis.stricter(than: last, answers: answers)
    }

    func keep(outline: Outline?, analysis: MoldAnalysis, for id: UUID) {
        captureID = id
        self.outline = outline
        last = analysis
    }
}

/// Befund nach dem Foto: zuerst wie dringend, dann was es sein könnte, der nächste Schritt (auch Fachleute) und „Heute tun“.
/// Alles Weitere liegt darunter hinter „Warum?“ und „Entfernen“.
struct FindingResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(ReminderCenter.self) private var reminders

    let images: [UIImage]
    /// Als Zustand gehalten, damit eine nachgemessene Fläche sofort zählt und mitgespeichert wird.
    @State private var analysis: MoldAnalysis
    let isDemo: Bool
    /// Stelle, die erneut fotografiert wurde (Nachkontrolle), sonst nil.
    let target: Spot?
    /// Beim ersten Start vor dem Foto gewählter Raum: im Blatt „Stelle speichern“ vorgewählt.
    let presetRoom: Room?
    /// Aufnahmedatum; `nil` = unbekannt, dann fragt die App vor dem Speichern.
    @State private var photoDate: PhotoDate?
    /// Gespeichertes Foto, dessen Auswertung nachgeholt wird.
    let rating: SpotCheck?
    /// Folgefoto beim Nachholen: gespeichertes erstes Foto mit seinem Befund.
    let completing: SpotStore.Rated?
    /// Schon das eine freie Folgefoto: Ein weiteres bietet dieser Befund nicht an.
    let isFollowUp: Bool
    let draft: FindingDraft
    let captureID: UUID
    let onRetake: () -> Void
    let question: String?
    let asksLeft: Int
    let onAsk: (String) -> Void
    /// Schließen; mit der gespeicherten Stelle, wenn eine angelegt oder ergänzt wurde.
    let onDone: (Spot?) -> Void
    /// Nach dem Speichern die Mängelanzeige dieser Stelle öffnen (vor `onDone`).
    let onLetter: (Spot) -> Void

    /// Oberkante der festen Leiste auf dem Bildschirm, für den mitrollenden zweiten Knopf.
    @State private var barTop: CGFloat = 0
    /// Weicher Auslauf über der Leiste.
    private static let edge: CGFloat = 24

    @State private var showSave = false
    @State private var showMeasure = false
    @State private var showOutline = false
    @State private var confirmDiscard = false
    @State private var showDate = false
    @State private var showFollowUp = false
    @State private var followUpUsed = false
    /// Folgefoto ohne Auswertung (kein Netz): kommt beim Speichern mit an die Stelle.
    @State private var keptFollowUp: UIImage?
    /// Umriss auf dem neuen Foto, vom Nutzer gezogen.
    @State private var outline: Outline?
    /// Wird nach dem Schließen des Blatts gespeichert (sonst schließen zwei Seiten gleichzeitig).
    @State private var pending: PendingSave?
    /// Ein zweiter schneller Tipp legt dasselbe Foto nicht noch einmal ab.
    @State private var isSaved = false

    private struct PendingSave {
        var spot: Spot?
        var room: Room
        var label: String
        var remind: Bool
        var letter = false
    }

    /// „Speichern und Mängelanzeige“ bei einer neuen Stelle: Nach dem Blatt „Stelle speichern“ öffnet sich die Mängelanzeige.
    @State private var wantsLetter = false

    init(images: [UIImage], analysis: MoldAnalysis, isDemo: Bool, target: Spot?, presetRoom: Room? = nil,
         photoDate: PhotoDate? = nil, rating: SpotCheck? = nil, completing: SpotStore.Rated? = nil, isFollowUp: Bool = false, draft: FindingDraft, captureID: UUID, onRetake: @escaping () -> Void,
         question: String? = nil, asksLeft: Int = 0, onAsk: @escaping (String) -> Void = { _ in },
         onLetter: @escaping (Spot) -> Void = { _ in }, onDone: @escaping (Spot?) -> Void) {
        self.onLetter = onLetter
        _photoDate = State(initialValue: photoDate)
        self.rating = rating
        self.completing = completing
        self.isFollowUp = isFollowUp
        self.question = question
        self.asksLeft = asksLeft
        self.onAsk = onAsk
        self.images = images
        self.draft = draft
        self.captureID = captureID
        _analysis = State(initialValue: draft.applied(to: analysis, for: captureID, answers: target?.causeAnswers ?? [:]))
        self.isDemo = isDemo
        self.target = target
        self.presetRoom = presetRoom
        self.onRetake = onRetake
        self.onDone = onDone
        // Nur für Bildschirmfotos: Umriss auf dem Beispielfoto.
        _outline = State(initialValue: UserDefaults.standard.bool(forKey: "shotScan") && isDemo
                         ? (target == nil ? DemoOutline.scan : DemoOutline.cornerToday) : draft.outline(for: captureID))
    }

    private var sensitive: Bool { AppRecipe.isSensitive }
    /// Alles, was Befund, Anleitung, „Heute tun“ und Rückfrage zum Selbst-Entfernen sagen, kommt von hier.
    private var decision: RemovalDecision {
        target?.decision(sensitive: sensitive, householdKnown: AppRecipe.householdKnown, adding: analysis, outline: outline, replacing: rating)
            ?? RemovalDecision(.init(analysis: analysis, sensitive: sensitive, householdKnown: AppRecipe.householdKnown))
    }
    private var strictest: (comparison: Growth.Comparison, base: SpotCheck)? { target?.strictest(with: currentSample, replacing: rating) }
    private var ranked: [CauseCheck.Ranked] {
        CauseCheck.rank(ai: analysis.causes, answers: target?.causeAnswers ?? [:])
    }

    @State private var openBlocks: Set<String> = ScreenshotSupport.openBlocks

    var body: some View {
        Group {
            if analysis.isUsable { content } else { notRecognised }
        }
        .wandBackground()
        .onAppear {
            draft.keep(outline: outline, analysis: analysis, for: captureID)
            draft.note.text = nil
        }
        .sheet(isPresented: $showDate, onDismiss: { if photoDate == nil { pending = nil } else { continueSaving() } }) {
            PhotoDateSheet(value: nil) { photoDate = $0 }.presentationDetents([.medium, .large])
        }
        .fullScreenCover(isPresented: $showFollowUp) {
            FollowUpSheet(first: analysis, target: target, room: presetRoom,
                          completing: rating.map { SpotStore.Rated(check: $0, analysis: analysis, outline: outline) },
                          onLetter: onLetter, onKeep: { keptFollowUp = $0 }, onResult: { followUpUsed = true }, onSaved: { onDone($0) },
                          onClose: { showFollowUp = false })
        }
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
            SaveSpotSheet(image: images.first, outline: $outline, date: $photoDate, presetRoom: presetRoom, due: nextCheck) { room, label, existing, remind in
                pending = PendingSave(spot: existing, room: room, label: label, remind: remind, letter: wantsLetter)
                showSave = false
            }
            .presentationDetents([.large])
        }
        .fullScreenCover(isPresented: $showOutline, onDismiss: savePending) {
            if let image = images.first {
                OutlineSheet(image: image, earlier: target?.latest?.outline, earlierDate: target?.latest?.date, current: outline,
                             onCancel: { pending = nil }) { outline = $0 }
            }
        }
        .onAppear { if ScreenshotSupport.openSheet == "outline" { showOutline = true } }
    }

    /// Bleibt beim Rollen stehen, mit deckendem Grund: links der Kringel, rechts immer das Schließen.
    private var topBar: some View {
        HStack(spacing: 12) {
            if analysis.isUsable {
                Button { showOutline = true } label: {
                    Text(outline == nil ? T("outline.open") : T("outline.change"))
                        .font(Style.text(15, relativeTo: .subheadline, bold: true)).foregroundStyle(Style.ink)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 16).padding(.vertical, 6)
                        .frame(minHeight: 44)
                        .background(Style.soft, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 0)
            RoundButton(symbol: "xmark", label: T("common.close")) {
                if analysis.isUsable && !isDemo { confirmDiscard = true } else { onDone(nil) }
            }
        }
        .padding(.horizontal, Style.gutter)
        .padding(.top, 6)
        .padding(.bottom, 4)
        .background(Style.paper)
    }

    private var nextCheck: Date {
        Calendar.current.date(byAdding: .day, value: Rules.recheckDays(analysis, sensitive: sensitive), to: .now) ?? .now
    }

    private func savePending() {
        guard let pending else { return }
        self.pending = nil
        save(into: pending.spot, room: pending.room, label: pending.label, remind: pending.remind, letter: pending.letter)
    }

    private var notRecognised: some View {
        ScrollView {
        VStack(spacing: 16) {
            if let image = images.first {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: 160, height: 160)
                    .clipShape(RoundedRectangle(cornerRadius: Style.corner, style: .continuous))
                    .accessibilityHidden(true)
            }
            Text(T("result.none.title")).font(Style.display(24, relativeTo: .title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(Style.mute).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(Style.mute).multilineTextAlignment(.center)
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        }
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar { Button(T("result.none.retake"), action: onRetake).buttonStyle(.chalkPrimary) }
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                WallPicture(image: images.first, outline: outline, old: strictest?.base.outline, kind: analysis.kind,
                            margin: typeSize.isAccessibilitySize ? 8 : 18)
                    .frame(height: typeSize.isAccessibilitySize ? 190 : 212)
                // Auf dem Foto deckte der Hinweis den Kringel zu.
                if isDemo { SampleNote().padding(.horizontal, Style.gutter).padding(.top, 12).padding(.bottom, typeSize.isAccessibilitySize ? 10 : 4) }
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 6) {
                        UrgencyLine(level: decision.urgency, large: true)
                        PageTitle(text: headline)
                        if let strictest {
                            Text(strictest.comparison.sentence(strictest.base.date.shortDay))
                                .font(Style.text(17)).foregroundStyle(Style.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    NextStepBox(decision: decision)
                    if let question, !analysis.answer.isEmpty { AnswerCard(question: question, answer: analysis.answer, isBlocked: decision.warnsBeforeAnswer) }
                    if !today.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(T("result.today")).font(Style.heading(17)).foregroundStyle(Style.ink).accessibilityAddTraits(.isHeader)
                            NumberedList(items: today)
                            // Der Knopf steht unter der Liste, damit die Schritte zusammenbleiben; der schwarze Knopf unten bleibt der einzige Hauptknopf.
                            // Er rollt mit und erscheint erst, wenn er ganz über der Leiste steht.
                            if offersLetter {
                                Button(T("result.today.letter")) { store(letter: true) }
                                    .buttonStyle(.chalkOutline)
                                    .modifier(WholeAbove(limit: barTop > 0 ? barTop - Self.edge : 0))
                                    .padding(.top, 10)
                            }
                        }
                    }
                    Text(T("result.limits"))
                        .font(Style.text(13, relativeTo: .footnote)).foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    if !analysis.missingPhoto.isEmpty && !isDemo { missingPhotoCard }
                    if let strictest {
                        CompareCard(before: .init(check: strictest.base), after: .init(image: images.first, sample: currentSample, date: photoDate?.date))
                            // Etwas Abstand, sonst steht im ersten Bild ein schmaler Streifen dieser Fotos über dem Knopf.
                            .padding(.top, 8)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        FoldBlock(id: "why", title: T("block.why"), open: $openBlocks) { why }
                        FoldBlock(id: "remove", title: T("block.remove"), open: $openBlocks) { removal }
                        Hairline()
                    }
                    if !isDemo {
                        AskCard(asksLeft: asksLeft, suggestions: AskCard.suggestions(decision)) { question in
                            draft.note.text = decision.noteForAI
                            onAsk(question)
                        }
                    }
                    Text(T("result.rules", Rules.asOf)).font(Style.label(12, relativeTo: .caption)).foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, isDemo ? 10 : 18)
                .padding(.bottom, 24)
            }
            .softTopEdge()
        }
        .softScroll()
        .softBottomEdge(Self.edge)
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            actions.onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { barTop = $0 }
        }
    }

    private var today: [String] { decision.todaySteps(isTenant: AppRecipe.isTenant) }

    /// Zur Miete, wenn Fachleute nötig sind: „Vermietung schriftlich informieren …“.
    private var offersLetter: Bool { decision.awaitsProfessional && AppRecipe.isTenant }

    private var currentSample: Growth.Sample {
        Growth.Sample(areaCm2: analysis.areaCm2, measured: analysis.isMeasured, outline: outline)
    }

    private var missingPhotoCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(analysis.missingPhoto)
                .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            if keptFollowUp != nil {
                Text(T("result.missing.kept")).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !isFollowUp && !followUpUsed {
                Button(T("result.missing.retake")) { showFollowUp = true }
                    .font(Style.heading(15, relativeTo: .subheadline)).tint(Style.ink)
                    .frame(minHeight: 44)
                Text(T("result.missing.free")).font(Style.text(13, relativeTo: .footnote)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .softCard()
    }

    @ViewBuilder private var why: some View {
        ReportCard(title: T("result.why.urgency")) { paragraph(decision.urgencyReason) }
        ReportCard(title: T("result.why.photo")) {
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
                Button { showMeasure = true } label: { TextLink(text: analysis.isMeasured ? T("measure.again") : T("measure.open")) }
                    .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder private var removal: some View {
        if decision.allowsSelfRemoval {
            RemovalSteps(removal: analysis.removal)
        } else {
            ReportCard(title: T("step.remove")) {
                paragraph(decision.blockedText)
            }
            if !analysis.removal.avoid.isEmpty {
                ReportCard(title: T("result.avoid")) { BulletList(items: analysis.removal.avoid, symbol: "xmark", tint: Style.bad) }
            }
        }
        ReportCard(title: T("result.health")) {
            if !analysis.healthNote.isEmpty { paragraph(analysis.healthNote) }
            Text(T("result.health.legal")).font(Style.text(13, relativeTo: .footnote)).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        if AppRecipe.isTenant && !analysis.tenantNote.isEmpty {
            ReportCard(title: T("result.tenant")) {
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

    /// Blassblaue Fläche „Auch möglich“: zweite Erklärung mit dem Merkmal, an dem man den Unterschied selbst erkennt.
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
        .softCard(padding: 14)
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

    private var actions: some View {
        BottomBar {
            if let target {
                // In den größten Schriften nur „Sichern“, damit der Knopf einzeilig bleibt.
                Button(typeSize.isAccessibilitySize ? T("common.save") : T("result.cta.addTo")) { store(letter: false) }
                .buttonStyle(.chalkPrimary)
                .accessibilityLabel(T("result.cta.addTo"))
                .accessibilityHint(target.title)
            } else {
                Button(T("result.cta.save")) { store(letter: false) }.buttonStyle(.chalkPrimary)
            }
        }
    }

    /// Startet das Speichern: im Verlauf der Stelle, bei einer neuen Stelle über das Blatt „Stelle speichern“.
    private func store(letter: Bool) {
        guard let target else {
            wantsLetter = letter
            showSave = true
            return
        }
        pending = PendingSave(spot: target, room: target.room, label: target.label, remind: target.remindsMe, letter: letter)
        continueSaving()
    }

    /// Erst das Datum klären, dann den Kringel, dann speichern.
    private func continueSaving() {
        guard photoDate != nil else { showDate = true; return }
        // Hat das letzte Foto einen Umriss, gehört zum Vergleich auch einer auf dem neuen.
        if outline == nil, target?.latest?.outline != nil, images.first != nil { showOutline = true } else { savePending() }
    }

    /// Speichert das Foto als neue Stelle oder im Verlauf einer bestehenden und plant das nächste Kontrollfoto.
    private func save(into existing: Spot?, room: Room, label: String, remind: Bool, letter: Bool) {
        guard let photoDate, !isSaved else { return }
        let photo = images.first.flatMap(ImagePrep.thumbnailJPEG), followUp = keptFollowUp.flatMap { ImagePrep.uploadJPEG($0) }
        // Nie still ohne eines der Fotos speichern: Der Befund bleibt offen, und die App sagt es.
        guard images.isEmpty || photo != nil, keptFollowUp == nil || followUp != nil else {
            SaveNotice.show()
            return
        }
        let spot: Spot
        if let existing {
            spot = existing
        } else {
            spot = Spot(room: room, label: label.trimmingCharacters(in: .whitespacesAndNewlines), kind: analysis.kind)
            context.insert(spot)
        }
        let check = SpotStore.add(analysis, photo: photo, outline: outline, date: photoDate, to: spot,
                      replacing: rating, completing: completing, nextCheck: nextCheck, context: context)
        if let followUp {
            SpotStore.addUnconfirmed(followUp, after: photoDate, to: spot, nextCheck: nextCheck, context: context)
        }
        spot.remindsMe = remind
        // Nicht gespeichert: Der Befund bleibt offen, nichts geht verloren.
        guard context.keep() else { return }
        isSaved = true
        Haptics.success()
        FreshPhoto.shared.id = check.id
        let all = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        let readings = (try? context.fetchCount(FetchDescriptor<ClimateReading>())) ?? 0
        Achievements.evaluate(spots: all, readings: readings, badges: badges)
        core.notePositiveMoment()
        let center = reminders
        Task { if remind { _ = await center.enable(spots: all) } else { await center.sync(spots: all) } }
        if letter { onLetter(spot) }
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
    /// `nil`: gerade aufgenommen oder gewählt, das Datum ist noch nicht bestätigt.
    var date: Date?
    var isDateConfirmed = true

    init(image: UIImage?, sample: Growth.Sample, date: Date?) {
        self.image = image
        self.sample = sample
        self.date = date
    }

    init(check: SpotCheck) {
        self.init(image: check.photo.flatMap(UIImage.init(data:)), sample: check.sample, date: check.date)
        isDateConfirmed = check.isDateConfirmed
    }

    var dayText: String { date.map { Self.day($0) + (isDateConfirmed ? "" : " ?") } ?? T("photo.new") }

    /// Tag eines gespeicherten Fotos; mit Fragezeichen, solange das Aufnahmedatum nicht bestätigt ist.
    static func day(_ check: SpotCheck) -> String { day(check.date) + (check.isDateConfirmed ? "" : " ?") }

    static func day(_ date: Date) -> String { Calendar.current.isDateInToday(date) ? T("spots.today") : date.shortDay }
}

/// „Beispiel-Ergebnis“ auf deckendem Grund: liest sich auch über dem Foto.
struct SampleNote: View {
    var body: some View {
        Text(CoreText.current("demo.pill"))
            .font(Style.text(13, relativeTo: .footnote, bold: true)).foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 12).padding(.vertical, 5)
            .background(Style.paper, in: RoundedRectangle(cornerRadius: 14))
            .overlay { RoundedRectangle(cornerRadius: 14).strokeBorder(Style.mute, lineWidth: 1) }
    }
}

/// Schieber von 0 bis 1 mit einem Griff in Tinte: Der weiße Griff von iOS ist auf weißem Grund kaum zu sehen.
struct InkSlider: UIViewRepresentable {
    @Binding var value: Double
    let label: String

    func makeCoordinator() -> Coordinator { Coordinator(value: $value) }

    func makeUIView(context: Context) -> UISlider {
        let slider = UISlider()
        slider.minimumValue = 0
        slider.maximumValue = 1
        slider.value = Float(value)
        slider.addTarget(context.coordinator, action: #selector(Coordinator.moved(_:)), for: .valueChanged)
        slider.setContentHuggingPriority(.defaultLow, for: .horizontal)
        paint(slider, dark: context.environment.colorScheme == .dark)
        return slider
    }

    func updateUIView(_ slider: UISlider, context: Context) {
        context.coordinator.value = $value
        if abs(Double(slider.value) - value) > 0.001 { slider.value = Float(value) }
        let dark = context.environment.colorScheme == .dark
        if context.coordinator.dark != dark {
            context.coordinator.dark = dark
            paint(slider, dark: dark)
        }
        slider.accessibilityLabel = label
    }

    private func paint(_ slider: UISlider, dark: Bool) {
        let traits = UITraitCollection(userInterfaceStyle: dark ? .dark : .light)
        let ink = UIColor(Style.ink).resolvedColor(with: traits), paper = UIColor(Style.paper).resolvedColor(with: traits)
        slider.minimumTrackTintColor = ink
        slider.maximumTrackTintColor = UIColor(Style.mute).resolvedColor(with: traits).withAlphaComponent(0.5)
        let side: CGFloat = 32
        let knob = UIGraphicsImageRenderer(size: CGSize(width: side, height: side)).image { _ in
            let whole = CGRect(x: 0, y: 0, width: side, height: side)
            ink.setFill()
            UIBezierPath(ovalIn: whole).fill()
            paper.setFill()
            UIBezierPath(ovalIn: whole.insetBy(dx: 1.5, dy: 1.5)).fill()
            ink.setFill()
            UIBezierPath(ovalIn: whole.insetBy(dx: 4.5, dy: 4.5)).fill()
        }
        slider.setThumbImage(knob, for: .normal)
        slider.setThumbImage(knob, for: .highlighted)
    }

    @MainActor final class Coordinator: NSObject {
        var value: Binding<Double>
        var dark: Bool?

        init(value: Binding<Double>) { self.value = value }

        @objc func moved(_ slider: UISlider) { value.wrappedValue = Double(slider.value) }
    }
}

/// Ein großes Foto mit zwei Umrissen: damals gestrichelt, heute durchgezogen.
/// Der Schieber blendet vom früheren zum neueren Foto und lässt den Umriss mitwachsen.
struct KringelCompare: View {
    let before: ComparePhoto
    let after: ComparePhoto
    var height: CGFloat = 240
    /// Gerade gespeichertes Kontrollfoto: Einmal wird aus dem Kringel vom letzten Mal der von heute.
    var grows: UUID? = nil
    /// 0 = früheres Foto, 1 = neuestes.
    @State private var moment: Double = 1
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// So lange wächst der Kringel, in Sekunden; davor steht kurz der alte, bis die Prüfung ganz geschlossen ist.
    static let growing: Double = 0.8
    private static let steps = 32

    /// Stand nach `step` von `steps` Schritten: weich los, weich an.
    static func moment(at step: Int, of steps: Int) -> Double {
        guard steps > 0 else { return 1 }
        let share = min(max(Double(step) / Double(steps), 0), 1)
        return share * share * (3 - 2 * share)
    }

    private var isComparable: Bool {
        guard let old = before.sample.outline, let new = after.sample.outline else { return false }
        return old.isComparable(to: new)
    }

    /// Wer den Schieber anfasst, übernimmt sofort.
    private var byHand: Binding<Double> {
        Binding(get: { moment }, set: { FreshPhoto.shared.id = nil; moment = $0 })
    }

    var body: some View {
        VStack(spacing: 4) {
            WallPicture(image: after.image, outline: after.sample.outline, old: before.sample.outline, earlier: before.image, amount: moment,
                        zoom: WallPicture.seriesZoom)
                .frame(height: height)
                // Das Foto reicht bis an beide Ränder; der Text daneben bleibt eingerückt.
                .padding(.horizontal, -Style.gutter)
            InkSlider(value: byHand, label: T("compare.slider"))
                .frame(height: 44)
                .padding(.top, 6)
            HStack(alignment: .top) {
                Text(before.dayText).foregroundStyle(Style.mute)
                Spacer(minLength: 12)
                Text(after.dayText).fontWeight(.semibold).foregroundStyle(Style.ink)
            }
            .font(Style.text(15, relativeTo: .subheadline))
        }
        .onAppear {
            if let shot = UserDefaults.standard.string(forKey: "shotMoment"), let value = Double(shot) { moment = value }
        }
        .task(id: grows) { await grow() }
    }
}

extension KringelCompare {
    /// Läuft genau einmal je gespeichertem Foto. Bricht die Seite oder der Finger ab, steht gleich der heutige Stand da.
    @MainActor
    private func grow() async {
        guard let grows else { return }
        guard isComparable, !reduceMotion else {
            FreshPhoto.shared.id = nil
            return
        }
        moment = 0
        try? await Task.sleep(for: .milliseconds(600))
        for step in 1...Self.steps {
            guard !Task.isCancelled, FreshPhoto.shared.id == grows else { break }
            moment = Self.moment(at: step, of: Self.steps)
            try? await Task.sleep(for: .seconds(Self.growing / Double(Self.steps)))
        }
        // Hat der Finger übernommen, bleibt sein Stand.
        guard FreshPhoto.shared.id == grows else { return }
        moment = 1
        if !Task.isCancelled { Haptics.tick() }
        FreshPhoto.shared.id = nil
    }
}

/// Das gerade gespeicherte Foto, solange sein Kringel noch nicht gewachsen ist.
@MainActor @Observable
final class FreshPhoto {
    static let shared = FreshPhoto()
    var id: UUID?
}

/// Vergleich mit Urteil in Worten und dem Satz, worauf es beruht.
struct CompareCard: View {
    let before: ComparePhoto
    let after: ComparePhoto
    var height: CGFloat = 240
    /// Auf der Seite der Stelle steht das Urteil unter Ort und Dringlichkeit statt am Foto.
    var showsVerdict = true
    var grows: UUID? = nil

    private var comparison: Growth.Comparison { Growth.compare(before.sample, after.sample) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            KringelCompare(before: before, after: after, height: height, grows: grows)
            if showsVerdict {
                VerdictText(comparison: comparison, since: before.date ?? .now, change: Growth.percentChange(before.sample, after.sample))
            }
        }
    }
}

/// „Wirkt größer als am 8. Dezember“ und darunter die Grundlage des Urteils. In Tinte: Orange gehört auf diesen Seiten der Dringlichkeit.
struct VerdictText: View {
    let comparison: Growth.Comparison
    let since: Date
    var change: Int? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(comparison.sentence(since.dayAndMonth) + (change.map { $0 > 0 ? " (+\($0) %)" : " (\($0) %)" } ?? ""))
                .font(Style.heading(17)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            if comparison.trend == .gone {
                Text(T("spots.gone.note")).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(comparison.basis.note)
                .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Räume zum Antippen, zwei nebeneinander, bei sehr großer Schrift einer je Zeile.
struct RoomGrid: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var room: Room?

    var body: some View {
        let columns = Array(repeating: GridItem(.flexible()), count: typeSize.isAccessibilitySize ? 1 : 2)
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(Room.allCases) { item in
                Button { room = item; Haptics.tick() } label: {
                    Label(item.title, systemImage: item.symbol)
                        .font(Style.text(15, relativeTo: .subheadline, bold: room == item))
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .padding(.horizontal, 12)
                        .foregroundStyle(room == item ? Style.paper : Style.ink)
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
    @Query(filter: #Predicate<Spot> { $0.resolvedAt == nil }, sort: \Spot.createdAt, order: .reverse) private var openSpots: [Spot]

    let image: UIImage?
    @Binding var outline: Outline?
    @Binding var date: PhotoDate?
    /// Tag des nächsten Kontrollfotos.
    let due: Date
    let onSave: (Room, String, Spot?, Bool) -> Void
    private let presetRoom: Room?

    /// Ohne Vorauswahl: Der Raum steht später in der Mängelanzeige.
    @State private var room: Room?
    @State private var label = ""
    @State private var remind = true
    @State private var showOutline = false

    init(image: UIImage?, outline: Binding<Outline?>, date: Binding<PhotoDate?>, presetRoom: Room? = nil, due: Date, onSave: @escaping (Room, String, Spot?, Bool) -> Void) {
        self.image = image
        _outline = outline
        _date = date
        self.due = due
        self.onSave = onSave
        self.presetRoom = presetRoom
        _room = State(initialValue: presetRoom)
    }

    private var hasChanges: Bool { room != presetRoom || !label.isEmpty }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let image {
                        Button { showOutline = true } label: {
                            HStack(spacing: 14) {
                                KringelCutout(image: image, outline: outline,
                                              scale: KringelCutout.scale(for: [outline].compactMap { $0 }, maxWidth: 72, maxHeight: 72), fallback: 60)
                                    .frame(width: 72)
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
                    PhotoDateField(value: $date)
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
                    .tint(Style.ink)
                    .softCard(padding: 14)
                    Button(T("save.cta")) { if let room { onSave(room, label, nil, remind) } }
                        .buttonStyle(.chalkPrimary)
                        .disabled(room == nil || date == nil)
                    if room == nil || date == nil {
                        Text(room == nil ? T("save.needsRoom") : T("save.needsDate"))
                            .font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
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
                                .disabled(date == nil)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .wandBackground()
            .interactiveDismissDisabled(hasChanges)
            .navigationTitle(T("save.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { DraftCancel(hasChanges: hasChanges) }
            }
            .fullScreenCover(isPresented: $showOutline) {
                if let image { OutlineSheet(image: image, current: outline) { outline = $0 } }
            }
        }
    }
}

/// Aufklappbarer Block des Befunds: feine Linie, Titel, Pfeil.
struct FoldBlock<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let id: String
    let title: String
    @Binding var open: Set<String>
    @ViewBuilder let content: () -> Content

    private var isOpen: Bool { open.contains(id) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Button {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
                    if isOpen { open.remove(id) } else { open.insert(id) }
                }
            } label: {
                HStack(spacing: 10) {
                    Text(title).font(Style.heading(17)).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(Style.mute)
                        .rotationEffect(.degrees(isOpen ? 180 : 0)).accessibilityHidden(true)
                }
                .foregroundStyle(Style.ink)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
                .overlay(alignment: .top) { Hairline() }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(isOpen ? T("a11y.expanded") : T("a11y.collapsed"))
            if isOpen {
                content()
                Color.clear.frame(height: 4).accessibilityHidden(true)
            }
        }
    }
}
