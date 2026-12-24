import SwiftUI
import SwiftData
import PhotoCore

/// Mappe : Personen-Reiter, Karteikarte mit „Namen & Daten“ und den Seiten zu dieser Person.
struct FolderView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \SavedDocument.createdAt, order: .reverse) private var documents: [SavedDocument]
    let onScan: () -> Void
    @State private var person = ""
    @State private var opened: SavedDocument?
    @State private var copied = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(T("tab.folder")).font(Typo.screenTitle).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
                    let people = Folder.people(documents)
                    if people.isEmpty {
                        empty
                    } else {
                        let selected = people.contains(person) ? person : people[0]
                        VStack(alignment: .leading, spacing: 14) {
                            IndexTabs(titles: people, selection: Binding(get: { selected }, set: { person = $0 }))
                            card(selected)
                        }
                        pages(of: selected)
                    }
                }
                .padding(.horizontal, StyleMetrics.margin)
                .padding(.top, 10)
                .padding(.bottom, StyleMetrics.endPadding)
            }
            .deskBackground()
            .keepsClockClear()
            .toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(item: $opened) { DocumentScreen(document: $0) }
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("folder.empty")).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            Button(action: onScan) { Text(T("home.empty.scan")).frame(maxWidth: .infinity) }
                .buttonStyle(BlockButtonStyle(filled: true))
        }
    }

    private func card(_ name: String) -> some View {
        let own = Folder.documents(of: name, in: documents)
        // Nur Seiten, die der Nutzer dieser Person selbst zugeordnet hat: gleiche Namen auf anderen Seiten werden nie
        // automatisch zu einer Person verschmolzen (Astra, abstimmung.md).
        let events = Genealogy.events(of: name, in: own)
        let key = name.lowercased()
        let role = own.compactMap { document in
            document.page?.people.first(where: { person in Genealogy.matches(person.name, key) })?.role
        }.first ?? ""
        return VStack(alignment: .leading, spacing: 10) {
            Text(name).font(Typo.bold(26, .title1)).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            if !role.isEmpty { Text(role).font(Typo.small).foregroundStyle(Ink.muted) }
            let head = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout())
            head {
                RuleLabel(text: T("folder.facts"))
                if !events.isEmpty {
                    Button {
                        UIPasteboard.general.string = Genealogy.listText(name: name, events: events)
                        Haptics.success()
                        copied = true
                        Task { try? await Task.sleep(for: .seconds(2)); copied = false }
                    } label: {
                        Label(copied ? T("action.copied") : T("folder.copyList"), systemImage: "doc.on.doc")
                            .font(Typo.bold(16)).foregroundStyle(Ink.accentText).frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                }
            }
            if events.isEmpty {
                Text(T("folder.facts.none")).font(Typo.small).foregroundStyle(Ink.muted)
            } else {
                ForEach(events) { item in
                    EventRow(event: item.event, source: item.document.title)
                }
                if events.contains(where: { $0.event.uncertain }) {
                    Text(T("folder.facts.unsure")).font(Typo.small).foregroundStyle(Ink.unsureText)
                }
            }
        }
        .padding(16)
        .sheetBox()
    }

    private func pages(of name: String) -> some View {
        let own = Folder.documents(of: name, in: documents)
        return VStack(alignment: .leading, spacing: 0) {
            RuleLabel(text: T("folder.pages", own.count)).padding(.bottom, 4)
            ForEach(own) { document in
                Button { opened = document } label: { DocumentRow(document: document) }.buttonStyle(.plain)
            }
        }
        .padding(.top, 6)
    }
}

