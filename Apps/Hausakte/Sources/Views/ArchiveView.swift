import SwiftUI
import PhotoCore

/// „Akte“ (Start) im Stil „Klammer“: oben die Suche, darunter die eine Hauptkarte mit der nächsten Frist (große Zahl,
/// Textstelle in der Klammer, Seitenvorschau), dann die Mappen als Kacheln mit echten Seitenvorschauen und zuletzt
/// Abgelegtes. Austauschbar: Hauptkarte (`NextDeadlineCard`), Kachel (`FolderTile`) und Zeile (`RecentRow`).
struct ArchiveView: View {
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @State private var query = ""
    /// Mappen als Kacheln (Platz 1) oder als Aktenplan-Liste mit allen 7 Mappen (vorbereitete Alternative, umschaltbar).
    /// Startargument für Bildschirmfotos: `-akte.folderLayout list`.
    @AppStorage("akte.folderLayout") private var folderLayout = "tiles"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenHeader(meta: meta, title: T("tab.archive")) { BrandMark() }
                    searchField
                    if query.trimmingCharacters(in: .whitespaces).isEmpty {
                        overview
                    } else {
                        SearchResults(query: query)
                    }
                }
                .padding(.bottom, 24)
            }
            .background(Palette.paper.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Folder.self) { FolderView(folder: $0) }
        }
    }

    private var meta: String {
        let household = store.index.household.isEmpty ? T("archive.meta.plan") : T("archive.meta.household", store.index.household)
        return household + " · " + T("archive.meta.count", store.docs.count)
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            GlyphView(glyph: .search, size: 19).foregroundStyle(Palette.sub)
            TextField(T("search.placeholder", store.docs.count), text: $query)
                .font(Typo.text(16))
                .foregroundStyle(Palette.ink)
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button { query = "" } label: { Image(systemName: "xmark.circle.fill").font(.body) }
                    .buttonStyle(.plain).foregroundStyle(Palette.sub)
                    .accessibilityLabel(T("common.clear"))
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 44)
        .background(Palette.surface, in: Capsule())
        .padding(.horizontal, 20).padding(.top, 16)
    }

    @ViewBuilder private var overview: some View {
        let upcoming = store.upcoming()
        if let next = upcoming.first {
            Button { nav.openDoc = next } label: {
                NextDeadlineCard(doc: next, pdfURL: store.pdfURL(for: next))
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20).padding(.top, 18)
            if upcoming.count > 1 {
                Button { nav.tab = .deadlines } label: {
                    Text(T("archive.allDeadlines", upcoming.count))
                        .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.tab)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20).padding(.top, 8)
            }
        } else {
            Text(T("archive.noDeadlines")).font(Typo.text(15)).foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .surfaceBox()
                .padding(.horizontal, 20).padding(.top, 18)
        }

        let complete = Folder.allCases.filter { store.completeness(of: $0).isComplete && !store.docs(in: $0).isEmpty }.count
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            SectionLabel(title: T("archive.folders"), detail: T("archive.complete", complete, Folder.allCases.count))
                .padding(.trailing, -20)
            Button {
                withAnimation(.easeOut(duration: 0.2)) { folderLayout = folderLayout == "list" ? "tiles" : "list" }
            } label: {
                Image(systemName: folderLayout == "list" ? "square.grid.2x2" : "list.bullet")
                    .font(.system(size: 15, weight: .semibold)).foregroundStyle(Palette.tab)
                    .frame(width: 44, height: 32)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(folderLayout == "list" ? T("archive.layout.tiles") : T("archive.layout.list"))
            .padding(.trailing, 8)
        }
        .padding(.top, 26)
        if folderLayout == "list" {
            VStack(spacing: 0) {
                ForEach(Array(Folder.allCases.enumerated()), id: \.element) { i, folder in
                    NavigationLink(value: folder) { FolderRow(folder: folder, divider: i > 0) }
                        .buttonStyle(.plain)
                }
            }
            .surfaceBox()
            .padding(.horizontal, 20).padding(.top, 12)
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Folder.allCases) { folder in
                        NavigationLink(value: folder) { FolderTile(folder: folder) }
                            .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.top, 12)
        }

        let recent = store.docs.sorted { $0.created > $1.created }.prefix(3)
        if !recent.isEmpty {
            SectionLabel(title: T("archive.recent")).padding(.top, 24)
            VStack(spacing: 0) {
                ForEach(Array(recent)) { doc in
                    Button { nav.openDoc = doc } label: { RecentRow(doc: doc) }.buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20).padding(.top, 6)
        }
    }
}

/// Hauptkarte der Akte: „Nächste Frist · noch 3 Tage“, das Datum groß und leicht, Titel und Art der Frist,
/// die Textstelle in der Klammer und rechts die erste Seite des Papiers.
struct NextDeadlineCard: View {
    let doc: Doc
    let pdfURL: URL

