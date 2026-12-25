import SwiftUI
import SwiftData
import PhotoCore

/// Profil „Ich“: die ganze Bibel als geschlossenes Buch, dessen Schnitt an den gelesenen Stellen golden ist, der Stand in Zahlen und die
/// zuletzt gelesenen Bücher mit ihrer goldenen Leiste. Darunter die letzte Markierung in ihrer Farbe, Gebete und die Lesetage der letzten
/// Woche als Blätter. Der Stand führt zu allen 66 Büchern; die Herkunft der Texte steht in den Einstellungen.
/// Die Einstellungen stehen oben rechts.
struct ProfileView: View {
    @Environment(AppNav.self) private var nav
    @Query private var marks: [VerseMark]
    @Query private var prayers: [Prayer]
    @Query private var enrollments: [PlanEnrollment]
    @Query private var readChapters: [ReadChapter]
    @Query private var readingDays: [ReadingDay]
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue

    var body: some View {
        @Bindable var nav = nav
        NavigationStack(path: $nav.mePath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TabTitle(title: T("tab.me")) {
                        RoundButton(symbol: "slider.horizontal.3", label: T("me.settings")) { nav.mePath = [.settings] }
                            .padding(.trailing, -8)
                    }
                    // Das Bild beginnt schon unter dem runden Knopf: Der bleibt ganz antippbar.
                    .zIndex(1)
                    books
                    links
                    Text(T("me.local"))
                        .font(.footnote)
                        .foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 16)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
            .statusBarCover()
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: MeRoute.self) { page($0) }
        }
        .tint(Palette.accent)
        .onAppear {
            // Bildschirmfotos: `-showSettings YES`, `-showDays YES`, `-showShelf YES`, `-showMarks YES`, `-showMyBook YES` (Johannes).
            if ShotArgs.once("showSettings") { nav.mePath = [.settings] }
            if ShotArgs.once("showShelf") { nav.mePath = [.shelf] }
            if ShotArgs.once("showDays") { nav.mePath = [.days] }
            if ShotArgs.once("showMarks") { nav.mePath = [.marks] }
            if ShotArgs.once("showMyBook") { nav.mePath = [.book("JHN")] }
        }
    }

    @ViewBuilder
    private func page(_ route: MeRoute) -> some View {
        switch route {
        case .settings: SettingsPage()
        case .prayers: PrayersPage()
        case .shelf: ShelfPage()
        case .marks: MarksPage()
        case .bookmarks: MarkList(kind: .bookmarks)
        case .highlights: MarkList(kind: .highlights)
        case .notes: MarkList(kind: .notes)
        case .days: DaysPage()
        case .about: AboutTextsView()
        case .privacy: PrivacyPage()
        case .book(let code): MarkEntries(filter: .book(code))
        case .color(let index): MarkEntries(filter: .color(index))
        }
    }

    // MARK: Die ganze Bibel

    private var books: some View {
        let read = ReadingLog.allRead(chapters: readChapters, enrollments: enrollments)
        let recent = Shelf.recent(ReadingLog.lastRead(chapters: readChapters, enrollments: enrollments), read: read)
        return VStack(alignment: .leading, spacing: 0) {
            Button { nav.mePath.append(.shelf) } label: { GiltBook(read: read).contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .padding(.horizontal, -24)
                .padding(.top, -14)
                // Dasselbe tut die Zeile mit dem Stand darunter.
                .accessibilityHidden(true)
            Text(T("book.chapters", read.count, Bible.totalChapters))
                .font(.title2.weight(.semibold))
                .foregroundStyle(Palette.ink)
                .titleSize()
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 14)
            Button { nav.mePath.append(.shelf) } label: {
                HStack(spacing: 12) {
                    Text(T("shelf.begun", Shelf.started(read: read), Bible.books.count))
                        .font(.body)
                        .foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    RowArrow()
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("me.allBooks"))
            if !recent.isEmpty {
                SectionLabel(T("picker.recent")).padding(.top, 8).padding(.bottom, 6)
                VStack(spacing: 0) { ForEach(recent, id: \.code) { bookRow($0, read: read) } }
                    .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
            } else {
                Rectangle().fill(Palette.line).frame(height: 1).padding(.top, 8)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Ein angefangenes Buch: Name, Stand und eine Leiste, golden an den gelesenen Stellen.
    private func bookRow(_ info: BookInfo, read: Set<ChapterRef>) -> some View {
        let done = Set(read.filter { $0.book == info.code }.map { $0.chapter - 1 })
        return NavigationLink(value: MeRoute.book(info.code)) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    AdaptiveStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(info.name).font(.body).foregroundStyle(Palette.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(T("me.of", done.count, info.chapters)).font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    LeafStrip(count: info.chapters, filled: done, current: nil, height: 8, isSolid: true)
                        .frame(height: 12, alignment: .top)
                }
                RowArrow()
            }
            .padding(.vertical, 9)
            .frame(minHeight: 62)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .hairlineBelow()
    }

    // MARK: Weitere Bereiche

    /// Die jüngste Markierung.
    private var lastHighlight: VerseMark? { marks.filter(\.isHighlighted).max { $0.updated < $1.updated } }

    private var marksRow: some View {
        NavigationLink(value: MeRoute.marks) {
            VStack(alignment: .leading, spacing: 0) {
                LineRow(title: T("me.searchAll"), value: "\(marks.count)")
                if let mark = lastHighlight {
                    MarkedVerse(mark: mark, translation: Translation(rawValue: translationRaw) ?? .standard, lines: 3)
                        .padding(.top, 2)
                        .padding(.bottom, 18)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .hairlineBelow()
    }

    private var links: some View {
        VStack(alignment: .leading, spacing: 0) {
            marksRow
            link(.prayers, T("discover.prayers"), value: "\(prayers.count)")
            daysRow
        }
    }

    /// Die letzten sieben Tage als Blätter, heute ganz rechts: golden = gelesen, blau umrandet = heute noch offen.
    private var daysRow: some View {
        let known = Set(readingDays.map(\.dayKey))
        let week: [Bool] = (0..<7).reversed().map { back in
            let day = Calendar.current.date(byAdding: .day, value: -back, to: nav.today) ?? nav.today
            return known.contains(DayKey.string(day))
        }
        return NavigationLink(value: MeRoute.days) {
            HStack(spacing: 12) {
                AdaptiveStack(spacing: 12) {
                    Text(T("me.days")).font(.body).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    HStack(spacing: 3) {
                        ForEach(week.indices, id: \.self) { i in WeekLeaf(isRead: week[i], isToday: i == 6) }
                    }
                }
                RowArrow()
            }
            .padding(.vertical, 6)
            .frame(minHeight: 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(T("me.days"))
        .accessibilityValue("\(known.count)")
        .hairlineBelow()
    }

    private func link(_ route: MeRoute, _ title: String, value: String? = nil) -> some View {
        NavigationLink(value: route) { LineRow(title: title, value: value) }
            .buttonStyle(.plain)
            .hairlineBelow()
    }
}

/// Ein Tag der letzten Woche als kleines Blatt.
private struct WeekLeaf: View {
    let isRead: Bool
    let isToday: Bool

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 2, style: .continuous)
        shape.fill(isRead ? Palette.gold : Palette.track)
            .overlay { if isToday && !isRead { shape.strokeBorder(Palette.accent, lineWidth: 1.5) } }
            .frame(width: 9, height: 16)
    }
}

/// „Alle 66 Bücher“: jedes Buch der Bibel mit vollem Namen (golden = gelesener Anteil, Punkte = eigene Markierungen). Tipp öffnet das Buch.
private struct ShelfPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var marks: [VerseMark]
    @Query private var enrollments: [PlanEnrollment]
    @Query private var readChapters: [ReadChapter]

    var body: some View {
        let read = ReadingLog.allRead(chapters: readChapters, enrollments: enrollments)
        let shares = Shelf.fractions(read: read)
        let tabs = Dictionary(grouping: BookTab.make(marks), by: \.book).mapValues { $0.map(\.color) }
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                legend(tabs).padding(.top, 8)
                shelf(T("picker.ot"), Bible.oldTestament, shares: shares, tabs: tabs).padding(.top, 14)
                shelf(T("picker.nt"), Bible.newTestament, shares: shares, tabs: tabs).padding(.top, 20)
            }
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .subPage(T("me.allBooks"))
    }

    /// Was Gold und Punkte heißen. Die Punkte zeigen Farben, die es im Raster wirklich gibt.
    private func legend(_ tabs: [Int: [Int]]) -> some View {
        let used = Array(Set(tabs.values.flatMap { $0 })).sorted()
        return AdaptiveStack(spacing: 14) {
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 3, style: .continuous).fill(Palette.gold).frame(width: 12, height: 12)
                Text(T("week.read"))
            }
            if !used.isEmpty {
                HStack(spacing: 6) {
                    ForEach(Array(used), id: \.self) { ColorTab(index: $0, size: 6) }
                    Text(T("legend.marked"))
                }
            }
            Spacer(minLength: 0)
        }
        .font(.footnote)
        .foregroundStyle(Palette.muted)
        .accessibilityHidden(true)
    }

    private func shelf(_ title: String, _ list: [BookInfo], shares: [Double], tabs: [Int: [Int]]) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let columns = Array(repeating: GridItem(.flexible(), spacing: 5), count: isLarge ? 1 : 3)
        return VStack(alignment: .leading, spacing: 7) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: columns, spacing: 5) {
                ForEach(list, id: \.code) { info in
                    let index = Bible.order[info.code] ?? 0
                    let share = shares[safe: index] ?? 0
                    let colors = tabs[index] ?? []
                    NavigationLink(value: MeRoute.book(info.code)) {
                        BookCell(name: info.name, share: share, colors: colors, height: isLarge ? 60 : 40)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(info.name)
                    .accessibilityValue(value(share: share, isMarked: !colors.isEmpty))
                }
            }
        }
    }

    private func value(share: Double, isMarked: Bool) -> String {
        var parts: [String] = []
        if share > 0 { parts.append("\(Int((share * 100).rounded())) % \(T("week.read"))") }
        if isMarked { parts.append(T("legend.marked")) }
        return parts.joined(separator: ", ")
    }
}

