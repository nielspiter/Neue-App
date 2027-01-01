import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Liste: alles, was es gibt, nach Räumen. Suche und Filter über die ganze Wohnung.
struct RoomsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    @Binding var filter: ItemFilter
    let onScan: (Room?) -> Void
    let onOpen: (Room) -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    @FocusState private var typing: Bool
    @State private var searching = false
    @State private var query = ""
    @State private var editing: Item?

    private var results: [Item] { ItemSearch.results(rooms.flatMap(\.items), query: query, filter: filter) }

    /// Suche und Filter sind zu, solange niemand sucht; ein von außen gesetzter Filter ist immer zu sehen.
    private var showsSearch: Bool { searching || filter != .all || !query.isEmpty }

    var body: some View {
        let found = results
        let nothingYet = rooms.allSatisfy { $0.items.isEmpty }
        ScrollView {
            // Zeilen entstehen erst, wenn sie ins Bild kommen: Bei 1.500 Sachen lägen sonst 1.500 Fotos auf einmal im Speicher.
            LazyVStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 12) {
                    title(found.isEmpty ? T("tab.rooms") : T("n.things", found.count))
                    if !nothingYet {
                        RoundButton(symbol: showsSearch ? "xmark" : "magnifyingglass", label: showsSearch ? T("search.close") : T("search.open"), action: toggleSearch)
                            .accessibilityIdentifier("list.search.open")
                    }
                }
                if showsSearch, !nothingYet {
                    search.padding(.top, 14)
                    filterMenu
                }
                if nothingYet {
                    blank
                } else if found.isEmpty {
                    Text(T("search.none")).font(.body).foregroundStyle(Tone.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 24)
                } else {
                    let byRoom = Dictionary(grouping: found) { $0.room?.id }
                    ForEach(rooms) { room in
                        if let mine = byRoom[room.id] {
                            groupHead(room, mine)
                            ForEach(mine) { item in row(item) }
                        }
                    }
                    let loose = found.filter { $0.room == nil }
                    ForEach(loose) { item in row(item) }
                }
            }
            .padding(.horizontal, PageGrid.side)
            .padding(.top, PageGrid.top)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.immediately)
        .bottomAction(isShown: nothingYet && !typeSize.isAccessibilitySize) { scanButton }
        .planPage()
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $editing) { item in ItemPager(items: results, start: item) }
    }

    /// In größter Schrift wächst der Titel hier ganz mit: Die Zahl der Sachen ist die Hauptsache der Liste.
    @ViewBuilder private func title(_ text: String) -> some View {
        if typeSize.isAccessibilitySize {
            Text(text)
                .font(.largeTitle.weight(.semibold)).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
        } else {
            PageTitle(text)
        }
    }

    private func toggleSearch() {
        if showsSearch {
            searching = false
            typing = false
            query = ""
            filter = .all
        } else {
            searching = true
            typing = true
        }
    }

    private var search: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(Tone.mute).accessibilityHidden(true)
            TextField(T("search.prompt"), text: $query)
                .focused($typing)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .accessibilityIdentifier("list.search")
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark").font(.footnote.weight(.semibold)).foregroundStyle(Tone.mute).frame(width: 32, height: 44)
                }
                .accessibilityLabel(T("search.clear"))
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 48)
        .background(Tone.soft, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var filterMenu: some View {
        HStack(spacing: 12) {
            Menu {
                Picker(T("filter.title"), selection: $filter) {
                    ForEach(ItemFilter.allCases) { Text($0.title).tag($0) }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(filter.title)
                    Image(systemName: "chevron.up.chevron.down").font(.caption2.weight(.semibold)).accessibilityHidden(true)
                }
                .font(.subheadline.weight(filter == .all ? .regular : .semibold))
                .foregroundStyle(Tone.line)
                .frame(minHeight: 44)
            }
            .accessibilityIdentifier("list.filter")
            Spacer(minLength: 0)
        }
        .padding(.top, 4)
    }

    /// Raum mit seiner Summe; bei Suche und Filter die Summe der Treffer.
    private func groupHead(_ room: Room, _ items: [Item]) -> some View {
        let totals = Totals(items: items)
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
        return Button { onOpen(room) } label: {
            layout {
                Text(room.name).font(.title3.weight(.semibold)).foregroundStyle(Tone.ink)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                if !totals.all.isZero {
                    Text(totals.sumText).font(.subheadline).foregroundStyle(Tone.mute)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .multilineTextAlignment(.leading)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        .padding(.top, 16)
    }

    private func row(_ item: Item) -> some View {
        Button { editing = item } label: { ItemRow(item: item) }
            .buttonStyle(PressDim())
            .overlay(alignment: .top) { Rule() }
    }

    /// Noch keine Sache: ein Raum, in dem die Möbel erst blass zu sehen sind, ein Satz, ein Knopf.
    @ViewBuilder private var blank: some View {
        let big = typeSize.isAccessibilitySize
        let sketch = PlanRoom(kind: .living, pieces: [.sofa, .tv, .shelf, .table, .lamp, .rug])
        if big { blankText.padding(.top, 12) }
        if big { scanButton.padding(.top, 20) }
        RoomFrame(pieces: sketch.pieces, focus: []).padding(.top, big ? 24 : 18)
        if !big { blankText.padding(.top, 20) }
    }

    private var blankText: some View {
        Text(T("list.empty")).font(.body).foregroundStyle(Tone.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Nennt wie Zuhause den ersten Raum, der noch fehlt.
    private var scanButton: some View {
        let next = RoomSetup.firstEmpty(rooms)
        return Button { onScan(next) } label: {
            ActionLabel(text: next.map { T("home.scan.room", $0.name) } ?? T("scan.button"), symbol: "camera")
        }
        .buttonStyle(MainButton())
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityIdentifier("list.scan")
    }
}

/// Ein Raum: seine Summe, seine Fotos, seine Sachen.
struct RoomDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let room: Room
    let onScan: () -> Void

    @State private var editing: Item?
    @State private var confirmDelete = false
    @State private var renaming: Room?
    @State private var newName = ""
    @State private var showPicks = false
    @State private var quickPicks: [PhotosPickerItem] = []
    @State private var series = false
    @State private var photo: RoomPhoto?
    /// Erst nach dem Schließen löschen: Eine Ansicht darf keine Felder eines gelöschten Raums mehr lesen.
    @State private var removing = false
    /// Gelöschte Sachen, die „Rückgängig“ zurückholen kann; gilt, solange der Raum offen ist.
    @State private var removed: [BackupFile.ItemRecord] = []

    var body: some View {
        if removing || room.isGone {
            Tone.page.ignoresSafeArea()
        } else {
            page
        }
    }

    private var page: some View {
        let totals = room.totals
        let items = room.sortedItems
        let big = typeSize.isAccessibilitySize
        return List {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 12) {
                    PageTitle(room.name)
                    moreMenu
                }
                .padding(.bottom, 8)
                head(totals)
                if big { scanButton(items.isEmpty).padding(.top, 16) }
                RoomFrame(pieces: RoomPiece.list(items, in: room.kind), isEmpty: items.isEmpty, onTap: tapped)
                    .padding(.top, items.isEmpty && !big ? 4 : 16)
            }
            .padding(.bottom, 14)
            .plainRow()
            ForEach(items) { item in
                Button { editing = item } label: { ItemRow(item: item) }
                    .buttonStyle(PressDim())
                    .overlay(alignment: .top) { Rule() }
                    .plainRow()
                    .swipeActions(edge: .trailing) {
                        Button(T("common.delete"), role: .destructive) { remove(item) }
                    }
            }
            if items.isEmpty {
                Text(T("room.empty.body")).font(.body).foregroundStyle(Tone.ink).padding(.bottom, 14).plainRow()
            }
            Button(T("roomdetail.manual"), action: addManually)
                .font(.body).foregroundStyle(Tone.line)
                .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                .overlay(alignment: .top) { Rule() }
                .plainRow()
                .accessibilityIdentifier("room.manual")
            if !room.photos.isEmpty { photos.padding(.vertical, 14).plainRow() }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.defaultMinListRowHeight, 0)
        .safeAreaInset(edge: .bottom, spacing: 0) { undoBar }
        .bottomAction(isShown: !big) { scanButton(items.isEmpty) }
        .background(Tone.page.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .photosPicker(isPresented: $showPicks, selection: $quickPicks, maxSelectionCount: 20, matching: .images)
        .onChange(of: quickPicks) { _, picks in addPhotos(picks) }
        .sheet(item: $editing) { item in ItemPager(items: room.sortedItems, start: item) }
        .sheet(item: $photo) { photo in RoomPhotoSheet(photo: photo) }
        .fullScreenCover(isPresented: $series) { SeriesCaptureView(room: room) }
        .modifier(RoomRename(room: $renaming, name: $newName))
        .confirmationDialog(T("roomdetail.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("roomdetail.delete"), role: .destructive) {
                removing = true
                dismiss()
                RoomSetup.delete(room, context: context)
            }
        } message: {
            Text(T("roomdetail.delete.message", items.count))
        }
    }

    /// Ein Möbel antippen öffnet seinen Eintrag, ein leerer Raum die Kamera.
    private func tapped(_ piece: RoomPiece?) {
        if room.items.isEmpty {
            onScan()
        } else if let piece, let item = room.items.first(where: { piece.belongs(to: $0) }) {
            editing = item
        }
    }

    private func scanButton(_ isEmpty: Bool) -> some View {
        Button(action: onScan) { ActionLabel(text: isEmpty ? T("scan.button") : T("roomdetail.scan.more"), symbol: "camera") }
            .buttonStyle(MainButton())
            .accessibilityIdentifier("room.scan")
    }

    private var moreMenu: some View {
        Menu {
            Button(T("roomdetail.series")) { series = true }
            Button(T("roomdetail.quick")) { showPicks = true }
            Divider()
            Button(T("roomdetail.rename")) {
                newName = room.name
                renaming = room
            }
            Button(T("roomdetail.delete"), role: .destructive) { confirmDelete = true }
        } label: {
            RoundIcon(symbol: "ellipsis").accessibilityLabel(T("rooms.more", room.name))
        }
        // Eigener Stil: Sonst löste ein Tipp auf die Listenzeile das Menü aus.
        .menuStyle(.button)
        .buttonStyle(.plain)
    }

    @ViewBuilder private func head(_ totals: Totals) -> some View {
        if totals.itemCount > 0 {
            HeadNumber(above: totals.isApproximate ? T("home.value.about") : T("home.value"),
                       number: totals.all.isZero ? T("value.none") : totals.headline,
                       below: T("n.things", totals.itemCount))
        }
    }

    private var photos: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(room.photos.sorted { $0.createdAt < $1.createdAt }) { entry in
                    Button { photo = entry } label: {
                        if let data = entry.data, let image = Thumbs.image(data) {
                            Image(uiImage: image).resizable().scaledToFill()
                                .frame(width: 128, height: 88)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }
                    .buttonStyle(PressDim())
                    .accessibilityLabel(T("room.photo.a11y", entry.createdAt.longText))
                }
            }
        }
    }

    @ViewBuilder private var undoBar: some View {
        if let last = removed.last {
            let name = last.name.isEmpty ? T("item.unnamed") : last.name
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
            layout {
                Text(T("list.removed", name)).font(.subheadline).foregroundStyle(Tone.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button(T("common.undo"), action: undoRemove)
                    .font(.subheadline.weight(.semibold)).foregroundStyle(Tone.line)
                    .frame(minHeight: 44)
                    .accessibilityIdentifier("room.undo")
            }
            .padding(.horizontal, PageGrid.side)
            .padding(.vertical, 4)
            .background(Tone.page)
            .overlay(alignment: .top) { Rule() }
        }
    }

    private func remove(_ item: Item) {
        let announcement = T("list.removed", item.displayName) + ". " + T("common.undo")
        removed.append(BackupFile.ItemRecord(item))
        context.delete(item)
        guard finishEdit() else {
            removed.removeLast()
            return
        }
        AccessibilityNotification.Announcement(announcement).post()
    }

    private func undoRemove() {
        guard let record = removed.popLast() else { return }
        record.reinsert(into: room, context: context)
        guard finishEdit() else {
            // „Rückgängig“ bleibt stehen, sonst wäre die Sache mit ihren Fotos verloren.
            removed.append(record)
            return
        }
        Haptics.tick()
    }

    private func finishEdit() -> Bool {
        guard context.sichernOderMelden() else { return false }
        ChangeLog.note()
        RoomSetup.refreshReminders(context)
        return true
    }

    private func addPhotos(_ picks: [PhotosPickerItem]) {
        guard !picks.isEmpty else { return }
        Task {
            // Erst aufnehmen, später ordnen: je Foto ein Eintrag ohne Pflichtfelder, keine KI.
            var missing = 0
            for pick in picks {
                guard let data = await ItemEditView.load(pick) else {
                    missing += 1
                    continue
                }
                guard !room.isGone else { continue }
                let item = Item(name: "", category: .other)
                item.photo = data
                context.insert(item)
                item.room = room
            }
            // Scheitert schon das Sichern, steht dieser Hinweis da; beide zugleich gehen nicht.
            if context.sichernOderMelden() {
                ChangeLog.note()
                if let note = ItemEditView.loadNote(missing: missing, of: picks.count) { Sicherungsfehler.zeigen(note) }
            }
            quickPicks = []
        }
    }

    private func addManually() {
        let item = Item(name: "", category: .other)
        context.insert(item)
        item.room = room
        editing = item
    }
}

/// Ein Raumfoto groß, mit Datum; hier lässt es sich auch entfernen.
struct RoomPhotoSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let photo: RoomPhoto
    @State private var removing = false
    @State private var confirmRemove = false

    var body: some View {
        NavigationStack {
            Group {
                if !removing, !photo.isGone, let data = photo.data, let image = UIImage(data: data) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            Image(uiImage: image).resizable().scaledToFit()
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .accessibilityLabel(T("room.photo.a11y", photo.createdAt.longText))
                            Text(photo.createdAt.longText).font(.callout).foregroundStyle(Tone.mute)
                        }
                        .padding(20)
                    }
                } else {
                    Color.clear
                }
            }
            .background(Tone.page.ignoresSafeArea())
            .confirmationDialog(T("photo.remove.title"), isPresented: $confirmRemove, titleVisibility: .visible) {
                Button(T("edit.photos.remove"), role: .destructive) {
                    removing = true
                    context.delete(photo)
                    if context.sichernOderMelden() { ChangeLog.note() }
                    dismiss()
                }
            } message: {
                Text(T("remove.final"))
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("edit.photos.remove"), role: .destructive) { confirmRemove = true }
                }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
    }
}

extension View {
    /// Listenzeile ohne eigene Fläche und Trennlinie, bündig mit dem Seitenrand.
    func plainRow() -> some View {
        listRowBackground(Tone.page)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 0, leading: PageGrid.side, bottom: 0, trailing: PageGrid.side))
    }
}
