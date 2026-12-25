import SwiftUI
import SwiftData
import PhotoCore

/// Entdecken: oben die Suche, darunter das Thema des Tages mit einem Vers und alle weiteren Themen.
struct DiscoverView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        @Bindable var nav = nav
        let today = VerseTopic.all[DailyTopic.index(for: nav.today)]
        NavigationStack(path: $nav.discoverPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TabTitle(title: T("tab.discover")) { EmptyView() }
                    searchButton.padding(.top, 8)
                    topicOfTheDay(today).padding(.top, 26)
                    topicList(without: today).padding(.top, 14)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
            .statusBarCover()
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: DiscoverRoute.self) { route in
                switch route {
                case .search:
                    SearchPage()
                case .topic(let id):
                    if let topic = VerseTopic.all.first(where: { $0.id == id }) { TopicDetail(topic: topic) }
                }
            }
        }
        .onAppear {
            // Bildschirmfotos: `-seedDemo YES -showDiscover YES` öffnet die Suche.
            if ShotArgs.once("showDiscover") { nav.discoverPath = [.search] }
        }
    }

    private var searchButton: some View {
        Button { nav.discoverPath = [.search] } label: {
            SearchCapsule {
                Text(T("search.placeholder")).font(.body).foregroundStyle(Palette.hint).lineLimit(1).minimumScaleFactor(0.7)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("search.title"))
    }

    // MARK: Thema des Tages

    private func topicOfTheDay(_ topic: VerseTopic) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionLabel(T("discover.today"))
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(topic.title)
                        .font(AppFont.pageTitle)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .titleSize()
                        .accessibilityAddTraits(.isHeader)
                    Text(T("discover.fromBooks", topic.refs.count, topic.books.count))
                        .font(.subheadline)
                        .foregroundStyle(Palette.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if !isLarge { topicBook(topic) }
            }
            dayVerse(topic)
        }
    }

    /// Je Buch, aus dem das Thema Verse hat, ein stehendes Blatt.
    private func topicBook(_ topic: VerseTopic) -> some View {
        let places = topic.books.map { ChapterRef(book: Bible.books[$0].code, chapter: 1) }
        return OpenBook(read: [], leaves: places.map { BookLeaf(ref: $0, state: .plain) }, place: places[safe: places.count / 2] ?? nav.reader,
                        height: 92, bodyHeight: 40, spread: 0.4, top: 6, drop: 0)
            .frame(width: 158)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private func dayVerse(_ topic: VerseTopic) -> some View {
        let bible = Bible.text(translation)
        if let ref = DailyTopic.verse(topic, text: { bible?.text($0) }), let text = bible?.text(ref) {
            Text(Bible.quoted(AppRecipe.keepLastWordsTogether(Bible.quote(text))))
                .font(.title3)
                .lineSpacing(2)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .titleSize()
                .padding(.top, 16)
            AdaptiveStack(spacing: 12) {
                Button { nav.open(ChapterRef(book: ref.book, chapter: ref.chapter), verse: ref.verse) } label: {
                    Text(ref.label.unbroken).font(.subheadline).foregroundStyle(Palette.muted)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("action.read"))
                Button { nav.discoverPath = [.topic(topic.id)] } label: { LinkLabel(T("discover.allVerses")) }
                    .buttonStyle(.plain)
            }
        }
    }

    // MARK: Weitere Themen

    private func topicList(without today: VerseTopic) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .lastTextBaseline, spacing: 12) {
                SectionTitle(T("discover.topics"))
                if !isLarge {
                    scale
                    RowArrow().hidden()
                }
            }
            ForEach(VerseTopic.all.filter { $0.id != today.id }) { topic in
                NavigationLink(value: DiscoverRoute.topic(topic.id)) { row(topic) }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(topic.title), \(topic.bookNames())")
                    .hairlineBelow()
            }
        }
    }

    /// Beschriftet die Linien darunter: links das erste, rechts das letzte Buch der Bibel.
    private var scale: some View {
        HStack(spacing: 4) {
            Text(Bible.books.first?.name ?? "")
            Spacer(minLength: 0)
            Text(Bible.books.last?.name ?? "")
        }
        .font(.caption)
        .foregroundStyle(Palette.muted)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(width: Self.lineWidth)
        .accessibilityHidden(true)
    }

    private static let lineWidth: CGFloat = 136

    /// Name des Themas und zwei seiner Bücher, daneben, wo in der Bibel alle seine Verse stehen.
    private func row(_ topic: VerseTopic) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(topic.title).font(.body).foregroundStyle(Palette.ink)
                Text(topic.bookNames(most: 2)).font(.footnote).foregroundStyle(Palette.muted)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if !isLarge { PlaceLine(books: topic.books).frame(width: Self.lineWidth, height: 16) }
            RowArrow()
        }
        .padding(.vertical, 8)
        .frame(minHeight: 60)
        .contentShape(Rectangle())
    }
}