/// Ein Buch im Raster: voller Name, am unteren Rand der gelesene Anteil in Gold (ganz gelesen: das ganze Feld), rechts Punkte für eigene Markierungen.
private struct BookCell: View {
    let name: String
    let share: Double
    let colors: [Int]
    let height: CGFloat
    @ScaledMetric(relativeTo: .footnote) private var size: CGFloat = 14

    /// Ein einzelnes Kapitel von 150 wäre sonst unsichtbar.
    private var goldShare: CGFloat { share > 0 ? CGFloat(max(0.04, min(1, share))) : 0 }

    var body: some View {
        let isDone = share >= 1
        HStack(spacing: 4) {
            Text(name)
                .font(.system(size: size, weight: share > 0 ? .semibold : .regular))
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .foregroundStyle(isDone ? Palette.onGold : (share > 0 ? Palette.ink : Palette.muted))
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 2) {
                ForEach(colors.suffix(3), id: \.self) { ColorTab(index: $0, size: 6) }
            }
        }
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, minHeight: height, maxHeight: height)
            // Angefangen: goldene Leiste am unteren Rand, nie unter der Schrift. Ganz gelesen: das ganze Feld.
            .background(alignment: .bottomLeading) {
                GeometryReader { geo in
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        Palette.gold.frame(width: geo.size.width * goldShare, height: isDone ? height : 5)
                    }
                }
            }
            .background(Palette.leaf)
            .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
            .contentShape(Rectangle())
    }
}

