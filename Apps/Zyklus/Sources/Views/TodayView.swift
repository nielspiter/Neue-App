import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“: groß, in wie vielen Tagen die Periode zu erwarten ist (immer eine Spanne), darunter die Pflanze, die
/// den Zyklus zeigt, und die beiden Knöpfe. Am ersten Tag der Periode öffnet sich stattdessen die große Blüte. Alles
/// Geschätzte ist so benannt; worauf es beruht, steht hinter dem Info-Zeichen.
struct TodayView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(CycleStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var pickFirst = false
    @State private var showReason = false
    /// Blatt „Was war der letzte Tag?“, nach „Nein“ oder nach „Periode beendet“.
    @State private var endQuestion: EndQuestion?
    /// Angetippter Tag der Pflanze, nil = heute.
    @State private var chosenDay: Int?
    /// Die Periode wurde gerade erst eingetragen: Die Blüte öffnet sich.
    @State private var opens = false
    /// Höhe des Kopfs und der Zeilen unter der Pflanze: Was übrig ist, füllt die Pflanze beim Kinderwunsch.
    @State private var aboveHeight: CGFloat = 0
    @State private var belowHeight: CGFloat = 0
    let onAdd: (Date) -> Void

    private var today: Date { store.today }
    private var settings: CycleSettings { store.settings }
    /// Heute beendete Periode, solange sich das zurücknehmen lässt.
    private var ended: Diary.EndUndo? { Diary.rememberedEnd(today: today) }

    var body: some View {
        let spans = store.spans(logs)
        let forecast = store.forecast(spans)
        // Bei sehr großer Schrift stehen die Knöpfe gleich unter der Hauptsache (`largeFoot`), nicht erst nach der Liste.
        FootPage(footAtEnd: false) {
            if let story = boldStory(forecast, spans) {
                storyPage(story, forecast, spans)
            } else if settings.paused {
                paused(forecast, spans)
            } else if spans.isEmpty {
                empty(forecast, spans)
            } else if forecast.awaitsPeriod {
                awaiting(forecast, spans)
            } else if forecast.periodDay == 1 {
                firstDay(forecast, spans)
            } else {
                cycle(forecast, spans)
            }
        } foot: {
            foot(forecast, spans)
        }
        .clearsTabBar()
        .coversStatusBar()
        .onChange(of: store.today) { _, _ in chosenDay = nil }
        .onAppear {
            #if DEBUG
            // Bildschirmfotos: die Erklärung hinter dem Info-Zeichen.
            if DemoData.isRequested, UserDefaults.standard.string(forKey: "shotOpen") == "reason" { showReason = true }
            // Die Frage nach dem letzten Tag.
            if DemoData.isRequested, UserDefaults.standard.string(forKey: "shotOpen") == "lastDay" { askWhenOver(spans) }
            #endif
        }
        .sheet(isPresented: $pickFirst) { FirstPeriodPicker() }
        .sheet(isPresented: $showReason) {
            ReasonSheet(lines: reasonLines(forecast), missing: forecast.missing)
        }
        .sheet(item: $endQuestion) { question in
            LastDaySheet(question: question) { day in
                if question.asked.isEmpty {
                    if let day { finish(question.span, on: day) }
                } else {
                    close(question.span, asked: question.asked, lastDay: day)
                }
            }
        }
    }

    // MARK: Kopf

    private var dateLine: some View {
        Text(today.longDay)
            .font(Typo.body)
            .foregroundStyle(Palette.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func head(_ head: TodayHead, detail: String, isChosen: Bool, info: Bool, showsFertile: Bool = false,
                      explains: Bool = false) -> some View {
        let warning: String = T("plant.notContraception")
        // Mitten in den fruchtbaren Tagen enthält der Satz selbst den Hinweis.
        let isInDetail: Bool = detail.contains(warning)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 8) {
                dateLine
                Spacer(minLength: 0)
                if info {
                    IconButton(systemImage: "info.circle", label: T("today.how"), color: Palette.mute, alignment: .trailing) {
                        showReason = true
                    }
                    .padding(.vertical, -11)
                }
            }
            Group {
                if let figure = head.figure {
                    BigNumber(figure, unit: head.title)
                } else {
                    AppTitle(head.title).padding(.vertical, 6)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(head.spoken)
            .accessibilityAddTraits(.isHeader)
            Text(detail)
                .font(Typo.body)
                .foregroundStyle(isChosen || isInDetail ? Palette.ink : Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(!isChosen)
            // Sobald fruchtbare Tage im Bild sind: hier oben, damit ihn auf keinem iPhone und bei keiner Schriftgröße die Knöpfe
            // verdecken.
            if showsFertile, !isInDetail {
                Text(warning.sentenceStart)
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Fruchtbare Tage und mögliche Periode nennen zum Teil dieselben Tage: ein Satz, warum.
            if explains {
                Text(T("today.overlap"))
                    .font(Typo.label)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            EchoRow()
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.top, 8)
    }

    // MARK: Pflanze

    @ViewBuilder private func cycle(_ f: Forecast, _ spans: [PeriodSpan]) -> some View {
        let fertile = store.headlineFertile(f, logs)
        if let head = TodayHead.make(f, today: today, fertile: fertile),
           let model = PlantModel.make(spans: spans, flows: flows, forecast: f, showFertile: store.showsFertile(logs),
                                       focusFertile: fertile != nil) {
            VStack(alignment: .leading, spacing: 0) {
                self.head(head, detail: chosenDay.map { PlantText.day($0, model) } ?? head.detail, isChosen: chosenDay != nil, info: true,
                          showsFertile: model.fertile != nil, explains: model.hasOverlap)
                largeFoot(f, spans)
                if head.isLate {
                    NoteText(LateText.make(f))
                        .padding(.horizontal, Metrics.gutter)
                        .padding(.top, 10)
                }
                openQuestion(spans)
            }
            // Beim Antippen eines Tages wechselt nur die Zeile; die Pflanze soll dabei nicht springen.
            .readsHeight { if chosenDay == nil || aboveHeight == 0 { aboveHeight = $0 } }
            let entry = plantEntry(model)
            if typeSize.isAccessibilitySize {
                PlantList(model: model, entry: entry ?? lastEntry, openEntry: openLast)
                    .padding(.horizontal, Metrics.gutter - 4)
                    .padding(.top, 20)
            } else {
                PlantView(model: model, entry: entry, selected: $chosenDay, others: aboveHeight + belowHeight, openEntry: openLast)
                    .padding(.top, model.stage == .waiting ? 0 : 8)
            }
            VStack(alignment: .leading, spacing: 0) {
                undoRow
                if let note = periodNote(f, spans) {
                    NoteText(note, font: Typo.note)
                        .padding(.horizontal, Metrics.gutter)
                        .padding(.top, 12)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .readsHeight { belowHeight = $0 }
        } else {
            largeFoot(f, spans)
        }
    }

    /// Tage seit dem letzten Eintrag, an denen die Periode noch angedauert haben könnte.
    private func openDays(_ spans: [PeriodSpan]) -> [Date] {
        settings.paused || spans.isEmpty ? [] : Diary.suggestedDays(logs, today: today, usualPeriod: settings.usualPeriod)
    }

    /// Frage statt Annahme: Eingetragen wird nur, was die Person bestätigt.
    @ViewBuilder private func openQuestion(_ spans: [PeriodSpan]) -> some View {
        let days = openDays(spans)
        if !days.isEmpty, let span = spans.last {
            VStack(alignment: .leading, spacing: 10) {
                Text(OpenQuestion.text(days, today: today))
                    .font(Typo.bodyStrong)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                AnswerPair(first: T("today.ask.yes"), second: T("today.ask.no")) {
                    Diary.confirm(days, in: context)
                    if store.noteChange() { Haptics.success() }
                } onSecond: {
                    if days.count == 1 { close(span, asked: days, lastDay: span.end) } else { askWhenOver(spans) }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Metrics.gutter)
            .padding(.top, 14)
        }
    }

    /// „Nein“ bei mehreren möglichen Tagen: fragen, welcher der letzte war.
    private func askWhenOver(_ spans: [PeriodSpan]) {
        let days = openDays(spans)
        guard let last = spans.last, !days.isEmpty else { return }
        endQuestion = EndQuestion(span: last, asked: days, days: Diary.lastDayChoices(last, asked: days))
    }

    private func close(_ span: PeriodSpan, asked days: [Date], lastDay: Date?) {
        Diary.closeOpenPeriod(span, asked: days, lastDay: lastDay, in: context)
        if store.noteChange() { Haptics.tap() }
    }

    /// Während der Periode: dass die App morgen fragt oder dass heute der letzte Tag ist.
    private func periodNote(_ f: Forecast, _ spans: [PeriodSpan]) -> String? {
        guard f.periodDay != nil, let last = spans.last else { return nil }
        if Diary.endedFlag(last.start) { return ended == nil ? T("today.end.lastDay") : nil }
        return T("today.asks")
    }

    private var flows: [Date: Flow] {
        var result: [Date: Flow] = [:]
        for log in logs { if let flow = log.flow { result[log.day] = flow } }
        return result
    }

    private var lastLog: DayLog? {
        logs.last { $0.day <= today && !EntrySummary.make($0.value).line.isEmpty }
    }

    private func openLast() {
        onAdd(lastLog?.day ?? today)
    }

    /// Der letzte Eintrag in Worten: „Gestern“, „müde, gereizt, Heißhunger“. Intimes heißt nur „vertraulicher Eintrag“.
    private var lastEntry: PlantEntry? {
        guard let log = lastLog else { return nil }
        let ago = CycleMath.days(from: log.day, to: today)
        let name = ago == 0 ? T("today.title") : ago == 1 ? T("today.yesterday") : log.day.shortDay
        return PlantEntry(day: 0, title: name, text: EntrySummary.make(log.value).line)
    }

    /// Als Blatt am Stiel hängt der Eintrag nur, wenn dort Platz ist: nach der Periode und vor der Spanne.
    private func plantEntry(_ model: PlantModel) -> PlantEntry? {
        guard model.stage == .waiting, let log = lastLog, var entry = lastEntry else { return nil }
        entry.day = CycleMath.days(from: model.start, to: log.day) + 1
        return entry.day > model.periodDays ? entry : nil
    }

    // MARK: Erster Tag der Periode

    @ViewBuilder private func firstDay(_ f: Forecast, _ spans: [PeriodSpan]) -> some View {
        if let head = TodayHead.make(f, today: today) {
            self.head(head, detail: head.detail, isChosen: false, info: true)
        }
        largeFoot(f, spans)
        openFlower(lastCycle: CycleMath.judge(spans, usualCycle: settings.usualCycle).last.flatMap { $0.verdict == .counts ? $0.length : nil })
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(T("today.strength"))
            FlowTiles(levels: Flow.allCases.filter(\.countsAsPeriod), selected: logs.first { $0.day == today }?.flow) { flow in
                Diary.setFlow(flow, on: today, in: context)
                store.noteChange()
            }
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.top, 20)
        undoRow
    }

    private func openFlower(lastCycle: Int?) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        return VStack(spacing: 0) {
            OpeningBloom(radius: isLarge ? 70 : 88, isOpen: !opens)
            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: 3).fill(Palette.stem).frame(width: 6, height: 54)
                if let lastCycle, !isLarge {
                    HStack(spacing: 0) {
                        Color.clear
                        lastCycleText(lastCycle)
                            .padding(.leading, 20)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(height: 54)
                }
            }
            .padding(.top, 6)
            if let lastCycle, isLarge { lastCycleText(lastCycle).padding(.top, 12) }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 14)
        .task(id: opens) {
            guard opens else { return }
            try? await Task.sleep(nanoseconds: 250_000_000)
            opens = false
        }
    }

    private func lastCycleText(_ days: Int) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(NoBreak.all(T("today.lastCycle", days))).font(Typo.bodyStrong).foregroundStyle(Palette.ink)
            Text(T("today.lastCycle.d")).font(Typo.label).foregroundStyle(Palette.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    // MARK: Leer und angehalten

    @ViewBuilder private func empty(_ f: Forecast, _ spans: [PeriodSpan]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            dateLine
            AppTitle(T("plan.title"))
            NoteText(T("today.first.body"), font: Typo.body)
            EchoRow()
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.top, 8)
        largeFoot(f, spans)
        bud
            .frame(maxWidth: .infinity)
            .padding(.top, 22)
    }

    /// Die Blüte ist noch leer.
    private var bud: some View {
        VStack(spacing: 6) {
            BloomView(radius: typeSize.isAccessibilitySize ? 70 : 112, outline: true, count: 18)
            RoundedRectangle(cornerRadius: 3).fill(Palette.stem).frame(width: 6, height: 84)
        }
        .accessibilityHidden(true)
    }

    /// Nach einem positiven Test fortgesetzt, aber seither ohne Periode: erst danach fragen, statt von der alten weiterzuzählen.
    @ViewBuilder private func awaiting(_ f: Forecast, _ spans: [PeriodSpan]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            dateLine
            AppTitle(T("await.title"))
            NoteText(T("await.body"), font: Typo.body)
            EchoRow()
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.top, 8)
        largeFoot(f, spans)
        bud
            .frame(maxWidth: .infinity)
            .padding(.top, 22)
    }

    @ViewBuilder private func paused(_ f: Forecast, _ spans: [PeriodSpan]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            dateLine
            AppTitle(T("paused.title"))
            NoteText(T("paused.body"), font: Typo.body)
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.top, 8)
        largeFoot(f, spans)
    }

    // MARK: Neue Gestaltung

    /// Nur in der neuen Gestaltung: pausiert oder lange überfällig. Sonst nil, dann gilt die bisherige Seite.
    private func boldStory(_ f: Forecast, _ spans: [PeriodSpan]) -> StemStory? {
        guard LookVariant.shown(lookRaw) == .bold else { return nil }
        let period: Date? = spans.last?.start
        if settings.paused { return StemStory.paused(today: today, test: StemStory.lastTest(logs.map(\.value)), period: period) }
        return StemStory.overdue(f, period: period)
    }

    @ViewBuilder private func storyPage(_ story: StemStory, _ f: Forecast, _ spans: [PeriodSpan]) -> some View {
        let isPaused = settings.paused
        let add: (() -> Void)? = isPaused ? nil : { onAdd(today) }
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 8) {
                dateLine
                Spacer(minLength: 0)
                if !isPaused {
                    IconButton(systemImage: "info.circle", label: T("today.how"), color: Palette.mute, alignment: .trailing) {
                        showReason = true
                    }
                    .padding(.vertical, -11)
                }
            }
            AppTitle(story.title)
            if let text = story.text {
                Text(text)
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !isPaused { EchoRow() }
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.top, 8)
        largeFoot(f, spans)
        openQuestion(spans)
        StemStoryView(story: story, onAdd: add)
            .padding(.top, 10)
        if !isPaused { undoRow }
    }

    /// Den Kalender dort zum Ändern öffnen, wo die Periode geschätzt war.
    private func addMissing(_ f: Forecast) {
        store.calendarMonth = StartSpan.dates(f)?.lowerBound ?? today
        store.tab = "calendar"
    }

    // MARK: Knöpfe

    /// Dieselben Knöpfe bei sehr großer Schrift: im ersten Bild, gleich unter dem Satz.
    @ViewBuilder private func largeFoot(_ f: Forecast, _ spans: [PeriodSpan]) -> some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 12) { foot(f, spans) }
                .padding(.horizontal, Metrics.gutter)
                .padding(.top, 20)
        }
    }

    /// Ein breiter Knopf, darunter als Schrift die zweite Handlung. Meist ist der Knopf „Eintragen“; ist die Periode fällig
    /// oder überfällig, ist es „Periode hat heute begonnen“, vor der ersten Periode ihr erster Tag.
    @ViewBuilder private func foot(_ f: Forecast, _ spans: [PeriodSpan]) -> some View {
        if !settings.paused, spans.isEmpty || f.awaitsPeriod {
            Button { pickFirst = true } label: { Text(T("today.first.choose")) }
                .buttonStyle(PillStyle())
            second(T("today.start"), action: startTapped)
        } else if !settings.paused, boldStory(f, spans) != nil {
            Button { addMissing(f) } label: { Text(T("hist.gap.add")) }
                .buttonStyle(PillStyle())
            second(T("today.start"), action: startTapped)
        } else if isDue(f, spans) {
            Button(action: startTapped) { Text(T("today.start")) }
                .buttonStyle(PillStyle())
            second(T("entry.add")) { onAdd(today) }
        } else {
            Button { onAdd(today) } label: { Text(T("entry.add")) }
                .buttonStyle(PillStyle())
            if settings.paused {
                second(T("paused.resume")) { store.settings.paused = false }
            } else if let last = spans.last, let day = f.periodDay {
                // Am ersten Tag gibt es nichts zu beenden, nach dem Beenden auch nicht.
                if day > 1, !Diary.endedFlag(last.start) {
                    second(T("today.end")) { endTapped(last) }
                }
            } else if openDays(spans).contains(today) {
                // Die Frage danach steht schon auf der Seite.
                EmptyView()
            } else if let last = spans.last, CycleMath.days(from: last.end, to: today) <= 2 {
                second(T("today.start.again"), action: startTapped)
            } else {
                second(T("today.start"), action: startTapped)
            }
        }
    }

    /// Der Beginn der nächsten Periode steht an. Nicht direkt nach einer beendeten: Dort heißt es „doch noch nicht vorbei“.
    private func isDue(_ f: Forecast, _ spans: [PeriodSpan]) -> Bool {
        guard !settings.paused, f.periodDay == nil, let last = spans.last,
              CycleMath.days(from: last.end, to: today) > 2 else { return false }
        return PeriodStartEmphasis.isEmphasized(f, today: today) || f.lateDays > 0
    }

    private func second(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Text(title) }
            .buttonStyle(PillStyle(kind: .second))
    }

    private func startTapped() {
        let undo = Diary.startPeriod(on: today, in: context)
        guard store.noteChange() else { return }
        Diary.remember(undo)
        chosenDay = nil
        Diary.rememberEnd(nil, today: today)
        // Der schönste Moment: Die Blüte öffnet sich.
        opens = true
        Haptics.success()
        core.notePositiveMoment()
        Achievements.evaluate(periods: Diary.periodSpans(Diary.all(context)), hasEntries: true, badges: badges)
    }

    /// Mit eingetragener Blutung von heute ist heute der letzte Tag, sonst fragt die App.
    private func endTapped(_ last: PeriodSpan) {
        if logs.first(where: { $0.day == today })?.flow != nil { finish(last, on: today) } else {
            endQuestion = EndQuestion(span: last, asked: [], days: [today, CycleMath.add(-1, to: today)])
        }
    }

    private func finish(_ span: PeriodSpan, on day: Date) {
        let undo = Diary.finishPeriod(span, lastDay: day, in: context)
        guard store.noteChange() else { return }
        Diary.remember(nil)
        Diary.rememberEnd(undo, today: today)
        Haptics.success()
    }

    // MARK: Rückgängig

    @ViewBuilder private var undoRow: some View {
        if let ended {
            undoLine(T("today.end.done")) {
                Diary.undoFinish(ended, in: context)
                if store.noteChange() { Diary.rememberEnd(nil, today: today) }
            }
        } else if let step = Diary.rememberedUndo(today: today, logs: logs) {
            undoLine(T("today.start.done")) {
                Diary.undoStart(step, in: context)
                store.noteChange()
            }
        }
    }

    private func undoLine(_ title: String, action: @escaping () -> Void) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
                                                  : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            Text(title)
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            LinkButton(title: T("today.undo")) {
                withAnimation(Motion.selectAnimation) { action() }
                Haptics.tap()
            }
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.top, 14)
    }

    // MARK: Wie berechnet?

    private func reasonLines(_ f: Forecast) -> [String] {
        var lines = [reasonLine(f)]
        if let missing = f.missing { lines.append(T("today.reason.missing", NoBreak.all(missing.start.dayMonth), missing.length)) }
        if f.hasOldBasis, let end = f.basisEnd { lines.append(T("today.reason.old", NoBreak.all(end.monthYear))) }
        lines.append(f.recentCycles.count >= 2 ? T("branch.hint") : T("branch.margin"))
        lines.append(NoBreak.numbers(T("today.duration", f.periodLength)))
        let byPill = store.hidesFertileForPill(logs)
        if !byPill, f.lateDays == 0, let phase = f.phase {
            lines.append(phase == .fertile && !store.showsFertile(logs) ? CyclePhase.follicular.detail : phase.detail)
        }
        if byPill { lines.append(T("fertile.pill")) }
        if store.showsFertile(logs), f.recentCycles.count >= 2, let window = f.fertile, CycleMath.isWide(window) { lines.append(T("fertile.wide")) }
        return lines
    }

    /// Worauf die Schätzung beruht, ehrlich für 0, 1 und wenige Zyklen und bei großen Schwankungen.
    private func reasonLine(_ f: Forecast) -> String {
        let lengths = f.recentCycles
        guard let lo = lengths.min(), let hi = lengths.max() else {
            return T("today.reason.usual", f.cycleLength) + " " + T("today.reason.none")
        }
        if lengths.count == 1 { return T("today.reason.single", lo) + " " + T("today.reason.few") }
        var reason = T("today.reason.range", lengths.count, lo, hi)
        if lengths.count < 3 { reason += " " + T("today.reason.few") }
        if hi - lo > 7 { reason += " " + T("today.reason.irregular") }
        return reason
    }
}

