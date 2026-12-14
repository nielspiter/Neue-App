import SwiftUI
import SwiftData
import PhotoCore

/// Pläne (Entwurf „Heute fällig“, Empfehlung): oben nur, was heute zu lesen ist, mit eigenem „Lesen“ je Plan;
/// Rückstand ohne Druck mit zwei klaren Wegen (verschieben oder nachlesen); neue Pläne nach Länge.
struct PlansView: View {
    @Environment(AppNav.self) private var nav
    @Query(sort: \PlanEnrollment.startDate) private var enrollments: [PlanEnrollment]
    @State private var path: [String] = []
    @State private var length: PlanLength = .week

    private var active: [PlanEnrollment] { enrollments.filter { $0.finishedAt == nil && $0.plan != nil } }
    /// Heute fällig und ohne Rückstand.
    private var due: [PlanEnrollment] { active.filter { $0.progress.isDue() && $0.progress.behind() == 0 } }
    /// Mit offenen Tagen aus der Vergangenheit.
    private var behind: [PlanEnrollment] { active.filter { $0.progress.behind() > 0 } }
    /// Heute schon gelesen (vorgelesen).
    private var doneToday: [PlanEnrollment] { active.filter { !$0.progress.isDue() } }
    private var finished: [PlanEnrollment] { enrollments.filter { $0.finishedAt != nil } }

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
                    }
                    if !due.isEmpty {
                        SectionLabel(T("plans.due")).padding(.top, 18).padding(.bottom, 4)
                        ForEach(due) { e in
                            if let plan = e.plan { dueRow(e, plan: plan) }
                        }
                    }
                    ForEach(behind) { e in
                        if let plan = e.plan { backlogCard(e, plan: plan).padding(.top, 12) }
                    }
                    if !doneToday.isEmpty {
                        SectionLabel(T("plans.doneToday")).padding(.top, 18).padding(.bottom, 4)
                        ForEach(doneToday) { e in
                            if let plan = e.plan { doneRow(e, plan: plan) }
                        }
                    }

                    SectionLabel(T("plans.new")).padding(.top, 22).padding(.bottom, 8)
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

    /// Heute schon gelesener Plan.
    private func doneRow(_ e: PlanEnrollment, plan: ReadingPlan) -> some View {
        Button { path.append(plan.id) } label: {
            HStack(spacing: 12) {
                CheckCircle(done: true, size: 22)
                Text(plan.title).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                Spacer()
                Text(T("plans.dayShort", e.progress.doneCount, plan.length))
                    .font(.footnote).foregroundStyle(Palette.muted)
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hairlineBelow()
    }

    /// Heute fälliger Plan: Plan und Tag klein, Abschnitt groß, Balken, rechts „Lesen“.
    private func dueRow(_ e: PlanEnrollment, plan: ReadingPlan) -> some View {
        let progress = e.progress
        let day = progress.currentDay ?? 0
        return HStack(spacing: 12) {
            Button { path.append(plan.id) } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(plan.title) · \(T("plans.dayShort", day + 1, plan.length))")
                        .font(.footnote).foregroundStyle(Palette.muted)
                    Text(plan.days[day].label)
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
            Text(T("plans.open", plan.title, openDays)).font(.body.weight(.bold)).foregroundStyle(Palette.ink)
            Text(T("plans.backlog", openDays)).font(.subheadline).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 6)
            HStack(spacing: 8) {
                Button(T("plans.shift")) {
                    e.startDate = progress.caughtUpStart()
                    Haptics.tap()
                }
                .buttonStyle(.dark)
                Button(T("plans.readMissed")) { open(plan, day: progress.currentDay ?? 0) }
                    .buttonStyle(.line)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.goldTint, in: RoundedRectangle(cornerRadius: 2, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 2, style: .continuous).stroke(Palette.line, lineWidth: 1))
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

/// „Tag geschafft“ (Entwurf „Abgehaktes Kalenderblatt“, Empfehlung): das Tagesblatt mit allen abgehakten Kapiteln und
/// dem Stempel „Gelesen“, Felder für den ganzen Plan, Serie als Woche, morgen mit Erinnerung; ohne Teilen, ohne Druck.
struct DayDoneView: View {
    let planID: String
    let day: Int
    let onClose: () -> Void
    @Query private var enrollments: [PlanEnrollment]
    @Query private var readingDays: [ReadingDay]
    @Environment(AppNav.self) private var nav
    @AppStorage(Prefs.reminderOnKey) private var reminderOn = false
    @AppStorage(Prefs.reminderHourKey) private var reminderHour = 7
    @AppStorage(Prefs.reminderMinuteKey) private var reminderMinute = 0
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @Query private var marks: [VerseMark]
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @State private var thought = ""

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

    // Stiller Abschluss (Design-Abstimmung Runde 2, Claude ⇄ Astra einig): ein Vers zum Mitnehmen, ein freiwilliger
    // Gedanke, die Serie nur klein. „Fertig“ ist der Hauptknopf, solange nichts geschrieben ist.
    var body: some View {
        let progress = enrollment?.progress
        let length = plan?.length ?? 1
        let hasThought = !thought.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text((progress?.isFinished == true ? T("done.planTitle") : T("done.read", day + 1, length)).uppercased())
                        .font(.footnote.weight(.bold))
                        .tracking(1.4)
                        .foregroundStyle(Palette.accent)
                        .padding(.top, 28)
                        .accessibilityAddTraits(.isHeader)
                    if let ref = takeaway, let text = Bible.text(translation)?.text(ref) {
                        Text("„\(text)“")
                            .font(AppFont.text(24, relativeTo: .title2))
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 18)
                        Text("\(ref.label) · \(translation.title)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Palette.muted)
                            .padding(.top, 8)
                    }
                    Text(T("done.keep"))
                        .font(AppFont.head(20, relativeTo: .title3).weight(.semibold))
                        .foregroundStyle(Palette.ink)
                        .padding(.top, 34)
                    TextField(T("done.keepHint"), text: $thought, axis: .vertical)
                        .font(AppFont.text(17))
                        .lineLimit(3...8)
                        .padding(12)
                        .overlay(Rectangle().stroke(Palette.line, lineWidth: 1))
                        .padding(.top, 10)
                    HStack(spacing: 6) {
                        Text(T("streak.days", ReadingStats.streak(readingDays)))
                        if let next = progress?.currentDay, let p = plan {
                            Text("·")
                            Text(T("done.tomorrow", p.days[next].label))
                        }
                    }
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                    .padding(.top, 22)
                    .accessibilityElement(children: .combine)
                    reminderRow.padding(.top, 6)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
            Button(action: finish) {
                Text(hasThought ? T("done.saveClose") : T("common.done")).frame(maxWidth: .infinity, minHeight: 48)
            }
            .buttonStyle(.ink)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .paperBackground()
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
