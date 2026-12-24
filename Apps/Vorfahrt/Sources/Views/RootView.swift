import SwiftUI
import PhotoCore

/// Ein Ablauf, der als Vollbild startet: Übungsrunde oder Übungsprüfung.
struct Session: Identifiable {
    enum Kind: Equatable { case leg, topic(Topic), flagged, sign(String), mixed, exam(ExamDraft) }
    let id = UUID()
    let kind: Kind
    let questions: [Question]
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
    /// Von selbst abgegebene Prüfung, deren Ergebnis noch gezeigt werden soll.
    var finished: ExamRecord?

    /// Startet eine Übungsrunde. Ist die Gratis-Grenze für heute erreicht, öffnet sich stattdessen die Bezahlseite.
    func practice(_ questions: [Question], kind: Session.Kind = .mixed, store: LearningStore, core: CoreServices) {
        guard !questions.isEmpty else { return }
        let round = store.round(questions)
        guard !round.isEmpty else {
            if session == nil { core.isPaywallPresented = true } else { paywallNext = true; session = nil }
            return
        }
        let s = Session(kind: kind, questions: round)
        if session == nil { session = s } else { next = s; session = nil }
    }
}

/// Menüleiste: Heute · Themen · Prüfung · Schilder · Ich. Eigene Leiste mit Verkehrszeichen-Formen als Symbole
/// (Raute, Quadrat, Achteck, Dreieck, Kreis); der aktive Platz ist gefüllt.
struct RootView: View {
    @Environment(LearningStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.scenePhase) private var phase
    @State private var showDamaged = false
    /// Kalendertag, für den die Seiten gezeichnet sind; ein neuer Tag zeichnet „Heute“ neu.
    @State private var today = Calendar.current.startOfDay(for: .now)

    private struct TabItem: Identifiable {
        let id: String
        let key: String
        let form: SignForm
    }