    var body: some View {
        let d = doc.deadline
        let days = d.map { daysUntil($0.date) } ?? 0
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("archive.heroNext", daysLeftText(days)))
                    .font(Typo.text(14, .semibold, .subheadline))
                    .foregroundStyle(days <= 7 ? Palette.warn : Palette.tab)
                Text(d?.date.dayMonthShort ?? "")
                    .font(Typo.hero(62))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.4)
                Text(doc.title + " · " + (d?.kind.label ?? ""))
                    .font(Typo.text(16, .semibold))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let q = d?.quote {
                    QuoteBracket(text: q, fill: Palette.card)
                        .padding(.top, 2)
                } else {
                    Text(T("certainty.manual")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                }
            }
            Spacer(minLength: 0)
            PageThumb(url: pdfURL, width: 74, height: 98)
                .padding(.top, 4)
        }
        .padding(.vertical, 18).padding(.leading, 20).padding(.trailing, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .heroCard()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Mappe als Kachel: zwei echte Seitenvorschauen (die neuesten Papiere), Name, Anzahl und die erste Lücke.
struct FolderTile: View {
    let folder: Folder
    @Environment(DocStore.self) private var store

    var body: some View {
        let docs = store.docs(in: folder).sorted { $0.created > $1.created }
        let gaps = store.completeness(of: folder).missing
        let first = docs.first
        let second = docs.dropFirst().first
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer(minLength: 0)
                ZStack {
                    PageThumb(url: second.map { store.pdfURL(for: $0) }, width: 44, height: 58, marked: false)
                        .rotationEffect(.degrees(4))
                        .offset(x: 8, y: -2)
                        .opacity(docs.count > 1 || docs.isEmpty ? 1 : 0)
                    PageThumb(url: first.map { store.pdfURL(for: $0) }, width: 44, height: 58, marked: !docs.isEmpty)
                        .rotationEffect(.degrees(-3))
                }
                .frame(width: 64, height: 66)
            }
            Spacer(minLength: 6)
            Text(folder.title).font(Typo.text(16, .semibold)).foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.8)
            if let gap = gaps.first {
                Text(T("folder.missing", gap.title)).font(Typo.text(13, .medium, .footnote)).foregroundStyle(Palette.warn)
                    .lineLimit(1).minimumScaleFactor(0.8)
            } else {
                Text(docs.isEmpty ? T("folder.empty") : T("me.papers", docs.count))
                    .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .lineLimit(1)
            }
        }
        .padding(14)
        .frame(width: 150, height: 150, alignment: .topLeading)
        .surfaceBox()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(folder.title + ", " + T("me.papers", docs.count))
    }
}

/// Mappe als Zeile im Aktenplan: Nummer, Name, Anzahl oder erste Lücke, Vollständig-Haken.
struct FolderRow: View {
    let folder: Folder
    let divider: Bool
    @Environment(DocStore.self) private var store

    var body: some View {
        let docs = store.docs(in: folder).sorted { $0.created > $1.created }
        let completeness = store.completeness(of: folder)
        HStack(spacing: 12) {
            PageThumb(url: docs.first.map { store.pdfURL(for: $0) }, width: 30, height: 40, marked: !docs.isEmpty)
            VStack(alignment: .leading, spacing: 2) {
                Text(folder.title).font(Typo.text(16, .semibold)).foregroundStyle(Palette.ink).lineLimit(1)
                if let gap = completeness.missing.first {
                    Text(T("folder.missing", gap.title)).font(Typo.text(13, .medium, .footnote)).foregroundStyle(Palette.warn)
                        .lineLimit(1)
                } else {
                    Text(docs.isEmpty ? T("folder.empty") : T("me.papers", docs.count))
                        .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub).lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            if completeness.isComplete && !docs.isEmpty {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(Palette.tab)
                    .accessibilityLabel(T("archive.layout.complete"))
            }
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.sub)
        }
        .padding(.horizontal, 16).padding(.vertical, 10)
        .contentShape(Rectangle())
        .overlay(alignment: .top) {
            if divider { Rectangle().fill(Palette.hair).frame(height: 1).padding(.horizontal, 16) }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Zuletzt abgelegt: kleine Seitenvorschau, Titel, Mappe und Datum.
struct RecentRow: View {
    let doc: Doc
    @Environment(DocStore.self) private var store

    var body: some View {
        HStack(spacing: 12) {
            PageThumb(url: store.pdfURL(for: doc), width: 36, height: 48, marked: false)
            VStack(alignment: .leading, spacing: 2) {
                Text(doc.title).font(Typo.text(16, .semibold)).foregroundStyle(Palette.ink).lineLimit(1)
                Text(doc.folder.title + " · " + doc.created.dayMonth)
                    .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub).lineLimit(1)
            }
            Spacer(minLength: 6)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.sub)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Treffer der Suche im erkannten Text (SOLL.md P4).
struct SearchResults: View {
    let query: String
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav

    var body: some View {
        let hits = store.search(query)
        VStack(alignment: .leading, spacing: 0) {
            SectionLabel(title: T("search.results", hits.count)).padding(.top, 20)
            if hits.isEmpty {
                Text(T("search.none")).font(Typo.text(15)).foregroundStyle(Palette.sub).padding(20)
            }
            ForEach(hits) { doc in
                Button { nav.openDoc = doc } label: {
                    HStack(alignment: .top, spacing: 12) {
                        PageThumb(url: store.pdfURL(for: doc), width: 36, height: 48, marked: false)
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(alignment: .firstTextBaseline) {
                                Text(doc.title).font(Typo.text(16, .semibold)).foregroundStyle(Palette.ink).lineLimit(1)
                                Spacer()
                                Text(doc.folder.title).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                            }
                            if let snippet = store.snippet(in: doc, for: query) {
                                QuoteBracket(text: snippet)
                                    .lineLimit(2)
                            }
                        }
                    }
                    .padding(.vertical, 10).padding(.horizontal, 20)
                    .contentShape(Rectangle())
                    .hairline()
                }
                .buttonStyle(.plain)
            }
        }
    }
}
