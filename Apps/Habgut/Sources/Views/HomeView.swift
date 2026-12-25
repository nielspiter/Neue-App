import SwiftUI
import SwiftData
import PhotoCore

/// Zuhause: die Wohnung als Grundriss mit einer Zahl, höchstens drei Zeilen und einem Knopf.
struct HomeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(ClaimBook.self) private var claim
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    /// Raum, in den gerade neue Sachen kamen (seine Möbel fallen einmal herein).
    let fresh: UUID?
    let onScan: (Room?) -> Void
    let onOpen: (Room) -> Void
    let onItem: (Item) -> Void
    let onCheckList: () -> Void
    let onInsurance: () -> Void
    let onClaim: () -> Void

    @State private var shared: SharedFile?
    @State private var lastBackup = BackupFile.lastBackup
    @State private var asked = Yearly.isAsked
    @State private var editRooms = false
    @State private var notice: String?

    private var items: [Item] { rooms.flatMap(\.items) }

    var body: some View {
        let all = items
        let totals = Totals(items: all)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                head(totals)
                home.padding(.top, 22)
                Button(T("rooms.edit")) { editRooms = true }
                    .font(.subheadline).foregroundStyle(Tone.line)
                    .frame(minHeight: 44)
                rows(all).padding(.top, 6)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .bottomAction {
            Button(T("scan.button")) { onScan(nil) }.buttonStyle(MainButton())
                .accessibilityIdentifier("home.scan")
        }
        .planPage()
        .toolbar(.hidden, for: .navigationBar)
        .shareSheet($shared) { _ in
            BackupFile.noteSaved()
            lastBackup = BackupFile.lastBackup
        }
        .sheet(isPresented: $editRooms) { RoomsEditor() }
        .alert(notice ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button(T("common.ok"), role: .cancel) {}
        }
        .onAppear { lastBackup = BackupFile.lastBackup }
    }

    @ViewBuilder private func head(_ totals: Totals) -> some View {
        if totals.itemCount == 0 {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("home.empty.title")).font(.largeTitle.weight(.semibold)).foregroundStyle(Tone.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(T("home.empty.body")).font(.body).foregroundStyle(Tone.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
        } else {
            let filled = rooms.filter { !$0.items.isEmpty }.count
            HeadNumber(above: totals.isApproximate ? T("home.value.about") : T("home.value"),
                       number: totals.all.isZero ? T("value.none") : totals.all.headline(approximate: totals.isApproximate),
                       below: "\(T("n.pieces", totals.pieceCount)) \(T("home.inrooms", "\(filled)", "\(rooms.count)"))")
        }
    }

    /// Grundriss; bei sehr großer Schrift dieselben Räume als Zeilen.
    @ViewBuilder private var home: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 0) {
                ForEach(rooms) { room in
                    LineRow(title: room.name, detail: room.items.isEmpty ? T("room.empty") : PlanRoom(room: room).value) { onOpen(room) }
                }
            }
        } else {
            FloorPlanView(rooms: rooms.map { PlanRoom(room: $0) }, fresh: fresh) { id in
                if let room = rooms.first(where: { $0.id == id }) { onOpen(room) }
            }
        }
    }

    @ViewBuilder private func rows(_ items: [Item]) -> some View {
        if claim.draft != nil {
            LineRow(title: T("home.claim"), detail: T("home.claim.d"), tint: Tone.hit, action: onClaim)
        }
        let open = items.filter(\.needsCheck).count
        if open > 0 {
            LineRow(title: T("home.check", open), tint: Tone.warn, action: onCheckList)
                .accessibilityIdentifier("home.check")
        }
        if let soon = WarrantyReminder.endingSoon(items).first, let until = soon.warrantyUntil {
            LineRow(title: T("home.warranty", soon.displayName), detail: T("home.warranty.d", until.shortText)) { onItem(soon) }
        }
        nextRow(items)
    }

    @ViewBuilder private func nextRow(_ items: [Item]) -> some View {
        switch NextStep.compute(rooms: rooms, lastBackup: lastBackup, insuredSum: Household.insured,
                                lastChange: ChangeLog.last, yearlyAsked: asked) {
        case .scanRoom, .done:
            // Der Grundriss zeigt leere Räume schon mit einem Plus; ist alles erledigt, braucht es keine Zeile.
            EmptyView()
        case .addReceipts:
            if let item = NextStep.receiptItems(items).first {
                LineRow(title: T("next.receipt", item.displayName), detail: T("next.receipt.d")) { onItem(item) }
            }
        case .backup:
            LineRow(title: T("next.backup"), detail: T("next.backup.d")) {
                if let url = BackupFile.write(rooms: rooms) { shared = SharedFile(url: url) } else { notice = T("export.failed") }
            }
            .accessibilityIdentifier("home.backup")
        case .check:
            LineRow(title: T("next.check"), detail: T("next.check.d"), action: onInsurance)
        case .yearly:
            LineRow(title: T("next.yearly"), detail: T("next.yearly.d")) {
                Task {
                    let on = await Yearly.set(true)
                    asked = true
                    notice = on ? T("yearly.on") : T("reminder.denied")
                }
            }
        }
    }
}

