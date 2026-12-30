import SwiftUI
import PhotoCore

/// Themen: ein Balken mit den vier Stufen des Lernkastens, ein Knopf für das Unsichere, darunter die Themenbereiche und zwei
/// gezielte Übungsarten. Die Suche steckt hinter der Lupe. Jede Zeile und jede Zahl startet eine Runde.
struct TopicsView: View {
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var query = ""
    @State private var searching = false
    @State private var reading = false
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
                Text(T("topics.own", store.bank.count) + "\n" + T("questions.stand")).font(AppFont.text(15)).foregroundStyle(Palette.muted)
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
                        .padding(.trailing, 24).accessibilityHidden(true)
                }
            }
            .padding(.top, 22)
            ForEach(ordered) { t in
                topicRow(t)
                StopLine()
            }
            row(T("topics.read"), T("topics.readSub")) { reading = true }
            StopLine()
            heading(T("topics.special"))
            special
        }
        .sheet(isPresented: $reading) { TopicReader(topic: UserDefaults.standard.string(forKey: "shotTopic").flatMap(Topic.init(rawValue:))) }
        // Nur für automatische Bildschirmfotos: `-shotOpen read`, mit `-shotTopic <Thema>` gleich die Seite des Themas.
        .onAppear { if UserDefaults.standard.string(forKey: "shotOpen") == "read" { reading = true } }
    }

    // MARK: Lernkasten

    private static let stageOrder: [Stage] = [.shaky, .new, .almost, .solid]

    /// Gelb nur für das, was schon sicher sitzt; das Unsichere steht in Tinte am Anfang.
    private static func color(_ s: Stage) -> Color {
        switch s {
        case .shaky: Palette.ink
        case .new: Palette.unseen
        case .almost: Palette.outline
        case .solid: Palette.marker
        }
    }

    /// Balken im Verhältnis der Fragen, darunter vier antippbare Zahlen als Legende; bei sehr großer Schrift untereinander.
    private func stages(_ counts: [Stage: Int]) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(alignment: .top, spacing: 8))
        return VStack(alignment: .leading, spacing: 14) {
            stageBar(counts)
            layout {
                ForEach(Array(Self.stageOrder.enumerated()), id: \.element) { i, s in
                    if i > 0, !big { Spacer(minLength: 0) }
                    stageNumber(s, count: counts[s] ?? 0)
                }
            }
        }
    }

    private func stageBar(_ counts: [Stage: Int]) -> some View {
        let shown = Self.stageOrder.filter { (counts[$0] ?? 0) > 0 }
        let total = CGFloat(max(1, counts.values.reduce(0, +)))
        let gaps = 3 * CGFloat(max(0, shown.count - 1))
        return GeometryReader { geo in
            let room = max(0, geo.size.width - gaps)
            HStack(spacing: 3) {
                ForEach(shown, id: \.self) { s in
                    let part = CGFloat(counts[s] ?? 0) / total
                    Rectangle().fill(Self.color(s)).frame(width: room * part)
                }
            }
        }
        .frame(height: 12).clipShape(Capsule()).accessibilityHidden(true)
    }

    private func stageNumber(_ s: Stage, count: Int) -> some View {
        let layout = big ? AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 14)) : AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
        return Button { practice(s) } label: {
            layout {
                Text(verbatim: "\(count)").font(AppFont.number(34)).tracking(-1).foregroundStyle(Palette.ink).lineLimit(1)
                    .frame(minWidth: big ? 90 : 0, alignment: .leading)
                HStack(spacing: 6) {
                    Circle().fill(Self.color(s)).frame(width: 8, height: 8)
                    Text(T(s.titleKey)).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                        .lineLimit(1).minimumScaleFactor(0.75)
                }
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

    /// Themenbereich: Name, darunter ausgeschrieben die unsicheren Fragen, rechts, wie viele schon sicher sitzen.
    private func topicRow(_ t: Topic) -> some View {
        let c = store.counts(topic: t)
        let all = store.questions(topic: t)
        let shaky = c[.shaky] ?? 0, solid = c[.solid] ?? 0
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 8))
        return Button { start(all.shuffled(), kind: .topic(t)) } label: {
            HStack(spacing: 14) {
                layout {
                    topicName(t, shaky: shaky)
                    if !big { Spacer(minLength: 0) }
                    Text(T(big ? "topics.solidLong" : "quiz.count", solid, all.count)).font(AppFont.body).foregroundStyle(Palette.muted)
                        .lineLimit(1).minimumScaleFactor(0.7).layoutPriority(big ? 0 : 1)
                }
                if big { Spacer(minLength: 0) }
                Chevron()
            }
            .padding(.vertical, 8).frame(minHeight: 52).contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T(t.titleKey) + ", " + T("topics.row", shaky, solid, all.count))
        .accessibilityHint(T("topics.a11y.hint"))
        .accessibilityAddTraits(.isButton)
    }

    private func topicName(_ t: Topic, shaky: Int) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(T(t.titleKey)).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            if shaky > 0 {
                Text(T("topics.shaky", shaky)).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
        }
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

