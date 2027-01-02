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
        if isBold, !isLarge {
            boldLayout(story)
        } else {
            classicLayout(story)
        }
    }

    // MARK: Aufbau

    private func classicLayout(_ story: LineStory?) -> some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge, isBold {
                        boldLargePage(story, top: geo.size.height < 640 ? Self.boldTopSmall : 9)
                    } else if isLarge {
                        largePage(story)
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

    // MARK: Neue Gestaltung

    /// Oben rollt die Seite, unten stehen die zwei Knöpfe immer ganz im Bild.
    private func boldLayout(_ story: LineStory?) -> some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                ScrollViewReader { reader in
                    ScrollView {
                        boldPage(story, size: geo.size)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, Self.boldFade)
                    }
                    .onChange(of: showsExercises) { _, isOpen in
                        guard isOpen else { return }
                        // Aufgeklapptes läge sonst ungesehen unter dem Knopf.
                        Task { @MainActor in
                            try? await Task.sleep(nanoseconds: 60_000_000)
                            withAnimation(.easeInOut(duration: 0.25)) { reader.scrollTo(Self.detailsID, anchor: .bottom) }
                        }
                    }
                }
            }
            boldBar
        }
        .background(Ink.ground.ignoresSafeArea())
        .coversStatusBar()
    }

    private static let boldTop: CGFloat = 8
    /// Ohne Aussparung (iPhone SE) ist die Statusleiste niedrig: Die Überschrift braucht dort eigenen Abstand zur Uhrzeit.
    private static let boldTopSmall: CGFloat = 20
    private static let boldFade: CGFloat = 12
    private static let detailsID = "home.details"

    private func boldReading(_ story: LineStory?) -> BoldHomeReading {
        BoldHomeReading(comparison: story?.comparison, isProtected: care != nil, hidesNumbers: plan?.hidesNumbers == true, photos: checkIns.count)
    }

    /// Überschrift mit Datum und einem Satz, der ganze Oberkörper mit Beschriftung, dann Taille, Training und Gesundheitshinweis.
    private func boldPage(_ story: LineStory?, size: CGSize) -> some View {
        let reading: BoldHomeReading = boldReading(story)
        let title = BoldHomeTitle(hasPhoto: latest != nil, days: days, reading: reading)
        let facts = BoldHomeFacts(reading: reading, sides: story?.sides ?? LineGap.Sides(), title: title)
        let date: BoldLineDate? = boldDate(story, facts)
        let isCompact: Bool = size.height < 540
        let top: CGFloat = isCompact ? Self.boldTopSmall : Self.boldTop
        let fold: CGFloat = max(size.height - top - Self.boldFade, 0)
        // Bei einem Schutzhinweis weicht zuerst die Figur, nicht der Weg zu Foto und Training.
        return StageStack(fold: fold, least: 200, yields: careText != nil) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    boldHeading(title, isCompact: isCompact, compared: date?.isCompared == true ? date : nil)
                    if let note = reading.note { boldNote(note.text) }
                }
                // Der Hinweis auf Hilfe hat Vorrang vor Figur und Übungen.
                if let careText { CareNote(text: careText) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, FormLayout.margin)
            boldFigure(story, reading, facts, date: date?.isCompared == true ? nil : date)
                .contentShape(Rectangle())
                .onTapGesture { if checkIns.count >= 2 { onCompare() } }
                .accessibilityElement(children: .contain)
                .accessibilityAction(named: T("tab.compare")) { if checkIns.count >= 2 { onCompare() } }
                .foldGap(8)
                .stageRole(.figure)
            if let waist = reading.waist {
                waistRow(waist).padding(.horizontal, FormLayout.margin).foldGap(isCompact ? 0 : 4).stageRole(.extra)
            }
            boldTraining.padding(.horizontal, FormLayout.margin).foldGap(isCompact ? 14 : 18).stageRole(.extra)
            if showsExercises, hasExercises {
                boldDetails.padding(.horizontal, FormLayout.margin).padding(.bottom, 12).id(Self.detailsID).stageRole(.unfolded)
            }
            planOver.padding(.horizontal, FormLayout.margin).stageRole(.extra)
            // Taille und Training gehören zusammen; der Hinweis steht ruhig für sich über den Knöpfen und immer im ersten Bild.
            boldDisclaimer(namesExample: facts.namesValue && ScreenshotSupport.showsExamples)
                .padding(.horizontal, FormLayout.margin)
                .foldGap(isCompact ? 14 : 18)
        }
        .padding(.top, top)
    }

    /// Größte Schrift: ohne Figur, alles untereinander und rollend. Nebentexte wachsen nur bis zu einer Grenze, Hinweise immer mit.
    private func boldLargePage(_ story: LineStory?, top: CGFloat) -> some View {
        let reading: BoldHomeReading = boldReading(story)
        let title = BoldHomeTitle(hasPhoto: latest != nil, days: days, reading: reading)
        let facts = BoldHomeFacts(reading: reading, sides: story?.sides ?? LineGap.Sides(), title: title)
        return FoldStack(spacing: 20) {
            boldHeading(title, isCompact: false)
            if let careText { CareNote(text: careText) }
            if let change = facts.change {
                BoldHomeLabel(change: change, legend: .same).dynamicTypeSize(...DynamicTypeSize.accessibility2).foldGap(12)
            }
            if let sentence = boldSentence(story, reading, facts) { boldNote(sentence) }
            buttons.foldGap(16)
            VStack(alignment: .leading, spacing: 0) {
                if let waist = reading.waist { waistRow(waist) }
                boldTraining.padding(.top, 10)
                if showsExercises, hasExercises { boldDetails.padding(.top, 8) }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            planOver
            disclaimer
        }
        .padding(.horizontal, FormLayout.margin)
        .padding(.top, 9)
    }

    /// `compared`: das Foto, mit dem verglichen wird. Es erklärt die Zahl der Überschrift und steht dann direkt darunter.
    private func boldHeading(_ title: BoldHomeTitle, isCompact: Bool, compared: BoldLineDate? = nil) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            PageTitle(typeSize <= .large ? title.text : title.oneLine, isCompact: isCompact)
            VStack(alignment: .leading, spacing: 2) {
                if title.namesChange { comparedLine(compared) }
                if let detail = boldDetail(title) {
                    Text(detail).font(.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                }
                if !title.namesChange { comparedLine(compared) }
            }
        }
    }

    @ViewBuilder
    private func comparedLine(_ date: BoldLineDate?) -> some View {
        if let date {
            Text(date.line).font(.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(date.spoken)
        }
    }

    /// Direkt unter der Überschrift steht immer, wann das nächste Foto dran ist; nennt sie die Schultern, mit Beschriftung.
    private func boldDetail(_ title: BoldHomeTitle) -> String? {
        switch title {
        case .first, .due: return title.detail
        case .days: return next.weekdayDay
        case .shoulders: return T("home.next.on", next.weekdayDay)
        }
    }

    private func boldDate(_ story: LineStory?, _ facts: BoldHomeFacts) -> BoldLineDate? {
        // Die Linie gehört zum neuesten Foto, auf dem der Körper ganz zu sehen ist; das muss nicht das letzte sein.
        let newest: Date? = PhotoSeries(checkIns).photos.last { !$0.isCutOff }?.date
        return BoldLineDate(newest: newest, since: story?.since, namesSince: facts.namesSince, isProtected: care != nil)
    }

    private func boldFigure(_ story: LineStory?, _ reading: BoldHomeReading, _ facts: BoldHomeFacts, date: BoldLineDate?) -> some View {
        // Neben dem Kopf ist der Platz begrenzt: Dort wächst die Schrift nur ein Stück mit.
        return GeometryReader { area in
            BoldHomeStage(story: story, photoID: latest?.id.uuidString ?? "", size: area.size,
                          label: BoldHomeLabel(change: facts.change, legend: facts.legend), date: date, shoulders: reading.shoulders, onLine: facts.onLine)
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
    }

    /// Größte Schrift, ohne Figur: was noch offen ist oder womit verglichen wurde (auch bei „gleich“).
    private func boldSentence(_ story: LineStory?, _ reading: BoldHomeReading, _ facts: BoldHomeFacts) -> String? {
        var parts: [String] = []
        if let note = reading.note { parts.append(note.text) }
        if facts.namesSince, let since = story?.since {
            // Tag und Monat bleiben in einer Zeile.
            let day: String = since.dayWithYearIfOld(now: now).replacingOccurrences(of: " ", with: "\u{00A0}")
            parts.append(T("home.compared", day))
        }
        if facts.namesValue, ScreenshotSupport.showsExamples { parts.append(T("example.values") + ".") }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }

    private func boldNote(_ text: String) -> some View {
        Text(text).font(.body).foregroundStyle(Ink.text)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Die Taille steht nur hier, nie in der Überschrift. Ein Tipp führt zum Vergleich.
    private func waistRow(_ change: OutlineComparison.Change) -> some View {
        Button(action: onCompare) { BoldHomeRow(title: T("measure.waist"), value: change.phrase(.waist)) }
            .buttonStyle(.plain)
            .accessibilityHint(T("tab.compare"))
    }

    // MARK: Training in der neuen Gestaltung

    private var hasExercises: Bool { focus.contains { !$0.exercises.isEmpty } }
    private var focusNames: String { focus.map { BodyRegion.title(for: $0.region) }.joined(separator: ", ") }
    private var weekCount: String { T("home.week.count", week.count, weekGoal) }

    /// Alles zum Training steht nur hier, nie auf der Figur: Dort steht, was aus den Fotos kommt.
    private var boldTraining: some View {
        VStack(alignment: .leading, spacing: 0) {
            boldWeek
            undoButton
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var boldWeek: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                boldWeekText.lineLimit(1)
                Spacer(minLength: 0)
                TrainingRings(done: week.count, goal: weekGoal)
            }
            if typeSize <= .large {
                HStack(spacing: 12) {
                    boldWeekText.frame(maxWidth: .infinity, alignment: .leading)
                    TrainingRings(done: week.count, goal: weekGoal)
                }
            } else {
                // Große Schrift: Neben den Ringen bräche ein langes Wort mitten durch.
                VStack(alignment: .leading, spacing: 8) {
                    boldWeekText
                    TrainingRings(done: week.count, goal: weekGoal).padding(.bottom, 8)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    /// Mit Übungen klappt ein Tipp sie auf.
    @ViewBuilder
    private var boldWeekText: some View {
        let spoken: String = [T("home.week"), weekCount, focusNames].filter { !$0.isEmpty }.joined(separator: ", ")
        if hasExercises {
            Button { withAnimation(.easeInOut(duration: 0.2)) { showsExercises.toggle() } } label: { boldWeekLabel }
                .buttonStyle(.plain)
                .accessibilityLabel(spoken)
                .accessibilityValue(showsExercises ? T("a11y.open") : T("a11y.closed"))
        } else {
            boldWeekLabel
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spoken)
        }
    }

    /// Die Zahl steht immer in Worten neben den Kreisen: „2 von 4 Einheiten“. Welche Stellen dran sind, steht aufgeklappt über den Übungen;
    /// nur ohne Übungen gibt es nichts aufzuklappen, dann stehen sie hier.
    private var boldWeekLabel: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("home.week")).font(.body.weight(.semibold)).foregroundStyle(Ink.text)
            HStack(spacing: 8) {
                Text(weekCount).font(.body).foregroundStyle(Ink.text).monospacedDigit()
                if hasExercises {
                    // Auf derselben stillen Fläche wie der Foto-Knopf: So ist der Pfeil als Knopf zu erkennen.
                    Image(systemName: "chevron.down").font(.system(size: 13, weight: .bold)).foregroundStyle(Ink.text)
                        .rotationEffect(.degrees(showsExercises ? 180 : 0))
                        .frame(width: 28, height: 28)
                        .background(Ink.soft, in: Circle())
                        .accessibilityHidden(true)
                }
            }
            if !hasExercises, !focusNames.isEmpty { Text(focusNames).font(.subheadline).foregroundStyle(Ink.sub) }
        }
        .multilineTextAlignment(.leading)
        .frame(minHeight: 48)
        .contentShape(Rectangle())
    }

    /// Aufgeklappt: die Übungen bis zum nächsten Foto.
    private var boldDetails: some View {
        VStack(alignment: .leading, spacing: 8) {
            focusTitle.foregroundStyle(Ink.text)
            exerciseList
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Hauptknopf und Foto-Knopf. Sie rollen nicht weg.
    private var boldBar: some View {
        buttons
        .padding(.horizontal, FormLayout.margin)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity)
        .background(Ink.ground)
        .overlay(alignment: .top) {
            LinearGradient(colors: [Ink.ground.opacity(0), Ink.ground], startPoint: .top, endPoint: .bottom)
                .frame(height: Self.boldFade)
                .offset(y: -Self.boldFade)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    // MARK: Größte Schrift und Bausteine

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

    /// Derselbe Hinweis; in Bildschirmfotos mit Zahlen steht davor, dass es Beispielwerte sind.
    private func boldDisclaimer(namesExample: Bool) -> some View {
        let text: String = (namesExample ? T("example.values") + ". " : "") + T("home.disclaimer")
        return Text(text).font(.subheadline).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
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

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            PageTitle(headline)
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
            undoButton
        }
    }

    @ViewBuilder
    private var undoButton: some View {
        if let last = week.first, Calendar.current.isDate(last.date, inSameDayAs: now) {
            Button { undo(last) } label: {
                Text(T("home.undo")).font(.subheadline).foregroundStyle(Ink.sub).underline().frame(minHeight: 44)
            }
            .buttonStyle(.plain)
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
