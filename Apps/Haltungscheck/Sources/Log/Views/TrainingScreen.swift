import SwiftUI
import SwiftData
import PhotoCore

/// Gratis-Grenzen des Tagebuchs (Soll Abschnitt 11). Verlauf und Trainings sind nie begrenzt.
enum FreeLimits {
    static let routines = 3
    static let customLifts = 7
}

/// Reiter „Training“: die nächste fällige Routine mit dem Gewicht vom letzten Mal auf der Hantel, dem Vorschlag für mehr und dem
/// einen Knopf „Training starten“. Darunter als helle Kapseln „Andere Routine“ und „Leeres Training“.
struct TrainingScreen: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.today) private var today
    @Environment(WorkoutSession.self) private var session
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Routine.created) private var routines: [Routine]
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]

    let onTechnique: () -> Void

    /// Wie stark die Überschrift mit der Schriftgröße wächst.
    @ScaledMetric(relativeTo: .largeTitle) private var headScale: CGFloat = 1
    @State private var showsRoutines = false
    /// Training, das nach der Frage nach Schmerzen beginnt.
    @State private var afterPain: PendingStart?
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neue Gestaltung: Die Seite ist gerollt, ab dann bleibt der Streifen unter der Uhr frei.
    @State private var isMoved = false

    private var next: NextUp? { session.current == nil ? NextUp.find(routines: routines, workouts: workouts) : nil }

    private func planned(_ next: NextUp) -> [PlannedLift] {
        PlannedLift.list(next.routine.items, workouts: workouts, custom: custom, pain: planStore.plan?.painCaution ?? false, now: max(today, .now))
    }

    private func isBold(_ planned: [PlannedLift]) -> Bool {
        LookVariant.shown(lookRaw) == .bold && planned.first.map { BoldTrainingLook.fits($0) } == true
    }

    /// Reicht das Motiv gerade bis unter die Uhr?
    private var isFullBleed: Bool {
        guard !isMoved, !typeSize.isAccessibilitySize, LookVariant.shown(lookRaw) == .bold, let next else { return false }
        return isBold(planned(next))
    }

    var body: some View {
        NavigationStack {
            Group {
                // Läuft ein Training, gibt es nur einen Hauptknopf: Fortsetzen.
                if session.current != nil {
                    running
                } else if let next {
                    due(next)
                } else {
                    first
                }
            }
            .tabPage(hasGuard: !isFullBleed)
            .sheet(isPresented: $showsRoutines) {
                RoutinesSheet(onTechnique: onTechnique)
            }
            .modifier(PainQuestion(pending: $afterPain, onStart: start))
        }
    }

    // MARK: Heute dran

    @ViewBuilder
    private func due(_ next: NextUp) -> some View {
        let planned = self.planned(next)
        if isBold(planned), let main = planned.first {
            if typeSize.isAccessibilitySize {
                boldLarge(next, main: main, rest: Array(planned.dropFirst()))
            } else {
                boldPage(next, main: main, rest: Array(planned.dropFirst()))
            }
        } else if typeSize.isAccessibilitySize {
            dueLarge(next, planned: planned)
        } else {
            // Alles soll ganz zu sehen sein: Passt es nicht, wird erst das Bild kleiner und die Zeilen enger.
            // Nur bei sehr langen Routinen oder kleinen iPhones rollt die Seite unter dem festen Fuß.
            ViewThatFits(in: .vertical) {
                wholePage(next, planned: planned, image: 300, number: 96, row: 54)
                wholePage(next, planned: planned, image: 256, number: 84, row: 54)
                wholePage(next, planned: planned, image: 220, number: 72, row: 50)
                ScrollView {
                    duePage(next, planned: planned, image: 256, number: 84, row: 54)
                        .padding(.bottom, 16)
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    footer(next)
                        .background(Brand.page)
                        .overlay(alignment: .top) { Hairline() }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }

    private func wholePage(_ next: NextUp, planned: [PlannedLift], image: CGFloat, number: CGFloat, row: CGFloat) -> some View {
        VStack(spacing: 0) {
            duePage(next, planned: planned, image: image, number: number, row: row)
            Spacer(minLength: 8)
            footer(next)
        }
    }

    /// Der eine dunkle Knopf, darunter als helle Kapseln die beiden anderen Wege.
    private func footer(_ next: NextUp) -> some View {
        VStack(spacing: 10) {
            startButton(next)
            otherWays
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 8)
    }

    private func duePage(_ next: NextUp, planned: [PlannedLift], image: CGFloat, number: CGFloat, row: CGFloat) -> some View {
        let rest = Array(planned.dropFirst())
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                TabHead(next.routine.name.softHyphens)
                Text(next.dueText)
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            .padding(.horizontal, 20)
            if let main = planned.first {
                hero(main, image: image, number: number).padding(.top, 8)
            }
            VStack(spacing: 0) {
                ForEach(rest) { item in
                    PlannedRow(item: item, height: row)
                    if item.id != rest.last?.id { Hairline() }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
        }
    }

    /// Links Übung und Gewicht von heute, rechts dasselbe Gewicht als Bild.
    private func hero(_ item: PlannedLift, image: CGFloat, number: CGFloat) -> some View {
        ZStack {
            HStack(spacing: 0) {
                Spacer(minLength: 0)
                ArrivingImage(lift: item.lift, kg: item.todayKg, previous: nil, place: .today)
                    .frame(width: image * 250 / 300, height: image)
            }
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(item.name.softHyphens)
                        .font(Brand.heading(.title2))
                        .foregroundStyle(Brand.ink)
                        .minimumScaleFactor(0.85)
                    Text(item.sets)
                        .font(Brand.font(.body))
                        .foregroundStyle(Brand.muted)
                    NumberUnit(value: item.number, unit: item.unit, size: number)
                        .padding(.vertical, -4)
                    if let offer = item.offer {
                        Text(offer)
                            .font(Brand.action)
                            .foregroundStyle(Brand.accent)
                    } else if let note = item.note {
                        Text(note)
                            .font(Brand.font(.body))
                            .foregroundStyle(Brand.muted)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                // Die Zahl bleibt links von den Scheiben, auch „62,5 kg“ auf schmalen iPhones.
                .containerRelativeFrame(.horizontal, alignment: .leading) { width, _ in width * 0.455 }
                .padding(.leading, 20)
                .accessibilityElement(children: .combine)
                Spacer(minLength: 0)
            }
        }
        .frame(minHeight: image)
    }

    private func startButton(_ next: NextUp) -> some View {
        Button(typeSize.isAccessibilitySize ? T("routine.start") : T("train.start")) {
            Haptics.tap()
            let begin = PendingStart(title: next.routine.name, routineID: next.routine.id, items: next.routine.items)
            if planStore.plan?.asksAboutPain() == true { afterPain = begin } else { start(begin) }
        }
        .buttonStyle(MainButtonStyle())
        .accessibilityLabel(T("next.start.a11y", next.routine.name))
    }

    private func start(_ begin: PendingStart) {
        NextUp.start(title: begin.title, routineID: begin.routineID, items: begin.items, session: session, workouts: workouts, custom: custom)
    }

    /// Beide Wege gleich breit in einer Zeile, bündig mit den Kanten des Knopfs; bei größter Schrift untereinander.
    @ViewBuilder
    private var otherWays: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 10) {
                otherRoutine
                emptyWorkout
            }
        } else {
            HStack(spacing: 10) {
                otherRoutine
                emptyWorkout
            }
            .lineLimit(1)
            .minimumScaleFactor(0.75)
        }
    }

    private var otherRoutine: some View {
        Button(T("train.other")) { showsRoutines = true }.buttonStyle(SoftButtonStyle(isWide: true))
    }

    private var emptyWorkout: some View {
        Button(T("train.tile.empty"), action: startEmpty).buttonStyle(SoftButtonStyle(isWide: true))
    }

    private func startEmpty() {
        Haptics.tap()
        session.startEmpty()
    }

    /// Größte Schrift: alles untereinander, der Knopf direkt nach der ersten Übung, er rollt mit.
    private func dueLarge(_ next: NextUp, planned: [PlannedLift]) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(next.routine.name.softHyphens)
                Text(next.dueShort)
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.muted)
                if let main = planned.first {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(main.name.softHyphens)
                            .font(Brand.font(.body, weight: .medium))
                            .foregroundStyle(Brand.ink)
                        HStack(spacing: 4) {
                            VStack(alignment: .leading, spacing: 0) {
                                Text(main.sets)
                                    .font(Brand.font(.body))
                                    .foregroundStyle(Brand.muted)
                                NumberUnit(value: main.number, unit: main.unit, size: 92, cap: 108)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            LiftImage(lift: main.lift, kg: main.todayKg, previous: nil, place: .largeType)
                                .frame(width: 124, height: 140)
                                .padding(.trailing, -20)
                        }
                        if let offer = main.offer {
                            Text(offer)
                                .font(Brand.font(.body, weight: .medium))
                                .foregroundStyle(Brand.accent)
                        } else if let note = main.note {
                            Text(note)
                                .font(Brand.font(.body))
                                .foregroundStyle(Brand.muted)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
                    .padding(.top, 14)
                }
                startButton(next)
                    .padding(.top, 20)
                    .padding(.bottom, 12)
                ForEach(planned.dropFirst()) { item in
                    Hairline()
                    PlannedRow(item: item)
                        .padding(.vertical, 10)
                }
                Hairline()
                otherWays.padding(.top, 12)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
    }

    // MARK: Heute dran, neue Gestaltung

    /// Oben das Hantelende mit dem Gewicht vom letzten Mal, darunter alle weiteren Übungen in ganzen Zeilen, unten fest die Tasten.
    private func boldPage(_ next: NextUp, main: PlannedLift, rest: [PlannedLift]) -> some View {
        GeometryReader { page in
            let look = BoldTrainingLook.of(width: page.size.width, height: page.size.height + page.safeAreaInsets.top)
            VStack(spacing: 0) {
                boldScroll(next, main: main, rest: rest, look: look)
                boldFooter(next, hasLine: !rest.isEmpty, isSmall: look.isSmall)
            }
        }
    }

    private func boldScroll(_ next: NextUp, main: PlannedLift, rest: [PlannedLift], look base: BoldTrainingLook) -> some View {
        GeometryReader { geo in
            let top = geo.safeAreaInsets.top
            let width = geo.size.width
            let look = base.grown(main, width: width, top: top, viewport: geo.size.height, rows: min(rest.count, 4), scale: headScale)
            let place = look.loadPlace(main, bar: boldBar(main, look: look, width: width), width: width, scale: headScale)
            ScrollView {
                BoldFold(viewport: geo.size.height, start: place.top - top) {
                    boldHead(next, main: main, look: look, width: width, top: top)
                    BoldLoadText(item: main, size: look.number, room: place.room, nameRoom: width * 0.43, isSmall: look.isSmall)
                        .padding(.horizontal, 24)
                        .padding(.bottom, BoldTrainingLook.loadGap)
                    ForEach(rest) { item in
                        VStack(spacing: 0) {
                            Hairline()
                            PlannedRow(item: item, height: BoldTrainingLook.row - 7, isRegular: true)
                                .padding(.vertical, 3)
                                .frame(maxHeight: .infinity)
                        }
                        .padding(.horizontal, 24)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(alignment: .top) {
                    BoldLoadImage(item: main, radius: look.radius, y: look.y)
                        .frame(width: width, height: geo.size.height + top)
                        .offset(y: -top)
                }
                .background { ScrollMark(isMoved: $isMoved) }
            }
            .coordinateSpace(name: ScrollMark.space)
            .scrollBounceBehavior(.basedOnSize)
            // Zeigt bei langen Routinen kurz, dass noch Übungen kommen.
            .scrollIndicatorsFlash(onAppear: !rest.isEmpty)
        }
    }

    /// Die Tasten beginnen am selben linken Rand wie Titel, Gewicht und Liste.
    private func boldFooter(_ next: NextUp, hasLine: Bool, isSmall: Bool) -> some View {
        VStack(spacing: 10) {
            startButton(next)
            otherWays
        }
        .padding(.top, isSmall ? 10 : 14)
        .padding(.bottom, 8)
        .overlay(alignment: .top) { if hasLine { Hairline() } }
        .padding(.horizontal, 24)
        .background(Brand.page)
    }

    /// Die gezeichnete Beladung; `nil` ohne Langhantel.
    private func boldBar(_ main: PlannedLift, look: BoldTrainingLook, width: CGFloat) -> BoldBar? {
        guard Gear.of(main.lift, kg: main.todayKg) == .barbell else { return nil }
        return BoldBar.make(BoldTrainingLook.plates(main), width: width, y: look.y, radius: look.radius)
    }

    private func boldTitle(_ name: String, size: CGFloat) -> some View {
        Text(name.softHyphens)
            .font(Brand.headingBig(size))
            .kerning(-0.6)
            .foregroundStyle(Brand.ink)
    }

    /// Der Titel endet immer vor der Scheibe: erst wird er etwas kleiner, dann bricht er um.
    private func boldHead(_ next: NextUp, main: PlannedLift, look: BoldTrainingLook, width: CGFloat, top: CGFloat) -> some View {
        let name = next.routine.name
        let size: CGFloat = look.isSmall ? 28 : 34
        let room = BoldHeadRoom.of(bar: boldBar(main, look: look, width: width), width: width, top: top + (look.isSmall ? 6 : 10), line: size * 1.26 * headScale,
                                   noteLine: 22 * headScale)
        return VStack(alignment: .leading, spacing: 2) {
            ViewThatFits(in: .horizontal) {
                boldTitle(name, size: size).lineLimit(1)
                boldTitle(name, size: size - 4).lineLimit(1)
                boldTitle(name, size: size - 7).lineLimit(1)
                boldTitle(name, size: size - 4)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: room.two, alignment: .leading)
            }
            .frame(maxWidth: room.one, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
            // „Heute dran,“ und „etwa 52 Minuten“ untereinander, links neben der Scheibe.
            Text(next.dueText.replacingOccurrences(of: ", ", with: ",\n"))
                .font(Brand.font(look.isSmall ? .subheadline : .body))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: room.note, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
        .padding(.leading, 24)
        .padding(.top, look.isSmall ? 6 : 10)
    }

    /// Größte Schrift: Das Motiv schrumpft auf ein Band, alles steht untereinander und rollt über dem festen Knopf.
    private func boldLarge(_ next: NextUp, main: PlannedLift, rest: [PlannedLift]) -> some View {
        GeometryReader { geo in
            let room = geo.size.width - 40
            // Kleines iPhone: flachere Scheibe, damit der Vorschlag ganz über dem Knopf steht.
            let isShort = geo.size.height < 640
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        PageTitle(next.routine.name.softHyphens)
                        Text(next.dueShort)
                            .font(Brand.font(.body))
                            .foregroundStyle(Brand.muted)
                    }
                    .padding(.horizontal, 20)
                    BoldLoadImage(item: main, radius: isShort ? 48 : 72, y: isShort ? 56 : 84)
                        .frame(height: isShort ? 114 : 176)
                        .padding(.top, 4)
                        // Der Schein reicht über das Band hinaus und liegt hinter dem Text.
                        .zIndex(-1)
                    VStack(alignment: .leading, spacing: 0) {
                        BoldLoadText(item: main, size: isShort ? 84 : 104, room: room, nameRoom: room)
                            .padding(.bottom, 16)
                        ForEach(rest) { item in
                            Hairline()
                            PlannedRow(item: item, isRegular: true)
                                .padding(.vertical, 10)
                        }
                        Hairline()
                        otherWays.padding(.top, 12)
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.vertical, 12)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                startButton(next)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Brand.page)
                    .overlay(alignment: .top) { Hairline() }
            }
        }
    }

    // MARK: Läuft gerade

    private var running: some View {
        ScrollView {
            ResumeCard()
                .padding(.horizontal, 20)
                .padding(.top, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    // MARK: Ohne Routine

    /// Die leere Stange und der schnellste Weg zum ersten Satz.
    private var first: some View {
        EmptyBarPage(title: T("tab.training"), headline: T("empty.title"), text: T("train.first.hint"), action: T("train.empty"),
                     run: startEmpty, second: T("train.choose")) { showsRoutines = true }
    }
}

/// Leere Seite: die Stange ohne Scheiben, im Verlauf stattdessen die Woche ohne Training, ein Satz, ein Knopf.
struct EmptyBarPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    let headline: String
    let text: String
    let action: String
    let run: () -> Void
    var second: String?
    /// Unter der leeren Stange die sieben Tage dieser Woche.
    var showsWeek = false
    var runSecond: () -> Void = {}
    @Environment(\.today) private var today

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 0) {
                    TabHead(title)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                    Spacer(minLength: 24)
                    if showsWeek {
                        EmptyBar()
                            .frame(height: typeSize.isAccessibilitySize ? 80 : 130)
                            .padding(.bottom, 24)
                        WeekRow(days: LogMath.weekDays([], now: today))
                            .padding(.horizontal, 20)
                    } else {
                        EmptyBar()
                            .frame(height: typeSize.isAccessibilitySize ? 90 : 150)
                    }
                    VStack(spacing: 6) {
                        Text(headline)
                            .font(Brand.heading(.title2))
                            .foregroundStyle(Brand.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(text)
                            .font(Brand.font(.body))
                            .foregroundStyle(Brand.muted)
                    }
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 36)
                    .padding(.top, 24)
                    Spacer(minLength: 32)
                    VStack(spacing: 10) {
                        Button(action, action: run).buttonStyle(MainButtonStyle())
                        if let second {
                            Button(second, action: runSecond).buttonStyle(SoftButtonStyle())
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
                }
                .frame(minHeight: geo.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

/// „Andere Routine“: eigene Routinen, neue Routine, Einsteiger-Pläne und der Weg zur Technik-Prüfung.
struct RoutinesSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(WorkoutSession.self) private var session
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Routine.created) private var routines: [Routine]
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]

    let onTechnique: () -> Void

    /// Training, das nach der Frage nach Schmerzen beginnt.
    @State private var afterPain: PendingStart?
    @State private var editing: RoutineDraft?
    @State private var starter: StarterPlan?
    @State private var limitAlert = false
    @State private var deleting: Routine?
    @State private var saveFailed = false

    private var folders: [String] {
        Array(Set(routines.map(\.folder))).sorted { a, b in
            // Routinen ohne Ordner zuerst.
            if a.isEmpty != b.isEmpty { return a.isEmpty }
            return a.localizedCaseInsensitiveCompare(b) == .orderedAscending
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    own
                    starters
                    // Version 1.0 ohne KI-Foto-Prüfung (`Features`): öffnet die Auswahl im Video-Modus.
                    Button {
                        later(onTechnique)
                    } label: {
                        RegisterRow(title: T("train.technique"))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 24)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                        .accessibilityLabel(T("common.close"))
                }
                ToolbarItem(placement: .primaryAction) {
                    Button { newRoutine() } label: { Image(systemName: "plus") }
                        .accessibilityLabel(T("routine.new"))
                }
            }
            .confirmationDialog(T("routine.delete.q", deleting?.name ?? ""), isPresented: Binding(
                get: { deleting != nil }, set: { if !$0 { deleting = nil } }
            ), titleVisibility: .visible) {
                Button(T("routine.delete"), role: .destructive) {
                    if let deleting {
                        ListMotion.run {
                            context.delete(deleting)
                            saveFailed = !context.saveOrRestore()
                        }
                    }
                    deleting = nil
                }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("routine.delete.msg"))
            }
            .saveFailedAlert($saveFailed)
            .modifier(PainQuestion(pending: $afterPain, onStart: start))
            .sheet(item: $editing) { draft in
                RoutineEditor(draft: draft)
            }
            .sheet(item: $starter) { plan in
                StarterPlanSheet(plan: plan, onStart: {
                    starter = nil
                    start(title: plan.title, routineID: nil, items: plan.items, afterSheet: true)
                }, onCopy: {
                    starter = nil
                    if canAddRoutine {
                        context.insert(Routine(name: plan.title, items: plan.items))
                        if context.saveOrRestore() { Haptics.success() } else { failAfterSheet() }
                    } else {
                        limitAlert = true
                    }
                })
                .presentationDetents([.medium, .large])
            }
            .alert(T("limit.routines.title"), isPresented: $limitAlert) {
                Button(T("limit.show")) { later { core.isPaywallPresented = true } }
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("limit.routines.msg", FreeLimits.routines))
            }
        }
    }

    @ViewBuilder
    private var own: some View {
        PageTitle(T("train.routines"))
        if routines.isEmpty {
            Text(T("train.routines.empty"))
                .font(Brand.font(.body))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
        }
        ForEach(folders, id: \.self) { folder in
            if !folder.isEmpty {
                Text(folder)
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(Brand.muted)
                    .padding(.top, 16)
            }
            ForEach(routines.filter { $0.folder == folder }) { routine in
                routineRow(routine)
                Hairline()
            }
        }
    }

    @ViewBuilder
    private var starters: some View {
        SectionTitle(T("train.starters"))
            .padding(.top, 32)
        ForEach(StarterPlan.all) { plan in
            Button { starter = plan } label: { RegisterRow(title: plan.title) }
                .buttonStyle(.plain)
            Hairline()
        }
    }

    /// Erst wenn das Blatt des Plans zu ist, sonst verschluckt iOS die Meldung.
    private func failAfterSheet() {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            saveFailed = true
        }
    }

    private var canAddRoutine: Bool { core.purchases.hasAccess || routines.count < FreeLimits.routines }

    private func newRoutine() {
        if canAddRoutine {
            editing = RoutineDraft(routine: nil)
        } else {
            limitAlert = true
        }
    }

    /// Erst wenn das Blatt zu ist, sonst lässt iOS das nächste Fenster nicht zu.
    private func later(_ action: @escaping () -> Void) {
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            action()
        }
    }

    /// `afterSheet`: Das Blatt des Plans schließt sich gerade; die Frage kann erst danach erscheinen.
    private func start(title: String, routineID: UUID?, items: [RoutineItem], afterSheet: Bool = false) {
        Haptics.tap()
        let begin = PendingStart(title: title, routineID: routineID, items: items)
        guard planStore.plan?.asksAboutPain() == true else { return start(begin) }
        Task { @MainActor in
            if afterSheet { try? await Task.sleep(nanoseconds: 600_000_000) }
            afterPain = begin
        }
    }

    private func start(_ begin: PendingStart) {
        later {
            NextUp.start(title: begin.title, routineID: begin.routineID, items: begin.items, session: session, workouts: workouts, custom: custom)
        }
    }

    /// Tipp auf die Zeile startet; die drei Punkte bearbeiten oder löschen.
    private func routineRow(_ routine: Routine) -> some View {
        let names = routine.items.map { LiftLibrary.lift($0.liftID, custom: custom).name }.joined(separator: ", ")
        return HStack(spacing: 4) {
            Button {
                start(title: routine.name, routineID: routine.id, items: routine.items)
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(routine.name)
                        .font(Brand.font(.body, weight: .medium))
                        .foregroundStyle(Brand.ink)
                    Text(names)
                        .font(Brand.font(.subheadline))
                        .foregroundStyle(Brand.muted)
                        .lineLimit(2)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(session.current != nil)
            .accessibilityHint(T("routine.start"))
            Menu {
                Button { editing = RoutineDraft(routine: routine) } label: { Label(T("routine.edit"), systemImage: "pencil") }
                Button(role: .destructive) { deleting = routine } label: { Label(T("routine.delete"), systemImage: "trash") }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundStyle(Brand.ink)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("routine.more"))
        }
        .padding(.vertical, 6)
    }
}

