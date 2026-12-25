import SwiftUI
import SwiftData
import PhotoCore

/// Ordner, der längste zuerst: Name und Gesamtdauer, Anzahl, darunter je Gespräch ein kurzer Streifen im gemeinsamen Maßstab,
/// am Ende die Zeile „+ Neuer Ordner“ und „Ohne Ordner: n“. Umbenennen und Löschen per Wischen oder langem Druck.
struct FoldersView: View {
    @Binding var path: NavigationPath
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openPlus) private var openPlus
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Folder.createdAt) private var stored: [Folder]
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]
    @State private var naming = false
    @State private var newName = ""
    @State private var renamingFolder: Folder?
    @State private var renaming = false
    @State private var renameText = ""
    @State private var editMode: EditMode = .inactive
    @State private var now = AppClock.now

    private typealias P = AppRecipe.Palette

    /// Nach Gesamtdauer; gleich lange in der Reihenfolge ihrer Anlage.
    private var folders: [Folder] {
        stored.enumerated().sorted { ($1.element.totalDuration, $0.offset) < ($0.element.totalDuration, $1.offset) }.map(\.element)
    }

    var body: some View {
        let folders = self.folders
        let full = folders.map(\.totalDuration).max() ?? 1
        List {
            header.plainRow(top: 12, bottom: 8)

            ForEach(folders) { folder in
                Button { path.append(folder) } label: { FolderRow(folder: folder, full: full, now: now) }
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
        .environment(\.editMode, $editMode)
        .keepsToday($now)
        .alert(T("folders.new"), isPresented: $naming) {
            TextField(T("folders.name"), text: $newName)
            Button(T("common.add")) {
                let name = newName.trimmingCharacters(in: .whitespaces)
                guard !name.isEmpty else { return }
                context.insert(Folder(name: name, colorIndex: stored.count))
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

    /// „Ordner“ groß, rechts „Bearbeiten“ / „Fertig“ in Kopiertinte, darunter, was die Streifen bedeuten (nur wenn es Ordner gibt).
    private var header: some View {
        // Bei sehr großer Schrift steht „Bearbeiten“ unter der Überschrift.
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
        return VStack(alignment: .leading, spacing: 3) {
            layout {
                Text(T("folders.title")).paperTitle()
                    .frame(maxWidth: .infinity, alignment: .leading)
                if !stored.isEmpty {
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
            if stored.contains(where: { !$0.conversations.isEmpty }) {
                Text(T("folders.hint")).font(.subheadline).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Letzte Zeile der Liste: „+ Neuer Ordner“ (gratis bis 2 Ordner, sonst Bezahlseite).
    private var newFolderRow: some View {
        Button {
            guard core.purchases.hasAccess || stored.count < 2 else { openPlus(); return }
            newName = ""
            naming = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "plus")
                    .font(.body.weight(.semibold))
                Text(T("folders.new"))
                    .font(AppRecipe.Typo.gantari(18, .semibold, relativeTo: .headline))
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

/// Zeile eines Ordners: Name und Gesamtdauer auf einer Grundlinie, Anzahl und letzter Tag, darunter seine Gespräche als kurze
/// Streifen (neuestes links).
struct FolderRow: View {
    let folder: Folder
    /// Gesamtdauer des längsten Ordners: Maßstab aller Streifen.
    let full: Double
    let now: Date
    @Environment(\.dynamicTypeSize) private var typeSize
    private typealias P = AppRecipe.Palette

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        VStack(alignment: .leading, spacing: 0) {
            layout {
                Text(folder.name)
                    .font(AppRecipe.Typo.gantari(21, .semibold, relativeTo: .title3))
                    .foregroundStyle(P.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .keepsWordsWhole()
                    .frame(maxWidth: .infinity, alignment: .leading)
                if !folder.conversations.isEmpty { DurationLabel(seconds: folder.totalDuration, size: 24) }
            }
            Text(MetaText.joined([countText, lastText].compactMap { $0 }, typeSize: typeSize))
                .font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 1)
            if !folder.conversations.isEmpty {
                ShortBands(conversations: folder.conversations, full: full, limit: 6, lane: 13).padding(.top, 12)
            }
        }
        .padding(.top, 16).padding(.bottom, 18)
        .overlay(alignment: .bottom) { Rectangle().fill(P.line).frame(height: 1) }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var countText: String {
        let count = folder.conversations.count
        return count == 1 ? T("folders.count.one") : T("folders.count", count)
    }

    private var lastText: String? {
        guard let last = folder.conversations.map(\.createdAt).max() else { return nil }
        let day = DayText.inline(last, now: now)
        return folder.conversations.count == 1 ? day : T("folders.last", day)
    }
}

/// Gespräche eines Ordners wie auf der Startseite.
struct ConversationList: View {
    let title: String
    let items: [Conversation]

    var body: some View {
        List(items) { conversation in
            // Der Pfeil des Systems würde das Band schmaler machen als auf der Startseite; die Zeile selbst ist der Knopf.
            ConversationRow(conversation: conversation, showsDay: true)
                .background { NavigationLink(value: conversation) { EmptyView() }.opacity(0) }
                .plainRow(top: 8, bottom: 24)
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