/// Frage nach dem letzten Tag der Periode. Die Tage stehen fest, solange das Blatt offen ist.
struct EndQuestion: Identifiable {
    let span: PeriodSpan
    /// Tage, nach denen „Heute“ gerade gefragt hat; leer nach „Periode beendet“.
    let asked: [Date]
    let days: [Date]
    var id: Date { span.start }
}

/// Blatt von unten: „Was war der letzte Tag?“, je Tag eine Zeile. nil = weiß ich nicht.
private struct LastDaySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CycleStore.self) private var store
    let question: EndQuestion
    let pick: (Date?) -> Void
    @State private var height: CGFloat = 280

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(T("today.end.ask")).padding(.top, 28).padding(.bottom, 12)
                ForEach(question.days, id: \.self) { day in row(name(day), day) }
                if !question.asked.isEmpty { row(T("plan.unknown"), nil) }
            }
            .padding(.horizontal, Metrics.gutter)
            .padding(.bottom, 12)
            .readsHeight { height = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(height)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Palette.bg)
        .limitsLargestType()
    }

    private func name(_ day: Date) -> String {
        guard question.asked.isEmpty else { return day.longDay }
        return day == store.today ? T("today.end.today") : T("today.end.yesterday")
    }

    private func row(_ title: String, _ day: Date?) -> some View {
        Button {
            pick(day)
            dismiss()
        } label: {
            RowLabel(title: title, chevron: false)
        }
        .buttonStyle(.plain)
    }
}

