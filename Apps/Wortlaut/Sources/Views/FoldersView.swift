import SwiftUI
import SwiftData
import PhotoCore

/// Ordner: große Überschrift mit „Bearbeiten“ rechts, je Ordner Name, Gesamtdauer, Anzahl und das Gesprächsband,
/// am Ende die Zeile „+ Neuer Ordner“ und „Ohne Ordner: n“. Umbenennen und Löschen per Wischen oder langem Druck.
struct FoldersView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openPlus) private var openPlus
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Folder.createdAt) private var folders: [Folder]
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]
    @State private var naming = false
    @State private var newName = ""
    @State private var renamingFolder: Folder?
    @State private var renaming = false
    @State private var renameText = ""
    @State private var editMode: EditMode = .inactive
    @State private var path = NavigationPath()

    private typealias P = AppRecipe.Palette

    var body: some View {
        NavigationStack(path: $path) {
            List {
                header.plainRow(top: 12, bottom: 8)

                ForEach(folders) { folder in
                    Button { path.append(folder) } label: { FolderRow(folder: folder) }
                        .buttonStyle(.plain)
                        .plainRow()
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
                    .plainRow(top: 10, bottom: 6)

                let loose = conversations.filter { $0.folder == nil }.count
                if loose > 0 {
                    Button { path.append(FolderFilter.none) } label: {
                        Text(T("folders.loose", loose)).font(.body).foregroundStyle(P.muted)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .plainRow()
                }
            }
            .listStyle(.plain)
            .environment(\.defaultMinListRowHeight, 1)
            .scrollContentBackground(.hidden)
            .background(P.paper)
            .coversStatusBar()
            .onReceive(NotificationCenter.default.publisher(for: Removal.willDelete)) { _ in path = NavigationPath() }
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
        // Bei sehr großer Schrift steht „Bearbeiten“ unter der Überschrift.
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
        return layout {
            Text(T("folders.title")).paperTitle()
                .frame(maxWidth: .infinity, alignment: .leading)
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
    }

    /// Letzte Zeile der Liste: „+ Neuer Ordner“ (gratis bis 2 Ordner, sonst Bezahlseite).
    private var newFolderRow: some View {
        Button {
            guard core.purchases.hasAccess || folders.count < 2 else { openPlus(); return }
            newName = ""
            naming = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.body.weight(.semibold))
                Text(T("folders.new"))
                    .font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline))
                Spacer(minLength: 0)
            }
            .foregroundStyle(P.brick)
            .frame(minHeight: 44)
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

/// Zeile eines Ordners: Name, rechts die Gesamtdauer, darunter das Gesprächsband aller Gespräche in voller Breite.
struct FolderRow: View {
    let folder: Folder
    @Environment(\.dynamicTypeSize) private var typeSize

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
            layout {
                Text(folder.name)
                    .font(AppRecipe.Typo.gantari(20, .semibold, relativeTo: .title3))
                    .foregroundStyle(P.ink)
                    .lineLimit(typeSize.isAccessibilitySize ? 4 : 2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(FolderRow.durationText(folder.totalDuration))
                    .font(.body).monospacedDigit()
                    .foregroundStyle(P.ink)
                    .lineLimit(1)
                    .fixedSize()
            }
            Text(countText).font(.subheadline).foregroundStyle(P.muted).lineLimit(1)
            ConversationBand(band: band)
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var countText: String {
        let count = folder.conversations.count
        return count == 1 ? T("folders.count.one") : T("folders.count", count)
    }

    private var band: Band {
        guard !folder.conversations.isEmpty else { return Band(spans: [], marks: [], duration: 1) }
        return Band.joined(folder.conversations.sorted { $0.createdAt < $1.createdAt }.map { BandCache.band(for: $0) })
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

/// Gespräche eines Ordners wie auf der Startseite.
struct ConversationList: View {
    let title: String
    let items: [Conversation]

    var body: some View {
        let longest = items.map(\.duration).max() ?? 1
        List(items) { conversation in
            // Der Pfeil des Systems würde das Band schmaler machen als auf der Startseite; die Zeile selbst ist der Knopf.
            ConversationRow(conversation: conversation, longest: longest)
                .background { NavigationLink(value: conversation) { EmptyView() }.opacity(0) }
                .plainRow()
        }
        .listStyle(.plain)
        .environment(\.defaultMinListRowHeight, 1)
        .scrollContentBackground(.hidden)
        .background(AppRecipe.Palette.paper)
        .overlay(alignment: .topLeading) {
            if items.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("folders.empty.title")).paperHeading()
                    Text(T("folders.empty.body")).font(.body).foregroundStyle(AppRecipe.Palette.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, AppRecipe.margin)
                .padding(.top, 24)
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(AppRecipe.Palette.paper, for: .navigationBar)
    }
}
