import SwiftUI
import SwiftData
import PhotoCore

/// Start: Tage bis zum nächsten Foto, daneben die halbe Körperlinie nah herangeholt, links die Übungen bis dahin.
/// Darunter die Trainingswoche; die zwei Knöpfe stehen fest über der Leiste.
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

    private var plan: BodyPlan? { planStore.plan }
    private var latest: CheckIn? { checkIns.last }
    private var assessed: CheckIn? { checkIns.last { $0.analysisData != nil } }
    private var week: [Workout] { workouts.inWeek(of: now) }
    private var weekGoal: Int { plan?.trainingDays ?? 3 }
    private var next: Date { plan?.nextCheckIn(after: latest?.date) ?? now }
    private var days: Int { CheckInMath.daysUntil(next, now: now) }
    private var isDue: Bool { latest == nil || days <= 0 }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Fokus aus dem letzten Check-in, sonst die Wünsche aus dem Fragebogen.
    private var focus: [FocusArea] {
        if let areas = assessed?.analysis?.focus, !areas.isEmpty { return Array(areas.prefix(2)) }
        return (plan?.focusWish ?? []).prefix(2).map { FocusArea(region: $0, why: "", exercises: []) }
    }

    private var careText: String? {
        guard let plan else { return nil }
        if plan.lowBMI { return T("care.lowbmi") }
        if let assessed, plan.needsCare(bodyFat: assessed.bodyFat) || (assessed.analysis?.wellbeingFlag ?? false) { return T("care.home") }
        if plan.wellbeingCaution, checkIns.isEmpty { return T("care.onboarding") }
        return nil
    }

    var body: some View {
        let story = LineStory(checkIns)
        return GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge { largePage(story, width: geo.size.width) } else { page(story, size: geo.size) }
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
        // So hoch, dass die Trainingswoche noch über dem Auslauf der Knöpfe steht.
        stage(story, width: size.width, height: min(max(size.height - 84 - 86, 470), 620), showsHeader: careText == nil)
        belowStage.padding(.horizontal, FormLayout.margin).padding(.top, 16)
    }

    /// Größte Schrift: alles untereinander, Datum gleich unter dem Titel, beide Knöpfe rollen mit.
    @ViewBuilder
    private func largePage(_ story: LineStory?, width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            if let careText { CareNote(text: careText) }
            buttons
        }
        .padding(.horizontal, FormLayout.margin)
        .padding(.top, 9)
        figure(story, place: FigurePlace(height: 1100, axisX: width + 27, crownY: -166), lineWidth: 2.6)
            .frame(height: 104)
            .fadesOut(top: 20, bottom: 34)
            .padding(.vertical, 12)
        VStack(alignment: .leading, spacing: 20) {
            exercises
            if let since = sinceText(story) { sinceLabel(since) }
            belowStage
        }
        .padding(.horizontal, FormLayout.margin)
    }

    private var belowStage: some View {
        VStack(alignment: .leading, spacing: 20) {
            training
            planOver
            Text(T("home.disclaimer")).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
        }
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

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            PageTitle(headline)
            Text(subline).font(.body).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Figur mit Übungen

    private func stage(_ story: LineStory?, width: CGFloat, height: CGFloat, showsHeader: Bool) -> some View {
        // Halbe Figur: Die Körpermitte liegt am rechten Rand, links bleibt Platz für die Übungen.
        let place = FigurePlace(height: 1420, axisX: width + 9, crownY: -92)
        return ZStack(alignment: .topLeading) {
            figure(story, place: place, lineWidth: 2.6)
                .frame(width: width, height: height)
                .fadesOut(top: 40, bottom: 90)
            if let story { changes(story, place: place, width: width, height: height) }
            VStack(alignment: .leading, spacing: 0) {
                if showsHeader { header.frame(maxWidth: min(width - 100, 290), alignment: .leading) }
                Spacer(minLength: 20)
                exercises.frame(width: max(width - 256, 132), alignment: .leading)
                Spacer(minLength: 20)
                if let since = sinceText(story) { sinceLabel(since).frame(width: 110, alignment: .leading) }
            }
            .padding(.horizontal, FormLayout.margin)
            .padding(.top, 9)
            .padding(.bottom, 14)
        }
        .frame(height: height)
        .contentShape(Rectangle())
        .onTapGesture { if checkIns.count >= 2 { onCompare() } }
        .accessibilityElement(children: .contain)
        .accessibilityAction(named: T("tab.compare")) { if checkIns.count >= 2 { onCompare() } }
    }

    @ViewBuilder
    private func figure(_ story: LineStory?, place: FigurePlace, lineWidth: CGFloat) -> some View {
        if let story {
            GrowingGap(id: latest?.id.uuidString ?? "", storageKey: "formwerk.shown.home") { part in
                GapFigure(first: story.first, newest: story.newest, sides: story.sides, place: place, lineWidth: lineWidth, part: part)
            }
        } else {
            TemplateFigure(place: place)
        }
    }

    /// Die gemessenen Werte gleich neben ihrem Spalt.
    @ViewBuilder
    private func changes(_ story: LineStory, place: FigurePlace, width: CGFloat, height: CGFloat) -> some View {
        if plan?.hideBodyFat != true, let comparison = story.comparison {
            if let change = comparison.shoulders, !change.isSame,
               let edge = LineGap.edge(story.newest, part: .shoulders, right: false, at: 0.215) {
                changeLabel(change, .shoulders, at: place.point(edge), width: width)
            }
            if let change = comparison.waist, !change.isSame,
               let edge = LineGap.edge(story.newest, part: .waist, right: false, at: 0.378), place.point(edge).y < height - 80 {
                changeLabel(change, .waist, at: place.point(edge), width: width)
            }
        }
    }

    /// Zahl und Wort: Die Richtung steht nicht nur in der Farbe.
    private func changeLabel(_ change: OutlineComparison.Change, _ part: LineGap.Part, at point: CGPoint, width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(change.text).font(.subheadline.weight(.semibold)).monospacedDigit()
                .foregroundStyle(change.percent > 0 ? Ink.gapText : Ink.text)
            Text(change.word(part)).font(.footnote).foregroundStyle(Ink.sub)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: max(width - point.x - 24, 60), alignment: .leading)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([part == .shoulders ? T("measure.shoulders") : T("measure.waist"), change.text, change.word(part)].joined(separator: " "))
        .offset(x: point.x + 16, y: point.y - 18)
    }

    private func sinceText(_ story: LineStory?) -> String? {
        guard let story, story.showsGap, let since = story.since else { return nil }
        return T("gap.since", since.dayWithYearIfOld(now: now))
    }

    private func sinceLabel(_ text: String) -> some View {
        Text(text).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var exercises: some View {
        if !focus.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text(isDue ? T("home.focus") : T("home.until"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Ink.text)
                    // Darf etwas breiter stehen als die Übungen: Hier oben ist die Figur noch weit weg.
                    .padding(.trailing, -16)
                    .padding(.bottom, 10)
                    .accessibilityAddTraits(.isHeader)
                ForEach(focus) { area in
                    VStack(alignment: .leading, spacing: 1) {
                        Text(BodyRegion.title(for: area.region)).font(.body.weight(.semibold)).foregroundStyle(Ink.text)
                        ForEach(area.exercises.prefix(2), id: \.self) { exercise in
                            Text(exercise).font(.subheadline).foregroundStyle(Ink.sub)
                        }
                    }
                    .padding(.bottom, area.id == focus.last?.id ? 0 : 26)
                    .accessibilityElement(children: .combine)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Training

    private var training: some View {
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
                Text(isDue ? T("home.photo.take") : T("home.photo"))
            }
        }
        .accessibilityLabel(T("home.photo.take"))
    }

    private var logButton: some View {
        Button(T("home.log"), action: logWorkout)
    }

    private func logWorkout() {
        let reachesGoal = week.count + 1 == weekGoal
        withAnimation {
            context.insert(Workout(focus: focus.map(\.region)))
            try? context.save()
        }
        Haptics.success()
        if reachesGoal { core.notePositiveMoment() }
        Achievements.evaluate(context: context, badges: badges, plan: plan)
    }

    private func undo(_ workout: Workout) {
        withAnimation {
            context.delete(workout)
            try? context.save()
        }
        Haptics.tick()
    }
}
