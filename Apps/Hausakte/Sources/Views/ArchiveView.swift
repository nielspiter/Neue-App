import SwiftUI
import PhotoCore

/// „Akte“ (Start): Suche, die nächste Frist (großes Datum und die Fundstelle im echten Papier), dann alle Mappen mit ihren Papieren
/// und dem, was fehlt, zuletzt Abgelegtes.
struct ArchiveView: View {
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Nur für Bildschirmfotos der CI: `-shotSearch <Wort>` und `-shotScreen mappe` (mit `-shotFolder <Mappe>`).
    @State private var query = UserDefaults.standard.string(forKey: "shotSearch") ?? ""
    @State private var path: [Folder] = UserDefaults.standard.string(forKey: "shotScreen") == "mappe"
        ? [UserDefaults.standard.string(forKey: "shotFolder").flatMap(Folder.init(rawValue:)) ?? .home] : []
    @State private var confirmRebuild = false
    @State private var editing: Doc?

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenHeader(title: T("tab.archive")) { if !store.docs.isEmpty { importMenu } }
                    if store.isUnreadable {
                        unreadable
                    } else if store.docs.isEmpty {
                        FirstPaper().padding(.top, 16)
                    } else {
                        searchField.padding(.top, 12)
                        if query.trimmingCharacters(in: .whitespaces).isEmpty { overview } else { SearchResults(query: query) }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            // Nur für Bildschirmfotos der CI: `-shotScreen mappen` zeigt das Ende der Seite.
            .defaultScrollAnchor(UserDefaults.standard.string(forKey: "shotScreen") == "mappen" ? .bottom : nil)
            .background(Palette.paper.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Folder.self) { FolderView(folder: $0) }
        }
        .deadlineEditor($editing)
    }

    private var searchField: some View {
        HStack(spacing: isLarge ? 12 : 9) {
            GlyphView(glyph: .search, size: isLarge ? 30 : 19, weight: 2).foregroundStyle(Palette.quiet)
            TextField("", text: $query, prompt: Text(isLarge ? T("search.short") : T("search.placeholder", count: store.docs.count))
                .foregroundStyle(Palette.quiet))
                .font(Typo.text(16))
                .foregroundStyle(Palette.ink)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .accessibilityLabel(T("search.short"))
            if !query.isEmpty {
                Button { query = "" } label: { Image(systemName: "xmark.circle.fill").font(.body).tapArea() }
                    .buttonStyle(.plain).foregroundStyle(Palette.sub)
                    .accessibilityLabel(T("common.clear"))
            }
        }
        .padding(.horizontal, isLarge ? 20 : 14)
        .frame(minHeight: isLarge ? 66 : 44)
        .background(Palette.surface, in: Capsule())
    }

    /// Vorhandenes übernehmen: Foto oder PDF, ohne neu zu scannen.
    private var importMenu: some View {
        Menu {
            Button { nav.request = .photos } label: { Label(T("import.photos"), systemImage: "photo") }
            Button { nav.request = .files } label: { Label(T("import.files"), systemImage: "folder") }
        } label: {
            RoundLabel(glyph: .importing)
        }
        .accessibilityLabel(T("import.title"))
        .accessibilityIdentifier("importButton")
    }

    /// Das Verzeichnis lässt sich nicht lesen: ehrlich sagen, nichts überschreiben, zwei Wege anbieten.
    private var unreadable: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("store.unreadable.title")).font(Typo.text(19, .semibold, .title3)).foregroundStyle(Palette.ink)
            Text(T("store.unreadable.body")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
            Button(T("store.retry")) { store.load() }.buttonStyle(.slab).padding(.top, 8)
            Button { confirmRebuild = true } label: { QuietLabel(title: T("store.rebuild")) }.buttonStyle(.plain)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 24)
        .alert(T("store.rebuild"), isPresented: $confirmRebuild) {
            Button(T("store.rebuild")) {
                do {
                    try store.rebuild()
                    Task { await store.recognizePending() }
                } catch {
                    store.saveFailed = true
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("store.rebuildConfirm"))
        }
    }

    @ViewBuilder private var overview: some View {
        let upcoming = store.upcoming(from: nav.today)
        let overdue = store.overdue(from: nav.today)
        if !overdue.isEmpty { overdueRow(overdue.count) }
        if let next = upcoming.first {
            nextHead(upcoming.count).padding(.top, isLarge ? 18 : overdue.isEmpty ? 32 : 16)
            NextDeadline(doc: next, today: nav.today) { editing = next }.padding(.top, 8)
            if isLarge, upcoming.count > 1 { allRow(upcoming.count).padding(.top, 14) }
        } else {
            Text(overdue.isEmpty && store.doneDeadlines.isEmpty ? T("archive.noDeadlines") : T("deadlines.noneUpcoming"))
                .font(Typo.text(16)).foregroundStyle(Palette.quiet)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 28)
        }
        let missing = store.missingDeadlines
        ForEach(missing.prefix(2)) { doc in
            MissingDeadlineRow(doc: doc) { editing = doc }
                .overlay(alignment: .top) { Hairline() }
                .padding(.top, doc.id == missing.first?.id ? 18 : 0)
        }
        if !missing.isEmpty { Hairline() }
        folderList.padding(.top, 26)
        recentList
    }

    private func nextHead(_ count: Int) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            SectionLabel(title: T("archive.next"))
            if !isLarge, count > 1 {
                Button { nav.tab = .deadlines } label: {
                    HStack(spacing: 5) {
                        Text(T("archive.all", count)).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.quiet)
                        Chevron()
                    }
                    .fixedSize()
                    .tapArea()
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("archive.allDeadlines", count))
            }
        }
    }

    private func allRow(_ count: Int) -> some View {
        Button { nav.tab = .deadlines } label: {
            HStack {
                Text(T("archive.allDeadlines", count)).font(Typo.text(16, .medium)).foregroundStyle(Palette.ink)
                Spacer(minLength: 8)
                Chevron()
            }
            .frame(minHeight: 64)
            .overlay(alignment: .top) { Hairline() }
            .overlay(alignment: .bottom) { Hairline() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Vorbei und nicht abgehakt: eine Zeile, die zu „Fristen“ führt.
    private func overdueRow(_ count: Int) -> some View {
        Button { nav.tab = .deadlines } label: {
            HStack(spacing: 10) {
                Text(T("archive.overdue", count: count)).font(Typo.text(17, .medium)).foregroundStyle(Palette.warn)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Chevron()
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 14)
    }

    /// Alle Mappen als Zeilen, zuerst die mit offenen Punkten.
    private var folderList: some View {
        let complete = Folder.allCases.filter { store.state(of: $0).isComplete }.count
        return VStack(alignment: .leading, spacing: 0) {
            SectionLabel(title: T("archive.folders"), detail: T("archive.complete", complete, Folder.allCases.count))
            ForEach(Array(store.foldersByNeed.enumerated()), id: \.element.id) { i, folder in
                NavigationLink(value: folder) { FolderRow(folder: folder) }
                    .buttonStyle(.plain)
                    .overlay(alignment: .top) { if i > 0 { Hairline() } }
            }
        }
    }

    @ViewBuilder private var recentList: some View {
        let recent = Array(store.docs.sorted { $0.created > $1.created }.prefix(isLarge ? 3 : 2))
        SectionLabel(title: T("archive.recent")).padding(.top, 26)
        if isLarge {
            ForEach(Array(recent.enumerated()), id: \.element.id) { i, doc in
                Button { nav.openDoc = doc } label: { RecentRow(doc: doc) }.buttonStyle(.plain)
                    .overlay(alignment: .top) { if i > 0 { Hairline() } }
            }
        } else {
            // Zwei Spalten wie in der Mappe: In drei müssten lange Namen kleiner werden als ihre Nachbarn.
            let width = ((Typo.contentWidth - 17) / 2).rounded(.down)
            let font = Typo.inColumn(recent.map(\.title), 17, .medium, columns: 2)
            HStack(alignment: .top, spacing: 17) {
                ForEach(recent) { doc in
                    Button { nav.openDoc = doc } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            PageMini(url: store.pdfURL(for: doc), width: width, radius: 5)
                            Text(doc.title).font(font).foregroundStyle(Palette.ink)
                                .lineLimit(3)
                                .fixedSize(horizontal: false, vertical: true)
                                .multilineTextAlignment(.leading)
                        }
                        .frame(width: width, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.top, 14)
        }
    }
}

/// Leere Akte: die beiden Wege zum ersten Papier und darunter alle Mappen mit ihren noch leeren Plätzen. Ein Tipp auf eine Mappe
/// öffnet sie; dort steht an jedem Platz „Scannen“.
struct FirstPaper: View {
    @Environment(AppNav.self) private var nav

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("archive.empty.title")).font(Typo.fitting(T("archive.empty.title"), 24, .semibold, .title2, inset: 40))
                .tracking(-0.3)
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T("archive.empty.body")).font(Typo.text(16)).foregroundStyle(Palette.quiet).lineSpacing(2)
                .padding(.top, 7)
            Button { nav.request = .scan } label: {
                HStack(spacing: 9) {
                    GlyphView(glyph: .scan, size: 20, weight: 2.1)
                    Text(T("archive.empty.scan"))
                }
            }
            .buttonStyle(.slabScan)
            .padding(.top, 20)
            Menu {
                Button { nav.request = .photos } label: { Label(T("import.photos"), systemImage: "photo") }
                Button { nav.request = .files } label: { Label(T("import.files"), systemImage: "folder") }
            } label: {
                QuietLabel(title: T("archive.empty.import"))
            }
            .padding(.top, 2)
            SectionLabel(title: T("archive.folders")).padding(.top, 20)
            ForEach(Array(Folder.allCases.enumerated()), id: \.element.id) { i, folder in
                NavigationLink(value: folder) { FolderRow(folder: folder) }
                    .buttonStyle(.plain)
                    .overlay(alignment: .top) { if i > 0 { Hairline() } }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Die nächste Frist: Titel und Art, das Datum groß mit den Resttagen, die Fundstelle im echten Papier und die Erinnerung.
struct NextDeadline: View {
    let doc: Doc
    let today: Date
    let onEdit: () -> Void
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if let d = doc.deadline {
            let days = daysUntil(d.date, from: today)
            VStack(alignment: .leading, spacing: 0) {
                Button { nav.openDoc = doc } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        headline(d)
                        date(d, days)
                        // Unklar gelesen: Das steht schon hier, nicht erst auf dem Papier.
                        if d.certainty == .likely {
                            Text(T("certainty.check").capitalizedFirst).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.warn)
                                .padding(.top, 4)
                        }
                        proof(d).padding(.top, 16)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .contextMenu {
                    Button { store.finish(doc) } label: { Label(d.kind.doneTitle, systemImage: "checkmark.circle") }
                    Button(action: onEdit) { Label(T("doc.editDeadline"), systemImage: "calendar") }
                }
                .accessibilityAction(named: d.kind.doneTitle) { store.finish(doc) }
                .accessibilityAction(named: T("doc.editDeadline"), onEdit)
                ReminderLine(text: reminderText(d, docID: doc.id, status: .on)).padding(.top, 14)
            }
        }
    }

    private func headline(_ d: Deadline) -> some View {
        let title = Text(doc.title).font(Typo.fitting(doc.title, 17, .medium, inset: 40)).foregroundColor(Palette.ink)
        let kind = Text(" " + d.kind.shortLabel).font(Typo.text(17)).foregroundColor(Palette.quiet)
        return (title + kind).fixedSize(horizontal: false, vertical: true).multilineTextAlignment(.leading)
    }

    private func date(_ d: Deadline, _ days: Int) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(alignment: .bottom, spacing: 8))
        return layout {
            BigText(text: d.date.shortDay, size: 70, limit: 94, width: isLarge ? nil : Typo.contentWidth - 118,
                    color: isUrgent(days) ? Palette.warn : Palette.ink)
            if !isLarge { Spacer(minLength: 0) }
            Text(daysLeftText(days)).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                .lineLimit(1).fixedSize()
                .padding(.bottom, isLarge ? 0 : 7)
        }
        .padding(.top, isLarge ? 10 : 4)
    }

    @ViewBuilder private func proof(_ d: Deadline) -> some View {
        if let quote = d.quote {
            FoundLine(source: .file(store.pdfURL(for: doc)), quote: quote, page: d.page ?? 1, width: Typo.contentWidth)
        } else {
            Text(T("certainty.manual").capitalizedFirst).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
        }
    }
}

