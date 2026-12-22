import SwiftUI
import PhotoCore

/// Themen: links die Straße bis zur Prüfung, daneben die vier Abschnitte des Lernkastens (neu, unsicher, fast, sicher) zum Üben,
/// dann der Prüfungstermin und alle Themenbereiche. „Suche und Filter“ klappt Freitextsuche und gezielte Filter auf.
struct TopicsView: View {
    @Environment(LearningStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var query = ""
    @State private var showFilters = UserDefaults.standard.string(forKey: "shotScroll") == "bottom"
    @State private var editDate = false

    private var ordered: [Topic] {
        var shaky: [Topic: Int] = [:]
        for t in Topic.allCases { shaky[t] = store.counts(topic: t)[.shaky] ?? 0 }
        return Topic.allCases.sorted { (a: Topic, b: Topic) -> Bool in
            let x = shaky[a] ?? 0, y = shaky[b] ?? 0
            return x == y ? a.rawValue < b.rawValue : x > y
        }
    }

    var body: some View {
        let counts = store.counts
        let road = store.road()
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    ScreenTitle(text: T("tab.topics"))
                    Spacer()
                    Text(T("topics.count", store.bank.count)).font(AppFont.small).foregroundStyle(Palette.muted)
                }
                Text(T("topics.lead")).font(AppFont.body).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 8)

                VStack(spacing: 0) {
                    ForEach(Stage.allCases, id: \.self) { s in
                        stageRow(s, count: counts[s] ?? 0)
                        if s != .solid { StopLine() }
                    }
                }
                .padding(.leading, RoadView.column + 20)
                .background(alignment: .leading) {
                    RoadView(axis: .vertical, stage: road.stage, total: road.total, progress: road.progress, goal: RoadText.goal(store))
                }
                .padding(.top, 20)

                mainButton(shaky: counts[.shaky] ?? 0, fresh: counts[.new] ?? 0).padding(.top, 20)
                HStack(alignment: .center, spacing: 12) {
                    Text(RoadText.caption(store)).font(AppFont.small).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    UnderlineButton(title: T("me.change")) { editDate = true }
                }
                .padding(.top, 8)

                Text(T("topics.byTopic")).font(AppFont.section).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader).padding(.top, 28).padding(.bottom, 4)
                ForEach(ordered) { t in
                    topicRow(t)
                    StopLine()
                }

                Button { withAnimation(.easeOut(duration: 0.2)) { showFilters.toggle() } } label: {
                    HStack {
                        Text(showFilters ? T("topics.less") : T("topics.more")).font(AppFont.section).foregroundStyle(Palette.ink)
                        Spacer()
                        Image(systemName: showFilters ? "chevron.up" : "chevron.down").foregroundStyle(Palette.muted).accessibilityHidden(true)
                    }
                    .frame(minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain).padding(.top, 20)
                if showFilters { filters }
                Text(T("legal.practice")).font(AppFont.small).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 24)
            }
            .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 32)
        }
        .shotScroll()
        .scrollDismissesKeyboard(.interactively)
        .sheet(isPresented: $editDate) { ExamDateSheet().environment(store) }
    }

    @ViewBuilder private func mainButton(shaky: Int, fresh: Int) -> some View {
        if shaky > 0 {
            LaneButton(title: T("topics.practiceShaky", shaky)) { practice(.shaky) }
        } else if fresh > 0 {
            LaneButton(title: T("topics.unseen", fresh)) { practice(.new) }
        }
    }

    private func start(_ qs: [Question], kind: Session.Kind = .mixed) { nav.practice(qs, kind: kind, store: store, core: core) }

    private func practice(_ stage: Stage) { start(store.bank.filter { store.state($0.id).stage == stage }.shuffled()) }

    private func stageTitle(_ s: Stage) -> String {
        let t = T(s.titleKey)
        return t.prefix(1).uppercased(with: AppLang.locale) + String(t.dropFirst())
    }

    private func stageRow(_ s: Stage, count: Int) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
        return Button { practice(s) } label: {
            layout {
                Text(stageTitle(s)).font(AppFont.text(18)).foregroundStyle(Palette.ink).frame(maxWidth: .infinity, alignment: .leading)
                Text("\(count)").font(AppFont.number(34)).foregroundStyle(count == 0 ? Palette.muted : Palette.ink).lineLimit(1)
            }
            .frame(minHeight: 72).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(count == 0)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("topics.stage.a11y", stageTitle(s), count))
        .accessibilityAddTraits(.isButton)
    }

    private func topicRow(_ t: Topic) -> some View {
        let c = store.counts(topic: t)
        let total = store.questions(topic: t).count
        return Button { start(store.questions(topic: t).shuffled(), kind: .topic(t)) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(T(t.titleKey)).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                    Text(T("topics.row", c[.shaky] ?? 0, c[.solid] ?? 0, total)).font(AppFont.small).foregroundStyle(Palette.muted)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: "arrow.right").foregroundStyle(Palette.muted).accessibilityHidden(true)
            }
            .padding(.vertical, 13).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("topics.a11y.hint"))
    }

    // MARK: Suche und Filter

    @ViewBuilder private var filters: some View {
        searchField.padding(.top, 8)
        if !query.trimmingCharacters(in: .whitespaces).isEmpty { searchResults.padding(.top, 10) }
        let numbers = store.bank.filter(\.isNumber)
        VStack(spacing: 10) {
            if !numbers.isEmpty {
                LaneButton(title: T("topics.numbers", numbers.count), systemImage: "number", filled: false) { start(numbers.shuffled()) }
            }
            if !store.newQuestions.isEmpty {
                LaneButton(title: T("topics.unseen", store.newQuestions.count), systemImage: "eye.slash", filled: false) { practice(.new) }
            }
            if !store.flagged.isEmpty {
                LaneButton(title: T("topics.flagged", store.flagged.count), systemImage: "bookmark", filled: false) {
                    start(store.flagged, kind: .flagged)
                }
            }
        }
        .padding(.top, 14)
    }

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
