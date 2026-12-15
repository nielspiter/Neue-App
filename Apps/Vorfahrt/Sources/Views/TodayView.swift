import SwiftUI

/// Heute (Design v2, Platz 1 „V4 Etappe als Satz“, entwuerfe/abstimmung-v2.md): oben ein ruhiger Satz „Noch N Fragen, dann ist
/// die Etappe geschafft“, darunter die Etappe als gegliederte Leiste (Leuchtstift = geschafft), die Abschnitte der Etappe als Liste
/// (Wiederholen, neue Themen) und die ehrliche Prüfungsreife als Spanne – erst nach der ersten Übungsprüfung. Knopf unten fest.
struct TodayView: View {
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav

    /// Ein Abschnitt der Etappe (eine Zeile der Liste).
    private struct Part: Identifiable {
        let id: String
        let title: String
        let detail: String
        let count: Int
    }

    var body: some View {
        let progress = store.legProgress()
        let remaining = max(0, progress.total - progress.done)
        let parts = self.parts(remaining: remaining)
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text(dayLine(finished: remaining == 0 && progress.total > 0)).font(AppFont.small).foregroundStyle(Palette.muted)
                        Spacer()
                        Text(examLine).font(AppFont.small).foregroundStyle(Palette.muted)
                    }
                    .padding(.top, 8)

                    headline(remaining: remaining, total: progress.total)
                        .padding(.top, 28)
                        .accessibilityAddTraits(.isHeader)

                    if progress.total > 0 {
                        LegBar(done: progress.done, parts: parts.map(\.count)).padding(.top, 24)
                    }

                    if !parts.isEmpty {
                        VStack(spacing: 0) {
                            ForEach(Array(parts.enumerated()), id: \.element.id) { i, p in
                                partRow(p, index: i)
                                if i < parts.count - 1 { Rectangle().fill(Palette.line).frame(height: 1) }
                            }
                        }
                        .padding(.top, 22)
                    }

