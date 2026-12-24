import SwiftUI
import PhotoCore

/// Prüfung: oben die Prüfungsreife als Spanne (nach der ersten Übungsprüfung), dann Regeln, Start und Verlauf.
struct ExamHomeView: View {
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @State private var review: ExamRecord?

    var body: some View {
        let rules = store.examRules
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenTitle(text: T("tab.exam"))
                readiness.padding(.top, 20)
                button.padding(.top, 28)
                if !core.purchases.hasAccess, store.data.openExam == nil {
                    Text(T("exam.freeLeft", max(0, FreeLimits.examsPerDay - store.examsToday())))
                        .font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 10)
                }
                Text(T("exam.rules", rules.count, rules.maxPoints, rules.minutes))
                    .font(AppFont.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 24)
                Text(T("exam.fiveRule") + " " + T("exam.timeNote"))
                    .font(AppFont.small).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                Text(T("exam.history")).font(AppFont.section).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader).padding(.top, 32).padding(.bottom, 4)
                if store.data.exams.isEmpty {
                    Text(T("exam.none")).font(AppFont.body).foregroundStyle(Palette.muted).padding(.top, 4)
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
                Text(reason(r)).font(AppFont.body).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 14)
                Text(basis(r))
                    .font(AppFont.small).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 6)
            }
        }
    }

    private func basis(_ r: Readiness.Estimate) -> String {
        let certainty = T("today.certainty", T("certainty.\(r.confidence)")) + "."
        return [T("exam.basis", r.answers), certainty, T("today.estimateNote")].joined(separator: " ")
    }

    private func reason(_ r: Readiness.Estimate) -> String {
        guard let weak = r.weakest else { return T("today.reason.none") }
        let passed = store.data.exams.filter(\.passed).count
        return T("today.reason", T(weak.titleKey), store.counts(topic: weak)[.shaky] ?? 0, passed, store.data.exams.count)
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
                if !core.purchases.hasAccess, store.examsToday() >= FreeLimits.examsPerDay { core.isPaywallPresented = true; return }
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
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted).accessibilityHidden(true)
            }
            .padding(.vertical, 12).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Spanne auf einer feinen Skala von 0 bis 100.
struct RangeBar: View {
    let low: Int
    let high: Int
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.line).frame(height: 6)
                Capsule().fill(Palette.ink).frame(width: max(6, w * CGFloat(high - low) / 100), height: 6).offset(x: w * CGFloat(low) / 100)
            }
            .frame(maxHeight: .infinity)
        }
        .frame(height: 14).accessibilityHidden(true)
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
    @State private var confirmSubmit = false
    @State private var confirmQuit = false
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
                        HStack(spacing: 12) {
                            Text("\(q.points) " + T("quiz.points")).font(AppFont.small).foregroundStyle(Palette.muted)
                            Spacer(minLength: 8)
                            Button { draft.toggleMark(q.id) } label: {
                                Label(marked ? T("exam.unmark") : T("exam.mark"), systemImage: marked ? "flag.fill" : "flag")
                                    .font(AppFont.small).foregroundStyle(Palette.ink).frame(minHeight: 44).contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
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
        .confirmationDialog(T("exam.quit.title"), isPresented: $confirmQuit, titleVisibility: .visible) {
            Button(T("exam.quit.later")) { dismiss() }
            Button(T("exam.quit.discard"), role: .destructive) { submitted = true; store.saveExam(nil); dismiss() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { Text(T("exam.quit.msg")) }
        .confirmationDialog(T("quiz.submit.title"), isPresented: $confirmSubmit, titleVisibility: .visible) {
            Button(T("quiz.submitExam")) { submit(timeUp: false) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(draft.openCount > 0 ? T("exam.submit.open", draft.openCount) : T("quiz.submit.msg", questions.count))
        }
    }

    private func submit(timeUp: Bool) {
        guard !submitted else { return }
        submitted = true
        showOverview = false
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

    private var header: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                IconButton(symbol: "xmark", label: T("exam.quit.title")) { confirmQuit = true }
                Spacer(minLength: 4)
                VStack(spacing: 1) {
                    Text("\(draft.index + 1) / \(draft.questionIDs.count)").font(AppFont.bodyBold).foregroundStyle(Palette.ink)
                        .accessibilityLabel(T("exam.question", draft.index + 1, draft.questionIDs.count))
                    TimelineView(.periodic(from: .now, by: 1)) { t in
                        let left = draft.secondsLeft(now: t.date)
                        Text(T("quiz.minutesLeft", (left + 59) / 60)).font(AppFont.small)
                            .foregroundStyle(left <= 300 ? Palette.bad : Palette.muted)
                    }
                }
                Spacer(minLength: 4)
                IconButton(symbol: "square.grid.2x2", label: T("exam.overview")) { typing = false; showOverview = true }
            }
            ProgressLine(part: Double(draft.answeredCount) / Double(max(1, draft.questionIDs.count))).padding(.horizontal, 12)
        }
        .padding(.horizontal, 12).padding(.top, 4)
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
                if last { typing = false; confirmSubmit = true } else { draft.go(to: draft.index + 1) }
            }
        }
        .padding(.horizontal, 24).padding(.vertical, 10)
        .background(Palette.bg)
        .overlay(alignment: .top) { StopLine() }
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
                    Task { try? await Task.sleep(nanoseconds: 450_000_000); confirmSubmit = true }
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
                    Text(T("exam.fiveRule")).font(AppFont.small).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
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
                            Task { try? await Task.sleep(nanoseconds: 500_000_000); nav.practice(wrong, store: store, core: core) }
                        } else {
                            nav.practice(wrong, store: store, core: core)
                        }
                    }
                    UnderlineButton(title: T("common.done"), action: onDone)
                } else {
                    LaneButton(title: T("common.done"), systemImage: "checkmark", action: onDone)
                }
            }
            .padding(.horizontal, 24).padding(.vertical, 10)
            .background(Palette.bg).overlay(alignment: .top) { StopLine() }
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
                Text("\(question.points) " + T("quiz.points")).font(AppFont.smallBold).foregroundStyle(Palette.bad)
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

/// Fehlerpunkte auf einem Lineal mit der erlaubten Grenze.
struct PointsRuler: View {
    let points: Int
    let limit: Int
    var body: some View {
        let total = CGFloat(max(limit + 4, points))
        let over = points > limit
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                let w = geo.size.width
                ZStack(alignment: .leading) {
                    Capsule().fill(Palette.line).frame(height: 10)
                    Capsule().fill(over ? Palette.bad : Palette.ink).frame(width: points == 0 ? 0 : max(10, w * CGFloat(points) / total), height: 10)
                    Rectangle().fill(Palette.ink).frame(width: 2, height: 26).offset(x: w * CGFloat(limit) / total - 1)
                }
                .frame(maxHeight: .infinity)
                Text(T("result.limit", limit)).font(AppFont.small).foregroundStyle(Palette.muted).fixedSize()
                    .position(x: w * CGFloat(limit) / total, y: 40)
            }
            .frame(height: 28).padding(.bottom, 20)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement()
        .accessibilityLabel(T("result.ruler.a11y", points, limit))
    }
}
