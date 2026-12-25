import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Pläne: der gewählte laufende Plan (Wechsel über den Titel) mit seinem Tag, darunter alle Tage als Blätter (golden = gelesen, blau =
/// jetzt dran, blau umrandet = offen von früher). Eine Hauptaktion: das nächste offene Kapitel lesen. Rückstand steht in einer Zeile.
/// „Neuer Plan“ ist das Plus oben rechts. Ohne Plan stehen hier die Tage des empfohlenen Plans, bereit zum Beginnen.
struct PlansView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Query(sort: \PlanEnrollment.startDate) private var enrollments: [PlanEnrollment]
    @State private var selectedID: String?
    @State private var showCatchUp = false
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Nur für Bildschirmfotos: Der Plan aus dem Startargument ist schon geöffnet.
    @State private var planShown = false

    private var active: [PlanEnrollment] { enrollments.filter { $0.finishedAt == nil && $0.plan != nil } }
    private var finished: [PlanEnrollment] { enrollments.filter { $0.finishedAt != nil } }
    /// Gewählter Plan: die Wahl des Nutzers, sonst der von „Heute“.
    private var selected: PlanEnrollment? {
        active.first { $0.planID == selectedID } ?? PlanEnrollment.forToday(enrollments, now: nav.today)
    }
    /// Alle anderen laufenden Pläne, heute fällige zuerst.
    private var others: [PlanEnrollment] {
        let rest = active.filter { $0.planID != selected?.planID }
        return rest.filter { $0.progress.isDue(now: nav.today) } + rest.filter { !$0.progress.isDue(now: nav.today) }
    }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        @Bindable var nav = nav
        NavigationStack(path: $nav.plansPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TabTitle(title: T("tab.plans")) {
                        if selected != nil {
                            RoundButton(symbol: "plus", label: T("plans.new")) { nav.plansPath.append(AppNav.newPlans) }
                                .padding(.trailing, -8)
                        }
                    }
                    if let e = selected, let plan = e.plan { planSection(e, plan: plan) }
                    if !others.isEmpty {
                        SectionTitle(T("plans.more")).padding(.top, 26)
                        ForEach(others) { e in
                            if let plan = e.plan { otherRow(e, plan: plan) }
                        }
                    }
                    if selected == nil { PlanCatalogList(isFirst: true) }
                    if !finished.isEmpty { finishedList.padding(.top, 26) }
                }
                .scrollEdges()
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
            .statusBarCover()
            .bottomAction(isFixed: selected != nil && !isLarge, gap: 20) { NextChapterButton(enrollment: selected) }
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { id in
                if id == AppNav.newPlans {
                    NewPlansPage()
                } else if let plan = PlanCatalog.plan(id) {
                    PlanDetailView(plan: plan)
                }
            }
        }
        .onAppear {
            // Bildschirmfoto „Alle Tage“ (`-seedDemo YES -showPlan psalmen30`).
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
            .font(.title2.weight(.semibold))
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
        let overdue = e.progress.openDays(now: nav.today)
        return VStack(alignment: .leading, spacing: 0) {
            planTitle(plan)
            Text(state(e, plan: plan))
                .font(.body)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            if isLarge {
                NextChapterButton(enrollment: e).dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 16)
            }
            PlanDays(plan: plan, done: Set(e.completedDays), current: e.progress.currentDay, overdue: Set(overdue),
                     onDay: { open(plan, day: $0) }, onAll: { nav.plansPath.append(plan.id) })
                .padding(.top, 16)
                .padding(.bottom, 8)
            if !overdue.isEmpty { backlogRow(e, openDays: overdue) }
            Button { nav.plansPath.append(plan.id) } label: {
                LineRow(title: T("plan.days"), detail: T("plans.daysRead", e.progress.doneCount, plan.length))
            }
            .buttonStyle(.plain)
            .hairlineBelow()
        }
    }

    /// „Tag 5 von 30 · Psalm 23 bis 25“ (nur, was am Tag noch offen ist). Heute schon gelesen: das, und was als Nächstes kommt.
    private func state(_ e: PlanEnrollment, plan: ReadingPlan) -> String {
        guard e.progress.isDue(now: nav.today), let index = e.progress.currentDay, let day = plan.days[safe: index] else {
            guard let next = PlanRow.rows(e.progress, now: nav.today).last, let index = next.day, let day = plan.days[safe: index] else {
                return T("plans.doneToday")
            }
            return "\(T("plans.doneToday"))\n\(next.title) · \(day.label)"
        }
        let left = day.left { e.isPartDone(day: index, $0) }
        return "\(T("plan.dayOf", index + 1, plan.length)) · \(left.chapters.isEmpty ? day.label : left.label)"
    }

    /// Weiterer laufender Plan: Name, Tag und Abschnitt, darunter seine Blätter, rechts „Lesen“. Tipp auf den Namen holt ihn nach oben.
    private func otherRow(_ e: PlanEnrollment, plan: ReadingPlan) -> some View {
        let progress = e.progress
        let day = progress.currentDay ?? 0
        let passage = plan.days[safe: day]?.label ?? ""
        let state = progress.isDue(now: nav.today) ? passage : T("plans.doneToday")
        return AdaptiveStack(spacing: 16) {
            Button { selectedID = e.planID } label: {
                VStack(alignment: .leading, spacing: 3) {
                    Text(plan.title).font(.body).foregroundStyle(Palette.ink)
                    Text("\(T("plans.dayShort", day + 1, plan.length)) · \(state)")
                        .font(.footnote).foregroundStyle(Palette.muted)
                    LeafStrip(count: plan.length, filled: Set(e.completedDays), current: day, height: 13)
                        .padding(.top, 4)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            Button { open(plan, day: day) } label: {
                LinkLabel(T("action.read")).fixedSize().frame(minWidth: 44, alignment: .trailing)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("today.readPart", passage))
        }
        .padding(.vertical, 12)
        .hairlineBelow()
    }

    /// Rückstand in einer Zeile: wie viele Tage offen sind, rechts rückt der Plan nach. Nachgeholt wird mit dem Hauptknopf. Die Rückfrage
    /// sagt, was dann heute dran ist und was es kostet.
    private func backlogRow(_ e: PlanEnrollment, openDays: [Int]) -> some View {
        let day = (e.progress.currentDay ?? 0) + 1
        let delay = e.progress.delay(now: nav.today)
        return AdaptiveStack(spacing: 12) {
            Text(OpenDays.count(openDays))
                .font(.body)
                .foregroundStyle(Palette.ink)
                .lineLimit(isLarge ? nil : 1)
                .fixedSize(horizontal: !isLarge, vertical: false)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityLabel(OpenDays.text(openDays))
            Button { showCatchUp = true } label: {
                LinkLabel(T("plans.continueToday"))
                    .lineLimit(isLarge ? nil : 1)
                    .minimumScaleFactor(0.75)
            }
            .buttonStyle(.plain)
        }
        .frame(minHeight: 54)
        .padding(.vertical, isLarge ? 8 : 0)
        .hairlineBelow()
        .confirmationDialog(T("plans.continueToday"), isPresented: $showCatchUp, titleVisibility: .visible) {
            Button(T("plans.continueToday")) {
                e.catchUp(now: nav.today)
                try? context.save()
                Haptics.tap()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text("\(T("plans.continueHint", day)). \(T(delay == 1 ? "plans.backlog1" : "plans.backlog", delay))")
        }
    }

    // MARK: Fertige Pläne

    private var finishedList: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("plans.finished"))
            ForEach(finished) { e in
                // Öffnet den fertigen Durchgang: ansehen, letzten Tag zurücknehmen oder noch einmal beginnen.
                Button { nav.plansPath.append(e.planID) } label: {
                    LineRow(title: e.plan?.title ?? e.planID,
                            detail: e.finishedAt?.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(AppLang.locale)))
                }
                .buttonStyle(.plain)
                .hairlineBelow()
            }
        }
    }

    private func open(_ plan: ReadingPlan, day: Int) {
        guard let chapters = plan.days[safe: day]?.chapters else { return }
        // Ein angefangener Tag geht beim ersten offenen Kapitel weiter.
        let running = active.first { $0.planID == plan.id }
        guard let next = chapters.first(where: { running?.isPartDone(day: day, $0) != true }) ?? chapters.first else { return }
        nav.open(next, plan: .init(planID: plan.id, day: day))
    }
}

