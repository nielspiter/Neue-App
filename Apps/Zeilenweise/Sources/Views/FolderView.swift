import SwiftUI
import SwiftData
import PhotoCore

/// Mappe (Platz 1, Entwurf 5-2): Personen-Reiter, Karteikarte mit „Namen & Daten“ und den Seiten zu dieser Person.
struct FolderView: View {
    @Query(sort: \SavedDocument.createdAt, order: .reverse) private var documents: [SavedDocument]
    let onScan: () -> Void
    @State private var person = ""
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
                        VStack(alignment: .leading, spacing: 0) {
                            IndexTabs(titles: people, selection: Binding(get: { selected }, set: { person = $0 }))
                            card(selected)
                        }
                        pages(of: selected)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, StyleMetrics.floatingClearance)
            }
            .deskBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: SavedDocument.self) { DocumentScreen(document: $0) }
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("folder.empty")).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            Button(action: onScan) { Label(T("home.empty.scan"), systemImage: "text.viewfinder").frame(maxWidth: .infinity) }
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
            document.reading?.people.first(where: { person in Genealogy.matches(person.name, key) })?.role
        }.first ?? ""
        return VStack(alignment: .leading, spacing: 10) {
            Text(name).font(Typo.bold(28, .title)).foregroundStyle(Ink.text)
            if !role.isEmpty { Text(role).font(Typo.small).foregroundStyle(Ink.muted) }
            HStack {
                RuleLabel(text: T("folder.facts"))
                if !events.isEmpty {
                    Button {
                        UIPasteboard.general.string = Genealogy.listText(name: name, events: events)
                        Haptics.success()
                        copied = true
                    } label: {
                        Label(copied ? T("action.copied") : T("folder.copyList"), systemImage: "doc.on.doc")
                            .font(Typo.bold(16)).foregroundStyle(Ink.accent).frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                }
            }
            Rectangle().fill(Ink.rule).frame(height: 1)
            if events.isEmpty {
                Text(T("folder.facts.none")).font(Typo.small).foregroundStyle(Ink.muted)
            } else {
                ForEach(events) { item in
                    EventRow(event: item.event, source: item.document.title)
                    Rectangle().fill(Ink.hair).frame(height: 1)
                }
                if events.contains(where: { $0.event.uncertain }) {
                    Text(T("folder.facts.unsure")).font(Typo.small).foregroundStyle(Ink.unsure)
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
                NavigationLink(value: document) {
                    HStack(spacing: 12) {
                        Text(document.title).font(Typo.body).foregroundStyle(Ink.text).lineLimit(2)
                        Spacer(minLength: 8)
                        if let lines = document.reading?.lines {
                            LegibilityRuler(lines: lines, height: 10, compact: true).frame(width: 96)
                        }
                    }
                    .frame(minHeight: 52)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Rectangle().fill(Ink.hair).frame(height: 1)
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
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    Text(T("tab.dictionary")).font(Typo.screenTitle).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
                    Spacer()
                    Text(T("dict.count", Glossary.all.count)).font(Typo.mono(14, .caption)).foregroundStyle(Ink.muted)
                }
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundStyle(Ink.muted)
                    TextField(T("dict.search"), text: $query)
                        .font(Typo.body)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }
                .frame(minHeight: 48)
                .overlay(alignment: .bottom) { Rectangle().fill(Ink.rule).frame(height: 1) }
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        if query.isEmpty {
                            let found = foundIn
                            if !found.isEmpty { foundCard(found) }
                            categories
                        }
                        ForEach(entries) { entry in
                            row(entry, pages: foundIn[entry.term] ?? [])
                            Rectangle().fill(Ink.hair).frame(height: 1)
                        }
                        if entries.isEmpty {
                            Text(T("dict.none")).font(Typo.body).foregroundStyle(Ink.muted).padding(.vertical, 20)
                        }
                        Color.clear.frame(height: StyleMetrics.floatingClearance)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .deskBackground()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var entries: [GlossaryEntry] {
        Glossary.search(query, category: query.isEmpty ? category : nil)
    }

    /// Begriff → Titel der Seiten in der Mappe, auf denen er vorkommt (nur auf diesem iPhone berechnet).
    private var foundIn: [String: [String]] {
        var out: [String: [String]] = [:]
        for document in documents {
            guard let reading = document.reading else { continue }
            let texts = reading.lines.map(\.modern) + reading.terms.map(\.term)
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
                        Text(term).font(Typo.medium(16)).foregroundStyle(Ink.accent)
                            .padding(.horizontal, 14).frame(minHeight: 40)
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
        HStack(spacing: 18) {
            ForEach(Glossary.categories, id: \.self) { cat in
                Button {
                    category = cat
                } label: {
                    Text(T("dict.cat.\(cat)"))
                        .font(cat == category ? Typo.bold(18) : Typo.sans(18))
                        .foregroundStyle(cat == category ? Ink.text : Ink.muted)
                        .frame(minHeight: 44)
                        .overlay(alignment: .bottom) { if cat == category { Rectangle().fill(Ink.accent).frame(height: 3) } }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(cat == category ? .isSelected : [])
            }
        }
    }

    private func row(_ entry: GlossaryEntry, pages: [String]) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(entry.term).font(Typo.bold(24, .title2)).foregroundStyle(Ink.text)
            let also = [entry.also, entry.latin.isEmpty ? "" : "lat. \(entry.latin)"].filter { !$0.isEmpty }.joined(separator: " · ")
            if !also.isEmpty { Text(T("dict.also", also)).font(Typo.monoSmall).foregroundStyle(Ink.muted) }
            Text(entry.meaningText()).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            if !entry.todayText().isEmpty {
                Text(T("dict.today", entry.todayText())).font(Typo.italic(17)).foregroundStyle(Ink.translation)
            }
            if !pages.isEmpty {
                Label(T("dict.foundIn", pages.joined(separator: " · ")), systemImage: "doc.text")
                    .font(Typo.small).foregroundStyle(Ink.accent)
            }
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}
