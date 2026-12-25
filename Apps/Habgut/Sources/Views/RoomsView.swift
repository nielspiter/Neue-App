import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Liste: alles, was es gibt, nach Räumen. Suche und Filter über die ganze Wohnung.
struct RoomsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    @Binding var filter: ItemFilter
    let onOpen: (Room) -> Void

    @State private var query = ""
    @State private var editing: Item?

    private var results: [Item] { ItemSearch.results(rooms.flatMap(\.items), query: query, filter: filter) }

    var body: some View {
        let found = results
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("tab.rooms")).font(.largeTitle.weight(.semibold)).foregroundStyle(Tone.ink)
                    .accessibilityAddTraits(.isHeader)
                search.padding(.top, 14)
                filterMenu(found)
                if found.isEmpty {
                    empty.padding(.top, 24)
                } else {
                    ForEach(rooms) { room in
                        let mine = found.filter { $0.room?.id == room.id }
                        if !mine.isEmpty { group(room, mine) }
                    }
                    let loose = found.filter { $0.room == nil }
                    ForEach(loose) { item in row(item) }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.immediately)
        .planPage()
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $editing) { item in ItemPager(items: results, start: item) }
    }

    private var search: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(Tone.mute).accessibilityHidden(true)
            TextField(T("search.prompt"), text: $query)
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
        .background(Tone.room, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Tone.rule, lineWidth: 1))
    }

    private func filterMenu(_ found: [Item]) -> some View {
        HStack(spacing: 12) {
            Text(T("n.things", found.count)).font(.subheadline).foregroundStyle(Tone.mute)
            Spacer(minLength: 0)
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
        }
        .padding(.top, 4)
    }

    private func group(_ room: Room, _ items: [Item]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { onOpen(room) } label: {
                HStack {
                    Text(room.name).font(.title3.weight(.semibold)).foregroundStyle(Tone.ink)
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Tone.mute).accessibilityHidden(true)
                }
                .multilineTextAlignment(.leading)
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressDim())
            ForEach(items) { item in row(item) }
        }
        .padding(.top, 16)
    }

    private func row(_ item: Item) -> some View {
        Button { editing = item } label: { ItemRow(item: item) }
            .buttonStyle(PressDim())
            .overlay(alignment: .top) { Rule() }
    }

    private var empty: some View {
        let nothingYet = query.isEmpty && filter == .all
        return Text(nothingYet ? T("list.empty") : T("search.none"))
            .font(.body).foregroundStyle(Tone.mute)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Ein Raum: seine Summe, seine Fotos, seine Sachen.
struct RoomDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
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
        return List {
            VStack(alignment: .leading, spacing: 0) {
                head(totals)
                if !room.photos.isEmpty { photos.padding(.top, 18) }
            }
            .padding(.bottom, 10)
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
                Text(T("room.empty.body")).font(.body).foregroundStyle(Tone.mute).plainRow()
            }
            Button(T("roomdetail.manual"), action: addManually)
                .font(.body).foregroundStyle(Tone.line)
                .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                .overlay(alignment: .top) { Rule() }
                .plainRow()
                .accessibilityIdentifier("room.manual")
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.defaultMinListRowHeight, 0)
        .bottomAction {
            Button(items.isEmpty ? T("scan.button") : T("roomdetail.scan.more"), action: onScan).buttonStyle(MainButton())
                .accessibilityIdentifier("room.scan")
        }
        .background(Tone.page.ignoresSafeArea())
        .navigationTitle(room.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { moreMenu } }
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
            Image(systemName: "ellipsis").frame(width: 44, height: 44)
                .accessibilityLabel(T("rooms.more", room.name))
        }
    }

    @ViewBuilder private func head(_ totals: Totals) -> some View {
        if totals.itemCount > 0 {
            HeadNumber(above: totals.isApproximate ? T("home.value.about") : T("home.value"),
                       number: totals.all.isZero ? T("value.none") : totals.all.headline(approximate: totals.isApproximate),
                       below: T("n.pieces", totals.pieceCount))
        }
    }

    private var photos: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(room.photos.sorted { $0.createdAt < $1.createdAt }) { entry in
                    Button { photo = entry } label: {
                        if let data = entry.data, let image = UIImage(data: data) {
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

    private func remove(_ item: Item) {
        context.delete(item)
        finishEdit()
    }

    private func finishEdit() {
        try? context.save()
        ChangeLog.note()
        RoomSetup.refreshReminders(context)
    }

    private func addPhotos(_ picks: [PhotosPickerItem]) {
        guard !picks.isEmpty else { return }
        Task {
            // Erst aufnehmen, später ordnen: je Foto ein Eintrag ohne Pflichtfelder, keine KI.
            for pick in picks {
                guard let data = await ItemEditView.load(pick), !room.isGone else { continue }
                let item = Item(name: "", category: .other)
                item.photo = data
                context.insert(item)
                item.room = room
            }
            try? context.save()
            ChangeLog.note()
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
                        .padding(24)
                    }
                } else {
                    Color.clear
                }
            }
            .background(Tone.page.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("edit.photos.remove"), role: .destructive) {
                        removing = true
                        context.delete(photo)
                        try? context.save()
                        dismiss()
                    }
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
            .listRowInsets(EdgeInsets(top: 0, leading: 24, bottom: 0, trailing: 24))
    }
}
