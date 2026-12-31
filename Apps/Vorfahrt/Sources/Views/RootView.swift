import SwiftUI
import PhotoCore

/// Ein Ablauf, der als Vollbild startet: Übungsrunde oder Übungsprüfung.
struct Session: Identifiable {
    enum Kind: Equatable { case leg, topic(Topic), flagged, sign(String), mixed, exam(ExamDraft) }
    let id = UUID()
    let kind: Kind
    let questions: [Question]
    /// Schon beantwortete Fragen der Etappe vor dieser Runde: Balken und Zähler zeigen immer die ganze Etappe.
    var offset = 0
    /// Beginn der Runde (eine Etappe über Mitternacht zählt für diesen Tag).
    let started = Date.now
}

@MainActor @Observable
final class AppNav {
    /// Startplatz; `-startTab topics|exam|signs|me` nur für automatische Bildschirmfotos.
    var tab = UserDefaults.standard.string(forKey: "startTab") ?? "today"
    var session: Session?
    /// Startet, sobald der laufende Vollbild-Ablauf zu ist (z. B. „Fehler üben“ aus dem Ergebnis).
    var next: Session?
    /// Bezahlseite öffnen, sobald der laufende Vollbild-Ablauf zu ist (zwei Fenster gleichzeitig zeigt iOS nicht).
    var paywallNext = false
    /// Bezahlseite offen; `-showPaywall YES` nur für automatische Bildschirmfotos.
    var paywall = UserDefaults.standard.bool(forKey: "showPaywall")
    /// Von selbst abgegebene Prüfung, deren Ergebnis noch gezeigt werden soll.
    var finished: ExamRecord?
    /// Der Hinweis „lässt sich nicht speichern“ erscheint einmal je Ausfall, auf der Seite, die gerade zu sehen ist.
    private var saveWarned = false

    func needsSaveWarning(failed: Bool) -> Bool {
        defer { saveWarned = failed }
        return failed && !saveWarned
    }

    /// Eine Seite braucht den ganzen Bildschirm (Schild erkannt): Leiste und oberer Rand treten zurück.
    var fullPage = false

    /// Angefangene Übungsprüfung fortsetzen; ist ihre Zeit inzwischen vorbei, erscheint das Ergebnis.
    func resumeExam(_ store: LearningStore) {
        if let expired = store.submitExpiredExam() { finished = expired; return }
        guard let open = store.data.openExam else { return }
        session = Session(kind: .exam(open), questions: [])
    }

    /// Startet eine Übungsrunde. Ist die Gratis-Grenze für heute erreicht, öffnet sich stattdessen die Bezahlseite.
    func practice(_ questions: [Question], kind: Session.Kind = .mixed, store: LearningStore) {
        guard !questions.isEmpty else { return }
        let round = store.round(questions)
        guard !round.isEmpty else {
            if session == nil { paywall = true } else { paywallNext = true; session = nil }
            return
        }
        let s = Session(kind: kind, questions: round, offset: kind == .leg ? store.legProgress().done : 0)
        if session == nil { session = s } else { next = s; session = nil }
    }
}

/// Menüleiste: Heute · Themen · Prüfung · Schilder · Ich. Jedes Bildzeichen sagt, was dahinter liegt
/// (Straße, Stapel, Ankreuzfeld, Warndreieck, Person); über dem aktiven Platz liegt ein kurzer Strich in Tinte.
struct RootView: View {
    @Environment(LearningStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.scenePhase) private var phase
    @State private var notice: Notice?
    /// Kalendertag, für den die Seiten gezeichnet sind; ein neuer Tag zeichnet „Heute“ neu.
    @State private var today = Calendar.current.startOfDay(for: .now)

    private struct TabItem: Identifiable {
        let id: String
        let key: String
        let symbol: String
    }