/// Die Bibel als Linie, links 1. Mose, rechts Offenbarung; je Buch des Themas ein Strich an seinem Platz.
private struct PlaceLine: View {
    let books: [Int]

    var body: some View {
        Canvas { context, size in
            var line = Path()
            line.move(to: CGPoint(x: 0, y: size.height - 2))
            line.addLine(to: CGPoint(x: size.width, y: size.height - 2))
            context.stroke(line, with: .color(Palette.leafLine), lineWidth: 1.5)
            for book in books {
                let x = 1.1 + CGFloat(book) * (size.width - 2.2) / 65
                var mark = Path()
                mark.move(to: CGPoint(x: x, y: size.height - 2))
                mark.addLine(to: CGPoint(x: x, y: 2))
                context.stroke(mark, with: .color(Palette.accent), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
            }
        }
    }
}

/// Themen mit ausgewählten Versen (eigene Auswahl, nur Stellenangaben; Text aus der gemeinfreien Übersetzung).
struct VerseTopic: Identifiable, Hashable {
    let id: String
    let refs: [VerseRef]
    var title: String { T("vtopic.\(id)") }
    /// Plätze der Bücher dieses Themas in der Bibel, je Buch einer.
    var books: [Int] { Set(refs.compactMap { Bible.order[$0.book] }).sorted() }
    /// Buchnamen in der Reihenfolge der Verse, immer ungekürzt: „Psalmen, Matthäus“.
    func bookNames(most: Int = .max) -> String {
        var seen: Set<String> = []
        let codes = refs.map(\.book).filter { seen.insert($0).inserted }
        return codes.prefix(most).map { Bible.book($0)?.name ?? $0 }.joined(separator: ", ")
    }

    static func r(_ b: String, _ c: Int, _ v: Int) -> VerseRef { VerseRef(book: b, chapter: c, verse: v) }

    static let all: [VerseTopic] = [
        VerseTopic(id: "comfort", refs: [r("PSA", 23, 4), r("MAT", 11, 28), r("2CO", 1, 3), r("PSA", 34, 18), r("REV", 21, 4), r("ISA", 66, 13)]),
        VerseTopic(id: "fear", refs: [r("ISA", 41, 10), r("JOS", 1, 9), r("PSA", 27, 1), r("2TI", 1, 7), r("1JN", 4, 18), r("PSA", 56, 3)]),
        VerseTopic(id: "hope", refs: [r("ROM", 15, 13), r("JER", 29, 11), r("LAM", 3, 26), r("ISA", 40, 31), r("HEB", 11, 1), r("ROM", 5, 5)]),
        VerseTopic(id: "peace", refs: [r("JHN", 14, 27), r("PHP", 4, 7), r("ISA", 26, 3), r("PSA", 4, 8), r("MAT", 5, 9), r("COL", 3, 15)]),
        VerseTopic(id: "thanks", refs: [r("PSA", 103, 2), r("1TH", 5, 18), r("PSA", 118, 24), r("COL", 3, 17), r("PSA", 136, 1), r("EPH", 5, 20)]),
        VerseTopic(id: "love", refs: [r("JHN", 3, 16), r("1CO", 13, 4), r("1CO", 13, 13), r("ROM", 8, 38), r("1JN", 4, 8), r("JHN", 15, 13)]),
        VerseTopic(id: "forgive", refs: [r("PSA", 103, 12), r("1JN", 1, 9), r("COL", 3, 13), r("ISA", 1, 18), r("EPH", 4, 32), r("MIC", 7, 18)]),
        VerseTopic(id: "trust", refs: [r("PRO", 3, 5), r("PSA", 37, 5), r("PSA", 46, 1), r("ISA", 43, 2), r("1PE", 5, 7), r("MAT", 6, 26)])
    ]
}

struct TopicDetail: View {
    let topic: VerseTopic
    @Environment(AppNav.self) private var nav
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(topic.refs, id: \.self) { ref in
                    Button { nav.open(ChapterRef(book: ref.book, chapter: ref.chapter), verse: ref.verse) } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(Bible.quote(Bible.text(translation)?.text(ref) ?? ""))
                                .font(.title3).foregroundStyle(Palette.ink)
                                .lineSpacing(2)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(ref.label).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent)
                        }
                        .padding(.vertical, 20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .hairlineBelow()
                }
            }
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .subPage(topic.title)
    }
}

