import SwiftUI
import PhotoCore

/// Prüfung: das Urteil und zwei kurze Zeilen (Schätzung und ihr Vorbehalt; vor der Hälfte der Fragen stattdessen das Belegte), die letzten
/// drei Übungsprüfungen als Fahrspuren vor und hinter der Ziellinie und die beiden Knöpfe. Alles Weitere steht hinter „So rechnen wir“.
struct ExamHomeView: View {
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var review: ExamRecord?
    @State private var showHow = false
    @State private var showAll = false

    private static let laneCount = 3
    /// Abstand über und unter den Fahrspuren.
    static let gap: CGFloat = 16

    private var big: Bool { typeSize.isAccessibilitySize }

    private var freeUsedUp: Bool {
        !core.purchases.hasAccess && store.data.openExam == nil && store.examsToday() >= FreeLimits.examsPerDay
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 12))
                    layout {
                        ScreenTitle(text: T("tab.exam")).layoutPriority(1)
                        if !big { Spacer(minLength: 0); howButton }
                    }
                    readiness.padding(.top, big ? 8 : 16)
                    if showHow, !big { how.padding(.top, 14) }
                }
                .padding(.horizontal, 24)
                if big {
                    // Sehr große Schrift: Urteil und Knopf zuerst, der Verlauf und die Rechnung darunter.
                    actions.padding(.top, 20)
                    results.padding(.top, 28)
                    VStack(alignment: .leading, spacing: 14) {
                        howButton
                        if showHow { how }
                    }
                    .padding(.horizontal, 24).padding(.top, 20)
                } else {
                    results.padding(.top, Self.gap)
                    actions.padding(.top, Self.gap)
                }
            }
            .padding(.top, ScreenTitle.top).padding(.bottom, 32)
        }
        .shotScroll()
        .sheet(item: $review) { r in
            ExamResultView(record: r, before: nil) { review = nil }
                .asphalt().environment(store).environment(nav).environment(core)
        }
        .sheet(isPresented: $showAll) { allExams }
    }

    /// Was das Urteil empfiehlt, dann die Übungsprüfung.
    private var actions: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let focus {
                LaneButton(title: T("exam.practice", T(focus.titleKey))) {
                    nav.practice(store.topicRound(focus), kind: .topic(focus), store: store)
                }
            }
            button
            Text(Self.note(store, hasAccess: core.purchases.hasAccess))
                .font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 24)
    }

    /// Eigene Fragen und, ohne Vollversion, wie viele Übungsprüfungen heute noch frei sind.
    static func note(_ store: LearningStore, hasAccess: Bool, now: Date = .now) -> String {
        let own = T("exam.own", store.examRules.count)
        guard !hasAccess, store.data.openExam == nil else { return own }
        let left = FreeLimits.examsPerDay - store.examsToday(now: now)
        return left > 0 ? own + ". " + T("exam.freeLeft", left) + "." : T("exam.freeUsed")
    }

    private var howButton: some View {
        Button { withAnimation(.easeOut(duration: 0.2)) { showHow.toggle() } } label: {
            Text(showHow ? T("topics.less") : T("exam.how")).font(AppFont.text(15, weight: .semibold)).foregroundStyle(Palette.ink)
                .lineLimit(big ? 3 : 1).minimumScaleFactor(0.7)
                .padding(.horizontal, 16).padding(.vertical, 8).frame(minHeight: 44)
                .background(Palette.card, in: Capsule()).contentShape(Capsule())
        }
        .buttonStyle(QuietPress())
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var how: some View {
        let rules = store.examRules
        var lines = Self.statement(store).behind
        if let focus { lines.append(T("exam.shakiest", T(focus.titleKey))) }
        if store.hasEstimate {
            let r = store.readiness
            lines.append(T("exam.basis", r.answers) + " " + T("today.certainty", T("certainty.\(r.confidence)")) + ".")
            lines.append(T("exam.method"))
        }
        lines.append(T("exam.rules", rules.count, rules.maxPoints))
        lines.append(T("exam.fiveRule"))
        if !showsNewRules { lines.append(T("exam.stand")) }
        lines.append(T("exam.timeNote", rules.minutes))
        return VStack(alignment: .leading, spacing: 8) {
            ForEach(lines, id: \.self) { l in
                Text(l).font(AppFont.text(15)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Prüfungsreife

    /// Liegt der eigene Termin nach der geplanten Regeländerung, steht der Hinweis offen da, sonst nur unter „So rechnen wir“.
    private var showsNewRules: Bool { ExamRules.mayChange(by: store.data.examDate) }

    private var level: Readiness.Level {
        let r = store.readiness
        return Readiness.level(low: r.low, high: r.high)
    }

    /// Womit man jetzt am besten anfängt. nil = es gibt noch keine Schätzung, es sieht gut aus, nichts ist unsicher oder eine
    /// angefangene Prüfung wartet (ihre Zeit läuft, darum geht sie vor).
    private var focus: Topic? {
        guard !store.data.exams.isEmpty, store.data.openExam == nil, !store.hasEstimate || level != .good else { return nil }
        return store.mostShaky
    }

    private var readiness: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(store.hasEstimate ? T("exam.level.\(level.rawValue)") : T("today.noEstimate"))
                .font(AppFont.number(28)).tracking(-0.6).foregroundStyle(Palette.ink)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            // Zwei kurze Zeilen. Der Vorbehalt steht immer offen neben den Prozenten; was am unsichersten ist, sagt der Knopf darunter.
            let s = Self.statement(store)
            VStack(alignment: .leading, spacing: 3) {
                Text(s.main).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                ForEach(s.below, id: \.self) { Text($0).font(AppFont.text(13, relativeTo: .footnote)).foregroundStyle(Palette.muted) }
                if showsNewRules { Text(T("exam.stand")).font(AppFont.body).foregroundStyle(Palette.ink).padding(.top, 6) }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    struct Statement: Equatable {
        let main: String
        let caveat: String?
        let facts: String?
        /// Offen unter dem ersten Satz: der Vorbehalt, ohne Schätzung das Belegte.
        var below: [String] { [caveat ?? facts].compactMap { $0 } }
        /// Hinter „So rechnen wir“: das Belegte, sobald eine Schätzung da ist.
        var behind: [String] { caveat == nil ? [] : [facts].compactMap { $0 } }
    }

    /// Prozente stehen nur da, wenn genug Fragen gesehen sind, und dann immer mit dem Vorbehalt daneben.
    static func statement(_ store: LearningStore) -> Statement {
        let facts = store.seenCount == 0 ? nil : [
            T("exam.seen", store.seenCount, store.bank.count), T("exam.topicsDone", store.practisedTopics, Topic.allCases.count),
            T("exam.lastWrong", store.counts[.shaky] ?? 0)
        ].joined(separator: ", ") + "."
        if store.hasEstimate {
            let r = store.readiness
            return Statement(main: T("exam.readiness", r.low, r.high) + ".", caveat: T("today.estimateNote"), facts: facts)
        }
        let main = store.data.exams.isEmpty ? T("today.noEstimateText") : T("exam.needMore", store.estimateNeeds)
        return Statement(main: main, caveat: nil, facts: facts)
    }

    // MARK: Bisherige Prüfungen

    private var results: some View {
        let last = Array(store.data.exams.suffix(Self.laneCount))
        return VStack(alignment: .leading, spacing: 0) {
            if big, last.isEmpty {
                EmptyView()
            } else if big {
                // Sehr große Schrift: Zeilen untereinander, die Spuren wären zu eng.
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("exam.lanes")).font(AppFont.section).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                    ForEach(last.reversed()) { e in
                        examRow(e) { review = e }
                        StopLine()
                    }
                }
                .padding(.horizontal, 24)
            } else {
                let limits = Set(last.map(\.rules.maxPoints))
                ExamLanes(lanes: last.map { ExamLanes.Lane($0) },
                          limit: last.isEmpty ? store.examRules.maxPoints : limits.count == 1 ? limits.first : nil) { id in
                    review = store.data.exams.first { $0.id == id }
                }
            }
            VStack(alignment: .leading, spacing: 0) {
                // Nur wenn es vorkommt: Dieses Auto hält vor der Linie, obwohl seine Punkte gereicht hätten.
                if !big, last.contains(where: { $0.failedByFives }) {
                    Text(T("exam.fiveNote")).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if store.data.exams.count > Self.laneCount {
                    UnderlineButton(title: T("exam.all", store.data.exams.count)) { showAll = true }
                }
            }
            .padding(.horizontal, 24)
        }
    }

    private var allExams: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(T("exam.history")).font(AppFont.head(26)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                    Spacer()
                    IconButton(symbol: "xmark", label: T("common.close")) { showAll = false }
                }
                ForEach(store.data.exams.reversed()) { e in
                    examRow(e) {
                        showAll = false
                        // Erst schließen, dann öffnen: Zwei Fenster gleichzeitig zeigt iOS nicht.
                        Task { try? await Task.sleep(nanoseconds: 450_000_000); review = e }
                    }
                    StopLine()
                }
            }
            .padding(24)
        }
        .asphalt()
        .presentationDragIndicator(.visible)
    }

    private func examRow(_ e: ExamRecord, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if big {
                    Text(verbatim: "\(e.errorPoints)").font(e.passed ? AppFont.head(34) : AppFont.number(34)).foregroundStyle(Palette.ink)
                        .frame(minWidth: 64, alignment: .leading)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(RoadText.glued(e.date.formatted(Date.FormatStyle.app.day().month(big ? .abbreviated : .wide))))
                        .font(AppFont.text(17)).foregroundStyle(Palette.ink)
                    Text(big ? (e.passed ? T("exam.passedShort") : T("exam.failedShort")) : (e.passed ? T("exam.passedShort") : T("exam.failedShort")) + ", " + T("result.ruler.a11y", e.errorPoints, e.rules.maxPoints))
                        .font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                }
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Chevron()
            }
            // Sehr große Schrift: Zahl, Tag und Urteil bleiben in einer Zeile zusammen.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.vertical, 12).contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ExamLanes.Lane(e).spoken)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: Start

    @ViewBuilder private var button: some View {
        if store.data.openExam != nil {
            LaneButton(title: T("exam.resume")) { nav.resumeExam(store) }
        } else {
            LaneButton(title: T("exam.start"), filled: focus == nil) {
                if freeUsedUp { nav.paywall = true; return }
                nav.session = Session(kind: .exam(store.startExam()), questions: [])
            }
        }
    }
}

/// Laufende Übungsprüfung: vor und zurück, Fragen markieren, Übersicht, jederzeit abgeben, Abgabe am Ende der Übungszeit.
/// Jede Änderung wird sofort gespeichert.
struct ExamRunView: View {
    let onSubmit: (_ draft: ExamDraft, _ timeUp: Bool) -> Void
    @State private var draft: ExamDraft
    @State private var questions: [Question] = []
    @State private var numberText = ""
    @State private var showOverview = false
    @State private var notice: Notice?
    @State private var submitted = false
    @FocusState private var typing: Bool
    @Environment(LearningStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    init(draft: ExamDraft, onSubmit: @escaping (_ draft: ExamDraft, _ timeUp: Bool) -> Void) {
        _draft = State(initialValue: draft)
        self.onSubmit = onSubmit
    }

    private var q: Question? { questions.indices.contains(draft.index) ? questions[draft.index] : nil }

    var body: some View {
        VStack(spacing: 0) {
            header
            if let q {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        QuestionBody(question: q, selected: selection(q), number: $numberText, focus: $typing)
                        let marked = draft.marked.contains(q.id)
                        Button { draft.toggleMark(q.id) } label: {
                            Label(marked ? T("exam.unmark") : T("exam.mark"), systemImage: marked ? "flag.fill" : "flag")
                                .font(AppFont.small).foregroundStyle(Palette.ink).frame(minHeight: 44).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain).padding(.horizontal, 24)
                    }
                    .padding(.bottom, 28)
                }
                .scrollDismissesKeyboard(.interactively)
                .id(q.id)
                footer
            } else { Spacer() }
        }
        .asphalt()
        .onAppear {
            questions = draft.questions(from: store.bank)
            showNumber()
            if UserDefaults.standard.string(forKey: "shotOpen") == "overview" { prepareOverviewShot() }
        }
        // Sprache gewechselt: gleiche Fragen in gleicher Reihenfolge, Antworten bleiben.
        .onChange(of: store.bank) { _, bank in questions = draft.questions(from: bank) }
        .onChange(of: draft) { _, d in if !submitted { store.saveExam(d) } }
        .onChange(of: draft.index) { _, _ in typing = false; showNumber() }
        .onChange(of: numberText) { _, t in
            if let q, q.isNumber { draft.setNumber(QuestionBody.parse(t), in: q.id) }
        }
        .task {
            while !Task.isCancelled, !submitted {
                if draft.isTimeUp(now: .now) { submit(timeUp: true); return }
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
        }
        .sheet(isPresented: $showOverview) { overview }
        .notice($notice)
    }

    private func askQuit() {
        typing = false
        notice = Notice(title: T("exam.quit.title"), text: Self.quitText(draft, limited: store.practiceLimit != nil), actions: [
            .init(title: T("exam.quit.later")) { dismiss() },
            .init(title: T("exam.quit.discard"), weight: .danger) { submitted = true; store.discardExam(draft); dismiss() }
        ])
    }

    /// Gratis zählt die begonnene Prüfung für ihren Starttag; das steht da, bevor jemand sie verwirft. Eine von gestern kostet heute nichts.
    static func quitText(_ draft: ExamDraft, limited: Bool, now: Date = .now) -> String {
        let used = limited && draft.answeredCount > 0 && Calendar.current.isDate(draft.start, inSameDayAs: now)
        return T("exam.quit.msg") + (used ? " " + T("exam.quit.free") : "")
    }

    private func askSubmit() {
        typing = false
        let text = draft.openCount > 0 ? T("exam.submit.open", draft.openCount) : T("quiz.submit.msg", questions.count)
        notice = Notice(title: T("quiz.submit.title"), text: text, actions: [.init(title: T("quiz.submitExam")) { submit(timeUp: false) }])
    }

    private func submit(timeUp: Bool) {
        guard !submitted else { return }
        submitted = true
        showOverview = false
        notice = nil
        onSubmit(draft, timeUp)
    }

    private func selection(_ q: Question) -> Binding<Set<Int>> {
        Binding {
            let picks = draft.answer(q.id).picks
            return Set(q.answers.indices.filter { picks.contains(q.answers[$0].origin ?? $0) })
        } set: { new in
            let old = draft.answer(q.id).picks
            for i in q.answers.indices {
                let origin = q.answers[i].origin ?? i
                if new.contains(i) != old.contains(origin) { draft.toggle(origin, in: q.id) }
            }
        }
    }

    private func showNumber() {
        guard let q, q.isNumber else { numberText = ""; return }
        numberText = draft.answer(q.id).number.map { $0.formatted(.number.grouping(.never).locale(AppLang.locale)) } ?? ""
    }

    // MARK: Teile

    /// Die Uhr läuft im Kopf mit; in den letzten fünf Minuten ist sie rot.
    private var header: some View {
        TimelineView(.periodic(from: .now, by: 1)) { t in
            let left = draft.secondsLeft(now: t.date)
            QuestionHeader(index: draft.index, total: draft.questionIDs.count,
                           detail: T("quiz.minutesLeft", (left + 59) / 60),
                           detailColor: left <= 300 ? Palette.bad : Palette.muted,
                           done: draft.answeredCount, closeLabel: T("exam.quit.title"), onClose: askQuit) {
                LanguageSwitch()
                IconButton(symbol: "square.grid.2x2", label: T("exam.overview")) { typing = false; showOverview = true }
            }
        }
    }

    private var footer: some View {
        let last = draft.index + 1 >= draft.questionIDs.count
        return HStack(spacing: 12) {
            Button { draft.go(to: draft.index - 1) } label: {
                Image(systemName: "arrow.left").font(.system(size: 18)).foregroundStyle(Palette.ink)
                    .frame(width: 60, height: 60).overlay(Circle().stroke(Palette.outline, lineWidth: 1)).contentShape(Circle())
            }
            .buttonStyle(.plain).accessibilityLabel(T("exam.back"))
            .disabled(draft.index == 0).opacity(draft.index == 0 ? 0.35 : 1)
            LaneButton(title: last ? T("quiz.submitExam") : T("quiz.next"), systemImage: last ? "checkmark" : "arrow.right") {
                if last { askSubmit() } else { draft.go(to: draft.index + 1) }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .padding(.horizontal, 24).padding(.vertical, 10)
        .fixedFooter()
    }

    private var overview: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(T("exam.overview")).font(AppFont.head(26)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                    Spacer()
                    IconButton(symbol: "xmark", label: T("common.close")) { showOverview = false }
                }
                Text(T("exam.overview.sub", draft.answeredCount, draft.openCount, draft.marked.count))
                    .font(AppFont.body).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 52), spacing: 10)], spacing: 10) {
                    ForEach(Array(draft.questionIDs.enumerated()), id: \.element) { i, id in cell(i, id) }
                }
                .padding(.top, 20)
                LaneButton(title: T("quiz.submitExam"), systemImage: "checkmark") {
                    showOverview = false
                    // Erst schließen, dann nachfragen: Zwei Fenster gleichzeitig zeigt iOS nicht.
                    Task { try? await Task.sleep(nanoseconds: 450_000_000); askSubmit() }
                }
                .padding(.top, 28)
            }
            .padding(24)
        }
        .asphalt()
        .presentationDragIndicator(.visible)
    }

    private func cell(_ i: Int, _ id: String) -> some View {
        let done = !draft.answer(id).isEmpty, marked = draft.marked.contains(id)
        return Button { draft.go(to: i); showOverview = false } label: {
            Text("\(i + 1)").font(AppFont.bodyBold).foregroundStyle(done ? Palette.onAccent : Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(done ? Palette.accent : Palette.bg, in: RoundedRectangle(cornerRadius: Radius.small))
                .overlay(RoundedRectangle(cornerRadius: Radius.small).stroke(done ? .clear : Palette.outline, lineWidth: 1))
                .overlay(alignment: .topTrailing) {
                    if marked {
                        Image(systemName: "flag.fill").font(.system(size: 11)).foregroundStyle(Palette.ink)
                            .padding(5).background(Palette.bg, in: Circle())
                            .overlay(Circle().strokeBorder(Palette.outline, lineWidth: 1)).offset(x: 6, y: -6)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(cellLabel(i, done: done, marked: marked))
    }

    private func cellLabel(_ i: Int, done: Bool, marked: Bool) -> String {
        var parts = [T("exam.question", i + 1, draft.questionIDs.count), done ? T("exam.state.answered") : T("exam.state.open")]
        if marked { parts.append(T("exam.state.marked")) }
        return parts.joined(separator: ", ")
    }

    /// Nur für automatische Bildschirmfotos: Übersicht mit einigen Antworten.
    private func prepareOverviewShot() {
        for (i, q) in questions.enumerated() where i < 19 && i != 6 {
            if draft.answer(q.id).isEmpty { if q.isNumber { draft.setNumber(q.number, in: q.id) } else { draft.toggle(0, in: q.id) } }
            if i == 3 || i == 11 { draft.marked.insert(q.id) }
        }
        showOverview = true
    }
}

/// Ergebnis einer Übungsprüfung: bestanden oder nicht, die Fehlerpunkte als Auto vor oder hinter der Ziellinie und jede falsche
/// Frage mit eigener und richtiger Antwort. Dieselbe Seite öffnet sich auch aus dem Verlauf.
struct ExamResultView: View {
    let record: ExamRecord
    let before: Readiness.Estimate?
    let onDone: () -> Void
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let wrong = record.wrong(in: store.bank).sorted { $0.points > $1.points }
        let isLatest = store.data.exams.last?.id == record.id
        VStack(spacing: 0) {
            HStack { IconButton(symbol: "xmark", label: T("common.close"), action: onDone); Spacer(minLength: 0) }
                .padding(.horizontal, 24).padding(.top, 12).padding(.bottom, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(T("result.kicker", RoadText.glued(record.date.formatted(Date.FormatStyle.app.day().month(.wide)))))
                            .font(AppFont.body).foregroundStyle(Palette.muted)
                        Text(record.passed ? T("result.passed") : T("result.failed"))
                            .font(AppFont.number(40)).tracking(-1.2).foregroundStyle(Palette.ink)
                            .dynamicTypeSize(...DynamicTypeSize.accessibility1).lineLimit(typeSize.isAccessibilitySize ? 2 : 1).minimumScaleFactor(0.6)
                            .padding(.top, 2).accessibilityAddTraits(.isHeader)
                        Text(Self.summary(record)).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 6)
                        if record.timeUp == true {
                            Text(T("exam.timeUp")).font(AppFont.body).foregroundStyle(Palette.warn)
                                .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                        }
                    }
                    .padding(.horizontal, 24)
                    ResultLane(lane: ExamLanes.Lane(record)).padding(.top, 16)
                    details(wrong, isLatest: isLatest).padding(.horizontal, 24)
                }
                .padding(.bottom, 36)
            }
            .shotScroll()
            footer(wrong)
        }
    }

    private func footer(_ wrong: [Question]) -> some View {
        Group {
            if wrong.isEmpty {
                LaneButton(title: T("common.done"), systemImage: "checkmark", action: onDone)
            } else {
                LaneButton(title: T("result.practice", wrong.count)) {
                    if nav.session == nil {
                        // Aus dem Verlauf (Blatt): erst schließen, dann starten.
                        onDone()
                        Task { try? await Task.sleep(nanoseconds: 500_000_000); nav.practice(wrong, store: store) }
                    } else {
                        nav.practice(wrong, store: store)
                    }
                }
            }
        }
        .padding(.horizontal, 24).padding(.vertical, 10)
        .fixedFooter()
    }

    @ViewBuilder private func details(_ wrong: [Question], isLatest: Bool) -> some View {
        if record.questionIDs == nil {
            Text(T("result.noDetail")).font(AppFont.body).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 28)
        } else if wrong.isEmpty {
            Text(T("result.noMistakes")).font(AppFont.text(17)).foregroundStyle(Palette.ink).padding(.top, 28)
        } else {
            Text(T("result.cost")).font(AppFont.section).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader).padding(.top, 24)
            // Gleich unter der Überschrift, wie nach einer Etappe: Am Seitenende stand der Satz halb am Fuß.
            if isLatest, wrong.contains(where: { !(record.answers?[$0.id] ?? ExamAnswer()).isEmpty }) {
                Text(T("result.back")).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 2)
            }
            ForEach(wrong) { q in
                MistakeRow(question: q, answer: record.answers?[q.id] ?? ExamAnswer())
                StopLine()
            }
        }
        // Nur der Vergleich mit vorher ist hier neu; der Stand selbst steht auf „Prüfung“.
        if isLatest, let before, store.hasEstimate {
            let now = store.readiness
            Text(T("result.readiness", now.low, now.high, before.low, before.high) + ". " + T("today.estimateNote")).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
        }
    }

    /// Ein Satz zum Ergebnis. Zwei falsche Fragen mit 5 Punkten heißen nicht bestanden, auch wenn die Punkte noch erlaubt wären.
    static func summary(_ record: ExamRecord) -> String {
        let limit = record.rules.maxPoints
        if record.passed { return T(limit - record.errorPoints <= 2 ? "result.tight" : "result.ok", record.errorPoints, limit) }
        return record.failedByFives ? T("result.twoFives", record.errorPoints) : T("result.tooMany", record.errorPoints, limit)
    }
}

