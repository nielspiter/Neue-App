import SwiftUI

/// Themen: oben die Suche, dann der Weg bis zur Prüfung, die vier Stufen des Lernkastens mit Erklärung, die Themenbereiche
/// und zwei gezielte Übungsarten. Jede Zeile startet eine Runde.
struct TopicsView: View {
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var query = ""
    @State private var editDate = false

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
                ScreenTitle(text: T("tab.topics"))
                Text(T("topics.count", store.bank.count)).font(AppFont.body).foregroundStyle(Palette.muted).padding(.top, 2)
                searchField.padding(.top, 16)
                if isSearching { searchResults.padding(.top, 14) } else { overview }
            }
            .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 32)
        }
        .shotScroll()
        .scrollDismissesKeyboard(.interactively)
        .sheet(isPresented: $editDate) { ExamDateSheet().environment(store) }
    }

    private var overview: some View {
        let counts = store.counts
        return VStack(alignment: .leading, spacing: 0) {
            ExamRoad(height: 128).padding(.top, 14)
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
            layout {
                Text(RoadText.caption(store)).font(AppFont.small).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                UnderlineButton(title: T("me.change")) { editDate = true }
            }
            .padding(.top, 2)

            VStack(spacing: 0) {
                ForEach(Stage.allCases, id: \.self) { s in
                    stageRow(s, count: counts[s] ?? 0)
                    StopLine()
                }
            }
            .padding(.top, 8)
            mainButton(shaky: counts[.shaky] ?? 0, fresh: counts[.new] ?? 0).padding(.top, 22)

            heading(T("topics.byTopic"))
            ForEach(ordered) { t in
                topicRow(t)
                StopLine()
            }
            heading(T("topics.special"))
            special
            Text(T("legal.practice")).font(AppFont.small).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 24)
        }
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

    private func stageTitle(_ s: Stage) -> String {
        let t = T(s.titleKey)
        return t.prefix(1).uppercased(with: AppLang.locale) + String(t.dropFirst())
    }

    private func stageRow(_ s: Stage, count: Int) -> some View {
        Button { practice(s) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(stageTitle(s)).font(AppFont.text(18)).foregroundStyle(Palette.ink)
                    Text(T("\(s.titleKey).sub")).font(AppFont.small).foregroundStyle(Palette.muted)
                    if typeSize.isAccessibilitySize { stageCount(count) }
                }
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                if !typeSize.isAccessibilitySize { stageCount(count) }
                Chevron().opacity(count == 0 ? 0 : 1)
            }
            .padding(.vertical, 10).frame(minHeight: 66).contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
        .disabled(count == 0)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("topics.stage.a11y", stageTitle(s), count))
        .accessibilityAddTraits(.isButton)
    }

    private func stageCount(_ count: Int) -> some View {
        Text("\(count)").font(AppFont.number(32)).foregroundStyle(count == 0 ? Palette.muted : Palette.ink).lineLimit(1)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private func topicRow(_ t: Topic) -> some View {
        let c = store.counts(topic: t)
        let all = store.questions(topic: t)
        return row(T(t.titleKey), T("topics.row", c[.shaky] ?? 0, c[.solid] ?? 0, all.count)) {
            start(all.shuffled(), kind: .topic(t))
        }
        .accessibilityHint(T("topics.a11y.hint"))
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
                .textInputAutocapitalization(.never).autocorrectionDisabled().submitLabel(.search)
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
