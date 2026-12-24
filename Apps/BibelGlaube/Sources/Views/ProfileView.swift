import SwiftUI
import SwiftData
import PhotoCore

/// Profil „Ich“ (Entwurf „Suchen und nach Buch“, Empfehlung): oben das eigene Regal, dann eine Suche über alle Notizen und Markierungen,
/// darunter nach Bibelbuch geordnet (oder nach Datum, nach Farbe); jede Notiz in höchstens 2 Tipps.
/// Darunter Lesezeichen, Gebete, Abzeichen, Einstellungen (mit Abo, Datenschutz, Hilfe aus dem Kern) und Herkunft der Texte.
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
    @State private var showSettings = false

    enum Grouping: Hashable { case book, date, color }

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    private var trimmedQuery: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var bookmarks: [VerseMark] { marks.filter(\.bookmarked) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("tab.me"))
                        .font(AppFont.pageTitle)
                        .foregroundStyle(Palette.ink)
                        .titleSize()
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 4)
                        .padding(.bottom, 6)
                    shelf
                    searchField.padding(.top, 16)
                    Color.clear.frame(height: 20)
                    if trimmedQuery.isEmpty {
                        // Ordnen lohnt sich erst bei einer größeren Sammlung (Design-Aufgabe D3).
                        if marks.count >= 10 { groupingChips.padding(.bottom, 6) }
                        collection
                    } else {
                        searchResults
                    }
                    links.padding(.top, 8)
                    HStack(spacing: 8) {
                        Image(systemName: "lock").accessibilityHidden(true)
                        Text(T("me.local"))
                    }
                    .font(.footnote)
                    .foregroundStyle(Palette.muted)
                    .padding(.top, 12)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .statusBarCover()
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showSettings) { SettingsPage() }
        }
        .tint(Palette.accent)
        .onAppear { if ShotArgs.once("showSettings") { showSettings = true } }
    }

    // MARK: Regal (Tipp auf ein Buch schlägt es auf)

    private var shelf: some View {
        let read = ReadingLog.allRead(chapters: readChapters, enrollments: enrollments)
        return VStack(alignment: .leading, spacing: 6) {
            BookShelf(read: read, current: nav.reader.book, height: 120) { nav.open($0) }
            Text(T("shelf.started", Shelf.started(read: read), Bible.books.count))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
        }
    }

    // MARK: Suche

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").font(.body).foregroundStyle(Palette.muted).accessibilityHidden(true)
            TextField(T("me.searchAll"), text: $query, prompt: Text(T("me.searchAll")).foregroundStyle(Palette.hint))
                .font(AppFont.text(15))
                .foregroundStyle(Palette.ink)
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(Palette.muted).frame(width: 36, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.cancel"))
            }
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 48)
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Palette.line, lineWidth: 1))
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
            let colors = Array(Set(items.filter(\.isHighlighted).map { min($0.colorIndex, MarkColor.all.count - 1) })).sorted()
            NavigationLink { MarkEntries(filter: .book(code)) } label: {
                HStack(spacing: 10) {
                    AdaptiveStack(spacing: 10) {
                        Text(Bible.book(code)?.name ?? code)
                            .font(AppFont.text(16).weight(.semibold))
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        HStack(spacing: 3) {
                            ForEach(colors, id: \.self) { i in ColorDot(index: i) }
                        }
                        .accessibilityHidden(true)
                        Text(T(items.count == 1 ? "me.entries1" : "me.entries", items.count))
                            .font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 46)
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
                NavigationLink { MarkEntries(filter: .color(i)) } label: {
                    HStack(spacing: 10) {
                        ColorDot(index: i, size: 14)
                        AdaptiveStack(spacing: 10) {
                            Text(T(MarkColor.nameKeys[i]))
                                .font(AppFont.text(16).weight(.semibold))
                                .foregroundStyle(Palette.ink)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(T(count == 1 ? "me.entries1" : "me.entries", count)).font(.subheadline).foregroundStyle(Palette.muted)
                        }
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                            .accessibilityHidden(true)
                    }
                    .frame(minHeight: 46)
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
        VStack(spacing: 0) {
            NavigationLink { MarkList(kind: .bookmarks) } label: {
                LineRow(symbol: "bookmark", title: T("me.bookmarks"), value: "\(bookmarks.count)")
            }
            .buttonStyle(.plain)
            .hairlineBelow()
            NavigationLink { PrayersPage() } label: {
                LineRow(symbol: "heart", title: T("discover.prayers"),
                        value: T("me.prayersValue", prayers.count, prayers.filter { $0.answeredAt != nil }.count))
            }
            .buttonStyle(.plain)
            .hairlineBelow()
            NavigationLink { BadgesPage(store: badges) } label: {
                LineRow(symbol: "rosette", title: T("me.badges"))
            }
            .buttonStyle(.plain)
            .hairlineBelow()
            NavigationLink { SettingsPage() } label: {
                LineRow(symbol: "gearshape", title: T("me.settings"))
            }
            .buttonStyle(.plain)
            .hairlineBelow()
            NavigationLink { AboutTextsView() } label: {
                LineRow(symbol: "book", title: T("me.aboutShort"), value: T("me.publicDomain"))
            }
            .buttonStyle(.plain)
            .hairlineBelow()
        }
    }
}

/// Abzeichen, oben beginnend und rollbar (auch bei großer Schrift ganz lesbar).
struct BadgesPage: View {
    let store: BadgeStore

    var body: some View {
        ScrollView { BadgeGrid(store: store).padding(20) }
            .paperBackground()
            .navigationTitle(T("me.badges"))
            .navigationBarTitleDisplayMode(.inline)
    }
}

/// Kleiner Farbpunkt einer Markierfarbe.
struct ColorDot: View {
    let index: Int
    var size: CGFloat = 10
    var body: some View {
        Circle()
            .fill(MarkColor.all[min(max(0, index), MarkColor.all.count - 1)])
            .overlay(Circle().stroke(Palette.line, lineWidth: 0.5))
            .frame(width: size, height: size)
    }
}

/// Zeile eines Eintrags: Stelle, Vers, Notiz, Lesezeichen.
struct MarkEntryRow: View {
    let mark: VerseMark
    let translation: Translation
    var showDate = false

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            if mark.isHighlighted {
                Rectangle().fill(MarkColor.all[min(mark.colorIndex, MarkColor.all.count - 1)]).frame(width: 4)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(mark.ref.label).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent)
                    if mark.bookmarked {
                        Image(systemName: "bookmark.fill").font(.footnote).foregroundStyle(Palette.accent).accessibilityHidden(true)
                    }
                    if showDate {
                        Spacer(minLength: 8)
                        Text(mark.updated.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(AppLang.locale)))
                            .font(.footnote).foregroundStyle(Palette.muted)
                    }
                }
                Text(Bible.textOrNote(mark.ref, in: translation))
                    .font(AppFont.text(15))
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
        .paperBackground()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Gebetsliste als eigene Seite aus „Ich“.
