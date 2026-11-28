import SwiftUI
import SwiftData
import PhotoCore

/// Alle Stücke, gefiltert nach Entscheidung. Export als Liste ist immer frei.
struct PiecesView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \Piece.createdAt, order: .reverse) private var pieces: [Piece]
    @State private var filter: Filter = .all
    @State private var search = ""
    /// Nur für Bildschirmfotos (`-shotDetail YES`): erstes Stück direkt öffnen.
    @State private var opened: Piece?
    let onScan: (String) -> Void

    enum Filter: String, CaseIterable, Identifiable {
        case all, open, keep, sell, sold
        var id: String { rawValue }
        var title: String { T("pieces.filter.\(rawValue)") }

        func matches(_ piece: Piece) -> Bool {
            switch self {
            case .all: return true
            case .open: return piece.decision == .open
            case .keep: return [.keep, .refresh, .restore].contains(piece.decision)
            case .sell: return piece.decision == .sell
            case .sold: return piece.decision == .sold
            }
        }
    }

    private var shown: [Piece] {
        pieces.filter { filter.matches($0) && (search.isEmpty || $0.title.localizedCaseInsensitiveContains(search)) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if pieces.isEmpty {
                    EmptyStateView(systemImage: "chair.lounge", title: T("pieces.empty.title"), message: T("pieces.empty.body"),
                                   actionTitle: T("scan.button"), action: { onScan("") })
                        .frame(maxHeight: .infinity)
                } else {
                    List {
                        Picker(T("pieces.filter"), selection: $filter) {
                            ForEach(Filter.allCases) { Text($0.title).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        if shown.isEmpty {
                            Text(T("pieces.none")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                .listRowBackground(Color.clear)
                        }
                        ForEach(shown) { piece in
                            NavigationLink { PieceDetailView(piece: piece) } label: { PieceRow(piece: piece) }
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 12))
                        }
                        .onDelete { offsets in
                            offsets.map { shown[$0] }.forEach { context.delete($0) }
                            try? context.save()
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .searchable(text: $search, prompt: T("pieces.search"))
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.pieces"))
            .navigationDestination(item: $opened) { PieceDetailView(piece: $0) }
            .task {
                if UserDefaults.standard.bool(forKey: "shotDetail"), opened == nil {
                    try? await Task.sleep(for: .milliseconds(300))
                    opened = pieces.first { $0.photoCount >= 3 } ?? pieces.first
                }
            }
            .toolbar {
                if !pieces.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        ShareLink(item: Selling.exportCSV(pieces), preview: SharePreview(T("export.name"))) {
                            Label(T("export.button"), systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
    }
}

/// Profil mit den gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    NavigationLink(T("profile.badges")) {
                        ScrollView { BadgeGrid(store: badges).padding(20) }
                            .screenBackground()
                            .navigationTitle(T("profile.badges"))
                    }
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                } header: {
                    Text(T("profile.app"))
                } footer: {
                    Text(T("profile.independent"))
                }
            }
            .navigationTitle(T("tab.profile"))
        }
    }

    private func deleteAll() {
        try? context.delete(model: Piece.self)
        try? context.save()
        badges.reset()
    }
}