/// Räume ordnen, umbenennen, ergänzen und löschen. Die Reihenfolge ist die im Grundriss.
struct RoomsEditor: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Room.createdAt) private var rooms: [Room]
    @State private var renaming: Room?
    @State private var newName = ""
    @State private var deleting: Room?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(rooms) { room in
                        HStack {
                            Text(room.name).foregroundStyle(Tone.ink)
                            Spacer(minLength: 8)
                            Menu {
                                Button(T("roomdetail.rename")) {
                                    newName = room.name
                                    renaming = room
                                }
                                Button(T("roomdetail.delete"), role: .destructive) { deleting = room }
                            } label: {
                                Image(systemName: "ellipsis").frame(width: 44, height: 44)
                                    .accessibilityLabel(T("rooms.more", room.name))
                            }
                        }
                        .listRowBackground(Tone.room)
                    }
                    .onMove(perform: move)
                } footer: {
                    Text(T("rooms.edit.footer")).foregroundStyle(Tone.mute)
                }
                Section(T("rooms.add")) {
                    ForEach(RoomKind.allCases) { kind in
                        Button(kind.title) { RoomSetup.add(kind, to: rooms, context: context) }
                            .foregroundStyle(Tone.line)
                            .listRowBackground(Tone.room)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Tone.page.ignoresSafeArea())
            .navigationTitle(T("rooms.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
            .modifier(RoomRename(room: $renaming, name: $newName))
            .confirmationDialog(T("roomdetail.delete.title"), isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
                                titleVisibility: .visible, presenting: deleting) { room in
                Button(T("roomdetail.delete"), role: .destructive) { RoomSetup.delete(room, context: context) }
            } message: { room in
                Text(T("roomdetail.delete.message", room.items.count))
            }
        }
    }

    /// Reihenfolge = Anlagezeit; beim Verschieben werden die vorhandenen Zeiten neu verteilt.
    private func move(_ from: IndexSet, _ to: Int) {
        let times = rooms.map(\.createdAt).sorted()
        var order = rooms
        order.move(fromOffsets: from, toOffset: to)
        for (index, room) in order.enumerated() {
            room.createdAt = times[index].addingTimeInterval(Double(index) * 0.001)
        }
        try? context.save()
    }
}

/// Eingabe für einen neuen Raumnamen.
struct RoomRename: ViewModifier {
    @Environment(\.modelContext) private var context
    @Binding var room: Room?
    @Binding var name: String

    func body(content: Content) -> some View {
        content.alert(T("roomdetail.rename"), isPresented: Binding(get: { room != nil }, set: { if !$0 { room = nil } }),
                      presenting: room) { target in
            TextField(T("roomdetail.rename"), text: $name)
            Button(T("common.save")) {
                let trimmed = name.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty {
                    target.name = trimmed
                    try? context.save()
                    ChangeLog.note()
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }
}
