import SwiftUI
import SwiftData
import PhotoCore

/// Ordner nach Ordner-Empfehlung (Variante 2): große Überschrift, breiter Knopf „Neuer Ordner“, Ordner als
/// gruppierte Liste mit farbigem Symbol, Anzahl und Gesamtdauer; darunter „Ohne Ordner: n“.
struct FoldersView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \Folder.createdAt) private var folders: [Folder]
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]
    @State private var naming = false
    @State private var newName = ""

    private typealias P = AppRecipe.Palette

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(T("folders.title")).paperTitle()
                        .padding(.top, 8)
                        .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4))
                    Button {
                        guard core.purchases.hasAccess || folders.count < 2 else { core.isPaywallPresented = true; return }
                        newName = ""
                        naming = true
                    } label: {
                        Label(T("folders.new"), systemImage: "plus")
                            .font(.system(.headline, weight: .semibold))
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .foregroundStyle(P.onFir)
                            .background(P.fir, in: RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4))
                }
                .listRowSeparator(.hidden)
                .listRowBackground(P.paper)

                if !folders.isEmpty {
                    Section {
                        ForEach(folders) { folder in
                            NavigationLink(value: folder) { FolderRow(folder: folder) }
                                .listRowBackground(P.card)
                                .contextMenu {
                                    Button(T("folders.delete"), systemImage: "trash", role: .destructive) {
                                        delete(folder)
                                    }
                                }
                        }
                        .onDelete { offsets in
                            for folder in offsets.map({ folders[$0] }) { delete(folder) }
                        }
                    }
                }

                let loose = conversations.filter { $0.folder == nil }.count
                if loose > 0 {
                    Section {
                        NavigationLink(value: FolderFilter.none) {
                            Text(T("folders.loose", loose)).font(.subheadline).foregroundStyle(P.muted)
                                .frame(maxWidth: .infinity)
                        }
                        .listRowBackground(P.paper)
                        .listRowSeparator(.hidden)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(P.paper)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Folder.self) { folder in
                ConversationList(title: folder.name, items: conversations.filter { $0.folder?.id == folder.id })
            }
            .navigationDestination(for: FolderFilter.self) { _ in
                ConversationList(title: T("folders.none"), items: conversations.filter { $0.folder == nil })
            }
            .navigationDestination(for: Conversation.self) { TranscriptView(conversation: $0) }
            .alert(T("folders.new"), isPresented: $naming) {
                TextField(T("folders.name"), text: $newName)
                Button(T("common.add")) {
                    let name = newName.trimmingCharacters(in: .whitespaces)
                    guard !name.isEmpty else { return }
                    context.insert(Folder(name: name, colorIndex: folders.count))
                    try? context.save()
                }
                Button(T("common.cancel"), role: .cancel) {}
            }
        }
    }

    private func delete(_ folder: Folder) {
        context.delete(folder)
        try? context.save()
    }
}

enum FolderFilter: Hashable { case none }

/// Zeile eines Ordners: farbiges Symbol, Name, „n Gespräche · x Std.“.
struct FolderRow: View {
    let folder: Folder

    var body: some View {
        let color = FolderPalette.color(folder)
        HStack(spacing: 12) {
            Image(systemName: "folder")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(color)
                .frame(width: 34, height: 34)
                .background(color.opacity(0.16), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(folder.name).font(.headline).foregroundStyle(AppRecipe.Palette.ink).lineLimit(1)
                Text(meta).font(.caption).monospacedDigit().foregroundStyle(AppRecipe.Palette.muted)
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }

    private var meta: String {
        let count = folder.conversations.count
        let countText = count == 1 ? T("folders.count.one") : T("folders.count", count)
        return countText + " · " + FolderRow.durationText(folder.totalDuration)
    }

    /// Gesamtdauer: unter einer Stunde in Minuten, sonst in ganzen Stunden.
    static func durationText(_ seconds: Double) -> String {
        if seconds < 3600 {
            return T("folders.minutes", Int((seconds / 60).rounded()))
        }
        return T("folders.hours", Int((seconds / 3600).rounded()))
    }
}

/// Einfache Liste von Gesprächen (Ordner-Inhalt).
struct ConversationList: View {
    let title: String
    let items: [Conversation]

    var body: some View {
        List(items) { conversation in
            NavigationLink(value: conversation) { ConversationRow(conversation: conversation) }
                .listRowBackground(AppRecipe.Palette.card)
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(AppRecipe.Palette.paper)
        .overlay {
            if items.isEmpty {
                EmptyStateView(systemImage: "folder", title: T("folders.empty.title"), message: T("folders.empty.body"))
            }
        }
        .navigationTitle(title)
    }
}
