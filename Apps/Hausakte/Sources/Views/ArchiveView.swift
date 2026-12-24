import SwiftUI
import PhotoCore

/// „Akte“ (Start) im Stil „Klammer“: oben die Suche, darunter die eine Hauptkarte mit der nächsten Frist (großes
/// Datum und die Fundstelle im echten Papier), dann alle Mappen als Liste und zuletzt Abgelegtes.
struct ArchiveView: View {
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    /// Nur für Bildschirmfotos der CI: `-shotSearch <Wort>` und `-shotScreen mappe` (Mappe „Wohnen“ offen,
    /// mit `-shotFolder <Mappe>` eine andere).
    @State private var query = UserDefaults.standard.string(forKey: "shotSearch") ?? ""
    @State private var path: [Folder] = UserDefaults.standard.string(forKey: "shotScreen") == "mappe"
        ? [UserDefaults.standard.string(forKey: "shotFolder").flatMap(Folder.init(rawValue:)) ?? .home] : []
    @State private var confirmRebuild = false

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenHeader(meta: meta, title: T("tab.archive")) { if !store.docs.isEmpty { importMenu } }
                    if store.isUnreadable { unreadable }
                    if !store.docs.isEmpty { searchField }
                    if store.isUnreadable {
                        EmptyView()
                    } else if store.docs.isEmpty {
                        FirstPaperCard().padding(.horizontal, 20).padding(.top, 18)
                        folderList
                    } else if query.trimmingCharacters(in: .whitespaces).isEmpty {
                        overview
                    } else {
                        SearchResults(query: query)
                    }
                }
                .padding(.bottom, 24)
            }
            // Nur für Bildschirmfotos der CI: `-shotScreen mappen` zeigt das Ende der Seite.
            .defaultScrollAnchor(UserDefaults.standard.string(forKey: "shotScreen") == "mappen" ? .bottom : nil)
            .background(Palette.paper.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Folder.self) { FolderView(folder: $0) }
        }
    }

    private var meta: String {
        let household = store.index.household
        guard !store.docs.isEmpty else { return household.isEmpty ? "" : T("archive.meta.household", household) }
        return (household.isEmpty ? "" : T("archive.meta.household", household) + " · ") + T("archive.meta.count", store.docs.count)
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
        .background(Palette.card, in: Capsule())
        .overlay(Capsule().stroke(Palette.hair, lineWidth: 1))
        .padding(.horizontal, 20).padding(.top, 16)
    }

    /// Vorhandenes einlesen: Foto oder PDF, ohne neu zu scannen.
    private var importMenu: some View {
        Menu {
            Button { nav.request = .photos } label: { Label(T("import.photos"), systemImage: "photo") }
            Button { nav.request = .files } label: { Label(T("import.files"), systemImage: "folder") }
        } label: {
            Label(T("import.title"), systemImage: "square.and.arrow.down")
                .font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.quiet)
                .lineLimit(1)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .accessibilityIdentifier("importButton")
    }

    /// Das Verzeichnis lässt sich nicht lesen: ehrlich sagen, nichts überschreiben, zwei Wege anbieten.
    private var unreadable: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("store.unreadable.title")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
            Text(T("store.unreadable.body")).font(Typo.text(15)).foregroundStyle(Palette.quiet)
            Button(T("store.retry")) { store.load() }.buttonStyle(.slab)
            Button(T("store.rebuild")) { confirmRebuild = true }.buttonStyle(.slabOutline)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceBox()
        .padding(.horizontal, 20).padding(.top, 16)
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

    /// Alle Mappen als Liste, mit Stand.
    @ViewBuilder private var folderList: some View {
        let complete = Folder.allCases.filter { store.completeness(of: $0).isComplete && !store.docs(in: $0).isEmpty }.count
        SectionLabel(title: T("archive.folders"),
                     detail: store.docs.isEmpty ? nil : T("archive.complete", complete, Folder.allCases.count))
            .padding(.top, 26)
        VStack(spacing: 0) {
            ForEach(Array(Folder.allCases.enumerated()), id: \.element) { i, folder in
                NavigationLink(value: folder) { FolderRow(folder: folder, divider: i > 0) }
                    .buttonStyle(.plain)
            }
        }
        .surfaceBox()
        .padding(.horizontal, 20).padding(.top, 12)
    }

    /// Vorbei und nicht abgehakt: eine Zeile, die zu „Fristen“ führt.
    private func overdueRow(_ count: Int) -> some View {
        Button { nav.tab = .deadlines } label: {
            HStack(spacing: 10) {
                Text(T("archive.overdue", count)).font(Typo.text(16, .semibold)).foregroundStyle(Palette.warn)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.sub)
            }
            .padding(.horizontal, 16).frame(minHeight: 48)
            .contentShape(Rectangle())
            .surfaceBox(16)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 20).padding(.top, 18)
    }

    @ViewBuilder private var overview: some View {
        let upcoming = store.upcoming(from: nav.today)
        let overdue = store.overdue(from: nav.today)
        if !overdue.isEmpty { overdueRow(overdue.count) }
        if let next = upcoming.first {
            Button { nav.openDoc = next } label: {
                NextDeadlineCard(doc: next, pdfURL: store.pdfURL(for: next), today: nav.today)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20).padding(.top, 18)
            if upcoming.count > 1 {
                Button { nav.tab = .deadlines } label: {
                    Text(T("archive.allDeadlines", upcoming.count))
                        .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.quiet)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .trailing)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
            }
        } else {
            Text(overdue.isEmpty && store.doneDeadlines.isEmpty ? T("archive.noDeadlines") : T("deadlines.noneUpcoming")).font(Typo.text(15)).foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .surfaceBox()
                .padding(.horizontal, 20).padding(.top, 18)
        }

        folderList

        let recent = store.docs.sorted { $0.created > $1.created }.prefix(3)
        if !recent.isEmpty {
            SectionLabel(title: T("archive.recent")).padding(.top, 24)
            VStack(spacing: 0) {
                ForEach(Array(recent)) { doc in
                    Button { nav.openDoc = doc } label: { RecentRow(doc: doc) }.buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 4)
            .surfaceBox()
            .padding(.horizontal, 20).padding(.top, 12)
        }
    }
}