/// Einsteiger-Plan ansehen, starten oder als eigene Routine übernehmen.
struct StarterPlanSheet: View {
    @Environment(WorkoutSession.self) private var session
    let plan: StarterPlan
    let onStart: () -> Void
    let onCopy: () -> Void

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(plan.detail).foregroundStyle(Brand.muted)
                }
                Section(T("starter.exercises")) {
                    ForEach(plan.items) { item in
                        let lift = LiftLibrary.lift(item.liftID)
                        HStack {
                            Text(lift.name)
                            Spacer()
                            Text(lift.measure == .time ? "\(item.sets) × " + SetText.time(item.reps) : T("routine.sets.reps", item.sets, item.reps))
                                .foregroundStyle(Brand.muted)
                        }
                    }
                }
            }
            .navigationTitle(plan.title)
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 10) {
                    Button(T("routine.start"), action: onStart)
                        .buttonStyle(MainButtonStyle())
                        .disabled(session.current != nil)
                    Button(T("starter.copy"), action: onCopy).buttonStyle(SoftButtonStyle())
                }
                .thumbPanel()
            }
        }
    }
}

/// Entwurf einer Routine zum Bearbeiten (neu oder bestehend).
struct RoutineDraft: Identifiable {
    let id = UUID()
    let routine: Routine?

