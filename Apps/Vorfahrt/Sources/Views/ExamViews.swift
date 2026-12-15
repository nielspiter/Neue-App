import SwiftUI
import PhotoCore

/// Prüfung: Übungsprüfung nach den Regeln Klasse B starten, Verlauf der bisherigen Prüfungen.
struct ExamHomeView: View {
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core

    private var examsToday: Int {
        store.data.exams.filter { Calendar.current.isDateInToday($0.date) }.count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("tab.exam")).font(AppFont.pageTitle).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                    .padding(.top, 8)
                Text(T("exam.rules", ExamRules.basicCount + ExamRules.classCount, ExamRules.maxPoints, ExamRules.minutes))
                    .font(AppFont.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 10)
                Text(T("exam.fiveRule")).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 6)
                LaneButton(title: T("exam.start")) { start() }.padding(.top, 20)
                if !core.purchases.hasAccess {
                    Text(T("exam.freeLeft", max(0, FreeLimits.examsPerDay - examsToday)))
                        .font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 8)
                }
                StopLine().padding(.vertical, 26)
                Text(T("exam.history")).font(AppFont.section).foregroundStyle(Palette.ink)
                if store.data.exams.isEmpty {
                    Text(T("exam.none")).font(AppFont.body).foregroundStyle(Palette.muted).padding(.top, 8)
                }
                ForEach(store.data.exams.reversed()) { e in
                    HStack {
                        Text(e.date.formatted(.dateTime.day().month().hour().minute().locale(AppLang.locale)))
                            .font(AppFont.body).foregroundStyle(Palette.ink)
                        Spacer()
                        Text(T("exam.points", e.errorPoints)).font(AppFont.head(18)).foregroundStyle(Palette.ink)
                        Text(e.passed ? T("exam.passedShort") : T("exam.failedShort"))
                            .font(AppFont.smallBold).foregroundStyle(e.passed ? Palette.ok : Palette.bad).frame(width: 80, alignment: .trailing)
                    }
                    .frame(minHeight: 44)
                    LaneDivider()
                }
            }
            .padding(.horizontal, 20).padding(.bottom, 24)
        }
    }

    private func start() {
        if !core.purchases.hasAccess && examsToday >= FreeLimits.examsPerDay {
            core.isPaywallPresented = true
            return
        }
        var rng = SystemRandomNumberGenerator()
        nav.session = Session(kind: .exam, questions: ExamRules.draw(from: store.bank, using: &rng))
    }
}

/// Ergebnis (Platz 1 „Punkte-Lineal“): Bestanden/nicht groß, Fehlerpunkte als Lineal mit Grenze 10,
/// darunter, was Punkte gekostet hat, und die neue Prüfungsreife.
struct ExamResultView: View {
    let record: ExamRecord
    let wrong: [Question]
    let before: Readiness.Estimate?
    let onDone: () -> Void
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav

    var body: some View {
        let after = store.readiness
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("result.kicker", store.data.exams.count)).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 12)
                    Text(record.passed ? T("result.passed") : T("result.failed"))
                        .font(AppFont.hero).foregroundStyle(record.passed ? Palette.ink : Palette.bad)
                        .minimumScaleFactor(0.6).lineLimit(1).padding(.top, 6)
                    Text(summary).font(AppFont.bodyBold).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    PointsRuler(wrong: wrong).padding(.top, 20)
                    // Volle Prüfungsregel immer sichtbar (Abstimmung v2, Idee ohne Streit): nicht nur 10 Punkte, auch zweimal 5 Punkte.
                    Text(T("exam.fiveRule")).font(AppFont.small).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                    if !wrong.isEmpty {
                        Text(T("result.cost")).font(AppFont.section).foregroundStyle(Palette.ink).padding(.top, 28)
                        // Teuerste Fehler zuerst = zuerst üben.
                        ForEach(wrong.sorted { $0.points > $1.points }) { q in
                            HStack(alignment: .top, spacing: 12) {
                                Rectangle().fill(q.points >= 4 ? Palette.bad : q.points == 3 ? Palette.warn : Palette.muted).frame(width: 4)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(T(q.topic.titleKey)).font(AppFont.bodyBold).foregroundStyle(Palette.ink)
                                    Text(q.text).font(AppFont.small).foregroundStyle(Palette.muted).lineLimit(2)
                                }
                                Spacer()
                                Text("−\(q.points)").font(AppFont.head(24)).foregroundStyle(Palette.ink)
                            }
                            .padding(.vertical, 10)
                            LaneDivider()
                        }
                        Text(T("result.back", wrong.count)).font(AppFont.body).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 14)
                    }
                    Text(readinessLine(after)).font(AppFont.body).foregroundStyle(Palette.ink).padding(.top, 8)
                }
                .padding(.horizontal, 20)
            }
            HStack(spacing: 14) {
                if !wrong.isEmpty {
                    LaneButton(title: T("result.review", wrong.count)) {
                        let w = wrong
                        onDone()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { nav.session = Session(kind: .retry, questions: w) }
                    }
                }
                UnderlineButton(title: T("common.done"), action: onDone)
            }
            .padding(.horizontal, 20).padding(.vertical, 10)
        }
    }

    private var summary: String {
        let left = ExamRules.maxPoints - record.errorPoints
        if record.passed { return left <= 2 ? T("result.tight", record.errorPoints, left) : T("result.ok", record.errorPoints) }
        let fives = wrong.filter { $0.points == 5 }.count
        return fives >= 2 && record.errorPoints <= ExamRules.maxPoints ? T("result.twoFives") : T("result.tooMany", record.errorPoints)
    }

    private func readinessLine(_ r: Readiness.Estimate) -> String {
        if let b = before { return T("result.readiness", r.low, r.high, b.low, b.high) }
        return T("result.readinessNow", r.low, r.high)
    }
}

/// Fehlerpunkte als Lineal: je Punkt ein Feld, Farbe nach Frage, Grenze bei 10.
struct PointsRuler: View {
    let wrong: [Question]
    var body: some View {
        let cells = wrong.sorted { $0.points > $1.points }.flatMap { q in Array(repeating: q.points, count: q.points) }
        let total = max(12, cells.count)
        VStack(alignment: .leading, spacing: 4) {
            GeometryReader { geo in
                let cw = geo.size.width / CGFloat(total)
                ZStack(alignment: .leading) {
                    HStack(spacing: 0) {
                        ForEach(0..<total, id: \.self) { i in
                            Rectangle()
                                .fill(i < cells.count ? (cells[i] >= 4 ? Palette.bad : cells[i] == 3 ? Palette.warn : Palette.muted) : Color.clear)
                                .overlay(Rectangle().stroke(Palette.bg, lineWidth: 1))
                                .frame(width: cw)
                        }
                    }
                    Rectangle().stroke(Palette.ink, lineWidth: 1.5)
                    Rectangle().fill(Palette.bad).frame(width: 3, height: 52).offset(x: cw * CGFloat(ExamRules.maxPoints) - 1.5)
                }
            }
            .frame(height: 40)
            HStack {
                Text("0").font(AppFont.small).foregroundStyle(Palette.muted)
                Spacer()
                Text(T("result.limit", ExamRules.maxPoints)).font(AppFont.smallBold).foregroundStyle(Palette.bad)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(T("result.ruler.a11y", cells.count, ExamRules.maxPoints))
    }
}
