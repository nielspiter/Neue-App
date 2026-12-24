import SwiftUI
import SwiftData
import PhotoCore

/// Suche nach Platz 1 (Variante 2 „Fundstellen mit Randzeit“, Einigung Claude + Astra 15.12.): Suchfeld oben,
/// Überschrift „5 Stellen in 3 Gesprächen“, Treffer nach Gespräch gruppiert; links die Zeitspalte (Uhrzeit im Gespräch
/// + Sprecher), rechts der Satz mit markierter Fundstelle an der Akzentlinie. Die ganze Zeile springt an die Stelle.
struct SearchView: View {
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]
    @State private var query = ""
    @State private var path = NavigationPath()
    /// Namen aus den Abschriften mit der Zahl ihrer Gespräche, häufigste zuerst.
    @State private var people: [SearchSuggestions.Person] = []
    @Query(sort: \Folder.createdAt) private var folders: [Folder]
    @State private var recent: [String] = RecentSearches.load()
    @State private var now = Date.now
    @Environment(\.dynamicTypeSize) private var typeSize
    @FocusState private var fieldFocused: Bool

    private typealias P = AppRecipe.Palette

    var body: some View {
        content
            .onAppear {
                // Nur für automatische Bildschirmfotos (`-shotSearch <Begriff>`).
                if query.isEmpty, let term = UserDefaults.standard.string(forKey: "shotSearch") { query = term }
                refresh()
            }
            .onChange(of: conversations.count) { _, _ in refresh() }
            .onReceive(NotificationCenter.default.publisher(for: Removal.willDelete)) { _ in path = NavigationPath() }
            .onReceive(NotificationCenter.default.publisher(for: RecentSearches.didChange)) { _ in query = ""; refresh() }
    }

    private func refresh() {
        recent = RecentSearches.load()
        people = SearchSuggestions.people(in: conversations.map(\.segments))
    }

    private var content: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    Text(T("search.title")).paperTitle()
                        .padding(.top, 8)
                    searchField
                    if !recent.isEmpty && trimmed.count < 2 { recentBlock }
                    statusLine
                }
                .listRowSeparator(.hidden)
                .listRowBackground(P.paper)
                .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))

                if trimmed.count < 2 { suggestions }

                ForEach(groups, id: \.id) { group in
                    Section {
                        ForEach(group.hits) { hit in
                            HitRow(hit: hit, query: trimmed, speaker: speaker(for: hit)) { open(hit) }
                                .listRowSeparator(.hidden)
                                .listRowBackground(P.paper)
                                .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
                        }
                    } header: {
                        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
                        layout {
                            Text(group.title).font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline))
                                .foregroundStyle(P.ink).lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(group.day).font(.subheadline).foregroundStyle(P.muted)
                        }
                        .textCase(nil)
                        .padding(.top, 10)
                        .listRowInsets(EdgeInsets(top: 0, leading: AppRecipe.margin, bottom: 4, trailing: AppRecipe.margin))
                    }
                    .listSectionSeparator(.hidden)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(P.paper)
            .coversStatusBar()
            .keepsToday($now)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Folder.self) { folder in
                ConversationList(title: folder.name, items: conversations.filter { $0.folder?.id == folder.id })
            }
            .navigationDestination(for: Conversation.self) { TranscriptView(conversation: $0) }
            .navigationDestination(for: SearchTarget.self) { target in
                if let conversation = conversations.first(where: { $0.id == target.id }) {
                    TranscriptView(conversation: conversation, startAt: target.time)
                }
            }
        }
    }

    /// Einstieg ohne Tippen: wer vorkommt, welche Ordner es gibt und die letzten Gespräche.
    @ViewBuilder
    private var suggestions: some View {
        if !people.isEmpty {
            suggestionTitle(T("search.people"))
            ForEach(people.prefix(5), id: \.name) { person in
                suggestionRow(person.name, person.count) { query = person.name }
            }
        }
        let used = folders.filter { !$0.conversations.isEmpty }
        if !used.isEmpty {
            suggestionTitle(T("tab.folders"))
            ForEach(used.prefix(4)) { folder in
                suggestionRow(folder.name, folder.conversations.count) { path.append(folder) }
            }
        }
        if people.isEmpty, used.isEmpty, !conversations.isEmpty {
            suggestionTitle(T("home.title"))
            ForEach(conversations.prefix(5)) { conversation in
                suggestionRow(conversation.title, nil) { path.append(conversation) }
            }
        }
    }

    private func suggestionTitle(_ text: String) -> some View {
        Text(text)
            .font(AppRecipe.Typo.gantari(15, .semibold, relativeTo: .subheadline))
            .foregroundStyle(P.ink)
            .accessibilityAddTraits(.isHeader)
            .plainRow(top: 18, bottom: 2)
    }

    private func suggestionRow(_ title: String, _ count: Int?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
            layout {
                Text(title).font(.body).foregroundStyle(P.ink).lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let count {
                    Text(count == 1 ? T("folders.count.one") : T("folders.count", count)).font(.subheadline).foregroundStyle(P.muted)
                }
            }
            .frame(minHeight: 44)
            .overlay(alignment: .bottom) { Rectangle().fill(P.line).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .plainRow()
        .accessibilityIdentifier("search.suggestion")
    }

    private var trimmed: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var recentBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("search.recent")).font(.subheadline.weight(.semibold)).foregroundStyle(P.muted)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(recent, id: \.self) { term in
                        Button { query = term } label: {
                            Label(term, systemImage: "clock")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(P.ink)
                                .lineLimit(1)
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .background(P.card, in: Capsule())
                                .overlay(Capsule().stroke(P.line))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var statusLine: some View {
        if !hits.isEmpty {
            Text(hits.count == 1 ? T("search.places.one") : T("search.places", hits.count, groups.count))
                .font(AppRecipe.Typo.gantari(22, .semibold, relativeTo: .title2))
                .foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
        } else if trimmed.count >= 2 {
            Text(T("search.none")).font(.body).foregroundStyle(P.muted)
        } else {
            Text(T("search.hint")).font(.subheadline).foregroundStyle(P.muted)
        }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(P.muted)
            TextField(T("search.placeholder"), text: $query)
                .focused($fieldFocused)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .onSubmit { remember(trimmed) }
            if !query.isEmpty {
                Button { query = "" } label: { Image(systemName: "xmark.circle.fill") }
                    .buttonStyle(.plain)
                    .foregroundStyle(P.muted)
                    .accessibilityLabel(T("search.clear"))
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 48)
        .background(P.card, in: RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous)
            .stroke(fieldFocused ? P.ink : P.line, lineWidth: fieldFocused ? 1.5 : 1))
    }

    private var hits: [TranscriptSearch.Hit] {
        let sources = conversations.map { conversation in
            TranscriptSearch.Source(id: conversation.id, title: conversation.title, segments: conversation.segments)
        }
        return TranscriptSearch.run(query, in: sources)
    }

    /// Treffer je Gespräch, in der Reihenfolge der Suche.
    private var groups: [HitGroup] {
        var order: [UUID] = []
        var byID: [UUID: [TranscriptSearch.Hit]] = [:]
        for hit in hits {
            if byID[hit.conversationID] == nil { order.append(hit.conversationID) }
            byID[hit.conversationID, default: []].append(hit)
        }
        return order.map { id in
            let list = byID[id] ?? []
            return HitGroup(id: id, title: list.first?.title ?? "", day: day(for: id), hits: list)
        }
    }

    private func open(_ hit: TranscriptSearch.Hit) {
        remember(trimmed)
        fieldFocused = false
        path.append(SearchTarget(id: hit.conversationID, time: hit.time))
    }

    private func remember(_ term: String) {
        recent = RecentSearches.add(term, to: recent)
    }

    private func speaker(for hit: TranscriptSearch.Hit) -> String? {
        guard let conversation = conversations.first(where: { $0.id == hit.conversationID }) else { return nil }
        let segments = conversation.segments
        guard segments.indices.contains(hit.segmentIndex) else { return nil }
        return segments[hit.segmentIndex].speaker.map(Speaker.display)
    }

    /// „Heute“, „3. Feb.“ oder „3. Feb. 2025“.
    private func day(for id: UUID) -> String {
        guard let date = conversations.first(where: { $0.id == id })?.createdAt else { return "" }
        return DayText.short(date, now: now)
    }
}

