import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“ (Design v3.1, Blindtest 15.12.2026): Datum, Titel und Zyklustag, eine Karte mit dem Zyklus-Bogen
/// (Tag 24 von ca. 29, Periode/fruchtbar/Eisprung direkt beschriftet) und darunter die Vorausschau in einer Schreibweise
/// (Spanne „20.–22. Dez.“, „in 6 Tagen“, ein „voraussichtlich“ je Block). Worauf die Schätzung beruht, steht hinter „Wie berechnet?“. Eintragen
/// geht über den runden Knopf der Menüleiste (kein zweiter großer Knopf). „Periode hat begonnen“ ist nur um den
/// erwarteten Beginn (±3 Tage) hervorgehoben, sonst eine ruhige Zeile. Alles geschätzt, nicht zur Verhütung.
struct TodayView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var settings = CycleSettings.load()
    @State private var pickFirst = false
    @State private var endedTick = 0
    @State private var updatedNote = false
    @State private var showReason = false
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
                        if startEmphasized {
                            Button { startPeriodTapped() } label: { dropLabel(T("today.start")) }
                                .buttonStyle(PillButtonStyle(kind: .quiet))
                        }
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
                .foregroundStyle(Palette.badgeText)
                .fixedSize()
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Palette.badgeFill, in: Capsule())
                .padding(.bottom, 4)
        }
    }

    // MARK: Zyklus-Bogen und Vorausschau (eine Schreibweise: Spanne)

    private var forecastCard: some View {
        let f = forecast
        let text = ForecastText(f, today: today, showFertile: showFertile, conceive: settings.goal == .conceive)
        return Card(spacing: 0) {
            arcBlock(f)
                .padding(.bottom, 8)
            VStack(spacing: 4) {
                if let lead = text.lead {
                    Text(lead)
                        .font(Typo.body)
                        .foregroundStyle(Palette.mute)
                }
                Text(text.main)
                    .font(Typo.rangeCompact)
                    .foregroundStyle(Palette.ink)
                if let secondary = text.secondary {
                    Text(secondary)
                        .font(Typo.body)
                        .foregroundStyle(Palette.mute)
                }
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            if !text.details.isEmpty {
                VStack(spacing: 4) {
                    ForEach(Array(text.details.enumerated()), id: \.offset) { _, line in
                        Text(line)
                            .font(Typo.body)
                            .foregroundStyle(Palette.ink)
                    }
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.top, 12)
            }
            reasonToggle(f)
                .padding(.top, 6)
        }
    }

    /// Zyklus-Bogen des laufenden Zyklus (eine Datenquelle mit Kalender und Vorausschau: `Forecast`).
    @ViewBuilder private func arcBlock(_ f: Forecast) -> some View {
        if let model = RulerModel.current(spans: spans, forecast: f, showFertile: showFertile) {
            let next = arcNext(model, f)
            let day = f.cycleDay ?? model.marker ?? 1
            CycleArc(days: model.days, periodDays: model.periodDays, today: model.marker, fertile: model.fertile,
                     ovulation: model.ovulation, nextPeriod: next,
                     periodLabel: T("legend.period"),
                     fertileLabel: model.fertile == nil ? nil : T("arc.fertile"),
                     ovulationLabel: model.ovulation == nil ? nil : T("arc.ovulation"),
                     nextLabel: next == nil ? nil : T("arc.next"),
                     centerNumber: "\(day)", centerBottom: T("arc.of", f.cycleLength))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("arc.a11y", day, f.cycleLength))
        }
    }

    /// Erwartete Periode auf dem Bogen: ab dem frühesten möglichen Beginn der Spanne (wie im Kalender).
    private func arcNext(_ model: RulerModel, _ f: Forecast) -> ClosedRange<Int>? {
        guard let next = model.next else { return nil }
        guard let window = f.startWindow else { return next }
        let lo = max(1, CycleMath.days(from: model.start, to: window.lowerBound) + 1)
        let hi = max(next.upperBound, min(model.days, CycleMath.days(from: model.start, to: window.upperBound) + 1))
        return min(lo, next.lowerBound)...hi
    }

    /// Kleine Zeile „Wie berechnet?“: klappt den Satz auf, worauf die Schätzung beruht.
    private func reasonToggle(_ f: Forecast) -> some View {
        VStack(spacing: 4) {
            Button {
                withAnimation(Motion.selectAnimation) { showReason.toggle() }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 14, weight: .regular))
                        .accessibilityHidden(true)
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
                Text(reasonLine(f))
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
                if let text = summary(todayLog) {
                    entryRow(T("tab.today"), text: text, muted: false, chevron: true)
                } else {
                    entryRow(T("today.entries.none"), text: "", muted: true, chevron: true)
                }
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
                if text.isEmpty {
                    Spacer(minLength: 0)
                } else {
                    Text(text)
                        .font(Typo.body)
                        .foregroundStyle(muted ? Palette.mute : Palette.ink)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .multilineTextAlignment(.trailing)
                }
                if chevron { Chevron() }
            }
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(label).font(Typo.body).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if !text.isEmpty {
                        Text(text)
                            .font(Typo.body)
                            .foregroundStyle(muted ? Palette.mute : Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if chevron { Chevron() }
            }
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
            CycleArc(days: settings.usualCycle, periodDays: 0, today: nil, fertile: nil, ovulation: nil, nextPeriod: nil)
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
