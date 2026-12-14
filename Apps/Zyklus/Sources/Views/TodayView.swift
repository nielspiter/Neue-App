import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“ (Entwurf Start-A1): Wochenleiste, Tages-Ring mit Hauptsatz, Knopf „Periode beginnt heute“ bzw.
/// „Periode endet“, Kacheln. Alles geschätzt, nicht zur Verhütung.
struct TodayView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var settings = CycleSettings.load()
    @State private var pickFirst = false
    @State private var endedTick = 0
    @State private var updatedNote = false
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
                VStack(spacing: PremiumMetrics.section) {
                    header
                    WeekStrip(today: today, periodDays: Set(logs.filter(\.isPeriod).map(\.day)),
                              forecastDays: forecastDays)
                    if settings.paused {
                        pausedCard
                    } else if spans.isEmpty {
                        firstPeriodCard
                    } else {
                        hero
                        if updatedNote {
                            Label(T("today.updated"), systemImage: "checkmark.circle")
                                .textRole(.note)
                                .foregroundStyle(Palette.sageText)
                                .transition(.opacity)
                        }
                        mainButton
                    }
                    tiles
                    EstimateNote()
                }
                .padding(.horizontal, PremiumMetrics.outer)
                .padding(.bottom, PremiumMetrics.section)
            }
            .screenBackground()
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear {
            settings = CycleSettings.load()
            Diary.continueOpenPeriod(today: today, usualPeriod: settings.usualPeriod, in: context)
        }
        .sheet(isPresented: $pickFirst) { FirstPeriodPicker(usualPeriod: settings.usualPeriod) }
    }

    private var header: some View {
        VStack(spacing: 2) {
            Text(today.longDay).textRole(.note).foregroundStyle(Color.readableSecondary)
            Text(T("tab.today")).textRole(.title)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, PremiumMetrics.tight)
    }

    private var forecastDays: Set<Date> {
        guard !settings.paused, !spans.isEmpty else { return [] }
        return CycleMath.projected(periods: spans, today: today, usualCycle: settings.usualCycle,
                                   usualPeriod: settings.usualPeriod, cycles: 1).period
    }

    // MARK: Ring und Hauptsatz

    private var hero: some View {
        let f = forecast
        let ovuDay = f.ovulation.map { CycleMath.days(from: spans.last!.start, to: $0) + 1 }
        let fertileRange = (showFertile ? ovuDay : nil).map { max(1, $0 - CycleMath.fertileBefore)...($0 + CycleMath.fertileAfter) }
        return ZStack {
            CycleRing(length: max(f.cycleLength, f.cycleDay ?? 0), today: f.cycleDay, periodDays: spans.last?.length ?? f.periodLength,
                      fertile: fertileRange)
            VStack(spacing: 4) {
                if let day = f.cycleDay { Text(T("today.cycleDay", day)).textRole(.note).foregroundStyle(Color.readableSecondary) }
                Text(headline(f)).textRole(.figure).multilineTextAlignment(.center).minimumScaleFactor(0.7)
                if let sub = subline(f) { Text(sub).textRole(.note).foregroundStyle(Color.readableSecondary).multilineTextAlignment(.center) }
            }
            .frame(width: 170)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func headline(_ f: Forecast) -> String {
        if let p = f.periodDay { return T("today.periodDay", p) }
        if f.lateDays > 0 { return T("today.late", f.lateDays) }
        if showFertile, f.phase == .fertile { return T("today.fertile") }
        if let r = f.nextRange { return T("today.range", r.lowerBound.dayMonth, r.upperBound.dayMonth) }
        guard let days = f.daysUntilNext(from: today) else { return "" }
        switch days {
        case ...0: return T("today.periodToday")
        case 1: return T("today.periodTomorrow")
        default: return T("today.periodIn", days)
        }
    }

    private func subline(_ f: Forecast) -> String? {
        if f.periodDay != nil, let next = f.nextStart { return T("today.nextAfter", next.shortDay) }
        if showFertile, f.phase == .fertile, let o = f.ovulation { return T("today.ovulation", o.shortDay) }
        if let n = f.nextStart, f.nextRange == nil { return T("today.estimatedOn", n.shortDay) }
        return T("today.estimated")
    }

    @ViewBuilder private var mainButton: some View {
        if let last = spans.last, forecast.periodDay != nil {
            if endedTick >= 0, Diary.endedFlag(last.start) {
                // Ende eingetragen: kein Knopf mehr, nur die Bestätigung (ab morgen keine Fortführung).
                Label(T("today.end"), systemImage: "checkmark.circle.fill")
                    .textRole(.bodyStrong)
                    .foregroundStyle(Palette.sageText)
                    .frame(maxWidth: .infinity, minHeight: 50)
            } else {
                Button { Diary.endPeriod(startedOn: last.start); endedTick += 1; Haptics.tap() } label: {
                    Label(T("today.end"), systemImage: "checkmark")
                }
                .buttonStyle(OutlineButtonStyle())
            }
        } else {
            Button {
                Diary.startPeriod(on: today, in: context)
                Haptics.success()
                showUpdated()
                core.notePositiveMoment()
                Achievements.evaluate(periods: Diary.periodSpans(Diary.all(context)), hasEntries: true, badges: badges)
            } label: {
                Label(T("today.start"), systemImage: "drop.fill")
            }
            .buttonStyle(GarnetButtonStyle())
        }
    }

    /// Kurze Rückmeldung „Vorausschau aktualisiert“ nach dem Eintragen (Leitbild: „Predictions updated“).
    private func showUpdated() {
        withAnimation(Motion.selectAnimation) { updatedNote = true }
        Task {
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            withAnimation(Motion.selectAnimation) { updatedNote = false }
        }
    }

    private var firstPeriodCard: some View {
        VStack(spacing: PremiumMetrics.row) {
            CycleRing(length: settings.usualCycle, today: nil, periodDays: 0, fertile: nil, size: 200)
                .overlay { Text(T("today.first.title")).textRole(.bodyStrong).multilineTextAlignment(.center).frame(width: 140) }
            Text(T("today.first.body")).textRole(.body).foregroundStyle(Color.readableSecondary).multilineTextAlignment(.center)
            Button { pickFirst = true } label: { Label(T("today.first.button"), systemImage: "calendar.badge.plus") }
                .buttonStyle(GarnetButtonStyle())
            Button { Diary.startPeriod(on: today, in: context); Haptics.success() } label: { Text(T("today.start")) }
                .buttonStyle(OutlineButtonStyle())
        }
    }

    private var pausedCard: some View {
        Card {
            VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
                Label(T("paused.title"), systemImage: "heart.fill").textRole(.bodyStrong).foregroundStyle(Palette.garnet)
                Text(T("paused.body")).textRole(.body)
                Button(T("paused.resume")) {
                    settings.paused = false
                    settings.save()
                }
                .buttonStyle(OutlineButtonStyle())
                .padding(.top, PremiumMetrics.tight)
            }
        }
    }

    // MARK: Kacheln

    private var tiles: some View {
        let f = forecast
        let todayLog = logs.first { $0.day == today }
        let count = todayLog?.symptoms.count ?? 0
        let plan = ReminderPlan.load()
        let next = plan.dates(for: f, settings: settings)
        let reminderText: String = {
            if let p = next.period { return T("tile.reminder.period", p.shortDay) }
            if plan.pill { return T("tile.reminder.pill", String(format: "%02d:%02d", plan.pillHour, plan.pillMinute)) }
            return T("tile.reminder.none")
        }()
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            Button(action: onAdd) {
                Tile(systemImage: "plus", tint: Palette.garnet, tintSoft: Palette.garnetSoft, title: T("tile.symptoms"),
                     detail: count == 0 ? T("tile.symptoms.none") : T("tile.symptoms.count", count))
            }
            .buttonStyle(.plain)
            Tile(systemImage: "leaf", tint: Palette.sageText, tintSoft: Palette.sageSoft, title: T("tile.phase"),
                 detail: (settings.paused ? nil : f.phase).map { phase in
                     phase == .fertile && !showFertile ? CyclePhase.follicular.detail : phase.detail
                 } ?? T("tile.phase.none"))
            if settings.goal == .conceive, showFertile {
                Tile(systemImage: "thermometer.medium", tint: Palette.sageText, tintSoft: Palette.sageSoft, title: T("tile.conceive"),
                     detail: f.fertile.map { T("tile.conceive.window", $0.lowerBound.dayMonth, $0.upperBound.dayMonth) } ?? T("tile.phase.none"))
            }
            Tile(systemImage: "bell", tint: Palette.plum, tintSoft: Palette.plumSoft, title: T("tile.reminder"), detail: reminderText)
            Tile(systemImage: "lock", tint: Palette.plum, tintSoft: Palette.plumSoft, title: T("tile.private"), detail: T("tile.private.d"))
        }
    }
}

