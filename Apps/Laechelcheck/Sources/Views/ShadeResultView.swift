import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis: das neue Foto über dem ersten vergleichbaren, darunter in Worten, was sich verändert hat und ob das am Licht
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
    /// `true` = das Foto liegt jetzt im Verlauf.
    let onDone: (Bool) -> Void

    @State private var savedID: UUID?
    @State private var showCorrection = false
    @State private var light: LightCheck.Result?
    @State private var picture: SmilePicture?
    @State private var reminder: ReminderState = .open
    @State private var isShown = false

    private enum ReminderState { case open, set, denied }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var analysis: SmileAnalysis { scan.output }
    private var conditions: PhotoConditions { analysis.conditions }
    private var comparability: Comparability { conditions.adjustedComparability(light: light) }
    private var isMisleading: Bool { comparability == .poor }
    private var range: ClosedRange<Int> { analysis.stageRange }
    /// Vergleichbare Fotos vor diesem, neueste zuerst.
    private var earlier: [SmileCheck] { TrendSet.comparable(checks).filter { $0.id != savedID } }
    private var first: SmileCheck? { earlier.last }
    private var last: SmileCheck? { earlier.first }
    private var tips: [String] {
        CareTips.merged(diary: StainLoad.topKinds(diary), habits: AppRecipe.habits, ai: analysis.careTips)
    }

    private func trend(against check: SmileCheck) -> ShadeTrend {
        ShadeTrend.between(previous: check.stage, previousQuality: check.comparability,
                           current: analysis.stage, currentQuality: comparability)
    }

    private var story: SmileStory {
        if isMisleading { return SmileStory.misleading(conditions, light: light) }
        if let first { return SmileStory.against(trend(against: first), date: first.date) }
        return SmileStory(title: T("group.\(ShadeScale.group(of: analysis.stage))"),
                          detail: T("result.range", range.lowerBound, range.upperBound))
    }

    /// Zweiter Satz: gegen das letzte Foto. Bei nur einem früheren Foto steht das Wesentliche schon im Titel.
    private var sinceLast: SmileStory? {
        guard !isMisleading, let last, let first else { return nil }
        let change = trend(against: last)
        if last.id == first.id {
            guard case .withinNoise = change else { return nil }
        }
        return SmileStory.sinceLast(change, date: last.date)
    }

    var body: some View {
        PhotoTopPage {
            photos
        } content: {
            VStack(alignment: .leading, spacing: 20) {
                answer
                more
            }
            .padding(.horizontal, Smile.margin)
            .padding(.top, 20)
            .padding(.bottom, 28)
        }
        .overlay(alignment: .topLeading) {
            RoundButton(symbol: "xmark", label: T("common.close"), onPhoto: true) { onDone(savedID != nil) }
                .padding(.leading, Smile.margin)
                .padding(.top, 8)
        }
        .bottomActions(isShown: !isLarge) { actions }
        .task { await prepare() }
        .sheet(isPresented: $showCorrection) { correctionSheet }
    }

    private func prepare() async {
        if !scan.isDemo || UserDefaults.standard.bool(forKey: "shotScan") { light = LightCheck.measure(scan.image) }
        if scan.opensCorrectionForShot { showCorrection = true }
        let image = scan.image
        picture = await Task.detached(priority: .userInitiated) { SmileFinder.picture(image) }.value
        withAnimation(reduceMotion ? .easeOut(duration: 0.2) : .easeOut(duration: 0.45)) { isShown = true }
    }

    // MARK: Fotos

    private var photos: some View {
        VStack(alignment: .leading, spacing: isLarge ? 10 : 0) {
            SmileStrip(picture: picture, height: first == nil ? 320 : 232, label: isLarge ? nil : T("result.today"),
                       anchorY: 0.6, labelY: 0.69)
                // Oben liegt der Schließen-Knopf, deshalb steht „Heute“ bei größter Schrift unten im Foto.
                .overlay(alignment: .bottomLeading) {
                    if isLarge {
                        Text(T("result.today"))
                            .font(.title3.weight(.semibold))
                            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                            .foregroundStyle(Smile.paperInk)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(.white, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .padding(12)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("result.photo.a11y"))
            if let below = isMisleading ? last : first {
                CheckStrip(check: below, height: 122)
            }
        }
    }

    // MARK: Aussage

    @ViewBuilder
    private var answer: some View {
        TitleBlock(title: story.title, detail: story.detail)
            .opacity(isShown ? 1 : 0)
            .offset(y: isShown || reduceMotion ? 0 : 12)
        if analysis.checkWithDentist.suggested { dentist }
        if isMisleading {
            Fact(title: T("poor.notCounted"), detail: T("poor.why"), tone: Smile.lamp)
            if let last { Text(T("poor.lastGood", Day.long(last.date))).font(.subheadline).foregroundStyle(Smile.mute) }
        } else {
            ShadeLadder(range: range, label: T("ladder.today"), earlier: first.map { $0.lowStage...max($0.lowStage, $0.highStage) },
                        earlierLabel: first.map { Day.short($0.date) })
            if let sinceLast {
                Fact(title: sinceLast.title, detail: sinceLast.detail)
                Rule()
            }
            Fact(title: T("result.comparability.\(comparability.rawValue)"), detail: SmileStory.conditions(conditions, light: light))
        }
        Text(T("result.short")).font(.footnote).foregroundStyle(Smile.mute).fixedSize(horizontal: false, vertical: true)
        if isLarge { actions }
    }

    private var dentist: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("result.dentist")).font(.body.weight(.semibold)).foregroundStyle(Smile.ink)
            Text(analysis.checkWithDentist.reason).font(.body).foregroundStyle(Smile.ink)
            Text(T("result.dentist.body")).font(.subheadline).foregroundStyle(Smile.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    // MARK: Mehr

    @ViewBuilder
    private var more: some View {
        if !analysis.visibleStains.isEmpty || !analysis.shade.even { observations }
        if !tips.isEmpty {
            PageSection(T("result.tips")) {
                ForEach(Array(tips.enumerated()), id: \.offset) { _, tip in paragraph(tip) }
            }
        }
        if WhiteningPlan.method != .none {
            PageSection(T("result.whitening")) {
                Fact(title: WhiteningPlan.method.title, detail: WhiteningPlan.method.expectation)
                small(T("whitening.restorations"))
            }
        }
        PageSection(T("result.conditions")) {
            if isMisleading { paragraph(T("poor.range", range.lowerBound, range.upperBound)) }
            if conditions.paper, let light {
                Fact(title: T("cond.cast.\(light.cast.rawValue)"), detail: T("cond.cast.d"))
            }
            if !analysis.photo.tip.isEmpty { paragraph(analysis.photo.tip) }
            ConfidenceBadge(analysis.trustLevel, style: .dots)
            small(T("source.trend"))
        }
        if scan.canReanalyze {
            Button(T("result.correct")) { showCorrection = true }.buttonStyle(PillStyle(.soft))
        }
        if scan.isDemo { DemoPill() }
        MedicalDisclaimer(text: T("result.disclaimer"))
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

    @ViewBuilder
    private var actions: some View {
        VStack(spacing: 10) {
            if let status {
                Text(status).font(.subheadline).foregroundStyle(Smile.mute)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
            if savedID != nil || reminder == .set {
                Button(T("common.done")) { onDone(savedID != nil) }.buttonStyle(PillStyle())
            } else if isMisleading {
                let layout = isLarge ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
                layout {
                    Button(T("poor.save"), action: save).buttonStyle(PillStyle(.soft))
                    Button(T("poor.remind"), action: remind).buttonStyle(PillStyle())
                }
            } else {
                Button(T("next.save.action"), action: save).buttonStyle(PillStyle())
            }
        }
    }

    private var status: String? {
        if reminder == .denied { return T("reminder.denied") }
        if savedID != nil {
            guard !isMisleading, let next = PhotoRhythm.nextPhoto(after: .now) else { return T("next.saved.title") }
            return T("next.saved.detail", Day.full(next))
        }
        return reminder == .set ? T("reminder.window.set") : nil
    }

    private func remind() {
        Task { reminder = await WindowReminder.schedule() ? .set : .denied }
    }

    private func save() {
        guard savedID == nil else { return }
        let counts = !isMisleading
        let photo = scan.image.jpegData(compressionQuality: 0.7)
        let check = SmileCheck(analysis: analysis, photo: photo, whitening: WhiteningPlan.method, comparability: comparability)
        savedID = check.id
        context.insert(check)
        try? context.save()
        Haptics.success()
        let all = (try? context.fetch(FetchDescriptor<SmileCheck>())) ?? []
        Achievements.evaluate(checks: all, diary: diary, badges: badges)
        core.notePositiveMoment()
        if counts { WindowReminder.cancel() }
        Task {
            if await Reminders.requestPermission() { await PhotoRhythm.schedule(after: .now) }
        }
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
            scan.reanalyze(changes)
        }
    }
}
