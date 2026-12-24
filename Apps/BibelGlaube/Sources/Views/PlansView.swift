import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Pläne: oben der gewählte laufende Plan (Wechsel über den Titel), gleich darunter die Karte „Heute lesen“ mit einem
/// Hauptknopf, dann die Woche als Reihe von sieben Kreisen; der ganze Plan öffnet sich nach Antippen (Design-Aufgabe D3).
/// Rückstand ohne Druck als eine Zeile mit „Aufholen“ (verschieben oder nachlesen); weitere heute fällige Pläne; neue Pläne nach Länge.
struct PlansView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Query(sort: \PlanEnrollment.startDate) private var enrollments: [PlanEnrollment]
    @State private var length: PlanLength = .week
    @State private var selectedID: String?
    @State private var showCatchUp = false
    /// Nur für Bildschirmfotos: Der Plan aus dem Startargument ist schon geöffnet.
    @State private var planShown = false
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    private var active: [PlanEnrollment] { enrollments.filter { $0.finishedAt == nil && $0.plan != nil } }
    private var finished: [PlanEnrollment] { enrollments.filter { $0.finishedAt != nil } }
    /// Gewählter Plan: die Wahl des Nutzers, sonst der erste heute fällige, sonst der erste laufende.
    private var selected: PlanEnrollment? {
        active.first { $0.planID == selectedID } ?? active.first { $0.progress.isDue(now: nav.today) } ?? active.first
    }
    /// Andere Pläne, die heute dran sind.
    private var otherDue: [PlanEnrollment] {
        active.filter { $0.planID != selected?.planID && $0.progress.isDue(now: nav.today) }
    }

    var body: some View {
        @Bindable var nav = nav
        NavigationStack(path: $nav.plansPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("tab.plans"))
                        .font(AppFont.pageTitle)
                        .foregroundStyle(Palette.ink)
                        .titleSize()
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 6)

                    if active.isEmpty {
                        Text(T("plans.none")).font(AppFont.text(17)).foregroundStyle(Palette.muted).padding(.top, 12)
                    } else {
                        if let e = selected, let plan = e.plan {
                            planSection(e, plan: plan).padding(.top, 14)
                        }
                    }
                    if !otherDue.isEmpty {
                        SectionLabel(T("plans.more")).padding(.top, 14).padding(.bottom, 0)
                        ForEach(otherDue) { e in
                            if let plan = e.plan { dueRow(e, plan: plan) }
                        }
                    }

                    SectionLabel(T("plans.new")).padding(.top, 26).padding(.bottom, 8)
                    AdaptiveStack(spacing: 6) {
                        ForEach(PlanLength.allCases, id: \.self) { l in
                            Chip(title: T(l.titleKey), on: length == l, stretch: true) {
                                Haptics.tick()
                                length = l
                            }
                        }
                    }
                    ForEach(catalog) { plan in catalogRow(plan) }

                    if !finished.isEmpty {
                        SectionLabel(T("plans.finished")).padding(.top, 22).padding(.bottom, 4)
                        ForEach(finished) { e in
                            // Öffnet den fertigen Durchgang: ansehen, letzten Tag zurücknehmen oder noch einmal beginnen.
                            Button { nav.plansPath.append(e.planID) } label: {
                                LineRow(symbol: "checkmark.seal", title: e.plan?.title ?? e.planID,
                                        detail: e.finishedAt?.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(AppLang.locale)))
                            }
                            .buttonStyle(.plain)
                            .hairlineBelow()
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .statusBarCover()
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { id in
                if let plan = PlanCatalog.plan(id) { PlanDetailView(plan: plan) }
            }
        }
        .onAppear {
            // Bildschirmfoto „Ganzer Plan“ (`-seedDemo YES -showPlan bibel365`).
            let d = UserDefaults.standard
            if d.bool(forKey: "seedDemo"), !planShown, let id = d.string(forKey: "showPlan") {
                planShown = true
                nav.plansPath = [id]
            }
        }
    }

    // MARK: Gewählter Plan

    /// Titel des Plans; bei mehreren laufenden Plänen wechselt ein Tipp darauf den Plan.
    @ViewBuilder
    private func planTitle(_ plan: ReadingPlan) -> some View {
        let title = Text(plan.title)
            .font(AppFont.head(22, relativeTo: .title2).weight(.bold))
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.leading)
            .titleSize()
        if active.count > 1 {
            Menu {
                ForEach(active) { e in
                    Button {
                        Haptics.tick()
                        selectedID = e.planID
                    } label: {
                        if e.planID == plan.id {
                            Label(e.plan?.title ?? e.planID, systemImage: "checkmark")
                        } else {
                            Text(e.plan?.title ?? e.planID)
                        }
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    title
                    Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .accessibilityLabel(T("plans.switch", plan.title))
        } else {
            title.frame(minHeight: 44, alignment: .leading)
        }
    }

    private func planSection(_ e: PlanEnrollment, plan: ReadingPlan) -> some View {
        let progress = e.progress
        let current = progress.currentDay
        let left = plan.length - progress.doneCount
        let week = PlanWeek.days(length: plan.length, current: current)
        return VStack(alignment: .leading, spacing: 0) {
            planTitle(plan)
            if let day = current, let planDay = plan.days[safe: day] {
                todayCard(e, plan: plan, day: day, planDay: planDay).padding(.top, 8)
            }
            AdaptiveStack(spacing: 8) {
                Text(week.count > 1 ? T("plans.window", week.lowerBound + 1, week.upperBound, plan.length) : T("plan.dayOf", week.upperBound, plan.length))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button { nav.plansPath.append(plan.id) } label: {
                    HStack(spacing: 4) {
                        Text(T("plans.whole"))
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).accessibilityHidden(true)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.accent)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 14)
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { i in
                    let day = week.lowerBound + i
                    Group {
                        if week.contains(day) {
                            dayCircle(day, plan: plan, done: e.completedDays.contains(day), isCurrent: day == current)
                        } else {
                            Color.clear.frame(width: 40, height: 44)
                        }
                    }
                    if i < 6 { Spacer(minLength: 0) }
                }
            }
            Text(T("plans.doneLeft", progress.doneCount, left))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
                .padding(.top, 8)
            if progress.behind(now: nav.today) > 0 { backlogRow(e, plan: plan) }
        }
    }

    /// Ein Tag der Woche (Kreis, 40 pt): gelesen gefüllt mit Haken, nächster Tag umrandet, sonst ruhig.
    private func dayCircle(_ day: Int, plan: ReadingPlan, done: Bool, isCurrent: Bool) -> some View {
        Button { open(plan, day: day) } label: {
            ZStack {
                Circle().fill(done ? Palette.accent : (isCurrent ? Palette.tint : Palette.card))
                if isCurrent { Circle().strokeBorder(Palette.accent, lineWidth: 2) }
                if done {
                    Image(systemName: "checkmark").font(.system(size: 15, weight: .bold)).foregroundStyle(Palette.onAccent)
                } else {
                    Text("\(day + 1)")
                        .font(.system(size: 15, weight: isCurrent ? .bold : .regular))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(Palette.ink)
                        .padding(.horizontal, 3)
                }
            }
            .frame(width: 40, height: 40)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("plan.day", day + 1))
        .accessibilityValue(done ? T("week.read") : "")
        .accessibilityAddTraits(isCurrent ? .isSelected : [])
    }

    /// Karte für den nächsten Tag: Abschnitt, Umfang und ein Hauptknopf „Tag 5 lesen“.
    private func todayCard(_ e: PlanEnrollment, plan: ReadingPlan, day: Int, planDay: PlanDay) -> some View {
        let due = e.progress.isDue(now: nav.today)
        let verses = planDay.chapters.reduce(0) { $0 + (Bible.text(translation)?.verses($1.book, $1.chapter).count ?? 0) }
        return VStack(alignment: .leading, spacing: 4) {
            SectionLabel(due ? T("plans.due") : T("plans.doneToday"))
            Text("\(T("plan.day", day + 1)) · \(planDay.label)")
                .font(AppFont.head(19, relativeTo: .title3).weight(.semibold))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .titleSize()
            Text(T(verses == 1 ? "topic.verses1" : "topic.verses", verses))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
            Button { open(plan, day: day) } label: {
                Text(T("plan.readDay", day + 1)).frame(maxWidth: .infinity, minHeight: 48)
            }
            .buttonStyle(.ink)
            .padding(.top, 10)
        }
        .paperCard()
    }

    /// Pläne der gewählten Länge.
    private var catalog: [ReadingPlan] { PlanCatalog.all.filter { PlanLength.of(days: $0.length) == length } }

    private func catalogRow(_ plan: ReadingPlan) -> some View {
        Button { nav.plansPath.append(plan.id) } label: {
            HStack(spacing: 12) {
                Image(systemName: plan.topic.symbol).foregroundStyle(Palette.accent).frame(width: 24)
                    .accessibilityHidden(true)
                AdaptiveStack(spacing: 8) {
                    Text(plan.title).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(T("plans.days", plan.length)).font(.subheadline).foregroundStyle(Palette.muted)
                }
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hairlineBelow()
    }

    /// Weiterer heute fälliger Plan: Plan und Tag klein, Abschnitt groß, rechts „Lesen“.
    private func dueRow(_ e: PlanEnrollment, plan: ReadingPlan) -> some View {
        let progress = e.progress
        let day = progress.currentDay ?? 0
        return AdaptiveStack {
            Button { selectedID = e.planID } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(plan.title) · \(T("plans.dayShort", day + 1, plan.length))")
                        .font(.footnote).foregroundStyle(Palette.muted)
                    Text(plan.days[safe: day]?.label ?? "")
                        .font(AppFont.head(19, relativeTo: .title3).weight(.bold))
                        .foregroundStyle(Palette.ink)
                    ThinProgress(value: progress.fraction)
                        .frame(maxWidth: 170)
                        .padding(.top, 6)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button(T("action.read")) { open(plan, day: day) }
                .buttonStyle(.outline)
                .frame(minWidth: 92)
        }
        .padding(.vertical, 10)
        .hairlineBelow()
    }

    /// Rückstand ohne Druck in einer Zeile: „Aufholen“ fragt, ob der Plan nachrückt oder die offenen Tage nachgelesen werden.
    private func backlogRow(_ e: PlanEnrollment, plan: ReadingPlan) -> some View {
        let progress = e.progress
        let openDays = progress.behind(now: nav.today)
        return AdaptiveStack(spacing: 8) {
            Text(T(openDays == 1 ? "plans.behind1" : "plans.behind", openDays))
                .font(.subheadline)
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button { showCatchUp = true } label: {
                Text(T("plans.catchUp"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.accent)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .frame(minHeight: 44)
        .confirmationDialog(T("plans.catchUp"), isPresented: $showCatchUp, titleVisibility: .visible) {
            Button(T("plans.shift")) {
                e.catchUp(now: nav.today)
                try? context.save()
                Haptics.tap()
            }
            Button(T("plans.readMissed")) { open(plan, day: progress.currentDay ?? 0) }
        } message: {
            Text(T(openDays == 1 ? "plans.backlog1" : "plans.backlog", openDays))
        }
    }

    private func open(_ plan: ReadingPlan, day: Int) {
        guard let first = plan.days[safe: day]?.chapters.first else { return }
        nav.open(first, plan: .init(planID: plan.id, day: day))
    }
}

/// Plan-Seite: Beschreibung, Tage mit Haken, starten oder heute lesen.
struct PlanDetailView: View {
    let plan: ReadingPlan
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query private var enrollments: [PlanEnrollment]
    @State private var confirmStop = false
    @State private var showPlus = false

    /// Der laufende Durchgang, sonst der zuletzt beendete.
    private var enrollment: PlanEnrollment? { PlanEnrollment.shown(plan.id, in: enrollments) }
    private var isRunning: Bool { enrollment.map { $0.finishedAt == nil } ?? false }
    private var activeCount: Int { enrollments.filter { $0.finishedAt == nil }.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label(T(plan.topic.titleKey), systemImage: plan.topic.symbol).font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                Text(plan.title).font(AppFont.pageTitle).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .titleSize()
                Text(plan.detail).font(AppFont.text(17)).foregroundStyle(Palette.muted)
                Text(T("plans.days", plan.length)).font(.footnote).foregroundStyle(Palette.muted)

                if let e = enrollment {
                    let day = e.progress.currentDay
                    BookShelf(read: e.readChapters, current: plan.days[safe: day ?? plan.length - 1]?.chapters.first?.book)
                    if let done = e.finishedAt {
                        Text(T("plan.finishedOn", done.formatted(Date.FormatStyle(date: .long, time: .omitted).locale(AppLang.locale))))
                            .font(.subheadline)
                            .foregroundStyle(Palette.muted)
                        Button(action: start) {
                            Text(T("plan.again")).frame(maxWidth: .infinity, minHeight: 48)
                        }
                        .buttonStyle(.ink)
                    } else if let day {
                        Button { open(day) } label: {
                            Text(T("plan.readDay", day + 1)).frame(maxWidth: .infinity, minHeight: 48)
                        }
                        .buttonStyle(.ink)
                    }
                } else {
                    Button(action: start) {
                        Text(T("plan.start")).frame(maxWidth: .infinity, minHeight: 48)
                    }
                    .buttonStyle(.ink)
                    Text(T("plan.private")).font(.footnote).foregroundStyle(Palette.muted)
                }

                SectionLabel(T("plan.days")).padding(.top, 8)
                LazyVStack(spacing: 0) {
                    ForEach(plan.days, id: \.index) { day in dayRow(day) }
                }
                if isRunning {
                    Button(T("plan.stop"), role: .destructive) { confirmStop = true }
                        .font(.footnote)
                        .padding(.top, 12)
                }
            }
            .padding(20)
            .padding(.bottom, 4)
        }
        .paperBackground()
        .navigationBarTitleDisplayMode(.inline)
        .plusPage($showPlus)
        .confirmationDialog(T("plan.stop.confirm"), isPresented: $confirmStop, titleVisibility: .visible) {
            Button(T("plan.stop"), role: .destructive) {
                if let e = enrollment, e.finishedAt == nil { context.delete(e) }
                try? context.save()
            }
        }
    }

    /// Eine Zeile je Tag: Kreis hakt den Tag ab oder öffnet ihn wieder, der Text führt zum Lesen.
    private func dayRow(_ day: PlanDay) -> some View {
        let done = enrollment?.completedDays.contains(day.index) ?? false
        return HStack(spacing: 4) {
            Button { toggle(day, done: done) } label: {
                CheckCircle(done: done, size: 22).frame(width: 44, height: 46).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(enrollment == nil)
            .accessibilityLabel(T(done ? "plan.reopenDay" : "plan.tickDay", day.index + 1))
            Button { open(day.index) } label: {
                AdaptiveStack {
                    Text(T("plan.day", day.index + 1)).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.ink)
                        .frame(minWidth: 70, alignment: .leading)
                    Text(day.label).font(AppFont.text(15)).foregroundStyle(Palette.muted).multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(minHeight: 46)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(enrollment == nil)
        }
        .padding(.leading, -11)
        .hairlineBelow()
    }

    private func toggle(_ day: PlanDay, done: Bool) {
        guard let e = enrollment else { return }
        Haptics.tick()
        if done {
            e.reopen(day: day.index)
            ReadingLog.unread(day.chapters, in: context)
        } else {
            e.complete(day: day.index)
            ReadingLog.read(day.chapters, in: context)
            Achievements.evaluate(context: context, badges: badges)
        }
        try? context.save()
    }

    private func start() {
        if !core.purchases.hasAccess && activeCount >= FreeLimits.activePlans {
            showPlus = true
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

/// „Tag geschafft“: große Schlagzeile, das Bücherregal groß, „5 von 7 Tagen gelesen · Noch 2 Tage“, ein Vers zum
/// Mitnehmen in Literata, die Serie nur klein, Ausblick auf morgen. „Fertig“ ist der Hauptknopf; eine Notiz ist freiwillig.
struct DayDoneView: View {
    let planID: String
    let day: Int
    let onClose: () -> Void
    @Query private var enrollments: [PlanEnrollment]
    @Query private var readingDays: [ReadingDay]
    @Query private var readChapters: [ReadChapter]
    @AppStorage(Prefs.reminderBlockedKey) private var reminderBlocked = false
    @AppStorage(Prefs.reminderOnKey) private var reminderOn = false
    @AppStorage(Prefs.reminderHourKey) private var reminderHour = 7
    @AppStorage(Prefs.reminderMinuteKey) private var reminderMinute = 0
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @Query private var marks: [VerseMark]
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @State private var thought = ""
    @State private var showThought = false
    @FocusState private var thoughtFocused: Bool
    @State private var showPlus = false

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    private var plan: ReadingPlan? { PlanCatalog.plan(planID) }
    /// Der jüngste Durchgang dieses Plans (ein fertiger Plan hat `finishedAt`, zählt hier aber mit).
    private var enrollment: PlanEnrollment? { enrollments.filter { $0.planID == planID }.max { $0.startDate < $1.startDate } }

    private var reminderDate: Binding<Date> {
        Binding {
            Calendar.current.date(bySettingHour: reminderHour, minute: reminderMinute, second: 0, of: .now) ?? .now
        } set: { new in
            let c = Calendar.current.dateComponents([.hour, .minute], from: new)
            reminderHour = c.hour ?? 7
            reminderMinute = c.minute ?? 0
            Task { await ReminderPlanner.refresh() }
        }
    }

    /// Vers zum Mitnehmen: erster Vers des ersten heute gelesenen Kapitels.
    private var takeaway: VerseRef? {
        guard let ch = plan?.days[safe: day]?.chapters.first else { return nil }
        return VerseRef(book: ch.book, chapter: ch.chapter, verse: 1)
    }

    var body: some View {
        let progress = enrollment?.progress
        let length = plan?.length ?? 1
        let doneCount = progress?.doneCount ?? (day + 1)
        let left = max(0, length - doneCount)
        let streak = ReadingStats.streak(readingDays)
        let hasThought = !thought.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(progress?.isFinished == true ? T("done.planHeadline") : T("done.headline", day + 1))
                        .font(AppFont.head(38, relativeTo: .largeTitle).weight(.bold))
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .titleSize()
                        .padding(.top, 28)
                        .accessibilityAddTraits(.isHeader)
                    if let label = plan?.days[safe: day]?.label {
                        Text(T("done.isRead", label))
                            .font(AppFont.text(17))
                            .foregroundStyle(Palette.muted)
                            .padding(.top, 6)
                    }

                    BookShelf(read: ReadingLog.allRead(chapters: readChapters, enrollments: enrollments),
                              current: plan?.days[safe: day]?.chapters.last?.book, height: 150)
                        .padding(.top, 22)
                    AdaptiveStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(T("done.ofDays", doneCount, length))
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Palette.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if left > 0 {
                            Text(T(left == 1 ? "done.left1" : "done.left", left)).font(.subheadline).foregroundStyle(Palette.muted)
                        }
                    }
                    .padding(.top, 10)
                    .accessibilityElement(children: .combine)

                    // Vers zum Mitnehmen (Literata).
                    if let ref = takeaway, let text = Bible.text(translation)?.text(ref) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(Bible.quoted(AppRecipe.keepLastWordsTogether(Bible.quote(text))))
                                .font(AppFont.scripture(20, relativeTo: .title3))
                                .lineSpacing(4)
                                .foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            HStack(spacing: 8) {
                                Text("\(ref.label) · \(translation.title)")
                                    .font(.subheadline)
                                    .foregroundStyle(Palette.muted)
                                Spacer(minLength: 0)
                                if !showThought {
                                    // Gratis-Grenze gleich sagen, nicht erst nach dem Tippen beim Schließen.
                                    Button { if noteLimitReached { showPlus = true } else { withAnimation { showThought = true } } } label: {
                                        Image(systemName: "square.and.pencil")
                                            .font(.body.weight(.semibold))
                                            .foregroundStyle(Palette.accent)
                                            .frame(width: 44, height: 44)
                                            .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel(T("done.addThought"))
                                }
                            }
                        }
                        .padding(.leading, 18)
                        .padding(.trailing, 8)
                        .padding(.top, 16)
                        .padding(.bottom, showThought ? 16 : 6)
                        .paperCard(padding: 0)
                        .padding(.top, 18)
                    }

                    // Serie klein.
                    if streak > 0 {
                        Text(streakLine(streak))
                            .font(.subheadline)
                            .foregroundStyle(Palette.muted)
                            .padding(.top, 14)
                    }

                    // Für morgen.
                    if let next = progress?.currentDay, let nextDay = plan?.days[safe: next] {
                        AdaptiveStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(T("done.forTomorrow")).font(.subheadline).foregroundStyle(Palette.muted)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(nextDay.label)
                                .font(AppFont.head(20, relativeTo: .title3).weight(.semibold))
                                .foregroundStyle(Palette.ink)
                        }
                        .padding(.top, 14)
                        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
                        .padding(.top, 14)
                        .accessibilityElement(children: .combine)
                    }
                    reminderRow.padding(.top, 6)

                    // Notiz freiwillig: erst auf Wunsch einblenden.
                    if showThought {
                        Text(T("done.keep"))
                            .font(AppFont.head(17, relativeTo: .body).weight(.semibold))
                            .foregroundStyle(Palette.ink)
                            .padding(.top, 18)
                        TextField(T("done.keepHint"), text: $thought, axis: .vertical)
                            .font(AppFont.text(17))
                            .lineLimit(3...8)
                            .focused($thoughtFocused)
                            .onAppear { thoughtFocused = true }
                            .padding(12)
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Palette.line, lineWidth: 1))
                            .padding(.top, 8)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            Button(action: finish) {
                HStack {
                    Text(hasThought ? T("done.saveClose") : T("common.done"))
                    Spacer(minLength: 8)
                    Image(systemName: "arrow.right").accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity, minHeight: 52)
            }
            .buttonStyle(.ink)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .statusBarCover()
        .paperBackground()
        .plusPage($showPlus)
    }

    /// „5 Tage in Folge · seit dem 10. Dezember“ (seit-Datum nur ab 2 Tagen).
    private func streakLine(_ streak: Int) -> String {
        let base = T(streak == 1 ? "streak.days1" : "streak.days", streak)
        guard streak > 1,
              let since = Calendar.current.date(byAdding: .day, value: -(streak - 1), to: Calendar.current.startOfDay(for: CoreClock.now))
        else { return base }
        return "\(base) · \(T("done.since", since.formatted(.dateTime.day().month(.wide).locale(AppLang.locale))))"
    }

    /// Gratis-Grenze der Notizen erreicht; eine schon vorhandene Notiz an diesem Vers darf weiter ergänzt werden.
    private var noteLimitReached: Bool {
        guard !core.purchases.hasAccess, let ref = takeaway else { return false }
        if marks.contains(where: { $0.ref == ref && $0.hasNote }) { return false }
        return marks.filter(\.hasNote).count >= FreeLimits.notes
    }

    /// Speichert den Gedanken als Notiz am Vers zum Mitnehmen (Gratis-Grenze wie im Leser) und schließt.
    private func finish() {
        let note = thought.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !note.isEmpty, let ref = takeaway else { onClose(); return }
        if noteLimitReached {
            showPlus = true
            return
        }
        let existing = marks.first { $0.ref == ref }
        let m = existing ?? { let n = VerseMark(ref: ref); context.insert(n); return n }()
        m.note = m.hasNote ? m.note + "\n" + note : note
        m.updated = .now
        try? context.save()
        onClose()
    }

    private var reminderRow: some View {
        HStack(spacing: 12) {
            Image(systemName: reminderOn ? "bell" : "bell.slash")
                .foregroundStyle(Palette.accent)
                .frame(width: 26)
                .accessibilityHidden(true)
            if reminderOn {
                DatePicker(T("settings.reminder"), selection: reminderDate, displayedComponents: .hourAndMinute)
                    .font(AppFont.text(17))
                    .foregroundStyle(Palette.ink)
            } else if reminderBlocked {
                ReminderBlockedNote()
            } else {
                AdaptiveStack(spacing: 8) {
                    Text(T("done.noReminder")).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button(T("done.reminderOn")) {
                        ReminderPlanner.set(true)
                        Task { await ReminderPlanner.refresh() }
                    }
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Palette.accent)
                    .frame(minHeight: 44)
                }
            }
        }
        .frame(minHeight: 48)
    }
}

/// Mitteilungen sind in iOS verboten: sagt es offen und führt in die iPhone-Einstellungen.
struct ReminderBlockedNote: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("reminder.blocked"))
                .font(.subheadline)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("reminder.openSettings")) {
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
            }
            .font(.subheadline.weight(.bold))
            .foregroundStyle(Palette.accent)
            .frame(minHeight: 44)
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Seite nach dem Fragebogen: vorgeschlagener erster Plan, das Regal zeigt schon sein erstes Buch.
struct FirstPlanView: View {
    let plan: ReadingPlan
    let onContinue: () -> Void
    @Environment(\.modelContext) private var context
    @Query private var enrollments: [PlanEnrollment]
    /// Gerade begonnen: Die Seite bleibt bis zum Wechsel, wie sie war.
    @State private var started = false

    /// „Einführung noch einmal“ bei laufendem Plan: Die Seite zeigt diesen Plan und beginnt keinen zweiten.
    private var running: PlanEnrollment? {
        started ? nil : enrollments.first { $0.finishedAt == nil && $0.plan != nil }
    }

    var body: some View {
        let current = running
        let shown = current?.plan ?? plan
        let from = current?.progress.currentDay ?? 0
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SectionLabel(T(current == nil ? "first.label" : "first.running")).padding(.top, 40)
                Text(shown.title).font(AppFont.head(34, relativeTo: .largeTitle).weight(.bold)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .titleSize()
                Text(shown.detail).font(AppFont.text(17)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                BookShelf(read: current?.readChapters ?? [], current: shown.days[safe: from]?.chapters.first?.book, height: 96)
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(shown.days.dropFirst(from).prefix(3), id: \.index) { day in
                        AdaptiveStack {
                            Text(T("plan.day", day.index + 1)).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent)
                                .frame(minWidth: 70, alignment: .leading)
                            Text(day.label).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    Text(T("plans.days", shown.length)).font(.footnote).foregroundStyle(Palette.muted)
                }
                .paperCard()
                Text(T("first.privacy")).font(.footnote).foregroundStyle(Palette.muted)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .statusBarCover()
        .bottomAction {
            VStack(spacing: 4) {
                Button {
                    if current == nil {
                        started = true
                        context.insert(PlanEnrollment(planID: plan.id))
                        try? context.save()
                    }
                    Task { await ReminderPlanner.refresh() }
                    onContinue()
                } label: {
                    Text(T(current == nil ? "first.start" : "first.keep")).frame(maxWidth: .infinity, minHeight: 52)
                }
                .buttonStyle(.ink)
                if current == nil {
                    Button(T("first.skip"), action: onContinue)
                        .font(.subheadline)
                        .foregroundStyle(Palette.muted)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
            }
        }
        .paperBackground()
    }
}
