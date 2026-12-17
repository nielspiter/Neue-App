import SwiftUI
import SwiftData
import PhotoCore

/// Pläne (Design-Abstimmung v2, Sieger „Kalender je Plan“, vorläufig nach Claude-Urteil): oben die laufenden Pläne als
/// Auswahl, darunter für den gewählten Plan ein Tagesraster (gelesen gefüllt, nächster Tag umrandet, offene ruhig),
/// eine Karte „Heute lesen“ mit einem Hauptknopf und der ehrliche Satz, dass ausgelassene Tage einfach offen bleiben.
/// Rückstand ohne Druck mit zwei Wegen (verschieben oder nachlesen); weitere heute fällige Pläne; neue Pläne nach Länge.
struct PlansView: View {
    @Environment(AppNav.self) private var nav
    @Query(sort: \PlanEnrollment.startDate) private var enrollments: [PlanEnrollment]
    @State private var path: [String] = []
    @State private var length: PlanLength = .week
    @State private var selectedID: String?
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    private var active: [PlanEnrollment] { enrollments.filter { $0.finishedAt == nil && $0.plan != nil } }
    private var finished: [PlanEnrollment] { enrollments.filter { $0.finishedAt != nil } }
    /// Gewählter Plan: die Wahl des Nutzers, sonst der erste heute fällige, sonst der erste laufende.
    private var selected: PlanEnrollment? {
        active.first { $0.planID == selectedID } ?? active.first { $0.progress.isDue() } ?? active.first
    }
    /// Andere Pläne, die heute dran sind.
    private var otherDue: [PlanEnrollment] {
        active.filter { $0.planID != selected?.planID && $0.progress.isDue() }
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("tab.plans"))
                        .font(AppFont.pageTitle)
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 6)

                    if active.isEmpty {
                        Text(T("plans.none")).font(AppFont.text(17)).foregroundStyle(Palette.muted).padding(.top, 12)
                    } else {
                        if active.count > 1 { planChips.padding(.top, 14) }
                        if let e = selected, let plan = e.plan {
                            calendarSection(e, plan: plan).padding(.top, 16)
                        }
                    }
                    if !otherDue.isEmpty {
                        SectionLabel(T("plans.due")).padding(.top, 24).padding(.bottom, 4)
                        ForEach(otherDue) { e in
                            if let plan = e.plan { dueRow(e, plan: plan) }
                        }
                    }

                    SectionLabel(T("plans.new")).padding(.top, 26).padding(.bottom, 8)
                    HStack(spacing: 6) {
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
                            LineRow(symbol: "checkmark.seal", title: e.plan?.title ?? e.planID,
                                    detail: e.finishedAt?.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(AppLang.locale)), chevron: false)
                                .hairlineBelow()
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

    // MARK: Plan-Auswahl oben

    private var planChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(active) { e in
                    let on = e.planID == selected?.planID
                    Button {
                        Haptics.tick()
                        selectedID = e.planID
                    } label: {
                        Text(e.plan?.title ?? e.planID)
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                            .foregroundStyle(on ? Palette.onAccent : Palette.ink)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 40)
                            .background(on ? Palette.accent : Color.clear, in: Capsule())
                            .overlay(Capsule().stroke(on ? Color.clear : Palette.line, lineWidth: 1))
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
        }
    }

    // MARK: Kalender je Plan

    private func calendarSection(_ e: PlanEnrollment, plan: ReadingPlan) -> some View {
        let progress = e.progress
        let current = progress.currentDay
        let scheduled = progress.scheduledDay()
        let window = PlanCalendar.window(length: plan.length, current: current)
        let left = plan.length - progress.doneCount
        let columns = Array(repeating: GridItem(.flexible(minimum: 40), spacing: 8), count: 6)
        return VStack(alignment: .leading, spacing: 0) {
            Button { path.append(plan.id) } label: {
                HStack(alignment: .firstTextBaseline) {
                    Text(plan.title)
                        .font(AppFont.head(26, relativeTo: .title).weight(.bold))
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                        .accessibilityHidden(true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Text(current.map { T("plans.calendarSub", progress.doneCount, $0 + 1, left) } ?? T("done.planTitle"))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
                .padding(.top, 4)
            if window.count < plan.length {
                Text(T("plans.window", window.lowerBound + 1, window.upperBound, plan.length))
                    .font(.footnote)
                    .foregroundStyle(Palette.muted)
                    .padding(.top, 10)
            }
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(Array(window), id: \.self) { day in
                    dayCell(day, plan: plan, done: e.completedDays.contains(day), isCurrent: day == current,
                            missed: day < scheduled && !e.completedDays.contains(day))
                }
            }
            .padding(.top, 14)

            if let day = current, let planDay = plan.days[safe: day] {
                todayCard(e, plan: plan, day: day, planDay: planDay).padding(.top, 16)
            }
            if progress.behind() > 0 {
                backlogCard(e, plan: plan).padding(.top, 12)
            }
            Text(T("plans.calm"))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
        }
    }

    /// Ein Tag im Raster: gelesen = Indigo gefüllt, nächster Tag = Indigo umrandet, offen = hellgrau mit dunkler Zahl.
    private func dayCell(_ day: Int, plan: ReadingPlan, done: Bool, isCurrent: Bool, missed: Bool) -> some View {
        Button { open(plan, day: day) } label: {
            Text("\(day + 1)")
                .font(.body.weight(done || isCurrent ? .semibold : .regular))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(done ? Palette.onAccent : Palette.ink)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(done ? Palette.accent : (missed ? Palette.tint : Palette.card),
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(isCurrent ? Palette.accent : Color.clear, lineWidth: 2))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("plan.day", day + 1))
        .accessibilityValue(done ? T("week.read") : "")
        .accessibilityAddTraits(done ? .isSelected : [])
    }

    /// Karte für den nächsten Tag: Abschnitt, Umfang und ein Hauptknopf „Tag 5 lesen“.
    private func todayCard(_ e: PlanEnrollment, plan: ReadingPlan, day: Int, planDay: PlanDay) -> some View {
        let due = e.progress.isDue()
        let verses = planDay.chapters.reduce(0) { $0 + (Bible.text(translation)?.verses($1.book, $1.chapter).count ?? 0) }
        return VStack(alignment: .leading, spacing: 4) {
            SectionLabel(due ? T("plans.due") : T("plans.doneToday"))
            Text("\(T("plan.day", day + 1)) · \(planDay.label)")
                .font(AppFont.head(19, relativeTo: .title3).weight(.semibold))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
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
        Button { path.append(plan.id) } label: {
            HStack(spacing: 12) {
                Image(systemName: plan.topic.symbol).foregroundStyle(Palette.accent).frame(width: 24)
                    .accessibilityHidden(true)
                Text(plan.title).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                Spacer(minLength: 8)
                Text(T("plans.days", plan.length)).font(.subheadline).foregroundStyle(Palette.muted)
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
        return HStack(spacing: 12) {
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
                .buttonStyle(.ink)
                .frame(minWidth: 92)
        }
        .padding(.vertical, 12)
        .hairlineBelow()
    }

    /// Rückstand ohne Druck: verschieben (Startdatum rückt nach) oder die offenen Tage nachlesen.
    private func backlogCard(_ e: PlanEnrollment, plan: ReadingPlan) -> some View {
        let progress = e.progress
        let openDays = progress.behind()
        return VStack(alignment: .leading, spacing: 4) {
            Text(T(openDays == 1 ? "plans.open1" : "plans.open", plan.title, openDays)).font(.body.weight(.bold)).foregroundStyle(Palette.ink)
            Text(T(openDays == 1 ? "plans.backlog1" : "plans.backlog", openDays)).font(.subheadline).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 6)
            HStack(spacing: 8) {
                Button(T("plans.shift")) {
                    e.startDate = progress.caughtUpStart()
                    Haptics.tap()
                }
                .buttonStyle(.line)
                Button(T("plans.readMissed")) { open(plan, day: progress.currentDay ?? 0) }
                    .buttonStyle(.line)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Palette.line, lineWidth: 1))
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
    @Query private var enrollments: [PlanEnrollment]
    @State private var confirmStop = false

    private var enrollment: PlanEnrollment? { enrollments.first { $0.planID == plan.id && $0.finishedAt == nil } }
    private var activeCount: Int { enrollments.filter { $0.finishedAt == nil }.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label(T(plan.topic.titleKey), systemImage: plan.topic.symbol).font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                Text(plan.title).font(AppFont.pageTitle).foregroundStyle(Palette.ink)
                Text(plan.detail).font(AppFont.text(17)).foregroundStyle(Palette.muted)
                Text(T("plans.days", plan.length)).font(.footnote).foregroundStyle(Palette.muted)

                if let e = enrollment {
                    let progress = e.progress
                    ThinProgress(value: progress.fraction)
                    if let day = progress.currentDay {
                        Button(T("plan.readDay", day + 1)) { open(day) }.buttonStyle(.ink)
                    }
                } else {
                    Button(T("plan.start")) { start() }.buttonStyle(.ink)
                    Text(T("plan.private")).font(.footnote).foregroundStyle(Palette.muted)
                }

                SectionLabel(T("plan.days")).padding(.top, 8)
                VStack(spacing: 0) {
                    ForEach(plan.days, id: \.index) { day in
                        let done = enrollment?.completedDays.contains(day.index) ?? false
                        Button { open(day.index) } label: {
                            HStack(spacing: 12) {
                                CheckCircle(done: done, size: 22)
                                Text(T("plan.day", day.index + 1)).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.ink)
                                    .frame(width: 70, alignment: .leading)
                                Text(day.label).font(AppFont.text(15)).foregroundStyle(Palette.muted)
                                Spacer()
                            }
                            .frame(minHeight: 46)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(enrollment == nil)
                        Rectangle().fill(Palette.line).frame(height: 1)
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

/// „Tag geschafft“ (Design-Abstimmung v2, Sieger „Die fünfte Pfeife“, vorläufig nach Claude-Urteil): große Schlagzeile,
/// die wachsenden Buchrücken mit dem eben geschafften Tag (Haken), „5 von 7 Tagen gelesen · Noch 2 Tage“, ein Vers zum
/// Mitnehmen in Literata, die Serie nur klein, Ausblick auf morgen. „Fertig“ ist der Hauptknopf; eine Notiz ist freiwillig.
struct DayDoneView: View {
    let planID: String
    let day: Int
    let onClose: () -> Void
    @Query private var enrollments: [PlanEnrollment]
    @Query private var readingDays: [ReadingDay]
    @AppStorage(Prefs.reminderOnKey) private var reminderOn = false
    @AppStorage(Prefs.reminderHourKey) private var reminderHour = 7
    @AppStorage(Prefs.reminderMinuteKey) private var reminderMinute = 0
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @Query private var marks: [VerseMark]
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @State private var thought = ""
    @State private var showThought = false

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
                    // Kopf: Plan links, Datum rechts, Haarlinie.
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(plan?.title ?? "")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Palette.ink)
                        Spacer(minLength: 8)
                        Text(Date.now.formatted(.dateTime.day().month(.wide).locale(AppLang.locale)))
                            .font(.subheadline)
                            .foregroundStyle(Palette.muted)
                    }
                    .padding(.top, 24)
                    .padding(.bottom, 12)
                    .hairlineBelow()

                    Text(progress?.isFinished == true ? T("done.planHeadline") : T("done.headline", day + 1))
                        .font(AppFont.head(38, relativeTo: .largeTitle).weight(.bold))
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 22)
                        .accessibilityAddTraits(.isHeader)
                    if let label = plan?.days[safe: day]?.label {
                        Text(T("done.isRead", label))
                            .font(AppFont.text(17))
                            .foregroundStyle(Palette.muted)
                            .padding(.top, 6)
                    }

                    // Die fünfte Pfeife: wachsende Buchrücken, der eben geschaffte Tag mit Haken.
                    BookSpines(completed: Set(enrollment?.completedDays ?? []), length: length,
                               highlight: Spines.slot(ofDay: day, length: length), height: 180, maxSpineWidth: 40)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 26)
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("done.ofDays", doneCount, length))
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Palette.ink)
                        Spacer(minLength: 8)
                        if left > 0 {
                            Text(T(left == 1 ? "done.left1" : "done.left", left)).font(.subheadline).foregroundStyle(Palette.muted)
                        }
                    }
                    .padding(.top, 10)
                    .accessibilityElement(children: .combine)

                    // Vers zum Mitnehmen (Literata).
                    if let ref = takeaway, let text = Bible.text(translation)?.text(ref) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("„\(text)“")
                                .font(AppFont.scripture(20, relativeTo: .title3))
                                .lineSpacing(4)
                                .foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            Text("\(ref.label) · \(translation.title)")
                                .font(.subheadline)
                                .foregroundStyle(Palette.muted)
                        }
                        .paperCard(padding: 18)
                        .padding(.top, 24)
                    }

                    // Serie klein.
                    if streak > 0 {
                        Text(streakLine(streak))
                            .font(.subheadline)
                            .foregroundStyle(Palette.muted)
                            .padding(.top, 16)
                    }

                    // Für morgen.
                    if let next = progress?.currentDay, let nextDay = plan?.days[safe: next] {
                        HStack(alignment: .firstTextBaseline) {
                            Text(T("done.forTomorrow")).font(.subheadline).foregroundStyle(Palette.muted)
                            Spacer(minLength: 8)
                            Text(nextDay.label)
                                .font(AppFont.head(20, relativeTo: .title3).weight(.semibold))
                                .foregroundStyle(Palette.ink)
                                .multilineTextAlignment(.trailing)
                        }
                        .padding(.top, 14)
                        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
                        .padding(.top, 18)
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
                            .padding(12)
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Palette.line, lineWidth: 1))
                            .padding(.top, 8)
                    } else if takeaway != nil {
                        Button {
                            withAnimation { showThought = true }
                        } label: {
                            Label(T("done.addThought"), systemImage: "square.and.pencil")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Palette.accent)
                                .frame(minHeight: 44)
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 8)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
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
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .paperBackground()
    }

    /// „5 Tage in Folge · seit dem 10. Dezember“ (seit-Datum nur ab 2 Tagen).
    private func streakLine(_ streak: Int) -> String {
        let base = T(streak == 1 ? "streak.days1" : "streak.days", streak)
        guard streak > 1,
              let since = Calendar.current.date(byAdding: .day, value: -(streak - 1), to: Calendar.current.startOfDay(for: .now))
        else { return base }
        return "\(base) · \(T("done.since", since.formatted(.dateTime.day().month(.wide).locale(AppLang.locale))))"
    }

    /// Speichert den Gedanken als Notiz am Vers zum Mitnehmen (Gratis-Grenze wie im Leser) und schließt.
    private func finish() {
        let note = thought.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !note.isEmpty, let ref = takeaway else { onClose(); return }
        let existing = marks.first { $0.ref == ref }
        if !core.purchases.hasAccess && existing?.hasNote != true && marks.filter(\.hasNote).count >= FreeLimits.notes {
            core.isPaywallPresented = true
            return
        }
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
            } else {
                Text(T("done.noReminder")).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                Spacer(minLength: 8)
                Button(T("done.reminderOn")) {
                    reminderOn = true
                    Task { await ReminderPlanner.refresh() }
                }
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
            }
        }
        .frame(minHeight: 48)
    }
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
            Text(plan.title).font(AppFont.head(34, relativeTo: .largeTitle).weight(.bold)).foregroundStyle(Palette.ink)
            Text(plan.detail).font(AppFont.text(17)).foregroundStyle(Palette.muted)
            VStack(alignment: .leading, spacing: 10) {
                ForEach(plan.days.prefix(3), id: \.index) { day in
                    HStack(spacing: 12) {
                        Text(T("plan.day", day.index + 1)).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent)
                            .frame(width: 70, alignment: .leading)
                        Text(day.label).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                    }
                }
                Text(T("plans.days", plan.length)).font(.footnote).foregroundStyle(Palette.muted)
            }
            .paperCard()
            Text(T("first.privacy")).font(.footnote).foregroundStyle(Palette.muted)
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
