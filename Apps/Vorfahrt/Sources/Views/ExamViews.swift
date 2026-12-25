import SwiftUI
import PhotoCore

/// Prüfung: oben die Prüfungsreife als Spanne (nach der ersten Übungsprüfung) mit einem Satz, was am meisten fehlt,
/// dann Start und Verlauf. Rechenweg und Regeln stehen hinter „So rechnen wir“.
struct ExamHomeView: View {
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @State private var review: ExamRecord?
    @State private var showHow = false

    private var freeUsedUp: Bool {
        !core.purchases.hasAccess && store.data.openExam == nil && store.examsToday() >= FreeLimits.examsPerDay
    }

    var body: some View {
        let rules = store.examRules
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenTitle(text: T("tab.exam"))
                readiness.padding(.top, 20)
                UnderlineButton(title: showHow ? T("topics.less") : T("exam.how")) {
                    withAnimation(.easeOut(duration: 0.2)) { showHow.toggle() }
                }
                .padding(.top, 4)
                if showHow { how.padding(.bottom, 8) }
                button.padding(.top, 12)
                Text(freeUsedUp ? T("exam.freeUsed") : T("exam.rules", rules.count, rules.maxPoints, rules.minutes))
                    .font(AppFont.small).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 12)
                Text(T("exam.history")).font(AppFont.section).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader).padding(.top, 34).padding(.bottom, 4)
                if store.data.exams.isEmpty {
                    Text(T("exam.none")).font(AppFont.body).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 4)
                }
                ForEach(store.data.exams.reversed()) { e in
                    historyRow(e)
                    StopLine()
                }
            }
            .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 32)
        }
        .shotScroll()
        .sheet(item: $review) { r in
            ExamResultView(record: r, before: nil) { review = nil }
                .asphalt().environment(store).environment(nav).environment(core)
        }
    }

    private var how: some View {
        var lines: [String] = []
        if !store.data.exams.isEmpty {
            let r = store.readiness
            lines.append(T("exam.basis", r.answers) + " " + T("today.certainty", T("certainty.\(r.confidence)")) + ".")
            lines.append(T("today.estimateNote"))
        }
        lines.append(T("exam.fiveRule"))
        lines.append(T("exam.timeNote"))
        return VStack(alignment: .leading, spacing: 8) {
            ForEach(lines, id: \.self) { l in
                Text(l).font(AppFont.text(15)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Prüfungsreife

    @ViewBuilder private var readiness: some View {
        if store.data.exams.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("today.noEstimate")).font(AppFont.head(24)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("today.noEstimateText")).font(AppFont.body).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else {
            let r = store.readiness
            VStack(alignment: .leading, spacing: 0) {
                Text(T("exam.readiness")).font(AppFont.body).foregroundStyle(Palette.muted)
                Text("\(r.low)–\(r.high) %").font(AppFont.number(60)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .accessibilityLabel(T("today.range.a11y", r.low, r.high))
                RangeBar(low: r.low, high: r.high).padding(.top, 6)
                Text(r.weakest.map { T("exam.next", T($0.titleKey)) } ?? T("today.reason.none"))
                    .font(AppFont.text(18)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 14)
            }
        }
    }

    // MARK: Start und Verlauf

    @ViewBuilder private var button: some View {
        if let open = store.data.openExam {
            LaneButton(title: T("exam.resume")) {
                if let expired = store.submitExpiredExam() { nav.finished = expired; return }
                guard store.data.openExam != nil else { return }
                nav.session = Session(kind: .exam(open), questions: [])
            }
        } else {
            LaneButton(title: T("exam.start")) {
                if freeUsedUp { nav.paywall = true; return }
                nav.session = Session(kind: .exam(store.startExam()), questions: [])
            }
        }
    }

    private func historyRow(_ e: ExamRecord) -> some View {
        Button { review = e } label: {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(e.passed ? T("exam.passedShort") : T("exam.failedShort"))
                        .font(AppFont.bodyBold).foregroundStyle(e.passed ? Palette.ok : Palette.bad)
                    Text(e.date.formatted(.dateTime.day().month().hour().minute().locale(AppLang.locale)))
                        .font(AppFont.small).foregroundStyle(Palette.muted)
                }
                Spacer(minLength: 8)
                Text(T("exam.points", e.errorPoints)).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                Chevron()
            }
            .padding(.vertical, 12).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Spanne auf einem Stück Straße, die Enden heißen 0 und 100.
struct RangeBar: View {
    let low: Int
    let high: Int
    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                let w = geo.size.width - 20
                ZStack(alignment: .leading) {
                    Capsule().fill(Palette.asphalt)
                    Capsule().fill(Palette.marker).frame(width: max(6, w * CGFloat(high - low) / 100), height: 6)
                        .offset(x: 10 + w * CGFloat(low) / 100)
                }
            }
            .frame(height: 20)
            HStack {
                Text(verbatim: "0")
                Spacer()
                Text(verbatim: "100")
            }
            .font(AppFont.small).foregroundStyle(Palette.muted)
        }
        .accessibilityHidden(true)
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
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 24).padding(.top, 20).padding(.bottom, 28)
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
        notice = Notice(title: T("exam.quit.title"), text: T("exam.quit.msg"), actions: [
            .init(title: T("exam.quit.later")) { dismiss() },
            .init(title: T("exam.quit.discard"), weight: .danger) { submitted = true; store.saveExam(nil); dismiss() }
        ])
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
            let points = q.map { " · \($0.points)\u{00A0}" + T("quiz.points") } ?? ""
            QuestionHeader(index: draft.index, total: draft.questionIDs.count,
                           detail: T("quiz.minutesLeft", (left + 59) / 60) + points,
                           detailColor: left <= 300 ? Palette.bad : Palette.muted,
                           done: draft.answeredCount, closeLabel: T("exam.quit.title"), onClose: askQuit) {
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
        .softFooter()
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
                        Image(systemName: "flag.fill").font(.system(size: 11)).foregroundStyle(Palette.signInk)
                            .padding(5).background(Palette.marker, in: Circle()).offset(x: 6, y: -6)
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

/// Ergebnis einer Übungsprüfung: bestanden oder nicht, Fehlerpunkte auf einem Lineal mit Grenze, jede falsche Frage mit eigener
/// und richtiger Antwort. Dieselbe Seite öffnet sich auch aus dem Verlauf.
struct ExamResultView: View {
    let record: ExamRecord
    let before: Readiness.Estimate?
    let onDone: () -> Void
    @Environment(LearningStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav

    var body: some View {
        let wrong = record.wrong(in: store.bank).sorted { $0.points > $1.points }
        let isLatest = store.data.exams.last?.id == record.id
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("result.kicker", record.date.formatted(.dateTime.day().month().locale(AppLang.locale)), record.questionIDs?.count ?? record.rules.count))
                        .font(AppFont.body).foregroundStyle(Palette.muted).padding(.top, 28)
                    Text(record.passed ? T("result.passed") : T("result.failed"))
                        .font(AppFont.head(40, relativeTo: .largeTitle)).foregroundStyle(record.passed ? Palette.ok : Palette.bad)
                        .minimumScaleFactor(0.6).padding(.top, 6).accessibilityAddTraits(.isHeader)
                    Text(summary(wrong)).font(AppFont.text(18)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                    if record.timeUp == true {
                        Text(T("exam.timeUp")).font(AppFont.body).foregroundStyle(Palette.warn)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                    }
                    PointsRuler(points: record.errorPoints, limit: record.rules.maxPoints).padding(.top, 24)
                    if isLatest {
                        Text(readinessLine(store.readiness)).font(AppFont.body).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 18)
                    }
                    details(wrong, isLatest: isLatest)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24).padding(.bottom, 28)
            }
            VStack(spacing: 4) {
                if !wrong.isEmpty {
                    LaneButton(title: T("result.practice", wrong.count)) {
                        if nav.session == nil {
                            // Aus dem Verlauf (Blatt): erst schließen, dann starten.
                            onDone()
                            Task { try? await Task.sleep(nanoseconds: 500_000_000); nav.practice(wrong, store: store) }
                        } else {
                            nav.practice(wrong, store: store)
                        }
                    }
                    UnderlineButton(title: T("common.done"), action: onDone)
                } else {
                    LaneButton(title: T("common.done"), systemImage: "checkmark", action: onDone)
                }
            }
            .padding(.horizontal, 24).padding(.vertical, 10)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .softFooter()
        }
    }

    @ViewBuilder private func details(_ wrong: [Question], isLatest: Bool) -> some View {
        if record.questionIDs == nil {
            Text(T("result.noDetail")).font(AppFont.body).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 24)
        } else if wrong.isEmpty {
            Text(T("result.noMistakes")).font(AppFont.body).foregroundStyle(Palette.ink).padding(.top, 24)
        } else {
            Text(T("result.cost")).font(AppFont.section).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader).padding(.top, 32)
            if isLatest, wrong.contains(where: { !(record.answers?[$0.id] ?? ExamAnswer()).isEmpty }) {
                Text(T("result.back")).font(AppFont.small).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 4)
            }
            ForEach(wrong) { q in
                MistakeRow(question: q, answer: record.answers?[q.id] ?? ExamAnswer())
                StopLine()
            }
        }
    }

    private func summary(_ wrong: [Question]) -> String {
        let limit = record.rules.maxPoints
        if record.passed { return T(limit - record.errorPoints <= 2 ? "result.tight" : "result.ok", record.errorPoints, limit) }
        return record.errorPoints <= limit ? T("result.twoFives") : T("result.tooMany", record.errorPoints, limit)
    }

    private func readinessLine(_ r: Readiness.Estimate) -> String {
        if let b = before { return T("result.readiness", r.low, r.high, b.low, b.high) }
        return T("result.readinessNow", r.low, r.high)
    }
}