/// „Markierungen und Notizen“: die Bibel mit einem Reiter an jeder markierten Stelle, Suche über alles, darunter die Verse selbst in ihrer Farbe, nach Bibelbuch geordnet (oder nach Datum,
/// nach Farbe), dann die Lesezeichen.
private struct MarksPage: View {
    @Environment(AppNav.self) private var nav
    @Query private var marks: [VerseMark]
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var query = ""
    @State private var grouping: Grouping = .book

    private enum Grouping: Hashable { case book, date, color }

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    private var trimmedQuery: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if trimmedQuery.isEmpty && !typeSize.isAccessibilitySize {
                    // Rechts angeschnitten wie auf „Ich“, etwas kleiner, damit die Verse mit im ersten Bild stehen.
                    TabbedBook(tabs: BibleTab.make(marks))
                        .padding(.leading, 40)
                        .padding(.trailing, -34)
                        .padding(.top, -6)
                }
                searchField.padding(.top, 8)
                Color.clear.frame(height: 6)
                if trimmedQuery.isEmpty {
                    // Ordnen lohnt sich erst bei einer größeren Sammlung (Design-Aufgabe D3).
                    if marks.count >= 10 { groupingChips.padding(.vertical, 6) }
                    LazyVStack(alignment: .leading, spacing: 0) { collection }
                    NavigationLink(value: MeRoute.bookmarks) {
                        LineRow(title: T("me.bookmarks"), value: "\(marks.filter(\.bookmarked).count)")
                    }
                    .buttonStyle(.plain)
                    .hairlineBelow()
                } else {
                    searchResults
                }
            }
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .subPage(T("me.searchAll"))
        .tint(Palette.accent)
    }

    // MARK: Suche

    private var searchField: some View {
        SearchCapsule {
            TextField(T("me.search"), text: $query, prompt: Text(T("me.search")).foregroundStyle(Palette.hint))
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

    /// So viele Einträge stehen je Buch gleich da; alle weiteren auf der Seite des Buchs.
    private static let shownPerBook = 3

    private var byBook: some View {
        let groups = Dictionary(grouping: marks, by: \.book)
        let codes = groups.keys.sorted { (Bible.order[$0] ?? 999) < (Bible.order[$1] ?? 999) }
        return ForEach(codes, id: \.self) { code in
            let items = (groups[code] ?? []).sorted { $0.ref < $1.ref }
            bookHeader(code, count: items.count)
            ForEach(items.prefix(Self.shownPerBook)) { m in entryButton(m) }
        }
    }

    /// Name des Buchs, führt zu seiner Seite. Die Anzahl steht nur da, wenn hier nicht schon alles zu sehen ist.
    private func bookHeader(_ code: String, count: Int) -> some View {
        NavigationLink(value: MeRoute.book(code)) {
            HStack(spacing: 10) {
                Text(Bible.book(code)?.name ?? code)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if count > Self.shownPerBook {
                    Text(T("me.entries", count)).font(.subheadline).foregroundStyle(Palette.muted)
                }
                RowArrow()
            }
            .padding(.top, 14)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(.isHeader)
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
}

/// „Lesetage und Abzeichen“: das heutige Datum, die Serie, alle Lesetage und die Abzeichen.
private struct DaysPage: View {
    @Environment(AppNav.self) private var nav
    @Environment(BadgeStore.self) private var badges
    @Query private var readingDays: [ReadingDay]

    var body: some View {
        let streak = ReadingStats.streak(readingDays, now: CoreClock.now)
        let total = Set(readingDays.map(\.dayKey)).count
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(nav.today.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLang.locale)))
                    .font(.body)
                    .foregroundStyle(Palette.muted)
                Text(streak == 0 ? T("days.none") : T(streak == 1 ? "streak.days1" : "streak.days", streak))
                    .font(streak == 0 ? .title3 : AppFont.pageTitle)
                    .foregroundStyle(Palette.ink)
                    .titleSize()
                    .padding(.top, 4)
                if total > 0 {
                    Text(T("days.total", total)).font(.body).foregroundStyle(Palette.muted).padding(.top, 4)
                }
                SectionTitle(T("me.badges")).padding(.top, 28)
                BadgeGrid(store: badges).padding(.top, 14)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .subPage(T("me.days"))
    }
}

/// Ein Vers in Leseschrift, in der Farbe seiner Markierung wie im Leser. Ohne Farbe (nur Notiz oder Lesezeichen) steht er frei.
private struct MarkedVerse: View {
    let mark: VerseMark
    let translation: Translation
    let lines: Int

    private var color: Color? { mark.isHighlighted ? MarkColor.all[min(mark.colorIndex, MarkColor.all.count - 1)] : nil }

    var body: some View {
        let text = Bible.textOrNote(mark.ref, in: translation)
        Text(text)
            .font(AppFont.scripture(17))
            .lineSpacing(17 * 0.13)
            .foregroundStyle(Palette.ink)
            .lineLimit(lines)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background { if let color { MarkerGround(text: text, fontSize: 17, color: color, lines: lines) } }
    }
}

/// Zeile eines Eintrags: Stelle, Vers in seiner Farbe, Notiz, Lesezeichen.
struct MarkEntryRow: View {
    let mark: VerseMark
    let translation: Translation
    var showDate = false

    private var colorName: String { mark.isHighlighted ? T(MarkColor.nameKeys[min(mark.colorIndex, MarkColor.nameKeys.count - 1)]) : "" }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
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
            MarkedVerse(mark: mark, translation: translation, lines: 6)
            if mark.hasNote {
                Text(mark.note).font(.callout).foregroundStyle(Palette.muted).multilineTextAlignment(.leading)
            }
        }
        .padding(.bottom, 5)
        .fixedSize(horizontal: false, vertical: true)
        // Volle Breite: Sonst endete jede Trennlinie dort, wo der Text aufhört.
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityValue(colorName)
    }
}

