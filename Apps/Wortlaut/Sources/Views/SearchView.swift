import SwiftUI
import SwiftData
import PhotoCore

/// Suche nach Platz 1 (Variante 2 „Fundstellen mit Randzeit“, Einigung Claude + Astra 15.12.): Suchfeld oben,
/// Überschrift „5 Stellen in 3 Gesprächen“, Treffer nach Gespräch gruppiert; links die Zeitspalte (Uhrzeit im Gespräch
/// + Sprecher), rechts der Satz mit markierter Fundstelle an der Akzentlinie. Die ganze Zeile springt an die Stelle.
struct SearchView: View {
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]
    @State private var query = ""
    @State private var path: [SearchTarget] = []
    @State private var recent: [String] = RecentSearches.load()
    @FocusState private var fieldFocused: Bool

    private typealias P = AppRecipe.Palette

    var body: some View {
        content
            .onAppear {
                // Nur für automatische Bildschirmfotos (`-shotSearch <Begriff>`).
                if query.isEmpty, let term = UserDefaults.standard.string(forKey: "shotSearch") { query = term }
            }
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

                ForEach(groups, id: \.id) { group in
                    Section {
                        ForEach(group.hits) { hit in
                            HitRow(hit: hit, query: trimmed, speaker: speaker(for: hit)) { open(hit) }
                                .listRowSeparator(.hidden)
                                .listRowBackground(P.paper)
                                .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
                        }
                    } header: {
                        HStack(alignment: .firstTextBaseline) {
                            Text(group.title).font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline))
                                .foregroundStyle(P.ink).lineLimit(1)
                            Spacer(minLength: 8)
                            Text(group.day).font(.subheadline).foregroundStyle(P.muted)
                        }
                        .textCase(nil)
                        .padding(.top, 10)
                    }
                    .listSectionSeparator(.hidden)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(P.paper)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: SearchTarget.self) { target in
                if let conversation = conversations.first(where: { $0.id == target.id }) {
                    TranscriptView(conversation: conversation, startAt: target.time)
                }
            }
        }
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
        path = [SearchTarget(id: hit.conversationID, time: hit.time)]
    }

    private func remember(_ term: String) {
        recent = RecentSearches.add(term, to: recent)
    }

    private func speaker(for hit: TranscriptSearch.Hit) -> String? {
        guard let conversation = conversations.first(where: { $0.id == hit.conversationID }) else { return nil }
        let segments = conversation.segments
        guard segments.indices.contains(hit.segmentIndex) else { return nil }
        return segments[hit.segmentIndex].speaker
    }

    /// „Heute“ oder „3. Feb.“.
    private func day(for id: UUID) -> String {
        guard let date = conversations.first(where: { $0.id == id })?.createdAt else { return "" }
        return Calendar.current.isDateInToday(date) ? T("day.today") : date.formatted(.dateTime.day().month(.abbreviated).locale(AppLanguageChoice.locale))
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

/// Eine Fundstelle: links Zeitspalte (Uhrzeit im Gespräch, Sprecher), rechts der Satz an der Akzentlinie.
/// Die ganze Zeile ist der Knopf und springt an die Stelle.
struct HitRow: View {
    let hit: TranscriptSearch.Hit
    let query: String
    let speaker: String?
    let action: () -> Void

    private typealias P = AppRecipe.Palette

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 0) {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(TimeText.clock(hit.time))
                        .font(AppRecipe.Typo.gantari(16, .semibold, relativeTo: .callout))
                        .monospacedDigit()
                        .foregroundStyle(P.ink)
                    if let speaker, !speaker.isEmpty {
                        Text(speaker).font(.footnote).foregroundStyle(P.muted).lineLimit(1)
                    }
                }
                .frame(width: 64, alignment: .trailing)
                .padding(.trailing, 12)
                .padding(.vertical, 10)
                Text(highlighted)
                    .font(.body)
                    .foregroundStyle(P.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 14)
                    .padding(.vertical, 10)
                    .overlay(alignment: .leading) { Rectangle().fill(P.brick).frame(width: 2) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("search.play"))
    }

    /// Satz in Anführungszeichen, Fundstelle in der Markertönung.
    private var highlighted: AttributedString {
        var text = AttributedString("„" + hit.snippet + "“")
        if !query.isEmpty, let range = text.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) {
            text[range].backgroundColor = P.marker
            text[range].font = .body.weight(.semibold)
        }
        return text
    }
}
