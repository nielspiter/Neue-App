import SwiftUI

/// Themen: die vier Stufen des Lernkastens als Zahlen, ein Knopf für das Unsichere, darunter je Thema eine schmale Fahrbahn und zwei
/// gezielte Übungsarten. Die Suche steckt hinter der Lupe. Jede Zeile und jede Zahl startet eine Runde.
struct TopicsView: View {
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var query = ""
    @State private var searching = false
    @FocusState private var typing: Bool

    private var big: Bool { typeSize.isAccessibilitySize }

    private var ordered: [Topic] {
        var shaky: [Topic: Int] = [:]
        for t in Topic.allCases { shaky[t] = store.counts(topic: t)[.shaky] ?? 0 }
        return Topic.allCases.sorted { (a: Topic, b: Topic) -> Bool in
            let x = shaky[a] ?? 0, y = shaky[b] ?? 0
            return x == y ? a.rawValue < b.rawValue : x > y
        }
    }

    private var isSearching: Bool { !query.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenTitle(text: T("tab.topics")).padding(.trailing, 52).frame(maxWidth: .infinity, alignment: .leading)
                    // Darübergelegt: Der Knopf ist höher als der Titel und würde ihn sonst nach unten schieben.
                    .overlay(alignment: .trailing) {
                        IconButton(symbol: searching ? "xmark" : "magnifyingglass", label: searching ? T("common.close") : T("topics.search")) {
                            searching.toggle()
                            query = ""
                        }
                    }
                Text(T("topics.own", store.bank.count)).font(AppFont.text(15)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if searching { searchField.padding(.top, 16).onAppear { typing = true } }
                if isSearching { searchResults.padding(.top, 14) } else { overview }
            }
            .padding(.horizontal, 24).padding(.top, ScreenTitle.top).padding(.bottom, 32)
        }
        .shotScroll()
        .scrollDismissesKeyboard(.interactively)
    }

    private var overview: some View {
        let counts = store.counts
        return VStack(alignment: .leading, spacing: 0) {
            stages(counts).padding(.top, 20)
            mainButton(shaky: counts[.shaky] ?? 0, fresh: counts[.new] ?? 0).padding(.top, 18)
            HStack(alignment: .firstTextBaseline) {
                Text(T("topics.byTopic")).font(AppFont.section).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                if !big {
                    Text(T("stage.solid")).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                        .padding(.trailing, 22).accessibilityHidden(true)
                }
            }
            .padding(.top, 22)
            ForEach(ordered) { t in
                topicRow(t)
                StopLine()
            }
            heading(T("topics.special"))
            special
        }
    }

    // MARK: Lernkasten

    private static let stageOrder: [Stage] = [.shaky, .new, .almost, .solid]

    /// Vier antippbare Zahlen; bei sehr großer Schrift untereinander.
    private func stages(_ counts: [Stage: Int]) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(alignment: .top, spacing: 8))
        return layout {
            ForEach(Array(Self.stageOrder.enumerated()), id: \.element) { i, s in
                if i > 0, !big { Spacer(minLength: 0) }
                stageNumber(s, count: counts[s] ?? 0)
            }
        }
    }

    private func stageNumber(_ s: Stage, count: Int) -> some View {
        let layout = big ? AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 14)) : AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
        return Button { practice(s) } label: {
            layout {
                Text(verbatim: "\(count)").font(AppFont.number(34)).tracking(-1).foregroundStyle(Palette.ink).lineLimit(1)
                    .frame(minWidth: big ? 90 : 0, alignment: .leading)
                Text(T(s.titleKey)).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                    .lineLimit(1).minimumScaleFactor(0.75)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .frame(minWidth: 44, minHeight: 44, alignment: .leading).contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
        .disabled(count == 0)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("topics.stage.a11y", T(s.titleKey), count) + " " + T("\(s.titleKey).sub"))
        .accessibilityAddTraits(.isButton)
    }

    private func heading(_ t: String) -> some View {
        Text(t).font(AppFont.section).foregroundStyle(Palette.ink)
            .accessibilityAddTraits(.isHeader).padding(.top, 32).padding(.bottom, 4)
    }

    /// Zahlenfragen und gemerkte Fragen: Zeilen wie die Themen.
    @ViewBuilder private var special: some View {
        let numbers = store.bank.filter(\.isNumber)
        if !numbers.isEmpty {
            row(T("topics.numbers", numbers.count), T("topics.numbersSub")) { start(numbers.shuffled()) }
            StopLine()
        }
        let flagged = store.flagged
        if flagged.isEmpty {
            row(T("topics.flaggedNone"), T("topics.flaggedHint"), action: nil)
        } else {
            row(T("topics.flagged", flagged.count), T("topics.flaggedSub")) { start(flagged, kind: .flagged) }
        }
        StopLine()
    }

    @ViewBuilder private func mainButton(shaky: Int, fresh: Int) -> some View {
        if shaky > 0 {
            LaneButton(title: T("topics.practiceShaky", shaky)) { practice(.shaky) }
        } else if fresh > 0 {
            LaneButton(title: T("topics.unseen", fresh)) { practice(.new) }
        }
    }

    private func start(_ qs: [Question], kind: Session.Kind = .mixed) { nav.practice(qs, kind: kind, store: store) }

    private func practice(_ stage: Stage) { start(store.bank.filter { store.state($0.id).stage == stage }.shuffled()) }

    /// Themenbereich: Name und unsichere Fragen, darunter die Fahrbahn; gelb markiert ist, was schon sicher sitzt, daneben die Zahl.
    private func topicRow(_ t: Topic) -> some View {
        let c = store.counts(topic: t)
        let all = store.questions(topic: t)
        let shaky = c[.shaky] ?? 0, solid = c[.solid] ?? 0
        let names = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
        let lane = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(spacing: 12))
        return Button { start(all.shuffled(), kind: .topic(t)) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    names {
                        Text(T(t.titleKey)).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                        if shaky > 0 {
                            Text(T("topics.shaky", shaky)).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                                .lineLimit(1).fixedSize()
                        }
                    }
                    lane {
                        TopicLane(solid: solid, total: all.count)
                        solidCount(solid, of: all.count)
                    }
                }
                Chevron()
            }
            .padding(.vertical, 9).frame(minHeight: 52).contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T(t.titleKey) + ", " + T("topics.row", shaky, solid, all.count))
        .accessibilityHint(T("topics.a11y.hint"))
        .accessibilityAddTraits(.isButton)
    }

    /// „7 von 35“ rechts neben der Fahrbahn, überall gleich breit, damit alle Fahrbahnen gleich lang sind.
    private func solidCount(_ solid: Int, of total: Int) -> some View {
        Text(T(big ? "topics.solidLong" : "quiz.count", solid, total)).font(AppFont.text(15)).foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.7)
            .frame(width: big ? nil : 66, alignment: big ? .leading : .trailing)
    }

    /// Eine Zeile mit Pfeil; ohne Aktion nur Auskunft.
    private func row(_ title: String, _ detail: String, action: (() -> Void)?) -> some View {
        Button { action?() } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(AppFont.text(17)).foregroundStyle(action == nil ? Palette.muted : Palette.ink)
                    Text(detail).font(AppFont.small).foregroundStyle(Palette.muted)
                }
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                if action != nil { Chevron() }
            }
            .padding(.vertical, 13).contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
        .disabled(action == nil)
    }

    // MARK: Suche

    /// Freitextsuche: Treffer als Liste, „üben“ startet eine Runde nur mit den Treffern.
    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(Palette.muted).accessibilityHidden(true)
            TextField(T("topics.search"), text: $query)
                .font(AppFont.body).foregroundStyle(Palette.ink)
                .textInputAutocapitalization(.never).autocorrectionDisabled().submitLabel(.search).focused($typing)
            if !query.isEmpty {
                Button { query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Palette.muted) }
                    .buttonStyle(.plain).frame(minWidth: 44, minHeight: 44).accessibilityLabel(T("common.cancel"))
            }
        }
        .padding(.horizontal, 14).frame(minHeight: 48)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.small))
    }

    private var searchResults: some View {
        let hits = QuestionSearch.find(query, in: store.bank)
        return VStack(alignment: .leading, spacing: 8) {
            if hits.isEmpty {
                Text(T("topics.searchNone")).font(AppFont.small).foregroundStyle(Palette.muted)
            } else {
                LaneButton(title: T("topics.searchHits", hits.count), systemImage: "play", filled: false) { start(hits) }
                ForEach(hits.prefix(8)) { q in
                    Button { start([q]) } label: {
                        Text(q.text).font(AppFont.body).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    StopLine()
                }
            }
        }
    }
}

