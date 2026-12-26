import SwiftUI
import SwiftData
import PhotoCore

/// Zuhause: die Wohnung als Modell mit einer Zahl. Der Knopf nennt den ersten Raum, der noch fehlt.
struct HomeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(ClaimBook.self) private var claim
    @Query(sort: \Room.createdAt) private var rooms: [Room]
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
    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let all = items
        let totals = Totals(items: all)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                head(totals)
                FloorPlanView(rooms: rooms.map { PlanRoom(room: $0) }, labels: !big) { id in
                    if let room = rooms.first(where: { $0.id == id }) { onOpen(room) }
                }
                .padding(.top, 18)
                if big {
                    scanButton.padding(.top, 20)
                    roomRows.padding(.top, 14)
                }
                rows(all, checkCount: totals.checkCount).padding(.top, big ? 0 : 14)
                Button(T("rooms.edit")) { editRooms = true }
                    .font(.subheadline.weight(.semibold)).foregroundStyle(Tone.line)
                    .frame(minHeight: 44)
                    .padding(.top, 8)
                    .accessibilityIdentifier("home.rooms")
            }
            .padding(.horizontal, PageGrid.side)
            .padding(.top, PageGrid.top)
            .padding(.bottom, 24)
        }
        .bottomAction(isShown: !big) { scanButton }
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
            HeadNumber(above: valueTitle(totals),
                       number: totals.all.isZero ? T("value.none") : totals.headline,
                       below: big ? nil : T("home.things", T("n.things", totals.itemCount), "\(filled)", "\(rooms.count)"))
        }
    }

    private func valueTitle(_ totals: Totals) -> String {
        guard totals.isApproximate else { return T("home.value") }
        return big ? T("home.value.short") : T("home.value.about")
    }

    /// Nennt den Raum, der als Nächstes fehlt; sind alle erfasst, entscheidet das Foto über den Raum.
    private var scanButton: some View {
        let next = RoomSetup.firstEmpty(rooms)
        return Button { onScan(next) } label: {
            ActionLabel(text: next.map { T("home.scan.room", $0.name) } ?? T("scan.button"), symbol: "camera")
        }
        .buttonStyle(MainButton())
        // Sonst bräche „fotografieren“ mitten im Wort.
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityIdentifier("home.scan")
    }

    /// Bei sehr großer Schrift stehen Name und Wert nicht unter den kleinen Räumen, sondern hier.
    private var roomRows: some View {
        ForEach(rooms) { room in
            Button { onOpen(room) } label: {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 12) {
                        RoomFrame(pieces: RoomPiece.list(room.items, in: room.kind), isEmpty: room.items.isEmpty)
                            .frame(width: 128)
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Tone.mute)
                            .accessibilityHidden(true)
                    }
                    .padding(.bottom, 8)
                    Text(room.name).font(.title3.weight(.semibold)).foregroundStyle(Tone.ink)
                    Text(PlanRoom.valueText(room)).font(.title3).foregroundStyle(Tone.mute)
                    if !room.items.isEmpty { roomState(room.totals.checkCount) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 14)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressDim())
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .overlay(alignment: .bottom) { Rule() }
        }
    }

    /// Stand eines Raums in Worten; ein leerer Raum sagt es schon mit „noch leer“ und dem Plus.
    private func roomState(_ open: Int) -> some View {
        Text(open > 0 ? T("home.check", open) : T("home.room.done"))
            .font(.subheadline.weight(open > 0 ? .semibold : .regular))
            .foregroundStyle(open > 0 ? Tone.ink : Tone.mute)
    }

    @ViewBuilder private func rows(_ items: [Item], checkCount: Int) -> some View {
        if claim.draft != nil {
            LineRow(title: T("home.claim"), detail: T("home.claim.d"), tint: Tone.hit, action: onClaim)
                .accessibilityIdentifier("home.claim")
        }
        let open = items.filter(\.needsCheck).sorted { $0.totalRange.high > $1.totalRange.high }
        if !open.isEmpty {
            LineRow(title: T("home.check", checkCount), detail: open.prefix(3).map(\.shortName).joined(separator: ", "), action: onCheckList)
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
                        .listRowBackground(Tone.page)
                    }
                    .onMove(perform: move)
                } footer: {
                    Text(T("rooms.edit.footer")).foregroundStyle(Tone.mute)
                }
                Section(T("rooms.add")) {
                    ForEach(RoomKind.allCases) { kind in
                        Button(kind.title) { RoomSetup.add(kind, to: rooms, context: context) }
                            .foregroundStyle(Tone.line)
                            .listRowBackground(Tone.page)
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