struct HitGroup {
    let id: UUID
    let title: String
    let day: String
    let hits: [TranscriptSearch.Hit]
}

/// Die letzten fünf Suchbegriffe, nur auf diesem Gerät (UserDefaults).
enum RecentSearches {
    static let storageKey = "wortlaut.recentSearches"
    static let didChange = Notification.Name("wortlaut.recentSearches.didChange")
    static let limit = 5

    static func load(defaults: UserDefaults = .standard) -> [String] {
        Array((defaults.stringArray(forKey: storageKey) ?? []).prefix(limit))
    }

    /// Setzt den Begriff nach vorn (ohne Doppel, Groß-/Kleinschreibung egal), speichert und gibt die neue Liste zurück.
    static func add(_ term: String, to list: [String], defaults: UserDefaults = .standard) -> [String] {
        let clean = term.trimmingCharacters(in: .whitespacesAndNewlines)
        guard clean.count >= 2 else { return list }
        var result = list.filter { $0.compare(clean, options: [.caseInsensitive, .diacriticInsensitive]) != .orderedSame }
        result.insert(clean, at: 0)
        result = Array(result.prefix(limit))
        defaults.set(result, forKey: storageKey)
        return result
    }
}

struct SearchTarget: Hashable {
    let id: UUID
    let time: Double
}

/// Eine Fundstelle: links die Zeit im Gespräch, rechts Sprecher und Satz mit markierter Stelle.
/// Die ganze Zeile ist der Knopf und springt an die Stelle.
struct HitRow: View {
    let hit: TranscriptSearch.Hit
    let query: String
    let speaker: String?
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private typealias P = AppRecipe.Palette

    var body: some View {
        Button(action: action) {
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .top, spacing: 0))
            layout {
                // Dieselbe Schreibweise wie in der Abschrift („07:36“).
                Text(TranscriptView.columnTime(hit.time))
                    .font(.subheadline).monospacedDigit()
                    .foregroundStyle(P.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.top, 2)
                    .frame(width: typeSize.isAccessibilitySize ? nil : 58, alignment: .leading)
                VStack(alignment: .leading, spacing: 2) {
                    if let speaker, !speaker.isEmpty {
                        Text(speaker).font(.system(.footnote, weight: .semibold)).foregroundStyle(P.ink).lineLimit(1)
                    }
                    Text(highlighted)
                        .font(.body)
                        .foregroundStyle(P.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("search.play"))
    }

    /// Satz in Anführungszeichen der App-Sprache, Fundstelle in der Markertönung.
    private var highlighted: AttributedString {
        var text = AttributedString(AppLanguageChoice.quoted(hit.snippet))
        if !query.isEmpty, let range = text.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) {
            text[range].backgroundColor = P.marker
            text[range].font = .body.weight(.semibold)
        }
        return text
    }
}