                    Rectangle().fill(Palette.line).frame(height: 1).padding(.top, parts.isEmpty ? 26 : 0)
                    readinessBlock.padding(.top, 24)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            bottomButton(remaining: remaining, done: progress.done)
                .padding(.horizontal, 24).padding(.vertical, 12)
        }
    }

    // MARK: Kopf

    private func dayLine(finished: Bool) -> String {
        let leg = store.data.doneDays.count + (finished ? 0 : 1)
        let weekday = Date.now.formatted(.dateTime.weekday(.wide).locale(AppLang.locale))
        return T("today.dayLine", max(1, leg), weekday)
    }

    private var examLine: String {
        guard let d = store.data.examDate else { return T("today.classB") }
        return T("today.examShort", d.formatted(.dateTime.day(.twoDigits).month(.twoDigits).locale(AppLang.locale)))
    }

    @ViewBuilder private func headline(remaining: Int, total: Int) -> some View {
        if remaining > 0 {
            let s = T("today.remaining", remaining)
            Text((try? AttributedString(markdown: s)) ?? AttributedString(s.replacingOccurrences(of: "**", with: "")))
                .font(AppFont.text(32, relativeTo: .largeTitle)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("today.free")).font(AppFont.text(32, relativeTo: .largeTitle)).foregroundStyle(Palette.ink)
                Text(T("today.freeText")).font(AppFont.body).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Abschnitte der Etappe

    /// Restliche Fragen der Etappe: zuerst Wiederholungen, dann neue nach Thema (die zwei größten einzeln, Rest gemischt).
    private func parts(remaining: Int) -> [Part] {
        guard remaining > 0 else { return [] }
        let list = Array(store.todayQuestions().prefix(remaining))
        let due = Set(store.dueQuestions.map(\.id))
        let review = list.filter { due.contains($0.id) }
        var out: [Part] = []
        if !review.isEmpty {
            out.append(Part(id: "review", title: T("today.review"), detail: T("today.reviewSub", review.count), count: review.count))
        }
        let fresh = list.filter { !due.contains($0.id) }
        let groups = Dictionary(grouping: fresh, by: \.topic)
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

    private func partRow(_ p: Part, index: Int) -> some View {
        HStack(alignment: .center, spacing: 14) {
            // Markierung: jetziger Abschnitt Leuchtstift, nächster Tinte, spätere nur Umriss.
            Group {
                if index == 0 { Circle().fill(Palette.marker) }
                else if index == 1 { Circle().fill(Palette.ink) }
                else { Circle().stroke(Palette.line, lineWidth: 1.5) }
            }
            .frame(width: 9, height: 9)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(p.title).font(AppFont.text(17, weight: index == 1 ? .semibold : .regular)).foregroundStyle(index == 0 ? Palette.muted : Palette.ink)
                Text(p.detail).font(AppFont.small).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 8)
            Text("\(p.count)").font(AppFont.number(26, relativeTo: .title2)).foregroundStyle(index == 0 ? Palette.muted : Palette.ink)
        }
        .padding(.vertical, 16)
        .accessibilityElement(children: .combine)
    }

    // MARK: Prüfungsreife

    @ViewBuilder private var readinessBlock: some View {
        if store.data.exams.isEmpty {
            // Leerer Zustand (Abstimmung v2): keine Zahl, solange es keine Übungsprüfung gibt.
            VStack(alignment: .leading, spacing: 6) {
                Text(T("today.noEstimate")).font(AppFont.section).foregroundStyle(Palette.ink)
                Text(T("today.noEstimateText")).font(AppFont.body).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                UnderlineButton(title: T("today.examInstead")) { nav.tab = "exam" }
            }
        } else {
            let r = store.readiness
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .lastTextBaseline, spacing: 12) {
                    Text("\(r.low)–\(r.high) %").font(AppFont.number(44)).foregroundStyle(Palette.ink)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        // Leuchtstift aus dem App-Symbol unter der Schlüsselzahl (Markenzeichen)
                        .background(alignment: .bottom) { Palette.marker.frame(height: 6).offset(y: 2) }
                        .accessibilityLabel(T("today.range.a11y", r.low, r.high))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(T("today.passChance")).font(AppFont.small).foregroundStyle(Palette.muted)
                        Text(T("today.certainty", T("certainty.\(r.confidence)"))).font(AppFont.small).foregroundStyle(Palette.muted)
                    }
                }
                Text(reason(r)).font(AppFont.small).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 6)
                Text(T("today.estimateNote")).font(AppFont.small).foregroundStyle(Palette.muted)
            }
        }
    }

    private func reason(_ r: Readiness.Estimate) -> String {
        guard let weak = r.weakest else { return T("today.reason.none") }
        let passed = store.data.exams.filter(\.passed).count
        return T("today.reason", T(weak.titleKey), store.counts(topic: weak)[.shaky] ?? 0, passed, store.data.exams.count)
    }

    // MARK: Knopf

    @ViewBuilder private func bottomButton(remaining: Int, done: Int) -> some View {
        if remaining > 0 {
            LaneButton(title: done > 0 ? T("today.continue", done + 1) : T("today.go")) {
                nav.session = Session(kind: .leg, questions: Array(store.todayQuestions().prefix(remaining)))
            }
        } else {
            LaneButton(title: T("today.examInstead"), filled: false) { nav.tab = "exam" }
        }
    }
}

/// Etappe als gegliederte Leiste: ein Glied je Abschnitt, Breite nach Anzahl; der geschaffte Teil liegt vorn als Leuchtstift.
struct LegBar: View {
    let done: Int
    let parts: [Int]
    var body: some View {
        let segs = (done > 0 ? [done] : []) + parts.filter { $0 > 0 }
        let total = max(1, segs.reduce(0, +))
        GeometryReader { geo in
            let gap: CGFloat = 8
            let usable = max(0, geo.size.width - gap * CGFloat(max(0, segs.count - 1)))
            HStack(spacing: gap) {
                ForEach(Array(segs.enumerated()), id: \.offset) { i, n in
                    Capsule().fill(i == 0 && done > 0 ? Palette.marker : Palette.line)
                        .frame(width: max(8, usable * CGFloat(n) / CGFloat(total)))
                }
            }
        }
        .frame(height: 6)
        .accessibilityElement()
        .accessibilityLabel(T("today.remaining", max(0, segs.reduce(0, +) - done)).replacingOccurrences(of: "**", with: ""))
    }
}

/// Spanne auf einer feinen Skala 0–100 mit Strich „sicher ab 85“.
struct RangeBar: View {
    let low: Int
    let high: Int
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.line).frame(height: 2)
                Capsule().fill(Palette.ink)
                    .frame(width: max(6, w * CGFloat(high - low) / 100), height: 6)
                    .offset(x: w * CGFloat(low) / 100)
                Rectangle().fill(Palette.muted).frame(width: 1, height: 14).offset(x: w * 0.85)
            }
            .frame(maxHeight: .infinity)
        }
        .frame(height: 16)
        .accessibilityElement()
        .accessibilityLabel(T("today.range.a11y", low, high))
    }
}