/// Leere Akte: ein Platz für das erste Papier und die beiden Wege dorthin.
struct FirstPaperCard: View {
    @Environment(AppNav.self) private var nav

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("archive.empty.title")).font(Typo.fitting(T("archive.empty.title"), 22, .semibold, .title2, inset: 80)).foregroundStyle(Palette.ink)
            Text(T("archive.empty.body")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                .padding(.top, 8)
            Button(T("archive.empty.scan")) { nav.request = .scan }
                .buttonStyle(.slab)
                .padding(.top, 20)
            Menu {
                Button { nav.request = .photos } label: { Label(T("import.photos"), systemImage: "photo") }
                Button { nav.request = .files } label: { Label(T("import.files"), systemImage: "folder") }
            } label: {
                Text(T("archive.empty.import")).font(Typo.text(16, .medium)).foregroundStyle(Palette.quiet)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .contentShape(Rectangle())
            }
            .padding(.top, 4)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 20).padding(.top, 22).padding(.bottom, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceBox()
    }
}

/// Hauptkarte der Akte: „Nächste Frist · noch 3 Tage“, das Datum groß, Titel und Art der Frist und darunter der
/// echte Ausschnitt des Papiers mit der Fundstelle in der Klammer.
struct NextDeadlineCard: View {
    let doc: Doc
    let pdfURL: URL
    let today: Date

