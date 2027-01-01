import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis: oben in Worten, was sich verändert hat, darunter das frühere Foto und das neue, dann, ob es am Licht
/// liegen kann. Zählt das Foto nicht, sagt die Seite genau das und bietet ein neues am Fenster an.
struct ShadeResultView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \StainEntry.date, order: .reverse) private var diary: [StainEntry]
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]

    let scan: ScanResult<SmileAnalysis>
    /// Aufnahmetag eines älteren Fotos aus der Mediathek; `nil` = heute.
    let libraryDay: Date?
    /// `true` = das Foto liegt jetzt im Verlauf.
    let onDone: (Bool) -> Void

    @State private var savedID: UUID?
    @State private var showCorrection = false
    @State private var light: LightCheck.Result?
    /// Erst nach der Messung am Blatt steht fest, ob das Foto zählt.
    @State private var isMeasured = false
    @State private var picture: SmilePicture?
    @State private var reminder: ReminderState = .open
    @State private var isShown = false
    /// Gemerkte Angabe zu Kronen und Füllungen.
    @State private var note = Restorations.note

    private enum ReminderState { case open, set, denied }

    @State private var asksDiscard = false
    @State private var saveFailed = false
    /// Mitteilungen noch nie gefragt: Vor dem Sichern steht da, wozu das iPhone gleich fragt.
    @State private var willAskReminder = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    /// Ein zählendes, noch nicht gesichertes Ergebnis ginge beim Schließen verloren.
    static func asksBeforeClosing(isSaved: Bool, isMisleading: Bool) -> Bool { !isSaved && !isMisleading }

    private var isKept: Bool { savedID != nil || checks.contains { $0.captureID == scan.captureID } }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var analysis: SmileAnalysis { scan.output }
    private var conditions: PhotoConditions { analysis.conditions }
    private var comparability: Comparability { conditions.adjustedComparability(light: light) }
    private var isMisleading: Bool { comparability == .poor }
    private var range: ClosedRange<Int> { analysis.stageRange }
    private var others: [SmileCheck] { TrendSet.comparable(checks).filter { $0.id != savedID && $0.captureID != scan.captureID } }
    /// Vergleichbare Fotos vor diesem, neueste zuerst. Ein älteres Foto wird nur mit denen verglichen, die vor ihm entstanden.
    private var earlier: [SmileCheck] { others.filter { $0.date <= day } }
    /// Es gibt schon neuere Fotos als dieses: Den Vergleich über alle zeigt erst der Verlauf.
    private var isBetween: Bool { libraryDay != nil && earlier.count < others.count }
    private var day: Date { libraryDay ?? .now }
    private var dayLabel: String { libraryDay.map { Day.short($0) } ?? T("result.today") }
    /// Mit diesem Foto beginnt der Vergleich.
    private var first: SmileCheck? {
        let oldestFirst = Array(earlier.reversed()), start = comparison?.start ?? 0
        return oldestFirst.indices.contains(start) ? oldestFirst[start] : oldestFirst.first
    }
    private var last: SmileCheck? { earlier.first }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    /// Neue Gestaltung: die allererste Farbstufe, noch ohne früheres oder späteres Foto.
    private var isBoldFirst: Bool { isBold && !isMisleading && others.isEmpty }
    /// Neue Gestaltung: Das Foto zählt nicht.
    private var isBoldPoor: Bool { isBold && isMisleading }
    private var tips: [String] {
        CareTips.merged(diary: StainLoad.topKinds(diary), habits: AppRecipe.habits, ai: analysis.careTips)
    }

    /// Über alle zählenden Fotos und dieses, wie später im Verlauf.
    private var comparison: ShadeTrend.Comparison? {
        ShadeTrend.compare(earlier.reversed().map(\.reading) + [ShadeReading(stage: analysis.stage, quality: comparability, date: day)])
    }

    private var overall: ShadeTrend? { comparison?.trend }

    private var story: SmileStory {
        if isMisleading { return SmileStory.misleading(conditions, light: light) }
        // Bis zum vierten Foto steht oben die aktuelle Stufe, der Fortschritt darunter.
        if let first, let overall, !overall.isTooEarly { return SmileStory.against(overall, date: first.date) }
        return SmileStory(title: T("group.\(ShadeScale.group(of: analysis.stage))"),
                          detail: T("result.range", range.lowerBound, range.upperBound))
    }

    var body: some View {
        PhotoTopPage {
            VStack(alignment: .leading, spacing: 16) {
                headline
                if !isLarge, isBoldFirst || isBoldPoor { ResultPhotos(before: before, picture: picture, label: dayLabel) } else { photos }
                // Größte Schrift: erst die Fotos sehen, dann sichern.
                if isLarge { actions.padding(.horizontal, Smile.margin).dynamicTypeSize(...DynamicTypeSize.accessibility2) } else { firstAnswer }
            }
            .padding(.bottom, 16)
            // Mit früherem Foto füllt das Wichtigste das erste Bild; die nächste Überschrift beginnt erst beim Rollen.
            // Größte Schrift: Die Leisten folgen direkt, sonst bliebe unter dem Knopf eine leere Fläche.
            .firstScreen(before != nil && !isLarge)
        } content: {
            // Größte Schrift: Der Knopf steht direkt unter den Fotos, die Leisten folgen. Die Stufen stehen schon beim Datum.
            if isLarge {
                fields.padding(.top, 20)
                firstAnswer.padding(.top, 20)
            }
            VStack(alignment: .leading, spacing: 28) { more }
                .padding(.horizontal, Smile.margin)
                .padding(.top, 20)
                .padding(.bottom, 28)
        }
        .overlay(alignment: .topTrailing) {
            RoundButton(symbol: "xmark", label: T("common.close"), isBar: true) { close() }
                .padding(.trailing, Smile.margin)
                .padding(.top, 8)
        }
        .bottomActions(isShown: !isLarge) { actions }
        .task { await prepare() }
        .sheet(isPresented: $showCorrection) { correctionSheet }
        .confirmationDialog(T("result.close.title"), isPresented: $asksDiscard, titleVisibility: .visible) {
            Button(T("next.save.action"), action: save)
            Button(T("result.close.discard"), role: .destructive) { onDone(false) }
        }
    }

    private func close() {
        if Self.asksBeforeClosing(isSaved: isKept, isMisleading: isMisleading) { asksDiscard = true } else { onDone(savedID != nil) }
    }

    private func prepare() async {
        if scan.opensCorrectionForShot { showCorrection = true }
        let image = scan.image
        // Nur die Beispielfotos der Bildschirmfotos: reine Mund-Ausschnitte, der Mund liegt an bekannter Stelle.
        let fallback = scan.isDemo ? Sample.today.lips?.box : nil
        let found = await Task.detached(priority: .userInitiated) { () -> (SmilePicture, LightCheck.Result?) in
            let picture = SmileFinder.picture(image)
            return (picture, picture.light(fallback: fallback))
        }.value
        light = found.1
        picture = found.0
        isMeasured = true
        withAnimation(reduceMotion ? .easeOut(duration: 0.2) : .easeOut(duration: 0.45)) { isShown = true }
        // Signaturmoment: Erst ist das Blatt gemessen, dann steht der Satz da, mit einem leisen Tick.
        if !isMisleading { Haptics.tick() }
        if !ScreenshotSupport.isShot { willAskReminder = await Reminders.promise() == .ifAllowed }
    }

    // MARK: Fotos

    /// Aussage neben dem Schließen-Knopf; bei größter Schrift darunter, damit lange Wörter ganz bleiben.
    private var headline: some View {
        VStack(alignment: .leading, spacing: 4) {
            TitleText(story.title).padding(.trailing, isLarge ? 0 : 56)
            Text(story.detail).font(.body).foregroundStyle(Smile.mute).fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Smile.margin)
        .padding(.top, isLarge ? 60 : 10)
        .opacity(isShown ? 1 : 0)
    }

    private var before: SmileCheck? { isMisleading ? last : first }

    /// Wie überall: zuerst das frühere Foto, darunter das neue, beide gleich groß.
    private var photos: some View {
        VStack(alignment: .leading, spacing: isLarge ? 14 : 0) {
            if let before { CheckStrip(check: before, height: isLarge ? 96 : 176, value: stepText(before.countsInTrend ? before.stage : nil)) }
            VStack(alignment: .leading, spacing: 6) {
                if isLarge {
                    StripDate(dayLabel, value: stepText(isMisleading ? nil : analysis.stage)).padding(.horizontal, Smile.margin)
                }
                SmileStrip(picture: picture, height: before == nil ? 240 : (isLarge ? 96 : 176), label: isLarge ? nil : dayLabel)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(photoSpoken)
            if !isLarge { fields }
        }
    }

    /// „Stufe 6“ neben dem Datum, damit sie bei größter Schrift über dem Knopf steht. Nur im Vergleich zweier Fotos.
    private func stepText(_ stage: Int?) -> String? {
        guard !isMisleading, first != nil, let stage else { return nil }
        return T("history.step", stage)
    }

    private var photoSpoken: String {
        guard isLarge, let step = stepText(analysis.stage) else { return T("result.photo.a11y") }
        return [T("result.photo.a11y"), step].joined(separator: ", ")
    }

    /// Die geschätzte Stufe von damals und heute nebeneinander, nur wenn das neue Foto zählt.
    @ViewBuilder
    private var fields: some View {
        if !isMisleading, let first {
            ShadeSteps(before: first.shadeSide,
                       after: ShadeSteps.Side(label: dayLabel, stage: analysis.stage, range: range))
        }
    }

    // MARK: Aussage

    /// Der eine Satz und die Zeile, hinter der alles Weitere steht.
    private var firstAnswer: some View {
        VStack(alignment: .leading, spacing: 16) {
            answer
            disclosure
        }
        .padding(.horizontal, Smile.margin)
        .opacity(isMeasured ? 1 : 0)
    }

    @ViewBuilder
    private var answer: some View {
        if analysis.checkWithDentist.suggested { DentistHintView(reason: analysis.checkWithDentist.reason) }
        if isMisleading {
            Fact(title: T("poor.notCounted"), detail: T("poor.why"), tone: Smile.lamp)
            if !analysis.costsFreeScan, !core.purchases.hasAccess {
                Text(T("poor.free")).font(.subheadline).foregroundStyle(Smile.ink).fixedSize(horizontal: false, vertical: true)
            }
            if isBoldPoor { RetakeSteps(steps: RetakePlan.steps(conditions, light: light)) }
            // Neue Gestaltung: Das letzte gute Foto steht mit Datum schon oben.
            if let last, !isBoldPoor { Text(T("poor.lastGood", Day.long(last.date))).font(.subheadline).foregroundStyle(Smile.mute) }
        } else if isBoldFirst {
            firstStage
        } else {
            // Mit früherem Foto zeigen die schmalen Leisten den Unterschied; die ganze Leiste steht unter „Mehr zu diesem Foto“.
            if first == nil { ladder }
            Text(verdict).font(.body.weight(.semibold)).foregroundStyle(Smile.ink).fixedSize(horizontal: false, vertical: true)
            // Noch kein Vergleich: Dafür stehen Fotoqualität und Tipp offen da.
            if isEarly {
                quality
                photoTip
            }
        }
    }

    /// Die erste Stufe: was sie auf der Leiste bedeutet und wie viele Fotos der Vergleich noch braucht.
    @ViewBuilder
    private var firstStage: some View {
        BigLadder(range: range)
        VStack(alignment: .leading, spacing: 2) {
            SubTitle(overall?.title ?? T("early.title"))
            Text(overall?.verdict ?? verdict).font(.body).foregroundStyle(Smile.mute).fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
        SeriesSlots(picture: picture).padding(.horizontal, -Smile.margin)
        quality
        photoTip
    }

    private var isEarly: Bool { !isMisleading && overall?.isTooEarly == true }

    private var quality: some View {
        Fact(title: T("result.comparability.\(comparability.rawValue)"), detail: SmileStory.conditions(conditions, light: light))
    }

    @ViewBuilder
    private var photoTip: some View {
        if !analysis.photo.tip.isEmpty { paragraph(analysis.photo.tip) }
    }

    private var ladder: some View {
        ShadeLadder(range: range, label: libraryDay == nil ? T("ladder.today") : dayLabel, earlier: first?.shadeRange, earlierLabel: first.map { Day.short($0.date) })
    }

    /// Der eine Satz unter den Leisten. Alles Weitere (Licht, Sicherheit) steht unter „Mehr zu diesem Foto“.
    private var verdict: String {
        if isBetween { return T("result.dated.between") }
        guard let overall else { return SmileStory.conditions(conditions, light: light) }
        return overall.isTooEarly ? [overall.title, overall.verdict].joined(separator: ". ") : overall.verdict
    }

    // MARK: Mehr

    private var disclosure: some View {
        DisclosureGroup {
            details.padding(.top, 8)
        } label: {
            Text(T("result.more")).font(.body).foregroundStyle(Smile.ink).frame(minHeight: 44)
        }
        .disclosureGroupStyle(RowDisclosure())
    }

    @ViewBuilder
    private var more: some View {
        if let goal = GoalNote.make(OnboardingStore.load()) { Fact(title: goal.title, detail: goal.detail) }
        if !analysis.visibleStains.isEmpty || !analysis.shade.even { observations }
        if !tips.isEmpty {
            PageSection(T("result.tips")) {
                ForEach(Array(tips.enumerated()), id: \.offset) { _, tip in paragraph(tip) }
            }
        }
        // Schwangerschaft, Dauer, Schmerzen: offen, nicht hinter „Mehr zu diesem Foto“.
        if WhiteningPlan.method != .none { Fact(title: T("whitening.care.title"), detail: T("whitening.care")) }
        ConfidenceBadge(analysis.trustLevel, style: .dots)
        if scan.canReanalyze {
            Button(T("result.correct")) { showCorrection = true }.buttonStyle(PillStyle(.soft))
        }
        if !note.isEmpty { remembered }
        if scan.isDemo { DemoPill() }
        MedicalDisclaimer(text: T("result.disclaimer"))
    }

    /// Die gemerkte Angabe geht nicht von selbst mit: Sie steht hier, und ein Tipp schickt sie mit oder löscht sie.
    private var remembered: some View {
        VStack(alignment: .leading, spacing: 10) {
            small(Restorations.line)
            if scan.canReanalyze {
                Button(T("restorations.send")) { scan.reanalyze([T("correct.restorations"): note]) }.buttonStyle(PillStyle(.soft))
            }
            Button(T("restorations.delete")) {
                Restorations.reset()
                note = ""
            }
            .font(.body).foregroundStyle(Smile.accent).frame(minHeight: 44)
        }
    }

    /// Einen Tipp tiefer: Vergleichbarkeit, Messung am Blatt, Tipp zur Aufnahme und die Erwartung an die laufende Aufhellung.
    private var details: some View {
        VStack(alignment: .leading, spacing: 12) {
            if isMisleading { paragraph(T("poor.range", range.lowerBound, range.upperBound)) } else {
                if first != nil { ladder }
                if !isEarly { quality }
            }
            if conditions.paper, let light {
                Fact(title: T("cond.cast.\(light.cast.rawValue)"), detail: T("cond.cast.d"))
            }
            if !isEarly { photoTip }
            if WhiteningPlan.method != .none {
                Fact(title: WhiteningPlan.method.title, detail: WhiteningPlan.method.expectation)
                small(T("whitening.restorations"))
            }
            small(ShadeTrend.rule)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var observations: some View {
        PageSection(T("result.seen")) {
            ForEach(Array(analysis.visibleStains.enumerated()), id: \.offset) { _, stain in
                Fact(title: T("seen.\(stain.kind)"), detail: stain.location.isEmpty ? T("seen.surface") : stain.location)
            }
            if !analysis.shade.even && !analysis.shade.evenNote.isEmpty {
                Fact(title: T("seen.uneven"), detail: analysis.shade.evenNote)
            }
            small(T("seen.footer"))
        }
    }

    private func paragraph(_ text: String) -> some View {
        Text(text).font(.body).foregroundStyle(Smile.ink).fixedSize(horizontal: false, vertical: true)
    }

    private func small(_ text: String) -> some View {
        Text(text).font(.footnote).foregroundStyle(Smile.mute).fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Knöpfe

    private var actions: some View {
        buttons.disabled(!isMeasured)
    }

    private var buttons: some View {
        VStack(spacing: 10) {
            if let status {
                Text(status).font(.subheadline).foregroundStyle(Smile.mute)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
            if savedID != nil || reminder == .set {
                Button(T("common.done")) { onDone(savedID != nil) }.buttonStyle(PillStyle())
            } else if isBoldPoor {
                retakeButtons
            } else if isMisleading {
                let layout = isLarge ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
                layout {
                    Button(T("poor.save"), action: save).buttonStyle(PillStyle(.soft, fillsHeight: true))
                    Button(T("poor.remind"), action: remind).buttonStyle(PillStyle(fillsHeight: true))
                }
                .fixedSize(horizontal: false, vertical: true)
            } else {
                Button(T("next.save.action"), action: save).buttonStyle(PillStyle())
            }
        }
    }

    /// Neues Foto, Erinnerung oder trotzdem sichern: Bei Tageslicht ist das neue Foto der Hauptknopf, abends die Erinnerung.
    @ViewBuilder
    private var retakeButtons: some View {
        let remindsFirst: Bool = RetakePlan.remindsFirst(hour: RetakePlan.hour())
        let layout = isLarge ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        if remindsFirst {
            Button(T("poor.remind"), action: remind).buttonStyle(PillStyle())
        } else {
            Button(action: scan.retake) { CameraLabel(T("scan.button")) }.buttonStyle(PillStyle())
        }
        layout {
            if remindsFirst {
                Button(T("scan.button"), action: scan.retake).buttonStyle(PillStyle(.soft, fillsHeight: true))
            } else {
                Button(T("poor.remind"), action: remind).buttonStyle(PillStyle(.soft, fillsHeight: true))
            }
            Button(T("poor.save"), action: save).buttonStyle(PillStyle(.soft, fillsHeight: true))
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var status: String? {
        if reminder == .denied { return T("reminder.denied") }
        if saveFailed, savedID == nil { return T("result.save.failed") }
        if savedID != nil {
            if let libraryDay { return T("next.saved.dated", libraryDay.inTextLanguage()) }
            guard !isMisleading, let next = PhotoRhythm.nextPhoto(after: .now) else { return T("next.saved.title") }
            return T("next.saved.detail", Day.full(next))
        }
        if reminder == .set { return T("reminder.window.set") }
        return willAskReminder && !isMisleading ? T("result.rem.note") : nil
    }

    private func remind() {
        Task {
            reminder = await WindowReminder.schedule() ? .set : .denied
            PhotoRhythm.replan(context)
        }
    }

    private func save() {
        guard savedID == nil else { return }
        let counts = !isMisleading
        // Nie still ohne das Foto sichern: Das Ergebnis bleibt offen, und die App sagt es.
        guard let photo = scan.image.jpegData(compressionQuality: 0.7) else {
            saveFailed = true
            return
        }
        guard let id = SmileSaver.save(analysis, photo: photo, light: light, captureID: scan.captureID, date: day, in: context) else {
            saveFailed = true
            return
        }
        savedID = id
        Haptics.success()
        let all = (try? context.fetch(FetchDescriptor<SmileCheck>())) ?? []
        Achievements.evaluate(checks: all, diary: diary, badges: badges)
        core.notePositiveMoment()
        // Ein älteres Foto ersetzt das am Fenster nicht.
        if counts && libraryDay == nil { WindowReminder.cancel() }
        PhotoRhythm.replan(context, asks: true)
    }

    private var correctionSheet: some View {
        CorrectionSheet(
            title: T("correct.title"),
            fields: [
                CorrectionField(label: T("correct.light"), placeholder: T("correct.light.ph")),
                CorrectionField(label: T("correct.paper"), placeholder: T("correct.paper.ph")),
                CorrectionField(label: T("correct.restorations"), placeholder: T("correct.restorations.ph"))
            ]
        ) { changes in
            showCorrection = false
            if let entered = changes[T("correct.restorations")] {
                Restorations.note = entered
                note = Restorations.note
            }
            scan.reanalyze(changes)
        }
    }
}

/// Sichert ein Ergebnis im Verlauf. Dieselbe Aufnahme, neu eingeschätzt, ersetzt ihren Eintrag.
/// `nil`, wenn das Sichern scheitert: Dann steht alles wie davor.
@MainActor
enum SmileSaver {
    static func save(_ analysis: SmileAnalysis, photo: Data?, light: LightCheck.Result?, captureID: UUID, date: Date = .now,
                     in context: ModelContext, persist: (ModelContext) throws -> Void = { try $0.save() }) -> UUID? {
        let saved = (try? context.fetch(FetchDescriptor<SmileCheck>())) ?? []
        let check: SmileCheck
        if let known = saved.first(where: { $0.captureID == captureID }) {
            known.apply(analysis, light: light)
            check = known
        } else {
            check = SmileCheck(analysis: analysis, photo: photo, date: date, whitening: WhiteningPlan.method(on: date), light: light, captureID: captureID)
            context.insert(check)
        }
        let id = check.id
        do {
            try persist(context)
        } catch {
            context.rollback()
            return nil
        }
        return id
    }
}

/// „Lieber anschauen lassen“: im Ergebnis und später beim gesicherten Foto.
struct DentistHintView: View {
    let reason: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("result.dentist")).font(.body.weight(.semibold)).foregroundStyle(Smile.ink)
            Text(reason).font(.body).foregroundStyle(Smile.ink)
            Text(T("result.dentist.body")).font(.subheadline).foregroundStyle(Smile.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}