/// „Wie berechnet?“: worauf die Schätzung beruht, was gerade im Zyklus passiert und wozu sie nicht taugt.
struct ReasonSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(CycleStore.self) private var store
    let lines: [String]
    /// Der letzte Abstand sieht nach einem vergessenen Eintrag aus: nachtragen oder sagen, dass er stimmt.
    var missing: JudgedCycle?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(lines, id: \.self) { line in
                        Text(line)
                            .font(Typo.body)
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let missing {
                        VStack(alignment: .leading, spacing: 0) {
                            LinkButton(title: T("hist.gap.add")) {
                                store.calendarMonth = CycleMath.add(missing.length / 2, to: missing.start)
                                store.tab = "calendar"
                                dismiss()
                            }
                            LinkButton(title: T("hist.gap.right")) {
                                store.confirmCycle(from: missing.start, to: missing.next)
                                Haptics.success()
                                dismiss()
                            }
                        }
                    }
                    NoteText(T("note.estimate"))
                        .padding(.top, 12)
                        .ruled()
                }
                .padding(Metrics.gutter)
            }
            .appBackground()
            .navigationTitle(T("today.how"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) { SheetTitle(text: T("today.how")) }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
        .limitsLargestType()
    }
}

/// Erste Periode nachtragen: Beginn wählen, die üblichen Tage bis heute werden als Periode eingetragen.
struct FirstPeriodPicker: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(CycleStore.self) private var store
    @State private var start: Date?
    @State private var failed = false

    var body: some View {
        NavigationStack {
            FootPage {
                VStack(alignment: .leading, spacing: 16) {
                    MonthPick(day: $start, range: CycleMath.add(-PlanView.daysBack, to: store.today)...store.today,
                              periodLength: store.settings.usualPeriod)
                    NoteText(T("first.footer", store.settings.usualPeriod))
                }
                .padding(Metrics.gutter)
            } foot: {
                Button {
                    guard let start else { return }
                    Diary.logFirstPeriod(start: start, usualPeriod: store.settings.usualPeriod, today: store.today, in: context)
                    // Nicht gespeichert: Das Blatt bleibt offen.
                    if Diary.didFail {
                        failed = true
                        return
                    }
                    store.noteChange()
                    Haptics.success()
                    dismiss()
                } label: { Text(T("common.save")) }
                    .buttonStyle(PillStyle())
                    .disabled(start == nil)
            }
            .navigationTitle(T("today.first.button"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) { SheetTitle(text: T("today.first.button")) }
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
            .saveErrorAlert($failed)
        }
        .limitsLargestType()
    }
}