/// Ein Buch mit gelesenen Kapiteln, dem nächsten Kapitel und allen Einträgen, oder alle Einträge einer Farbe. In Bibel-Reihenfolge;
/// Wischen löscht einen Eintrag.
struct MarkEntries: View {
    enum Filter: Hashable {
        case book(String)
        case color(Int)
    }
    let filter: Filter
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @Query private var enrollments: [PlanEnrollment]
    @Query private var readChapters: [ReadChapter]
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

    private var emptyKey: String {
        if case .book = filter { return "book.noMarks" }
        return "me.empty"
    }

    /// Stand im Buch und der Weg weiter.
    private func progress(_ info: BookInfo) -> some View {
        let read = ReadingLog.allRead(chapters: readChapters, enrollments: enrollments)
        let done = Set(read.filter { $0.book == info.code }.map { $0.chapter - 1 })
        let next = Shelf.nextChapter(in: info.code, read: read)
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("book.chapters", done.count, info.chapters)).font(.body).foregroundStyle(Palette.muted)
            LeafStrip(count: info.chapters, filled: done, current: nil, height: 40, spacing: 3).padding(.top, 10)
            Button { nav.open(next) } label: {
                Text(T("today.readPart", next.label))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, minHeight: 56)
            }
            .buttonStyle(.ink)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .padding(.top, 8)
            .padding(.bottom, 12)
        }
    }

    var body: some View {
        List {
            if case .book(let code) = filter, let info = Bible.book(code) {
                progress(info)
                    .listRowInsets(EdgeInsets(top: 8, leading: 24, bottom: 8, trailing: 24))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Palette.paper)
            }
            if items.isEmpty {
                Text(T(emptyKey)).foregroundStyle(Palette.muted)
                    .listRowInsets(EdgeInsets(top: 8, leading: 24, bottom: 8, trailing: 24))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Palette.paper)
            }
            ForEach(items) { m in
                Button {
                    nav.open(ChapterRef(book: m.book, chapter: m.chapter), verse: m.verse)
                } label: {
                    MarkEntryRow(mark: m, translation: translation)
                }
                // Endet an der rechten Textkante, nicht ein Stück dahinter.
                .alignmentGuide(.listRowSeparatorTrailing) { $0.width }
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