    private let items = [
        TabItem(id: "today", key: "tab.today", symbol: "road.lanes"), TabItem(id: "topics", key: "tab.topics", symbol: "rectangle.stack"),
        TabItem(id: "exam", key: "tab.exam", symbol: "checkmark.square"), TabItem(id: "signs", key: "tab.signs", symbol: "exclamationmark.triangle"),
        TabItem(id: "me", key: "tab.me", symbol: "person")
    ]

    var body: some View {
        @Bindable var nav = nav
        VStack(spacing: 0) {
            ZStack {
                switch nav.tab {
                case "topics": TopicsView()
                case "exam": ExamHomeView()
                case "signs": SignsView()
                case "me": ProfileView()
                default: TodayView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .id(today)
            if !nav.fullPage { bar }
        }
        .asphalt()
        // Beim Scrollen verschwindet der Inhalt unter Uhr und Kamera, statt hindurchzuscheinen.
        .overlay(alignment: .top) {
            VStack(spacing: 0) {
                Color.clear.frame(height: 1).background(Palette.bg, ignoresSafeAreaEdges: .top)
                SoftEdge()
            }
            .opacity(nav.fullPage ? 0 : 1)
            .allowsHitTesting(false)
        }
        .fullScreenCover(item: $nav.session, onDismiss: {
            if let s = nav.next { nav.next = nil; nav.session = s }
            if nav.paywallNext { nav.paywallNext = false; nav.paywall = true }
        }) { s in
            SessionView(session: s).environment(store).environment(nav).environment(core)
        }
        .sheet(item: $nav.finished) { r in
            ExamResultView(record: r, before: nil) { nav.finished = nil }
                .asphalt().environment(store).environment(nav).environment(core)
        }
        .fullScreenCover(isPresented: $nav.paywall) {
            PaywallPage { nav.paywall = false }.environment(store).environment(core)
        }
        .notice($notice)
        .onAppear {
            refresh()
            if store.wasDamaged { notice = Notice(title: T("me.section.learn"), text: T("data.damaged"), cancel: T("common.close")) }
            openShotIfRequested()
        }
        .onChange(of: phase) { _, p in if p == .active { refresh() } }
        // War die Datei beim Start gesperrt, zeigt sich ein Schaden erst später.
        .onChange(of: store.wasDamaged) { _, damaged in
            if damaged { notice = Notice(title: T("me.section.learn"), text: T("data.damaged"), cancel: T("common.close")) }
        }
        .onChange(of: store.saveFailed) { _, failed in
            // Über einer laufenden Runde oder Prüfung zeigt ihn `SessionView`.
            if nav.session == nil, nav.needsSaveWarning(failed: failed) { notice = .saveFailed }
        }
        .onChange(of: core.purchases.hasAccess) { _, _ in store.setAccess(core.purchases.hasAccess) }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in refresh() }
        .onChange(of: store.data.doneDays.count) { _, _ in Task { await StageReminder.refresh(store) } }
        .onChange(of: store.data.examDate) { _, _ in Task { await StageReminder.refresh(store) } }
    }

    /// Beim Öffnen: Kaufstand übernehmen, abgelaufene Prüfung abgeben, Erinnerungen neu vormerken.
    private func refresh() {
        store.loadIfLocked()
        today = Calendar.current.startOfDay(for: .now)
        store.setAccess(core.purchases.hasAccess)
        if nav.session == nil, let r = store.submitExpiredExam() { nav.finished = r }
        Task { await StageReminder.refresh(store) }
    }

    /// Nur für automatische Bildschirmfotos: `-shotOpen quiz|legdone|exam|overview|result|fives`, `-shotID <Frage>`,
    /// `-shotNumber 9` = neunte Frage der Etappe.
    private func openShotIfRequested() {
        guard let what = UserDefaults.standard.string(forKey: "shotOpen"), nav.session == nil else { return }
        let id = UserDefaults.standard.string(forKey: "shotID") ?? "p01"
        switch what {
        case "quiz":
            let number = max(1, UserDefaults.standard.integer(forKey: "shotNumber"))
            let rest = store.bank.filter { $0.id != id }.prefix(max(0, 15 - number))
            nav.session = Session(kind: .leg, questions: store.bank.filter { $0.id == id } + rest, offset: number - 1)
        case "legdone":
            let offset = store.legProgress().done
            nav.session = Session(kind: .leg, questions: store.todayQuestions(), offset: offset)
        case "exam", "overview": nav.session = Session(kind: .exam(store.data.openExam ?? store.startExam()), questions: [])
        case "result": nav.finished = store.data.exams.last { $0.passed } ?? store.data.exams.last
        case "fives": nav.finished = store.sampleExam(wrong: ["e01", "p01"], date: .now)
        default: break
        }
    }

    private var bar: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                let on = nav.tab == item.id
                Button {
                    if !on { Haptic.tap() }
                    nav.tab = item.id
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: item.symbol)
                            .font(.system(size: 20, weight: on ? .semibold : .regular))
                            .foregroundStyle(on ? Palette.ink : Palette.muted)
                            .frame(height: 22)
                        Text(T(item.key))
                            .font(AppFont.text(11, weight: on ? .heavy : .regular, relativeTo: .caption2))
                            .foregroundStyle(on ? Palette.ink : Palette.muted)
                            .lineLimit(1).minimumScaleFactor(0.75)
                    }
                    .padding(.top, 10)
                    .frame(maxWidth: .infinity, minHeight: 56, alignment: .top)
                    .overlay(alignment: .top) { if on { UnevenRoundedRectangle(bottomLeadingRadius: 2, bottomTrailingRadius: 2).fill(Palette.ink).frame(width: 24, height: 4) } }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T(item.key))
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        // Wie bei der Leiste von iOS: wächst nur begrenzt mit, sonst passen fünf Plätze nicht nebeneinander.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .background(Palette.bg.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { StopLine() }
    }
}

