import SwiftUI
import SwiftData
import PhotoCore

/// Profil „Ich“: groß die Zahl der gelesenen Kapitel mit dem Stand in Büchern, darunter die ganze Bibel als geschlossenes Buch, dessen
/// Schnitt an den gelesenen Stellen golden ist, und die zuletzt gelesenen Bücher, jedes mit seinem eigenen Schnitt. Darunter die letzte Markierung in ihrer Farbe, Gebete und die Lesetage der
/// letzten Woche als Blätter. Der Stand führt zu allen 66 Büchern; die Herkunft der Texte steht in den Einstellungen.
/// Die Einstellungen stehen oben rechts. In der neuen Gestaltung ist die Bibel aufgefächert, ein Blatt je Buch (`FanBook`).
struct ProfileView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(AppNav.self) private var nav
    @Query private var marks: [VerseMark]
    @Query private var prayers: [Prayer]
    @Query private var enrollments: [PlanEnrollment]
    @Query private var readChapters: [ReadChapter]
    @Query private var readingDays: [ReadingDay]
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @ScaledMetric(relativeTo: .largeTitle) private var countSize: CGFloat = 56

    /// Neue Gestaltung (nur Testversionen). In den Bedienungshilfen-Größen gilt die bisherige: Dort braucht der Text die ganze Breite.
    private var isLargeBold: Bool { typeSize.isAccessibilitySize && LookVariant.shown(lookRaw) == .bold }
    private var isBold: Bool { !typeSize.isAccessibilitySize && LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        @Bindable var nav = nav
        NavigationStack(path: $nav.mePath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TabTitle(title: T("tab.me")) {
                        RoundButton(symbol: "slider.horizontal.3", label: T("me.settings")) { nav.mePath = [.settings] }
                            .padding(.trailing, -8)
                    }
                    // Sonst klebt die große Zahl am Titel der Seite.
                    books.padding(.top, 12)
                    links
                    // In der neuen Gestaltung steht das schon oben unter der Zahl.
                    if !isBold {
                        Text(T("me.local"))
                            .font(.footnote)
                            .foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 16)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
            .statusBarCover(isBold ? MeSky.top : Palette.paper)
            .background { if isBold { MeSky() } }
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

    /// Breite des geschlossenen Buchs im Verhältnis zum Bildschirm: rund 180 Punkt hoch sichtbar.
    private static let bookShare: CGFloat = 0.8

    private var books: some View {
        let read = ReadingLog.allRead(chapters: readChapters, enrollments: enrollments)
        let recent = Shelf.recent(ReadingLog.lastRead(chapters: readChapters, enrollments: enrollments), read: read, most: 3)
        return VStack(alignment: .leading, spacing: 0) {
            // Zuerst die eigene Zahl mit dem ganzen Stand, dann das Buch dazu. Alles zusammen führt zu den 66 Büchern.
            Button { nav.mePath.append(.shelf) } label: {
                Group {
                    if isBold { boldStanding(read) } else { standing(read) }
                }
                .contentShape(Rectangle())
            }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spokenStanding(read))
                .accessibilityHint(T("me.allBooks"))
                .accessibilityAddTraits([.isButton, .isHeader])
                .accessibilityAction { nav.mePath.append(.shelf) }
            if isLargeBold {
                // Größte Schrift in der neuen Gestaltung: dasselbe aufgefächerte Buch, ganz im Bild.
                FanBookPicture(read: read)
                    .frame(width: Self.fanWidth(screen: UIScreen.main.bounds.size))
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, -24)
                    .padding(.top, 8)
            } else if !isBold {
                wideBook(read)
            }
            if !recent.isEmpty {
                // Erst die angefangenen Bücher mit eigener Überschrift, dann mit Abstand die übrigen Bereiche.
                Text(T("picker.recent"))
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, isBold ? 28 : 10)
                    .padding(.bottom, isBold ? 4 : 0)
                ForEach(recent, id: \.code) { bookRow($0, read: read) }
            }
            Rectangle().fill(Palette.line).frame(height: 1).padding(.top, recent.isEmpty ? 12 : (isBold ? 32 : 24))
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Das Buch ragt rechts aus dem Bild; kleiner bleibt es an diesem Rand.
    private func wideBook(_ read: Set<ChapterRef>) -> some View {
        Button { nav.mePath.append(.shelf) } label: {
            GiltBook(read: read)
                .frame(width: UIScreen.main.bounds.width * Self.bookShare)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, -24)
        // Das Bild hat oben 10 und unter dem Schatten 14 pt leeren Rand. Oben bleiben zum Stand 18 pt Luft.
        .padding(.top, 8)
        .padding(.bottom, -14)
        // Unter den Texten, damit sein leerer Rand ihnen keinen Tipp nimmt.
        .zIndex(-1)
        // Dasselbe tut der Stand darüber.
        .accessibilityHidden(true)
    }

    /// Breite des aufgefächerten Buchs. So niedrig, dass Markierungen und Notizen noch im ersten Bild stehen, auf dem kleinen iPhone noch etwas kleiner.
    nonisolated static func fanWidth(screen: CGSize) -> CGFloat {
        let share: CGFloat = screen.height < 700 ? 0.6 : 0.68
        return min(screen.width * share, 300)
    }

    /// Groß die Zahl, „von 1.189 Kapiteln gelesen“ in einer Zeile, wo die Daten liegen, dann das aufgefächerte Buch mit einem Blatt je Bibelbuch.
    private func boldStanding(_ read: Set<ChapterRef>) -> some View {
        let size = countSize * 1.25
        return VStack(alignment: .leading, spacing: 0) {
            Text("\(read.count)")
                .font(.system(size: size, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.vertical, -size * 0.07)
            Text(T("me.chaptersOf", Bible.totalChapters))
                .font(.body)
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(T("me.local"))
                .font(.footnote)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            FanBookPicture(read: read)
                .frame(width: Self.fanWidth(screen: UIScreen.main.bounds.size))
                .frame(maxWidth: .infinity)
                .padding(.horizontal, -24)
                .padding(.top, 14)
                .padding(.bottom, 8)
            HStack(spacing: 8) {
                Text(T("me.leafPerBook", Shelf.started(read: read), Bible.books.count))
                    .font(.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                RowArrow()
            }
            .frame(minHeight: 44)
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Der ganze Stand für VoiceOver; in der neuen Gestaltung gehört der Hinweis zum Speichern dazu.
    private func spokenStanding(_ read: Set<ChapterRef>) -> String {
        let chapters: String = T("book.chapters", read.count, Bible.totalChapters)
        let state = "\(chapters), \(begun(read))"
        return isBold ? "\(state). \(T("me.local"))" : state
    }

    private func begun(_ read: Set<ChapterRef>) -> String { T("shelf.begun", Shelf.started(read: read), Bible.books.count) }

    /// „64“, „von 1.189 Kapiteln gelesen“, „8 von 66 Büchern begonnen“.
    private func standing(_ read: Set<ChapterRef>) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text("\(read.count)")
                    .font(.system(size: countSize, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(Palette.ink)
                    // Über und unter den Ziffern ist in der Zeile reichlich Luft.
                    .padding(.vertical, -countSize * 0.07)
                Text(T("me.chaptersOf", Bible.totalChapters))
                    .font(.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .titleSize()
            HStack(spacing: 8) {
                // Neben dem Text stehen Abstand und Pfeil (zusammen höchstens 40).
                Text(WordFit.lines(begun(read), typeSize: typeSize, beside: 40))
                    .font(.body)
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                // Rechts in der Flucht der Pfeile darunter.
                RowArrow()
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Ein angefangenes Buch: voller Name und Stand, darunter über die ganze Breite sein Schnitt, golden an den gelesenen Stellen. Der
    /// Schnitt trennt zugleich die Zeilen.
    private func bookRow(_ info: BookInfo, read: Set<ChapterRef>) -> some View {
        let done = Set(read.filter { $0.book == info.code }.map { $0.chapter - 1 })
        return NavigationLink(value: MeRoute.book(info.code)) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    AdaptiveStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(info.name).font(.body).foregroundStyle(Palette.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(T("me.of", done.count, info.chapters)).font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    RowArrow()
                }
                LeafStrip(count: info.chapters, filled: done, current: nil, height: 7, isSolid: true)
                    .frame(height: 11, alignment: .top)
            }
            .padding(.top, isBold ? 15 : 11)
            .frame(minHeight: isBold ? 62 : 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: Weitere Bereiche

    /// Die jüngste Markierung.
    private var lastHighlight: VerseMark? { marks.filter(\.isHighlighted).max { $0.changedAt < $1.changedAt } }

    private var marksRow: some View {
        NavigationLink(value: MeRoute.marks) {
            VStack(alignment: .leading, spacing: 0) {
                LineRow(title: T("me.searchAll"), value: "\(marks.count)")
                if let mark = lastHighlight {
                    // Neue Gestaltung: Die Stelle steht frei über dem Vers, nicht in seinem Farbfeld.
                    if isBold {
                        Text(mark.ref.label)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Palette.accent)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 2)
                            .padding(.bottom, 10)
                    }
                    MarkedVerse(mark: mark, translation: Translation(rawValue: translationRaw) ?? .standard, lines: 3)
                        .padding(.top, 2)
                        .padding(.bottom, isBold ? 24 : 18)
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

/// Heller Himmel hinter dem Kopf von „Ich“ (neue Gestaltung), läuft zur Mitte hin in den Grund aus und rollt nicht mit.
private struct MeSky: View {
    static let top = Palette.dynamic(0xDDE4FA, 0x161C44)
    private static let middle = Palette.dynamic(0xEDF1FC, 0x10142B)

    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(stops: [.init(color: Self.top, location: 0), .init(color: Self.top, location: 0.12),
                                   .init(color: Self.middle, location: 0.55), .init(color: Palette.paper, location: 1)],
                           startPoint: .top, endPoint: .bottom)
                .frame(height: 520)
            Spacer(minLength: 0)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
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

/// „Alle 66 Bücher“, gegliedert nach Testament und Gruppe: je Buch der volle Name, der Stand in Zahlen und sein Schnitt, golden an den
/// gelesenen Stellen. Der Stift zeigt eigene Markierungen oder Notizen. Tipp öffnet das Buch.
private struct ShelfPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var marks: [VerseMark]
    @Query private var enrollments: [PlanEnrollment]
    @Query private var readChapters: [ReadChapter]

    var body: some View {
        let read = ReadingLog.allRead(chapters: readChapters, enrollments: enrollments)
        let done = Dictionary(grouping: read, by: \.book).mapValues { Set($0.map { $0.chapter - 1 }) }
        let marked = Set(BookTab.make(marks).map(\.book))
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if !read.isEmpty {
                    Text(WordFit.lines(T("shelf.started", Shelf.started(read: read), Bible.books.count, Shelf.finished(read: read)), typeSize: typeSize))
                        .font(.body)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 10)
                }
                legend(hasMarks: !marked.isEmpty)
                testament(T("picker.ot"), Shelf.oldGroups, done: done, marked: marked).padding(.top, 28)
                testament(T("picker.nt"), Shelf.newGroups, done: done, marked: marked).padding(.top, 36)
            }
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .subPage(T("me.allBooks"))
    }

    /// Was Gold und Stift heißen.
    private func legend(hasMarks: Bool) -> some View {
        AdaptiveStack(spacing: 16) {
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 1.5, style: .continuous).fill(Palette.gold).frame(width: 18, height: 6)
                Text(T("week.read"))
            }
            if hasMarks {
                HStack(spacing: 6) {
                    Image(systemName: "pencil")
                    Text(T("legend.marked"))
                }
            }
            Spacer(minLength: 0)
        }
        .font(.footnote)
        .foregroundStyle(Palette.muted)
        .accessibilityHidden(true)
    }

    private func testament(_ title: String, _ groups: [Shelf.Group], done: [String: Set<Int>], marked: Set<Int>) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionTitle(title)
            ForEach(groups) { group in
                VStack(alignment: .leading, spacing: 4) {
                    SectionLabel(T(group.id))
                    grid(group.books, done: done, marked: marked)
                }
            }
        }
    }

    private func grid(_ books: [BookInfo], done: [String: Set<Int>], marked: Set<Int>) -> some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 20), count: typeSize.isAccessibilitySize ? 1 : 2)
        return LazyVGrid(columns: columns, spacing: 4) {
            ForEach(books, id: \.code) { info in
                let read: Set<Int> = done[info.code] ?? []
                let isMarked = marked.contains(Bible.order[info.code] ?? -1)
                NavigationLink(value: MeRoute.book(info.code)) {
                    BookCell(info: info, read: read, isMarked: isMarked)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(info.name)
                .accessibilityValue(value(info, read: read.count, isMarked: isMarked))
            }
        }
    }

    private func value(_ info: BookInfo, read: Int, isMarked: Bool) -> String {
        var parts: [String] = []
        if read > 0 { parts.append("\(T("me.of", read, info.chapters)) \(T("week.read"))") }
        if isMarked { parts.append(T("legend.marked")) }
        return parts.joined(separator: ", ")
    }
}

/// Ein Buch der Übersicht: Name, daneben der Stand („9/50“, ganz gelesen ein Haken), darunter sein Schnitt.
private struct BookCell: View {
    let info: BookInfo
    /// Gelesene Kapitel, 0-basiert.
    let read: Set<Int>
    let isMarked: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 6) {
                Text(info.name)
                    .font(.body.weight(read.isEmpty ? .regular : .semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if isMarked { Image(systemName: "pencil").font(.footnote.weight(.semibold)) }
                if read.count >= info.chapters {
                    Image(systemName: "checkmark").font(.footnote.weight(.bold))
                } else if !read.isEmpty {
                    Text("\(read.count)/\(info.chapters)").font(.footnote).monospacedDigit().lineLimit(1).fixedSize()
                }
            }
            .foregroundStyle(Palette.muted)
            LeafStrip(count: info.chapters, filled: read, current: nil, height: 5, isSolid: true)
                .frame(height: 9, alignment: .top)
        }
        .padding(.vertical, 6)
        .frame(minHeight: 48)
        .contentShape(Rectangle())
    }
}

/// „Markierungen und Notizen“: Suche über alles, darunter die Verse selbst in ihrer Farbe, nach Bibelbuch geordnet (oder nach Datum,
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
        ForEach(marks.sorted { $0.changedAt > $1.changedAt }) { m in entryButton(m, showDate: true) }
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

/// „Lesetage und Abzeichen“: das heutige Datum, die Serie, alle Lesetage, die letzten fünf Wochen als Blätter und die Abzeichen als
/// Lesebändchen.
private struct DaysPage: View {
    @Environment(AppNav.self) private var nav
    @Environment(BadgeStore.self) private var badges
    @Query private var readingDays: [ReadingDay]
    @Query private var enrollments: [PlanEnrollment]
    @Query private var marks: [VerseMark]

    var body: some View {
        let streak = ReadingStats.streak(readingDays, now: CoreClock.now)
        let best = ReadingStats.best(readingDays)
        let known = Set(readingDays.map(\.dayKey))
        let milestones = Milestone.make(badges.all, unlocked: Set(badges.unlocked.keys), readingDays: known.count, streak: streak,
                                        enrollments: enrollments, notes: marks.filter(\.hasNote).count)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(nav.today.text(.dateTime.weekday(.wide).day().month(.wide)))
                    .font(.body)
                    .foregroundStyle(Palette.muted)
                Text(streak == 0 ? T("days.none") : T(streak == 1 ? "streak.days1" : "streak.days", streak))
                    .font(streak == 0 ? .title3 : AppFont.pageTitle)
                    .foregroundStyle(Palette.ink)
                    .titleSize()
                    .padding(.top, 4)
                if !known.isEmpty {
                    Text(T("days.total", known.count)).font(.body).foregroundStyle(Palette.muted).padding(.top, 4)
                }
                // Nur, wenn die laufende Serie nicht selbst die längste ist.
                if best > streak {
                    Text(T("days.best", best)).font(.body).foregroundStyle(Palette.muted).padding(.top, 2)
                }
                SectionLabel(T("days.weeks")).padding(.top, 28)
                ReadingWeeks(known: known, today: nav.today).padding(.top, 10)
                SectionTitle(T("me.badges")).padding(.top, 36).padding(.bottom, 12)
                ForEach(milestones) { MilestoneRow(milestone: $0) }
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

/// Die letzten fünf Wochen, ein Blatt je Tag: golden = gelesen, blau umrandet = heute noch offen. Kommende Tage bleiben frei.
private struct ReadingWeeks: View {
    let known: Set<String>
    let today: Date

    var body: some View {
        let weeks = ReadingStats.weeks(5, until: today)
        let past = weeks.flatMap { $0 }.filter { $0 <= today }
        let read = past.filter { known.contains(DayKey.string($0)) }.count
        VStack(spacing: 5) {
            HStack(spacing: 5) {
                ForEach(weeks.first ?? [], id: \.self) { day in
                    Text(day.text(.dateTime.weekday(.abbreviated)))
                        .font(.footnote)
                        .foregroundStyle(Palette.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        .frame(maxWidth: .infinity)
                }
            }
            ForEach(weeks, id: \.self) { week in
                HStack(spacing: 5) { ForEach(week, id: \.self) { cell($0) } }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("days.weeks"))
        .accessibilityValue("\(T("me.of", read, past.count)) \(T("week.read"))")
    }

    @ViewBuilder
    private func cell(_ day: Date) -> some View {
        if day > today {
            Color.clear.frame(maxWidth: .infinity).frame(height: 40)
        } else {
            LeafCell(text: "\(Calendar.current.inGregorian.component(.day, from: day))", isDone: known.contains(DayKey.string(day)), isCurrent: false,
                     isOverdue: day == today, height: 40, size: 16)
        }
    }
}

/// Ein Abzeichen mit seinem Stand aus den Daten des Nutzers.
struct Milestone: Identifiable, Equatable {
    let id: String
    let title: String
    /// Was dafür nötig ist oder war.
    let detail: String?
    let isReached: Bool
    let done: Int
    /// 0 = es gibt noch nichts zu zählen (kein laufender Plan).
    let goal: Int

    /// Erreichte zuerst, sonst in der festen Reihenfolge der App.
    static func make(_ badges: [Badge], unlocked: Set<String>, readingDays: Int, streak: Int, enrollments: [PlanEnrollment],
                     notes: Int) -> [Milestone] {
        let all: [Milestone] = badges.map { (badge: Badge) -> Milestone in
            let count = standing(badge.id, readingDays: readingDays, streak: streak, enrollments: enrollments, notes: notes)
            let isReached = unlocked.contains(badge.id) || (count.goal > 0 && count.done >= count.goal)
            // „Du hast zum ersten Mal gelesen“ stimmt erst danach.
            let detail: String? = isReached || badge.id != "first_day" ? badge.detail : nil
            return Milestone(id: badge.id, title: badge.title, detail: detail, isReached: isReached, done: count.done, goal: count.goal)
        }
        return all.filter(\.isReached) + all.filter { !$0.isReached }
    }

    private static func standing(_ id: String, readingDays: Int, streak: Int, enrollments: [PlanEnrollment], notes: Int) -> (done: Int, goal: Int) {
        switch id {
        case "first_day": return (readingDays, 1)
        case "streak_7": return (streak, 7)
        case "notes_10": return (notes, 10)
        case "first_plan":
            // Der laufende Plan, dem am wenigsten Tage fehlen.
            let running: [(done: Int, goal: Int)] = enrollments.compactMap { e in
                guard e.finishedAt == nil, let plan = e.plan else { return nil }
                return (done: e.progress.doneCount, goal: plan.length)
            }
            return running.min { ($0.goal - $0.done) < ($1.goal - $1.done) } ?? (done: 0, goal: 0)
        default: return (0, 0)
        }
    }
}

/// Ein Abzeichen als Lesebändchen, das aus der Linie hängt: blau = erreicht, nur umrandet = noch offen, daneben der Stand.
private struct MilestoneRow: View {
    let milestone: Milestone

    var body: some View {
        HStack(alignment: .top, spacing: 18) {
            ribbon.frame(width: 16, height: 38).padding(.leading, 2)
            AdaptiveStack(alignment: .firstTextBaseline, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(milestone.title).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                    if let detail = milestone.detail { Text(detail).font(.subheadline).foregroundStyle(Palette.muted) }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                if showsStand {
                    Text(T("me.of", milestone.done, milestone.goal)).font(.subheadline).monospacedDigit().foregroundStyle(Palette.ink)
                }
            }
            .padding(.vertical, 14)
        }
        .frame(minHeight: 64, alignment: .top)
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
        .accessibilityElement(children: .combine)
        .accessibilityValue(milestone.isReached ? CoreText.current("badge.unlocked") : "")
    }

    private var showsStand: Bool { !milestone.isReached && milestone.goal > 1 }

    @ViewBuilder
    private var ribbon: some View {
        if milestone.isReached {
            Ribbon().fill(Palette.accent)
        } else {
            Ribbon().stroke(Palette.ring, lineWidth: 1.5)
        }
    }
}

/// Ein Vers in Leseschrift, in der Farbe seiner Markierung wie im Leser. Ohne Farbe (nur Notiz oder Lesezeichen) steht er frei.
private struct MarkedVerse: View {
    let mark: VerseMark
    let translation: Translation
    let lines: Int

    private var color: Color? { mark.isHighlighted ? MarkColor.all[min(mark.colorIndex, MarkColor.all.count - 1)] : nil }

    var body: some View {
        let text = Bible.lines(Bible.textOrNote(mark.ref, in: translation), book: mark.book, in: translation)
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
                    Text(mark.changedAt.text(Date.FormatStyle(date: .abbreviated, time: .omitted)))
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

/// Stand eines Eintrags vor dem Löschen, für „Rückgängig“.
struct MarkCopy {
    let ref: VerseRef
    let colorIndex: Int
    let note: String
    let bookmarked: Bool
    let created: Date
    let changedAt: Date

    init(_ mark: VerseMark) {
        ref = mark.ref
        colorIndex = mark.colorIndex
        note = mark.note
        bookmarked = mark.bookmarked
        created = mark.created
        changedAt = mark.changedAt
    }

    /// Bringt die Einträge zurück; gibt es den Vers noch (nur eine seiner Angaben war gelöscht), bekommt er seinen alten Stand.
    @MainActor
    @discardableResult
    static func restore(_ copies: [MarkCopy], in context: ModelContext) -> Bool {
        let known = (try? context.fetch(FetchDescriptor<VerseMark>())) ?? []
        for copy in copies {
            let mark: VerseMark
            if let existing = known.first(where: { $0.ref == copy.ref }) {
                mark = existing
            } else {
                mark = VerseMark(ref: copy.ref)
                context.insert(mark)
            }
            mark.colorIndex = copy.colorIndex
            mark.note = copy.note
            mark.bookmarked = copy.bookmarked
            mark.created = copy.created
            mark.changedAt = copy.changedAt
        }
        return context.keep()
    }
}

/// Ein Buch mit gelesenen Kapiteln, dem nächsten Kapitel und allen Einträgen, oder alle Einträge einer Farbe. In Bibel-Reihenfolge;
/// Wischen oder „…“ löscht einen Eintrag.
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
    @State private var undo: UndoOffer?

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
                HStack(alignment: .top, spacing: 4) {
                    Button {
                        nav.open(ChapterRef(book: m.book, chapter: m.chapter), verse: m.verse)
                    } label: {
                        MarkEntryRow(mark: m, translation: translation).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    RowMenu(name: m.ref.label) { remove([m]) }.padding(.top, -12).padding(.trailing, -12)
                }
                // Endet an der rechten Textkante, nicht ein Stück dahinter.
                .alignmentGuide(.listRowSeparatorTrailing) { $0.width }
                .listRowInsets(EdgeInsets(top: 8, leading: 24, bottom: 8, trailing: 24))
                .listRowBackground(Palette.paper)
                .listRowSeparatorTint(Palette.line)
            }
            .onDelete { idx in
                let list = items
                remove(idx.map { list[$0] })
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .undoBar($undo)
        .subPage(title)
    }

    private func remove(_ gone: [VerseMark]) {
        let before = gone.map { MarkCopy($0) }
        for mark in gone { context.delete(mark) }
        guard context.keep() else { return }
        undo = UndoOffer { MarkCopy.restore(before, in: context) }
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
    @State private var undo: UndoOffer?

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
                HStack(alignment: .top, spacing: 4) {
                    Button {
                        nav.open(ChapterRef(book: m.book, chapter: m.chapter), verse: m.verse)
                    } label: {
                        MarkEntryRow(mark: m, translation: translation).padding(.vertical, 6).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    RowMenu(name: m.ref.label) { remove([m]) }.padding(.top, -6).padding(.trailing, -12)
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 24, bottom: 8, trailing: 24))
                .listRowBackground(Palette.paper)
                .listRowSeparatorTint(Palette.line)
            }
            .onDelete { idx in
                let list = items
                remove(idx.map { list[$0] })
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .undoBar($undo)
        .subPage(title)
    }

    /// Nimmt nur weg, was diese Liste zeigt; Notiz oder Lesezeichen am selben Vers bleiben.
    private func remove(_ gone: [VerseMark]) {
        let before = gone.map { MarkCopy($0) }
        for mark in gone {
            switch kind {
            case .highlights: mark.colorIndex = -1
            case .notes: mark.note = ""
            case .bookmarks: mark.bookmarked = false
            }
            if mark.isEmpty { context.delete(mark) }
        }
        guard context.keep() else { return }
        undo = UndoOffer { MarkCopy.restore(before, in: context) }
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