    /// Ob im Bearbeiten etwas anders ist als gespeichert; dann fragt die Seite vor dem Schließen nach.
    func isChanged(name: String, folder: String, items: [RoutineItem]) -> Bool {
        guard let routine else { return !name.isEmpty || !folder.isEmpty || !items.isEmpty }
        return name != routine.name || folder != routine.folder || items != routine.items
    }
}

/// Routine anlegen oder ändern: Name, Ordner, Übungen mit Sätzen und Ziel-Wiederholungen.
struct RoutineEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(WorkoutSession.self) private var session
    @Environment(\.modelContext) private var context
    @Query private var custom: [CustomLift]
    @Query private var routines: [Routine]
    let draft: RoutineDraft

    @State private var name = ""
    @State private var folder = ""
    @State private var items: [RoutineItem] = []
    @State private var picking = false
    /// Übung, die gerade getauscht wird.
    @State private var swapping: RoutineItem?
    @State private var loaded = false
    @State private var confirmClose = false
    @State private var saveFailed = false
    @State private var undo: UndoStep<[RoutineItem]>?

    private var isChanged: Bool { loaded && draft.isChanged(name: name, folder: folder, items: items) }

    var body: some View {
        editor
            .interactiveDismissDisabled(isChanged)
            .closeQuestion($confirmClose) { dismiss() }
            .saveFailedAlert($saveFailed)
    }

    private var editor: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("routine.name"), text: $name)
                    TextField(T("routine.folder"), text: $folder)
                } footer: {
                    let existing = Array(Set(routines.map(\.folder).filter { !$0.isEmpty })).sorted()
                    if !existing.isEmpty {
                        Text(T("routine.folder.existing", existing.joined(separator: ", ")))
                    }
                }
                Section(T("starter.exercises")) {
                    ForEach($items) { $item in
                        let lift = LiftLibrary.lift(item.liftID, custom: custom)
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 8) {
                                Text(lift.name)
                                    .font(Brand.font(.body, weight: .medium))
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 0)
                                orderMenu(item, name: lift.name)
                            }
                            Stepper(T("routine.sets", item.sets), value: $item.sets, in: 1...10)
                            if lift.countsMinutes {
                                Stepper(T("routine.minutes", item.reps / 60), value: $item.reps, in: 60...10_800, step: 60)
                            } else {
                                Stepper(lift.measure == .time ? T("routine.seconds", item.reps) : T("routine.reps", item.reps),
                                        value: $item.reps, in: (lift.measure == .time ? 5 : 1)...(lift.measure == .time ? 600 : 100),
                                        step: lift.measure == .time ? 5 : 1)
                            }
                            Picker(T("rest.title"), selection: restBinding($item.restSeconds)) {
                                Text(T("rest.exercise.standard", restDefaultText)).tag(-1)
                                ForEach(LogMath.restChoices, id: \.self) { value in
                                    Text(LogMath.clock(TimeInterval(value))).tag(value)
                                }
                            }
                            .pickerStyle(.menu)
                            Button {
                                swapping = item
                            } label: {
                                Label(T("workout.replace"), systemImage: "arrow.triangle.2.circlepath")
                                    .frame(minHeight: 44, alignment: .leading)
                                    .contentShape(Rectangle())
                            }
                            // Ohne eigenen Stil löst in der Liste die ganze Zeile aus.
                            .buttonStyle(.borderless)
                            .accessibilityLabel(T("workout.replace") + ", " + lift.name)
                        }
                    }
                    .onDelete { offsets in remove { items.remove(atOffsets: offsets) } }
                    .onMove { items.move(fromOffsets: $0, toOffset: $1) }
                    Button {
                        picking = true
                    } label: {
                        Label(T("workout.add"), systemImage: "plus")
                    }
                }
            }
            .modifier(UndoOffer(step: $undo, current: items) { items = $0 })
            .navigationTitle(draft.routine == nil ? T("routine.new") : T("routine.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { if isChanged { confirmClose = true } else { dismiss() } }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || items.isEmpty)
                }
            }
            .sheet(isPresented: $picking) {
                LiftPickerSheet { ids in
                    items.append(contentsOf: ids.map { id in
                        let lift = LiftLibrary.lift(id, custom: custom)
                        return RoutineItem.fresh(lift)
                    })
                }
            }
            .sheet(item: $swapping) { old in
                LiftPickerSheet(single: true) { ids in
                    if let id = ids.first { replaceItem(old, with: id) }
                }
            }
            .onAppear {
                guard !loaded else { return }
                loaded = true
                if let routine = draft.routine {
                    name = routine.name
                    folder = routine.folder
                    items = routine.items
                }
            }
        }
    }

    /// Reihenfolge und Entfernen mit Tasten; Ziehen und Wischen gehen weiterhin.
    private func orderMenu(_ item: RoutineItem, name: String) -> some View {
        let index = items.firstIndex { $0.id == item.id } ?? 0
        return Menu {
            if index > 0 {
                Button { shift(item.id, by: -1) } label: { Label(T("workout.up"), systemImage: "arrow.up") }
            }
            if index < items.count - 1 {
                Button { shift(item.id, by: 1) } label: { Label(T("workout.down"), systemImage: "arrow.down") }
            }
            Button(role: .destructive) {
                remove { items.removeAll { $0.id == item.id } }
            } label: { Label(T("workout.remove"), systemImage: "trash") }
        } label: {
            Image(systemName: "ellipsis")
                .foregroundStyle(Brand.ink)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(T("lifts.options", name))
    }

    private func shift(_ id: UUID, by offset: Int) {
        guard let index = items.firstIndex(where: { $0.id == id }), items.indices.contains(index + offset) else { return }
        ListMotion.run { items.swapAt(index, index + offset) }
    }

    /// Entfernen und einige Sekunden lang „Rückgängig“ anbieten.
    private func remove(_ change: () -> Void) {
        let before = items
        ListMotion.run(change)
        undo = UndoStep(text: T("undo.lift"), before: before, after: items)
    }

    private func replaceItem(_ old: RoutineItem, with liftID: String) {
        guard let index = items.firstIndex(where: { $0.id == old.id }) else { return }
        let from = LiftLibrary.lift(old.liftID, custom: custom)
        let to = LiftLibrary.lift(liftID, custom: custom)
        items[index] = old.swapped(from: from, to: to)
    }

    /// Pause je Übung im Picker: -1 steht für „Standard“ (`nil`).
    private func restBinding(_ value: Binding<Int?>) -> Binding<Int> {
        Binding<Int>(get: { value.wrappedValue ?? -1 }, set: { value.wrappedValue = $0 < 0 ? nil : $0 })
    }

    private var restDefaultText: String {
        session.restDefault > 0 ? LogMath.clock(TimeInterval(session.restDefault)) : T("rest.off")
    }

    private func save() {
        let cleanName = name.trimmingCharacters(in: .whitespaces)
        let cleanFolder = folder.trimmingCharacters(in: .whitespaces)
        if let routine = draft.routine {
            routine.name = cleanName
            routine.folder = cleanFolder
            routine.items = items
        } else {
            context.insert(Routine(name: cleanName, folder: cleanFolder, items: items))
        }
        // Scheitert das Sichern, bleibt die Seite mit allen Eingaben offen.
        if context.saveOrRestore() { dismiss() } else { saveFailed = true }
    }
}

/// Training, das gleich beginnt.
struct PendingStart {
    let title: String
    let routineID: UUID?
    let items: [RoutineItem]
}

/// Fragt vor dem Training wieder nach Schmerzen, wenn die letzte Antwort zwei Wochen alt ist (`TechniquePlan.asksAboutPain`).
struct PainQuestion: ViewModifier {
    @Environment(PlanStore.self) private var planStore
    @Binding var pending: PendingStart?
    let onStart: (PendingStart) -> Void

    func body(content: Content) -> some View {
        content.confirmationDialog(T("q.pain.title"), isPresented: Binding(get: { pending != nil }, set: { if !$0 { pending = nil } }),
                                   titleVisibility: .visible, presenting: pending) { begin in
            Button(T("q.pain.no")) { answer(false, then: begin) }
            Button(T("q.pain.sometimes")) { answer(true, then: begin) }
            Button(T("q.pain.yes")) { answer(true, then: begin) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { _ in
            Text(T("pain.again"))
        }
    }

    private func answer(_ hurts: Bool, then begin: PendingStart) {
        planStore.plan?.answerPain(hurts)
        onStart(begin)
    }
}
