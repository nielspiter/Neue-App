import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Suche nach Such-Empfehlung (Variante 4): oben „Zuletzt gesucht“, Treffer als Karten mit Satz, Fundstelle in
/// Marker-Gelb, „Datum · bei mm:ss · Ordner“ und rundem Abspiel-Knopf; das Suchfeld liegt unten über der Leiste
/// und bleibt beim Tippen über der Tastatur. Ein Tipp springt genau an die Stelle.
struct SearchView: View {
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]
    @State private var query = ""
    @State private var path: [SearchTarget] = []
    @State private var recent: [String] = RecentSearches.load()
    @FocusState private var fieldFocused: Bool
    /// Untere Kante des Suchfelds ohne Anheben und obere Kante der Tastatur (beides in Bildschirm-Punkten).
    @State private var fieldBottom: CGFloat = 0
    @State private var keyboardTop: CGFloat = .greatestFiniteMagnitude

    private typealias P = AppRecipe.Palette

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("search.title")).paperTitle()
                        Text(T("search.hint")).font(.subheadline).foregroundStyle(P.muted)
                    }
                    .padding(.top, 8)
                    if !recent.isEmpty && trimmed.count < 2 { recentBlock }
                    statusLine
                }
                .listRowSeparator(.hidden)
                .listRowBackground(P.paper)
                .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))

                ForEach(hits) { hit in
                    HitCard(hit: hit, query: trimmed, meta: meta(for: hit)) { open(hit) }
                        .listRowSeparator(.hidden)
                        .listRowBackground(P.paper)
                        .listRowInsets(EdgeInsets(top: 5, leading: 20, bottom: 5, trailing: 20))
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(P.paper)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                searchField
                    .offset(y: -lift)
                    .frame(maxWidth: .infinity)
                    .background {
                        // Gemessen ohne Anheben (der Hintergrund bewegt sich nicht mit), damit sich nichts aufschaukelt.
                        GeometryReader { geo in
                            Color.clear
                                .onAppear { fieldBottom = geo.frame(in: .global).maxY }
                                .onChange(of: geo.frame(in: .global).maxY) { _, value in fieldBottom = value }
                        }
                    }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: SearchTarget.self) { target in
                if let conversation = conversations.first(where: { $0.id == target.id }) {
                    TranscriptView(conversation: conversation, startAt: target.time)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { note in
                guard let value = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else { return }
                let frame = value.cgRectValue
                withAnimation(.easeOut(duration: 0.25)) { keyboardTop = frame.minY }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                withAnimation(.easeOut(duration: 0.25)) { keyboardTop = .greatestFiniteMagnitude }
            }
        }
    }

    /// So weit wird das Feld angehoben, damit es über der Tastatur steht.
    private var lift: CGFloat {
        guard fieldFocused, fieldBottom > 0 else { return 0 }
        return max(0, fieldBottom + 8 - keyboardTop)
    }

    private var trimmed: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var recentBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("search.recent")).font(.footnote.weight(.semibold)).foregroundStyle(P.muted)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(recent, id: \.self) { term in
                        Button { query = term } label: {
                            Label(term, systemImage: "clock")
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(P.ink)
                                .lineLimit(1)
                                .padding(.horizontal, 12).padding(.vertical, 7)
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
            HStack(alignment: .firstTextBaseline) {
                Text(T("search.hits", hits.count)).font(.footnote.weight(.semibold)).foregroundStyle(P.muted)
                Spacer(minLength: 8)
                Text(T("search.tapHint")).font(.caption).foregroundStyle(P.muted)
            }
        } else if trimmed.count >= 2 {
            Text(T("search.none")).font(.subheadline).foregroundStyle(P.muted)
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
        .shadow(color: Color.black.opacity(0.10), radius: 10, x: 0, y: 4)
        .padding(.horizontal, 12)
        .padding(.top, 6)
        .padding(.bottom, 10)
    }

    private var hits: [TranscriptSearch.Hit] {
        let sources = conversations.map { conversation in
            TranscriptSearch.Source(id: conversation.id, title: conversation.title, segments: conversation.segments)
        }
        return TranscriptSearch.run(query, in: sources)
    }

    private func open(_ hit: TranscriptSearch.Hit) {
        remember(trimmed)
        fieldFocused = false
        path = [SearchTarget(id: hit.conversationID, time: hit.time)]
    }

    private func remember(_ term: String) {
        recent = RecentSearches.add(term, to: recent)
    }

    /// „Heute · bei 11:30 · Gesundheit“.
    private func meta(for hit: TranscriptSearch.Hit) -> String {
        guard let conversation = conversations.first(where: { $0.id == hit.conversationID }) else {
            return T("search.at", TimeText.clock(hit.time))
        }
        let date = conversation.createdAt
        let day = Calendar.current.isDateInToday(date) ? T("day.today") : date.formatted(.dateTime.day().month(.abbreviated))
        var parts = [day, T("search.at", TimeText.clock(hit.time))]
        if let folder = conversation.folder { parts.append(folder.name) }
        return parts.joined(separator: " · ")
    }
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

/// Treffer als Karte: Titel, Satz mit markierter Fundstelle, „Datum · bei mm:ss · Ordner“, runder Abspiel-Knopf.
struct HitCard: View {
    let hit: TranscriptSearch.Hit
    let query: String
    let meta: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(hit.title).font(.headline).foregroundStyle(AppRecipe.Palette.ink).lineLimit(1)
                    Text(highlighted).font(.subheadline).foregroundStyle(AppRecipe.Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(meta).font(.caption).monospacedDigit().foregroundStyle(AppRecipe.Palette.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "play.fill")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(AppRecipe.Palette.onFir)
                    .frame(width: 36, height: 36)
                    .background(AppRecipe.Palette.fir, in: Circle())
                    .accessibilityHidden(true)
            }
            .paperCard(padding: 12)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("search.play"))
    }

    /// Satz in Anführungszeichen, Fundstelle in Marker-Gelb.
    private var highlighted: AttributedString {
        var text = AttributedString("„" + hit.snippet + "“")
        if !query.isEmpty, let range = text.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) {
            text[range].backgroundColor = AppRecipe.Palette.marker
            text[range].font = .subheadline.weight(.semibold)
        }
        return text
    }
}
