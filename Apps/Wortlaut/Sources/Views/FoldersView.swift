import SwiftUI
import SwiftData
import PhotoCore

/// Ordner nach Platz 1 (Ordner v4 „Etiketten-Liste“, Hellzeile v10): große Überschrift mit „Bearbeiten“ rechts,
/// kompakte Liste an Haarlinien mit Symbol-Kästchen (keine Kürzel, Astra Runde 3), Name, Anzahl und Gesamtdauer,
/// am Ende die Zeile „+ Neuer Ordner“ und „Ohne Ordner: n“. Umbenennen und Löschen per Wischen oder langem Druck.
struct FoldersView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \Folder.createdAt) private var folders: [Folder]
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]
    @State private var naming = false
    @State private var newName = ""
    @State private var renamingFolder: Folder?
    @State private var renaming = false
    @State private var renameText = ""
    @State private var editMode: EditMode = .inactive

    private typealias P = AppRecipe.Palette

    var body: some View {
        NavigationStack {
            List {
                Section {
                    header
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                }
                .listRowBackground(P.paper)
                .listSectionSeparator(.hidden)

                Section {
                    ForEach(folders) { folder in
                        NavigationLink(value: folder) { FolderRow(folder: folder) }
                            .listRowBackground(P.paper)
                            .listRowSeparatorTint(P.line)
                            .listRowInsets(EdgeInsets(top: 10, leading: 20, bottom: 10, trailing: 16))
                            .swipeActions(edge: .leading) {
                                Button { startRename(folder) } label: {
                                    Label(T("transcript.rename"), systemImage: "pencil")
                                }
                                .tint(P.fir)
                            }
                            .contextMenu {
                                Button(T("transcript.rename"), systemImage: "pencil") { startRename(folder) }
                                Button(T("folders.delete"), systemImage: "trash", role: .destructive) {
                                    delete(folder)
                                }
                            }
                    }
                    .onDelete { offsets in
                        for folder in offsets.map({ folders[$0] }) { delete(folder) }
                    }

                    newFolderRow
                        .listRowBackground(P.paper)
                        .listRowSeparatorTint(P.line)
                        .listRowInsets(EdgeInsets(top: 12, leading: 20, bottom: 12, trailing: 16))

                    let loose = conversations.filter { $0.folder == nil }.count
                    if loose > 0 {
                        NavigationLink(value: FolderFilter.none) {
                            Text(T("folders.loose", loose)).font(.subheadline).foregroundStyle(P.muted)
                        }
                        .listRowBackground(P.paper)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 12, leading: 20, bottom: 12, trailing: 16))
                    }
                }
                .listSectionSeparator(.hidden, edges: .top)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(P.paper)
            .environment(\.editMode, $editMode)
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
            .alert(T("folders.rename"), isPresented: $renaming) {
                TextField(T("folders.name"), text: $renameText)
                Button(T("common.save")) {
                    let name = renameText.trimmingCharacters(in: .whitespaces)
                    if let folder = renamingFolder, !name.isEmpty {
                        folder.name = name
                        try? context.save()
                    }
                    renamingFolder = nil
                }
                Button(T("common.cancel"), role: .cancel) { renamingFolder = nil }
            }
        }
    }

    /// „Ordner“ groß, rechts „Bearbeiten“ / „Fertig“ in Kopiertinte (nur wenn es Ordner gibt).
    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(T("folders.title")).paperTitle()
            Spacer(minLength: 8)
            if !folders.isEmpty {
                Button {
                    withAnimation { editMode = editMode.isEditing ? .inactive : .active }
                } label: {
                    Text(editMode.isEditing ? T("folders.done") : T("folders.edit"))
                        .font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline))
                        .foregroundStyle(P.brick)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 8)
    }

    /// Letzte Zeile der Liste: „+ Neuer Ordner“ (gratis bis 2 Ordner, sonst Bezahlseite).
    private var newFolderRow: some View {
        Button {
            guard core.purchases.hasAccess || folders.count < 2 else { core.isPaywallPresented = true; return }
            newName = ""
            naming = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "plus")
                    .font(.title3.weight(.regular))
                    .frame(width: 24)
                Text(T("folders.new"))
                    .font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline))
                Spacer(minLength: 0)
            }
            .foregroundStyle(P.muted)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func startRename(_ folder: Folder) {
        renameText = folder.name
        renamingFolder = folder
        renaming = true
    }

    private func delete(_ folder: Folder) {
        context.delete(folder)
        try? context.save()
    }
}

enum FolderFilter: Hashable { case none }

/// Zeile eines Ordners: Symbol im hellen Kästchen mit Haarlinie (kein Kürzel), Name, „n Gespräche · 2 Std. 10 Min.“.
struct FolderRow: View {
    let folder: Folder

    private typealias P = AppRecipe.Palette

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: FolderRow.symbol(for: folder.name))
                .font(.system(size: 18, weight: .regular))
                .foregroundStyle(P.ink)
                .frame(width: 40, height: 40)
                .background(P.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(P.line, lineWidth: 1))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(folder.name)
                    .font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline))
                    .foregroundStyle(P.ink)
                    .lineLimit(1)
                Text(meta).font(.subheadline).monospacedDigit().foregroundStyle(P.muted).lineLimit(1)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var meta: String {
        let count = folder.conversations.count
        let countText = count == 1 ? T("folders.count.one") : T("folders.count", count)
        return countText + " · " + FolderRow.durationText(folder.totalDuration)
    }

    /// Symbol passend zu den mitgelieferten Ordnern, sonst ein Ordner.
    static func symbol(for name: String) -> String {
        if name == T("folder.health") { return "heart" }
        if name == T("folder.study") { return "graduationcap" }
        if name == T("folder.school") { return "pencil" }
        if name == T("folder.work") { return "briefcase" }
        return "folder"
    }

    /// Gesamtdauer: unter einer Stunde in Minuten, sonst Stunden und Minuten („2 Std. 10 Min.“).
    static func durationText(_ seconds: Double) -> String {
        let minutes = Int((seconds / 60).rounded())
        if minutes < 60 {
            return T("folders.minutes", minutes)
        }
        let hours = minutes / 60, rest = minutes % 60
        return rest == 0 ? T("folders.hours", hours) : T("folders.hoursMinutes", hours, rest)
    }
}

/// Gespräche eines Ordners an der Zeitspalte wie auf der Startseite.
struct ConversationList: View {
    let title: String
    let items: [Conversation]

    var body: some View {
        List(items) { conversation in
            NavigationLink(value: conversation) { ConversationRow(conversation: conversation) }
                .listRowBackground(AppRecipe.Palette.paper)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 12))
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