    private let items = [
        TabItem(id: "today", key: "tab.today", form: .diamond), TabItem(id: "topics", key: "tab.topics", form: .square),
        TabItem(id: "exam", key: "tab.exam", form: .octagon), TabItem(id: "signs", key: "tab.signs", form: .triangle),
        TabItem(id: "me", key: "tab.me", form: .circle)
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
            bar
        }
        .asphalt()
        // Beim Scrollen verschwindet der Inhalt unter Uhr und Kamera, statt hindurchzuscheinen.
        .overlay(alignment: .top) { Color.clear.frame(height: 1).background(Palette.bg, ignoresSafeAreaEdges: .top) }
        .fullScreenCover(item: $nav.session, onDismiss: {
            if let s = nav.next { nav.next = nil; nav.session = s }
            if nav.paywallNext { nav.paywallNext = false; core.isPaywallPresented = true }
        }) { s in
            SessionView(session: s).environment(store).environment(nav).environment(core)
        }
        .sheet(item: $nav.finished) { r in
            ExamResultView(record: r, before: nil) { nav.finished = nil }
                .asphalt().environment(store).environment(nav).environment(core)
        }
        .alert(T("me.section.learn"), isPresented: $showDamaged) {
            Button(T("common.close"), role: .cancel) {}
        } message: { Text(T("data.damaged")) }
        .onAppear { refresh(); showDamaged = store.wasDamaged; openShotIfRequested() }
        .onChange(of: phase) { _, p in if p == .active { refresh() } }
        .onChange(of: core.purchases.hasAccess) { _, _ in store.setAccess(core.purchases.hasAccess) }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in refresh() }
        .onChange(of: store.data.doneDays.count) { _, _ in Task { await StageReminder.refresh(store) } }
        .onChange(of: store.data.examDate) { _, _ in Task { await StageReminder.refresh(store) } }
    }

    /// Beim Öffnen: Kaufstand übernehmen, abgelaufene Prüfung abgeben, Erinnerung nach der Prüfung beenden.
    private func refresh() {
        store.loadIfLocked()
        today = Calendar.current.startOfDay(for: .now)
        store.setAccess(core.purchases.hasAccess)
        if nav.session == nil, let r = store.submitExpiredExam() { nav.finished = r }
        if store.examDay() == .past, store.data.reminderMinutes != nil {
            StageReminder.disable()
            store.setReminder(minutes: nil)
        }
        Task { await StageReminder.refresh(store) }
    }

    /// Nur für automatische Bildschirmfotos: `-shotOpen quiz|legdone|exam|overview|result`, `-shotID <Frage>`.
    private func openShotIfRequested() {
        guard let what = UserDefaults.standard.string(forKey: "shotOpen"), nav.session == nil else { return }
        let id = UserDefaults.standard.string(forKey: "shotID") ?? "p01"
        switch what {
        case "quiz", "legdone":
            nav.session = Session(kind: .leg, questions: store.bank.filter { $0.id == id } + store.todayQuestions().prefix(9))
        case "exam", "overview": nav.session = Session(kind: .exam(store.data.openExam ?? store.startExam()), questions: [])
        case "result": nav.finished = store.data.exams.last { !$0.passed } ?? store.data.exams.last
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
                        ZStack {
                            if on {
                                SignFormShape(form: item.form).fill(Palette.accent)
                            } else {
                                SignFormShape(form: item.form).stroke(Palette.muted, lineWidth: 1.6)
                            }
                        }
                        .frame(width: 22, height: 22)
                        Text(T(item.key))
                            .font(AppFont.text(11, weight: on ? .heavy : .regular, relativeTo: .caption2))
                            .foregroundStyle(on ? Palette.ink : Palette.muted)
                            .lineLimit(1).minimumScaleFactor(0.75)
                    }
                    .padding(.top, 10)
                    .frame(maxWidth: .infinity, minHeight: 56, alignment: .top)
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
    @State private var roadBefore = 0.0
    @State private var hadExam = false

    var body: some View {
        Group {
            if case .exam(let draft) = session.kind {
                if let record {
                    ExamResultView(record: record, before: hadExam ? readinessBefore : nil) { dismiss() }
                } else {
                    ExamRunView(draft: draft) { d, timeUp in
                        readinessBefore = store.readiness
                        hadExam = !store.data.exams.isEmpty
                        record = store.submitExam(d, timeUp: timeUp, now: timeUp ? min(Date.now, d.end) : Date.now)
                    }
                }
            } else if let wrong {
                LegDoneView(session: session, wrong: wrong, roadBefore: roadBefore) { dismiss() }
            } else {
                QuizView(questions: session.questions, countsForLeg: session.kind == .leg, started: session.started) { w in
                    if session.kind == .leg { store.finishLeg(now: session.started) }
                    wrong = w
                }
            }
        }
        .asphalt()
        .onAppear {
            roadBefore = store.road().progress
            if UserDefaults.standard.string(forKey: "shotOpen") == "legdone" { wrong = Array(session.questions.prefix(2)) }
        }
    }
}

/// Nach einer Übungsrunde: wie viele richtig, wohin die Fragen gerückt sind; der gelbe Punkt fährt ein Stück weiter.
struct LegDoneView: View {
    let session: Session
    let wrong: [Question]
    let roadBefore: Double
    let onDone: () -> Void
    @Environment(LearningStore.self) private var store

    var body: some View {
        let count = session.questions.count
        let legDone = session.kind == .leg && store.isLegDone(now: session.started)
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(legDone ? T("done.leg") : T("done.round")).font(AppFont.body).foregroundStyle(Palette.muted)
                    Text(T("done.title", count - wrong.count, count))
                        .font(AppFont.head(40, relativeTo: .largeTitle)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                        .accessibilityAddTraits(.isHeader)
                    Text(wrong.isEmpty ? T("done.allRight") : T("done.wrongBack", wrong.count))
                        .font(AppFont.text(18)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 14)
                    RoadBlock(from: roadBefore).padding(.top, 40)
                    if store.streak() > 1 {
                        Text(T("done.streak", store.streak())).font(AppFont.bodyBold).foregroundStyle(Palette.ink).padding(.top, 20)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24).padding(.top, 48).padding(.bottom, 24)
            }
            LaneButton(title: T("common.done"), systemImage: "checkmark", action: onDone).padding(.horizontal, 24).padding(.vertical, 12)
        }
    }
}