struct PrayersPage: View {
    var body: some View {
        PrayerList()
            .paperBackground()
            .navigationTitle(T("discover.prayers"))
            .navigationBarTitleDisplayMode(.inline)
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
            if items.isEmpty {
                Text(T("me.empty")).foregroundStyle(Palette.muted)
            }
            ForEach(items) { m in
                Button {
                    nav.open(ChapterRef(book: m.book, chapter: m.chapter), verse: m.verse)
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        if m.isHighlighted {
                            Rectangle().fill(MarkColor.all[min(m.colorIndex, MarkColor.all.count - 1)])
                                .frame(width: 6)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(m.ref.label).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent)
                            Text(Bible.textOrNote(m.ref, in: translation)).font(AppFont.text(17))
                                .foregroundStyle(Palette.ink).lineLimit(3)
                            if kind == .notes || m.hasNote {
                                Text(m.note).font(.callout).foregroundStyle(Palette.muted)
                            }
                        }
                    }
                }
                .listRowBackground(Palette.card)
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
        .searchable(text: $query, prompt: T("me.search"))
        .scrollContentBackground(.hidden)
        .paperBackground()
        .navigationTitle(title)
    }
}

/// Herkunft und Lizenz der Texte.
struct AboutTextsView: View {
    var body: some View {
        List {
            Section {
                ForEach(Translation.allCases) { t in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(t.title).font(.body.weight(.semibold))
                        Text(t.source).font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    .padding(.vertical, 4)
                }
            } footer: {
                Text(T("about.footer"))
            }
            .listRowBackground(Palette.card)
            Section {
                Text(T("about.numbering"))
                Text(T("about.plans"))
            }
            .listRowBackground(Palette.card)
        }
        .scrollContentBackground(.hidden)
        .paperBackground()
        .navigationTitle(T("me.about"))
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
