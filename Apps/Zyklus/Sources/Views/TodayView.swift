import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“: groß, in wie vielen Tagen die Periode zu erwarten ist (immer eine Spanne), darunter die Linie, die
/// sich ab heute teilt, und der breite Knopf „Eintragen“. Dann ruhige Zeilen: Beginn oder Ende der Periode, der letzte
/// Eintrag, die nächste Erinnerung, worauf die Schätzung beruht. Alles Geschätzte ist so benannt und nie zur Verhütung.
struct TodayView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(CycleStore.self) private var store
    @Environment(\.modelContext) private var context
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var pickFirst = false
    @State private var showReason = false
    @State private var askLastDay = false
    /// Angetippter Tag der Linie, nil = heute.
    @State private var chosenDay: Int?
    /// Länge des Zyklus, den „Periode hat heute begonnen“ gerade abgeschlossen hat.
    @State private var closedCycle: Int?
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
                VStack(alignment: .leading, spacing: 0) {
                    dateLine
                    if settings.paused {
                        pausedBlock
                    } else if spans.isEmpty {
                        firstPeriodBlock
                    } else {
                        cycleBlock(forecast, spans: spans)
                    }
                    addButton
                        .padding(.bottom, 8)
                    if undo != nil { undoRow }
                    if !settings.paused, !spans.isEmpty { periodRow(forecast, spans: spans) }
                    lastEntry
                    reminderRow(forecast)
                    if !settings.paused, !spans.isEmpty { reasonToggle(forecast, spans: spans) }
                    EstimateNote()
                        .padding(.top, 16)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, Leicht.pageBottom)
            }
            .appBackground()
            .coversStatusBar()
            .toolbar(.hidden, for: .navigationBar)
        }
        .onChange(of: store.today) { _, _ in chosenDay = nil }
        .sheet(isPresented: $pickFirst) { FirstPeriodPicker() }
    }

    // MARK: Kopf

    private var dateLine: some View {
        Text(today.longDay)
            .font(Typo.body)
            .foregroundStyle(Palette.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, PremiumMetrics.tight)
            .padding(.bottom, 4)
    }

    private func headline(_ title: String, _ detail: String?) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(Typo.title)
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            if let detail {
                Text(detail)
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Vorausschau und Linie (eine Quelle: `Forecast`)

    @ViewBuilder private func cycleBlock(_ f: Forecast, spans: [PeriodSpan]) -> some View {
        let showFertile = store.showsFertile(logs)
        let text = ForecastText(f, today: today, showFertile: showFertile, conceive: settings.goal == .conceive)
        if let head = TodayHeadline.make(f) {
            VStack(alignment: .leading, spacing: 6) {
                headline(head.title, head.detail)
                if let fertile = text.fertile {
                    Text(fertile)
                        .font(Typo.body)
                        .foregroundStyle(Palette.fertileText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Überfällig: mögliche Gründe, ein vergessener Eintrag oder der Rat zum Arzt stehen offen da.
                if head.isLate {
                    ForEach(text.more, id: \.self) { line in
                        Text(line)
                            .font(Typo.body)
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        if let model = BranchModel.make(spans: spans, forecast: f, showFertile: showFertile) {
            branch(model)
        }
    }

    private func branch(_ model: BranchModel) -> some View {
        let when = DayRange.text(model.date(model.span.first)...model.date(model.span.last))
        return VStack(alignment: .leading, spacing: 4) {
            BranchPicture(model: model, selected: $chosenDay)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("branch.a11y", model.today, when))
                .accessibilityValue(chosenDay.map { BranchWords.day($0, model) } ?? "")
                .accessibilityAdjustableAction { step($0, model) }
            if let chosenDay {
                Button { self.chosenDay = nil } label: {
                    HStack(spacing: 12) {
                        Text(BranchWords.day(chosenDay, model))
                            .font(Typo.bodyStrong)
                            .foregroundStyle(Palette.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(T("cal.backToday"))
                            .font(Typo.body)
                            .foregroundStyle(Palette.coralText)
                    }
                    .multilineTextAlignment(.leading)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 16)
        .padding(.bottom, 14)
    }

    private func step(_ direction: AccessibilityAdjustmentDirection, _ model: BranchModel) {
        let current = chosenDay ?? model.today
        let next: Int
        switch direction {
        case .increment: next = min(model.lastDay, current + 1)
        case .decrement: next = max(1, current - 1)
        @unknown default: return
        }
        chosenDay = next == model.today ? nil : next
    }

    /// „Wie berechnet?“ klappt auf, was die Arme bedeuten und worauf die Schätzung beruht.
    private func reasonToggle(_ f: Forecast, spans: [PeriodSpan]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(Motion.selectAnimation) { showReason.toggle() }
            } label: {
                HStack(spacing: 12) {
                    Text(T("today.how"))
                        .font(Typo.body)
                        .foregroundStyle(Palette.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: showReason ? "chevron.up" : "chevron.down")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(Palette.mute)
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(showReason ? T("hist.tally.open") : T("hist.tally.closed"))
            if showReason {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(reasonLines(f, spans: spans), id: \.self) { line in
                        Text(line)
                    }
                }
                .font(Typo.label)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 12)
                .transition(.opacity)
            }
        }
        .overlay(alignment: .bottom) { Hairline() }
    }

    private func reasonLines(_ f: Forecast, spans: [PeriodSpan]) -> [String] {
        var lines = [reasonLine(f, spans: spans)]
        lines.append(f.recentCycles.count >= 2 ? T("branch.hint") : T("branch.margin"))
        lines.append(NoBreak.numbers(T("today.duration", f.periodLength)))
        let byPill = store.hidesFertileForPill(logs)
        if !byPill, f.lateDays == 0, let phase = f.phase { lines.append(phaseText(phase)) }
        if byPill { lines.append(T("fertile.pill")) }
        return lines
    }

    /// Worauf die Schätzung beruht, ehrlich für 0, 1 und wenige Zyklen und bei großen Schwankungen.
    private func reasonLine(_ f: Forecast, spans: [PeriodSpan]) -> String {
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

    /// Beginn oder Ende der Periode. Um den erwarteten Beginn als Knopf, sonst als ruhige Zeile. Kurz nach dem letzten
    /// Blutungstag heißt der Tipp „dauert noch an“, weil er keine neue Periode beginnt.
    @ViewBuilder private func periodRow(_ f: Forecast, spans: [PeriodSpan]) -> some View {
        if let last = spans.last, let day = f.periodDay {
            if Diary.endedFlag(last.start) {
                Text(T("today.end.lastDay"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .overlay(alignment: .bottom) { Hairline() }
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
                            .padding(.vertical, 8)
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
            Button { startPeriodTapped() } label: { Text(T("today.start")) }
                .buttonStyle(PillButtonStyle(kind: .quiet))
                .padding(.bottom, 8)
        } else {
            Button { startPeriodTapped() } label: { quietRowLabel(T("today.start")) }
                .buttonStyle(.plain)
        }
    }

    private func finish(_ span: PeriodSpan, on day: Date) {
        Diary.finishPeriod(span, lastDay: day, in: context)
        closedCycle = nil
        Haptics.success()
        offerUndo(.end(span))
    }

    private func quietRowLabel(_ title: String) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            Chevron()
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .overlay(alignment: .bottom) { Hairline() }
        .contentShape(Rectangle())
    }

    private func startPeriodTapped() {
        let before = CycleMath.cycleLengths(spans).count
        let step = Diary.startPeriod(on: today, in: context)
        let lengths = CycleMath.cycleLengths(Diary.periodSpans(Diary.all(context)))
        // Der schönste Moment: Ein Zyklus ist fertig und macht die Schätzung genauer.
        closedCycle = lengths.count > before ? lengths.last : nil
        chosenDay = nil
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
                .padding(.vertical, 8)
                .frame(minHeight: 52)
                .overlay(alignment: .bottom) { Hairline() }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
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

    /// Nur wenn eine Erinnerung eingeschaltet ist: wann die nächste kommt oder warum keine kommen kann.
    @ViewBuilder private func reminderRow(_ f: Forecast) -> some View {
        if store.plan.isAnyOn, !settings.paused {
            Button { store.tab = "me" } label: { quietRowLabel(reminderText(f)) }
                .buttonStyle(.plain)
        }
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
        return HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(isEnd ? T("today.end.done") : T("today.start.done"))
                    .font(Typo.bodyStrong)
                    .foregroundStyle(Palette.ink)
                if !isEnd, let closedCycle {
                    Text(NoBreak.numbers(T("today.newCycle", closedCycle)))
                        .font(Typo.body)
                        .foregroundStyle(Palette.ink)
                }
            }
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
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) { Hairline() }
        .transition(.opacity)
    }

    // MARK: Erste Periode, Pause

    /// Vor dem ersten Eintrag: dieselbe Linie als Beispiel, darunter der eine Schritt, der daraus die eigene macht.
    private var firstPeriodBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            headline(T("q.welcome.title"), T("today.first.body"))
            VStack(alignment: .leading, spacing: 8) {
                BranchPicture(model: .example(today: today))
                    .accessibilityHidden(true)
                Text(T("pay.example"))
                    .font(Typo.label)
                    .foregroundStyle(Palette.mute)
            }
            .padding(.top, 16)
            .padding(.bottom, 14)
            Button { pickFirst = true } label: { Text(T("today.first.button")) }
                .buttonStyle(PillButtonStyle())
                .padding(.bottom, 8)
            Button { startPeriodTapped() } label: { quietRowLabel(T("today.start")) }
                .buttonStyle(.plain)
                .padding(.bottom, 8)
        }
    }

    private var pausedBlock: some View {
        VStack(alignment: .leading, spacing: 16) {
            headline(T("paused.title"), T("paused.body"))
            Button { store.settings.paused = false } label: { Text(T("paused.resume")) }
                .buttonStyle(PillButtonStyle(kind: .quiet))
        }
        .padding(.bottom, 8)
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
