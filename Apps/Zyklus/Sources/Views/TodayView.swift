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
    @State private var pickFirst = false
    @State private var showReason = false
    @State private var askLastDay = false
    /// Angetippter Tag der Pflanze, nil = heute.
    @State private var chosenDay: Int?
    /// Die Periode wurde gerade erst eingetragen: Die Blüte öffnet sich.
    @State private var opens = false
    /// Gerade beendete Periode, solange sich das zurücknehmen lässt.
    @State private var ended: PeriodSpan?
    let onAdd: (Date) -> Void

    private var today: Date { store.today }
    private var settings: CycleSettings { store.settings }

    var body: some View {
        let spans = Diary.periodSpans(logs)
        let forecast = store.forecast(spans)
        // Bei sehr großer Schrift stehen die Knöpfe gleich unter der Hauptsache (`largeFoot`), nicht erst nach der Liste.
        FootPage(footAtEnd: false) {
            if settings.paused {
                paused(forecast, spans)
            } else if spans.isEmpty {
                empty(forecast, spans)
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
        .onChange(of: store.today) { _, _ in
            chosenDay = nil
            ended = nil
        }
        .sheet(isPresented: $pickFirst) { FirstPeriodPicker() }
        .sheet(isPresented: $showReason) {
            ReasonSheet(lines: reasonLines(forecast))
        }
        .confirmationDialog(T("today.end.ask"), isPresented: $askLastDay, titleVisibility: .visible) {
            if let last = spans.last {
                Button(T("today.end.today")) { finish(last, on: today) }
                Button(T("today.end.yesterday")) { finish(last, on: CycleMath.add(-1, to: today)) }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    // MARK: Kopf

    private var dateLine: some View {
        Text(today.longDay)
            .font(Typo.body)
            .foregroundStyle(Palette.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func head(_ head: TodayHead, detail: String, isChosen: Bool, info: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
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
                .foregroundStyle(isChosen ? Palette.ink : Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(!isChosen)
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
            self.head(head, detail: chosenDay.map { PlantText.day($0, model) } ?? head.detail, isChosen: chosenDay != nil, info: true)
            largeFoot(f, spans)
            if head.isLate {
                NoteText(LateText.make(f))
                    .padding(.horizontal, Metrics.gutter)
                    .padding(.top, 10)
            }
            let entry = plantEntry(model)
            if typeSize.isAccessibilitySize {
                PlantList(model: model, entry: entry ?? lastEntry, openEntry: openLast)
                    .padding(.horizontal, Metrics.gutter - 4)
                    .padding(.top, 20)
            } else {
                PlantView(model: model, entry: entry, selected: $chosenDay, openEntry: openLast)
                    .padding(.top, model.stage == .waiting ? 0 : 8)
            }
            undoRow
            if let note = periodNote(f, spans) {
                NoteText(note, font: Typo.note)
                    .padding(.horizontal, Metrics.gutter)
                    .padding(.top, 12)
            }
        } else {
            largeFoot(f, spans)
        }
    }

    /// Während der Periode: dass die Tage von selbst mitzählen oder dass heute der letzte ist.
    private func periodNote(_ f: Forecast, _ spans: [PeriodSpan]) -> String? {
        guard let day = f.periodDay, let last = spans.last else { return nil }
        if Diary.endedFlag(last.start) { return ended == nil ? T("today.end.lastDay") : nil }
        return day < settings.usualPeriod ? T("today.counts", settings.usualPeriod) : nil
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
        openFlower(lastCycle: CycleMath.cycleLengths(spans).last)
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(T("today.strength"))
            FlowTiles(levels: Flow.allCases.filter(\.countsAsPeriod), selected: logs.first { $0.day == today }?.flow) { flow in
                Diary.setFlow(flow, on: today, in: context)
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
        if !settings.paused, spans.isEmpty {
            Button { pickFirst = true } label: { Text(T("today.first.choose")) }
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
        Diary.remember(undo)
        chosenDay = nil
        ended = nil
        // Der schönste Moment: Die Blüte öffnet sich.
        opens = true
        Haptics.success()
        core.notePositiveMoment()
        Achievements.evaluate(periods: Diary.periodSpans(Diary.all(context)), hasEntries: true, badges: badges)
    }

    /// Mit eingetragener Blutung von heute ist heute der letzte Tag, sonst fragt die App.
    private func endTapped(_ last: PeriodSpan) {
        if logs.first(where: { $0.day == today })?.flow != nil { finish(last, on: today) } else { askLastDay = true }
    }

    private func finish(_ span: PeriodSpan, on day: Date) {
        Diary.finishPeriod(span, lastDay: day, in: context)
        Diary.remember(nil)
        ended = span
        Haptics.success()
    }

    // MARK: Rückgängig

    @ViewBuilder private var undoRow: some View {
        if let ended {
            undoLine(T("today.end.done")) {
                Diary.reopenPeriod(startedOn: ended.start)
                Diary.continueOpenPeriod(today: today, usualPeriod: max(settings.usualPeriod, ended.length), in: context)
                self.ended = nil
            }
        } else if let step = Diary.rememberedUndo(today: today, logs: logs) {
            undoLine(T("today.start.done")) { Diary.undoStart(step, in: context) }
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
        lines.append(f.recentCycles.count >= 2 ? T("branch.hint") : T("branch.margin"))
        lines.append(NoBreak.numbers(T("today.duration", f.periodLength)))
        let byPill = store.hidesFertileForPill(logs)
        if !byPill, f.lateDays == 0, let phase = f.phase {
            lines.append(phase == .fertile && !store.showsFertile(logs) ? CyclePhase.follicular.detail : phase.detail)
        }
        if byPill { lines.append(T("fertile.pill")) }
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

/// „Wie berechnet?“: worauf die Schätzung beruht, was gerade im Zyklus passiert und wozu sie nicht taugt.
struct ReasonSheet: View {
    @Environment(\.dismiss) private var dismiss
    let lines: [String]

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
        }
        .limitsLargestType()
    }
}