/// Eine falsche Frage mit Thema und Fehlerpunkten; Antippen zeigt, was angekreuzt war, was richtig ist, Zeichen und Begründung.
struct MistakeRow: View {
    enum Kind: Equatable { case wrong, right, missed }
    struct Line: Equatable {
        let text: String
        let kind: Kind
        /// Zeichen und Farbe wie in der Übung.
        var outcome: AnswerRow.Outcome {
            switch kind {
            case .wrong: .wrong
            case .right: .right
            case .missed: .missed
            }
        }
    }

    let question: Question
    let answer: ExamAnswer
    @State private var open = false

    var body: some View {
        Button { withAnimation(.easeOut(duration: 0.2)) { open.toggle() } } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text(question.text).font(AppFont.text(16, weight: .semibold)).foregroundStyle(Palette.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Chevron(symbol: Self.arrow(open: open))
                }
                Text(Self.detail(question)).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                if open {
                    ForEach(Array(Self.lines(question, answer).enumerated()), id: \.offset) { _, l in line(l) }
                    if let sign = question.sign { SignView(number: sign, size: 72).padding(.top, 4) }
                    Text(question.explanation).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                }
            }
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 16).contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    private func line(_ l: Line) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: AnswerBox.symbol(l.outcome, chosen: true) ?? "checkmark").font(.system(size: 13, weight: .bold))
                .foregroundStyle(AnswerBox.color(l.outcome)).frame(width: 18)
                .accessibilityLabel(l.kind == .wrong ? T("result.own") : T("result.solution"))
            VStack(alignment: .leading, spacing: 0) {
                Text(l.text).font(AppFont.body).foregroundStyle(l.kind == .wrong ? Palette.muted : Palette.ink)
                if l.kind == .missed {
                    Text(T("quiz.state.missed")).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.warn)
                }
            }
        }
    }

    /// Pfeil nach unten = hier geht es auf, nach oben = hier geht es zu.
    static func arrow(open: Bool) -> String { open ? "chevron.up" : "chevron.down" }

    /// „Eignung, 5 Fehlerpunkte“, immer zu sehen.
    static func detail(_ q: Question) -> String { T("result.mistake", topic(q), q.points) }

    /// Thema der Frage; die Ladentexte versprechen es je Fehler.
    static func topic(_ q: Question) -> String { T(q.topic.titleKey) }

    /// Falsch Angekreuztes, dann alles Richtige; Übersehenes nur vermerkt, wenn ein Teil schon richtig war.
    static func lines(_ q: Question, _ a: ExamAnswer) -> [Line] {
        if let n = q.number {
            let own = a.number.map { number($0, q.unit) } ?? T("result.unanswered")
            return [Line(text: own, kind: .wrong), Line(text: number(n, q.unit), kind: .right)]
        }
        let all = q.answers.enumerated().map { (answer: $1, picked: a.picks.contains($1.origin ?? $0)) }
        let wrong = a.isEmpty ? [Line(text: T("result.unanswered"), kind: .wrong)]
            : all.filter { $0.picked && !$0.answer.correct }.map { Line(text: $0.answer.text, kind: .wrong) }
        let partly = all.contains { $0.picked && $0.answer.correct }
        let right = all.filter { $0.answer.correct }.map { Line(text: $0.answer.text, kind: partly && !$0.picked ? .missed : .right) }
        return wrong + right
    }

    private static func number(_ n: Double, _ unit: String?) -> String {
        [n.formatted(.number.locale(AppLang.locale)), unit ?? ""].filter { !$0.isEmpty }.joined(separator: " ")
    }
}