/// Wochenleiste Mo–So der laufenden Woche: heute dunkel, Periode gefüllt, Vorausschau gestrichelt.
struct WeekStrip: View {
    let today: Date
    let periodDays: Set<Date>
    let forecastDays: Set<Date>

    var body: some View {
        let cal = CycleMath.calendar
        let weekday = (cal.component(.weekday, from: today) + 5) % 7 // Montag = 0
        let monday = CycleMath.add(-weekday, to: today)
        HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { i in
                let d = CycleMath.add(i, to: monday)
                VStack(spacing: 4) {
                    Text(d.formatted(.dateTime.weekday(.abbreviated).locale(AppLanguageChoice.locale)))
                        .textRole(.note).foregroundStyle(Color.readableSecondary)
                    Text("\(cal.component(.day, from: d))")
                        .textRole(.bodyStrong)
                        .frame(width: 36, height: 36)
                        .foregroundStyle(d == today ? Color(uiColor: .systemBackground) : periodDays.contains(d) ? .white : .primary)
                        .background {
                            if d == today { Circle().fill(Palette.plum) }
                            else if periodDays.contains(d) { Circle().fill(Palette.garnet) }
                            else if forecastDays.contains(d) { Circle().strokeBorder(Palette.garnet, style: StrokeStyle(lineWidth: 1.5, dash: [3, 2])) }
                        }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityHidden(true)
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
                } footer: { Text(T("first.footer", usualPeriod)).textRole(.note) }
            }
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