/// Gebete (unter „Ich“): eigene Anliegen groß und ruhig, erhörte darunter kleiner mit Datum. Löschen per langem Drücken.
struct PrayersPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \Prayer.created, order: .reverse) private var prayers: [Prayer]
    @State private var draft = ""
    @State private var showPlus = false
    @FocusState private var focused: Bool

    private var isEmptyDraft: Bool { draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    private var needsPlus: Bool { FreeLimits.isReached(prayers.count, FreeLimits.prayers, hasAccess: core.purchases.hasAccess) }

    var body: some View {
        let open = prayers.filter { $0.answeredAt == nil }
        let answered = prayers.filter { $0.answeredAt != nil }
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if needsPlus { plusEntry } else { entry }
                if !open.isEmpty {
                    SectionLabel(T("prayer.open")).padding(.top, 32)
                    ForEach(open) { openRow($0) }
                }
                if !answered.isEmpty {
                    SectionLabel(T("prayer.answered")).padding(.top, 32)
                    ForEach(answered) { answeredRow($0) }
                }
                Text(T("prayer.privateShort"))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 20)
            }
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .subPage(T("discover.prayers"))
        .plusPage($showPlus)
    }

    private var entry: some View {
        HStack(spacing: 8) {
            TextField(T("prayer.placeholder"), text: $draft,
                      prompt: Text(T("prayer.placeholder")).foregroundStyle(Palette.hint), axis: .vertical)
                .font(.body)
                .foregroundStyle(Palette.ink)
                .focused($focused)
                .padding(.vertical, 14)
            Button(action: add) {
                Image(systemName: "plus")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(isEmptyDraft ? Palette.muted : Palette.onAccent)
                    .frame(width: 44, height: 44)
                    .background(isEmptyDraft ? Palette.track : Palette.accent, in: Circle())
            }
            .buttonStyle(.plain)
            .disabled(isEmptyDraft)
            .accessibilityLabel(T("prayer.add"))
        }
        .padding(.leading, 16)
        .padding(.trailing, 6)
        .frame(minHeight: 56)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    /// Gratis ist ein Anliegen. Statt eines Felds, das erst nach dem Tippen absagt, steht hier gleich „Plus“.
    private var plusEntry: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button { showPlus = true } label: {
                HStack(spacing: 12) {
                    Text(T("prayer.more")).font(.body).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    PlusTag()
                    RowArrow()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .frame(minHeight: 56)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Text(T("prayer.freeNote"))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func openRow(_ prayer: Prayer) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(prayer.text)
                .font(.title)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .titleSize()
                .padding(.top, 10)
            AdaptiveStack(spacing: 12) {
                Text(T("prayer.since", Self.day(prayer.created)))
                    .font(.subheadline).foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button { setAnswered(prayer, true) } label: { LinkLabel(T("prayer.markAnswered")) }
                    .buttonStyle(.plain)
            }
            .padding(.bottom, 6)
        }
        .contentShape(Rectangle())
        .contextMenu { deleteButton(prayer) }
        .hairlineBelow()
    }

    private func answeredRow(_ prayer: Prayer) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(prayer.text)
                .font(.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
            AdaptiveStack(spacing: 12) {
                Text(T("prayer.answeredOn", Self.day(prayer.answeredAt ?? prayer.created)))
                    .font(.subheadline).foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button { setAnswered(prayer, false) } label: { LinkLabel(T("part.reopen")) }
                    .buttonStyle(.plain)
            }
        }
        .contentShape(Rectangle())
        .contextMenu { deleteButton(prayer) }
        .hairlineBelow()
    }

    private func deleteButton(_ prayer: Prayer) -> some View {
        Button(role: .destructive) {
            context.delete(prayer)
            try? context.save()
        } label: {
            Label(T("common.delete"), systemImage: "trash")
        }
    }

    /// „14. Dezember“, aus einem anderen Jahr mit Jahreszahl.
    static func day(_ date: Date, now: Date = CoreClock.now, calendar: Calendar = .current) -> String {
        let isThisYear = calendar.component(.year, from: date) == calendar.component(.year, from: now)
        let style: Date.FormatStyle = isThisYear ? .dateTime.day().month(.wide) : .dateTime.day().month(.wide).year()
        return date.formatted(style.locale(AppLang.locale)).unbroken
    }

    private func setAnswered(_ prayer: Prayer, _ isAnswered: Bool) {
        withAnimation { prayer.answeredAt = isAnswered ? CoreClock.now : nil }
        try? context.save()
        Haptics.tick()
    }

    private func add() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !needsPlus else { return }
        context.insert(Prayer(text: text))
        try? context.save()
        draft = ""
        focused = false
    }
}
