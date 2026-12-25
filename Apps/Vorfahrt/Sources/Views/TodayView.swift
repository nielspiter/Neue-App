import SwiftUI

/// Heute: ein ruhiger Satz „Noch N Fragen, dann ist die Etappe geschafft“, darunter die Etappe als Straße, der Knopf und
/// das Schild des Tages. Der Weg bis zur Prüfung steht auf „Themen“, die Prüfungsreife auf „Prüfung“.
struct TodayView: View {
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav
    @AppStorage("content.hintSeen") private var hintSeen = false
    @AppStorage(ContentLang.key) private var content = ""
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var daySign: SignInfo?
    @State private var detail: SignInfo?

    var body: some View {
        let progress = store.legProgress()
        let remaining = max(0, progress.total - progress.done)
        let blocked = store.practiceLeft() == 0
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(dayLine).font(AppFont.body).foregroundStyle(Palette.muted).padding(.top, 12)
                headline(remaining: remaining, blocked: blocked).padding(.top, 10)
                StageRoad().padding(.top, 24)
                button(remaining: remaining, done: progress.done, blocked: blocked).padding(.top, 26)
                // Erst kurz vor der Grenze: Vorher stört die Zahl nur neben „noch N Fragen“.
                if !blocked, let left = store.practiceLeft(), left <= 3 {
                    Text(T("limit.left", left)).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 10)
                }
                if !hintSeen, !["de", "en"].contains(AppLang.current) { ContentHint { hintSeen = true }.padding(.top, 24) }
                if let daySign { signOfTheDay(daySign).padding(.top, 34) }
            }
            .padding(.horizontal, 24).padding(.bottom, 32)
        }
        .shotScroll()
        .task(id: content) { daySign = SignCatalog.ofTheDay(language: ContentLang.resolve(choice: content, app: AppLang.current)) }
        .sheet(item: $detail) { s in
            SignDetail(info: s, count: store.questions(sign: s.number).count) {
                detail = nil
                Task { try? await Task.sleep(nanoseconds: 450_000_000); nav.practice(store.questions(sign: s.number), kind: .sign(s.number), store: store) }
            }
        }
    }

    // MARK: Schild des Tages

    /// Jeden Tag ein anderes Zeichen, erst raten, dann auflösen.
    private func signOfTheDay(_ s: SignInfo) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14)) : AnyLayout(HStackLayout(alignment: .center, spacing: 20))
        return VStack(alignment: .leading, spacing: 22) {
            StopLine()
            layout {
                SignView(number: s.number, size: 104)
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("today.sign")).font(AppFont.small).foregroundStyle(Palette.muted)
                    Text(T("today.signAsk")).font(AppFont.section).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                    UnderlineButton(title: T("today.signShow")) { detail = s }
                }
            }
        }
    }

    // MARK: Kopf

    private var dayLine: String {
        T("today.dayLine", store.road().stage, Date.now.formatted(.dateTime.weekday(.wide).locale(AppLang.locale)))
    }

    private func headline(remaining: Int, blocked: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Group {
                if blocked { Text(T("limit.title", FreeLimits.legQuestions)) }
                else if remaining > 0 {
                    let s = T("today.remaining", remaining)
                    Text((try? AttributedString(markdown: s)) ?? AttributedString(s.replacingOccurrences(of: "**", with: "")))
                } else { Text(store.isLegDone() ? T("done.leg") : T("today.free")) }
            }
            .font(AppFont.text(32, relativeTo: .largeTitle)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .accessibilityAddTraits(.isHeader)
            if blocked || remaining == 0 {
                Text(blocked ? T("limit.text", FreeLimits.legQuestions) : restLine)
                    .font(AppFont.body).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            }
        }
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

/// Woraus die heutige Etappe besteht: zuerst Wiederholungen, dann neue Fragen nach Thema. Steht im Plan.
struct LegParts: View {
    @Environment(LearningStore.self) private var store

    private struct Part: Identifiable {
        let id: String
        let title: String
        let detail: String
        let count: Int
    }

    var body: some View {
        let parts = self.parts()
        VStack(spacing: 0) {
            ForEach(Array(parts.enumerated()), id: \.element.id) { i, p in
                partRow(p, first: i == 0)
                if i < parts.count - 1 { StopLine() }
            }
        }
    }

    /// Restliche Fragen der Etappe: zuerst Wiederholungen, dann neue nach Thema (die zwei größten einzeln, Rest gemischt).
    private func parts() -> [Part] {
        let list = store.todayQuestions()
        let due = Set(store.dueQuestions().map(\.id))
        let review = list.filter { due.contains($0.id) }
        var out: [Part] = []
        if !review.isEmpty {
            out.append(Part(id: "review", title: T("today.review"), detail: T("today.reviewSub", review.count), count: review.count))
        }
        let groups = Dictionary(grouping: list.filter { !due.contains($0.id) }, by: \.topic)
            .sorted { $0.value.count == $1.value.count ? $0.key.rawValue < $1.key.rawValue : $0.value.count > $1.value.count }
        for (t, qs) in groups.prefix(2) {
            out.append(Part(id: t.rawValue, title: T("today.newTopic", T(t.titleKey)), detail: T("today.newSub", qs.count), count: qs.count))
        }
        let rest = groups.dropFirst(2).reduce(0) { $0 + $1.value.count }
        if rest > 0 {
            out.append(Part(id: "mixed", title: T("today.newMixed"), detail: T("today.newSub", rest), count: rest))
        }
        return out
    }

    private func partRow(_ p: Part, first: Bool) -> some View {
        HStack(alignment: .center, spacing: 14) {
            Circle().fill(first ? Palette.marker : .clear)
                .overlay(Circle().stroke(first ? Palette.ink.opacity(0.35) : Palette.outline, lineWidth: 1.5))
                .frame(width: 10, height: 10).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(p.title).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                Text(p.detail).font(AppFont.small).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 8)
            Text("\(p.count)").font(AppFont.number(26, relativeTo: .title2)).foregroundStyle(Palette.ink)
        }
        .padding(.vertical, 15)
        .accessibilityElement(children: .combine)
    }
}

/// Ehrlicher Hinweis, dass es die Fragen nur auf Deutsch und Englisch gibt, mit Wechsel.
struct ContentHint: View {
    var onClose: (() -> Void)?
    @AppStorage(ContentLang.key) private var content = ""

    var body: some View {
        let english = ContentLang.resolve(choice: content, app: AppLang.current) == "en"
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .top, spacing: 8) {
                Text(english ? T("content.english") : T("content.german")).font(AppFont.body).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if let onClose {
                    Button(action: onClose) {
                        Image(systemName: "xmark").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.muted)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain).accessibilityLabel(T("common.close")).padding(.top, -12).padding(.trailing, -12)
                }
            }
            UnderlineButton(title: english ? T("content.switchDE") : T("content.switchEN")) { content = english ? "de" : "en" }
        }
        .padding(16)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.card))
    }
}
