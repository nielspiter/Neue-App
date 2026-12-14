import SwiftUI
import PhotoCore

/// „Akte“ (Start): oben die Fristenleiste mit den nächsten drei Fristen (SOLL.md V1), darunter der Aktenplan –
/// nummerierte Mappen mit Stand und Lücke in einer Zeile und Stückzahl (Bewertung Claude + Zweitbewerter, „Aktenplan“).
/// Austauschbar: Die Fristenleiste (`DeadlineStrip`) und die Mappen-Zeile (`FolderPlanRow`) sind eigene Bausteine.
struct ArchiveView: View {
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @State private var query = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenHeader(meta: meta, title: T("tab.archive"))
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
            GlyphView(glyph: .search, size: 18).foregroundStyle(Palette.ink)
            TextField(T("search.placeholder", store.docs.count), text: $query)
                .font(Typo.text(16, .semibold))
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button { query = "" } label: { Image(systemName: "xmark").font(.footnote.weight(.bold)) }
                    .buttonStyle(.plain).foregroundStyle(Palette.sub)
                    .accessibilityLabel(T("common.clear"))
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
        .ruled()
        .padding(.horizontal, 20).padding(.top, 12)
    }

    @ViewBuilder private var overview: some View {
        let upcoming = store.upcoming()
        Button { nav.tab = .deadlines } label: {
            SectionLabel(title: T("archive.next"), detail: upcoming.isEmpty ? nil : T("archive.allDeadlines", upcoming.count))
        }
        .buttonStyle(.plain)
        .padding(.top, 18)
        DeadlineStrip(docs: Array(upcoming.prefix(3)), later: upcoming.dropFirst(3).first)
            .padding(.horizontal, 20).padding(.top, 8)

        let complete = Folder.allCases.filter { store.completeness(of: $0).isComplete && !store.docs(in: $0).isEmpty }.count
        SectionLabel(title: T("archive.plan"), detail: T("archive.complete", complete, Folder.allCases.count))
            .padding(.top, 22)
        VStack(spacing: 0) {
            HStack {
                Text(T("archive.col.no")).frame(width: 34, alignment: .leading)
                Text(T("archive.col.folder"))
                Spacer()
                Text(T("archive.col.count"))
            }
            .font(Typo.mono(11.5)).foregroundStyle(Palette.sub)
            .padding(.vertical, 6)
            .overlay(alignment: .bottom) { Rectangle().fill(Palette.ink).frame(height: Palette.rule) }
            ForEach(Folder.allCases) { folder in
                NavigationLink(value: folder) { FolderPlanRow(folder: folder) }
                    .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20).padding(.top, 6)

        let recent = store.docs.sorted { $0.created > $1.created }.prefix(2)
        if !recent.isEmpty {
            SectionLabel(title: T("archive.recent")).padding(.top, 20)
            VStack(spacing: 0) {
                ForEach(Array(recent)) { doc in
                    Button { nav.openDoc = doc } label: { RecentRow(doc: doc) }.buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20).padding(.top, 4)
        }
    }
}

/// Eine Zeile im Aktenplan: Nummer, Mappe, Stand (nächste Frist) und Lücke („! Übergabeprotokoll fehlt“), Stückzahl.
struct FolderPlanRow: View {
    let folder: Folder
    @Environment(DocStore.self) private var store

    var body: some View {
        let docs = store.docs(in: folder)
        let gaps = store.completeness(of: folder).missing
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(folder.number).font(Typo.mono(14)).foregroundStyle(Palette.sub).frame(width: 34, alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                Text(folder.title).font(Typo.text(18, .bold)).foregroundStyle(Palette.ink)
                status(docs: docs, gaps: gaps).font(Typo.text(15, .regular, .subheadline))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            Text("\(docs.count)").font(Typo.mono(16, .body)).foregroundStyle(Palette.ink)
            Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(Palette.sub).padding(.leading, 8)
        }
        .padding(.vertical, 11)
        .contentShape(Rectangle())
        .hairline()
        .accessibilityElement(children: .combine)
    }

    private func status(docs: [Doc], gaps: [DocKind]) -> Text {
        var parts: [Text] = []
        if let next = docs.filter({ ($0.deadline?.date ?? .distantPast) >= Calendar.current.startOfDay(for: .now) })
            .min(by: { $0.deadline!.date < $1.deadline!.date }), let d = next.deadline {
            parts.append(Text(next.title + " · " + d.kind.label + " " + d.date.numeric).foregroundColor(Palette.sub))
        }
        if let gap = gaps.first {
            let more = gaps.count > 1 ? " " + T("archive.more", gaps.count - 1) : ""
            parts.append(Text("! " + T("folder.missing", gap.title) + more).foregroundColor(Palette.warn).bold())
        }
        if parts.isEmpty {
            parts.append(Text(docs.isEmpty ? T("folder.empty") : T("folder.complete")).foregroundColor(Palette.sub))
        }
        return parts.dropFirst().reduce(parts[0]) { $0 + Text(" · ").foregroundColor(Palette.sub) + $1 }
    }
}

struct RecentRow: View {
    let doc: Doc

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(doc.created.dayMonth).font(Typo.mono(12)).foregroundStyle(Palette.sub).frame(width: 46, alignment: .leading)
            Text(doc.title).font(Typo.text(16)).foregroundStyle(Palette.ink).lineLimit(1)
            Spacer(minLength: 6)
            Text(doc.folder.title).font(Typo.text(12, .bold, .caption)).foregroundStyle(Palette.ink)
                .padding(.leading, 6)
                .overlay(alignment: .leading) { Rectangle().fill(Palette.tab).frame(width: 4).offset(x: -4) }
        }
        .padding(.vertical, 9)
        .hairline()
    }
}

