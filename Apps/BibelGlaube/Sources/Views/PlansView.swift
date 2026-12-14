import SwiftUI
import SwiftData
import PhotoCore

/// Pläne (Entwurf Plaene-B1): meine Pläne mit schlanken Balken und „Aufholen“, darunter Themen als Liste.
struct PlansView: View {
    @Environment(AppNav.self) private var nav
    @Query(sort: \PlanEnrollment.startDate) private var enrollments: [PlanEnrollment]
    @State private var path: [String] = []

    private var active: [PlanEnrollment] { enrollments.filter { $0.finishedAt == nil && $0.plan != nil } }
    private var finished: [PlanEnrollment] { enrollments.filter { $0.finishedAt != nil } }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(T("tab.plans")).textRole(.title).foregroundStyle(Palette.ink).padding(.top, 8)
                    SectionLabel(T("plans.mine"))
                    if active.isEmpty {
                        Text(T("plans.none")).textRole(.body).foregroundStyle(Palette.muted).paperCard()
                    }
                    ForEach(active) { e in
                        if let plan = e.plan {
                            Button { path.append(plan.id) } label: { MyPlanCard(enrollment: e, plan: plan) }
                                .buttonStyle(.plain)
                        }
                    }
                    SectionLabel(T("plans.discover")).padding(.top, 8)
                    VStack(spacing: 0) {
                        ForEach(ReadingPlan.Topic.allCases, id: \.self) { topic in
                            let plans = PlanCatalog.all.filter { $0.topic == topic }
                            ForEach(plans) { plan in
                                Button { path.append(plan.id) } label: {
                                    LineRow(symbol: topic.symbol, title: plan.title, detail: T(topic.titleKey),
                                            value: T("plans.days", plan.length))
                                }
                                .buttonStyle(.plain)
                                Divider().overlay(Palette.line)
                            }
                        }
                    }
                    if !finished.isEmpty {
                        SectionLabel(T("plans.finished")).padding(.top, 8)
                        ForEach(finished) { e in
                            LineRow(symbol: "checkmark.seal", title: e.plan?.title ?? e.planID,
                                    detail: e.finishedAt?.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(AppLanguage.locale)), chevron: false)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { id in
                if let plan = PlanCatalog.plan(id) { PlanDetailView(plan: plan) }
            }
        }
    }
}

/// Karte eines laufenden Plans mit Balken und Rückstand.
struct MyPlanCard: View {
    let enrollment: PlanEnrollment
    let plan: ReadingPlan

    var body: some View {
        let progress = enrollment.progress
        let behind = progress.behind()
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(plan.title).font(.system(.title3, design: .serif)).foregroundStyle(Palette.ink)
                Spacer()
                Text(T("plan.ofDays", progress.doneCount, plan.length)).font(.footnote).foregroundStyle(Palette.muted)
            }
            ThinProgress(value: progress.fraction)
            if behind > 0 {
                HStack {
                    Text(T("plan.behind", behind)).font(.footnote.weight(.semibold)).foregroundStyle(Palette.gold)
                    Spacer()
                    Button(T("plan.catchUp")) {
                        enrollment.startDate = progress.caughtUpStart()
                        Haptics.tap()
                    }
                    .font(.footnote.weight(.semibold))
                    .underline()
                    .foregroundStyle(Palette.accent)
                    .frame(minHeight: 44)
                }
            }
        }
        .paperCard()
        .accessibilityElement(children: .combine)
    }
}

/// Plan-Seite: Beschreibung, Tage mit Haken, starten oder heute lesen.
struct PlanDetailView: View {
    let plan: ReadingPlan
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query private var enrollments: [PlanEnrollment]
    @State private var confirmStop = false

    private var enrollment: PlanEnrollment? { enrollments.first { $0.planID == plan.id && $0.finishedAt == nil } }
    private var activeCount: Int { enrollments.filter { $0.finishedAt == nil }.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label(T(plan.topic.titleKey), systemImage: plan.topic.symbol).font(.footnote.weight(.semibold)).foregroundStyle(Palette.gold)
                Text(plan.title).textRole(.title).foregroundStyle(Palette.ink)
                Text(plan.detail).textRole(.body).foregroundStyle(Palette.muted)
                Text(T("plans.days", plan.length)).font(.footnote).foregroundStyle(Palette.muted)

                if let e = enrollment {
                    let progress = e.progress
                    ThinProgress(value: progress.fraction)
                    if let day = progress.currentDay {
                        Button(T("plan.readDay", day + 1)) { open(day) }.buttonStyle(.ink)
                    }
                } else {
                    Button(T("plan.start")) { start() }.buttonStyle(.ink)
                    Text(T("plan.private")).textRole(.note).foregroundStyle(Palette.muted)
                }

                SectionLabel(T("plan.days")).padding(.top, 8)
                VStack(spacing: 0) {
                    ForEach(plan.days, id: \.index) { day in
                        let done = enrollment?.completedDays.contains(day.index) ?? false
                        Button { open(day.index) } label: {
                            HStack(spacing: 12) {
                                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(done ? Palette.accent : Palette.line)
                                    .font(.title3)
                                Text(T("plan.day", day.index + 1)).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.ink)
                                    .frame(width: 70, alignment: .leading)
                                Text(day.label).font(.subheadline).foregroundStyle(Palette.muted)
                                Spacer()
                            }
                            .frame(minHeight: 46)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(enrollment == nil)
                        Divider().overlay(Palette.line)
                    }
                }
                if enrollment != nil {
                    Button(T("plan.stop"), role: .destructive) { confirmStop = true }
                        .font(.footnote)
                        .padding(.top, 12)
                }
            }
            .padding(20)
        }
        .paperBackground()
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(T("plan.stop.confirm"), isPresented: $confirmStop, titleVisibility: .visible) {
            Button(T("plan.stop"), role: .destructive) {
                if let e = enrollment { context.delete(e) }
                try? context.save()
            }
        }
    }

    private func start() {
        if !core.purchases.hasAccess && activeCount >= FreeLimits.activePlans {
            core.isPaywallPresented = true
            return
        }
        context.insert(PlanEnrollment(planID: plan.id))
        try? context.save()
        Haptics.success()
    }

    private func open(_ day: Int) {
        guard let first = plan.days[day].chapters.first else { return }
        nav.open(first, plan: .init(planID: plan.id, day: day))
    }
}

