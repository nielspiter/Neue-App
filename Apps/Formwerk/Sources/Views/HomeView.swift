import SwiftUI
import SwiftData
import PhotoCore

/// Start: Tage bis zum nächsten Foto, daneben die halbe Körperlinie nah herangeholt mit den zwei gemessenen Veränderungen groß.
/// Darunter in je einer Zeile, was bis dahin dran ist, und die Trainingswoche; die zwei Knöpfe stehen fest über der Leiste.
struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \CheckIn.date) private var checkIns: [CheckIn]
    @Query(sort: \Workout.date, order: .reverse) private var workouts: [Workout]

    /// Heute; wechselt um Mitternacht und bei der Rückkehr in die App.
    let now: Date
    let onCheckIn: () -> Void
    let onCompare: () -> Void

    @State private var showsExercises = false
    /// Neue Gestaltung, nur in Testversionen wählbar.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    private var plan: BodyPlan? { planStore.plan }
    private var latest: CheckIn? { checkIns.last }
    private var assessed: CheckIn? { checkIns.last { $0.analysisData != nil } }
    private var week: [Workout] { workouts.inWeek(of: now) }
    private var weekGoal: Int { plan?.trainingDays ?? 3 }
    private var next: Date { plan?.nextCheckIn(after: latest?.date) ?? now }
    private var days: Int { CheckInMath.daysUntil(next, now: now) }
    private var isDue: Bool { latest == nil || days <= 0 }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    /// Fokus aus dem letzten Check-in, sonst die Wünsche aus dem Fragebogen.
    private var focus: [FocusArea] {
        if care?.pauses == true { return [] }
        if let areas = assessed?.analysis?.focus, !areas.isEmpty { return Array(areas.prefix(2)) }
        return (plan?.focusWish ?? []).prefix(2).map { FocusArea(region: $0, why: "", exercises: []) }
    }

    private var care: Care? { Care.needed(plan: plan, checkIns: checkIns) }
    private var careText: String? {
        if let care { return care.text }
        return plan?.wellbeingCaution == true && checkIns.isEmpty ? T("care.onboarding") : nil
    }

    var body: some View {
        let found = LineStory(checkIns)
        let story = care == nil ? found : found?.lineOnly
        return GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge {
                        largePage(story)
                    } else if isBold {
                        boldPage(story, size: geo.size)
                    } else {
                        page(story, size: geo.size)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 24)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !isLarge { buttons.padding(.horizontal, FormLayout.margin).padding(.vertical, 14).background(Ink.ground).softEdge() }
            }
            .background(Ink.ground.ignoresSafeArea())
            .coversStatusBar()
        }
    }

    // MARK: Aufbau

    @ViewBuilder
    private func page(_ story: LineStory?, size: CGSize) -> some View {
        if let careText {
            // Der Hinweis auf Hilfe hat Vorrang vor Figur und Übungen.
            VStack(alignment: .leading, spacing: 16) {
                header
                CareNote(text: careText)
            }
            .padding(.horizontal, FormLayout.margin)
            .padding(.top, 9)
        }
        // So hoch, dass Übungen und Trainingswoche noch über dem Auslauf der Knöpfe stehen.
        stage(story, width: size.width, height: min(max(size.height - 84 - 182, 400), 620), showsHeader: careText == nil)
        belowStage.padding(.horizontal, FormLayout.margin).padding(.top, 8)
    }

    /// Neue Gestaltung: Titel, darunter der Oberkörper mit der Messlinie, dann was die Zeichen heißen.
    @ViewBuilder
    private func boldPage(_ story: LineStory?, size: CGSize) -> some View {
        let reading = BoldHomeReading(comparison: story?.comparison, isProtected: care != nil,
                                      hidesNumbers: plan?.hidesNumbers == true, photos: checkIns.count)
        let fold: CGFloat = max(size.height - Self.boldTop - Self.buttonBar - FoldStack.edge, 0)
        // Der Gesundheitshinweis steht immer ganz über den Knöpfen; die Figur bekommt den Platz, der bleibt.
        StageStack(fold: fold, least: BoldHomeMath.leastHeight(reading)) {
            VStack(alignment: .leading, spacing: 16) {
                heading(isCompact: size.height < 640)
                // Der Hinweis auf Hilfe hat Vorrang vor Figur und Übungen.
                if let careText { CareNote(text: careText) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, FormLayout.margin)
            boldFigure(story, reading)
                .contentShape(Rectangle())
                .onTapGesture { if checkIns.count >= 2 { onCompare() } }
                .accessibilityElement(children: .contain)
                .accessibilityAction(named: T("tab.compare")) { if checkIns.count >= 2 { onCompare() } }
                // Luft zwischen Datum und Hals.
                .foldGap(Self.neckGap)
                .stageRole(.figure)
            boldCaption(story, reading).foldGap(4)
            if !focus.isEmpty {
                exerciseRow.padding(.horizontal, FormLayout.margin).stageRole(.extra)
                if showsExercises { exerciseList.padding(.horizontal, FormLayout.margin).stageRole(.unfolded) }
            }
            training.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, FormLayout.margin).stageRole(.extra)
            planOver.padding(.horizontal, FormLayout.margin).stageRole(.extra)
            disclaimer.padding(.horizontal, FormLayout.margin).foldGap(12)
        }
        .padding(.top, Self.boldTop)
    }

    private func boldFigure(_ story: LineStory?, _ reading: BoldHomeReading) -> some View {
        GeometryReader { area in
            BoldHomeStage(story: story, reading: reading, photoID: latest?.id.uuidString ?? "", size: area.size, headroom: loupeRoom)
        }
    }

    private static let boldTop: CGFloat = 20
    private static let neckGap: CGFloat = 22
    /// Höhe der festen Knöpfe mit ihrem Rand.
    private static let buttonBar: CGFloat = 84

    /// Neben einem kurzen Datum ist rechts Platz für die Lupe; ein ganzer Satz oder große Schrift braucht die Breite selbst.
    private var loupeRoom: CGFloat {
        let isShort: Bool = !isDue && typeSize <= .xLarge && careText == nil
        return isShort ? Self.neckGap + 22 : Self.neckGap - 6
    }

    private func boldCaption(_ story: LineStory?, _ reading: BoldHomeReading) -> some View {
        BoldHomeCaption(sides: story?.sides ?? LineGap.Sides(), note: reading.note, since: boldSince(story, reading),
                        showsExampleNote: reading.hasValues && ScreenshotSupport.showsExamples)
            .padding(.horizontal, FormLayout.margin)
    }

    /// Auch bei „gleich“ steht da, womit verglichen wurde.
    private func boldSince(_ story: LineStory?, _ reading: BoldHomeReading) -> String? {
        guard reading.hasValues || story?.showsGap == true, let since = story?.since else { return nil }
        return T("gap.since", since.dayWithYearIfOld(now: now))
    }

    /// Größte Schrift: ohne Figur, alles untereinander, Datum gleich unter dem Titel, beide Knöpfe rollen mit.
    /// Für die Figur ist hier kein Platz; ein angeschnittener Rest sagt nichts. Die Veränderung steht als Text da.
    private func largePage(_ story: LineStory?) -> some View {
        FoldStack(spacing: 20) {
            header
            if let careText { CareNote(text: careText) }
            buttons.foldGap(16)
            exercises
            training
            planOver
            if let story { changesInWords(story) }
            disclaimer
        }
        .padding(.horizontal, FormLayout.margin)
        .padding(.top, 9)
    }

    private var belowStage: some View {
        VStack(alignment: .leading, spacing: 8) {
            exercises
            training
            planOver
            disclaimer.padding(.top, 12)
        }
    }

    private var disclaimer: some View {
        Text(T("home.disclaimer")).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Kopf

    private var headline: String {
        if latest == nil { return T("home.first.title") }
        if isDue { return T("home.due.title") }
        return days == 1 ? T("home.next.one") : T("home.next", days)
    }

    private var subline: String {
        if latest == nil { return T("home.first.d") }
        return isDue ? T("home.due.d") : next.weekdayDay
    }

    private var header: some View { heading(isCompact: false) }

    private func heading(isCompact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            PageTitle(headline, isCompact: isCompact)
            Text(subline).font(.body).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
                // Am ersten Tag steht hier ein ganzer Satz: Er bricht um, bevor er die gestrichelte Linie berührt.
                .frame(maxWidth: latest == nil && !isLarge ? 210 : nil, alignment: .leading)
        }
    }

    // MARK: Figur mit den zwei Veränderungen

    private func stage(_ story: LineStory?, width: CGFloat, height: CGFloat, showsHeader: Bool) -> some View {
        // Halbe Figur, mit der Höhe der Fläche vergrößert: links bleibt Platz für die Schulter-Zahl, rechts für die Taille.
        let place = FigurePlace(height: height * 2.5, axisX: width - 30, crownY: height * -0.155)
        return ZStack(alignment: .topLeading) {
            figure(story, place: place, lineWidth: 2.6)
                .frame(width: width, height: height)
                .fadesOut(top: 40, bottom: 70)
            if let story { changes(story, place: place, width: width) }
            if showsHeader {
                header
                    .frame(maxWidth: width - 140, alignment: .leading)
                    .padding(.horizontal, FormLayout.margin)
                    .padding(.top, 9)
            }
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .contentShape(Rectangle())
        .onTapGesture { if checkIns.count >= 2 { onCompare() } }
        .accessibilityElement(children: .contain)
        .accessibilityAction(named: T("tab.compare")) { if checkIns.count >= 2 { onCompare() } }
    }

    @ViewBuilder
    private func figure(_ story: LineStory?, place: FigurePlace, lineWidth: CGFloat) -> some View {
        if let story {
            GrowingGap(id: latest?.id.uuidString ?? "", storageKey: "formwerk.shown.home", ticks: story.showsGap) { part in
                ZStack {
                    GapFigure(first: story.first, newest: story.newest, sides: story.sides, place: place, lineWidth: lineWidth, part: part)
                    // Im Oberkörper ist Platz: rechts vom Arm, über dem Wert der Taille.
                    ShoulderLoupe(first: story.first, newest: story.newest, sides: story.sides, place: place,
                                  center: place.point(CGPoint(x: -0.045, y: 0.232)), diameter: min(place.height * 0.075, 116), part: part)
                }
            }
        } else {
            TemplateFigure(place: place)
        }
    }

    /// Die zwei gemessenen Werte groß neben ihrem Spalt: Schulter links außen, Taille im Rumpf.
    @ViewBuilder
    private func changes(_ story: LineStory, place: FigurePlace, width: CGFloat) -> some View {
        let shoulder: CGPoint = place.point(CGPoint(x: LineGap.edge(story.newest, part: .shoulders, right: false, at: 0.215)?.x ?? -0.14, y: 0.215))
        let wider = shownChange(story.comparison?.shoulders)
        let narrower = shownChange(story.comparison?.waist)
        VStack(alignment: .leading, spacing: 10) {
            if wider == nil, narrower == nil, isWaiting(story) {
                // Das Foto zeigt etwas, aber noch kein zweites bestätigt es.
                sinceLabel(T("measure.waiting"))
            }
            if let wider {
                changeLabel(wider, .shoulders)
                if let since = sinceText(story) { sinceLabel(since) }
                ExampleValuesNote()
            }
        }
        .frame(width: max(shoulder.x - FormLayout.margin - 10, 80), alignment: .leading)
        .offset(x: FormLayout.margin, y: shoulder.y - 26)
        if let narrower, let edge = LineGap.edge(story.newest, part: .waist, right: false, at: 0.378) {
            let spot: CGPoint = place.point(edge)
            VStack(alignment: .leading, spacing: 10) {
                changeLabel(narrower, .waist)
                // „Seit dem …“ steht nur unter einem Wert: an der Schulter oder, wenn sie gleich blieb, hier.
                if wider == nil, let since = sinceText(story) { sinceLabel(since) }
            }
                // Endet am selben rechten Rand wie die Zeilen darunter.
                .frame(width: max(width - spot.x - 8 - FormLayout.margin, 70), alignment: .leading)
                .offset(x: spot.x + 8, y: spot.y - 50)
        }
    }

    private func isWaiting(_ story: LineStory) -> Bool {
        plan?.hidesNumbers != true && story.comparison?.isOpen == true
    }

    /// `nil` bei „gleich“, bei „noch unsicher“ und bei „Zahlen ausblenden“.
    private func shownChange(_ change: OutlineComparison.Change?) -> OutlineComparison.Change? {
        guard plan?.hidesNumbers != true, let change, !change.isSame else { return nil }
        return change
    }

    /// Zahl und Wort: Die Richtung steht nicht nur in der Farbe. Groß steht nur die Schulter, nie die Taille.
    private func changeLabel(_ change: OutlineComparison.Change, _ part: LineGap.Part) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(partTitle(part)).font(.subheadline.weight(.semibold)).foregroundStyle(Ink.text)
            Text(change.amount).font(.system(size: part == .shoulders ? 44 : 20, weight: .semibold)).monospacedDigit().tracking(part == .shoulders ? -1 : 0)
                .foregroundStyle(change.percent > 0 ? Ink.gapText : Ink.text)
            Text(change.word(part)).font(.subheadline).foregroundStyle(Ink.text)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(partTitle(part) + " " + change.phrase(part))
    }

    private func partTitle(_ part: LineGap.Part) -> String {
        part == .shoulders ? T("measure.shoulders") : T("measure.waist")
    }

    /// Größte Schrift: dieselben zwei Werte als Sätze.
    @ViewBuilder
    private func changesInWords(_ story: LineStory) -> some View {
        let shoulders = shownChange(story.comparison?.shoulders)
        let waist = shownChange(story.comparison?.waist)
        if shoulders != nil || waist != nil {
            VStack(alignment: .leading, spacing: 8) {
                if let shoulders { changeSentence(shoulders, .shoulders) }
                if let waist { changeSentence(waist, .waist) }
                if let since = sinceText(story) { sinceLabel(since) }
                ExampleValuesNote()
            }
        } else if isWaiting(story) {
            sinceLabel(T("measure.waiting"))
        }
    }

    private func changeSentence(_ change: OutlineComparison.Change, _ part: LineGap.Part) -> some View {
        Text(partTitle(part) + " " + change.phrase(part))
            .font(.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
    }

    private func sinceText(_ story: LineStory?) -> String? {
        guard let story, story.showsGap, let since = story.since else { return nil }
        return T("gap.since", since.dayWithYearIfOld(now: now))
    }

    private func sinceLabel(_ text: String) -> some View {
        Text(text).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Übungen

    /// Eine Zeile: was bis zum nächsten Foto dran ist. Die einzelnen Übungen klappen auf.
    @ViewBuilder
    private var exercises: some View {
        if !focus.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                exerciseRow
                if showsExercises { exerciseList }
            }
        }
    }

    @ViewBuilder
    private var exerciseRow: some View {
        let hasDetails: Bool = focus.contains { !$0.exercises.isEmpty }
        if hasDetails {
            Button { withAnimation(.easeInOut(duration: 0.2)) { showsExercises.toggle() } } label: { focusRow(hasDetails: true) }
                .buttonStyle(.plain)
                .accessibilityValue(showsExercises ? T("a11y.open") : T("a11y.closed"))
        } else {
            focusRow(hasDetails: false)
        }
    }

    private func focusRow(hasDetails: Bool) -> some View {
        let names: String = focus.map { BodyRegion.title(for: $0.region) }.joined(separator: ", ")
        return HStack(spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    focusTitle.lineLimit(1)
                    Spacer(minLength: 0)
                    Text(names).font(.subheadline).lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 0) {
                    focusTitle
                    Text(names).font(.subheadline)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if hasDetails {
                Image(systemName: "chevron.down").font(.system(size: 13, weight: .semibold)).foregroundStyle(Ink.sub)
                    .rotationEffect(.degrees(showsExercises ? 180 : 0))
                    .accessibilityHidden(true)
            }
        }
        .foregroundStyle(Ink.text)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var focusTitle: some View {
        Text(isDue ? T("home.focus") : T("home.until")).font(.body.weight(.semibold))
    }

    private var exerciseList: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(focus) { area in
                if !area.exercises.isEmpty {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(BodyRegion.title(for: area.region)).font(.subheadline.weight(.semibold))
                        Text(area.exercises.prefix(2).joined(separator: ", ")).font(.subheadline)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .foregroundStyle(Ink.text)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.bottom, 8)
    }

    // MARK: Training

    @ViewBuilder
    private var training: some View {
        if isLarge {
            // Untereinander: Neben den Ringen würde die Zeile abgeschnitten.
            VStack(alignment: .leading, spacing: 10) {
                weekText.fixedSize(horizontal: false, vertical: true)
                TrainingRings(done: week.count, goal: weekGoal)
            }
        } else {
            trainingRow
        }
    }

    private var trainingRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                weekText.lineLimit(1)
                Spacer(minLength: 8)
                TrainingRings(done: week.count, goal: weekGoal)
            }
            // Lange Wörter (Französisch, Polnisch): etwas kleiner, dafür bleiben die Ringe über den Knöpfen sichtbar.
            HStack(spacing: 12) {
                weekText.lineLimit(1).minimumScaleFactor(0.75).frame(idealWidth: 176, maxWidth: .infinity, alignment: .leading)
                TrainingRings(done: week.count, goal: weekGoal)
            }
            VStack(alignment: .leading, spacing: 10) {
                weekText
                TrainingRings(done: week.count, goal: weekGoal)
            }
        }
    }

    private var weekText: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("home.week")).font(.body.weight(.semibold)).foregroundStyle(Ink.text)
            Text(T("home.week.count", week.count, weekGoal)).font(.subheadline).foregroundStyle(Ink.sub)
            // Nach dem Abhaken steht hier der Weg zurück.
            if let last = week.first, Calendar.current.isDate(last.date, inSameDayAs: now) {
                Button { undo(last) } label: {
                    Text(T("home.undo")).font(.subheadline).foregroundStyle(Ink.sub).underline().frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder
    private var planOver: some View {
        if let plan, plan.isOver(now: now) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("plan.over")).font(.subheadline).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
                Button(T("plan.again")) { planStore.startNextBlock(now: now) }.buttonStyle(.formText)
            }
        }
    }

    // MARK: Knöpfe

    /// Steht ein Foto an, ist das der Hauptknopf, sonst das Training.
    @ViewBuilder
    private var buttons: some View {
        if isLarge {
            VStack(spacing: 10) {
                mainButton
                secondButton
            }
        } else if isDue {
            HStack(spacing: 10) {
                mainButton
                secondButton
            }
        } else {
            HStack(spacing: 10) {
                mainButton
                secondButton.fixedSize(horizontal: true, vertical: false)
            }
        }
    }

    @ViewBuilder
    private var mainButton: some View {
        if isDue { photoButton.buttonStyle(.formMain) } else { logButton.buttonStyle(.formMain) }
    }

    @ViewBuilder
    private var secondButton: some View {
        if isDue { logButton.buttonStyle(.formSoft) } else { photoButton.buttonStyle(.formSoft) }
    }

    private var photoButton: some View {
        Button(action: onCheckIn) {
            HStack(spacing: 8) {
                Image(systemName: "camera").accessibilityHidden(true)
                Text(isDue ? T("home.photo.take") : T("home.photo")).lineLimit(isLarge ? nil : 1)
            }
        }
        .accessibilityLabel(T("home.photo.take"))
    }

    private var logButton: some View {
        Button(action: logWorkout) { Text(T("home.log")).lineLimit(isLarge ? nil : 1) }
    }

    private func logWorkout() {
        // Zweimal schnell getippt ist ein Training, nicht zwei.
        guard !Workout.isDoubleTap(last: workouts.first?.date, now: .now) else { return }
        let reachesGoal = week.count + 1 == weekGoal
        let isKept: Bool = withAnimation {
            context.insert(Workout(focus: focus.map(\.region)))
            return context.keep()
        }
        guard isKept else { return }
        Haptics.success()
        if reachesGoal { core.notePositiveMoment() }
        Achievements.evaluate(context: context, badges: badges, plan: plan)
    }

    private func undo(_ workout: Workout) {
        let isKept: Bool = withAnimation {
            context.delete(workout)
            return context.keep()
        }
        if isKept { Haptics.tick() }
    }
}