extension View {
    /// Nur für automatische Bildschirmfotos: `-shotScroll bottom` zeigt eine Seite ganz unten.
    @ViewBuilder func shotScroll() -> some View {
        if UserDefaults.standard.string(forKey: "shotScroll") == "bottom" { defaultScrollAnchor(.bottom) } else { self }
    }
}

/// Vollbild-Ablauf: Fragen → bei Prüfung das Ergebnis, sonst „Etappe geschafft“.
struct SessionView: View {
    let session: Session
    @Environment(LearningStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var record: ExamRecord?
    @State private var wrong: [Question]?
    @State private var readinessBefore: Readiness.Estimate?
    @State private var notice: Notice?
    @Environment(AppNav.self) private var nav

    var body: some View {
        Group {
            if case .exam(let draft) = session.kind {
                if let record {
                    ExamResultView(record: record, before: readinessBefore) { dismiss() }
                } else {
                    ExamRunView(draft: draft) { d, timeUp in
                        // Vergleich mit vorher nur, wenn es schon vorher eine Schätzung gab.
                        readinessBefore = store.hasEstimate ? store.readiness : nil
                        record = store.submitExam(d, timeUp: timeUp, now: timeUp ? min(Date.now, d.end) : Date.now)
                    }
                }
            } else if let wrong {
                LegDoneView(session: session, wrong: wrong) { dismiss() }
            } else {
                QuizView(questions: session.questions, offset: session.offset, countsForLeg: session.kind == .leg, started: session.started) { w in
                    if session.kind == .leg { store.finishLeg(now: session.started) }
                    wrong = w
                }
            }
        }
        .asphalt()
        .onChange(of: store.saveFailed, initial: true) { _, failed in
            if nav.needsSaveWarning(failed: failed) { notice = .saveFailed }
        }
        .notice($notice)
        .onAppear {
            if UserDefaults.standard.string(forKey: "shotOpen") == "legdone" {
                store.seedLegDone()
                wrong = ["p35", "t03"].compactMap { id in store.bank.first { $0.id == id } }
            }
        }
    }
}

/// Nach einer Übungsrunde. Ist die Etappe geschafft, fährt das Auto auf der Zielgeraden über das Karoband; darunter groß, wie viele
/// richtig waren, die Tage in Folge und jede falsche Frage in einer Zeile zum Nachlesen.
struct LegDoneView: View {
    let session: Session
    let wrong: [Question]
    let onDone: () -> Void
    @Environment(LearningStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var position: Double = 0
    @State private var review: Question?

    private var legDone: Bool { session.kind == .leg && store.isLegDone(now: session.started) }

    /// Richtige Antworten der ganzen Etappe, nicht nur dieser Runde.
    private var score: (right: Int, count: Int) {
        if session.kind == .leg { return store.legScore(now: session.started) ?? roundScore }
        return roundScore
    }

    private var roundScore: (right: Int, count: Int) { (session.questions.count - wrong.count, session.questions.count) }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    FinishStraight(drive: position, showsFinish: legDone)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(legDone ? T("done.leg", store.road(now: session.started).stage) : T("done.round"))
                            .font(AppFont.pageTitle).foregroundStyle(Palette.ink)
                            .frame(maxWidth: .infinity, alignment: .leading).fixedSize(horizontal: false, vertical: true)
                            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                            .accessibilityAddTraits(.isHeader)
                        scoreLine.padding(.top, 6)
                        if legDone, streak > 1 {
                            Text(T("done.streak", streak)).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        VStack(alignment: .leading, spacing: 0) { mistakes }.padding(.top, 28)
                    }
                    .padding(.horizontal, 24).padding(.top, 16).padding(.bottom, 20)
                }
            }
            .ignoresSafeArea(edges: .top)
            LaneButton(title: T("common.done"), systemImage: "checkmark", action: onDone)
                .padding(.horizontal, 24).padding(.vertical, 10).fixedFooter()
        }
        .sheet(item: $review) { q in QuestionReview(question: q) { review = nil } }
        .onAppear {
            // Auch Bildschirmfotos zeigen sofort das Ende der Fahrt.
            if reduceMotion || UserDefaults.standard.string(forKey: "shotOpen") == "legdone" { position = 1 } else {
                withAnimation(.easeOut(duration: Self.driveTime).delay(Self.driveDelay)) { position = 1 }
            }
        }
        // Der Klick kommt, wenn das Auto über dem Karoband ist. Wer vorher schließt, bricht ihn ab.
        .task {
            guard legDone else { return }
            if !reduceMotion { try? await Task.sleep(nanoseconds: Self.arrival) }
            if !Task.isCancelled { Haptic.result(true) }
        }
    }

    /// Signaturmoment: Zusammen höchstens eine Sekunde, der Knopf „Fertig“ bleibt dabei bedienbar.
    static let driveDelay = 0.1
    static let driveTime = 0.8
    private static let arrival: UInt64 = 450_000_000

    private var streak: Int { store.streak(now: session.started) }

    /// Die große Zahl der Seite: richtige Antworten.
    private var scoreLine: some View {
        BigCount(number: score.right, rest: T("done.ofRight", score.count))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("done.score", score.right, score.count))
    }

    @ViewBuilder private var mistakes: some View {
        if wrong.isEmpty {
            Text(T("done.allRight")).font(AppFont.body).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
        } else {
            Text(T("done.back", wrong.count)).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(wrong) { q in
                Button { review = q } label: {
                    HStack(spacing: 14) {
                        // Eine Zeile je Frage: nur der Fragesatz, ganz steht sie beim Antippen.
                        Text(QuizView.lastSentence(q.text)).font(AppFont.text(16)).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                            .lineLimit(typeSize.isAccessibilitySize ? nil : 1).minimumScaleFactor(0.85)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Chevron()
                    }
                    .padding(.vertical, 8).frame(minHeight: 56).contentShape(Rectangle())
                }
                .buttonStyle(QuietPress())
                .accessibilityLabel(q.text)
                if q.id != wrong.last?.id { StopLine() }
            }
        }
    }
}
