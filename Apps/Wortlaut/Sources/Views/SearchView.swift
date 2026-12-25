import SwiftUI
import SwiftData
import PhotoCore

/// Suche: Suchfeld, „3 Stellen in 2 Gesprächen“, dann je Gespräch sein Streifen, in dem nur die Fundstellen voll gefärbt sind, und die Sätze dazu.
/// Ein Tipp auf die Fundstelle oder den Satz springt dorthin.
struct SearchView: View {
    @Binding var path: NavigationPath
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]
    @State private var query = ""
    /// Namen aus den Abschriften mit der Zahl ihrer Gespräche, häufigste zuerst.
    @State private var people: [SearchSuggestions.Person] = []
    @Query(sort: \Folder.createdAt) private var folders: [Folder]
    @State private var recent: [String] = RecentSearches.load()
    @State private var now = AppClock.now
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
            .onReceive(NotificationCenter.default.publisher(for: RecentSearches.didChange)) { _ in query = ""; refresh() }
    }

    private func refresh() {
        recent = RecentSearches.load()
        people = SearchSuggestions.people(in: conversations.map(\.segments))
    }

    private var content: some View {
        // Einmal suchen, nicht für jede Zeile neu.
        let groups = self.groups
        return List {
            Text(T("search.title")).paperTitle().plainRow(top: 12, bottom: 12)
            searchField.plainRow()
            if !recent.isEmpty && trimmed.count < 2 { recentBlock.plainRow(top: 14) }
            statusLine(groups).plainRow(top: 14)
            if trimmed.count < 2 { suggestions }
            ForEach(groups, id: \.id) { group in
                groupHeader(group).plainRow(top: 26)
                HitBand(group: group) { open($0) }.plainRow(top: 10, bottom: 8)
                ForEach(group.hits) { hit in
                    HitRow(hit: hit, query: trimmed, speaker: hit.speaker(in: group.segments), voice: group.voice(of: hit)) { open(hit) }
                        .plainRow()
                }
            }
        }
        .listStyle(.plain)
        .environment(\.defaultMinListRowHeight, 1)
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(P.paper)
        .coversStatusBar()
        .keepsToday($now)
    }

    private func groupHeader(_ group: HitGroup) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
        return layout {
            Text(group.title).font(AppRecipe.Typo.gantari(19, .semibold, relativeTo: .headline))
                .foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
                .keepsWordsWhole()
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(group.day).font(.subheadline).foregroundStyle(P.muted).quietText()
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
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
                            Text(term)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(P.ink)
                                .lineLimit(1)
                                .padding(.horizontal, 14).frame(minHeight: 44)
                                .background(P.card, in: Capsule())
                                .overlay(Capsule().stroke(P.line))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func statusLine(_ groups: [HitGroup]) -> some View {
        let count = groups.reduce(0) { $0 + $1.hits.count }
        let text = count > 0 ? (count == 1 ? T("search.places.one") : groups.count == 1 ? T("search.places.oneTalk", count) : T("search.places", count, groups.count))
            : trimmed.count >= 2 ? T("search.none") : T("search.hint")
        return Text(text).font(.subheadline).foregroundStyle(P.muted)
            .fixedSize(horizontal: false, vertical: true)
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
                Button { query = "" } label: { Image(systemName: "xmark.circle.fill").font(.title3).iconSize().frame(width: 44, height: 44).contentShape(Rectangle()) }
                    .buttonStyle(.plain)
                    .foregroundStyle(P.muted)
                    .accessibilityLabel(T("search.clear"))
            }
        }
        .padding(.leading, 16).padding(.trailing, query.isEmpty ? 16 : 4)
        .frame(minHeight: 48)
        .background(P.field, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay { if fieldFocused { RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(P.ink, lineWidth: 1.5) } }
    }

    /// Treffer je Gespräch, neueste Gespräche zuerst.
    private var groups: [HitGroup] {
        guard trimmed.count >= 2 else { return [] }
        let sources = conversations.map { TranscriptSearch.Source(id: $0.id, title: $0.title, segments: $0.segments) }
        let hits = Dictionary(grouping: TranscriptSearch.run(query, in: sources), by: \.conversationID)
        return conversations.enumerated().compactMap { index, conversation in
            guard let list = hits[conversation.id] else { return nil }
            return HitGroup(id: conversation.id, title: conversation.title, day: day(conversation.createdAt),
                            band: BandCache.band(for: conversation), segments: sources[index].segments, hits: list)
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

    /// „Heute“, „Gestern“, „Montag“, „3. Feb.“ oder „3. Feb. 2025“.
    private func day(_ date: Date) -> String {
        let text = DayText.inline(date, now: now)
        return text.prefix(1).uppercased(with: AppLanguageChoice.locale) + text.dropFirst()
    }
}

struct HitGroup {
    let id: UUID
    let title: String
    let day: String
    let band: Band
    let segments: [Segment]
    let hits: [TranscriptSearch.Hit]

    func voice(of hit: TranscriptSearch.Hit) -> Band.Voice {
        guard segments.indices.contains(hit.segmentIndex) else { return .unknown }
        // Dieselbe Farbe wie im Streifen darüber.
        return Band.voice(of: segments[hit.segmentIndex], in: Band.voices(in: segments))
    }
}

private extension TranscriptSearch.Hit {
    func speaker(in segments: [Segment]) -> String? {
        segments.indices.contains(segmentIndex) ? segments[segmentIndex].speaker.map(Speaker.display) : nil
    }
}

/// Der Streifen eines Gesprächs mit hervorgehobenen Fundstellen; ein Tipp darauf springt hin.
struct HitBand: View {
    let group: HitGroup
    let onOpen: (TranscriptSearch.Hit) -> Void

    var body: some View {
        let times = group.hits.map(\.time)
        let layout = BandLayout(group.band)
        ConversationBand(band: group.band, hits: times, showsFlags: false)
            .overlay {
                GeometryReader { geo in
                    ForEach(group.hits) { hit in
                        Color.clear
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                            .onTapGesture { onOpen(hit) }
                            .position(x: geo.size.width * layout.position(of: hit.time) + 4, y: geo.size.height / 2)
                    }
                }
                // Dieselben Stellen stehen darunter als Zeilen.
                .accessibilityHidden(true)
            }
    }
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

/// Eine Fundstelle: Sprecher und Zeit im Gespräch, darunter der Satz mit markierter Stelle.
/// Die ganze Zeile ist der Knopf und springt an die Stelle.
struct HitRow: View {
    let hit: TranscriptSearch.Hit
    let query: String
    let speaker: String?
    let voice: Band.Voice
    let action: () -> Void

    private typealias P = AppRecipe.Palette

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 3) {
                // Dieselbe Kopfzeile wie in der Abschrift: Name, dann die Zeit im Gespräch.
                VoiceLine(name: speaker ?? "", time: hit.time)
                Text(highlighted)
                    // Gesprochenes steht überall in der Hausschrift.
                    .font(AppRecipe.Typo.gantari(17, .regular, relativeTo: .body))
                    .foregroundStyle(P.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, ThreadPath.indent)
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: 1.5).fill(ConversationBand.color(voice)).frame(width: 3).padding(.vertical, 2)
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("search.play"))
    }

    /// Fundstelle in der Markertönung.
    private var highlighted: AttributedString {
        var text = AttributedString(hit.snippet)
        if !query.isEmpty, let range = text.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) {
            text[range].backgroundColor = P.marker
            text[range].font = AppRecipe.Typo.gantari(17, .semibold, relativeTo: .body)
        }
        return text
    }
}