/// Alle Tage eines Plans auf einen Blick, je Tag ein Blatt mit seiner Nummer; Tipp öffnet den Tag. Pläne über 40 Tage stehen als eine
/// Leiste, Tipp zeigt „Alle Tage“: Einzelne Blätter wären zum Tippen zu klein.
struct PlanDays: View {
    let plan: ReadingPlan
    let done: Set<Int>
    let current: Int?
    var overdue: Set<Int> = []
    let onDay: (Int) -> Void
    let onAll: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    static let most = 40

    /// Spalten, mit denen die letzte Reihe möglichst voll ist: 5 für kurze Pläne, sonst 6, 7 oder 8.
    static func columns(_ length: Int) -> Int {
        if length <= 7 { return max(1, length) }
        return [6, 7, 8, 5].first { length % $0 == 0 } ?? 7
    }

    var body: some View {
        if plan.length > Self.most {
            Button(action: onAll) {
                LeafStrip(count: plan.length, filled: done, current: current, height: 40, spacing: 3).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("plan.days"))
            .accessibilityValue(T("plans.daysRead", done.count, plan.length))
        } else {
            let count = typeSize.isAccessibilitySize ? min(5, Self.columns(plan.length)) : Self.columns(plan.length)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 7), count: count), spacing: 7) {
                ForEach(plan.days, id: \.index) { cell($0) }
            }
        }
    }

    private func cell(_ day: PlanDay) -> some View {
        let isDone = done.contains(day.index)
        let isOpen = overdue.contains(day.index)
        return Button { onDay(day.index) } label: {
            LeafCell(text: "\(day.index + 1)", isDone: isDone, isCurrent: day.index == current, isOverdue: isOpen)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(T("plan.day", day.index + 1)), \(day.label)")
        .accessibilityValue(isDone ? T("week.read") : (isOpen ? T("plan.open") : ""))
        .accessibilityAddTraits(day.index == current ? .isSelected : [])
    }
}

