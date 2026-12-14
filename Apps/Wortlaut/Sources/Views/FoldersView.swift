import SwiftUI
import SwiftData
import PhotoCore

/// Ordner nach Ordner-B1: „Neuer Ordner“ als breiter Knopf oben, Ordner als Karten mit Farbstreifen und Zahl.
struct FoldersView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \Folder.createdAt) private var folders: [Folder]
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]
    @State private var naming = false
    @State private var newName = ""

    private typealias P = AppRecipe.Palette
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("folders.title")).paperTitle().padding(.top, 8)
                    Button {
                        guard core.purchases.hasAccess || folders.count < 2 else { core.isPaywallPresented = true; return }
                        newName = ""
                        naming = true
                    } label: {
                        Label(T("folders.new"), systemImage: "plus")
                            .font(.system(.title3, weight: .semibold))
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .foregroundStyle(.white)
                            .background(P.brick, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(folders) { folder in
                            NavigationLink(value: folder) { FolderCard(folder: folder) }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(T("folders.delete"), systemImage: "trash", role: .destructive) {
                                        context.delete(folder)
                                        try? context.save()
                                    }
                                }
                        }
                    }
                    let loose = conversations.filter { $0.folder == nil }.count
                    if loose > 0 {
                        NavigationLink(value: FolderFilter.none) {
                            Text(T("folders.loose", loose)).font(.subheadline).foregroundStyle(P.muted)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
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
}

enum FolderFilter: Hashable { case none }

struct FolderCard: View {
    let folder: Folder

    var body: some View {
        let color = Color(hex: FolderPalette.hex[folder.colorIndex % FolderPalette.hex.count])
        HStack(spacing: 0) {
            Rectangle().fill(color).frame(width: 5)
            VStack(alignment: .leading, spacing: 6) {
                Image(systemName: "folder").foregroundStyle(color)
                Text(folder.name).font(.headline).foregroundStyle(AppRecipe.Palette.ink).lineLimit(2)
                Text(folder.conversations.count == 1 ? T("folders.count.one") : T("folders.count", folder.conversations.count))
                    .font(.footnote).foregroundStyle(AppRecipe.Palette.muted)
            }
            .padding(12)
            Spacer(minLength: 0)
        }
        .frame(minHeight: 100)
        .background(AppRecipe.Palette.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(AppRecipe.Palette.line))
        .accessibilityElement(children: .combine)
    }
}

/// Einfache Liste von Gesprächen (Ordner-Inhalt).
struct ConversationList: View {
    let title: String
    let items: [Conversation]

    var body: some View {
        List(items) { conversation in
            NavigationLink(value: conversation) { ConversationRow(conversation: conversation) }
                .listRowBackground(AppRecipe.Palette.paper)
        }
        .listStyle(.plain)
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