/// Wörterbuch (Platz 1, Entwurf 6-2, mit Astras Korrektur): statt Daumenindex A–Z oben die Fundstellen aus Ihrer Mappe,
/// darunter Suche, Bereiche und die Liste (offline). Je Begriff steht, auf welchen Seiten er vorkommt.
struct DictionaryView: View {
    @Query private var documents: [SavedDocument]
    @State private var query = ""
    @State private var category = "job"

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    head
                    searchField.padding(.vertical, 12)
                    let found = foundIn
                    if query.isEmpty {
                        if !found.isEmpty { foundCard(found) }
                        categories.padding(.vertical, 8)
                    }
                    ForEach(entries) { entry in
                        row(entry, pages: found[entry.term] ?? [])
                        Rectangle().fill(Ink.rule).frame(height: 0.5)
                    }
                    if entries.isEmpty {
                        Text(T("dict.none")).font(Typo.body).foregroundStyle(Ink.muted).padding(.vertical, 20)
                    }
                }
                .padding(.horizontal, StyleMetrics.margin)
                .padding(.top, 10)
                .padding(.bottom, StyleMetrics.endPadding)
            }
            .scrollDismissesKeyboard(.interactively)
            .deskBackground()
            .keepsClockClear()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// Titel und Anzahl nebeneinander; passt das nicht (große Schrift), untereinander.
    private var head: some View {
        let title = Text(T("tab.dictionary")).font(Typo.screenTitle).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
        let count = Text(T("dict.count", Glossary.all.count)).font(Typo.small).foregroundStyle(Ink.muted)
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) { title.fixedSize(); Spacer(minLength: 0); count.fixedSize() }
            VStack(alignment: .leading, spacing: 4) { title; count }
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(Ink.muted).accessibilityHidden(true)
            TextField(T("dict.search"), text: $query)
                .font(Typo.body)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(Ink.muted).frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("dict.clear"))
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, query.isEmpty ? 16 : 2)
        .frame(minHeight: 48)
        .background(Ink.hair, in: Capsule())
    }

    private var entries: [GlossaryEntry] {
        Glossary.search(query, category: query.isEmpty ? category : nil)
    }

    /// Begriff → Titel der Seiten in der Mappe, auf denen er vorkommt (nur auf diesem iPhone berechnet).
    private var foundIn: [String: [String]] {
        var out: [String: [String]] = [:]
        for document in documents {
            guard let page = document.page else { continue }
            let texts = page.reading.lines.map { page.modern($0) } + page.reading.terms.map(\.term)
            for term in Glossary.used(in: texts) where !(out[term] ?? []).contains(document.title) {
                out[term, default: []].append(document.title)
            }
        }
        return out
    }

    /// „In Ihren Seiten gefunden“: Begriffe aus der eigenen Mappe als Pillen; ein Tipp sucht den Begriff.
    private func foundCard(_ found: [String: [String]]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            RuleLabel(text: T("dict.found.title"), trailing: "\(found.count)")
            FlowTabs(spacing: 8) {
                ForEach(found.keys.sorted(), id: \.self) { term in
                    Button { query = term } label: {
                        Text(term).font(Typo.medium(16)).foregroundStyle(Ink.accentText)
                            .padding(.horizontal, 14).frame(minHeight: 44)
                            .background(Ink.tint, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .sheetBox()
        .padding(.vertical, 8)
    }

    private var categories: some View {
        FlowTabs(spacing: 8) {
            ForEach(Glossary.categories, id: \.self) { cat in
                Button { category = cat } label: { PillLabel(title: T("dict.cat.\(cat)"), selected: cat == category) }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(cat == category ? .isSelected : [])
            }
        }
    }

    private func row(_ entry: GlossaryEntry, pages: [String]) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(entry.term).font(Typo.bold(20, .title3)).foregroundStyle(Ink.text)
            let also = [entry.also, entry.latin.isEmpty ? "" : "lat. \(entry.latin)"].filter { !$0.isEmpty }.joined(separator: " · ")
            if !also.isEmpty { Text(T("dict.also", also)).font(Typo.small).foregroundStyle(Ink.muted) }
            Text(entry.meaningText()).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            if !entry.todayText().isEmpty {
                Text(T("dict.today", entry.todayText())).font(Typo.body).foregroundStyle(Ink.muted)
            }
            if !pages.isEmpty {
                Label(T("dict.foundIn", pages.joined(separator: " · ")), systemImage: "doc.text")
                    .font(Typo.small).foregroundStyle(Ink.accentText)
            }
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}
