import SwiftUI
import SwiftData
import PhotoCore

/// Ordner, der zuletzt benutzte zuerst: Name und Anzahl, darunter das neueste Gespräch mit seinem Streifen. Oben „+“ für einen
/// neuen Ordner und „…“ mit „Bearbeiten“ und „Ohne Ordner: n“. Umbenennen und Löschen auch per Wischen oder langem Druck.
struct FoldersView: View {
    @Binding var path: NavigationPath
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openPlus) private var openPlus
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

    /// So viele Ordner sind gratis.
    static let freeFolders = 2

    private var folders: [Folder] { Self.latestFirst(stored) { $0.conversations.map(\.createdAt).max() } }

    /// Nach dem letzten Gespräch; leere stehen am Ende in der Reihenfolge ihrer Anlage.
    static func latestFirst<Item>(_ items: [Item], latest: (Item) -> Date?) -> [Item] {
        items.enumerated()
            .map { (offset: $0.offset, item: $0.element, date: latest($0.element) ?? .distantPast) }
            .sorted { $0.date == $1.date ? $0.offset < $1.offset : $0.date > $1.date }
            .map(\.item)
    }

    var body: some View {
        let folders = self.folders
        List {
            header.plainRow(top: 12, bottom: 14)

            ForEach(folders) { folder in
                Button { path.append(folder) } label: { FolderRow(folder: folder, now: now) }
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

    /// „Ordner“ groß, rechts „…“ und „+“; beim Bearbeiten steht dort „Fertig“. Darunter, was die Streifen bedeuten.
    private var header: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 8) {
                Text(T("folders.title")).paperTitle()
                    .frame(maxWidth: .infinity, alignment: .leading)
                if editMode.isEditing {
                    Button { withAnimation { editMode = .inactive } } label: {
                        Text(T("folders.done"))
                            .font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline))
                            .foregroundStyle(P.ink)
                            .frame(minHeight: 46)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                } else {
                    if !stored.isEmpty || loose > 0 { moreMenu }
                    Button(action: newFolder) { HeadIcon(symbol: "plus") }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("folders.new"))
                }
            }
            if stored.contains(where: { !$0.conversations.isEmpty }) {
                Text(T("folders.hint")).font(.subheadline).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var loose: Int { conversations.filter { $0.folder == nil }.count }

    private var moreMenu: some View {
        Menu {
            if !stored.isEmpty {
                Button(T("folders.edit"), systemImage: "pencil") { withAnimation { editMode = .active } }
            }
            if loose > 0 {
                Button(T("folders.loose", loose), systemImage: "tray") { path.append(FolderFilter.none) }
            }
        } label: {
            HeadIcon(symbol: "ellipsis")
        }
        .accessibilityLabel(T("common.more"))
    }

    /// Gratis bis zwei Ordner, sonst die Bezahlseite.
    private func newFolder() {
        guard core.purchases.hasAccess || stored.count < Self.freeFolders else { openPlus(); return }
        newName = ""
        naming = true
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

/// Zeile eines Ordners: Name und Anzahl auf einer Grundlinie, darunter das neueste Gespräch mit seinem Streifen.
struct FolderRow: View {
    let folder: Folder
    let now: Date
    @Environment(\.dynamicTypeSize) private var typeSize
    private typealias P = AppRecipe.Palette

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        let newest = folder.conversations.max { $0.createdAt < $1.createdAt }
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(P.line).frame(height: 1)
            layout {
                Text(folder.name)
                    .font(AppRecipe.Typo.gantari(21, .semibold, relativeTo: .title3))
                    .foregroundStyle(P.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .keepsWordsWhole()
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(countText).font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
            }
            .padding(.top, 16)
            if let newest {
                (Text(newest.title).foregroundColor(P.ink) + Text(detail(newest)).foregroundColor(P.muted))
                    .font(.subheadline).monospacedDigit()
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 3)
                ConversationBand(band: BandCache.band(for: newest), lane: 10, showsFlags: false)
                    .padding(.top, 9)
            }
        }
        .padding(.bottom, 18)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var countText: String {
        let count = folder.conversations.count
        return count == 1 ? T("folders.count.one") : T("folders.count", count)
    }

    /// „, heute, 8 Min.“
    private func detail(_ conversation: Conversation) -> String {
        ", " + DayText.inline(conversation.createdAt, now: now) + ", " + DurationText.full(conversation.duration)
    }
}

/// Gespräche eines Ordners wie auf der Startseite.
struct ConversationList: View {
    let title: String
    let items: [Conversation]
    @State private var now = AppClock.now

    var body: some View {
        List(items) { conversation in
            // Der Pfeil des Systems würde die Zeile schmaler machen als auf der Startseite; die Zeile selbst ist der Knopf.
            ConversationRow(conversation: conversation, now: now)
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
        .keepsToday($now)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(AppRecipe.Palette.paper, for: .navigationBar)
    }
}
