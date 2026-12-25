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
    @State private var typedFailed = false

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
            HStack {
                Text(T("picker.title"))
                    .font(AppFont.head(22, relativeTo: .title2).weight(.bold))
                    .foregroundStyle(Palette.ink)
                    .titleSize()
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.body.weight(.semibold)).foregroundStyle(Palette.muted)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(T("common.close"))
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)

            // Stelle eintippen (aus dem Entwurf „Stelle eintippen“, Bedingung der Design-Abstimmung).
            HStack(spacing: 8) {
                Image(systemName: "text.cursor").foregroundStyle(Palette.muted).accessibilityHidden(true)
                TextField(T("picker.goto"), text: $typed, prompt: Text(T("picker.goto")).foregroundStyle(Palette.hint))
                    .font(AppFont.text(17))
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .onSubmit(goToTyped)
                    .onChange(of: typed) { _, _ in typedFailed = false }
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(typedFailed ? Palette.accent : Palette.line, lineWidth: 1))
            .padding(.horizontal, 18)
            .padding(.top, 8)
            if typedFailed {
                Text(T("picker.notFound")).font(.footnote).foregroundStyle(Palette.muted)
                    .padding(.horizontal, 18).padding(.top, 4)
            }

            let recent = RecentChapters.load()
            if !recent.isEmpty {
                Text(T("picker.recent"))
                    .font(.subheadline.weight(.semibold)).foregroundStyle(Palette.muted)
                    .padding(.horizontal, 18).padding(.top, 12)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(recent, id: \.self) { r in
                            Button { pick(r) } label: {
                                Text(r.label)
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
                    }
                    .padding(.horizontal, 18)
                }
                .accessibilityLabel(T("picker.recent"))
            }

            HStack(spacing: 22) {
                testamentTab(T("picker.ot"), on: !newTestament) { switchTestament(false) }
                testamentTab(T("picker.nt"), on: newTestament) { switchTestament(true) }
                Spacer()
            }
            .padding(.horizontal, 18)
            .hairlineBelow()

            if typeSize.isAccessibilitySize {
                singleColumn
            } else {
                twoColumns
            }
        }
        .paperBackground()
        .tint(Palette.accent)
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
            .frame(width: 168)

            ScrollView {
                chapterGrid.padding(.vertical, 16)
            }
        }
        .padding(.horizontal, 18)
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
            .padding(.horizontal, 18)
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
            .padding(.horizontal, 18)
        }
    }

    private func testamentTab(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(on ? Palette.ink : Palette.muted)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 8)
                .frame(minHeight: 44)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(on ? Palette.accent : Color.clear).frame(height: 3)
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
                            LeafCell(text: "\(c)", isDone: done, isCurrent: on, height: 48, fill: Palette.card)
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
        if let hit = RefParser.existing(typed) { pick(hit.chapter, verse: hit.verse) } else { typedFailed = true }
    }

    private func pick(_ ref: ChapterRef, verse: Int? = nil) {
        onPick(ref, verse)
        dismiss()
    }
}

/// Suche im Bibeltext.
struct SearchSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppNav.self) private var nav
    var body: some View {
        NavigationStack {
            SearchContent { ref in
                nav.open(ChapterRef(book: ref.book, chapter: ref.chapter), verse: ref.verse)
                dismiss()
            }
            .navigationTitle(T("search.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
        }
        .tint(Palette.accent)
    }
}

/// Suchfeld und Treffer (auch im Reiter „Entdecken“ benutzt). Die letzte Suche bleibt stehen, solange die App läuft.
struct SearchContent: View {
    let onOpen: (VerseRef) -> Void
    @Environment(AppNav.self) private var nav
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @State private var query = ""
    @State private var result = BibleText.SearchResult()
    @State private var searched = ""

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }

    var body: some View {
        List {
            Section {
                HStack {
                    Image(systemName: "magnifyingglass").foregroundStyle(Palette.muted)
                    TextField(T("search.placeholder"), text: $query, prompt: Text(T("search.placeholder")).foregroundStyle(Palette.hint))
                        .submitLabel(.search)
                        .onSubmit(run)
                        .autocorrectionDisabled()
                }
                .frame(minHeight: 44)
                .listRowBackground(Palette.card)
            }
            // Wer eine Stelle statt eines Wortes tippt („Joh 3,16“), kommt direkt hin.
            if let place = typedPlace {
                Section {
                    Button { onOpen(place) } label: {
                        Label(T("search.open", place.label), systemImage: "book")
                            .foregroundStyle(Palette.accent)
                            .frame(minHeight: 44)
                    }
                }
            }
            if !searched.isEmpty && !(typedPlace != nil && result.hits.isEmpty) {
                Section(countText) {
                    ForEach(result.hits.indices, id: \.self) { i in
                        let hit = result.hits[i]
                        Button { onOpen(hit.0) } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(hit.0.label).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent)
                                Text(hit.1).font(AppFont.scripture(17)).foregroundStyle(Palette.ink).lineLimit(3)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .contentMargins(.top, 8, for: .scrollContent)
        .listSectionSpacing(.compact)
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
            if ShotArgs.once("showSearchDemo") { query = T("demo.search") } else if query.isEmpty { query = nav.searchQuery }
        }
    }

    private var typedPlace: VerseRef? {
        guard query.rangeOfCharacter(from: .decimalDigits) != nil, let hit = RefParser.existing(query) else { return nil }
        return VerseRef(book: hit.chapter.book, chapter: hit.chapter.chapter, verse: hit.verse ?? 1)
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
        Task.detached(priority: .userInitiated) {
            let found = Bible.text(t)?.search(q) ?? BibleText.SearchResult()
            await MainActor.run {
                if q == query {
                    result = found
                    searched = q
                }
            }
        }
    }
}