    var body: some View {
        let d = doc.deadline
        let days = d.map { daysUntil($0.date, from: today) } ?? 0
        VStack(alignment: .leading, spacing: 6) {
            Text(T("archive.heroNext", daysLeftText(days)))
                .font(Typo.text(14, .semibold, .subheadline))
                .foregroundStyle(days <= 7 ? Palette.warn : Palette.quiet)
            Text(d?.date.dayMonthShort ?? "")
                .font(Typo.hero(56))
                .foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.4)
            Text(doc.title + " · " + (d?.kind.label ?? ""))
                .font(Typo.fitting(doc.title, 16, inset: 76))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let d { DeadlineProof(deadline: d, pdfURL: pdfURL).padding(.top, 8) }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceBox()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Beleg einer Frist: Ausschnitt aus dem Papier, sonst ehrlich „von Ihnen eingetragen“.
struct DeadlineProof: View {
    let deadline: Deadline
    let pdfURL: URL

    var body: some View {
        if let q = deadline.quote {
            QuoteSnippet(url: pdfURL, quote: q, page: deadline.page ?? 1)
        } else {
            Text(T("certainty.manual")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
        }
    }
}

/// Mappe als Zeile: Kopf des neuesten Papiers, Name, Anzahl und was noch fehlt. Nichts wird abgeschnitten.
struct FolderRow: View {
    let folder: Folder
    let divider: Bool
    @Environment(DocStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let docs = store.docs(in: folder)
        let completeness = store.completeness(of: folder)
        // In der ganz leeren Akte keine Mahnungen und keine leeren Rahmen: Es fehlt ja noch alles.
        let isFresh = store.docs.isEmpty
        HStack(spacing: 14) {
            if !isFresh, !typeSize.isAccessibilitySize { PageThumb(url: docs.first.map { store.pdfURL(for: $0) }) }
            VStack(alignment: .leading, spacing: 3) {
                Text(folder.title).font(Typo.fitting(folder.title, 17, inset: typeSize.isAccessibilitySize ? 136 : 210)).foregroundStyle(Palette.ink)
                Text(docs.isEmpty ? T("folder.empty") : T("me.papers", docs.count))
                    .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                if !completeness.missing.isEmpty, !isFresh {
                    Text(T("folder.gaps", completeness.missing.count))
                        .font(Typo.text(13, .medium, .footnote)).foregroundStyle(Palette.missing)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if completeness.isComplete && !docs.isEmpty {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(Palette.ok)
                    .accessibilityLabel(T("folder.complete"))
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
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 12) {
            if !typeSize.isAccessibilitySize { PageThumb(url: store.pdfURL(for: doc)) }
            VStack(alignment: .leading, spacing: 2) {
                Text(doc.title).font(Typo.fitting(doc.title, 16, inset: typeSize.isAccessibilitySize ? 100 : 176)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(doc.folder.title + " · " + doc.created.dayMonth)
                    .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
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
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let hits = store.search(query)
        VStack(alignment: .leading, spacing: 0) {
            SectionLabel(title: T("search.results", hits.count)).padding(.top, 20)
            if hits.isEmpty {
                Text(T("search.none")).font(Typo.text(15)).foregroundStyle(Palette.sub).padding(20)
            }
            VStack(spacing: 0) {
                ForEach(Array(hits.enumerated()), id: \.element.id) { i, doc in
                    Button { nav.openDoc = doc } label: {
                        HStack(alignment: .top, spacing: 12) {
                            if !typeSize.isAccessibilitySize { PageThumb(url: store.pdfURL(for: doc)) }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(doc.title).font(Typo.fitting(doc.title, 16, inset: typeSize.isAccessibilitySize ? 72 : 148))
                                    .foregroundStyle(Palette.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                                Text(doc.folder.title).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
                                if let snippet = store.snippet(in: doc, for: query) {
                                    QuoteBracket(text: snippet)
                                        .lineLimit(2)
                                }
                            }
                            .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 10).padding(.horizontal, 16)
                        .contentShape(Rectangle())
                        .overlay(alignment: .top) {
                            if i > 0 { Rectangle().fill(Palette.hair).frame(height: 1).padding(.horizontal, 16) }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .surfaceBox()
            .opacity(hits.isEmpty ? 0 : 1)
            .padding(.horizontal, 20).padding(.top, 12)
        }
    }
}