/// Mappe als Zeile: Name, Stand und ihre Papiere als kleine Seiten; was fehlt, ist ein leerer Platz.
struct FolderRow: View {
    let folder: Folder
    @Environment(DocStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let state = store.state(of: folder)
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            VStack(alignment: .leading, spacing: 0) {
                Text(folder.title).font(Typo.fitting(folder.title, 17, .medium, inset: isLarge ? 40 : 200)).foregroundStyle(Palette.ink)
                Text(state.text).font(Typo.text(15, state.isWarning ? .medium : .regular, .subheadline))
                    .foregroundStyle(state.isWarning ? Palette.warn : Palette.sub)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            if !isLarge { Spacer(minLength: 0) }
            minis(state, width: isLarge ? 52 : 30)
        }
        .padding(.vertical, isLarge ? 16 : 11)
        .frame(maxWidth: .infinity, minHeight: 67, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(folder.title)
        .accessibilityValue(state.count > 0 ? T("me.papers", count: state.count) + ", " + state.text : state.text)
    }

    /// Höchstens vier Plätze, danach „+3“.
    private func minis(_ state: DocStore.FolderState, width: CGFloat) -> some View {
        let docs = store.docs(in: folder)
        // Eine leere Mappe hat immer mindestens einen Platz.
        let gaps = max(min(state.missing.count, 3), docs.isEmpty ? 1 : 0)
        let shown = docs.prefix(4 - gaps)
        let hidden = docs.count - shown.count
        return HStack(spacing: 6) {
            ForEach(shown) { PageMini(url: store.pdfURL(for: $0), width: width) }
            ForEach(0..<gaps, id: \.self) { _ in PageGap(width: width) }
            if hidden > 0 {
                Text("+\(hidden)").font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub).padding(.leading, 2)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Zuletzt abgelegt bei sehr großer Schrift: Titel und Mappe untereinander.
struct RecentRow: View {
    let doc: Doc

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(doc.title).font(Typo.fitting(doc.title, 17, .medium, inset: 90)).foregroundStyle(Palette.ink)
                Text(doc.folder.title).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 6)
            Chevron()
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Treffer der Suche im erkannten Text (SOLL.md P4).
struct SearchResults: View {
    let query: String
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let hits = store.search(query)
        // Nur was zu sehen ist, sucht seinen Ausschnitt.
        LazyVStack(alignment: .leading, spacing: 0) {
            SectionLabel(title: T("search.results", count: hits.count)).padding(.top, 24).padding(.bottom, 4)
            if hits.isEmpty {
                Text(T("search.none")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
            ForEach(Array(hits.enumerated()), id: \.element.id) { i, doc in
                Button { nav.openDoc = doc } label: { row(doc) }
                    .buttonStyle(.plain)
                    .overlay(alignment: .top) { if i > 0 { Hairline() } }
            }
        }
    }

    /// Titel, Mappe und Person in einer Zeile, darunter die gefundene Zeile aus dem Papier in der Klammer.
    private func row(_ doc: Doc) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let person = store.person(doc.personID)?.name
        let place = [doc.folder.title, person].compactMap { $0 }.joined(separator: ", ")
        return VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(doc.title).font(Typo.fitting(doc.title, 17, .medium, inset: 40)).foregroundStyle(Palette.ink)
                Text(place).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            }
            .fixedSize(horizontal: false, vertical: true)
            if let hit = store.hit(in: doc, for: query) {
                if isLarge { QuoteText(text: hit.line) } else { HitLine(url: store.pdfURL(for: doc), hit: hit) }
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 16)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Die gefundene Zeile als Ausschnitt des echten Papiers in der Klammer. Bis er da ist, oder wenn er sich nicht finden lässt, steht
/// dort der gelesene Text.
private struct HitLine: View {
    let url: URL
    let hit: DocStore.SearchHit
    @State private var picture: UIImage?

    private var room: CGFloat { Typo.contentWidth - 36 }

    var body: some View {
        Group {
            if let picture {
                let size = fitted(picture.size)
                Image(uiImage: picture).resizable().interpolation(.high)
                    .frame(width: size.width, height: size.height)
                    .blendMode(.multiply)
            } else {
                Text(hit.line).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Color.black.opacity(0.8))
                    .lineLimit(2)
            }
        }
        .padding(.horizontal, 18).padding(.vertical, 10)
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        .lensCard(hasShadow: false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("found.spoken", hit.line))
        .task(id: "\(url.lastPathComponent)|\(hit.page)|\(hit.line)") { await load() }
    }

    /// So breit wie möglich, aber höchstens rund 24 Punkt Schrift und nie größer als die Zeile breit ist.
    private func fitted(_ size: CGSize) -> CGSize {
        let ratio = size.width / max(size.height, 1)
        let height = min(28, room / max(ratio, 0.01))
        return CGSize(width: height * ratio, height: height)
    }

    private func load() async {
        picture = nil
        // Während jemand tippt, nicht jede Zwischenstufe suchen.
        try? await Task.sleep(for: .milliseconds(250))
        guard !Task.isCancelled else { return }
        let found = await QuoteLocator.find(.file(url), quote: hit.line, page: hit.page)
        // Über mehrere Zeilen verteilt oder sehr lang wäre die Schrift im Ausschnitt kleiner als der Text. Beschriftung und Wert auf
        // einer Höhe zählen als zwei Stücke, sind aber eine Zeile.
        guard !Task.isCancelled, let found, found.rows == 1 || found.sheet.line.height < 20, fitted(found.line.size).height >= 12 else { return }
        picture = found.line
    }
}