/// Fristenleiste (SOLL.md V1): Monatsachse über die nächsten zehn Monate, je Frist ein Strich mit Raute auf der Achse,
/// die nächste in Fristrot. Bei sehr großer Schrift eine einfache Liste.
struct DeadlineStrip: View {
    let docs: [Doc]
    var later: Doc?
    var now: Date = .now
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(AppNav.self) private var nav

    private let months = 10
    private let rowHeight: CGFloat = 44

    var body: some View {
        if docs.isEmpty {
            Text(T("archive.noDeadlines")).font(Typo.text(15)).foregroundStyle(Palette.sub)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12).ruled(Palette.hair, dashed: true)
        } else if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(docs) { doc in
                    Button { nav.openDoc = doc } label: { label(doc, hot: doc.id == docs.first?.id) }.buttonStyle(.plain)
                }
            }
        } else {
            timeline
        }
    }

    private var start: Date {
        Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: now)) ?? now
    }

    private var end: Date { Calendar.current.date(byAdding: .month, value: months, to: start) ?? now }

    private func fraction(_ date: Date) -> CGFloat {
        let total = end.timeIntervalSince(start)
        guard total > 0 else { return 0 }
        return CGFloat(min(max(date.timeIntervalSince(start) / total, 0), 1))
    }

    private var timeline: some View {
        let inRange = docs.filter { ($0.deadline?.date ?? .distantFuture) < end }
        let beyond = docs.filter { ($0.deadline?.date ?? .distantFuture) >= end } + (later.map { [$0] } ?? [])
        let axisY = rowHeight * CGFloat(max(inRange.count, 1)) + 4
        return VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                let w = geo.size.width
                ZStack(alignment: .topLeading) {
                    Rectangle().fill(Palette.ink).frame(width: w, height: Palette.rule).offset(y: axisY)
                    ForEach(0..<months, id: \.self) { i in
                        let m = Calendar.current.date(byAdding: .month, value: i, to: start) ?? start
                        Text(m.monthShort).font(Typo.mono(10.5)).foregroundStyle(Palette.sub)
                            .padding(.leading, 3).padding(.top, 8)
                            .overlay(alignment: .leading) { Rectangle().fill(Palette.ink).frame(width: 1) }
                            .offset(x: w * CGFloat(i) / CGFloat(months), y: axisY)
                    }
                    ForEach(Array(inRange.enumerated()), id: \.element.id) { i, doc in
                        let x = w * fraction(doc.deadline?.date ?? now)
                        let top = rowHeight * CGFloat(i)
                        let hot = i == 0
                        let color = hot ? Palette.warn : Palette.ink
                        Rectangle().fill(color).frame(width: 2, height: axisY - top).offset(x: x - 1, y: top)
                        Rectangle().fill(color).frame(width: 10, height: 10).rotationEffect(.degrees(45))
                            .offset(x: x - 5, y: axisY - 4)
                        Button { nav.openDoc = doc } label: {
                            label(doc, hot: hot).frame(width: max(w * 0.62, 150), alignment: x > w * 0.55 ? .trailing : .leading)
                        }
                        .buttonStyle(.plain)
                        .offset(x: x > w * 0.55 ? x - max(w * 0.62, 150) - 8 : x + 8, y: top)
                    }
                }
            }
            .frame(height: axisY + 28)
            if let far = beyond.first, let d = far.deadline {
                Text(d.date.yearString + " › " + far.title).font(Typo.text(12.5, .regular, .caption)).foregroundStyle(Palette.sub)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }

    private func label(_ doc: Doc, hot: Bool) -> some View {
        VStack(alignment: x(for: doc), spacing: 1) {
            Text(doc.title).font(Typo.text(15, .bold)).foregroundStyle(hot ? Palette.warn : Palette.ink).lineLimit(1)
            if let d = doc.deadline {
                Text(d.kind.label + " " + d.date.numeric).font(Typo.text(13.5)).foregroundStyle(Palette.ink).lineLimit(1)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func x(for doc: Doc) -> HorizontalAlignment {
        typeSize.isAccessibilitySize ? .leading : (fraction(doc.deadline?.date ?? now) > 0.55 ? .trailing : .leading)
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
            SectionLabel(title: T("search.results", hits.count)).padding(.top, 18)
            if hits.isEmpty {
                Text(T("search.none")).font(Typo.text(15)).foregroundStyle(Palette.sub).padding(20)
            }
            ForEach(hits) { doc in
                Button { nav.openDoc = doc } label: {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(doc.reference).font(Typo.mono(12)).foregroundStyle(Palette.sub)
                            Text(doc.title).font(Typo.text(17, .bold)).foregroundStyle(Palette.ink)
                            Spacer()
                            Text(doc.folder.title).font(Typo.text(12, .bold, .caption)).foregroundStyle(Palette.sub)
                        }
                        if let snippet = store.snippet(in: doc, for: query) {
                            Text("„" + snippet + "“").font(Typo.mono(12)).foregroundStyle(Palette.ink).lineLimit(2)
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
