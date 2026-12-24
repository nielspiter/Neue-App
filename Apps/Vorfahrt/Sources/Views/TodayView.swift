import SwiftUI
import PhotoCore

/// Heute: ein ruhiger Satz „Noch N Fragen, dann ist die Etappe geschafft“, darunter die Straße bis zur Prüfung, der Knopf und
/// die Teile der Etappe. Die Prüfungsreife steht auf „Prüfung“, nicht hier.
struct TodayView: View {
    @Environment(LearningStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @AppStorage("content.hintSeen") private var hintSeen = false

    var body: some View {
        let progress = store.legProgress()
        let remaining = max(0, progress.total - progress.done)
        let blocked = store.practiceLeft() == 0
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(dayLine).font(AppFont.body).foregroundStyle(Palette.muted).padding(.top, 12)
                headline(remaining: remaining, blocked: blocked).padding(.top, 10)
                RoadBlock().padding(.top, 32)
                button(remaining: remaining, done: progress.done, blocked: blocked).padding(.top, 28)
                if !blocked, let left = store.practiceLeft() {
                    Text(T("limit.left", left)).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 10)
                }
                if !hintSeen, !["de", "en"].contains(AppLang.current) { ContentHint { hintSeen = true }.padding(.top, 24) }
                if !blocked { LegParts().padding(.top, 20) }
            }
            .padding(.horizontal, 24).padding(.bottom, 32)
        }
        .shotScroll()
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
            LaneButton(title: T("limit.button")) { core.isPaywallPresented = true }
            UnderlineButton(title: T("today.examInstead")) { nav.tab = "exam" }.padding(.top, 8)
        } else if remaining > 0 {
            LaneButton(title: done > 0 ? T("today.continue", done + 1) : T("today.go")) {
                nav.practice(store.todayQuestions(), kind: .leg, store: store, core: core)
            }
        } else if let more = more {
            LaneButton(title: more.title) { nav.practice(more.questions, store: store, core: core) }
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

/// Woraus die heutige Etappe besteht: zuerst Wiederholungen, dann neue Fragen nach Thema. Auf „Heute“ und im Plan.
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