/// Eine falsche Frage: was angekreuzt war, was richtig ist und warum.
struct MistakeRow: View {
    let question: Question
    let answer: ExamAnswer

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(T(question.topic.titleKey)).font(AppFont.small).foregroundStyle(Palette.muted)
                Spacer(minLength: 8)
                Text("\(question.points)\u{00A0}" + T("quiz.points")).font(AppFont.smallBold).foregroundStyle(Palette.bad)
            }
            HStack(alignment: .top, spacing: 12) {
                if let sign = question.sign { SignView(number: sign, size: 44) }
                Text(question.text).font(AppFont.bodyBold).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            }
            block(T("result.own"), Self.own(question, answer), color: Palette.bad, symbol: "xmark")
            block(T("result.solution"), Self.solution(question), color: Palette.ok, symbol: "checkmark")
            Text(question.explanation).font(AppFont.small).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 18)
    }

    private func block(_ title: String, _ lines: [String], color: Color, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Label(title, systemImage: symbol).font(AppFont.smallBold).foregroundStyle(color)
            ForEach(Array(lines.enumerated()), id: \.offset) { _, l in
                Text(l).font(AppFont.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    static func own(_ q: Question, _ a: ExamAnswer) -> [String] {
        if a.isEmpty { return [T("result.unanswered")] }
        if let n = a.number { return [number(n, q.unit)] }
        return a.picks.compactMap { p in q.answers.enumerated().first { ($1.origin ?? $0) == p }?.element.text }
    }

    static func solution(_ q: Question) -> [String] {
        if let n = q.number { return [number(n, q.unit)] }
        return q.answers.filter(\.correct).map(\.text)
    }

    private static func number(_ n: Double, _ unit: String?) -> String {
        [n.formatted(.number.locale(AppLang.locale)), unit ?? ""].filter { !$0.isEmpty }.joined(separator: " ")
    }
}

/// Fehlerpunkte als Fahrt auf der Straße: eine Markierung je Punkt, die Haltelinie ist die erlaubte Grenze.
struct PointsRuler: View {
    let points: Int
    let limit: Int
    var body: some View {
        let total = max(limit + 4, points)
        VStack(alignment: .leading, spacing: 4) {
            RoadStrip(total: total, done: points, stop: limit)
            GeometryReader { geo in
                Text(T("result.limit", limit)).font(AppFont.small).foregroundStyle(Palette.muted).fixedSize()
                    .position(x: 12 + (geo.size.width - 24) * CGFloat(limit) / CGFloat(total), y: 11)
            }
            .frame(height: 22)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement()
        .accessibilityLabel(T("result.ruler.a11y", points, limit))
    }
}
