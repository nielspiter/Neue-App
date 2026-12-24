import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“: Datum, eine Karte mit der Blüte des laufenden Zyklus (ein Blatt je Tag), darunter „Periode in
/// 6 Tagen“ mit Datum und der breite Knopf „Eintragen“. Dann eine Zeile für Beginn oder Ende der Periode, der letzte
/// Eintrag, Phase und Erinnerung. Alles Geschätzte ist so benannt und nie zur Verhütung gedacht.
struct TodayView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(CycleStore.self) private var store
    @Environment(\.modelContext) private var context
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var pickFirst = false
    @State private var showReason = false
    @State private var askLastDay = false
    /// Tag, den die Blüte statt heute zeigt.
    @State private var flowerDay: Int?
    @State private var isTurning = false
    /// Was sich nach einem Tipp noch zurücknehmen lässt.
    @State private var undo: UndoStep?
    let onAdd: (Date) -> Void

    enum UndoStep: Equatable {
        case start(Diary.StartUndo)
        case end(PeriodSpan)
    }

    private var today: Date { store.today }
    private var settings: CycleSettings { store.settings }
    private var spans: [PeriodSpan] { Diary.periodSpans(logs) }

    var body: some View {
        let spans = self.spans
        let forecast = store.forecast(spans)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                        .padding(.horizontal, 4)
                        .padding(.bottom, 4)
                    if settings.paused {
                        pausedBlock
                        addButton
                    } else if spans.isEmpty {
                        firstPeriodBlock
                        addButton
                    } else {
                        forecastCard(forecast, spans: spans)
                        periodRow(forecast, spans: spans)
                    }
                    if undo != nil { undoRow }
                    lastEntry
                    notesBlock(forecast)
                    EstimateNote()
                        .padding(.horizontal, 4)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, Leicht.pageBottom)
            }
            .scrollDisabled(isTurning)
            .appBackground()
            .coversStatusBar()
            .toolbar(.hidden, for: .navigationBar)
        }
        .onChange(of: store.today) { _, _ in flowerDay = nil }
        .sheet(isPresented: $pickFirst) { FirstPeriodPicker() }
    }

    // MARK: Kopf

    /// Datum und Titel, davor klein die Ringelblume.
    private var header: some View {
        titleBlock
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, PremiumMetrics.tight)
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 6) {
                CalendulaMark(size: 16)
                Text(today.longDay)
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("today.title"))
                .font(Typo.title)
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Blüte und Vorausschau (eine Quelle: `Forecast`)

    private func forecastCard(_ f: Forecast, spans: [PeriodSpan]) -> some View {
        let showFertile = store.showsFertile(logs)
        let text = ForecastText(f, today: today, showFertile: showFertile, conceive: settings.goal == .conceive)
        return Card(spacing: 0) {
            flower(f, spans: spans, showFertile: showFertile)
                .padding(.bottom, 8)
            VStack(spacing: 4) {
                mainLine(text.main)
                ForEach([text.detail, text.fertile].compactMap { $0 }.prefix(1), id: \.self) { line in
                    Text(line)
                        .font(Typo.label)
                        .foregroundStyle(Palette.mute)
                }
                // Überfällig: mögliche Gründe, ein vergessener Eintrag oder der Rat zum Arzt stehen offen da.
                if f.lateDays > 0 {
                    ForEach(text.more, id: \.self) { line in
                        Text(line)
                            .font(Typo.label)
                            .foregroundStyle(Palette.ink)
                            .padding(.top, 4)
                    }
                }
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            reasonToggle(f, spans: spans, more: f.lateDays > 0 ? [] : text.more)
                .padding(.top, 2)
            addButton
                .padding(.top, 8)
        }
    }

    /// „Periode in 6 Tagen“ / „ca. 25. Dez.“: die Teile untereinander, ohne Trennpunkt.
    private func mainLine(_ main: String) -> some View {
        VStack(spacing: 2) {
            ForEach(Array(NoBreak.parts(main).enumerated()), id: \.offset) { _, part in
                Text(part)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .font(Typo.emphasis)
        .foregroundStyle(Palette.ink)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(main)
    }

    @ViewBuilder private func flower(_ f: Forecast, spans: [PeriodSpan], showFertile: Bool) -> some View {
        if let model = RulerModel.current(spans: spans, forecast: f, showFertile: showFertile) {
            let arc = ArcDays.make(model: model, forecast: f)
            let petals = FlowerModel.make(arc)
            let cycleDay = f.cycleDay ?? arc.today
            VStack(spacing: 10) {
                CycleFlower(model: petals, number: flowerDay ?? cycleDay, selected: $flowerDay, isTurning: $isTurning)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(T("flower.a11y", cycleDay, f.cycleLength))
                    .accessibilityValue(flowerDay.map { dayText($0, start: model.start, petals: petals) } ?? "")
                    .accessibilityAdjustableAction { direction in
                        step(direction, count: petals.petals.count, today: arc.today)
                    }
                if let flowerDay {
                    Button { self.flowerDay = nil } label: {
                        VStack(spacing: 2) {
                            Text(dayText(flowerDay, start: model.start, petals: petals))
                                .font(Typo.bodyStrong)
                                .foregroundStyle(Palette.ink)
                                .multilineTextAlignment(.center)
                            Text(T("cal.backToday"))
                                .font(Typo.label)
                                .foregroundStyle(Palette.coralText)
                        }
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                } else {
                    flowerLegend(hasFertile: petals.petals.contains { $0.tone == .fertile })
                }
            }
        }
    }

    /// Farben der Blüte mit Worten: fruchtbare Tage sind nie nur an der Farbe zu erkennen.
    private func flowerLegend(hasFertile: Bool) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 20) { legendItems(hasFertile) }
            VStack(alignment: .leading, spacing: 6) { legendItems(hasFertile) }
        }
        .frame(maxWidth: .infinity, minHeight: 44)
        .accessibilityHidden(true)
    }

    @ViewBuilder private func legendItems(_ hasFertile: Bool) -> some View {
        legendItem(T("legend.period"), color: Palette.coral)
        if hasFertile { legendItem(T("flower.fertile"), color: Palette.fertile) }
    }

    private func legendItem(_ title: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Capsule().fill(color).frame(width: 6, height: 18)
            Text(title).font(Typo.label).foregroundStyle(Palette.mute)
        }
    }

    /// „12. Dez.: fruchtbar, geschätzt“ zu einem Blatt.
    private func dayText(_ day: Int, start: Date, petals: FlowerModel) -> String {
        let date = CycleMath.add(day - 1, to: start).shortDay
        switch petals.petals.first(where: { $0.day == day })?.tone {
        case .period: return date + ": " + T("legend.period")
        case .fertile: return date + ": " + T("flower.fertile")
        default: return date
        }
    }

    private func step(_ direction: AccessibilityAdjustmentDirection, count: Int, today: Int) {
        let current = flowerDay ?? today
        let next: Int
        switch direction {
        case .increment: next = min(count, current + 1)
        case .decrement: next = max(1, current - 1)
        @unknown default: return
        }
        flowerDay = next == today ? nil : next
    }

    /// „Wie berechnet?“ klappt auf, worauf die Schätzung beruht, dazu frühester Beginn und Dauer.
    private func reasonToggle(_ f: Forecast, spans: [PeriodSpan], more: [String]) -> some View {
        VStack(spacing: 4) {
            Button {
                withAnimation(Motion.selectAnimation) { showReason.toggle() }
            } label: {
                HStack(spacing: 6) {
                    Text(T("today.how"))
                        .font(Typo.label)
                    Image(systemName: showReason ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .regular))
                        .accessibilityHidden(true)
                }
                .foregroundStyle(Palette.mute)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(showReason ? T("hist.tally.open") : T("hist.tally.closed"))
            if showReason {
                VStack(spacing: 4) {
                    ForEach(more, id: \.self) { line in
                        Text(line)
                    }
                    Text(reasonLine(f, spans: spans))
                        .padding(.top, more.isEmpty ? 0 : 4)
                    if store.hidesFertileForPill(logs) { Text(T("fertile.pill")) }
                }
                .font(Typo.label)
                .foregroundStyle(Palette.mute)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// Worauf die Schätzung beruht, ehrlich für 0, 1 und wenige Zyklen und bei großen Schwankungen.
    private func reasonLine(_ f: Forecast, spans: [PeriodSpan]) -> String {
        let lengths = Array(CycleMath.cycleLengths(spans).suffix(CycleMath.maxCyclesForAverage))
        guard let lo = lengths.min(), let hi = lengths.max() else {
            return T("today.reason.usual", f.cycleLength) + " " + T("today.reason.none")
        }
        if lengths.count == 1 { return T("today.reason.single", lo) + " " + T("today.reason.few") }
        var reason = T("today.reason.range", lengths.count, lo, hi)
        if lengths.count < 3 { reason += " " + T("today.reason.few") }
        if hi - lo > 7 { reason += " " + T("today.reason.irregular") }
        return reason
    }

    /// Beginn oder Ende der Periode. Um den erwarteten Beginn als Knopf, sonst als ruhige Zeile. Kurz nach dem letzten
    /// Blutungstag heißt der Tipp „dauert noch an“, weil er keine neue Periode beginnt.
    @ViewBuilder private func periodRow(_ f: Forecast, spans: [PeriodSpan]) -> some View {
        if let last = spans.last, let day = f.periodDay {
            if Diary.endedFlag(last.start) {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark").font(.system(size: 15, weight: .regular)).accessibilityHidden(true)
                    Text(T("today.end.lastDay"))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(Typo.body)
                .foregroundStyle(Palette.mute)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .padding(.horizontal, 4)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    Button {
                        // Mit eingetragener Blutung von heute ist heute der letzte Tag, sonst fragt die App.
                        let hasFlow = logs.first { $0.day == today }?.flow != nil
                        if day == 1 || hasFlow { finish(last, on: today) } else { askLastDay = true }
                    } label: { quietRowLabel(T("today.end")) }
                        .buttonStyle(.plain)
                    if day < settings.usualPeriod {
                        Text(T("today.counts", settings.usualPeriod))
                            .font(Typo.note)
                            .foregroundStyle(Palette.mute)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 4)
                    }
                }
                .confirmationDialog(T("today.end.ask"), isPresented: $askLastDay, titleVisibility: .visible) {
                    Button(T("today.end.today")) { finish(last, on: today) }
                    Button(T("today.end.yesterday")) { finish(last, on: CycleMath.add(-1, to: today)) }
                    Button(T("common.cancel"), role: .cancel) {}
                }
            }
        } else if let last = spans.last, CycleMath.days(from: last.end, to: today) <= 2 {
            Button { startPeriodTapped() } label: { quietRowLabel(T("today.start.again")) }
                .buttonStyle(.plain)
        } else if PeriodStartEmphasis.isEmphasized(f, today: today) || f.lateDays > 0 {
            Button { startPeriodTapped() } label: { dropLabel(T("today.start")) }
                .buttonStyle(PillButtonStyle(kind: .quiet))
        } else {
            Button { startPeriodTapped() } label: { quietRowLabel(T("today.start")) }
                .buttonStyle(.plain)
        }
    }

    private func finish(_ span: PeriodSpan, on day: Date) {
        Diary.finishPeriod(span, lastDay: day, in: context)
        Haptics.success()
        offerUndo(.end(span))
    }

    private func quietRowLabel(_ title: String) -> some View {
        HStack(spacing: 12) {
            LineIcon(systemImage: "drop", color: Palette.coralText)
            Text(title)
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            Chevron()
        }
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        .contentShape(Rectangle())
    }

    /// Knopftext mit feinem Tropfen davor.
    private func dropLabel(_ title: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "drop")
                .font(.system(size: 17, weight: .light))
                .foregroundStyle(Palette.coralText)
                .accessibilityHidden(true)
            Text(title)
        }
    }

    private func startPeriodTapped() {
        let step = Diary.startPeriod(on: today, in: context)
        Haptics.success()
        offerUndo(.start(step))
        core.notePositiveMoment()
        Achievements.evaluate(periods: Diary.periodSpans(Diary.all(context)), hasEntries: true, badges: badges)
    }

    // MARK: Eintragen

    /// Hauptknopf der Seite. Vor der ersten Periode ruhig, weil dort „Letzte Periode eintragen“ zuerst kommt.
    private var addButton: some View {
        Button { onAdd(today) } label: { Text(T("entry.add")) }
            .buttonStyle(PillButtonStyle(kind: spans.isEmpty && !settings.paused ? .quiet : .coral))
    }

    // MARK: Letzter Eintrag

    /// Eine Zeile: „Gestern: gereizt, Heißhunger“. Intimes steht nur als Zahl da, Einzelheiten nach dem Antippen.
    @ViewBuilder private var lastEntry: some View {
        if let log = logs.last(where: { $0.day <= today && !$0.isEmpty }) {
            Button { onAdd(log.day) } label: {
                HStack(spacing: 12) {
                    (Text(dayName(log.day) + ": ").foregroundColor(Palette.ink).fontWeight(.medium)
                     + Text(summary(log)).foregroundColor(Palette.mute))
                        .font(Typo.body)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Chevron()
                }
                .frame(minHeight: 28)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .cardStyle(padding: 16)
            .accessibilityHint(T("entry.edit.hint"))
        }
    }

    private func dayName(_ d: Date) -> String {
        switch CycleMath.days(from: d, to: today) {
        case 0: return T("today.title")
        case 1: return T("today.yesterday")
        default: return d.shortDay
        }
    }

    private func summary(_ log: DayLog) -> String {
        EntrySummary.make(flow: log.flow, isPeriod: log.isPeriod, symptoms: log.symptoms, temperature: log.temperature,
                          note: log.note, declined: log.declined.count).line
    }

    // MARK: Phase und Erinnerung

    private func notesBlock(_ f: Forecast) -> some View {
        let phase = settings.paused || store.hidesFertileForPill(logs) ? nil : f.phase
        return VStack(alignment: .leading, spacing: 0) {
            if let phase, f.lateDays == 0 {
                RuledRow(T("tile.phase")) {
                    Text(phaseText(phase)).font(Typo.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                }
            }
            Button { store.tab = "me" } label: {
                RuledRow(T("tile.reminder"), showsLine: false) {
                    Text(reminderText(f)).font(Typo.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 4)
    }

    private func phaseText(_ phase: CyclePhase) -> String {
        phase == .fertile && !store.showsFertile(logs) ? CyclePhase.follicular.detail : phase.detail
    }

    /// Nur was wirklich kommt: Ohne erlaubte Mitteilungen ist nichts geplant.
    private func reminderText(_ f: Forecast) -> String {
        let plan = store.plan
        guard plan.isAnyOn, !settings.paused else { return T("tile.reminder.none") }
        guard store.notificationsAllowed else { return T("tile.reminder.blocked") }
        let next = plan.dates(for: f, settings: settings, showsFertile: store.showsFertile(logs))
        if let p = next.period { return T("tile.reminder.period", p.shortDay) }
        if let p = next.fertile { return T("tile.reminder.fertile", p.shortDay) }
        if plan.pill {
            let time = CycleMath.calendar.date(bySettingHour: plan.pillHour, minute: plan.pillMinute, second: 0, of: today) ?? today
            return T("tile.reminder.pill", time.formatted(.dateTime.hour().minute().locale(AppLanguageChoice.locale)))
        }
        return T("tile.reminder.none")
    }

    // MARK: Rückgängig

    /// „Rückgängig“ für eine Weile anbieten.
    private func offerUndo(_ step: UndoStep) {
        withAnimation(Motion.selectAnimation) { undo = step }
        Task {
            try? await Task.sleep(nanoseconds: 12_000_000_000)
            if undo == step { withAnimation(Motion.selectAnimation) { undo = nil } }
        }
    }

    private func takeBack() {
        switch undo {
        case .start(let step)?:
            Diary.undoStart(step, in: context)
        case .end(let span)?:
            Diary.reopenPeriod(startedOn: span.start)
            Diary.continueOpenPeriod(today: today, usualPeriod: max(settings.usualPeriod, span.length), in: context)
        case nil:
            break
        }
        withAnimation(Motion.selectAnimation) { undo = nil }
        Haptics.tap()
    }

    private var undoRow: some View {
        let isEnd: Bool = { if case .end? = undo { return true } else { return false } }()
        return HStack(spacing: 12) {
            Text(isEnd ? T("today.end.done") : T("today.start.done"))
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button { takeBack() } label: {
                Text(T("today.undo"))
                    .font(Typo.bodyStrong)
                    .foregroundStyle(Palette.coralText)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .cardStyle(padding: 16)
        .transition(.opacity)
    }

    // MARK: Erste Periode, Pause

    private var firstPeriodBlock: some View {
        Card(spacing: PremiumMetrics.row) {
            Text(T("today.first.title"))
                .font(Typo.sheetTitle)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("today.first.body"))
                .font(Typo.body)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
            CycleFlower(model: .empty(days: settings.usualCycle))
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            Button { pickFirst = true } label: { Text(T("today.first.button")) }
                .buttonStyle(PillButtonStyle())
            Button { startPeriodTapped() } label: { dropLabel(T("today.start")) }
                .buttonStyle(PillButtonStyle(kind: .quiet))
        }
    }

    private var pausedBlock: some View {
        Card(spacing: PremiumMetrics.row) {
            Text(T("paused.title"))
                .font(Typo.sheetTitle)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("paused.body"))
                .font(Typo.body)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button { store.settings.paused = false } label: { Text(T("paused.resume")) }
                .buttonStyle(PillButtonStyle(kind: .quiet))
        }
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
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Card { MonthPick(day: $start, range: CycleMath.add(-PlanView.daysBack, to: store.today)...store.today) }
                    Text(T("first.footer", store.settings.usualPeriod))
                        .font(Typo.note)
                        .foregroundStyle(Palette.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    Button {
                        guard let start else { return }
                        Diary.logFirstPeriod(start: start, usualPeriod: store.settings.usualPeriod, today: store.today, in: context)
                        Haptics.success()
                        dismiss()
                    } label: { Text(T("common.save")) }
                        .buttonStyle(PillButtonStyle())
                        .disabled(start == nil)
                }
                .padding(16)
            }
            .appBackground()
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
