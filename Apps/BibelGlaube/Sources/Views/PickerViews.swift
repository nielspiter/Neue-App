import SwiftUI
import SwiftData
import PhotoCore

/// Stellenwahl (Entwurf „Zwei Spalten“, Empfehlung): Bücher links, Kapitel rechts gleichzeitig sichtbar, darüber die
/// zuletzt gelesenen Stellen; jede Stelle in 2 Tipps, ohne Auf- und Zuklappen. Die Kapitel sind Blätter: golden = gelesen.
struct BookPickerView: View {
    let current: ChapterRef
    let onPick: (ChapterRef, Int?) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var readChapters: [ReadChapter]
    @Query private var enrollments: [PlanEnrollment]
    @State private var newTestament: Bool
    /// Nur bei sehr großer Schrift (eine Spalte): erst Bücher, nach dem Tipp auf ein Buch dessen Kapitel.
    @State private var showsChapters = false
    @State private var book: String
    @State private var typed = ""
    @State private var typedFailure: RefParser.Failure?
    /// Mehrere Bücher können gemeint sein (italienisch „Gn“), oder das Kürzel kommt aus einer anderen Sprache: zur Wahl statt geraten.
    @State private var typedChoices: [VerseRef] = []
    @State private var showSearch = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var tabLine

    init(current: ChapterRef, onPick: @escaping (ChapterRef, Int?) -> Void) {
        self.current = current
        self.onPick = onPick
        _newTestament = State(initialValue: Bible.book(current.book)?.isNewTestament ?? true)
        _book = State(initialValue: current.book)
    }

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 3)
    private var books: [BookInfo] { newTestament ? Bible.newTestament : Bible.oldTestament }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageHeader(title: T("picker.title"), onBack: nil, inset: 104) {
                RoundButton(symbol: "magnifyingglass", label: T("search.title")) { showSearch = true }
                RoundButton(symbol: "xmark", label: T("common.close")) { dismiss() }
            }
            .padding(.top, 8)

            // Stelle eintippen (aus dem Entwurf „Stelle eintippen“, Bedingung der Design-Abstimmung).
            HStack(spacing: 8) {
                Image(systemName: "text.cursor").foregroundStyle(Palette.muted).accessibilityHidden(true)
                TextField(T("picker.goto"), text: $typed, prompt: Text(T("picker.goto")).foregroundStyle(Palette.hint))
                    .font(AppFont.text(17))
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .onSubmit(goToTyped)
                    .onChange(of: typed) { _, _ in
                        typedFailure = nil
                        typedChoices = []
                    }
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 48)
            .background(Palette.card, in: Capsule())
            .overlay { if typedFailure != nil { Capsule().strokeBorder(Palette.accent, lineWidth: 1) } }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            if let typedFailure {
                Text(T(typedFailure == .missing ? "picker.notFound" : "picker.unclear")).font(.footnote).foregroundStyle(Palette.muted)
                    .padding(.horizontal, 24).padding(.top, 4)
            }

            let recent = RecentChapters.load()
            if !typedChoices.isEmpty {
                placeRow(T("picker.which"), typedChoices) { choice in
                    // Vers 0: nur ein Kapitel getippt.
                    let chapter = ChapterRef(book: choice.book, chapter: choice.chapter)
                    placeButton(choice.verse > 0 ? choice.label : chapter.label) { pick(chapter, verse: choice.verse > 0 ? choice.verse : nil) }
                }
            } else if !recent.isEmpty {
                placeRow(T("picker.recent"), recent) { r in placeButton(r.label) { pick(r) } }
            }

            HStack(spacing: 22) {
                testamentTab(T("picker.ot"), on: !newTestament) { switchTestament(false) }
                testamentTab(T("picker.nt"), on: newTestament) { switchTestament(true) }
                Spacer()
            }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: newTestament)
            .padding(.horizontal, 24)
            .hairlineBelow()

            if typeSize.isAccessibilitySize {
                singleColumn
            } else {
                twoColumns
            }
        }
        .paperBackground()
        .tint(Palette.accent)
        .sheet(isPresented: $showSearch) { SearchSheet { dismiss() } }
    }

    /// Überschrift und darunter Stellen nebeneinander: zuletzt gelesen oder, was mit der getippten Stelle gemeint sein kann.
    private func placeRow<Place: Hashable, Item: View>(_ title: String, _ places: [Place], @ViewBuilder item: @escaping (Place) -> Item) -> some View {
        Group {
            Text(title)
                .font(.subheadline.weight(.semibold)).foregroundStyle(Palette.muted)
                .padding(.horizontal, 24).padding(.top, 12)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) { ForEach(places, id: \.self) { item($0) } }
                    .padding(.horizontal, 24)
            }
            .accessibilityLabel(title)
        }
    }

    private func placeButton(_ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Palette.ink)
                .padding(.horizontal, 12)
                .frame(minHeight: 36)
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Palette.line, lineWidth: 1))
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Bücher links, Kapitel rechts (normale Schriftgrößen).
    private var twoColumns: some View {
        HStack(alignment: .top, spacing: 12) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        ForEach(books) { b in
                            bookButton(b).id(b.code)
                        }
                    }
                    .padding(.vertical, 10)
                }
                .onAppear { proxy.scrollTo(book, anchor: .center) }
            }
            .frame(width: 160)

            ScrollView {
                chapterGrid.padding(.vertical, 16)
            }
        }
        .padding(.horizontal, 24)
    }

    /// Sehr große Schrift (Entwurfs-Abstimmung): eine Spalte, erst Bücher, dann Kapitel.
    @ViewBuilder
    private var singleColumn: some View {
        if showsChapters {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Button { showsChapters = false } label: {
                        Label(T("picker.allBooks"), systemImage: "chevron.left")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Palette.accent)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    chapterGrid
                }
                .padding(.vertical, 12)
            }
            .padding(.horizontal, 24)
        } else {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        ForEach(books) { b in
                            bookButton(b).id(b.code)
                        }
                    }
                    .padding(.vertical, 10)
                }
                .onAppear { proxy.scrollTo(book, anchor: .center) }
            }
            .padding(.horizontal, 24)
        }
    }

    private func testamentTab(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(on ? Palette.ink : Palette.muted)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 8)
                .frame(minHeight: 44)
                .overlay(alignment: .bottom) {
                    // Eine Linie für beide Reiter: Sie gleitet hinüber.
                    if on { Rectangle().fill(Palette.accent).frame(height: 3).matchedGeometryEffect(id: "line", in: tabLine) }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func bookButton(_ b: BookInfo) -> some View {
        let on = b.code == book
        return Button {
            Haptics.tick()
            book = b.code
            if typeSize.isAccessibilitySize { showsChapters = true }
        } label: {
            Text(b.name)
                .font(AppFont.text(16).weight(on ? .bold : .regular))
                .foregroundStyle(on ? Palette.accent : Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading)
                .background(on ? Palette.tint : Color.clear, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    @ViewBuilder
    private var chapterGrid: some View {
        if let info = Bible.book(book) {
            let read = ReadingLog.allRead(chapters: readChapters, enrollments: enrollments)
            VStack(alignment: .leading, spacing: 8) {
                Text("\(info.name) · \(info.chapters)")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Palette.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                LazyVGrid(columns: columns, spacing: 6) {
                    ForEach(1...info.chapters, id: \.self) { c in
                        let ref = ChapterRef(book: info.code, chapter: c)
                        let done = read.contains(ref)
                        let on = current == ref
                        Button { pick(ref) } label: {
                            LeafCell(text: "\(c)", isDone: done, isCurrent: on, height: 48)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(ref.label)
                        .accessibilityValue(done ? T("week.read") : "")
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
            }
        }
    }

    private func switchTestament(_ nt: Bool) {
        guard nt != newTestament else { return }
        newTestament = nt
        showsChapters = false
        let list = nt ? Bible.newTestament : Bible.oldTestament
        if !list.contains(where: { $0.code == book }) {
            book = list.contains(where: { $0.code == current.book }) ? current.book : (list.first?.code ?? book)
        }
    }

    private func goToTyped() {
        let hits = RefParser.options(typed)
        if let hit = RefParser.only(hits) {
            pick(hit.chapter, verse: hit.verse)
        } else if hits.isEmpty {
            typedFailure = RefParser.failure(typed)
        } else {
            typedChoices = hits.map { VerseRef(book: $0.chapter.book, chapter: $0.chapter.chapter, verse: $0.verse ?? 0) }
        }
    }

    private func pick(_ ref: ChapterRef, verse: Int? = nil) {
        onPick(ref, verse)
        dismiss()
    }
}

/// Suche im Bibeltext als Blatt von unten (aus der Stellenwahl).
struct SearchSheet: View {
    /// Nach dem Öffnen eines Treffers schließt auch die Stellenwahl darunter.
    let onOpened: () -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(AppNav.self) private var nav

    var body: some View {
        SearchContent { ref in
            nav.open(ChapterRef(book: ref.book, chapter: ref.chapter), verse: ref.verse)
            onOpened()
        }
        .sheetPage(T("search.title")) { dismiss() }
        .tint(Palette.accent)
    }
}

/// Suche als Seite unter „Entdecken“.
struct SearchPage: View {
    @Environment(AppNav.self) private var nav

    var body: some View {
        SearchContent(onOpen: { ref in nav.open(ChapterRef(book: ref.book, chapter: ref.chapter), verse: ref.verse) },
                      onTopic: { nav.discoverPath.append(.topic($0.id)) })
            .subPage(T("search.title"))
    }
}

/// Suchfeld und Treffer (auch im Reiter „Entdecken“ benutzt). Die letzte Suche bleibt stehen, solange die App läuft.
struct SearchContent: View {
    let onOpen: (VerseRef) -> Void
    /// Öffnet die Seite eines Themas; `nil`, wo es von der Suche aus keinen Weg dorthin gibt.
    var onTopic: ((VerseTopic) -> Void)? = nil
    @Environment(AppNav.self) private var nav
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neue Gestaltung: Suchen, die statt der leeren etwas finden.
    @State private var near: [SearchNear] = []
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @State private var query = ""
    @State private var result = BibleText.SearchResult()
    @State private var searched = ""
    @FocusState private var focused: Bool

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                field.padding(.top, 8)
                // Wer eine Stelle statt eines Wortes tippt („Joh 3,16“), kommt direkt hin.
                // Ist die Kurzform mehrdeutig, steht jede mögliche Stelle da.
                let places = typedPlaces
                ForEach(places) { place in
                    Button { onOpen(place) } label: { LineRow(title: T("search.open", place.label)) }
                        .buttonStyle(.plain)
                        .hairlineBelow()
                        .padding(.top, 8)
                }
                if !searched.isEmpty && !(!places.isEmpty && result.hits.isEmpty) {
                    if result.total == 0 && isBold {
                        NoHitsView(query: searched.trimmingCharacters(in: .whitespacesAndNewlines), near: near, translation: translation,
                                   onSearch: { part in
                                       focused = false
                                       query = part
                                   }, onTopic: onTopic)
                            .padding(.top, 26)
                    } else {
                        SectionLabel(countText).padding(.top, 20).padding(.bottom, 4)
                        ForEach(result.hits.indices, id: \.self) { i in hitRow(result.hits[i]) }
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .paperBackground()
        .onChange(of: query) { _, new in
            nav.searchQuery = new
            if new.trimmingCharacters(in: .whitespaces).count >= 3 {
                run()
            } else {
                searched = ""
                result = BibleText.SearchResult()
            }
        }
        // Andere Übersetzung: dieselbe Suche im neuen Text.
        .onChange(of: translationRaw) { _, _ in if !searched.isEmpty { run() } }
        .onAppear {
            if let word = ShotArgs.text("shotSearch") {
                query = word
            } else if ShotArgs.once("showSearchDemo") { query = T("demo.search") } else if query.isEmpty { query = nav.searchQuery }
            // Neue Suche: gleich tippen. Mit gemerkter Suche stehen die Treffer frei.
            if query.isEmpty { focused = true }
        }
    }

    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    private var field: some View {
        SearchCapsule {
            TextField(T("search.placeholder"), text: $query, prompt: Text(T("search.placeholder")).foregroundStyle(Palette.hint))
                .font(.body)
                .foregroundStyle(Palette.ink)
                .submitLabel(.search)
                .onSubmit(run)
                .autocorrectionDisabled()
                .focused($focused)
        }
    }

    private func hitRow(_ hit: (VerseRef, String)) -> some View {
        Button { onOpen(hit.0) } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(hit.0.label).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent)
                Text(hit.1).font(AppFont.scripture(17)).foregroundStyle(Palette.ink).lineLimit(3).multilineTextAlignment(.leading)
            }
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hairlineBelow()
    }

    private var typedPlaces: [VerseRef] {
        guard query.rangeOfCharacter(from: .decimalDigits) != nil else { return [] }
        return RefParser.options(query).map { VerseRef(book: $0.chapter.book, chapter: $0.chapter.chapter, verse: $0.verse ?? 1) }
    }

    /// Ehrliche Anzahl: auch, wenn nur die ersten Treffer gezeigt werden.
    private var countText: String {
        if result.total == 0 { return T("search.none") }
        if result.total > result.hits.count { return T("search.countOf", result.hits.count, result.total) }
        return T(result.total == 1 ? "search.count1" : "search.count", result.total)
    }

    private func run() {
        let q = query
        let t = translation
        let helps = isBold
        Task.detached(priority: .userInitiated) {
            let bible = Bible.text(t)
            let found = bible?.search(q) ?? BibleText.SearchResult()
            var others: [SearchNear] = []
            if helps, found.total == 0 {
                // Wer noch tippt, wartet nicht auf Vorschläge zu einem halben Wort.
                let isCurrent = await MainActor.run { q == query }
                if isCurrent { others = bible?.near(q) ?? [] }
            }
            let nearby = others
            await MainActor.run {
                if q == query {
                    result = found
                    near = nearby
                    searched = q
                }
            }
        }
    }
}
