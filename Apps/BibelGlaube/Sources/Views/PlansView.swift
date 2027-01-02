import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Pläne: oben der gewählte laufende Plan (Wechsel über den Titel) als Buch, dessen stehende Blätter seine Tage sind (golden = gelesen,
/// blau = jetzt dran, bei Rückstand jeder offene Tag). Darunter nur die laufende Woche und was morgen kommt. Eine Hauptaktion: das nächste
/// offene Kapitel lesen. Rückstand steht in Worten da („Tag 5 und 6 offen“), „Plan ab heute fortsetzen“ ist eine eigene Zeile.
/// In der neuen Gestaltung (`BoldPlans.swift`) steht die Stelle von heute groß oben, darunter das Buch und eine schmale Tagesleiste,
/// die seine Farben erklärt; die Woche mit Wochentagen steht dann unter „Alle Tage“.
/// „Neuer Plan“ ist das Plus oben rechts. Ohne Plan liegt hier das Buch des ersten Plans, bereit zum Beginnen.
struct PlansView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Query(sort: \PlanEnrollment.startDate) private var enrollments: [PlanEnrollment]
    @State private var selectedID: String?
    @State private var showCatchUp = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var boldSize: CGFloat = 40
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
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neue Gestaltung (nur Testversionen), in jeder Schriftgröße.
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    /// Neue Gestaltung mit offenen Tagen: beide Wege stehen auf der Seite. Gilt in jeder Schriftgröße.
    private var backlog: PlanBacklog? {
        guard isBold, let e = selected, let plan = e.plan else { return nil }
        return PlanBacklog.make(plan: plan, progress: e.progress, now: nav.today) { e.isPartDone(day: $0, $1) }
    }
    /// Laufen weitere Pläne oder ist einer fertig, ist das Buch etwas kleiner: Sie stehen dann schon im ersten Bild.
    private var hasMore: Bool { !others.isEmpty || !finished.isEmpty }
    /// Niedriger Bildschirm: Dort bleibt das Buch dann noch kleiner.
    private var isLow: Bool { PlusPage.isLow(screen: UIScreen.main.bounds.height) }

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
                    // Das Buch beginnt schon unter dem runden Knopf: Der bleibt ganz antippbar.
                    .zIndex(1)
                    if let e = selected, let plan = e.plan {
                        if let backlog {
                            backlogSection(e, plan: plan, backlog: backlog)
                        } else if isBold {
                            boldSection(e, plan: plan)
                        } else {
                            planSection(e, plan: plan)
                        }
                    }
                    if !others.isEmpty {
                        SectionTitle(T("plans.more")).padding(.top, 26)
                        ForEach(others) { e in
                            if let plan = e.plan { otherRow(e, plan: plan) }
                        }
                    }
                    if selected == nil {
                        if isBold, let last = lastFinished, let plan = last.plan {
                            finishedSection(last, plan: plan)
                        } else {
                            PlanCatalogList(isFirst: true)
                        }
                    }
                    if !finished.isEmpty {
                        if isBold { finishedRow } else { finishedList.padding(.top, 26) }
                    }
                }
                .scrollEdges()
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
            .statusBarCover(isBold ? MeSky.top : Palette.paper)
            .bottomAction(isFixed: selected != nil && !isLarge && !isBold && backlog == nil, gap: 20) { NextChapterButton(enrollment: selected) }
            .background { if isBold { MeSky() } }
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { id in
                if id == AppNav.newPlans {
                    NewPlansPage()
                } else if id == AppNav.finishedPlans {
                    FinishedPlansPage(plans: finished) { nav.plansPath.append($0) }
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
    private func planTitle(_ plan: ReadingPlan, isLead: Bool, minHeight: CGFloat = 44) -> some View {
        let title = Text(plan.title)
            // Steht die Stelle von heute groß darunter, ist der Titel leiser.
            .font(isLead ? .title.weight(.bold) : .title3.weight(.semibold))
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
            title.frame(minHeight: minHeight, alignment: .leading)
        }
    }

    private func planSection(_ e: PlanEnrollment, plan: ReadingPlan) -> some View {
        let overdue = e.progress.openDays(now: nav.today)
        return VStack(alignment: .leading, spacing: 0) {
            // Sehr große Schrift: erst Name, Stand und Knopf, dann das Buch.
            if !isLarge { planBook(e, plan: plan, overdue: overdue) }
            planTitle(plan, isLead: dueDay(e, overdue: overdue) == nil)
            if let index = dueDay(e, overdue: overdue) {
                passageTitle(state(e, plan: plan, overdue: overdue))
                dayLine(index, progress: e.progress).padding(.top, 4)
            } else {
                Text(state(e, plan: plan, overdue: overdue))
                    .font(overdue.isEmpty ? .body : .body.weight(.semibold))
                    .foregroundStyle(overdue.isEmpty ? Palette.muted : Palette.accent)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if isLarge {
                NextChapterButton(enrollment: e).dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 16)
                planBook(e, plan: plan, overdue: overdue).padding(.top, 16)
            }
            PlanWeek(plan: plan, progress: e.progress, overdue: Set(overdue), today: nav.today) { open(plan, day: $0) }
                .padding(.top, 14)
                .padding(.bottom, 20)
            Rectangle().fill(Palette.line).frame(height: 1)
            if overdue.isEmpty { nextRow(e, plan: plan) } else { continueRow(e) }
            Button { nav.plansPath.append(plan.id) } label: { LineRow(title: T("plan.days")) }
                .buttonStyle(.plain)
                .hairlineBelow()
        }
    }

    // MARK: Neue Gestaltung

    /// Ein Plan ohne Rückstand: groß, was heute dran ist (oder dass es schon gelesen ist), das Buch, die Tagesleiste mit den Farben, der Knopf.
    private func boldSection(_ e: PlanEnrollment, plan: ReadingPlan) -> some View {
        let progress = e.progress
        let isUpcoming = progress.isUpcoming(now: nav.today)
        let isDue = progress.isDue(now: nav.today)
        let facts = PlanFacts(progress, now: nav.today)
        let place = isDue ? T("plan.dayOf", facts.day + 1, plan.length)
            : (isUpcoming ? T("plan.length", plan.length) : T("plans.daysRead", progress.doneCount, plan.length))
        return VStack(alignment: .leading, spacing: 0) {
            // Kleines iPhone: der Stand rechts neben dem Namen, wenn beides in eine Zeile passt. So bleibt „Abgeschlossen“ im Bild.
            if isLow, !isLarge {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        planTitle(plan, isLead: false, minHeight: 28).fixedSize()
                        Spacer(minLength: 0)
                        standLine(place).fixedSize()
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        planTitle(plan, isLead: false, minHeight: 28)
                        standLine(place)
                    }
                }
                boldTitle(state(e, plan: plan, overdue: []))
            } else {
                planTitle(plan, isLead: false, minHeight: 28)
                boldTitle(state(e, plan: plan, overdue: []))
                standLine(place)
            }
            if isLarge {
                NextChapterButton(enrollment: e).dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 16)
                boldBook(e, plan: plan, facts: facts)
                boldProgress(e, plan: plan, facts: facts).padding(.bottom, 16)
            } else {
                boldBook(e, plan: plan, facts: facts)
                boldProgress(e, plan: plan, facts: facts)
                NextChapterButton(enrollment: e).padding(.top, isLow ? 10 : 16).padding(.bottom, isLow ? 2 : 8)
            }
            nextRow(e, plan: plan)
            Button { nav.plansPath.append(plan.id) } label: {
                LineRow(title: T("plan.days"), value: T("plans.until", PrayersPage.shortDay(facts.end, now: nav.today)).unbroken, minHeight: rowHeight,
                        keepsValue: true)
            }
            .buttonStyle(.plain)
            .hairlineBelow()
        }
    }

    /// Kein Plan läuft mehr: der zuletzt fertige, ganz golden, und der Weg zum nächsten.
    private func finishedSection(_ e: PlanEnrollment, plan: ReadingPlan) -> some View {
        let date = (e.finishedAt ?? nav.today).text(Date.FormatStyle(date: .long, time: .omitted))
        let facts = PlanFacts(finished: plan.length)
        return VStack(alignment: .leading, spacing: 0) {
            planTitle(plan, isLead: false, minHeight: 28)
            boldTitle(T("done.planHeadline"))
            standLine(T("plan.finishedOn", date))
            boldBook(e, plan: plan, facts: facts)
            PlanKey(items: [PlanKeyItem(tone: .read, text: T("plans.daysRead", facts.done, plan.length))]).titleSize()
            Button { nav.plansPath.append(AppNav.newPlans) } label: { InkTitle(text: T("plans.new"), lines: 2) }
                .buttonStyle(.ink)
                .padding(.top, 16)
                .padding(.bottom, 8)
            // Dort lässt sich der Plan ansehen und noch einmal beginnen.
            Button { nav.plansPath.append(plan.id) } label: { LineRow(title: T("plan.days")) }
                .buttonStyle(.plain)
                .hairlineBelow()
        }
    }

    /// Zeilen unter dem Knopf: auf kleinen iPhones niedriger, aber immer gut zu treffen.
    private var rowHeight: CGFloat { isLow ? 46 : 54 }

    private func boldTitle(_ text: String) -> some View {
        let wanted: CGFloat = min(boldSize, 56) * (isLow ? 0.8 : 1)
        return Text(text)
            .font(.system(size: WordFit.size(text, wanted: wanted, weight: .bold), weight: .bold))
            .tracking(-1.1)
            .foregroundStyle(Palette.ink)
            .lineLimit(isLarge ? nil : 2)
            .minimumScaleFactor(0.6)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private func standLine(_ text: String) -> some View {
        Text(text)
            .font(.body)
            .foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Das Buch ohne Beschriftung, nah am Kopf. Tipp öffnet „Alle Tage“.
    private func boldBook(_ e: PlanEnrollment, plan: ReadingPlan, facts: PlanFacts) -> some View {
        let done = Set(e.completedDays)
        let current = e.progress.currentDay
        let isShort = plan.length <= BookLeaf.most
        let width = PlanBookRoom.width(page: UIScreen.main.bounds.width, isLow: isLow, isShort: isShort)
        let blank = PlanBookRoom.blank(isShort: isShort)
        let top: CGFloat = PlanBookRoom.gap - blank.top * width
        let bottom: CGFloat = PlanBookRoom.gap - blank.bottom * width
        return Button { nav.plansPath.append(plan.id) } label: {
            Group {
                if isShort {
                    BookPicture(leaves: shortLeaves(plan, done: done, current: current, overdue: []), showsLabels: false)
                } else {
                    PlanBookPicture(leaves: PlanBook.leaves(length: plan.length, done: done, current: current))
                }
            }
            .frame(width: width)
            .frame(maxWidth: .infinity)
            .padding(.top, top)
            .padding(.bottom, bottom)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, -24)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(T("plan.days"))
        .accessibilityValue(T("plans.daysRead", facts.done, plan.length))
    }

    /// Direkt unter dem Buch: die Tage um heute in den Farben der Blätter, darunter, was die Farben heißen.
    private func boldProgress(_ e: PlanEnrollment, plan: ReadingPlan, facts: PlanFacts) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            PlanStrip(plan: plan, progress: e.progress) { open(plan, day: $0) }
            // VoiceOver hört den Stand schon an jedem Tag.
            PlanKey(items: PlanKeyItem.items(facts)).titleSize().accessibilityHidden(true)
        }
    }

    private var lastFinished: PlanEnrollment? {
        finished.filter { $0.plan != nil }.max { ($0.finishedAt ?? .distantPast) < ($1.finishedAt ?? .distantPast) }
    }

    private var finishedRow: some View {
        Button { nav.plansPath.append(AppNav.finishedPlans) } label: {
            LineRow(title: T("plans.finished"), value: finished.count == 1 ? T("plans.count1") : T("plans.count", finished.count),
                    minHeight: rowHeight)
        }
        .buttonStyle(.plain)
        .hairlineBelow()
    }

    /// Neue Gestaltung mit offenen Tagen: was offen ist, dann die zwei Wege mit ihren Folgen und ein Knopf.
    private func backlogSection(_ e: PlanEnrollment, plan: ReadingPlan, backlog: PlanBacklog) -> some View {
        let overdue = e.progress.openDays(now: nav.today)
        return VStack(alignment: .leading, spacing: 0) {
            if !isLarge { planBook(e, plan: plan, overdue: overdue, width: isLow ? 200 : 300) }
            planTitle(plan, isLead: false)
            passageTitle(OpenDays.text(overdue))
            Text(T("plans.way.note"))
                .font(.body)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            BacklogChoice(enrollment: e, backlog: backlog, now: nav.today) {
                e.catchUp(now: nav.today)
                if context.keep() { Haptics.success() }
            }
            .id(e.planID)
            .padding(.top, 16)
            .padding(.bottom, 16)
            if isLarge { planBook(e, plan: plan, overdue: overdue).padding(.bottom, 16) }
            Rectangle().fill(Palette.line).frame(height: 1)
            Button { nav.plansPath.append(plan.id) } label: { LineRow(title: T("plan.days")) }
                .buttonStyle(.plain)
                .hairlineBelow()
        }
    }

    /// Der heutige Tag des Plans, solange er dran ist und nichts von früher offen steht.
    private func dueDay(_ e: PlanEnrollment, overdue: [Int]) -> Int? {
        overdue.isEmpty && e.progress.isDue(now: nav.today) ? e.progress.currentDay : nil
    }

    /// Groß, was heute dran ist: „Psalm 23 bis 25“.
    private func passageTitle(_ text: String) -> some View {
        Text(text)
            .font(.largeTitle.weight(.bold))
            .tracking(-0.6)
            .foregroundStyle(Palette.ink)
            .lineLimit(isLarge ? nil : 2)
            .minimumScaleFactor(0.7)
            .titleSize()
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Leise „Tag 5 von 30“, rechts, wie viele Tage danach noch kommen („noch 25 Tage“).
    private func dayLine(_ index: Int, progress: PlanProgress) -> some View {
        let toCome = PlanStand.toCome(length: progress.length, done: progress.doneCount)
        return AdaptiveStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(T("plan.dayOf", index + 1, progress.length).unbroken)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, alignment: .leading)
            if toCome > 0 {
                Text(T(toCome == 1 ? "plans.toCome1" : "plans.toCome", toCome))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .font(.body)
        .foregroundStyle(Palette.muted)
        .accessibilityElement(children: .combine)
    }

    /// Unter dem Titel des Plans: „Psalm 23 bis 25“ (nur, was am Tag noch offen ist), bei Rückstand „Tag 5 und 6 offen“, heute schon gelesen: das.
    private func state(_ e: PlanEnrollment, plan: ReadingPlan, overdue: [Int]) -> String {
        if !overdue.isEmpty { return OpenDays.text(overdue) }
        if let starts = e.progress.startText(now: nav.today) { return starts }
        guard e.progress.isDue(now: nav.today), let index = e.progress.currentDay, let day = plan.days[safe: index] else {
            return T("plans.doneToday")
        }
        let left = day.left { e.isPartDone(day: index, $0) }
        return left.chapters.isEmpty ? day.label : left.label
    }

    /// Was nach heute kommt: „Morgen, Psalm 26 bis 30“. Fehlt am letzten Tag.
    @ViewBuilder
    private func nextRow(_ e: PlanEnrollment, plan: ReadingPlan) -> some View {
        if let row = PlanRow.rows(e.progress, now: nav.today).last, row.name != .today, let index = row.day, let day = plan.days[safe: index] {
            AdaptiveStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(row.title).foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(day.label).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(isLarge ? .leading : .trailing)
            }
            .font(.body)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 8)
            .frame(minHeight: isBold ? rowHeight : 54)
            .accessibilityElement(children: .combine)
            .hairlineBelow()
        }
    }

    // MARK: Planbuch

    private func bookWidth(small: CGFloat, medium: CGFloat, large: CGFloat) -> CGFloat {
        if isLow, hasMore { return small }
        return hasMore ? medium : large
    }

    /// Alle Tage des Plans als stehende Blätter. Kurze Pläne (bis sieben Tage) nehmen das Buch von „Heute“. Tipp öffnet „Alle Tage“.
    private func planBook(_ e: PlanEnrollment, plan: ReadingPlan, overdue: [Int], width: CGFloat? = nil) -> some View {
        let done = Set(e.completedDays)
        let current = e.progress.currentDay
        let state = T("plans.daysRead", e.progress.doneCount, plan.length)
        return Button { nav.plansPath.append(plan.id) } label: {
            Group {
                if plan.length <= BookLeaf.most {
                    BookPicture(leaves: shortLeaves(plan, done: done, current: current, overdue: overdue), showsLabels: false)
                        .frame(maxWidth: width.map { $0 * 0.9 } ?? bookWidth(small: 210, medium: 260, large: 290))
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 8)
                } else {
                    PlanBookPicture(leaves: PlanBook.leaves(length: plan.length, done: done, current: current, overdue: Set(overdue)))
                        .frame(maxWidth: width ?? bookWidth(small: 240, medium: 304, large: 352))
                        .frame(maxWidth: .infinity)
                        .padding(.top, isLarge ? 0 : -10)
                        .padding(.bottom, 2)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, -24)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(T("plan.days"))
        .accessibilityValue(overdue.isEmpty ? state : "\(state), \(OpenDays.text(overdue))")
    }

    private func shortLeaves(_ plan: ReadingPlan, done: Set<Int>, current: Int?, overdue: [Int]) -> [BookLeaf] {
        plan.days.compactMap { day -> BookLeaf? in
            guard let ref = day.chapters.first else { return nil }
            let isNow = day.index == current || overdue.contains(day.index)
            let state: BookLeaf.State = isNow ? .now : (done.contains(day.index) ? .read : .open)
            return BookLeaf(ref: ref, label: "", state: state)
        }
    }

    /// Weiterer laufender Plan: Name, Tag und Abschnitt, darunter seine Blätter, rechts „Lesen“. Tipp auf den Namen holt ihn nach oben.
    private func otherRow(_ e: PlanEnrollment, plan: ReadingPlan) -> some View {
        let progress = e.progress
        let day = progress.currentDay ?? 0
        let passage = plan.days[safe: day]?.label ?? ""
        let state = progress.startText(now: nav.today) ?? (progress.isDue(now: nav.today) ? passage : T("plans.doneToday"))
        return AdaptiveStack(spacing: 16) {
            Button { selectedID = e.planID } label: {
                VStack(alignment: .leading, spacing: 3) {
                    Text(plan.title).font(.body).foregroundStyle(Palette.ink)
                    Text("\(T("plan.dayOf", day + 1, plan.length)) · \(state)")
                        .font(.footnote).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    PlanBar(fraction: PlanStand.fraction(plan, done: Set(e.completedDays)), height: 6)
                        .padding(.vertical, 6)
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

    /// Der andere Weg bei Rückstand: Der Plan rückt nach. Die Zeile sagt, was dann heute dran ist; die Rückfrage, was es kostet.
    private func continueRow(_ e: PlanEnrollment) -> some View {
        let day = (e.progress.currentDay ?? 0) + 1
        let delay = e.progress.delay(now: nav.today)
        return Button { showCatchUp = true } label: { LineRow(title: T("plans.continueToday"), detail: T("plans.continueHint", day)) }
            .buttonStyle(.plain)
            .hairlineBelow()
            .confirmationDialog(T("plans.continueToday"), isPresented: $showCatchUp, titleVisibility: .visible) {
                Button(T("plans.continueToday")) {
                    e.catchUp(now: nav.today)
                    if context.keep() { Haptics.tap() }
                }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T(delay == 1 ? "plans.backlog1" : "plans.backlog", delay))
            }
    }

    // MARK: Fertige Pläne

    private var finishedList: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Leiser als der laufende Plan darüber.
            Text(T("plans.finished"))
                .font(.body.weight(.semibold))
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            ForEach(finished) { e in
                // Öffnet den fertigen Durchgang: ansehen, letzten Tag zurücknehmen oder noch einmal beginnen.
                Button { nav.plansPath.append(e.planID) } label: {
                    LineRow(title: e.plan?.title ?? e.planID,
                            detail: e.finishedAt?.text(Date.FormatStyle(date: .abbreviated, time: .omitted)))
                }
                .buttonStyle(.plain)
                .hairlineBelow()
            }
        }
    }

    private func open(_ plan: ReadingPlan, day: Int) {
        guard let next = PlanEnrollment.entry(plan, day: day, active.first { $0.planID == plan.id }) else { return }
        nav.open(next, plan: .init(planID: plan.id, day: day))
    }
}

/// Die laufende Woche eines Plans: höchstens sieben Tage, je Tag ein Blatt mit seiner Nummer unter dem Wochentag. Golden = gelesen, blau =
/// jetzt dran, blau umrandet = von früher offen; der heutige Wochentag ist schwarz. Tipp öffnet den Tag.
struct PlanWeek: View {
    let plan: ReadingPlan
    let progress: PlanProgress
    let overdue: Set<Int>
    let today: Date
    let onDay: (Int) -> Void

    nonisolated static let most = 7
    nonisolated private static let gap: CGFloat = 6

    /// Höhe eines Blatts: so hoch wie breit, wenn sieben nebeneinander zwischen die Seitenränder passen.
    nonisolated static func leafSide(screen width: CGFloat) -> CGFloat {
        (width - 2 * 24 - CGFloat(most - 1) * gap) / CGFloat(most)
    }

    /// Die sieben Tage um `day` (0-basiert), am Ende des Plans die letzten sieben: Die Reihe bleibt voll.
    static func days(length: Int, around day: Int) -> Range<Int> {
        guard length > 0 else { return 0..<0 }
        let first = min(max(0, day) / most * most, max(0, length - most))
        return first..<min(length, first + most)
    }

    /// Kalendertag, an dem ein Tag des Plans dran ist.
    static func date(of day: Int, start: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        let first = calendar.startOfDay(for: start)
        return calendar.date(byAdding: .day, value: day, to: first) ?? first
    }

    var body: some View {
        let shown = Self.days(length: plan.length, around: progress.currentDay ?? max(0, plan.length - 1))
        HStack(alignment: .bottom, spacing: Self.gap) {
            ForEach(plan.days[shown], id: \.index) { cell($0) }
        }
    }

    private func cell(_ day: PlanDay) -> some View {
        let isDone = progress.completed.contains(day.index)
        let isOpen = overdue.contains(day.index)
        let date = Self.date(of: day.index, start: progress.startDate)
        let isToday = Calendar.current.isDate(date, inSameDayAs: today)
        return Button { onDay(day.index) } label: {
            VStack(spacing: 5) {
                Text(date.text(.dateTime.weekday(.abbreviated)))
                    .font(.footnote.weight(isToday ? .semibold : .regular))
                    .foregroundStyle(isToday ? Palette.ink : Palette.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                LeafCell(text: "\(day.index + 1)", isDone: isDone, isCurrent: day.index == progress.currentDay, isOverdue: isOpen,
                         height: Self.leafSide(screen: UIScreen.main.bounds.width))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(T("plan.day", day.index + 1)), \(day.label)")
        .accessibilityValue(isDone ? T("week.read") : (isOpen ? T("plan.open") : ""))
        .accessibilityAddTraits(day.index == progress.currentDay ? .isSelected : [])
    }
}

/// Ruhiger Balken zum Stand eines Plans: golden = gelesen. Die Worte dazu stehen darüber.
struct PlanBar: View {
    let fraction: Double
    var height: CGFloat = 8

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.track)
                Capsule().fill(Palette.gold).frame(width: geo.size.width * CGFloat(min(1, max(0, fraction))))
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

/// Wann der Plan beginnt: heute (vorgewählt), an einem späteren Tag oder am nächsten 1. Januar. Frühere Tage gibt es nicht,
/// damit kein Plan mit Rückstand beginnt.
private struct PlanStartRow: View {
    @Binding var day: Date?

    var body: some View {
        let now = CoreClock.now
        let today = Calendar.current.startOfDay(for: now)
        let newYear = PlanProgress.nextNewYear(after: now)
        let newYearText: String = newYear.text(.dateTime.day().month(.wide))
        let selection = Binding<Date>(get: { day ?? now }, set: { day = $0 })
        AdaptiveStack(spacing: 12) {
            Text(T("plan.startDay")).font(.body).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            DatePicker(T("plan.startDay"), selection: selection, in: today..., displayedComponents: .date)
                .labelsHidden()
                .tint(Palette.accent)
                .frame(minHeight: 44)
            Button { day = newYear } label: { LinkLabel(newYearText).frame(minWidth: 44) }
                .buttonStyle(.plain)
                .accessibilityLabel(T("plan.startsOn", newYearText))
        }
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

/// Alle Pläne, die gerade nicht laufen und noch nicht fertig sind; jeder ein kleines Buch, so dick wie der Plan lang ist.
/// Oben eine Empfehlung für alle, die neu anfangen.
private struct PlanCatalogList: View {
    /// Noch läuft kein Plan: Die Empfehlung zeigt ihr Buch und beginnt mit einem Tipp.
    var isFirst = false
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query private var enrollments: [PlanEnrollment]
    @State private var showFinder = false
    /// Gewählter Starttag; `nil` = heute.
    @State private var startDay: Date?

    private var needsPlus: Bool {
        let active = enrollments.filter { $0.finishedAt == nil && $0.plan != nil }.count
        return FreeLimits.isReached(active, FreeLimits.activePlans, hasAccess: core.purchases.hasAccess)
    }

    var body: some View {
        let known = Set(enrollments.map(\.planID))
        let starter = PlanCatalog.starter(known: known)
        VStack(alignment: .leading, spacing: 0) {
            if needsPlus {
                // Gratis läuft ein Plan. Das steht hier einmal, bevor jemand einen zweiten antippt, nicht an jeder Zeile.
                Text(T("plans.freeNote"))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 8)
            }
            if let starter {
                if isFirst { firstPlan(starter) } else { starterRow(starter) }
            }
            // Auch später noch, solange es unbekannte Pläne gibt.
            if !isFirst || starter == nil, PlanCatalog.all.contains(where: { !known.contains($0.id) }) { findLink.padding(.top, 8) }
            SectionLabel(T("plans.more")).padding(.top, 28).padding(.bottom, 6)
            ForEach(PlanCatalog.byLength.filter { !known.contains($0.id) && $0.id != starter?.id }) { plan in row(plan) }
        }
        .sheet(isPresented: $showFinder) { finder.listTypeSize() }
        .onAppear {
            // Bildschirmfotos: `-showPlanFinder YES` (Fragen) und `-showFirstPlan YES` (Vorschlag).
            if isFirst, ShotArgs.once("showPlanFinder") || UserDefaults.standard.bool(forKey: "showFirstPlan") { showFinder = true }
        }
    }

    /// Das Buch des vorgeschlagenen Plans: je Tag ein Blatt mit seiner Nummer, Tag 1 ist blau. Tipp aufs Buch zeigt alle Tage.
    private func firstPlan(_ plan: ReadingPlan) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { nav.plansPath.append(plan.id) } label: {
                Group {
                    if plan.length <= BookLeaf.most {
                        BookPicture(leaves: plan.days.compactMap { day -> BookLeaf? in
                            day.chapters.first.map { BookLeaf(ref: $0, label: "\(day.index + 1)", state: day.index == 0 ? .now : .open) }
                        })
                        .padding(.horizontal, 20)
                    } else {
                        PlanBookPicture(leaves: PlanBook.leaves(length: plan.length, done: [], current: 0))
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, -24)
            .padding(.top, -14)
            .accessibilityElement(children: .ignore)
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel(T("plan.days"))
            SectionLabel(T("plans.starter")).padding(.top, 8)
            Text(plan.title).font(.title2.weight(.semibold)).foregroundStyle(Palette.ink).titleSize().padding(.top, 4)
            Text(plan.detail).font(.body).foregroundStyle(Palette.muted).padding(.top, 4)
            PlanStartRow(day: $startDay).padding(.top, 12)
            Button {
                context.insert(PlanEnrollment(planID: plan.id, startDate: startDay ?? CoreClock.now))
                if context.keep() { Haptics.success() }
            } label: { InkTitle(text: T("plan.start")) }
                .buttonStyle(.ink)
                .padding(.top, 8)
            // Freiwillig: drei Fragen, dann ein passender Plan und auf Wunsch die Erinnerung.
            findLink.padding(.top, 4)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var findLink: some View {
        Button { showFinder = true } label: { LinkLabel(T("plans.find")).frame(maxWidth: .infinity) }
            .buttonStyle(.plain)
            .accessibilityIdentifier("findPlan")
    }

    /// Beim ersten Mal mit Erinnerung und Vorschlagsseite. Danach öffnet sich der passende Plan: Dort beginnt er, und dort gilt die Gratis-Grenze.
    private var finder: PlanFinder {
        if isFirst && enrollments.isEmpty { return PlanFinder(onClose: { showFinder = false }) }
        return PlanFinder(onFound: { answers in
            showFinder = false
            nav.plansPath.append(AppRecipe.suggestedPlan(answers, known: Set(enrollments.map(\.planID))).id)
        }, onClose: { showFinder = false })
    }

    private func starterRow(_ plan: ReadingPlan) -> some View {
        Button { nav.plansPath.append(plan.id) } label: {
            VStack(alignment: .leading, spacing: 6) {
                SectionLabel(T("plans.starter"))
                HStack(spacing: 12) {
                    AdaptiveStack(spacing: 14) {
                        PlanThumb(days: plan.length)
                        Text(AppRecipe.keepLastWordsTogether(plan.title)).font(.title2.weight(.semibold)).foregroundStyle(Palette.ink).titleSize()
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    RowArrow()
                }
                Text(plan.detail).font(.body).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.leading)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private func row(_ plan: ReadingPlan) -> some View {
        Button { nav.plansPath.append(plan.id) } label: {
            HStack(spacing: 12) {
                AdaptiveStack(spacing: 14) {
                    PlanThumb(days: plan.length)
                    Text(AppRecipe.keepLastWordsTogether(plan.title)).font(.body).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                RowArrow()
            }
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .hairlineBelow()
    }
}

/// Der Plan als kleines geschlossenes Buch: je länger der Plan, desto dicker. Reine Zierde, die Tage stehen im Namen.
struct PlanThumb: View {
    let days: Int
    @Environment(\.colorScheme) private var colorScheme

    /// Je Planlänge liegt ein Bild bei (selbst gerechnet, 96 × 64 pt).
    nonisolated static func name(_ days: Int) -> String { "plan-\(days)" }

    var body: some View {
        if let image = BookImage.load(Self.name(days), night: colorScheme == .dark) {
            Image(uiImage: image)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: 84, height: 56)
                .accessibilityHidden(true)
        }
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
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Gewählter Starttag; `nil` = heute.
    @State private var startDay: Date?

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
                if enrollment != nil {
                    Text(progress?.startText(now: nav.today) ?? PlanStand.text(plan, done: done, current: progress?.currentDay))
                        .font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 14)
                    PlanBar(fraction: PlanStand.fraction(plan, done: done))
                        .padding(.top, 8)
                }
                // Neue Gestaltung: Die Woche mit Wochentagen steht hier statt auf „Pläne“.
                if let progress, LookVariant.shown(lookRaw) == .bold {
                    PlanWeek(plan: plan, progress: progress, overdue: openDays, today: nav.today) { open($0) }
                        .padding(.top, 16)
                }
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
                if let e = enrollment, e.finishedAt == nil { ReadingLog.stop(e, in: context) }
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
                Text(T("plan.finishedOn", finishedAt.text(Date.FormatStyle(date: .long, time: .omitted))))
            }
            if !needsPlus { PlanStartRow(day: $startDay) }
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
            ReadingLog.untick(day.chapters, in: context)
        } else {
            e.complete(day: day.index)
            guard ReadingLog.read(day.chapters, ticked: true, in: context) else { return }
            Achievements.evaluate(context: context, badges: badges)
        }
    }

    private func start() {
        if needsPlus {
            showPlus = true
            return
        }
        context.insert(PlanEnrollment(planID: plan.id, startDate: startDay ?? CoreClock.now))
        if context.keep() { Haptics.success() }
    }

    private func open(_ day: Int) {
        guard let next = PlanEnrollment.entry(plan, day: day, enrollment) else { return }
        nav.open(next, plan: .init(planID: plan.id, day: day))
    }
}

/// „Tag geschafft“: das Buch mit den goldenen Blättern des Tages, darunter die Schlagzeile, ein Vers zum Mitnehmen und was als
/// Nächstes kommt. „Fertig“ ist der Hauptknopf; eine Notiz ist freiwillig.
struct DayDoneView: View {
    let planID: String
    let day: Int
    /// Kapitel, mit dem der Tag fertig wurde: Sein Blatt wird hier vor den Augen golden.
    var last: ChapterRef?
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
    @State private var notSaved = false
    @State private var isGilded = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .largeTitle) private var headlineSize: CGFloat = 44
    @ScaledMetric(relativeTo: .title3) private var verseSize: CGFloat = 20
    @ScaledMetric(relativeTo: .body) private var bodySize: CGFloat = 17
    /// Platz für Schlagzeile, Vers und Verweis unter dem Bild.
    @ScaledMetric(relativeTo: .body) private var textRoom: CGFloat = 206
    @Environment(\.dynamicTypeSize) private var typeSize

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    private var plan: ReadingPlan? { PlanCatalog.plan(planID) }
    /// Der laufende Durchgang, sonst der zuletzt beendete. Nicht der mit dem spätesten Starttag: Wer einen Plan mit Beginn am 1. Januar schon
    /// vorher fertig liest und neu beginnt, bekäme sonst „Plan geschafft“ statt „Tag geschafft“.
    private var enrollment: PlanEnrollment? { PlanEnrollment.shown(planID, in: enrollments) }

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
                        // Der Knopf steht fest unten: So ist „Fertig“ auch auf dem kleinen iPhone immer ganz zu sehen.
                        next.padding(.top, 14)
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
        .bottomBar {
            // In großer Schrift bleibt der Knopf so groß wie vorher im Inhalt.
            doneButton
                .dynamicTypeSize(...(isLarge ? DynamicTypeSize.accessibility1 : DynamicTypeSize.xxxLarge))
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
        }
        .paperBackground()
        .plusPage($showPlus)
        .saveAlert($notSaved)
        .task {
            // Erst steht die Seite, dann wird das letzte Blatt golden. „Fertig“ geht jederzeit.
            try? await Task.sleep(nanoseconds: 450_000_000)
            isGilded = true
        }
    }

    /// Auf Bildschirmfotos und mit „Bewegung reduzieren“ gleich golden.
    private var isStill: Bool { reduceMotion || UserDefaults.standard.bool(forKey: "seedDemo") }

    /// Die Blätter des Tages: alle golden, nur das zuletzt gelesene ist bis zum großen Moment noch blau.
    nonisolated static func leaves(_ chapters: [ChapterRef], last: ChapterRef?, isGilded: Bool) -> [BookLeaf] {
        let waiting: ChapterRef? = isGilded ? nil : last
        return BookLeaf.day(chapters, now: waiting) { $0 != waiting }
    }

    private var dayLeaves: [BookLeaf] { Self.leaves(chapters, last: last, isGilded: isGilded || isStill) }

    private var chapters: [ChapterRef] { plan?.days[safe: day]?.chapters ?? [] }

    /// Fünf Psalmen haben ein eigenes großes Bild, jeder andere Tag das Buch mit seinen Blättern. Sehr große Schrift: immer das kleine
    /// ganze Buch, denn das große würde an der Statusleiste abgeschnitten.
    @ViewBuilder
    private func book(width: CGFloat, room: CGFloat) -> some View {
        if isLarge {
            BookPicture(leaves: dayLeaves, showsLabels: false)
                .frame(height: 210)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
        } else if chapters.count == 5, chapters.allSatisfy({ $0.book == "PSA" }) {
            RisingScene(name: "geschafft", size: CGSize(width: 393, height: 480), width: width, room: room + 13, lift: 14)
                .padding(.horizontal, -24)
                // Unten läuft das Bild weiß aus; dort ist Platz, oben fehlte sonst die Spitze des mittleren Blatts.
                .padding(.bottom, -24)
        } else {
            BookPicture(leaves: dayLeaves)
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
            let shown = Bible.lines(Bible.quote(text), book: ref.book, in: translation)
            Text(Bible.quoted(isLarge ? shown : AppRecipe.keepLastWordsTogether(shown)))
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
                .onChange(of: thought) { _, text in if let ref = takeaway { NoteDraft.keepThought(text, for: ref) } }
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
        m.changedAt = .now
        // Lässt sich der Gedanke nicht sichern, bleibt die Seite mit dem Text offen.
        guard context.keep(tells: false) else {
            notSaved = true
            return
        }
        NoteDraft.keepThought(nil, for: ref)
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

/// „Passenden Plan finden“: die drei Fragen des Kerns, danach der Vorschlag. Schließen geht jederzeit und ändert nichts.
struct PlanFinder: View {
    /// Gesetzt, wenn es schon Pläne gab: Dann fragt niemand nach der Erinnerung, und der Vorschlag öffnet sich als Plan.
    var onFound: ((OnboardingAnswers) -> Void)?
    let onClose: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var answers: OnboardingAnswers?

    private var questions: [OnboardingQuestion] {
        let all = onFound == nil ? AppRecipe.questions : AppRecipe.furtherQuestions
        return typeSize.isAccessibilitySize ? AppRecipe.withoutSymbols(all) : all
    }

    var body: some View {
        Group {
            if let answers {
                FirstPlanView(plan: AppRecipe.suggestedPlan(answers), onStart: { AppRecipe.applyReminder(answers) }, onContinue: onClose)
            } else {
                OnboardingFlow(questions: questions, minimumAge: nil, initial: OnboardingStore.load(), finishTitle: T("q.finish")) { result in
                    if let onFound { onFound(result) } else { withAnimation { answers = result } }
                }
            }
        }
        .sheetPage(T("plans.find"), onClose: onClose)
        .onAppear {
            if ShotArgs.once("showFirstPlan") { answers = OnboardingAnswers() }
        }
    }
}

/// Vorgeschlagener erster Plan, das Buch ist schon an seiner ersten Stelle aufgeschlagen.
struct FirstPlanView: View {
    let plan: ReadingPlan
    /// Läuft, bevor der Plan beginnt (merkt die gewählte Erinnerung). Wer sich nur umsieht, bekommt keine.
    var onStart: () -> Void = {}
    let onContinue: () -> Void
    @Environment(\.modelContext) private var context
    @Query private var enrollments: [PlanEnrollment]
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Gerade begonnen: Die Seite bleibt bis zum Wechsel, wie sie war.
    @State private var started = false
    @State private var notSaved = false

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
        .saveAlert($notSaved)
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
                    guard context.keep(tells: false) else {
                        started = false
                        notSaved = true
                        return
                    }
                }
                onStart()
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