/// Schmale Fahrbahn eines Themas bis zur Ziellinie. Gelbe Markierungen = Anteil der Fragen, die schon sicher sitzen.
struct TopicLane: View {
    let solid: Int
    let total: Int

    static let height: CGFloat = 12

    /// Gelbe Markierungen: ab der ersten sicheren Frage mindestens eine, alle nur, wenn wirklich alles sitzt.
    static func passed(solid: Int, total: Int, marks: Int) -> Int {
        guard solid > 0, total > 0, marks > 0 else { return 0 }
        if solid >= total { return marks }
        return min(max(1, marks * solid / total), max(1, marks - 1))
    }

    var body: some View {
        Canvas { ctx, size in
            let h = size.height, cell = h / 4
            let goal = size.width - 2 * cell
            ctx.fill(Path(CGRect(x: 0, y: 0, width: goal, height: h)), with: Asphalt.shading)
            let step: CGFloat = 13, first: CGFloat = 6
            let marks = max(1, Int((goal - first) / step))
            let done = Self.passed(solid: solid, total: total, marks: marks)
            for i in 0..<marks {
                let mark = CGRect(x: first + step * CGFloat(i), y: h / 2 - 1.5, width: 8, height: 3)
                ctx.fill(Path(mark), with: .color(i < done ? Palette.marker : .white.opacity(0.85)))
            }
            Checker.draw(ctx, in: CGRect(x: goal, y: 0, width: 2 * cell, height: h), rows: 4, columns: 2)
        }
        .frame(maxWidth: .infinity).frame(height: Self.height)
        .clipShape(RoundedRectangle(cornerRadius: 2))
        .overlay(RoundedRectangle(cornerRadius: 2).strokeBorder(Palette.outline.opacity(0.6), lineWidth: 0.5))
        .accessibilityHidden(true)
    }
}

/// Prüfungstermin eintragen, ändern oder löschen.
struct ExamDateSheet: View {
    @Environment(LearningStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var draft = Calendar.current.date(byAdding: .day, value: 28, to: .now) ?? .now

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(T("me.yourExam")).font(AppFont.section).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                DatePicker("", selection: $draft, in: Calendar.current.startOfDay(for: .now)..., displayedComponents: .date)
                    .datePickerStyle(.graphical).labelsHidden().tint(Palette.ink).environment(\.locale, AppLang.locale)
                LaneButton(title: T("common.save"), systemImage: "checkmark") { store.setExamDate(draft); dismiss() }
                UnderlineButton(title: T("me.noDateYet")) { store.setExamDate(nil); dismiss() }
            }
            .padding(24)
        }
        .asphalt()
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .onAppear { if let d = store.data.examDate, d > .now { draft = d } }
    }
}
