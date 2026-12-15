import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“ (Entwürfe v3, Heute-a, Design v3.1): Datum, Titel und Zyklustag, eine Karte mit der Vorausschau
/// (Zeitraum zuerst: „Beginn voraussichtlich 18.–20. Dez.“, „in etwa 4 Tagen“ kleiner) und dem Zykluslineal, darunter
/// die eine Hauptaktion (schwarz): heute eintragen. „Periode hat begonnen“ ist nur um den erwarteten Beginn (±3 Tage)
/// hervorgehoben, sonst eine ruhige Zeile. Alles geschätzt, nicht zur Verhütung.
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
    private var startEmphasized: Bool { PeriodStartEmphasis.isEmphasized(forecast, today: today) }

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
                        if updatedNote {
                            Text(T("today.updated"))
                                .font(Typo.label)
                                .foregroundStyle(Palette.coralText)
                                .padding(.horizontal, 4)
                                .transition(.opacity)
                        }
                        actions
                    }
                    if startUndo != nil { undoRow }
                    entriesBlock
                    notesBlock
                    if !settings.paused, !spans.isEmpty, !startEmphasized { quietPeriodRow }
                    EstimateNote()
                        .padding(.horizontal, 4)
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
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .bottom, spacing: 12) {
                titleBlock
                Spacer(minLength: 8)
                cycleDayBadge
            }
            VStack(alignment: .leading, spacing: 8) {
                titleBlock
                cycleDayBadge
            }
        }
        .padding(.top, PremiumMetrics.tight)
    }

    private var titleBlock: some View {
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
    }

    @ViewBuilder private var cycleDayBadge: some View {
        if !settings.paused, let day = forecast.cycleDay {
            Text(T("today.cycleDay", day))
                .font(Typo.bodyStrong)
                .foregroundStyle(Palette.coralText)
                .fixedSize()
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Palette.coralTint, in: Capsule())
                .padding(.bottom, 4)
        }
    }

    // MARK: Vorausschau (Zeitraum zuerst) mit Zykluslineal

    private var forecastCard: some View {
        let f = forecast
        let text = ForecastText(f, today: today, showFertile: showFertile, conceive: settings.goal == .conceive)
        return Card(spacing: 10) {
            VStack(alignment: .leading, spacing: 6) {
                if let lead = text.lead {
                    Text(lead)
                        .font(Typo.lead)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(text.main)
                    .font(Typo.rangeDisplay)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let secondary = text.secondary {
                    Text(secondary)
                        .font(Typo.body)
                        .foregroundStyle(Palette.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .accessibilityElement(children: .combine)
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(text.details.enumerated()), id: \.offset) { _, line in
                    Text(line)
                        .font(Typo.body)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(reasonLine(f))
                    .font(Typo.label)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 6)
            ribbonBlock
                .padding(.top, 14)
        }
    }

    /// Worauf die Schätzung beruht, ehrlich für 0, 1 und wenige Zyklen und bei großen Schwankungen.
    private func reasonLine(_ f: Forecast) -> String {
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

    // MARK: Zykluslineal

    private var ribbonBlock: some View {
        let f = forecast
        let model = RulerModel.current(spans: spans, forecast: f, showFertile: showFertile)
        return VStack(alignment: .leading, spacing: 12) {
            if let model {
                CycleRibbon(days: model.days, periodDays: model.periodDays, today: model.marker, fertile: model.fertile,
                            ovulation: model.ovulation, nextPeriod: model.next, startLabel: model.start.dayMonth,
                            ovulationLabel: model.fertile == nil ? nil : T("legend.fertile"),
                            endLabel: model.next == nil ? nil : model.nextStart.map { T("today.ribbon.next", $0.dayMonth) },
                            todayLabel: T("tab.today").lowercased(with: AppLanguageChoice.locale),
                            todayDateLabel: today.dayMonth)
                    .accessibilityRepresentation {
                        Text(T("ruler.a11y.current", model.marker ?? 1, model.days))
                    }
            }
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

    // MARK: Aktionen: heute eintragen (Hauptaktion), Periodenbeginn nur um den erwarteten Beginn hervorgehoben

    private var actions: some View {
        VStack(spacing: 10) {
            Button(action: onAdd) {
                HStack(spacing: 10) {
                    Image(systemName: "plus")
                        .font(.system(size: 17, weight: .regular))
                        .accessibilityHidden(true)
                    Text(T("today.logToday"))
                }
            }
            .buttonStyle(PillButtonStyle())
            if startEmphasized {
                Button { startPeriodTapped() } label: { dropLabel(T("today.start")) }
                    .buttonStyle(PillButtonStyle(kind: .quiet))
            }
        }
    }

    /// Ruhige Zeile: „Periode hat heute begonnen“ außerhalb von ±3 Tagen, „Periode ist vorbei“ während der Periode.
    @ViewBuilder private var quietPeriodRow: some View {
        if let last = spans.last, forecast.periodDay != nil {
            if endedTick >= 0, Diary.endedFlag(last.start) {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark").font(.system(size: 15, weight: .regular)).accessibilityHidden(true)
                    Text(T("today.end"))
                }
                .font(Typo.body)
                .foregroundStyle(Palette.mute)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .padding(.horizontal, 4)
            } else {
                Button { Diary.endPeriod(startedOn: last.start); endedTick += 1; Haptics.tap() } label: {
                    quietRowLabel(T("today.end"))
                }
                .buttonStyle(.plain)
            }
        } else {
            Button { startPeriodTapped() } label: { quietRowLabel(T("today.start")) }
                .buttonStyle(.plain)
        }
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
        startPeriodToday()
        core.notePositiveMoment()
        Achievements.evaluate(periods: Diary.periodSpans(Diary.all(context)), hasEntries: true, badges: badges)
    }

    // MARK: Letzte Einträge

    private var entriesBlock: some View {
        let todayLog = logs.first { $0.day == today }
        let earlier = Array(logs.filter { $0.day < today && !$0.isEmpty }.suffix(2).reversed())
        return Card {
            CardHeader(T("today.entries"))
                .padding(.bottom, 10)
            Hairline()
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

    // MARK: Phase und Erinnerung (ohne eigene Karte: kein zusammengehöriger Bereich)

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
        return VStack(alignment: .leading, spacing: 0) {
            RuledRow(T("tile.phase")) {
                Text(phaseText).font(Typo.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            }
            RuledRow(T("tile.reminder"), showsLine: false) {
                Text(reminderText).font(Typo.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 4)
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
            Button { startPeriodToday() } label: { dropLabel(T("today.start")) }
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
