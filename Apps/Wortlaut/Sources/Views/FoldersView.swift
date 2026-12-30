import SwiftUI
import SwiftData
import PhotoCore

/// Ordner, der zuletzt benutzte zuerst: Name und Anzahl, darunter das neueste Gespräch mit seinem markierten Satz. Oben „+“ für einen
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
    /// Der gerade gelöschte Ordner, solange er sich zurückholen lässt.
    @State private var deleted: DeletedFolder?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Eine Änderung ließ sich nicht sichern; sie ist dann auch nicht zu sehen.
    @State private var saveFailed = false

    private typealias P = AppRecipe.Palette
    private var motion: Animation? { reduceMotion ? nil : .easeOut(duration: 0.25) }

    /// So viele Ordner sind gratis.
    static let freeFolders = FreePlan.folders

    private var folders: [Folder] { Self.latestFirst(stored) { $0.conversations.map(\.createdAt).max() } }

    /// Nach dem letzten Gespräch; leere stehen am Ende in der Reihenfolge ihrer Anlage.
    static func latestFirst<Item>(_ items: [Item], latest: (Item) -> Date?) -> [Item] {
        let dates: [Date] = items.map { latest($0) ?? .distantPast }
        let order: [Int] = items.indices.sorted { a, b in
            dates[a] == dates[b] ? a < b : dates[a] > dates[b]
        }
        return order.map { items[$0] }
    }

    var body: some View {
        let folders = self.folders
        List {
            header.plainRow(top: 12, bottom: 14)
            if folders.isEmpty { emptyState.plainRow(top: 6, bottom: 8) }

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
        .overlay(alignment: .bottom) { if let deleted { undoBar(deleted) } }
        // „Alles löschen“ holt nichts mehr zurück.
        .onReceive(NotificationCenter.default.publisher(for: Removal.willDelete)) { _ in deleted = nil }
        .alert(T("folders.new"), isPresented: $naming) {
            TextField(T("folders.name"), text: $newName)
            Button(T("common.add")) {
                let name = newName.trimmingCharacters(in: .whitespaces)
                guard !name.isEmpty else { return }
                withAnimation(motion) {
                    deleted = nil
                    context.insert(Folder(name: name, colorIndex: stored.count))
                    persist()
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .alert(T("folders.rename"), isPresented: $renaming) {
            TextField(T("folders.name"), text: $renameText)
            Button(T("common.save")) {
                let name = renameText.trimmingCharacters(in: .whitespaces)
                if let folder = renamingFolder, !name.isEmpty {
                    folder.name = name
                    persist()
                }
                renamingFolder = nil
            }
            Button(T("common.cancel"), role: .cancel) { renamingFolder = nil }
        }
        .alert(T("save.failed"), isPresented: $saveFailed) { Button(T("common.ok")) {} }
        // Nur für Bildschirmfotos: `-openFolder YES` zeigt die Seite des ersten Ordners.
        .task {
            guard UserDefaults.standard.bool(forKey: "openFolder"), path.isEmpty else { return }
            try? await Task.sleep(for: .milliseconds(500))
            if let folder = self.folders.first { path.append(folder) }
        }
    }

    private func persist() {
        guard (try? context.save()) == nil else { return }
        context.rollback()
        saveFailed = true
    }

    /// „Ordner“ groß, rechts „…“ und „+“; beim Bearbeiten steht dort „Fertig“.
    private var header: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 8) {
                Text(T("folders.title")).paperTitle()
                    .frame(maxWidth: .infinity, alignment: .leading)
                if editMode.isEditing {
                    Button { withAnimation(motion) { editMode = .inactive } } label: {
                        Text(T("folders.done"))
                            .typo(17, .semibold, relativeTo: .headline)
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
        }
    }

    /// Noch kein Ordner: wozu sie gut sind und der Knopf für den ersten.
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("folders.start.body")).font(.body).foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("folders.start.go")) { Haptics.tap(); newFolder() }
                .buttonStyle(PillButtonStyle())
                .accessibilityIdentifier("folders.start")
                .padding(.top, 20)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Einige Sekunden über der Menüleiste: „Ordner gelöscht“ und der Weg zurück.
    private func undoBar(_ item: DeletedFolder) -> some View {
        UndoBar(text: T("folders.deleted"), id: "folders.undo") {
            withAnimation(motion) {
                if item.restore(into: context, conversations: conversations) { deleted = nil } else { saveFailed = true }
            }
        } onExpire: {
            withAnimation(motion) { deleted = nil }
        }
        .id(item.id)
        .padding(.bottom, 12)
    }

    private var loose: Int { conversations.filter { $0.folder == nil }.count }

    private var moreMenu: some View {
        Menu {
            if !stored.isEmpty {
                Button(T("folders.edit"), systemImage: "pencil") { withAnimation(motion) { editMode = .active } }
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
        guard FreePlan.allowsFolder(existing: stored.count, hasAccess: core.purchases.hasPlus) else { openPlus(); return }
        newName = ""
        naming = true
    }

    private func startRename(_ folder: Folder) {
        renameText = folder.name
        renamingFolder = folder
        renaming = true
    }

    private func delete(_ folder: Folder) {
        let copy = DeletedFolder(folder)
        let isLast = stored.count <= 1
        withAnimation(motion) {
            context.delete(folder)
            guard (try? context.save()) != nil else { context.rollback(); saveFailed = true; return }
            deleted = copy
            if isLast { editMode = .inactive }
        }
        if deleted?.id == copy.id { UIAccessibility.post(notification: .announcement, argument: T("folders.deleted")) }
    }
}

/// Was von einem gelöschten Ordner bleibt, um ihn zurückzuholen: seine Angaben und welche Gespräche darin lagen.
struct DeletedFolder: Equatable {
    let id: UUID
    let name: String
    let colorIndex: Int
    let createdAt: Date
    let conversations: Set<UUID>

    init(_ folder: Folder) {
        id = folder.id
        name = folder.name
        colorIndex = folder.colorIndex
        createdAt = folder.createdAt
        conversations = Set(folder.conversations.map(\.id))
    }

    /// Legt den Ordner wieder an. Ein Gespräch, das inzwischen in einem anderen liegt, bleibt dort. `false`: Das ließ sich nicht sichern.
    @MainActor
    @discardableResult
    func restore(into context: ModelContext, conversations all: [Conversation]) -> Bool {
        let folder = Folder(name: name, colorIndex: colorIndex, createdAt: createdAt)
        folder.id = id
        context.insert(folder)
        for conversation in all where conversations.contains(conversation.id) && conversation.folder == nil { conversation.folder = folder }
        guard (try? context.save()) != nil else { context.rollback(); return false }
        return true
    }
}

/// Einige Sekunden unten im Bild: was gelöscht wurde und „Rückgängig“. Mit VoiceOver länger: Der Knopf muss erst gefunden werden.
struct UndoBar: View {
    let text: String
    /// Kennung des Knopfs.
    let id: String
    let onUndo: () -> Void
    let onExpire: () -> Void
    @Environment(\.accessibilityVoiceOverEnabled) private var isSpoken
    private typealias P = AppRecipe.Palette

    var body: some View {
        HStack(spacing: 12) {
            Text(text).font(.body).foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button { Haptics.tap(); onUndo() } label: {
                Text(T("common.undo")).font(.body.weight(.semibold)).foregroundStyle(P.ink)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier(id)
        }
        .quietText()
        .padding(.horizontal, 16).padding(.vertical, 6)
        .background(P.card, in: RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous).stroke(P.voice3, lineWidth: 1) }
        .padding(.horizontal, AppRecipe.margin)
        .transition(.opacity)
        .task {
            try? await Task.sleep(for: .seconds(isSpoken ? 20 : 6))
            if !Task.isCancelled { onExpire() }
        }
    }
}

enum FolderFilter: Hashable { case none }

/// Zeile eines Ordners: Name und Anzahl auf einer Grundlinie, darunter das neueste Gespräch mit seinem markierten Satz.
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
                    .typo(21, .semibold, relativeTo: .title3)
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
                SentenceLine(conversation: newest).padding(.top, 9)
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
    /// Ein eigener Ordner lässt sich hier umbenennen; „Ohne Ordner“ nicht.
    var folder: Folder?
    @Environment(\.modelContext) private var context
    @State private var now = AppClock.now
    @State private var renaming = false
    @State private var newName = ""
    @State private var saveFailed = false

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
        .toolbar {
            if let folder {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { newName = folder.name; renaming = true } label: {
                        Image(systemName: "pencil").font(.body.weight(.medium)).foregroundStyle(AppRecipe.Palette.ink)
                    }
                    .accessibilityLabel(T("folders.rename"))
                    .accessibilityIdentifier("folder.rename")
                }
            }
        }
        .alert(T("folders.rename"), isPresented: $renaming) {
            TextField(T("folders.name"), text: $newName)
            Button(T("common.save"), action: rename)
            Button(T("common.cancel"), role: .cancel) {}
        }
        .alert(T("save.failed"), isPresented: $saveFailed) { Button(T("common.ok")) {} }
    }

    private func rename() {
        let name = newName.trimmingCharacters(in: .whitespaces)
        guard let folder, !name.isEmpty else { return }
        folder.name = name
        guard (try? context.save()) == nil else { return }
        context.rollback()
        saveFailed = true
    }
}