/// „Tag geschafft“ (Entwurf Geschafft-A1): Ring mit Haken, freundlicher Satz, Wochenstreifen, Vorschau auf morgen.
struct DayDoneView: View {
    let planID: String
    let day: Int
    let onClose: () -> Void
    @Query private var enrollments: [PlanEnrollment]
    @Query private var readingDays: [ReadingDay]
    @AppStorage(Prefs.reminderOnKey) private var reminderOn = false
    @AppStorage(Prefs.reminderHourKey) private var reminderHour = 7
    @AppStorage(Prefs.reminderMinuteKey) private var reminderMinute = 0

    private var plan: ReadingPlan? { PlanCatalog.plan(planID) }
    private var enrollment: PlanEnrollment? { enrollments.first { $0.planID == planID } }

    var body: some View {
        let progress = enrollment?.progress
        let length = plan?.length ?? 1
        let done = progress?.doneCount ?? day + 1
        VStack(spacing: 18) {
            HStack {
                Button(action: onClose) { Image(systemName: "xmark").frame(width: 44, height: 44) }
                    .accessibilityLabel(T("common.close"))
                Spacer()
                Text(plan?.title ?? "").font(.subheadline).foregroundStyle(Palette.muted)
                Spacer()
                Color.clear.frame(width: 44, height: 44)
            }
            .foregroundStyle(Palette.ink)
            ZStack {
                Circle().stroke(Palette.track, lineWidth: 12)
                Circle().trim(from: 0, to: Double(done) / Double(max(1, length)))
                    .stroke(Palette.accent, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 4) {
                    Image(systemName: "checkmark").font(.system(size: 36, weight: .semibold)).foregroundStyle(Palette.accent)
                    Text(T("plan.ofDays", done, length)).font(.headline).foregroundStyle(Palette.ink)
                }
            }
            .frame(width: 150, height: 150)
            .padding(.top, 8)
            .accessibilityElement(children: .combine)
            Text(progress?.isFinished == true ? T("done.planTitle") : T("done.title", day + 1))
                .font(.system(.title, design: .serif)).foregroundStyle(Palette.ink).multilineTextAlignment(.center)
            Text(T("done.sub", plan?.days[safe: day]?.label ?? "")).textRole(.body).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center)

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(T("done.week")).font(.headline).foregroundStyle(Palette.ink)
                    Spacer()
                    StreakBadge(days: ReadingStats.streak(readingDays))
                }
                WeekStrip(readDays: ReadingStats.daySet(readingDays))
            }
            .paperCard()

            if let next = progress?.currentDay, let p = plan {
                HStack(spacing: 12) {
                    Image(systemName: "book").foregroundStyle(Palette.accent)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("done.tomorrow", p.days[next].label)).font(.headline).foregroundStyle(Palette.ink)
                        Text(reminderOn ? T("done.reminder", String(format: "%d:%02d", reminderHour, reminderMinute)) : T("done.noReminder"))
                            .font(.footnote).foregroundStyle(Palette.muted)
                    }
                    Spacer()
                    Image(systemName: reminderOn ? "bell" : "bell.slash").foregroundStyle(Palette.muted)
                }
                .paperCard()
            }
            Spacer()
            Button(T("common.done"), action: onClose).buttonStyle(.ink).frame(maxWidth: .infinity)
        }
        .padding(20)
        .paperBackground()
    }
}

extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}

/// Seite nach dem Fragebogen: vorgeschlagener erster Plan.
struct FirstPlanView: View {
    let plan: ReadingPlan
    let onContinue: () -> Void
    @Environment(\.modelContext) private var context
    @Query private var enrollments: [PlanEnrollment]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Spacer()
            SectionLabel(T("first.label"))
            Text(plan.title).font(.system(.largeTitle, design: .serif)).foregroundStyle(Palette.ink)
            Text(plan.detail).textRole(.body).foregroundStyle(Palette.muted)
            VStack(alignment: .leading, spacing: 10) {
                ForEach(plan.days.prefix(3), id: \.index) { day in
                    HStack(spacing: 12) {
                        Text(T("plan.day", day.index + 1)).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.gold)
                            .frame(width: 70, alignment: .leading)
                        Text(day.label).textRole(.body).foregroundStyle(Palette.ink)
                    }
                }
                Text(T("plans.days", plan.length)).font(.footnote).foregroundStyle(Palette.muted)
            }
            .paperCard()
            Text(T("first.privacy")).textRole(.note).foregroundStyle(Palette.muted)
            Spacer()
            Button {
                if enrollments.isEmpty { context.insert(PlanEnrollment(planID: plan.id)) }
                try? context.save()
                Task { await ReminderPlanner.refresh() }
                onContinue()
            } label: {
                Text(T("first.start")).frame(maxWidth: .infinity)
            }
            .buttonStyle(.ink)
            Button(T("first.skip"), action: onContinue)
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .padding(24)
        .paperBackground()
    }
}