/// Nachlesen: je Thema eine kurze Seite. Aus einer Frage öffnet sie sich gleich beim Thema, aus „Themen“ mit der Auswahl.
struct TopicReader: View {
    @Environment(\.dismiss) private var dismiss
    @State private var topic: Topic?
    private let pages: [TopicPage]
    /// Mit Auswahl geöffnet: Von der Seite geht es dorthin zurück.
    private let choosing: Bool

    init(topic: Topic? = nil) {
        _topic = State(initialValue: topic)
        choosing = topic == nil
        pages = TopicPages.load(language: ContentLang.current)
    }

    private var page: TopicPage? { pages.first { $0.topic == topic } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    if choosing, topic != nil { IconButton(symbol: "chevron.left", label: T("topics.read")) { topic = nil } }
                    Spacer()
                    IconButton(symbol: "xmark", label: T("common.close")) { dismiss() }
                }
                .padding(.vertical, 12)
                ScreenTitle(text: T(topic?.titleKey ?? "topics.read"))
                Text(T(topic == nil ? "topics.readSub" : "topics.readStand")).font(AppFont.text(15)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 4).padding(.bottom, 14)
                if let page { points(page) } else { choice }
            }
            .padding(.horizontal, 24).padding(.bottom, 32)
        }
        .id(topic)
        .asphalt()
        .presentationDragIndicator(.visible)
    }

    private var choice: some View {
        ForEach(pages) { p in
            Button { topic = p.topic } label: {
                HStack(spacing: 14) {
                    Text(T(p.topic.titleKey)).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Chevron()
                }
                .padding(.vertical, 8).frame(minHeight: 52).contentShape(Rectangle())
            }
            .buttonStyle(QuietPress())
            StopLine()
        }
    }

    private func points(_ page: TopicPage) -> some View {
        ForEach(page.points, id: \.title) { p in
            VStack(alignment: .leading, spacing: 4) {
                Text(p.title).font(AppFont.bodyBold).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                Text(p.text).font(AppFont.body).foregroundStyle(Palette.ink)
                Text(p.source).font(AppFont.small).foregroundStyle(Palette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 14)
            StopLine()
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
                    .datePickerStyle(.graphical).labelsHidden().tint(Palette.ink)
                    .environment(\.locale, AppLang.locale).environment(\.calendar, TextLanguage.calendar)
                LaneButton(title: T("common.save"), systemImage: "checkmark") { store.setExamDate(draft); dismiss() }
                UnderlineButton(title: T("me.noDateYet")) { store.setExamDate(nil); dismiss() }
            }
            .padding(24)
        }
        .asphalt()
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .onAppear { draft = Self.initialDraft(exam: store.data.examDate) }
    }

    /// Ein Termin ab heute steht wieder da, auch der von heute früh: Sonst schöbe „Speichern“ ihn still um vier Wochen.
    static func initialDraft(exam: Date?, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date {
        if let exam, exam >= calendar.startOfDay(for: now) { return exam }
        return calendar.date(byAdding: .day, value: 28, to: now) ?? now
    }
}
