import SwiftUI

/// Themen (Design v2, Platz 1 Astra-a „Lernstrecke“, entwuerfe/abstimmung-v2.md): der Lernkasten als gewundene Strecke mit vier
/// Stationen (neu → unsicher → fast → sicher, Ziel-Fahne), große leichte Zahlen, darunter „unsichere üben“ und die Themen als Chips.
/// „Alle Themen“ klappt Suche, alle Themenbereiche und die gezielten Filter auf. Grundstil Etappe (Tinte, Leuchtstift, kein Violett).
struct TopicsView: View {
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav
    @State private var query = ""
    @State private var showAll = false

    private var ordered: [Topic] {
        Topic.allCases.sorted { a, b in
            let sa = store.counts(topic: a)[.shaky] ?? 0, sb = store.counts(topic: b)[.shaky] ?? 0
            return sa == sb ? a.rawValue < b.rawValue : sa > sb
        }
    }

    var body: some View {
        let shaky = store.bank.filter { store.state($0.id).stage == .shaky }
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text(T("today.track")).font(AppFont.pageTitle).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                    Spacer()
                    Text(T("today.questions", store.bank.count)).font(AppFont.small).foregroundStyle(Palette.muted)
                }
                Text(T("topics.lead")).font(AppFont.body).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 8)

                TrackStations(counts: store.counts) { stage in practice(stage: stage) }
                    .padding(.top, 22)

                if !shaky.isEmpty {
                    LaneButton(title: T("topics.practiceShaky", shaky.count)) {
                        nav.session = Session(kind: .retry, questions: shaky.shuffled())
                    }
                    .padding(.top, 22)
                } else if !store.newQuestions.isEmpty {
                    LaneButton(title: T("topics.unseen", store.newQuestions.count)) {
                        nav.session = Session(kind: .retry, questions: store.newQuestions.shuffled())
                    }
                    .padding(.top, 22)
                }

                HStack(alignment: .firstTextBaseline) {
                    Text(T("topics.byTopic")).font(AppFont.section).foregroundStyle(Palette.ink)
                    Spacer()
                    Button { withAnimation(.easeOut(duration: 0.2)) { showAll.toggle() } } label: {
                        Text(showAll ? T("topics.less") : T("topics.allTopics")).font(AppFont.bodyBold).underline()
                            .foregroundStyle(Palette.ink).frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 30)

                if showAll {
                    allTopics
                } else {
                    chips.padding(.top, 6)
                }
                Text(T("legal.practice")).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 26)
            }
            .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 24)
        }
    }

    /// Themen als Chips, unsicherstes zuerst; Antippen = nur dieses Thema.
    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ordered) { t in
                    Button { startTopic(t) } label: {
                        Text(T(t.titleKey)).font(AppFont.body).foregroundStyle(Palette.ink)
                            .padding(.horizontal, 16).frame(minHeight: 44)
                            .overlay(Capsule().stroke(Palette.line, lineWidth: 1))
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("topics.a11y.hint"))
                }
            }
            .padding(.vertical, 1)
        }
    }

    /// Aufgeklappt: Suche, alle Themenbereiche mit Fahrbahn, gezielte Filter.
    @ViewBuilder private var allTopics: some View {
        searchField.padding(.top, 10)
        if !query.trimmingCharacters(in: .whitespaces).isEmpty {
            searchResults.padding(.top, 10)
        }
        legend.padding(.top, 14)
        Text(T("topics.hint")).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 6)
        ForEach(Array(ordered.enumerated()), id: \.element) { i, t in row(t, first: i == 0).padding(.top, 18) }
        LaneDivider().padding(.vertical, 22)
        // Gezielte Filter (Video-Abgleich 14.12.: Zahlenfragen, noch nie gesehen)
        let numbers = store.bank.filter(\.isNumber)
        if !numbers.isEmpty {
            LaneButton(title: T("topics.numbers", numbers.count), systemImage: "number", filled: false) {
                nav.session = Session(kind: .retry, questions: numbers.shuffled())
            }
            .padding(.bottom, 10)
        }
        if !store.newQuestions.isEmpty {
            LaneButton(title: T("topics.unseen", store.newQuestions.count), systemImage: "eye.slash", filled: false) {
                nav.session = Session(kind: .retry, questions: store.newQuestions.shuffled())
            }
            .padding(.bottom, 10)
        }
        if !store.flagged.isEmpty {
            LaneButton(title: T("topics.flagged", store.flagged.count), systemImage: "bookmark", filled: false) {
                nav.session = Session(kind: .flagged, questions: store.flagged)
            }
        }
    }

    private func startTopic(_ t: Topic) {
        nav.session = Session(kind: .topic(t), questions: store.questions(topic: t).shuffled())
    }

    private func practice(stage: Stage) {
        let qs = store.bank.filter { store.state($0.id).stage == stage }
        guard !qs.isEmpty else { return }
        nav.session = Session(kind: .retry, questions: qs.shuffled())
    }

    /// Freitextsuche (SOLL 9c, Video-Abgleich): Treffer als Liste, „üben“ startet eine Runde nur mit den Treffern.
    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(Palette.muted).accessibilityHidden(true)
            TextField(T("topics.search"), text: $query)
                .font(AppFont.body).foregroundStyle(Palette.ink)
                .textInputAutocapitalization(.never).autocorrectionDisabled().submitLabel(.search)
            if !query.isEmpty {
                Button { query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Palette.muted) }
                    .buttonStyle(.plain).frame(minWidth: 44, minHeight: 44).accessibilityLabel(T("common.cancel"))
            }
        }
        .padding(.horizontal, 12).frame(minHeight: 44)
        .overlay(RoundedRectangle(cornerRadius: Radius.small).stroke(Palette.line, lineWidth: 1))
    }

    private var searchResults: some View {
        let hits = QuestionSearch.find(query, in: store.bank)
        return VStack(alignment: .leading, spacing: 8) {
            if hits.isEmpty {
                Text(T("topics.searchNone")).font(AppFont.small).foregroundStyle(Palette.muted)
            } else {
                LaneButton(title: T("topics.searchHits", hits.count), systemImage: "play", filled: false) {
                    nav.session = Session(kind: .retry, questions: hits)
                }
                ForEach(hits.prefix(8)) { q in
                    Button { nav.session = Session(kind: .retry, questions: [q]) } label: {
                        Text(q.text).font(AppFont.body).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    LaneDivider()
                }
            }
        }
    }

    private var legend: some View {
        HStack(spacing: 14) {
            ForEach(Stage.allCases, id: \.self) { s in
                HStack(spacing: 5) {
                    Rectangle().fill(Palette.stage(s)).frame(width: 12, height: 12)
                    Text(T(s.titleKey)).font(AppFont.small).foregroundStyle(Palette.ink)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func row(_ t: Topic, first: Bool) -> some View {
        let c = store.counts(topic: t)
        let total = store.questions(topic: t).count
        return Button {
            startTopic(t)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(T(t.titleKey)).font(AppFont.text(17, weight: .bold)).foregroundStyle(Palette.ink)
                    if first && (c[.shaky] ?? 0) > 0 {
                        Text(T("topics.first")).font(AppFont.text(10, weight: .heavy, relativeTo: .caption2))
                            .foregroundStyle(Palette.onAccent).padding(.horizontal, 5).padding(.vertical, 2).background(Palette.accent)
                    }
                    Spacer(minLength: 6)
                    Text(T("topics.shaky", c[.shaky] ?? 0)).font(AppFont.smallBold).foregroundStyle(Palette.bad)
                    + Text(" · " + T("topics.solid", c[.solid] ?? 0, total)).font(AppFont.small).foregroundStyle(Palette.muted)
                }
                LaneBar(counts: c, height: 16, dashed: false)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("topics.a11y.hint"))
    }
}

/// Lernkasten als gewundene Strecke: vier Stationen untereinander, links eine geschwungene, gestrichelte Fahrspur
/// mit Haltepunkten (neu = Umriss, unsicher = Leuchtstift, fast = Tinten-Umriss, sicher = Ziel-Fahne).
struct TrackStations: View {
    let counts: [Stage: Int]
    var onTap: (Stage) -> Void
    private let rowHeight: CGFloat = 74
    private let lane: CGFloat = 44

    var body: some View {
        ZStack(alignment: .topLeading) {
            WindingPath(stops: Stage.allCases.count, rowHeight: rowHeight)
                .stroke(Palette.card, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .frame(width: lane, height: rowHeight * CGFloat(Stage.allCases.count))
            WindingPath(stops: Stage.allCases.count, rowHeight: rowHeight)
                .stroke(Palette.ink.opacity(0.55), style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [6, 5]))
                .frame(width: lane, height: rowHeight * CGFloat(Stage.allCases.count))
            VStack(spacing: 0) {
                ForEach(Array(Stage.allCases.enumerated()), id: \.element) { i, s in
                    Button { onTap(s) } label: {
                        HStack(spacing: 0) {
                            marker(s)
                                .frame(width: lane, height: rowHeight)
                                .offset(x: WindingPath.xOffset(i) * lane)
                            HStack(alignment: .firstTextBaseline) {
                                Text(stageTitle(s)).font(AppFont.text(17)).foregroundStyle(s == .solid ? Palette.ok : Palette.ink)
                                Spacer(minLength: 8)
                                Text("\(counts[s] ?? 0)").font(AppFont.number(40)).foregroundStyle(Palette.ink)
                                    .lineLimit(1).minimumScaleFactor(0.5)
                            }
                            .frame(height: rowHeight)
                            .overlay(alignment: .bottom) {
                                if i < Stage.allCases.count - 1 { Rectangle().fill(Palette.line).frame(height: 1) }
                            }
                            .padding(.leading, 14)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(T("topics.stage.a11y", stageTitle(s), counts[s] ?? 0))
                    .accessibilityAddTraits(.isButton)
                }
            }
        }
    }

    private func stageTitle(_ s: Stage) -> String {
        let t = T(s.titleKey)
        return t.prefix(1).uppercased(with: AppLang.locale) + String(t.dropFirst())
    }

    @ViewBuilder private func marker(_ s: Stage) -> some View {
        switch s {
        case .new:
            Circle().fill(Palette.bg).overlay(Circle().stroke(Palette.muted, lineWidth: 1.5)).frame(width: 12, height: 12)
        case .shaky:
            Circle().fill(Palette.marker).overlay(Circle().stroke(Palette.ink.opacity(0.35), lineWidth: 1)).frame(width: 14, height: 14)
        case .almost:
            Circle().fill(Palette.bg).overlay(Circle().stroke(Palette.ink, lineWidth: 1.5)).frame(width: 12, height: 12)
        case .solid:
            Image(systemName: "flag.fill").font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.ok)
                .accessibilityHidden(true)
        }
    }
}

/// Geschwungene Linie durch die Mitte jeder Zeile, abwechselnd links und rechts versetzt.
struct WindingPath: Shape {
    let stops: Int
    let rowHeight: CGFloat
    /// Versatz der Haltepunkte in Bruchteilen der Spurbreite (Mitte = 0).
    static func xOffset(_ i: Int) -> CGFloat { i % 2 == 0 ? -0.12 : 0.12 }

    func path(in r: CGRect) -> Path {
        var p = Path()
        let pts = (0..<stops).map { i in
            CGPoint(x: r.midX + WindingPath.xOffset(i) * r.width, y: rowHeight * (CGFloat(i) + 0.5))
        }
        guard let first = pts.first else { return p }
        p.move(to: first)
        for i in 1..<pts.count {
            let a = pts[i - 1], b = pts[i]
            let midY = (a.y + b.y) / 2
            p.addCurve(to: b, control1: CGPoint(x: a.x, y: midY), control2: CGPoint(x: b.x, y: midY))
        }
        return p
    }
}
