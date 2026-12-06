import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Alle Räume; ein Raum öffnet seine Liste.
struct RoomsView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    @Binding var openRoom: Room?
    let onScan: (Room?) -> Void

    @State private var showAdd = false
    @State private var query = ""
    @State private var filter: ItemFilter = .all
    @State private var editing: Item?

    private var searching: Bool { !query.trimmingCharacters(in: .whitespaces).isEmpty || filter != .all }
    private var results: [Item] { ItemSearch.results(rooms.flatMap(\.items), query: query, filter: filter) }

    var body: some View {
        NavigationStack {
            ScrollView {
                if searching {
                    resultList
                } else {
                    roomList
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.rooms"))
            .searchable(text: $query, prompt: T("search.prompt"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker(T("filter.title"), selection: $filter) {
                            ForEach(ItemFilter.menuCases()) { Label($0.title, systemImage: $0.symbol).tag($0) }
                        }
                    } label: {
                        Image(systemName: filter == .all ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
                            .accessibilityLabel(T("filter.title"))
                    }
                }
            }
            .navigationDestination(item: $openRoom) { room in
                RoomDetailView(room: room, onScan: { onScan(room) })
            }
            .sheet(item: $editing) { item in
                NavigationStack { ItemEditView(item: item) }
            }
            .confirmationDialog(T("rooms.add"), isPresented: $showAdd, titleVisibility: .visible) {
                ForEach(RoomKind.allCases) { kind in
                    Button(kind.title) { add(kind) }
                }
            }
        }
    }

    /// Treffer über alle Räume, mit Raum und Summe der Treffer.
    private var resultList: some View {
        VStack(alignment: .leading, spacing: 10) {
            let found = results
            SectionHeader(T("search.count", "\(found.count)"), trailing: found.isEmpty ? nil : Totals(items: found).allText)
            if found.isEmpty {
                Text(T("search.none")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .padding(.vertical, 20)
            }
            ForEach(found) { item in
                Button { editing = item } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        ItemRow(item: item)
                        if let room = item.room {
                            Label(room.name, systemImage: room.kind.symbol)
                                .font(theme.font(.caption2)).foregroundStyle(.secondary)
                                .padding(.leading, 60)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .cardSurface()
                }
                .buttonStyle(.plain)
            }
        }
        .padding(20)
        .padding(.bottom, 80)
    }

    private var roomList: some View {
                VStack(spacing: 10) {
                    ForEach(rooms) { room in
                        Button { openRoom = room } label: { RoomRow(room: room) }
                            .buttonStyle(.plain)
                    }
                    Button { showAdd = true } label: {
                        Label(T("rooms.add"), systemImage: "plus")
                            .font(theme.font(.body, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(14)
                            .overlay(RoundedRectangle(cornerRadius: theme.cornerRadius).stroke(style: StrokeStyle(lineWidth: 1, dash: [5])).foregroundStyle(theme.accent.opacity(0.6)))
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(theme.accent)
                }
                .padding(20)
                .padding(.bottom, 80)
    }

    private func add(_ kind: RoomKind) {
        let sameKind = rooms.filter { $0.kind == kind }.count
        let room = Room(kind: kind, name: sameKind == 0 ? kind.title : "\(kind.title) \(sameKind + 1)")
        context.insert(room)
        try? context.save()
        openRoom = room
    }
}

/// Liste eines Raums mit Summe, Foto-Erfassung und Eintragen von Hand.
struct RoomDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Bindable var room: Room
    let onScan: () -> Void

    @State private var editing: Item?
    @State private var confirmDelete = false
    @State private var renaming = false
    @State private var newName = ""
    @State private var quickPicks: [PhotosPickerItem] = []
    @State private var series = false
    @State private var otherWays = false
    @State private var roomQuery = ""

    /// Neue Oberfläche (Paket HG-0004): Serienaufnahme sichtbar, Suche im Raum, Datum je Eintrag.
    private var newSurface: Bool { NewSurface.isOn }
    private var roomSearching: Bool { newSurface && !roomQuery.trimmingCharacters(in: .whitespaces).isEmpty }
    /// Angezeigte Einträge: ohne Suche wie bisher, mit Suche nur Treffer aus diesem Raum.
    private var shownItems: [Item] {
        roomSearching ? ItemSearch.results(in: room, query: roomQuery) : room.sortedItems
    }

    var body: some View {
        let isNew = newSurface
        return List {
            Section {
                TotalsBlock(totals: room.totals, title: T("totals.title.room", room.name))
                    .padding(.vertical, 6)
                // Ein Hauptweg; die übrigen Wege eingeklappt.
                Button(action: onScan) {
                    Label(room.items.isEmpty ? T("roomdetail.scan.first") : T("roomdetail.scan.more"), systemImage: "camera.viewfinder")
                        .font(theme.font(.body, weight: .semibold))
                }
                if isNew {
                    // Zweiter sichtbarer Weg: Kamera bleibt offen, jedes Foto ein Gegenstand.
                    Button { series = true } label: {
                        Label(T("roomdetail.series"), systemImage: "camera.on.rectangle")
                            .font(theme.font(.body, weight: .semibold))
                    }
                }
                DisclosureGroup(T("roomdetail.other"), isExpanded: $otherWays) {
                    Button(action: addManually) {
                        Label(T("roomdetail.manual"), systemImage: "square.and.pencil")
                    }
                    if !isNew {
                        Button { series = true } label: {
                            Label(T("roomdetail.series"), systemImage: "camera.on.rectangle")
                        }
                    }
                    PhotosPicker(selection: $quickPicks, maxSelectionCount: 20, matching: .images) {
                        Label(T("roomdetail.quick"), systemImage: "photo.stack")
                    }
                }
            } footer: {
                Text(T("roomdetail.manual.free"))
            }

            if !room.items.isEmpty {
                Section(T("roomdetail.items")) {
                    if isNew {
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                                .accessibilityHidden(true)
                            TextField(T("roomdetail.search"), text: $roomQuery)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .submitLabel(.search)
                        }
                        if roomSearching && shownItems.isEmpty {
                            Text(T("roomdetail.search.none"))
                                .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        }
                    }
                    ForEach(shownItems) { item in
                        Button { editing = item } label: { ItemRow(item: item) }
                            .buttonStyle(.plain)
                    }
                    .onDelete { offsets in
                        let list = shownItems
                        for index in offsets { context.delete(list[index]) }
                        try? context.save()
                    }
                }
            }

            Section {
                Button(T("roomdetail.rename")) {
                    newName = room.name
                    renaming = true
                }
                Button(T("roomdetail.delete"), role: .destructive) { confirmDelete = true }
            }
        }
        .contentMargins(.bottom, 24, for: .scrollContent)
        // Hier gibt es schon „Weiteres Foto von diesem Raum“: kein zweiter schwebender Knopf.
        .hidesShellScanButton()
        .navigationTitle(room.name)
        .onChange(of: quickPicks) { _, picks in
            guard !picks.isEmpty else { return }
            Task {
                // Erst aufnehmen, später ordnen: je Foto ein Eintrag ohne Pflichtfelder, keine KI.
                for pick in picks {
                    guard let data = await ItemEditView.load(pick) else { continue }
                    let item = Item(name: "", category: .other)
                    item.photo = data
                    context.insert(item)
                    item.room = room
                }
                try? context.save()
                quickPicks = []
            }
        }
        .sheet(item: $editing) { item in
            ItemPager(items: room.sortedItems, start: item)
        }
        .fullScreenCover(isPresented: $series) {
            SeriesCaptureView(room: room)
        }
        .alert(T("roomdetail.rename"), isPresented: $renaming) {
            TextField(T("roomdetail.rename"), text: $newName)
            Button(T("common.save")) {
                let trimmed = newName.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty { room.name = trimmed }
                try? context.save()
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .confirmationDialog(T("roomdetail.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("roomdetail.delete"), role: .destructive) {
                context.delete(room)
                try? context.save()
                dismiss()
            }
        } message: {
            Text(T("roomdetail.delete.message", "\(room.items.count)"))
        }
    }

    private func addManually() {
        let item = Item(name: "", category: .other)
        context.insert(item)
        item.room = room
        editing = item
    }
}

/// Zeile eines Eintrags: Foto, Name, Wert mit Herkunft, was noch fehlt.
struct ItemRow: View {
    @Environment(\.theme) private var theme
    let item: Item

    var body: some View {
        HStack(spacing: 12) {
            ItemThumb(data: item.photo, category: item.category)
            VStack(alignment: .leading, spacing: 3) {
                Text(item.titleWithCount(displayName))
                    .font(theme.font(.body, weight: .semibold))
                    .lineLimit(2)
                HStack(spacing: 6) {
                    SourceTag(source: item.valueSource)
                    if item.hasReceipt {
                        Image(systemName: "doc.text.fill").font(.caption2).foregroundStyle(theme.accent)
                            .accessibilityLabel(T("item.hasreceipt"))
                    }
                    if item.isValuable {
                        Image(systemName: "diamond.fill").font(.caption2).foregroundStyle(theme.accentSecondary)
                            .accessibilityLabel(T("result.valuable"))
                    }
                }
                if !item.missingForClaim.isEmpty {
                    Text(T("item.missing", item.missingForClaim.joined(separator: ", ")))
                        .font(theme.font(.caption2)).foregroundStyle(.secondary).lineLimit(2)
                }
                if NewSurface.isOn {
                    // Paket HG-0004: Erfassungsdatum mit eigenem Wort.
                    Text(T("item.captured", item.createdAt.formatted(date: .abbreviated, time: .omitted)))
                        .font(theme.font(.caption2)).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            Spacer(minLength: 6)
            Text(item.valueText)
                .font(theme.font(.subheadline, weight: .semibold))
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }

    private var displayName: String { item.name.isEmpty ? T("item.unnamed") : item.name }
}
