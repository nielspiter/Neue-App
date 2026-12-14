import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“ (Entwürfe v3, Heute-a): Datum, Titel und Zyklustag als Kapsel, eine Karte mit der geschriebenen
/// Vorausschau (große, leichte Zahl) und dem Zyklus-Band, eine Karte „Letzte Einträge“, schwarzer Hauptknopf
/// „Periode hat heute begonnen“ bzw. „Periode endet“. Alles geschätzt, nicht zur Verhütung.
struct TodayView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var settings = CycleSettings.load()
    @State private var pickFirst = false
    @State private var endedTick = 0
    @State private var updatedNote = false
    /// Letzter Tipp auf „Periode hat heute begonnen“, solange „Rückgängig“ angeboten wird.
    @State private var startUndo: Diary.StartUndo?
    let onAdd: () -> Void

    private var today: Date { CycleMath.day(.now) }
    private var spans: [PeriodSpan] { Diary.periodSpans(logs) }
    private var forecast: Forecast {
        CycleMath.forecast(periods: spans, today: today, usualCycle: settings.usualCycle, usualPeriod: settings.usualPeriod)
    }
    private var showFertile: Bool { settings.showFertile && FertileWindow.enabled }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                        .padding(.horizontal, 4)
                        .padding(.bottom, 8)
                    if settings.paused {
                        pausedBlock
                    } else if spans.isEmpty {
                        firstPeriodBlock
                    } else {
                        forecastCard
                    }
                    entriesBlock
                    notesBlock
                    EstimateNote()
                        .padding(.horizontal, 4)
                    if !settings.paused, !spans.isEmpty {
                        if updatedNote {
                            Text(T("today.updated"))
                                .font(Typo.label)
                                .foregroundStyle(Palette.coralText)
                                .padding(.horizontal, 4)
                                .transition(.opacity)
                        }
                        mainButton
                            .padding(.top, 8)
                    }
                    if startUndo != nil { undoRow }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, PremiumMetrics.section)
            }
            .appBackground()
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear {
            settings = CycleSettings.load()
            Diary.continueOpenPeriod(today: today, usualPeriod: settings.usualPeriod, in: context)
        }
        .sheet(isPresented: $pickFirst) { FirstPeriodPicker(usualPeriod: settings.usualPeriod) }
    }

    // MARK: Kopf mit Zyklustag

    private var header: some View {
        HStack(alignment: .bottom, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(today.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguageChoice.locale)))
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
                Text(T("tab.today"))
                    .font(Typo.title)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 8)
            if !settings.paused, let day = forecast.cycleDay {
                Text(T("today.cycleDay", day))
                    .font(Typo.bodyStrong)
                    .foregroundStyle(Palette.coralText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Palette.coralTint, in: Capsule())
                    .padding(.bottom, 4)
            }
        }
        .padding(.top, PremiumMetrics.tight)
    }

    // MARK: Vorausschau in Worten mit Zyklus-Band

    private var forecastCard: some View {
        let f = forecast
        return Card(spacing: 10) {
            VStack(alignment: .leading, spacing: 10) {
                BigNumberText.make(headline(f), textFont: .system(.title2, design: .default, weight: .regular))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(4)
                    .minimumScaleFactor(0.5)
                ForEach(Array(detailLines(f).enumerated()), id: \.offset) { _, line in
                    Text(line)
                        .font(Typo.emphasis)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(reasonLine(f))
                    .font(Typo.label)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            ribbonBlock
                .padding(.top, 14)
        }
    }

    private func headline(_ f: Forecast) -> String {
        if let p = f.periodDay { return T("today.periodDay", p) }
        if f.lateDays > 0 { return T("today.late", f.lateDays) }
        if showFertile, f.phase == .fertile { return T("today.fertile") }
        return periodInText(f) ?? ""
    }

    /// „Periode voraussichtlich in 4 Tagen“ (bzw. morgen, heute).
    private func periodInText(_ f: Forecast) -> String? {
        guard let days = f.daysUntilNext(from: today) else { return nil }
        switch days {
        case ...0: return T("today.periodToday")
        case 1: return T("today.periodTomorrow")
        default: return T("today.periodIn", days)
        }
    }

    /// Beginn-Spanne und Blutungsdauer getrennt: „Beginn etwa 18. Dez. – 20. Dez.“, „Dauer etwa 5 Tage“.
    private func detailLines(_ f: Forecast) -> [String] {
        var lines: [String] = []
        if f.periodDay != nil {
            if let next = f.nextStart { lines.append(T("today.nextAfter", next.shortDay)) }
            return lines
        }
        guard f.lateDays == 0 else { return lines }
        if showFertile, f.phase == .fertile {
            if let o = f.ovulation { lines.append(T("today.ovulation", o.shortDay)) }
            if let p = periodInText(f) { lines.append(p) }
        }
        if let w = f.startWindow { lines.append(T("today.startAbout", Self.rangeText(w))) }
        lines.append(T("today.duration", f.periodLength))
        return lines
    }

    /// Ein Tag („18. Dez.“) oder eine Spanne („18. Dez. – 20. Dez.“).
    static func rangeText(_ r: ClosedRange<Date>) -> String {
        r.lowerBound == r.upperBound ? r.lowerBound.dayMonth : T("range.dates", r.lowerBound.dayMonth, r.upperBound.dayMonth)
    }

    /// Worauf die Schätzung beruht, ehrlich für 0, 1 und wenige Zyklen.
    private func reasonLine(_ f: Forecast) -> String {
        let lengths = Array(CycleMath.cycleLengths(spans).suffix(CycleMath.maxCyclesForAverage))
        guard let lo = lengths.min(), let hi = lengths.max() else {
            return T("today.reason.usual", f.cycleLength) + " " + T("today.reason.none")
        }
        if lengths.count == 1 { return T("today.reason.single", lo) + " " + T("today.reason.few") }
        let reason = T("today.reason.range", lengths.count, lo, hi)
        return lengths.count < 3 ? reason + " " + T("today.reason.few") : reason
    }

    // MARK: Zyklusband

    private var ribbonBlock: some View {
        let f = forecast
        let model = ribbonModel(f)
        return VStack(alignment: .leading, spacing: 12) {
            CycleRibbon(days: model.days, periodDays: model.periodDays, today: f.cycleDay, fertile: model.fertile,
                        ovulation: model.ovulation, nextPeriod: model.next, startLabel: model.startLabel,
                        ovulationLabel: model.ovulationLabel, endLabel: model.endLabel,
                        todayLabel: T("tab.today").lowercased(with: AppLanguageChoice.locale),
                        todayDateLabel: today.dayMonth)
            FlowRows(spacing: 14) {
                LegendItem(kind: .period, title: T("legend.measured"))
                LegendItem(kind: .forecast, title: T("legend.forecast"))
                if showFertile {
                    LegendItem(kind: .fertile, title: T("legend.fertile"))
                    LegendItem(kind: .ovulation, title: T("legend.ovulation"))
                }
            }
        }
    }

    private struct RibbonModel {
        var days: Int
        var periodDays: Int
        var fertile: ClosedRange<Int>?
        var ovulation: Int?
        var next: ClosedRange<Int>?
        var startLabel: String
        var ovulationLabel: String?
        var endLabel: String?
    }

    private func ribbonModel(_ f: Forecast) -> RibbonModel {
        guard let last = spans.last else {
            return RibbonModel(days: f.cycleLength, periodDays: 0, startLabel: "")
        }
        let cycleDay = f.cycleDay ?? 1
        let nextIndex = f.nextStart.map { CycleMath.days(from: last.start, to: $0) + 1 }
        var days = max(f.cycleLength + 2, cycleDay + 1)
        if let nextIndex { days = max(days, nextIndex + 2) }
        days = min(days, 70)
        var model = RibbonModel(days: days, periodDays: min(last.length, days), startLabel: last.start.dayMonth)
        if let nextIndex, nextIndex <= days {
            model.next = nextIndex...min(days, nextIndex + max(0, f.periodLength - 1))
            model.endLabel = f.nextStart.map { T("today.ribbon.next", $0.dayMonth) }
        }
        if showFertile, let o = f.ovulation {
            let idx = CycleMath.days(from: last.start, to: o) + 1
            if idx >= 1, idx <= days {
                model.ovulation = idx
                model.fertile = max(1, idx - CycleMath.fertileBefore)...min(days, idx + CycleMath.fertileAfter)
                model.ovulationLabel = T("legend.fertile")
            }
        }
        return model
    }

    // MARK: Letzte Einträge

    private var entriesBlock: some View {
        let todayLog = logs.first { $0.day == today }
        let earlier = Array(logs.filter { $0.day < today && !$0.isEmpty }.suffix(2).reversed())
        return Card {
            CardHeader(T("today.entries")) {
                Button(action: onAdd) {
                    Text(verbatim: "+ " + T("entry.add"))
                        .font(Typo.bodyStrong)
                        .foregroundStyle(Palette.coralText)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            Hairline().padding(.top, 6)
            Button(action: onAdd) {
                entryRow(T("tab.today"), text: summary(todayLog) ?? T("tile.symptoms.none"), muted: todayLog == nil, chevron: true)
            }
            .buttonStyle(.plain)
            ForEach(earlier, id: \.day) { log in
                Hairline()
                entryRow(log.day.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(AppLanguageChoice.locale)),
                         text: summary(log) ?? "", muted: true, chevron: false)
            }
        }
    }

    /// Zeile „Heute ……… Kopfschmerz, gereizt ›“.
    private func entryRow(_ label: String, text: String, muted: Bool, chevron: Bool) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(label).font(Typo.body).foregroundStyle(Palette.ink).lineLimit(1).fixedSize()
                Text(text)
                    .font(Typo.body)
                    .foregroundStyle(muted ? Palette.mute : Palette.ink)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .multilineTextAlignment(.trailing)
                if chevron { Chevron() }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(Typo.body).foregroundStyle(Palette.ink)
                Text(text)
                    .font(Typo.body)
                    .foregroundStyle(muted ? Palette.mute : Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// „Krämpfe · gereizt · 36,61 °C“
    private func summary(_ log: DayLog?) -> String? {
        guard let log, !log.isEmpty else { return nil }
        var parts: [String] = []
        if let f = log.flow { parts.append(f.title) } else if log.isPeriod { parts.append(T("legend.period")) }
        parts += Symptom.allCases.filter(log.symptoms.contains).map(\.title)
        if let t = log.temperature { parts.append(t.twoDecimals + " °C") }
        if !log.note.isEmpty { parts.append(log.note) }
        return parts.joined(separator: " · ")
    }

    // MARK: Notizen (Phase, Kinderwunsch, Erinnerung)

    private var notesBlock: some View {
        let f = forecast
        let plan = ReminderPlan.load()
        let next = plan.dates(for: f, settings: settings)
        let reminderText: String = {
            if let p = next.period { return T("tile.reminder.period", p.shortDay) }
            if plan.pill { return T("tile.reminder.pill", String(format: "%02d:%02d", plan.pillHour, plan.pillMinute)) }
            return T("tile.reminder.none")
        }()
        let phaseText: String = (settings.paused ? nil : f.phase).map { phase in
            phase == .fertile && !showFertile ? CyclePhase.follicular.detail : phase.detail
        } ?? T("tile.phase.none")
        let conceive = settings.goal == .conceive && showFertile
        return Card(padding: 16) {
            RuledRow(T("tile.phase")) {
                Text(phaseText).font(Typo.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            }
            if conceive {
                RuledRow(T("tile.conceive")) {
                    Text(f.fertile.map { T("tile.conceive.window", $0.lowerBound.dayMonth, $0.upperBound.dayMonth) } ?? T("tile.phase.none"))
                        .font(Typo.body).foregroundStyle(Palette.ink)
                }
            }
            RuledRow(T("tile.reminder"), showsLine: false) {
                Text(reminderText).font(Typo.body).foregroundStyle(Palette.ink)
            }
        }
    }

    // MARK: Leiste unten

    @ViewBuilder private var mainButton: some View {
        if let last = spans.last, forecast.periodDay != nil {
            if endedTick >= 0, Diary.endedFlag(last.start) {
                // Ende eingetragen: kein Knopf mehr, nur die Bestätigung (ab morgen keine Fortführung).
                HStack(spacing: 8) {
                    Image(systemName: "checkmark").font(.system(size: 15, weight: .regular)).accessibilityHidden(true)
                    Text(T("today.end"))
                }
                .font(Typo.bodyStrong)
                .foregroundStyle(Palette.mute)
                .frame(maxWidth: .infinity, minHeight: 56)
            } else {
                Button { Diary.endPeriod(startedOn: last.start); endedTick += 1; Haptics.tap() } label: {
                    barLabel(T("today.end"))
                }
                .buttonStyle(PillButtonStyle())
            }
        } else {
            Button {
                startPeriodToday()
                core.notePositiveMoment()
                Achievements.evaluate(periods: Diary.periodSpans(Diary.all(context)), hasEntries: true, badges: badges)
            } label: {
                barLabel(T("today.start"))
            }
            .buttonStyle(PillButtonStyle())
        }
    }

    /// Knopftext mit feinem Tropfen davor.
    private func barLabel(_ title: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "drop")
                .font(.system(size: 17, weight: .light))
                .accessibilityHidden(true)
            Text(title)
        }
    }

    /// „Periode hat heute begonnen“: eintragen und „Rückgängig“ für eine Weile anbieten.
    private func startPeriodToday() {
        let undo = Diary.startPeriod(on: today, in: context)
        Haptics.success()
        showUpdated()
        withAnimation(Motion.selectAnimation) { startUndo = undo }
        Task {
            try? await Task.sleep(nanoseconds: 12_000_000_000)
            if startUndo == undo { withAnimation(Motion.selectAnimation) { startUndo = nil } }
        }
    }

    private var undoRow: some View {
        HStack(spacing: 12) {
            Text(T("today.start.done"))
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                if let undo = startUndo { Diary.undoStart(undo, in: context) }
                withAnimation(Motion.selectAnimation) { startUndo = nil; updatedNote = false }
                Haptics.tap()
            } label: {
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

    /// Kurze Rückmeldung „Vorausschau aktualisiert“ nach dem Eintragen (Leitbild: „Predictions updated“).
    private func showUpdated() {
        withAnimation(Motion.selectAnimation) { updatedNote = true }
        Task {
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            withAnimation(Motion.selectAnimation) { updatedNote = false }
        }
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
            CycleRibbon(days: settings.usualCycle, periodDays: 0, today: nil, fertile: nil, ovulation: nil, nextPeriod: nil,
                        startLabel: "", ovulationLabel: nil, endLabel: nil, todayLabel: "")
            Button { pickFirst = true } label: { Text(T("today.first.button")) }
                .buttonStyle(PillButtonStyle())
            Button { startPeriodToday() } label: { barLabel(T("today.start")) }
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
            Button {
                settings.paused = false
                settings.save()
            } label: { Text(T("paused.resume")) }
                .buttonStyle(PillButtonStyle(kind: .quiet))
        }
    }
}

/// Erste Periode nachtragen: Beginn wählen, die üblichen Tage werden als Periode eingetragen.
struct FirstPeriodPicker: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let usualPeriod: Int
    @State private var start = CycleMath.add(-14, to: .now)

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker(T("first.start"), selection: $start, in: CycleMath.add(-90, to: .now)...Date.now, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .tint(Palette.coralText)
                } footer: { Text(T("first.footer", usualPeriod)).font(Typo.note) }
            }
            .scrollContentBackground(.hidden)
            .appBackground()
            .navigationTitle(T("today.first.button"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        let days = (0..<usualPeriod).map { CycleMath.add($0, to: start) }.filter { $0 <= CycleMath.day(.now) }
                        for d in days { Diary.ensureLog(for: d, in: context).isPeriod = true }
                        if let s = days.first { Diary.endPeriod(startedOn: s) }
                        try? context.save()
                        Haptics.success()
                        dismiss()
                    }
                }
            }
        }
    }
}
