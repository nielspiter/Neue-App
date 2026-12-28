import SwiftUI

/// Heute: „Etappe 12“, Resttage, die Etappe als Straße mit „7 von 15 Fragen“, der Knopf und das Schild
/// des Tages. Ist die Etappe geschafft oder die Gratis-Grenze erreicht, steht das statt der Zahl in der Straße.
struct TodayView: View {
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav
    @AppStorage("content.hintSeen") private var hintSeen = false
    @AppStorage(ContentLang.key) private var content = ""
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var daySign: SignInfo?
    @State private var detail: SignInfo?
    @State private var editDate = false

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let progress = store.legProgress()
        let remaining = max(0, progress.total - progress.done)
        let blocked = store.practiceLeft() == 0
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header.padding(.horizontal, 24)
                StageRoad(statement: statement(remaining: remaining, blocked: blocked)).padding(.top, big ? 4 : 2)
                VStack(alignment: .leading, spacing: 0) {
                    if let open = store.data.openExam { openExam(open).padding(.bottom, 14) }
                    if blocked || remaining == 0 { ending(blocked: blocked).padding(.bottom, 18) }
                    button(remaining: remaining, done: progress.done, blocked: blocked)
                    if !blocked, remaining > 0 {
                        Text(Self.mixLine(store.legMix())).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
                            // Nie größer als die Zeile unter dem Titel.
                            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    }
                    // Erst kurz vor der Grenze: Vorher stört die Zahl nur neben „7 von 15“.
                    if !blocked, let left = store.practiceLeft(), left <= 3 {
                        Text(T("limit.left", left)).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 10)
                    }
                    // Beides zusammen passt nicht über die Leiste: Bis der Hinweis zu ist, steht er an der Stelle des Schilds.
                    if ContentHint.isOpen(seen: hintSeen, app: AppLang.current) {
                        ContentHint { hintSeen = true }.padding(.top, 14)
                    } else if let daySign { signOfTheDay(daySign).padding(.top, 14) }
                }
                .padding(.horizontal, 24).padding(.top, big ? 20 : 18)
            }
            .padding(.top, ScreenTitle.top).padding(.bottom, 24)
        }
        .shotScroll()
        .task(id: content) { daySign = SignCatalog.ofTheDay(language: ContentLang.resolve(choice: content, app: AppLang.current)) }
        .sheet(isPresented: $editDate) { ExamDateSheet().environment(store) }
        .sheet(item: $detail) { s in
            SignDetail(info: s, count: store.questions(sign: s.number).count) {
                detail = nil
                Task { try? await Task.sleep(nanoseconds: 450_000_000); nav.practice(store.questions(sign: s.number), kind: .sign(s.number), store: store) }
            }
        }
    }

    // MARK: Kopf

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScreenTitle(text: T("road.stage", store.road().stage))
            Text(RoadText.days(store)).font(AppFont.text(17)).foregroundStyle(Palette.muted)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            if store.examDay() == .past { UnderlineButton(title: T("today.enterDate")) { editDate = true } }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Angefangene Übungsprüfung: Ihre Zeit läuft weiter, darum steht sie schon hier.
    private func openExam(_ open: ExamDraft) -> some View {
        Button { nav.resumeExam(store) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("exam.resume")).font(AppFont.text(17, weight: .semibold)).foregroundStyle(Palette.ink)
                    TimelineView(.periodic(from: .now, by: 15)) { t in
                        Text(T("quiz.minutesLeft", (open.secondsLeft(now: t.date) + 59) / 60))
                            .font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                    }
                }
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Chevron()
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.vertical, 10).frame(minHeight: 52).contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
    }

    /// „Wiederholen: 6 · Neu: 9 (Vorfahrt, Technik …)“: was in der Etappe noch wartet.
    static func mixLine(_ mix: (review: Int, fresh: Int, topics: [Topic])) -> String {
        var parts: [String] = []
        if mix.review > 0 { parts.append(T("today.mixReview", mix.review)) }
        if mix.fresh > 0 {
            let names = mix.topics.prefix(2).map { T($0.titleKey) }.joined(separator: ", ")
            parts.append(T("today.mixNew", mix.fresh) + " (" + names + (mix.topics.count > 2 ? " …" : "") + ")")
        }
        return parts.joined(separator: " · ")
    }

    /// Aussage statt der Zahl in der Straße; nil = es ist noch etwas zu tun.
    private func statement(remaining: Int, blocked: Bool) -> String? {
        if blocked { return T("today.limitDone") }
        guard remaining == 0 else { return nil }
        return store.isLegDone() ? T("today.legDone") : T("today.free")
    }

    /// Ein Satz unter der Straße, wenn für heute Schluss ist.
    private func ending(blocked: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if blocked { Text(T("limit.title", FreeLimits.legQuestions)).font(AppFont.text(17)).foregroundStyle(Palette.ink) }
            Text(blocked ? T("limit.text", FreeLimits.legQuestions) : restLine).font(AppFont.body).foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Schild des Tages

    /// Jeden Tag ein anderes Zeichen: erst raten, dann antippen.
    private func signOfTheDay(_ s: SignInfo) -> some View {
        Button { detail = s } label: {
            HStack(spacing: big ? 12 : 16) {
                SignView(number: s.number, size: big ? 64 : 48)
                VStack(alignment: .leading, spacing: 0) { signName; signQuestion }
                Spacer(minLength: big ? 0 : 8)
                Chevron()
            }
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            // Darüber passte die Frage nicht mehr neben das Zeichen.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.vertical, 8).contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("today.sign") + ". " + T("today.signAsk"))
        .accessibilityAddTraits(.isButton)
    }

    private var signName: some View {
        Text(T("today.sign")).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
    }

    private var signQuestion: some View {
        Text(T("today.signAsk")).font(AppFont.text(17, weight: .semibold)).foregroundStyle(Palette.ink)
    }

    /// Etappe zu Ende: sagt ehrlich, was noch offen ist. „Nichts fällig“ steht nur da, wenn es stimmt.
    private var restLine: String {
        let due = store.dueQuestions().count, unseen = store.newQuestions.count
        if due > 0 { return T("today.dueText", due) }
        return unseen > 0 ? T("today.unseenText", unseen) : T("today.freeText")
    }

    // MARK: Knopf

    @ViewBuilder private func button(remaining: Int, done: Int, blocked: Bool) -> some View {
        if blocked {
            LaneButton(title: T("limit.button")) { nav.paywall = true }
            UnderlineButton(title: T("today.examInstead")) { nav.tab = "exam" }.padding(.top, 8)
        } else if remaining > 0 {
            LaneButton(title: done > 0 ? T("today.resume") : T("today.go")) {
                nav.practice(store.todayQuestions(), kind: .leg, store: store)
            }
        } else if let more = more {
            LaneButton(title: more.title) { nav.practice(more.questions, store: store) }
            UnderlineButton(title: T("today.examInstead")) { nav.tab = "exam" }.padding(.top, 8)
        } else {
            LaneButton(title: T("today.examInstead")) { nav.tab = "exam" }
        }
    }

    /// Freiwillige Runde nach der Etappe: erst Fälliges (auch Fehler von heute), dann nie Gesehenes, höchstens 20 Fragen.
    private var more: (title: String, questions: [Question])? {
        let due = store.dueQuestions()
        if !due.isEmpty { return (T("today.practiceDue", min(20, due.count)), Array(due.shuffled().prefix(20))) }
        let unseen = store.newQuestions
        return unseen.isEmpty ? nil : (T("today.practiceNew", min(20, unseen.count)), Array(unseen.shuffled().prefix(20)))
    }
}

/// Ehrlicher Hinweis, dass es die Fragen nur auf Deutsch und Englisch gibt, mit Wechsel.
struct ContentHint: View {
    var onClose: (() -> Void)?
    @AppStorage(ContentLang.key) private var content = ""

    /// Nur in App-Sprachen, in denen es die Fragen nicht gibt, und bis er geschlossen wird.
    static func isOpen(seen: Bool, app: String) -> Bool { !seen && !ContentLang.codes.contains(app) }

    var body: some View {
        let english = ContentLang.resolve(choice: content, app: AppLang.current) == "en"
        // Flach, damit der Wechsel auf „Heute“ noch über der Menüleiste steht.
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 0) {
                Text(english ? T("content.english") : T("content.german")).font(AppFont.body).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                UnderlineButton(title: english ? T("content.switchDE") : T("content.switchEN")) { content = english ? "de" : "en" }
            }
            Spacer(minLength: 0)
            if let onClose {
                Button(action: onClose) {
                    Image(systemName: "xmark").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.muted)
                        .frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain).accessibilityLabel(T("common.close"))
            }
        }
        .padding(.leading, 16).padding(.trailing, 4).padding(.top, 10).padding(.bottom, 2)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.card))
    }
}
