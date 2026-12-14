import SwiftUI
import SwiftData
import PhotoCore

/// Suche über alle Abschriften (nach Ordner-B2, in den Farben von Platz 1): Treffer-Satz markiert, Ordnerfarbe,
/// Zeitmarke; ein Tipp springt genau an die Stelle.
struct SearchView: View {
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]
    @State private var query = ""
    @State private var filter = Filter.all
    @State private var path: [SearchTarget] = []

    enum Filter: CaseIterable { case all, month, marked }
    private typealias P = AppRecipe.Palette

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("search.title")).paperTitle()
                        Spacer()
                        Text(T("search.count", conversations.count)).font(.footnote).foregroundStyle(P.muted)
                    }
                    .padding(.top, 8)
                    HStack {
                        Image(systemName: "magnifyingglass").foregroundStyle(P.muted)
                        TextField(T("search.placeholder"), text: $query)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .submitLabel(.search)
                        if !query.isEmpty {
                            Button { query = "" } label: { Image(systemName: "xmark.circle.fill") }
                                .foregroundStyle(P.muted)
                                .accessibilityLabel(T("search.clear"))
                        }
                    }
                    .paperCard(padding: 12)
                    HStack(spacing: 8) {
                        ForEach(Filter.allCases, id: \.self) { item in
                            Button { filter = item } label: {
                                Text(title(item))
                                    .font(.footnote.weight(.semibold))
                                    .padding(.horizontal, 12).padding(.vertical, 6)
                                    .foregroundStyle(filter == item ? .white : P.ink)
                                    .background(filter == item ? P.brick : P.card, in: Capsule())
                                    .overlay(Capsule().stroke(P.line))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    if !hits.isEmpty {
                        Text(T("search.hits", hits.count)).font(.footnote).foregroundStyle(P.muted)
                    } else if query.count >= 2 {
                        Text(T("search.none")).font(.subheadline).foregroundStyle(P.muted)
                    } else {
                        Text(T("search.hint")).font(.subheadline).foregroundStyle(P.muted)
                    }
                }
                .listRowSeparator(.hidden)
                .listRowBackground(P.paper)

                ForEach(hits) { hit in
                    Button { path = [SearchTarget(id: hit.conversationID, time: hit.time)] } label: {
                        HitRow(hit: hit, query: query, folderColor: folderColor(hit.conversationID),
                               date: date(hit.conversationID))
                    }
                    .buttonStyle(.plain)
                    .listRowBackground(P.paper)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(P.paper)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: SearchTarget.self) { target in
                if let conversation = conversations.first(where: { $0.id == target.id }) {
                    TranscriptView(conversation: conversation, startAt: target.time)
                }
            }
        }
    }

    private func title(_ filter: Filter) -> String {
        switch filter {
        case .all: return T("search.filter.all")
        case .month: return T("search.filter.month")
        case .marked: return T("search.filter.marked")
        }
    }

    private var hits: [TranscriptSearch.Hit] {
        let calendar = Calendar.current
        let pool = conversations.filter { filter != .month || calendar.isDate($0.createdAt, equalTo: .now, toGranularity: .month) }
        let sources = pool.map { conversation -> TranscriptSearch.Source in
            let segments = filter == .marked ? conversation.segments.map { segment -> Segment in
                var copy = segment
                if !segment.marked { copy.text = "" }
                return copy
            } : conversation.segments
            return TranscriptSearch.Source(id: conversation.id, title: conversation.title, segments: segments)
        }
        return TranscriptSearch.run(query, in: sources)
    }

    private func folderColor(_ id: UUID) -> Color {
        guard let folder = conversations.first(where: { $0.id == id })?.folder else { return P.line }
        return Color(hex: FolderPalette.hex[folder.colorIndex % FolderPalette.hex.count])
    }

    private func date(_ id: UUID) -> String {
        guard let date = conversations.first(where: { $0.id == id })?.createdAt else { return "" }
        return Calendar.current.isDateInToday(date) ? T("day.today") : date.formatted(.dateTime.day().month(.abbreviated))
    }
}

struct SearchTarget: Hashable {
    let id: UUID
    let time: Double
}

struct HitRow: View {
    let hit: TranscriptSearch.Hit
    let query: String
    let folderColor: Color
    let date: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Circle().fill(folderColor).frame(width: 8, height: 8)
                Text(hit.title).font(.subheadline.weight(.semibold)).foregroundStyle(AppRecipe.Palette.ink).lineLimit(1)
                Spacer()
                Text(date).font(.footnote).foregroundStyle(AppRecipe.Palette.muted)
            }
            Text(highlighted).font(.body).foregroundStyle(AppRecipe.Palette.ink)
            Label(T("search.at", TimeText.clock(hit.time)), systemImage: "play.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(AppRecipe.Palette.brick)
                .padding(.horizontal, 10).padding(.vertical, 4)
                .overlay(Capsule().stroke(AppRecipe.Palette.brick.opacity(0.5)))
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }

    /// Fundstelle im Satz farbig hinterlegt.
    private var highlighted: AttributedString {
        var text = AttributedString(hit.snippet)
        let needle = query.trimmingCharacters(in: .whitespaces)
        if !needle.isEmpty, let range = text.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) {
            text[range].backgroundColor = AppRecipe.Palette.marker
            text[range].font = .body.weight(.semibold)
        }
        return text
    }
}