/// „Neuer Plan“: alle Pläne, kurze zuerst.
private struct NewPlansPage: View {
    var body: some View {
        ScrollView {
            PlanCatalogList()
                .scrollEdges()
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
        }
        .subPage(T("plans.new"))
    }
}

/// Alle Pläne, die gerade nicht laufen und noch nicht fertig sind; je Tag ein Blatt. Oben eine Empfehlung für alle, die neu anfangen.
private struct PlanCatalogList: View {
    /// Noch läuft kein Plan: Die Empfehlung zeigt ihre Tage und beginnt mit einem Tipp.
    var isFirst = false
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query private var enrollments: [PlanEnrollment]

    private var needsPlus: Bool {
        let active = enrollments.filter { $0.finishedAt == nil && $0.plan != nil }.count
        return FreeLimits.isReached(active, FreeLimits.activePlans, hasAccess: core.purchases.hasAccess)
    }

    var body: some View {
        let known = Set(enrollments.map(\.planID))
        let starter = PlanCatalog.starter(known: known)
        VStack(alignment: .leading, spacing: 0) {
            if needsPlus {
                // Gratis läuft ein Plan. Das steht hier, bevor jemand einen zweiten antippt.
                Text(T("plans.freeNote"))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 8)
            }
            if let starter {
                if isFirst { firstPlan(starter) } else { starterRow(starter) }
            }
            SectionLabel(T("plans.more")).padding(.top, 28).padding(.bottom, 6)
            ForEach(PlanCatalog.byLength.filter { !known.contains($0.id) && $0.id != starter?.id }) { plan in row(plan) }
        }
    }

    /// Der vorgeschlagene Plan mit seinen Tagen, Tag 1 ist blau. Tipp auf einen Tag zeigt alle Tage mit ihren Stellen.
    private func firstPlan(_ plan: ReadingPlan) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionLabel(T("plans.starter")).padding(.top, 8)
            Text(plan.title).font(.title2.weight(.semibold)).foregroundStyle(Palette.ink).titleSize().padding(.top, 4)
            Text(plan.detail).font(.body).foregroundStyle(Palette.muted).padding(.top, 4)
            PlanDays(plan: plan, done: [], current: 0, onDay: { _ in nav.plansPath.append(plan.id) },
                     onAll: { nav.plansPath.append(plan.id) })
                .padding(.top, 16)
            Button {
                context.insert(PlanEnrollment(planID: plan.id))
                try? context.save()
                Haptics.success()
            } label: { InkTitle(text: T("plan.start")) }
                .buttonStyle(.ink)
                .padding(.top, 18)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func starterRow(_ plan: ReadingPlan) -> some View {
        Button { nav.plansPath.append(plan.id) } label: {
            VStack(alignment: .leading, spacing: 4) {
                SectionLabel(T("plans.starter"))
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(plan.title).font(.title2.weight(.semibold)).foregroundStyle(Palette.ink).titleSize()
                        Text(plan.detail).font(.body).foregroundStyle(Palette.muted)
                        PlanLeaves(days: plan.length).padding(.top, 4)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    if needsPlus { PlusTag() }
                    RowArrow()
                }
            }
            .padding(.top, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private func row(_ plan: ReadingPlan) -> some View {
        Button { nav.plansPath.append(plan.id) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 7) {
                    Text(plan.title).font(.body).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    PlanLeaves(days: plan.length)
                }
                if needsPlus { PlusTag() }
                RowArrow()
            }
            .padding(.top, 11)
            .padding(.bottom, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .hairlineBelow()
    }
}

/// „Alle Tage“: Beschreibung, ein Blatt je Tag, darunter die Tage zum Abhaken. Offene Tage vor heute heißen „offen“.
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

    private var needsPlus: Bool { FreeLimits.isReached(activeCount, FreeLimits.activePlans, hasAccess: core.purchases.hasAccess) }

    var body: some View {
        // Einmal je Zeichnung gerechnet: Bis zu 365 Zeilen fragen danach.
        let done = Set(enrollment?.completedDays ?? [])
        let progress = isRunning ? enrollment?.progress : nil
        let openDays = Set(progress?.openDays(now: nav.today) ?? [])
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(plan.title).font(.title.weight(.bold)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .titleSize()
                    .padding(.top, 8)
                Text(plan.detail).font(.body).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                LeafStrip(count: plan.length, filled: done, current: progress?.currentDay, height: 40, spacing: 3)
                    .padding(.top, 14)
                if !isRunning { startArea.padding(.top, 16) }
                LazyVStack(spacing: 0) {
                    ForEach(plan.days, id: \.index) { day in
                        dayRow(day, done: done.contains(day.index), isToday: progress?.currentDay == day.index, isOpen: openDays.contains(day.index))
                    }
                }
                .padding(.top, 12)
                if isRunning {
                    Button(T("plan.stop"), role: .destructive) { confirmStop = true }
                        .font(.body)
                        .foregroundStyle(Palette.danger)
                        .frame(minHeight: 44)
                        .padding(.top, 20)
                }
            }
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .subPage(T("plan.days"))
        .plusPage($showPlus)
        .confirmationDialog(T("plan.stop.confirm"), isPresented: $confirmStop, titleVisibility: .visible) {
            Button(T("plan.stop"), role: .destructive) {
                if let e = enrollment, e.finishedAt == nil { context.delete(e) }
                try? context.save()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(plan.title)
        }
    }

    /// Beginnen oder, nach einem fertigen Durchgang, noch einmal beginnen. Reicht Gratis nicht, steht das schon hier.
    private var startArea: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let finishedAt = enrollment?.finishedAt {
                Text(T("plan.finishedOn", finishedAt.formatted(Date.FormatStyle(date: .long, time: .omitted).locale(AppLang.locale))))
            }
            Button(action: start) {
                Text(needsPlus ? T("plan.startPlus") : T(enrollment == nil ? "plan.start" : "plan.again"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, minHeight: 56)
            }
            .buttonStyle(.ink)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            Text(T(needsPlus ? "plans.freeNote" : "plan.private"))
        }
        .font(.subheadline)
        .foregroundStyle(Palette.muted)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Eine Zeile je Tag: Das Blatt hakt den Tag ab oder öffnet ihn wieder, der Text führt zum Lesen.
    private func dayRow(_ day: PlanDay, done: Bool, isToday: Bool, isOpen: Bool) -> some View {
        HStack(spacing: 0) {
            Button { toggle(day, done: done) } label: {
                LeafMark(done: done, isToday: isToday).frame(minWidth: 44, minHeight: 54).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(enrollment == nil)
            .accessibilityLabel(T(done ? "plan.reopenDay" : "plan.tickDay", day.index + 1))
            Button { open(day.index) } label: {
                AdaptiveStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(T("plan.day", day.index + 1))
                        .frame(minWidth: 66, alignment: .leading)
                    Text(day.label)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if done || isOpen {
                        Text(T(done ? "week.read" : "plan.open")).font(.footnote).foregroundStyle(Palette.muted)
                    }
                    if isToday { Text(T("action.read")).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent) }
                }
                .font(.body.weight(isToday ? .semibold : .regular))
                .foregroundStyle(done ? Palette.muted : Palette.ink)
                .frame(minHeight: 54)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(enrollment == nil)
        }
        .padding(.leading, -14)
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
        if needsPlus {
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

/// „Tag geschafft“: das Buch mit den goldenen Blättern des Tages, darunter die Schlagzeile, ein Vers zum Mitnehmen und was als
/// Nächstes kommt. „Fertig“ ist der Hauptknopf; eine Notiz ist freiwillig.
struct DayDoneView: View {
    let planID: String
    let day: Int
    let onClose: () -> Void
    @Query private var enrollments: [PlanEnrollment]
    @AppStorage(Prefs.reminderBlockedKey) private var reminderBlocked = false
    @AppStorage(Prefs.reminderOnKey) private var reminderOn = false
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @Query private var marks: [VerseMark]
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @State private var thought = ""
    @State private var showThought = false
    @FocusState private var thoughtFocused: Bool
    @State private var showPlus = false
    @ScaledMetric(relativeTo: .largeTitle) private var headlineSize: CGFloat = 44
    @ScaledMetric(relativeTo: .title3) private var verseSize: CGFloat = 20
    @ScaledMetric(relativeTo: .body) private var bodySize: CGFloat = 17
    /// Platz für Schlagzeile, Vers und Verweis unter dem Bild.
    @ScaledMetric(relativeTo: .body) private var textRoom: CGFloat = 206
    @Environment(\.dynamicTypeSize) private var typeSize

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    private var plan: ReadingPlan? { PlanCatalog.plan(planID) }
    /// Der jüngste Durchgang dieses Plans (ein fertiger Plan hat `finishedAt`, zählt hier aber mit).
    private var enrollment: PlanEnrollment? { enrollments.filter { $0.planID == planID }.max { $0.startDate < $1.startDate } }

    /// Vers zum Mitnehmen: eigene Markierung, sonst ein bekannter Vers aus den Kapiteln des Tages.
    private var takeaway: VerseRef? {
        TakeawayVerse.pick(plan?.days[safe: day]?.chapters ?? [], marks: marks.filter(\.isHighlighted).map(\.ref))
    }

    /// Die Zeile „Als Nächstes“ steht ganz über dem Knopf, wo der Bildschirm dafür hoch genug ist; das Bild verliert nur leeren Rand.
    private func nextRoom(_ height: CGFloat) -> CGFloat { height > 640 && enrollment?.progress.currentDay != nil ? 70 : 0 }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var hasThought: Bool { !thought.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    book(width: geo.size.width, room: geo.size.height - textRoom - nextRoom(geo.size.height))
                    headline.padding(.top, 4)
                    verse
                    if isLarge {
                        // Buch, Satz, Vers, „Morgen“ und Knopf stehen zusammen im ersten Bild; die Notiz folgt darunter.
                        next.padding(.top, 14)
                        doneButton.dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 8)
                        if takeaway != nil && !showThought { thoughtLink.padding(.top, 8) }
                    }
                    if showThought { thoughtField.padding(.vertical, 18) }
                    if !isLarge { next.padding(.top, 24) }
                    reminderRow
                }
                .scrollEdges()
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .statusBarCover()
        .bottomAction(isFixed: !isLarge) { doneButton }
        .paperBackground()
        .plusPage($showPlus)
    }

    private var chapters: [ChapterRef] { plan?.days[safe: day]?.chapters ?? [] }

    /// Fünf Psalmen haben ein eigenes großes Bild, jeder andere Tag das Buch mit seinen Blättern. Sehr große Schrift: immer das kleine
    /// ganze Buch, denn das große würde an der Statusleiste abgeschnitten.
    @ViewBuilder
    private func book(width: CGFloat, room: CGFloat) -> some View {
        if isLarge {
            BookPicture(leaves: BookLeaf.day(chapters, now: nil) { _ in true }, showsLabels: false)
                .frame(height: 210)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
        } else if chapters.count == 5, chapters.allSatisfy({ $0.book == "PSA" }) {
            RisingScene(name: BookImage.scene("geschafft"), size: CGSize(width: 393, height: 480), width: width, room: room + 13, lift: 14)
                .padding(.horizontal, -24)
                // Unten läuft das Bild weiß aus; dort ist Platz, oben fehlte sonst die Spitze des mittleren Blatts.
                .padding(.bottom, -24)
        } else {
            BookPicture(leaves: BookLeaf.day(chapters, now: nil) { _ in true })
                .frame(maxHeight: max(240, min(room, 380)))
                .frame(maxWidth: .infinity)
                .padding(.horizontal, -24)
                .padding(.top, 30)
        }
    }

    private var readRange: String { T("done.readRange", plan?.days[safe: day]?.label ?? "") }
    private var headlineText: String {
        enrollment?.progress.isFinished == true ? T("done.planHeadline") : T("done.headline", day + 1)
    }

    private var headline: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(headlineText)
                .font(.system(size: WordFit.size(headlineText, wanted: min(headlineSize, 48), weight: .bold), weight: .bold))
                .tracking(-1.3)
                .foregroundStyle(Palette.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Text(readRange)
                .font(.system(size: WordFit.size(readRange, wanted: isLarge ? min(bodySize, 28) : bodySize)))
                .foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var verse: some View {
        if let ref = takeaway, let text = Bible.text(translation)?.text(ref) {
            Text(Bible.quoted(isLarge ? Bible.quote(text) : AppRecipe.keepLastWordsTogether(Bible.quote(text))))
                .font(AppFont.scripture(fixed: WordFit.size(text, wanted: min(verseSize, 28), isScripture: true)))
                .lineSpacing(3)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 18)
            AdaptiveStack(spacing: 8) {
                Text(ref.label.unbroken)
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if !showThought && !isLarge { thoughtLink }
            }
            .frame(minHeight: 44)
            // Die Stelle und der Verweis bleiben kleiner als der Vers darüber.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    /// Gratis-Grenze gleich sagen, nicht erst nach dem Tippen.
    private var thoughtLink: some View {
        Button { if noteLimitReached { showPlus = true } else { withAnimation { showThought = true } } } label: {
            LinkLabel(noteLimitReached ? "\(T("done.addThought")) · Plus" : T("done.addThought"))
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    @ViewBuilder
    private var next: some View {
        if let index = enrollment?.progress.currentDay, let nextDay = plan?.days[safe: index] {
            AdaptiveStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(T(enrollment?.progress.isNextTomorrow() == true ? "common.tomorrow" : "done.next")).font(.body).foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(nextDay.label)
                    .font(.system(size: WordFit.size(nextDay.label, wanted: min(bodySize, 28), weight: .semibold), weight: .semibold))
                    .foregroundStyle(Palette.ink)
            }
            .padding(.vertical, 6)
            .frame(minHeight: 54)
            .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityElement(children: .combine)
        }
    }

    /// Notiz freiwillig: erst auf Wunsch eingeblendet.
    private var thoughtField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("done.keep")).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
            TextField(T("done.keepHint"), text: $thought, axis: .vertical)
                .font(.body)
                .lineLimit(3...8)
                .focused($thoughtFocused)
                .onAppear { thoughtFocused = true }
                .padding(16)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }

    private var doneButton: some View {
        Button(action: finish) {
            InkTitle(text: hasThought ? T("done.saveClose") : T("common.done"), lines: 2)
        }
        .buttonStyle(.ink)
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

    /// Nur, wenn keine Erinnerung an ist: ein ruhiges Angebot.
    @ViewBuilder
    private var reminderRow: some View {
        if reminderBlocked && !reminderOn {
            ReminderBlockedNote().padding(.top, 8)
        } else if !reminderOn {
            AdaptiveStack(spacing: 8) {
                Text(T("done.noReminder")).font(.body).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button {
                    ReminderPlanner.set(true)
                    Task { await ReminderPlanner.refresh() }
                } label: { LinkLabel(T("done.reminderOn")) }
                .buttonStyle(.plain)
            }
            // Auch mehrzeilig klebt der Satz nicht an der Linie.
            .padding(.vertical, 10)
            .frame(minHeight: 54)
            .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
            // Beginnt unter dem festen Fuß, sonst stünden dort zwei Linien dicht übereinander.
            .padding(.top, 14)
            // Ein leises Angebot, nie größer als „Tag geschafft“.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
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

/// Seite nach dem Fragebogen: vorgeschlagener erster Plan, das Buch ist schon an seiner ersten Stelle aufgeschlagen.
struct FirstPlanView: View {
    let plan: ReadingPlan
    let onContinue: () -> Void
    @Environment(\.modelContext) private var context
    @Query private var enrollments: [PlanEnrollment]
    @Environment(\.dynamicTypeSize) private var typeSize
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
                book(shown, day: from, current: current).padding(.top, 24)
                VStack(alignment: .leading, spacing: 6) {
                    SectionLabel(T(current == nil ? "first.label" : "first.running"))
                    Text(shown.title).font(AppFont.pageTitle).foregroundStyle(Palette.ink)
                        .titleSize()
                    Text(shown.detail).font(.body).foregroundStyle(Palette.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(shown.days.dropFirst(from).prefix(3), id: \.index) { day in
                        AdaptiveStack(alignment: .firstTextBaseline) {
                            Text(T("plan.day", day.index + 1)).font(.subheadline).foregroundStyle(Palette.muted)
                                .frame(minWidth: 70, alignment: .leading)
                            Text(day.label).font(.body).foregroundStyle(Palette.ink)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(minHeight: 46)
                        .hairlineBelow()
                    }
                }
                Text(T("first.privacy")).font(.footnote).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if isLarge { actions(current) }
            }
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .statusBarCover()
        .bottomAction(isFixed: !isLarge) { actions(current) }
        .paperBackground()
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    private func book(_ shown: ReadingPlan, day: Int, current: PlanEnrollment?) -> some View {
        let chapters = shown.days[safe: day]?.chapters ?? []
        return BookPicture(leaves: BookLeaf.day(chapters, now: chapters.first) { current?.isPartDone(day: day, $0) ?? false }, isLarge: isLarge)
            .frame(maxWidth: 300)
            .frame(maxWidth: .infinity)
            .padding(.vertical, -12)
    }

    private func actions(_ current: PlanEnrollment?) -> some View {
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
                Text(T(current == nil ? "first.start" : "first.keep"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, minHeight: 56)
            }
            .buttonStyle(.ink)
            if current == nil {
                Button(T("first.skip"), action: onContinue)
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}
