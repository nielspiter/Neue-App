import SwiftUI
import SwiftData
import PhotoCore

/// Profil „Ich“: oben das eigene Buch mit allem Gelesenen und den Reitern der Markierungen (Tipp auf ein Blatt schlägt es auf), dann eine Suche über alle Notizen und Markierungen,
/// darunter nach Bibelbuch geordnet (oder nach Datum, nach Farbe); jede Notiz in höchstens 2 Tipps.
/// Darunter Lesezeichen und Gebete, dann Abzeichen und Herkunft der Texte. Die Einstellungen stehen oben rechts.
struct ProfileView: View {
    @Environment(AppNav.self) private var nav
    @Environment(BadgeStore.self) private var badges
    @Query private var marks: [VerseMark]
    @Query private var prayers: [Prayer]
    @Query private var enrollments: [PlanEnrollment]
    @Query private var readChapters: [ReadChapter]
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @State private var query = ""
    @State private var grouping: Grouping = .book
    @State private var showBook = false

    enum Grouping: Hashable { case book, date, color }

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    private var trimmedQuery: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var bookmarks: [VerseMark] { marks.filter(\.bookmarked) }

    var body: some View {
        @Bindable var nav = nav
        NavigationStack(path: $nav.mePath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TabTitle(title: T("tab.me")) {
                        RoundButton(symbol: "slider.horizontal.3", label: T("me.settings")) { nav.mePath = [.settings] }
                            .padding(.trailing, -8)
                    }
                    book.padding(.top, 10)
                    searchField.padding(.top, 18)
                    Color.clear.frame(height: 6)
                    if trimmedQuery.isEmpty {
                        // Ordnen lohnt sich erst bei einer größeren Sammlung (Design-Aufgabe D3).
                        if marks.count >= 10 { groupingChips.padding(.vertical, 6) }
                        collection
                    } else {
                        searchResults
                    }
                    links.padding(.top, 18)
                    Text(T("me.local"))
                        .font(.footnote)
                        .foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 16)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
            .statusBarCover()
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: MeRoute.self) { page($0) }
        }
        .tint(Palette.accent)
        .sheet(isPresented: $showBook) { BookSheet() }
        .onAppear { if ShotArgs.once("showSettings") { nav.mePath = [.settings] } }
    }

    @ViewBuilder
    private func page(_ route: MeRoute) -> some View {
        switch route {
        case .settings: SettingsPage()
        case .prayers: PrayersPage()
        case .bookmarks: MarkList(kind: .bookmarks)
        case .highlights: MarkList(kind: .highlights)
        case .notes: MarkList(kind: .notes)
        case .badges: BadgesPage(store: badges)
        case .about: AboutTextsView()
        case .privacy: PrivacyPage()
        case .book(let code): MarkEntries(filter: .book(code))
        case .color(let index): MarkEntries(filter: .color(index))
        }
    }

    // MARK: Mein Buch (Tipp öffnet „Dein Buch“)

    private var book: some View {
        let read = ReadingLog.allRead(chapters: readChapters, enrollments: enrollments)
        return VStack(alignment: .leading, spacing: 12) {
            OpenBook(read: read, leaves: [BookLeaf(ref: nav.reader)], place: nav.reader, tabs: BookTab.make(marks),
                     height: 158, bodyHeight: 120, spread: 0.36, top: 8, ribbonLabel: nav.reader.label, onTap: { showBook = true })
            Text(T("shelf.started", Shelf.started(read: read), Bible.books.count, Shelf.finished(read: read)))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Suche

    private var searchField: some View {
        SearchCapsule {
            TextField(T("me.searchAll"), text: $query, prompt: Text(T("me.searchAll")).foregroundStyle(Palette.hint))
                .font(.body)
                .foregroundStyle(Palette.ink)
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(Palette.muted).frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .padding(.trailing, -12)
                .accessibilityLabel(T("common.cancel"))
            }
        }
    }

    /// Treffer in Notiz, Stellenangabe oder Verstext, in Bibel-Reihenfolge.
    private func searchHits(_ q: String) -> [VerseMark] {
        let bible = Bible.text(translation)
        var hits: [VerseMark] = []
        for m in marks {
            let verse = bible?.text(m.ref) ?? ""
            if m.note.localizedCaseInsensitiveContains(q) || m.ref.label.localizedCaseInsensitiveContains(q)
                || verse.localizedCaseInsensitiveContains(q) {
                hits.append(m)
            }
        }
        return hits.sorted { $0.ref < $1.ref }
    }

    @ViewBuilder
    private var searchResults: some View {
        let hits = searchHits(trimmedQuery)
        if hits.isEmpty {
            Text(T("search.none")).font(AppFont.text(17)).foregroundStyle(Palette.muted).padding(.bottom, 14)
        } else {
            SectionLabel(T(hits.count == 1 ? "search.count1" : "search.count", hits.count)).padding(.bottom, 4)
            ForEach(hits) { m in entryButton(m) }
        }
    }

    // MARK: Sammlung

    private var groupingChips: some View {
        AdaptiveStack(spacing: 6) {
            Chip(title: T("me.byBook"), on: grouping == .book) { grouping = .book }
            Chip(title: T("me.byDate"), on: grouping == .date) { grouping = .date }
            Chip(title: T("me.byColor"), on: grouping == .color) { grouping = .color }
        }
    }

    @ViewBuilder
    private var collection: some View {
        if marks.isEmpty {
            Text(T("me.empty")).font(AppFont.text(15)).foregroundStyle(Palette.muted).padding(.bottom, 14)
        } else {
            switch marks.count >= 10 ? grouping : .book {
            case .book: byBook
            case .date: byDate
            case .color: byColor
            }
        }
    }

    private var byBook: some View {
        let groups = Dictionary(grouping: marks, by: \.book)
        let codes = groups.keys.sorted { (Bible.order[$0] ?? 999) < (Bible.order[$1] ?? 999) }
        return ForEach(codes, id: \.self) { code in
            let items = groups[code] ?? []
            // Dieselben Reiter wie am Buch darüber, auch der einer Notiz oder eines Lesezeichens ohne Farbe.
            let colors = BookTab.make(items).map(\.color)
            NavigationLink(value: MeRoute.book(code)) {
                HStack(spacing: 10) {
                    AdaptiveStack(spacing: 10) {
                        Text(Bible.book(code)?.name ?? code)
                            .font(AppFont.text(17))
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        HStack(spacing: 3) {
                            ForEach(colors, id: \.self) { i in ColorTab(index: i) }
                        }
                        .accessibilityHidden(true)
                        Text(T(items.count == 1 ? "me.entries1" : "me.entries", items.count))
                            .font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, 6)
                .frame(minHeight: 54)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .hairlineBelow()
        }
    }

    private var byDate: some View {
        ForEach(marks.sorted { $0.updated > $1.updated }) { m in entryButton(m, showDate: true) }
    }

    private var byColor: some View {
        ForEach(MarkColor.all.indices, id: \.self) { i in
            let count = marks.filter { $0.isHighlighted && min($0.colorIndex, MarkColor.all.count - 1) == i }.count
            if count > 0 {
                NavigationLink(value: MeRoute.color(i)) {
                    HStack(spacing: 10) {
                        ColorTab(index: i)
                        AdaptiveStack(spacing: 10) {
                            Text(T(MarkColor.nameKeys[i]))
                                .font(AppFont.text(17))
                                .foregroundStyle(Palette.ink)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(T(count == 1 ? "me.entries1" : "me.entries", count)).font(.subheadline).foregroundStyle(Palette.muted)
                        }
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                            .accessibilityHidden(true)
                    }
                    .padding(.vertical, 6)
                .frame(minHeight: 54)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .hairlineBelow()
            }
        }
    }

    /// Ein Eintrag; antippen öffnet die Stelle im Leser (2. Tipp).
    private func entryButton(_ m: VerseMark, showDate: Bool = false) -> some View {
        Button {
            nav.open(ChapterRef(book: m.book, chapter: m.chapter), verse: m.verse)
        } label: {
            MarkEntryRow(mark: m, translation: translation, showDate: showDate)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hairlineBelow()
    }

    // MARK: Weitere Bereiche

    private var links: some View {
        VStack(alignment: .leading, spacing: 0) {
            link(.bookmarks, T("me.bookmarks"), value: "\(bookmarks.count)")
            link(.prayers, T("discover.prayers"), value: "\(prayers.count)")
            link(.badges, T("me.badges"), value: "\(badges.all.filter { badges.isUnlocked($0.id) }.count)")
            link(.about, T("me.aboutShort"), value: T("me.publicDomain"))
        }
    }

    private func link(_ route: MeRoute, _ title: String, value: String) -> some View {
        NavigationLink(value: route) { LineRow(title: title, value: value) }
            .buttonStyle(.plain)
            .hairlineBelow()
    }
}

/// Abzeichen, oben beginnend und rollbar (auch bei großer Schrift ganz lesbar).
struct BadgesPage: View {
    let store: BadgeStore

    var body: some View {
        ScrollView { BadgeGrid(store: store).scrollEdges().padding(24) }
            .subPage(T("me.badges"))
    }
}

/// Zeile eines Eintrags: Stelle, Vers, Notiz, Lesezeichen.
struct MarkEntryRow: View {
    let mark: VerseMark
    let translation: Translation
    var showDate = false

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(MarkColor.tab(mark.colorIndex))
                .frame(width: 4)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(mark.ref.label).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent)
                    if mark.bookmarked {
                        Ribbon().fill(Palette.accent).frame(width: 8, height: 15)
                            .accessibilityElement().accessibilityLabel(T("action.bookmark"))
                    }
                    if showDate {
                        Spacer(minLength: 8)
                        Text(mark.updated.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(AppLang.locale)))
                            .font(.footnote).foregroundStyle(Palette.muted)
                    }
                }
                Text(Bible.textOrNote(mark.ref, in: translation))
                    .font(AppFont.scripture(17))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                if mark.hasNote {
                    Text(mark.note).font(.callout).foregroundStyle(Palette.muted).multilineTextAlignment(.leading)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Alle Einträge eines Buchs oder einer Farbe, in Bibel-Reihenfolge; Wischen löscht einen Eintrag.
struct MarkEntries: View {
    enum Filter: Hashable {
        case book(String)
        case color(Int)
    }
    let filter: Filter
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @Query private var marks: [VerseMark]

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }

    private var items: [VerseMark] {
        marks.filter { m in
            switch filter {
            case .book(let code): return m.book == code
            case .color(let i): return m.isHighlighted && min(m.colorIndex, MarkColor.all.count - 1) == i
            }
        }
        .sorted { $0.ref < $1.ref }
    }

    private var title: String {
        switch filter {
        case .book(let code): return Bible.book(code)?.name ?? code
        case .color(let i): return T(MarkColor.nameKeys[min(max(0, i), MarkColor.nameKeys.count - 1)])
        }
    }

    var body: some View {
        List {
            if items.isEmpty {
                Text(T("me.empty")).foregroundStyle(Palette.muted)
                    .listRowBackground(Palette.paper)
            }
            ForEach(items) { m in
                Button {
                    nav.open(ChapterRef(book: m.book, chapter: m.chapter), verse: m.verse)
                } label: {
                    MarkEntryRow(mark: m, translation: translation)
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 24, bottom: 8, trailing: 24))
                .listRowBackground(Palette.paper)
                .listRowSeparatorTint(Palette.line)
            }
            .onDelete { idx in
                let list = items
                for i in idx { context.delete(list[i]) }
                try? context.save()
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .subPage(title)
    }
}

/// Liste der Markierungen, Notizen oder Lesezeichen, nach Bibel-Reihenfolge, durchsuchbar.
struct MarkList: View {
    enum Kind { case highlights, notes, bookmarks }
    let kind: Kind
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @Query private var marks: [VerseMark]
    @State private var query = ""

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }

    private var items: [VerseMark] {
        let base: [VerseMark]
        switch kind {
        case .highlights: base = marks.filter(\.isHighlighted)
        case .notes: base = marks.filter(\.hasNote)
        case .bookmarks: base = marks.filter(\.bookmarked)
        }
        let q = query.trimmingCharacters(in: .whitespaces)
        let filtered = q.isEmpty ? base : base.filter {
            $0.note.localizedCaseInsensitiveContains(q) || $0.ref.label.localizedCaseInsensitiveContains(q)
                || (Bible.text(translation)?.text($0.ref) ?? "").localizedCaseInsensitiveContains(q)
        }
        return filtered.sorted { $0.ref < $1.ref }
    }

    private var title: String {
        switch kind {
        case .highlights: return T("me.highlights")
        case .notes: return T("me.notes")
        case .bookmarks: return T("me.bookmarks")
        }
    }

    var body: some View {
        List {
            SearchCapsule {
                TextField(T("me.search"), text: $query, prompt: Text(T("me.search")).foregroundStyle(Palette.hint))
                    .font(.body)
                    .foregroundStyle(Palette.ink)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
            }
            .listRowInsets(EdgeInsets(top: 8, leading: 24, bottom: 8, trailing: 24))
            .listRowSeparator(.hidden)
            .listRowBackground(Palette.paper)
            if items.isEmpty {
                Text(T(query.isEmpty ? "me.empty" : "search.none")).foregroundStyle(Palette.muted)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Palette.paper)
            }
            ForEach(items) { m in
                Button {
                    nav.open(ChapterRef(book: m.book, chapter: m.chapter), verse: m.verse)
                } label: {
                    MarkEntryRow(mark: m, translation: translation).padding(.vertical, 6)
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 24, bottom: 8, trailing: 24))
                .listRowBackground(Palette.paper)
                .listRowSeparatorTint(Palette.line)
            }
            .onDelete { idx in
                let list = items
                for i in idx {
                    let m = list[i]
                    switch kind {
                    case .highlights: m.colorIndex = -1
                    case .notes: m.note = ""
                    case .bookmarks: m.bookmarked = false
                    }
                    if m.isEmpty { context.delete(m) }
                }
                try? context.save()
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .subPage(title)
    }
}

/// Herkunft und Lizenz der Texte.
struct AboutTextsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Translation.allCases) { t in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(t.title).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                        Text(t.source).font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .hairlineBelow()
                }
                ForEach(["about.footer", "about.numbering", "about.plans"], id: \.self) { key in
                    Text(T(key)).font(.subheadline).foregroundStyle(Palette.muted).padding(.top, 18)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .subPage(T("me.aboutShort"))
    }
}

/// Notizen als Text zum Teilen (über das Teilen-Menü von iOS, nicht über iCloud).
enum NotesExport {
    static func text(_ notes: [VerseMark], translation: Translation) -> String {
        let bible = Bible.text(translation)
        return notes.sorted { $0.ref < $1.ref }.map { (m: VerseMark) -> String in
            let verse = bible?.text(m.ref).map { Bible.quoted($0) } ?? T("verse.missing")
            return "\(m.ref.label)\n\(verse)\n\(m.note)"
        }.joined(separator: "\n\n")
    }
}
